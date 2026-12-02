/**
 * A request that got no answer, counted where the gateway receives it.
 *
 * A read whose connection closed before any answer came is sent once more
 * (protocol/contract/TRANSPORT-CONTRACT.md § Failures), and that resend is
 * the SDK's own: the HTTP library beneath it sends nothing again itself. A
 * library that does resends a request whose kept connection closed under it,
 * so each request here is asked where the runtime's `fetch` keeps a
 * connection from a read that was answered, and one of its two sendings goes
 * on it. The gateway is a far end on a real socket: a stubbed `fetch` is the
 * library, and would count the SDK's attempts alone.
 */
import net from 'node:net';
import { afterEach, describe, expect, test } from 'vitest';
import {
  AccessToken,
  DEFAULT_TRANSPORT_TIMING,
  baseUrl,
  gatewayRoutes,
  type BaseUrl,
} from '@xynolog/core';
import { HttpTransport, currentUserOf } from '../http-transport';
import { APIError } from '../api-error';

/** One request as it reached the gateway: its request line, and which connection it came on, counted from 1. */
interface Arrived {
  line: string;
  connection: number;
}

const HEALTHY = JSON.stringify({
  status: 'ok',
  message: 'serving',
  version: '1',
  timestamp: '2026-12-01T00:00:00Z',
});

const { getHealth, getCurrentUser, getStatus } = gatewayRoutes;

const lineOf = ({ method, path }: { method: string; path: string }): string =>
  `${method} ${path} HTTP/1.1`;

/** The connections the requests of a route came on, in their order. */
const connectionsOf = (
  arrived: readonly Arrived[],
  route: { method: string; path: string },
): number[] =>
  arrived
    .filter(({ line }) => line === lineOf(route))
    .map(({ connection }) => connection)
    .sort((one, other) => one - other);

const open: net.Server[] = [];
const accepted: net.Socket[] = [];

afterEach(async () => {
  for (const socket of accepted.splice(0)) socket.destroy();
  for (const server of open.splice(0))
    await new Promise<void>((closed) => server.close(() => closed()));
});

/**
 * A gateway that answers its first request with its health, keeping the
 * connection, and reads each later one and closes its connection without a
 * word. Its origin, and every request as it arrived. Each request is a GET,
 * so it ends with its head.
 */
async function answeringOnce(): Promise<{
  origin: BaseUrl;
  arrived: Arrived[];
}> {
  const arrived: Arrived[] = [];
  let connections = 0;
  const server = net.createServer((socket) => {
    const connection = ++connections;
    accepted.push(socket);
    socket.on('error', () => {});
    let read = '';
    socket.on('data', (piece) => {
      read += piece.toString('latin1');
      const end = read.indexOf('\r\n\r\n');
      if (end === -1) return;
      const head = read.slice(0, end);
      read = read.slice(end + 4);
      arrived.push({ line: head.slice(0, head.indexOf('\r\n')), connection });
      if (arrived.length > 1) {
        socket.end();
        return;
      }
      socket.write(
        `HTTP/1.1 200 OK\r\nContent-Type: application/json\r\nContent-Length: ${Buffer.byteLength(HEALTHY)}\r\n\r\n${HEALTHY}`,
      );
    });
  });
  open.push(server);
  await new Promise<void>((listening) =>
    server.listen(0, '127.0.0.1', listening),
  );
  const { port } = server.address() as net.AddressInfo;
  return { origin: baseUrl(`http://127.0.0.1:${port}`), arrived };
}

/** A transport over the runtime's `fetch`, which keeps the connection its health was answered on. */
async function warmed(origin: BaseUrl): Promise<HttpTransport> {
  const transport = new HttpTransport({
    baseUrl: origin,
    channels: [],
    timing: DEFAULT_TRANSPORT_TIMING,
  });
  await transport.healthCheck();
  return transport;
}

/** The failure `asking` ends in. */
const failed = (asking: Promise<unknown>): Promise<unknown> =>
  asking.then(
    () => {
      throw new Error('the request was answered');
    },
    (error: unknown) => error,
  );

describe('a request closed unanswered on a kept connection reaches the gateway twice', () => {
  test("a session's ask of who its token is: once, and once more by the SDK alone", async () => {
    const { origin, arrived } = await answeringOnce();
    const transport = await warmed(origin);

    const thrown = await failed(
      currentUserOf(origin, AccessToken('tok-1'), DEFAULT_TRANSPORT_TIMING),
    );

    expect(thrown).toBeInstanceOf(APIError);
    expect((thrown as APIError).code).toBe('unavailable');
    expect(arrived.map(({ line }) => line)).toEqual([
      lineOf(getHealth),
      lineOf(getCurrentUser),
      lineOf(getCurrentUser),
    ]);
    // One of the two on the connection the health read left open: the pool
    // may send the first on a connection of its own and the resend on the
    // kept one. A library that resent what its kept connection dropped would
    // have sent a third.
    expect(connectionsOf(arrived, getCurrentUser)).toEqual([1, 2]);
    transport.dispose();
  });

  test('a read: once, and once more by the SDK alone', async () => {
    const { origin, arrived } = await answeringOnce();
    const transport = await warmed(origin);

    const thrown = await failed(transport.getStatus());

    expect(thrown).toBeInstanceOf(APIError);
    expect((thrown as APIError).code).toBe('unavailable');
    expect(arrived.map(({ line }) => line)).toEqual([
      lineOf(getHealth),
      lineOf(getStatus),
      lineOf(getStatus),
    ]);
    // One of the two on the connection the health read left open: the pool
    // may send the first on a connection of its own and the resend on the
    // kept one. A library that resent what its kept connection dropped would
    // have sent a third.
    expect(connectionsOf(arrived, getStatus)).toEqual([1, 2]);
    transport.dispose();
  });
});
