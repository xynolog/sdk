/**
 * An upload where there is no `XMLHttpRequest`: Node, as a worker, a script
 * or the CLI runs it. Real ky against a real server, because what is held
 * here is what reaches the connection and when: an upload's progress is how
 * much the connection has taken, a cancelled upload's connection is closed,
 * and neither can be seen through a mocked `ky.post`.
 *
 * The browser's path is `http-content-transport.xhr.test.ts`.
 */

import {
  appendFileSync,
  mkdtempSync,
  openAsBlob,
  rmSync,
  writeFileSync,
} from 'node:fs';
import {
  createServer,
  type IncomingMessage,
  type Server,
  type ServerResponse,
} from 'node:http';
import {
  createServer as createListener,
  type AddressInfo,
  type Server as Listener,
  type Socket,
} from 'node:net';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { afterEach, describe, expect, test } from 'vitest';
import {
  BRIDGED_CHANNELS,
  REQUEST_RETRY_PAUSE_MS,
  TransportError,
  AccessToken,
  baseUrl,
  byteSourceOf,
  type ByteSource,
  type PutBinaryProgress,
  type PutBinaryRequest,
  type TransportTiming,
  type XynologError,
  DEFAULT_TRANSPORT_TIMING,
} from '@xynolog/core';
import { HttpContentTransport } from '../http-content-transport';
import { HttpTransport } from '../http-transport';

interface Received {
  headers: IncomingMessage['headers'];
  /** How much of the body has been read off the connection. */
  bytes: number;
  /** The whole body, once it has all arrived. */
  body?: Buffer;
  /** The client's connection has closed. */
  closed: boolean;
}

type Answer = (
  request: IncomingMessage,
  response: ServerResponse,
  received: Received,
  nth: number,
) => void;

/** Reads the body and answers 202 with an id, as the gateway does. */
const accepts: Answer = (_request, response) => {
  response.writeHead(202, { 'content-type': 'application/json' });
  response.end(JSON.stringify({ resourceId: 'uploaded' }));
};

let server: Server | undefined;

/**
 * A gateway that takes each upload's body and then does what `answer` does;
 * that reads nothing of it, when `reads` is false; or that answers at once,
 * before reading any of it, when `reads` is `'answers-first'`.
 */
async function gateway(
  answer: Answer,
  reads: boolean | 'answers-first' = true,
): Promise<{ url: string; received: Received[] }> {
  const received: Received[] = [];
  server = createServer((request, response) => {
    const record: Received = {
      headers: request.headers,
      bytes: 0,
      closed: false,
    };
    const nth = received.push(record);
    request.socket.once('close', () => {
      record.closed = true;
    });
    if (reads === 'answers-first') answer(request, response, record, nth);
    if (reads !== true) return;
    const pieces: Buffer[] = [];
    request.on('data', (piece: Buffer) => {
      record.bytes += piece.length;
      pieces.push(piece);
    });
    request.on('end', () => {
      record.body = Buffer.concat(pieces);
      answer(request, response, record, nth);
    });
  });
  await new Promise<void>((listening) =>
    server!.listen(0, '127.0.0.1', listening),
  );
  return {
    url: `http://127.0.0.1:${(server.address() as AddressInfo).port}`,
    received,
  };
}

let listener: { server: Listener; sockets: Socket[] } | undefined;

/**
 * A gateway whose connection stalls: it reads an upload's head and the first
 * 64 KiB of its body, says so through `stalled`, and then reads nothing more
 * and never answers, so the client's writes to the socket block. It holds the
 * connection until the test ends.
 */
async function stalling(): Promise<{ url: string; stalled: Promise<void> }> {
  const sockets: Socket[] = [];
  let stall: () => void;
  const stalled = new Promise<void>((resolve) => {
    stall = resolve;
  });
  const server = createListener((socket) => {
    sockets.push(socket);
    let taken = Buffer.alloc(0);
    const take = (piece: Buffer): void => {
      taken = Buffer.concat([taken, piece]);
      const head = taken.indexOf('\r\n\r\n');
      if (head === -1 || taken.length - (head + 4) < 64 * 1024) return;
      socket.off('data', take);
      socket.pause();
      stall();
    };
    socket.on('data', take);
  });
  listener = { server, sockets };
  await new Promise<void>((listening) =>
    server.listen(0, '127.0.0.1', listening),
  );
  return {
    url: `http://127.0.0.1:${(server.address() as AddressInfo).port}`,
    stalled,
  };
}

