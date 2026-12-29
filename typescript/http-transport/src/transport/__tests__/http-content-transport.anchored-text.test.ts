/**
 * A read of a resource's anchored text: what the logs say of it, the refusals
 * that are no answer to it, and a body that stops coming, which a read of a
 * resource's bytes meets too. The SDK conformance suite holds the rest, in
 * `sdk/live/anchored-text-read`; these are what no gateway there says.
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
  type Logger,
  type TransportError,
} from '@xynolog/core';
import { HttpContentTransport } from '../http-content-transport';
import { HttpTransport, type TokenRefresher } from '../http-transport';

const RESOURCE = resourceId('res-1');
const FORMAT = 'application/vnd.xynolog.anchored-text+json';

/** The read of its text, or of its bytes. */
type Read = (content: HttpContentTransport) => Promise<unknown>;
const text: Read = (content) => content.getAnchoredText(RESOURCE);
const bytes: Read = (content) => content.getBinary(RESOURCE);

/** A body that begins, and then ends as `then` ends it, or never. */
const begun = (
  then: (body: ReadableStreamDefaultController<Uint8Array>) => void,
): ReadableStream<Uint8Array> =>
  new ReadableStream({
    start(body) {
      body.enqueue(new TextEncoder().encode('{"error":"None yet","code":'));
      then(body);
    },
  });
const NEVER_ENDS = () => begun(() => {});
/** As a runtime's `fetch` ends one whose connection was lost. */
const BREAKS_OFF = () =>
  begun((body) =>
    queueMicrotask(() => body.error(new TypeError('terminated'))),
  );

/** A read that the gateway answers with `status` and `body`: what it came to, what was reported and logged of it, and what it was asked with. */
async function read(
  status: number,
  body: string | ReadableStream<Uint8Array>,
  of: Read = text,
  tokenRefresher?: TokenRefresher,
) {
  const asked: Request[] = [];
  const failed = vi.fn<Logger['error']>();
  const logger: Logger = {
    debug: () => {},
    info: () => {},
    warn: () => {},
    error: failed,
    child: () => logger,
  };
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
    logger,
    ...(tokenRefresher && { tokenRefresher }),
  });
  const reported: TransportError[] = [];
  transport.errors$.subscribe((failure) => reported.push(failure));
  const came = await of(new HttpContentTransport(transport)).then(
    (answer) => ({ answer }),
    (failure: unknown) => ({ failure }),
  );
  transport.dispose();
  return { ...came, reported, asked, logged: failed.mock.calls };
}

afterEach(() => {
  vi.useRealTimers();
  vi.unstubAllGlobals();
  vi.restoreAllMocks();
});

describe('HttpContentTransport.getAnchoredText', () => {
  it('asks for the text by its media type alone, and logs that it did', async () => {
    vi.stubGlobal('__XYNOLOG_BUS_LOG__', true);
    const written = vi.spyOn(console, 'error').mockImplementation(() => {});
    const { answer, reported, asked, logged } = {
      answer: undefined,
      ...(await read(406, '{"error":"None yet","code":"not-yet"}')),
    };

    expect(answer).toEqual({ kind: 'not-yet' });
    expect(reported).toEqual([]);
    expect(logged).toEqual([]);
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
    'fails, and reports and logs it, where a %i says %s',
    async (status, body, code) => {
      const { failure, reported, logged } = {
        failure: undefined,
        ...(await read(status, body)),
      };
      expect(failure).toMatchObject({ code, status });
      expect(reported).toEqual([failure]);
      expect(logged).toEqual([
        [
          'HTTP Request Failed',
          {
            type: 'http_error',
            url: 'http://gateway.test/resources/res-1',
            method: 'GET',
            status,
            statusText: '',
            error: reported[0]?.message,
          },
        ],
      ]);
    },
  );

  it('waits for the body of a refusal until the request’s deadline and no longer, and then it says nothing', async () => {
    vi.useFakeTimers();
    let settled = false;
    const reading = read(406, NEVER_ENDS()).finally(() => (settled = true));

    await vi.advanceTimersByTimeAsync(
      DEFAULT_TRANSPORT_TIMING.httpRequestTimeoutMs - 1,
    );
    expect(settled).toBe(false);
    await vi.advanceTimersByTimeAsync(1);
    const { failure, reported } = { failure: undefined, ...(await reading) };
    expect(failure).toMatchObject({ code: 'error', status: 406 });
    expect(reported).toEqual([failure]);
  });

  // A transport that can renew its token reads a refusal before the read does,
  // to see whether it refuses the token.
  it('answers and settles as well where the transport can renew its token, which no such refusal asks for', async () => {
    const renew = vi.fn<TokenRefresher>(async () => 'another-token');
    const { answer } = {
      answer: undefined,
      ...(await read(
        406,
        '{"error":"None yet","code":"not-yet"}',
        text,
        renew,
      )),
    };
    expect(answer).toEqual({ kind: 'not-yet' });

    vi.useFakeTimers();
    const reading = read(406, NEVER_ENDS(), text, renew);
    await vi.advanceTimersByTimeAsync(
      2 * DEFAULT_TRANSPORT_TIMING.httpRequestTimeoutMs,
    );
    expect(await reading).toMatchObject({
      failure: { code: 'error', status: 406 },
    });
    expect(renew).not.toHaveBeenCalled();
  });

  it('takes a refusal whose body breaks off as one that says nothing', async () => {
    const { failure, reported } = {
      failure: undefined,
      ...(await read(404, BREAKS_OFF())),
    };
    expect(failure).toMatchObject({ code: 'not-found', status: 404 });
    expect(reported).toEqual([failure]);
  });
});

describe('HttpContentTransport', () => {
  it.each([
    ['anchored text', text],
    ['bytes', bytes],
  ])(
    'fails as unavailable, and reports it, where the %s of a resource stop coming',
    async (_, of) => {
      const { failure, reported } = {
        failure: undefined,
        ...(await read(200, BREAKS_OFF(), of)),
      };
      expect(failure).toMatchObject({ code: 'unavailable', status: 0 });
      expect(reported).toEqual([failure]);
    },
  );
});
