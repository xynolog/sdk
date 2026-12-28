/**
 * A read of a resource's anchored text: what the bus log says of it, and the
 * refusals that are no answer to it. The SDK conformance suite holds the rest,
 * in `sdk/live/anchored-text-read`; these are what no gateway there says.
 *
 * ky is the real one here, and `fetch` is stubbed with the gateway's answer.
 */
import { afterEach, describe, expect, it, vi } from 'vitest';
import { BehaviorSubject } from 'rxjs';
import {
  AccessToken,
  BRIDGED_CHANNELS,
  DEFAULT_TRANSPORT_TIMING,
  baseUrl,
  resourceId,
  type TransportError,
} from '@xynolog/core';
import { HttpContentTransport } from '../http-content-transport';
import { HttpTransport } from '../http-transport';

const RESOURCE = resourceId('res-1');
const FORMAT = 'application/vnd.xynolog.anchored-text+json';

/** A read that the gateway answers with `status` and `body`: what it came to, what was reported of it, and what it was asked with. */
async function read(status: number, body: string) {
  const asked: Request[] = [];
  vi.stubGlobal('fetch', async (input: string | URL | Request) => {
    const request = new Request(input);
    // The stream connects as soon as there is a token, and is held.
    if (request.url.endsWith('/bus/subscribe'))
      return new Promise<Response>(() => {});
    asked.push(request);
    return new Response(body, { status });
  });
  const transport = new HttpTransport({
    baseUrl: baseUrl('http://gateway.test'),
    channels: BRIDGED_CHANNELS,
    token$: new BehaviorSubject<AccessToken | null>(AccessToken('a-token')),
    timing: DEFAULT_TRANSPORT_TIMING,
  });
  const reported: TransportError[] = [];
  transport.errors$.subscribe((failure) => reported.push(failure));
  const came = await new HttpContentTransport(transport)
    .getAnchoredText(RESOURCE)
    .then(
      (answer) => ({ answer }),
      (failure: unknown) => ({ failure }),
    );
  transport.dispose();
  return { ...came, reported, asked };
}

afterEach(() => {
  vi.unstubAllGlobals();
  vi.restoreAllMocks();
});

describe('HttpContentTransport.getAnchoredText', () => {
  it('asks for the text by its media type alone, and logs that it did', async () => {
    vi.stubGlobal('__XYNOLOG_BUS_LOG__', true);
    const written = vi.spyOn(console, 'error').mockImplementation(() => {});
    const { answer, reported, asked } = {
      answer: undefined,
      ...(await read(406, '{"error":"None yet","code":"not-yet"}')),
    };

    expect(answer).toEqual({ kind: 'not-yet' });
    expect(reported).toEqual([]);
    expect(
      asked.map(({ url, headers }) => [url, headers.get('Accept')]),
    ).toEqual([['http://gateway.test/resources/res-1', FORMAT]]);
    expect(written.mock.calls.flat()).toContainEqual({
      resourceId: 'res-1',
      accept: FORMAT,
    });
  });

  // Whatever else refuses it, such as a proxy before the gateway, says nothing
  // of the text.
  it.each([
    [404, 'no such page', 'not-found'],
    [404, '{"error":"No such page"}', 'not-found'],
    [404, '{"error":"No such page","code":"not-yet"}', 'not-found'],
    [406, '{"error":"Not acceptable"}', 'error'],
    [403, '{"error":"Not yours","code":"representation"}', 'forbidden'],
  ])(
    'fails, and reports it, where a %i says %s',
    async (status, body, code) => {
      const { failure, reported } = {
        failure: undefined,
        ...(await read(status, body)),
      };
      expect(failure).toMatchObject({ code, status });
      expect(reported).toEqual([failure]);
    },
  );
});