afterEach(async () => {
  server?.closeAllConnections();
  await new Promise((closed) => server?.close(closed) ?? closed(undefined));
  server = undefined;
  for (const socket of listener?.sockets ?? []) socket.destroy();
  await new Promise(
    (closed) => listener?.server.close(closed) ?? closed(undefined),
  );
  listener = undefined;
});

const TOKEN = AccessToken('first');

/** A transport with no token of its own, so it opens no stream: each upload names its token. */
function contentOf(
  url: string,
  config: {
    timing?: TransportTiming;
    tokenRefresher?: () => Promise<string | null>;
  } = {},
) {
  const transport = new HttpTransport({
    baseUrl: baseUrl(url),
    channels: BRIDGED_CHANNELS,
    timing: DEFAULT_TRANSPORT_TIMING,
    ...config,
  });
  const errors: XynologError[] = [];
  transport.errors$.subscribe((error) => errors.push(error));
  return { content: new HttpContentTransport(transport), errors };
}

/** An upload of `file`, held as a `Blob` unless another source is given. */
const upload = (
  file: Buffer,
  source: ByteSource = new Blob([new Uint8Array(file)]),
): PutBinaryRequest => ({
  name: 'Every byte',
  file: source,
  format: 'image/png',
  storageUri: 'file://uploads/every-byte.png',
  language: 'en',
});

/**
 * A source the SDK opens, of `file`, stating `length` if given: each opening
 * gives it in pieces of 16 KiB, and `tally` counts the openings and how
 * many of them were released, read through or cancelled.
 */
function counted(
  file: Buffer,
  length?: number,
): {
  source: ByteSource;
  tally: { opened: number; released: number };
} {
  const tally = { opened: 0, released: 0 };
  const open = (): ReadableStream<Uint8Array> => {
    tally.opened += 1;
    let given = 0;
    return new ReadableStream<Uint8Array>({
      pull(controller) {
        if (given >= file.length) {
          tally.released += 1;
          controller.close();
          return;
        }
        const piece = new Uint8Array(file.subarray(given, given + 16 * 1024));
        given += piece.byteLength;
        controller.enqueue(piece);
      },
      cancel() {
        tally.released += 1;
      },
    });
  };
  return {
    source: length === undefined ? { open } : { open, length },
    tally,
  };
}

/** The file an upload's body carries, as the runtime's own form reads it. */
async function fileOf(received: Received): Promise<Buffer> {
  const form = await new Response(new Uint8Array(received.body!), {
    headers: { 'content-type': received.headers['content-type']! },
  }).formData();
  return Buffer.from(await (form.get('file') as File).arrayBuffer());
}

/**
 * `size` bytes that are not all alike: 0 to 250 over and over. Filled from
 * the pattern, not made a byte at a time, which takes seconds of a starved
 * core for the largest here.
 */
const bytes = (size: number): Buffer =>
  Buffer.alloc(
    size,
    Uint8Array.from({ length: 251 }, (_, i) => i),
  );

type Report = Parameters<PutBinaryProgress>[0];

const until = async (what: string, met: () => boolean): Promise<void> => {
  for (let waited = 0; !met(); waited += 5) {
    if (waited > 5000) throw new Error(`waited 5 s for ${what}`);
    await new Promise((tick) => setTimeout(tick, 5));
  }
};

const pause = (ms: number): Promise<void> =>
  new Promise((over) => setTimeout(over, ms));

/**
 * Turns of this process's event loop, each with its poll for I/O, until
 * `taken` has stayed the same for 100 of them. The client and the gateway
 * share this loop, and a write to a loopback socket lands in its peer's
 * buffer as it is made, so a sending that has stayed still this long is
 * waiting on a connection that takes no more. However slow the host, the
 * sending moves only on these turns: no amount of real time is waited.
 */
const sendingAtRest = async (taken: () => unknown): Promise<void> => {
  let was = taken();
  for (let still = 0; still < 100;) {
    await new Promise((turned) => setImmediate(turned));
    const now = taken();
    still = now === was ? still + 1 : 0;
    was = now;
  }
};

describe('an upload outside a browser', () => {
  test("reports its progress a piece at a time: the source's length, never less than it last said, all of it by the end", async () => {
    const { url, received } = await gateway(accepts);
    const { content } = contentOf(url);
    const reports: Report[] = [];
    const file = bytes(300 * 1024);

    const result = await content.putBinary(upload(file), {
      auth: TOKEN,
      onProgress: (report) => reports.push(report),
    });

    expect(result).toEqual({ resourceId: 'uploaded' });
    expect(
      reports.length,
      'a 300 KiB upload is more than one piece',
    ).toBeGreaterThan(1);
    expect(
      reports.map((report) => report.totalBytes),
      "the total is the source's bytes, not the form's around them",
    ).toEqual(reports.map(() => file.length));
    expect(
      received[0]!.headers['content-length'],
      'the length stated is the whole body as it was sent',
    ).toBe(String(received[0]!.bytes));
    reports.reduce((before, report) => {
      expect(report.bytesUploaded).toBeGreaterThan(before);
      return report.bytesUploaded;
    }, 0);
    expect(reports.at(-1)!.bytesUploaded).toBe(file.length);
  });

  test('what arrives is the form: each field under its name, and the bytes unchanged', async () => {
    const { url, received } = await gateway(accepts);
    const { content } = contentOf(url);
    const file = bytes(300 * 1024);

    await content.putBinary(upload(file), {
      auth: TOKEN,
      onProgress: () => {},
    });

    const [{ headers, body }] = received as [Received];
    expect(headers.authorization).toBe('Bearer first');
    const form = await new Response(new Uint8Array(body!), {
      headers: { 'content-type': headers['content-type']! },
    }).formData();
    expect(form.get('name')).toBe('Every byte');
    expect(form.get('format')).toBe('image/png');
    expect(form.get('storageUri')).toBe('file://uploads/every-byte.png');
    expect(form.get('language')).toBe('en');
    const sent = form.get('file') as File;
    expect(sent.type).toBe('image/png');
    expect(Buffer.from(await sent.arrayBuffer()).equals(file)).toBe(true);
  });

  test('reports no more than the connection has taken', async () => {
    // A gateway that reads 64 KiB of the body and then nothing. What the
    // connection takes past that is its buffers, far short of 24 MiB.
    const { url, stalled } = await stalling();
    const { content } = contentOf(url);
    const reports: Report[] = [];
    const caller = new AbortController();

    const sending = content.putBinary(upload(bytes(24 * 1024 * 1024)), {
      auth: TOKEN,
      onProgress: (report) => reports.push(report),
      signal: caller.signal,
    });
    const settled = sending.catch((error: unknown) => error);
    await stalled;
    await sendingAtRest(() => reports.at(-1)?.bytesUploaded);

    expect(reports.at(-1)!.bytesUploaded).toBeLessThan(24 * 1024 * 1024);
    caller.abort();
    await settled;
  });

  test('cancelled, it closes its connection unanswered, reports nothing more, and is not sent again', async () => {
    // A gateway that takes the whole upload and does not answer.
    const { url, received } = await gateway(() => {});
    const { content, errors } = contentOf(url, {
      tokenRefresher: async () => 'second',
    });
    const reports: Report[] = [];
    const caller = new AbortController();

    const sending = content.putBinary(upload(bytes(300 * 1024)), {
      auth: TOKEN,
      onProgress: (report) => reports.push(report),
      signal: caller.signal,
    });
    const settled = sending.catch((error: unknown) => error);
    await until('the upload to arrive', () => received[0]?.body !== undefined);
    const reported = reports.length;
    caller.abort();

    expect(
      await settled,
      "it rejects with its caller's reason, as an abandoned request does",
    ).toBe(caller.signal.reason);
    await until('the connection to close', () => received[0]!.closed);
    await pause(200);
    expect(received).toHaveLength(1);
    expect(reports).toHaveLength(reported);
    expect(
      errors,
      'a cancellation its caller asked for is not a transport failure',
    ).toEqual([]);
  });

  test('cancelled with no progress asked for, it closes its connection all the same', async () => {
    const { url, received } = await gateway(() => {});
    const { content, errors } = contentOf(url);
    const caller = new AbortController();

    const settled = content
      .putBinary(upload(bytes(1024)), { auth: TOKEN, signal: caller.signal })
      .catch((error: unknown) => error);
    await until('the upload to arrive', () => received[0]?.body !== undefined);
    caller.abort();

    expect(await settled).toBe(caller.signal.reason);
    await until('the connection to close', () => received[0]!.closed);
    expect(errors).toEqual([]);
  });

  test('cancelled before it begins, it sends nothing and reports nothing', async () => {
    const { url, received } = await gateway(accepts);
    const { content, errors } = contentOf(url);
    const reports: Report[] = [];
    const caller = new AbortController();
    caller.abort();

    const settled = content
      .putBinary(upload(bytes(300 * 1024)), {
        auth: TOKEN,
        onProgress: (report) => reports.push(report),
        signal: caller.signal,
      })
      .catch((error: unknown) => error);

    expect(await settled).toBe(caller.signal.reason);
    await pause(100);
    expect(received).toEqual([]);
    expect(reports).toEqual([]);
    expect(errors).toEqual([]);
  });

  for (const [how, options] of [
    ['', {}],
    [', reporting its progress', { onProgress: () => {} }],
  ] as const) {
    test(`has no deadline${how}: it outlasts the deadline every other request has`, async () => {
      const { url } = await gateway((request, response, received, nth) => {
        setTimeout(() => accepts(request, response, received, nth), 500);
      });
      const { content, errors } = contentOf(url, {
        timing: { ...DEFAULT_TRANSPORT_TIMING, httpRequestTimeoutMs: 150 },
      });

      await expect(
        content.putBinary(upload(bytes(1024)), { auth: TOKEN, ...options }),
      ).resolves.toEqual({ resourceId: 'uploaded' });
      expect(errors).toEqual([]);
    });
  }

  test('refused 401 and sent again with a renewed token, it arrives whole and never reports less than it last said', async () => {
    const { url, received } = await gateway(
      (request, response, record, nth) => {
        if (nth === 1) {
          response.writeHead(401, { 'content-type': 'application/json' });
          response.end(JSON.stringify({ error: 'The token has expired' }));
          return;
        }
        accepts(request, response, record, nth);
      },
    );
    const { content } = contentOf(url, {
      tokenRefresher: async () => 'second',
    });
    const reports: Report[] = [];
    const file = bytes(300 * 1024);

    await expect(
      content.putBinary(upload(file), {
        auth: TOKEN,
        onProgress: (report) => reports.push(report),
      }),
    ).resolves.toEqual({ resourceId: 'uploaded' });

    expect(received.map((record) => record.headers.authorization)).toEqual([
      'Bearer first',
      'Bearer second',
    ]);
    const [first, second] = received.map(
      (record) => record.headers['idempotency-key'],
    );
    expect(first).toEqual(expect.any(String));
    expect(second, 'the second sending is the same upload').toBe(first);
    expect(
      received[1]!.body!.equals(received[0]!.body!),
      'the second sending is the first, byte for byte',
    ).toBe(true);
    reports.reduce((before, report) => {
      expect(report.bytesUploaded).toBeGreaterThanOrEqual(before);
      return report.bytesUploaded;
    }, 0);
    expect(reports.at(-1)!.bytesUploaded).toBe(reports.at(-1)!.totalBytes);
  });

  describe('sent once more, with the same key and the same bytes, when a repeat is answered as the first was', () => {
    /** A refusal that promises recovery, as the gateway sends one. */
    const unavailable: Answer = (_request, response) => {
      response.writeHead(503, { 'content-type': 'application/json' });
      response.end(JSON.stringify({ error: 'The Archivist is not answering' }));
    };

    const keysOf = (received: Received[]) =>
      received.map((record) => record.headers['idempotency-key']);

    test('answered 503, then 202: it resolves, the 503 is not reported, and its progress never goes back', async () => {
      const { url, received } = await gateway(
        (request, response, record, nth) =>
          (nth === 1 ? unavailable : accepts)(request, response, record, nth),
      );
      const { content, errors } = contentOf(url);
      const reports: Report[] = [];

      await expect(
        content.putBinary(upload(bytes(300 * 1024)), {
          auth: TOKEN,
          onProgress: (report) => reports.push(report),
        }),
      ).resolves.toEqual({ resourceId: 'uploaded' });

      expect(received).toHaveLength(2);
      const [first, second] = keysOf(received);
      expect(first).toEqual(expect.any(String));
      expect(second, 'the second sending is the same upload').toBe(first);
      expect(
        received[1]!.body!.equals(received[0]!.body!),
        'the second sending is the first, byte for byte',
      ).toBe(true);
      expect(
        errors,
        'an upload accepted the second time reports nothing',
      ).toEqual([]);
      reports.reduce((before, report) => {
        expect(report.bytesUploaded).toBeGreaterThanOrEqual(before);
        return report.bytesUploaded;
      }, 0);
      expect(reports.at(-1)!.bytesUploaded).toBe(reports.at(-1)!.totalBytes);
    });

    for (const [how, options] of [
      ['', {}],
      [', reporting its progress', { onProgress: () => {} }],
    ] as const) {
      test(`given no answer${how}, then 202: it resolves, and the failure is not reported`, async () => {
        // The gateway takes the whole upload, and closes the connection before answering.
        const { url, received } = await gateway(
          (request, response, record, nth) => {
            if (nth === 1) {
              request.socket.destroy();
              return;
            }
            accepts(request, response, record, nth);
          },
        );
        const { content, errors } = contentOf(url);

        await expect(
          content.putBinary(upload(bytes(1024)), { auth: TOKEN, ...options }),
        ).resolves.toEqual({ resourceId: 'uploaded' });

        expect(received).toHaveLength(2);
        const [first, second] = keysOf(received);
        expect(second).toBe(first);
        expect(received[1]!.body!.equals(received[0]!.body!)).toBe(true);
        expect(errors).toEqual([]);
      });
    }

    for (const [status, code] of [
      [400, 'bad-request'],
      [422, 'unprocessable'],
    ] as const) {
      test(`answered ${status}, it is not sent again: a key makes a repeat harmless, not a refused upload acceptable`, async () => {
        const { url, received } = await gateway((_request, response) => {
          response.writeHead(status, { 'content-type': 'application/json' });
          response.end(JSON.stringify({ error: 'refused' }));
        });
        const { content, errors } = contentOf(url);

        const failure = await content
          .putBinary(upload(bytes(1024)), { auth: TOKEN })
          .catch((error: unknown) => error);

        expect(failure).toMatchObject({ name: 'APIError', status, code });
        expect(received).toHaveLength(1);
        expect(errors).toEqual([failure]);
      });
    }

    test("cancelled while it waits to be sent again, it rejects with its caller's reason and is not sent again", async () => {
      let refused = false;
      const { url, received } = await gateway(
        (request, response, record, nth) => {
          unavailable(request, response, record, nth);
          refused = true;
        },
      );
      const { content, errors } = contentOf(url);
      const caller = new AbortController();

      const settled = content
        .putBinary(upload(bytes(1024)), { auth: TOKEN, signal: caller.signal })
        .catch((error: unknown) => error);
      await until('the upload to be refused', () => refused);
      await pause(REQUEST_RETRY_PAUSE_MS / 3);
      caller.abort();

      expect(await settled).toBe(caller.signal.reason);
      await pause(REQUEST_RETRY_PAUSE_MS + 100);
      expect(received).toHaveLength(1);
      expect(
        errors,
        'a cancellation its caller asked for is not a transport failure',
      ).toEqual([]);
    });
  });

  test('a held file that grows after a sending the gateway left unanswered fails the upload as error before it is sent again: one upload has one length, the size it had when it began', async () => {
    const directory = mkdtempSync(join(tmpdir(), 'xynolog-held-'));
    try {
      const path = join(directory, 'held.bin');
      const first = bytes(1024);
      writeFileSync(path, first);
      // The first sending arrives whole and goes unanswered, and the file grows before it is sent again.
      const { url, received } = await gateway((request) => {
        appendFileSync(path, bytes(512));
        request.socket.destroy();
      });
      const { content, errors } = contentOf(url);
      const reports: Report[] = [];

      const failure = await content
        .putBinary(upload(first, await openAsBlob(path)), {
          auth: TOKEN,
          onProgress: (report) => reports.push(report),
        })
        .catch((error: unknown) => error);

      expect(failure).toBeInstanceOf(TransportError);
      expect((failure as TransportError).code).toBe('error');
      expect((failure as Error).cause).toMatchObject({
        name: 'NotReadableError',
      });
      expect(errors).toEqual([failure]);
      await pause(REQUEST_RETRY_PAUSE_MS + 100);
      expect(
        received,
        'the first sending alone is made: the second fails as it opens the file, before its request',
      ).toHaveLength(1);
      expect(reports.length).toBeGreaterThan(0);
      for (const report of reports)
        expect(report.totalBytes, 'the size it had when it began').toBe(
          first.length,
        );
    } finally {
      rmSync(directory, { recursive: true, force: true });
    }
  });
});

describe('an upload of a source the SDK opens, outside a browser', () => {
  test("stating its length, it is sent with the whole body's length, and its progress states the source's", async () => {
    const { url, received } = await gateway(accepts);
    const { content } = contentOf(url);
    const file = bytes(200 * 1024);
    const { source, tally } = counted(file, file.length);
    const reports: Report[] = [];

    await expect(
      content.putBinary(upload(file, source), {
        auth: TOKEN,
        onProgress: (report) => reports.push(report),
      }),
    ).resolves.toEqual({ resourceId: 'uploaded' });

    expect(received[0]!.headers['content-length']).toBe(
      String(received[0]!.bytes),
    );
    expect((await fileOf(received[0]!)).equals(file)).toBe(true);
    expect(reports.at(-1)).toEqual({
      bytesUploaded: file.length,
      totalBytes: file.length,
    });
    expect(tally).toEqual({ opened: 1, released: 1 });
  });

  // protocol/conformance/sdk/wire/upload-unsized-progress.json
  test('stating no length, it is sent chunked, every byte of it, and its progress states no total and reaches all of it', async () => {
    const { url, received } = await gateway(accepts);
    const { content, errors } = contentOf(url);
    const file = bytes(200 * 1024);
    const { source, tally } = counted(file);
    const reports: Report[] = [];

    await expect(
      content.putBinary(upload(file, source), {
        auth: TOKEN,
        onProgress: (report) => reports.push(report),
      }),
    ).resolves.toEqual({ resourceId: 'uploaded' });

    const [sent] = received as [Received];
    expect(sent.headers['content-length']).toBeUndefined();
    expect(sent.headers['transfer-encoding']).toBe('chunked');
    expect((await fileOf(sent)).equals(file)).toBe(true);
    expect(reports.length).toBeGreaterThan(1);
    for (const report of reports)
      expect(report).not.toHaveProperty('totalBytes');
    reports.reduce((before, report) => {
      expect(report.bytesUploaded).toBeGreaterThan(before);
      return report.bytesUploaded;
    }, 0);
    expect(reports.at(-1)!.bytesUploaded).toBe(file.length);
    expect(tally).toEqual({ opened: 1, released: 1 });
    expect(errors).toEqual([]);
  });

  // protocol/conformance/sdk/wire/upload-unsized-unanswered.json
  test('stating no length and given no answer, it opens the source again and sends it once more, whole, with the same key, and reports nothing', async () => {
    const { url, received } = await gateway(
      (request, response, record, nth) => {
        if (nth === 1) {
          request.socket.destroy();
          return;
        }
        accepts(request, response, record, nth);
      },
    );
    const { content, errors } = contentOf(url);
    const file = bytes(64 * 1024 + 7);
    const { source, tally } = counted(file);

    await expect(
      content.putBinary(upload(file, source), { auth: TOKEN }),
    ).resolves.toEqual({ resourceId: 'uploaded' });

    expect(received).toHaveLength(2);
    expect(received[1]!.headers['idempotency-key']).toBe(
      received[0]!.headers['idempotency-key'],
    );
    expect((await fileOf(received[1]!)).equals(file)).toBe(true);
    expect(tally, 'each sending opened it afresh, and released it').toEqual({
      opened: 2,
      released: 2,
    });
    expect(errors).toEqual([]);
  });

  test('refused its credential and sent again with a renewed token, it opens the source again', async () => {
    const { url, received } = await gateway(
      (request, response, record, nth) => {
        if (nth === 1) {
          response.writeHead(401, { 'content-type': 'application/json' });
          response.end(JSON.stringify({ error: 'The token has expired' }));
          return;
        }
        accepts(request, response, record, nth);
      },
    );
    const { content } = contentOf(url, {
      tokenRefresher: async () => 'second',
    });
    const file = bytes(1024);
    const { source, tally } = counted(file, file.length);

    await expect(
      content.putBinary(upload(file, source), { auth: TOKEN }),
    ).resolves.toEqual({ resourceId: 'uploaded' });

    expect(received.map((record) => record.headers.authorization)).toEqual([
      'Bearer first',
      'Bearer second',
    ]);
    expect((await fileOf(received[1]!)).equals(file)).toBe(true);
    expect(tally).toEqual({ opened: 2, released: 2 });
  });

  test('refused before its body is read, the opening is released all the same', async () => {
    const { url } = await gateway((_request, response) => {
      response.writeHead(400, { 'content-type': 'application/json' });
      response.end(JSON.stringify({ error: 'refused' }));
    }, 'answers-first');
    const { content, errors } = contentOf(url);
    const file = bytes(4 * 1024 * 1024);
    const { source, tally } = counted(file, file.length);

    const failure = await content
      .putBinary(upload(file, source), { auth: TOKEN })
      .catch((error: unknown) => error);

    expect(failure).toMatchObject({ name: 'APIError', status: 400 });
    expect(errors).toEqual([failure]);
    expect(tally.released).toBe(tally.opened);
  });

  test('cancelled mid-body, it releases the opening, and is not sent again', async () => {
    const { url, received } = await gateway(accepts, false);
    const { content, errors } = contentOf(url);
    const file = bytes(24 * 1024 * 1024);
    const { source, tally } = counted(file);
    const reports: Report[] = [];
    const caller = new AbortController();

    const settled = content
      .putBinary(upload(file, source), {
        auth: TOKEN,
        onProgress: (report) => reports.push(report),
        signal: caller.signal,
      })
      .catch((error: unknown) => error);
    await until(
      'the upload to arrive and begin',
      () => received.length === 1 && reports.length > 0,
    );
    caller.abort();

    expect(await settled).toBe(caller.signal.reason);
    await until('the opening to be released', () => tally.released === 1);
    expect(tally.opened).toBe(1);
    expect(received).toHaveLength(1);
    expect(errors).toEqual([]);
  });

  test('an upload cancelled while its connection is stalled releases its opening', async () => {
    const { url, stalled } = await stalling();
    const { content, errors } = contentOf(url);
    const file = Buffer.alloc(32 * 1024 * 1024);
    const { source, tally } = counted(file, file.length);
    const caller = new AbortController();

    const settled = content
      .putBinary(upload(file, source), { auth: TOKEN, signal: caller.signal })
      .catch((error: unknown) => error);
    await stalled;
    // Stalled, the sending holds its opening.
    expect(tally).toEqual({ opened: 1, released: 0 });
    caller.abort();

    expect(await settled).toBe(caller.signal.reason);
    await until('the opening to be released', () => tally.released === 1);
    expect(tally.opened).toBe(1);
    expect(errors).toEqual([]);
  });

  /** A source the SDK opens that fails as `fails` says. */
  const failing = (
    fails: 'opened' | 'read',
  ): { source: ByteSource; opened: () => number } => {
    let opened = 0;
    return {
      source: {
        open: () => {
          opened += 1;
          if (fails === 'opened') throw new Error('the disk went away');
          let given = false;
          return new ReadableStream<Uint8Array>({
            pull(controller) {
              if (given) {
                controller.error(new Error('the disk went away'));
                return;
              }
              given = true;
              controller.enqueue(new Uint8Array(1024));
            },
          });
        },
      },
      opened: () => opened,
    };
  };

  for (const fails of ['opened', 'read'] as const) {
    test(`a source that cannot be ${fails} ends the upload with a TransportError coded error, its cause the source's own, reported and not sent again`, async () => {
      const { url, received } = await gateway(() => {});
      const { content, errors } = contentOf(url);
      const { source, opened } = failing(fails);

      const failure = await content
        .putBinary(upload(bytes(0), source), { auth: TOKEN })
        .catch((error: unknown) => error);

      expect(failure).toBeInstanceOf(TransportError);
      expect(failure).toMatchObject({
        code: 'error',
        message: "the upload's source could not be read: the disk went away",
      });
      expect((failure as Error).cause).toEqual(new Error('the disk went away'));
      expect(opened()).toBe(1);
      await pause(REQUEST_RETRY_PAUSE_MS + 100);
      expect(received.length).toBeLessThanOrEqual(1);
      expect(errors).toEqual([failure]);
    });
  }

  for (const [gives, states] of [
    [1024, 1025],
    [1024, 1023],
  ] as const) {
    test(`a source that gives ${gives} bytes and states ${states} ends the upload with a TransportError coded error, reported and not sent again`, async () => {
      const { url, received } = await gateway(() => {});
      const { content, errors } = contentOf(url);
      const file = bytes(gives);
      const { source, tally } = counted(file, states);

      const failure = await content
        .putBinary(upload(file, source), { auth: TOKEN })
        .catch((error: unknown) => error);

      expect(failure).toBeInstanceOf(TransportError);
      expect((failure as TransportError).code).toBe('error');
      expect(tally.opened).toBe(1);
      expect(tally.released).toBe(1);
      await pause(REQUEST_RETRY_PAUSE_MS + 100);
      expect(received.length).toBeLessThanOrEqual(1);
      expect(errors).toEqual([failure]);
    });
  }

  /**
   * A source the SDK opens that never ends, stating `length` if given, and
   * whose opening fails as it is released.
   */
  const unreleasable = (length?: number): ByteSource => {
    const open = (): ReadableStream<Uint8Array> =>
      new ReadableStream<Uint8Array>({
        pull(controller) {
          controller.enqueue(new Uint8Array(16 * 1024));
        },
        cancel() {
          throw new Error('the handle would not close');
        },
      });
    return length === undefined ? { open } : { open, length };
  };

  const RELEASE_FAILED = {
    name: 'TransportError',
    code: 'error',
    message:
      "the upload's source could not be released: the handle would not close",
    cause: new Error('the handle would not close'),
  };

  test('a release that fails after a 2xx changes nothing: the upload resolves with its resource, and the failure is reported', async () => {
    const { url } = await gateway(accepts, 'answers-first');
    const { content, errors } = contentOf(url);

    await expect(
      content.putBinary(upload(bytes(0), unreleasable()), { auth: TOKEN }),
    ).resolves.toEqual({ resourceId: 'uploaded' });

    await until('the release failure to be reported', () => errors.length > 0);
    expect(errors).toHaveLength(1);
    expect(errors[0]).toBeInstanceOf(TransportError);
    expect(errors[0]).toMatchObject(RELEASE_FAILED);
  });

  test('a release that fails after the source failed changes nothing: the upload fails with the source failure, and both are reported', async () => {
    const { url, received } = await gateway(() => {});
    const { content, errors } = contentOf(url);

    const failure = await content
      .putBinary(upload(bytes(0), unreleasable(1024)), { auth: TOKEN })
      .catch((error: unknown) => error);

    expect(failure).toMatchObject({
      code: 'error',
      message:
        "the upload's source could not be read: it gave more bytes than the 1024 it states",
    });
    expect(errors).toHaveLength(2);
    expect(errors).toContain(failure);
    expect(errors).toContainEqual(expect.objectContaining(RELEASE_FAILED));
    await pause(REQUEST_RETRY_PAUSE_MS + 100);
    expect(received.length).toBeLessThanOrEqual(1);
  });

  test('given no answer, then a source that cannot be opened again, it fails with the source failure alone, reported once', async () => {
    const { url, received } = await gateway((request) => {
      request.socket.destroy();
    });
    const { content, errors } = contentOf(url);
    const file = bytes(1024);
    let opened = 0;
    const source: ByteSource = {
      open: () => {
        opened += 1;
        if (opened > 1) throw new Error('the disk went away');
        return byteSourceOf(file).open();
      },
      length: file.length,
    };

    const failure = await content
      .putBinary(upload(file, source), { auth: TOKEN })
      .catch((error: unknown) => error);

    expect(failure).toBeInstanceOf(TransportError);
    expect(failure).toMatchObject({ code: 'error' });
    expect((failure as Error).cause).toEqual(new Error('the disk went away'));
    expect(opened).toBe(2);
    expect(received.length).toBeGreaterThanOrEqual(1);
    expect(errors).toEqual([failure]);
  });

  test('given no answer twice, it fails unavailable, reported once, each opening released', async () => {
    const { url, received } = await gateway((request) => {
      request.socket.destroy();
    });
    const { content, errors } = contentOf(url);
    const file = bytes(1024);
    const { source, tally } = counted(file, file.length);

    const failure = await content
      .putBinary(upload(file, source), { auth: TOKEN })
      .catch((error: unknown) => error);

    expect(failure).toMatchObject({ name: 'APIError', code: 'unavailable' });
    expect(received).toHaveLength(2);
    expect(errors).toEqual([failure]);
    expect(tally).toEqual({ opened: 2, released: 2 });
  });

  for (const [how, length] of [
    ['stating its length', 0],
    ['stating none', undefined],
  ] as const) {
    test(`an empty source, ${how}, is reported once as none sent, and arrives empty`, async () => {
      const { url, received } = await gateway(accepts);
      const { content } = contentOf(url);
      const { source, tally } = counted(bytes(0), length);
      const reports: Report[] = [];

      await expect(
        content.putBinary(upload(bytes(0), source), {
          auth: TOKEN,
          onProgress: (report) => reports.push(report),
        }),
      ).resolves.toEqual({ resourceId: 'uploaded' });

      expect(reports).toEqual([
        length === undefined
          ? { bytesUploaded: 0 }
          : { bytesUploaded: 0, totalBytes: 0 },
      ]);
      expect((await fileOf(received[0]!)).length).toBe(0);
      expect(tally).toEqual({ opened: 1, released: 1 });
    });
  }
});
