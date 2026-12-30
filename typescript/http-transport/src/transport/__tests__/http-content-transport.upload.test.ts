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
import { afterEach, describe, expect, inject, test } from 'vitest';
import {
  BRIDGED_CHANNELS,
  JobAttempt,
  REQUEST_RETRY_PAUSE_MS,
  TransportError,
  AccessToken,
  baseUrl,
  byteSourceOf,
  conversationId,
  givenTextFormats,
  jobId,
  resourceId,
  runId,
  turnId,
  type ByteSource,
  type GivenTextKind,
  type PutBinaryProgress,
  type PutBinaryRequest,
  type PutMessageRequest,
  type PutRepresentationRequest,
  type TransportTiming,
  type XynologError,
  DEFAULT_TRANSPORT_TIMING,
} from '@xynolog/core';
import * as protocolData from '@xynolog/protocol-data';
import { HttpContentTransport } from '../http-content-transport';
import { HttpTransport } from '../http-transport';

interface Received {
  /** Its method and its path, as they arrived. */
  asked: string;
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

/** A refusal that promises recovery, as the gateway sends one. */
const unavailable: Answer = (_request, response) => {
  response.writeHead(503, { 'content-type': 'application/json' });
  response.end(JSON.stringify({ error: 'The Archivist is not answering' }));
};

/** The credential refused, as the gateway refuses one that has expired. */
const expired: Answer = (_request, response) => {
  response.writeHead(401, { 'content-type': 'application/json' });
  response.end(JSON.stringify({ error: 'The token has expired' }));
};

/** The whole upload taken, and the connection closed before any answer. */
const unanswering: Answer = (request) => {
  request.socket.destroy();
};

/** Does `first` to the first request, and accepts each after it. */
const acceptsAfter =
  (first: Answer): Answer =>
  (request, response, received, nth) =>
    (nth === 1 ? first : accepts)(request, response, received, nth);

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
      asked: `${request.method} ${request.url}`,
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

/** An upload's body, as the runtime's own form reads it. */
const formOf = (received: Received): Promise<FormData> =>
  new Response(new Uint8Array(received.body!), {
    headers: { 'content-type': received.headers['content-type']! },
  }).formData();

/** The members of the form Protocol names `schema`, in its order. */
const membersOf = (schema: 'MessageUpload' | 'GivenTextUpload'): string[] => {
  const { properties } = protocolData.schema(
    inject('protocol'),
    `https://xynolog.org/protocol/${schema}.json`,
  ) as { properties: object };
  return Object.keys(properties);
};

/** The head of each of an upload's file parts, as it was sent. */
const headsOf = ({ headers, body }: Received): string[] =>
  body!
    .toString('latin1')
    .split(`--${headers['content-type']!.split('boundary=')[1]!}`)
    .map((part) =>
      Buffer.from(part.slice(0, part.indexOf('\r\n\r\n')), 'latin1').toString(),
    )
    .filter((head) => head.includes('; filename='));

/** Where a file goes, and the filename its part's head states for it: what would end the value, or the line, is written as `%XX`. */
const FILENAMES = [
  ['file://uploads/', ''],
  [
    'file://uploads/a "b"\\c\r\nX-Header: d é.txt',
    'a %22b%22\\c%0D%0AX-Header: d é.txt',
  ],
] as const;

/** Media types that would write a line of their own in a part's head. */
const BROKEN_FORMATS = [
  'image/png\r\nX-Header: d',
  'image/png\r',
  'image/png\n',
];

/** What an upload is refused with whose format is `format`. */
const brokenFormat = (format: string): TransportError =>
  new TransportError(
    `the format of an upload's file holds a line break: ${JSON.stringify(format)}`,
    'error',
  );

/** The bytes of a file part. */
const bytesOf = async (part: FormDataEntryValue | null): Promise<Buffer> =>
  Buffer.from(await (part as File).arrayBuffer());

/** The file an upload's body carries: a new resource's display, or the one added. */
const fileOf = async (received: Received): Promise<Buffer> =>
  bytesOf((await formOf(received)).get('file'));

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

    expect(received[0]!.headers.authorization).toBe('Bearer first');
    const form = await formOf(received[0]!);
    expect(form.get('name')).toBe('Every byte');
    expect(form.get('format')).toBe('image/png');
    expect(form.get('storageUri')).toBe('file://uploads/every-byte.png');
    expect(form.get('language')).toBe('en');
    expect((form.get('file') as File).type).toBe('image/png');
    expect((await bytesOf(form.get('file'))).equals(file)).toBe(true);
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

describe('an upload of several files, outside a browser', () => {
  /** An upload of `display`, and beside it the drawing it was made from and a smaller picture. */
  const withFurther = (
    display: ByteSource,
    drawing: ByteSource,
    thumbnail: ByteSource,
  ): PutBinaryRequest => ({
    ...upload(bytes(0), display),
    representations: [
      {
        file: drawing,
        format: 'application/vnd.apple.drawing',
        rel: 'source',
        storageUri: 'file://uploads/every-byte.drawing',
        language: 'fr',
      },
      {
        file: thumbnail,
        format: 'image/webp',
        rel: 'thumbnail',
        storageUri: 'file://uploads/small/every-byte.webp',
      },
    ],
  });

  test('each further file arrives as its own part, in order, its bytes unchanged, and what is stated of them as one JSON list', async () => {
    const { url, received } = await gateway(accepts);
    const { content } = contentOf(url);
    const [display, drawing, thumbnail] = [
      bytes(200 * 1024),
      bytes(100 * 1024 + 3),
      bytes(7),
    ] as const;

    await expect(
      content.putBinary(
        withFurther(
          new Blob([new Uint8Array(display)]),
          counted(drawing, drawing.length).source,
          byteSourceOf(thumbnail),
        ),
        { auth: TOKEN },
      ),
    ).resolves.toEqual({ resourceId: 'uploaded' });

    const form = await formOf(received[0]!);
    expect((await bytesOf(form.get('file'))).equals(display)).toBe(true);
    const parts = form.getAll('representation') as File[];
    expect(parts.map(({ name, type }) => ({ name, type }))).toEqual([
      { name: 'every-byte.drawing', type: 'application/vnd.apple.drawing' },
      { name: 'every-byte.webp', type: 'image/webp' },
    ]);
    expect((await bytesOf(parts[0]!)).equals(drawing)).toBe(true);
    expect((await bytesOf(parts[1]!)).equals(thumbnail)).toBe(true);
    expect(form.getAll('representationFields')).toHaveLength(1);
    expect(JSON.parse(form.get('representationFields') as string)).toEqual([
      {
        format: 'application/vnd.apple.drawing',
        rel: 'source',
        storageUri: 'file://uploads/every-byte.drawing',
        language: 'fr',
      },
      {
        format: 'image/webp',
        rel: 'thumbnail',
        storageUri: 'file://uploads/small/every-byte.webp',
      },
    ]);
  });

  test("a further file's filename is the last segment of where it goes, and writes nothing else in its part's head", async () => {
    const { url, received } = await gateway(accepts);
    const { content } = contentOf(url);

    await content.putBinary(
      {
        ...upload(bytes(1)),
        representations: FILENAMES.map(([storageUri]) => ({
          file: byteSourceOf(bytes(1)),
          format: 'text/plain',
          rel: 'other',
          storageUri,
        })),
      },
      { auth: TOKEN },
    );

    expect(headsOf(received[0]!)).toEqual([
      '\r\nContent-Disposition: form-data; name="file"; filename="Every byte"\r\nContent-Type: image/png',
      ...FILENAMES.map(
        ([, filename]) =>
          `\r\nContent-Disposition: form-data; name="representation"; filename="${filename}"\r\nContent-Type: text/plain`,
      ),
    ]);
  });

  for (const format of BROKEN_FORMATS) {
    test(`a file whose format is ${JSON.stringify(format)}, the display or a further one, is refused with a TransportError coded error: no source is opened, and nothing is sent`, async () => {
      const { url, received } = await gateway(accepts);
      const { content, errors } = contentOf(url);
      const display = counted(bytes(1024), 1024);
      const further = counted(bytes(7), 7);
      const beside: PutRepresentationRequest = {
        file: further.source,
        format: 'text/plain',
        rel: 'other',
        storageUri: 'file://uploads/beside.txt',
      };
      const request = upload(bytes(0), display.source);

      for (const refused of [
        { ...request, format, representations: [beside] },
        { ...request, representations: [{ ...beside, format }] },
        // A `File` has a type of its own, which its part states; its format is refused all the same.
        { ...request, format, file: new File(['x'], 'x.png') },
      ])
        await expect(
          content.putBinary(refused, { auth: TOKEN }),
        ).rejects.toEqual(brokenFormat(format));

      expect(received).toEqual([]);
      for (const { tally } of [display, further])
        expect(tally).toEqual({ opened: 0, released: 0 });
      expect(errors).toEqual([]);
    });
  }

  test("progress is one count of all the files' bytes, its total the sum of their lengths, and the length stated is the whole body's", async () => {
    const { url, received } = await gateway(accepts);
    const { content } = contentOf(url);
    const [display, drawing, thumbnail] = [
      counted(bytes(200 * 1024), 200 * 1024),
      counted(bytes(100 * 1024), 100 * 1024),
      counted(bytes(0), 0),
    ] as const;
    const reports: Report[] = [];

    await content.putBinary(
      withFurther(display.source, drawing.source, thumbnail.source),
      { auth: TOKEN, onProgress: (report) => reports.push(report) },
    );

    const total = 300 * 1024;
    expect(reports.map((report) => report.totalBytes)).toEqual(
      reports.map(() => total),
    );
    reports.reduce((before, report) => {
      expect(report.bytesUploaded).toBeGreaterThan(before);
      return report.bytesUploaded;
    }, 0);
    expect(
      reports.map((report) => report.bytesUploaded),
      'the count goes on from one file to the next',
    ).toContain(200 * 1024);
    expect(reports.at(-1)!.bytesUploaded).toBe(total);
    expect(received[0]!.headers['content-length']).toBe(
      String(received[0]!.bytes),
    );
    for (const { tally } of [display, drawing, thumbnail])
      expect(tally).toEqual({ opened: 1, released: 1 });
  });

  test('one source that states no length leaves the upload with no total, and it is sent chunked', async () => {
    const { url, received } = await gateway(accepts);
    const { content } = contentOf(url);
    const drawing = bytes(100 * 1024);
    const reports: Report[] = [];

    await content.putBinary(
      withFurther(
        byteSourceOf(bytes(1024)),
        counted(drawing).source,
        byteSourceOf(bytes(7)),
      ),
      { auth: TOKEN, onProgress: (report) => reports.push(report) },
    );

    for (const report of reports)
      expect(report).not.toHaveProperty('totalBytes');
    expect(reports.at(-1)!.bytesUploaded).toBe(1024 + drawing.length + 7);
    expect(received[0]!.headers['content-length']).toBeUndefined();
    expect(received[0]!.headers['transfer-encoding']).toBe('chunked');
  });

  test('files of no bytes are reported once, as none sent', async () => {
    const { url } = await gateway(accepts);
    const { content } = contentOf(url);
    const reports: Report[] = [];

    await content.putBinary(
      withFurther(new Blob([]), new Blob([]), new Blob([])),
      { auth: TOKEN, onProgress: (report) => reports.push(report) },
    );

    expect(reports).toEqual([{ bytesUploaded: 0, totalBytes: 0 }]);
  });

  test('given no answer, it is sent once more: each file opened again, and the same key and bytes', async () => {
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
    const files = [
      counted(bytes(1024), 1024),
      counted(bytes(2048), 2048),
      counted(bytes(5)),
    ] as const;

    await content.putBinary(
      withFurther(files[0].source, files[1].source, files[2].source),
      { auth: TOKEN },
    );

    expect(received).toHaveLength(2);
    expect(received[1]!.headers['idempotency-key']).toBe(
      received[0]!.headers['idempotency-key'],
    );
    expect(received[1]!.body!.equals(received[0]!.body!)).toBe(true);
    for (const { tally } of files)
      expect(tally).toEqual({ opened: 2, released: 2 });
    expect(errors).toEqual([]);
  });

  test('a further file whose source fails as it is read ends the upload with a TransportError coded error, reported and not sent again, and every opening is released', async () => {
    const { url, received } = await gateway(() => {});
    const { content, errors } = contentOf(url);
    const display = counted(bytes(1024), 1024);
    const thumbnail = counted(bytes(7), 7);
    const failing: ByteSource = {
      open: () =>
        new ReadableStream<Uint8Array>({
          pull(controller) {
            controller.error(new Error('the disk went away'));
          },
        }),
    };

    const failure = await content
      .putBinary(withFurther(display.source, failing, thumbnail.source), {
        auth: TOKEN,
      })
      .catch((error: unknown) => error);

    expect(failure).toBeInstanceOf(TransportError);
    expect(failure).toMatchObject({
      code: 'error',
      message: "the upload's source could not be read: the disk went away",
    });
    expect(display.tally).toEqual({ opened: 1, released: 1 });
    expect(thumbnail.tally.released).toBe(thumbnail.tally.opened);
    await pause(REQUEST_RETRY_PAUSE_MS + 100);
    expect(received.length).toBeLessThanOrEqual(1);
    expect(errors).toEqual([failure]);
  });

  for (const [gives, states] of [
    [1024, 1025],
    [1024, 1023],
  ] as const) {
    test(`a further file that gives ${gives} bytes and states ${states} ends the upload with a TransportError coded error, whatever the others give, and every opening is released`, async () => {
      const { url } = await gateway(() => {});
      const { content, errors } = contentOf(url);
      const files = [
        counted(bytes(2048), 2048),
        counted(bytes(gives), states),
        counted(bytes(7), 7),
      ] as const;

      const failure = await content
        .putBinary(
          withFurther(files[0].source, files[1].source, files[2].source),
          { auth: TOKEN },
        )
        .catch((error: unknown) => error);

      expect(failure).toBeInstanceOf(TransportError);
      expect((failure as TransportError).code).toBe('error');
      expect(files[1].tally.opened).toBe(1);
      for (const { tally } of files) expect(tally.released).toBe(tally.opened);
      expect(errors).toEqual([failure]);
    });
  }

  test('cancelled as a further file is sent, it releases every opening', async () => {
    const { url, stalled } = await stalling();
    const { content, errors } = contentOf(url);
    const display = counted(bytes(1024), 1024);
    const drawing = counted(Buffer.alloc(32 * 1024 * 1024));
    const caller = new AbortController();

    const settled = content
      .putBinary(withFurther(display.source, drawing.source, new Blob([])), {
        auth: TOKEN,
        signal: caller.signal,
      })
      .catch((error: unknown) => error);
    await stalled;
    expect(display.tally).toEqual({ opened: 1, released: 1 });
    expect(drawing.tally).toEqual({ opened: 1, released: 0 });
    caller.abort();

    expect(await settled).toBe(caller.signal.reason);
    await until(
      'the opening to be released',
      () => drawing.tally.released === 1,
    );
    expect(errors).toEqual([]);
  });
});

describe('a file added to a resource, outside a browser', () => {
  const RESOURCE = resourceId('res-1');

  /** What the gateway answers of the file added. */
  const ANSWER = {
    representation: {
      mediaType: 'application/vnd.apple.drawing',
      rel: 'source',
      storageUri: 'file://uploads/sketch.drawing',
      checksum: 'a'.repeat(64),
      byteSize: 1024,
    },
  };

  const adds: Answer = (_request, response) => {
    response.writeHead(202, { 'content-type': 'application/json' });
    response.end(JSON.stringify(ANSWER));
  };

  const added = (
    file: ByteSource,
    more: Pick<PutRepresentationRequest, 'language' | 'instrument'> = {},
  ): PutRepresentationRequest => ({
    file,
    format: 'application/vnd.apple.drawing',
    rel: 'source',
    storageUri: 'file://uploads/sketch.drawing',
    ...more,
  });

  test("is POSTed to the resource's representations, its id one segment of the path, and resolves with the representation answered", async () => {
    const { url, received } = await gateway(adds);
    const { content } = contentOf(url);
    const file = bytes(1024);

    // Not a ResourceId: its constructor refuses this. JavaScript does not ask.
    const answer = await content.putRepresentation(
      'what? 100% #1/x' as never,
      added(new Blob([new Uint8Array(file)]), {
        language: 'en',
        instrument: [{ name: 'Apple Pencil' }],
      }),
      { auth: TOKEN },
    );

    expect(answer).toEqual(ANSWER);
    expect(received[0]!.asked).toBe(
      'POST /resources/what%3F%20100%25%20%231%2Fx/representations',
    );
    expect(received[0]!.headers.authorization).toBe('Bearer first');
    const form = await formOf(received[0]!);
    expect([...form.keys()].sort()).toEqual([
      'file',
      'format',
      'instrument',
      'language',
      'rel',
      'storageUri',
    ]);
    expect(form.get('format')).toBe('application/vnd.apple.drawing');
    expect(form.get('rel')).toBe('source');
    expect(form.get('storageUri')).toBe('file://uploads/sketch.drawing');
    expect(form.get('language')).toBe('en');
    expect(form.get('instrument')).toBe('[{"name":"Apple Pencil"}]');
    const part = form.get('file') as File;
    expect({ name: part.name, type: part.type }).toEqual({
      name: 'sketch.drawing',
      type: 'application/vnd.apple.drawing',
    });
    expect((await bytesOf(part)).equals(file)).toBe(true);
  });

  for (const [storageUri, filename] of FILENAMES) {
    test(`that goes to ${JSON.stringify(storageUri)} has a filename that writes nothing else in its part's head`, async () => {
      const { url, received } = await gateway(adds);
      const { content } = contentOf(url);

      await content.putRepresentation(
        RESOURCE,
        { ...added(new Blob(['x'])), storageUri },
        { auth: TOKEN },
      );

      expect(headsOf(received[0]!)).toEqual([
        `\r\nContent-Disposition: form-data; name="file"; filename="${filename}"\r\nContent-Type: application/vnd.apple.drawing`,
      ]);
    });
  }

  for (const format of BROKEN_FORMATS) {
    test(`whose format is ${JSON.stringify(format)} is refused with a TransportError coded error: its source is not opened, and nothing is sent`, async () => {
      const { url, received } = await gateway(adds);
      const { content, errors } = contentOf(url);
      const { source, tally } = counted(bytes(1024), 1024);

      await expect(
        content.putRepresentation(
          RESOURCE,
          { ...added(source), format },
          { auth: TOKEN },
        ),
      ).rejects.toEqual(brokenFormat(format));

      expect(received).toEqual([]);
      expect(tally).toEqual({ opened: 0, released: 0 });
      expect(errors).toEqual([]);
    });
  }

  test('sends no language and no instrument where none is stated', async () => {
    const { url, received } = await gateway(adds);
    const { content } = contentOf(url);

    await content.putRepresentation(RESOURCE, added(new Blob(['x'])), {
      auth: TOKEN,
    });

    const form = await formOf(received[0]!);
    expect(form.has('language')).toBe(false);
    expect(form.has('instrument')).toBe(false);
  });

  test('reports its progress, of the length its source states', async () => {
    const { url, received } = await gateway(adds);
    const { content } = contentOf(url);
    const file = bytes(200 * 1024);
    const { source, tally } = counted(file, file.length);
    const reports: Report[] = [];

    await content.putRepresentation(RESOURCE, added(source), {
      auth: TOKEN,
      onProgress: (report) => reports.push(report),
    });

    expect(reports.length).toBeGreaterThan(1);
    expect(reports.at(-1)).toEqual({
      bytesUploaded: file.length,
      totalBytes: file.length,
    });
    expect(received[0]!.headers['content-length']).toBe(
      String(received[0]!.bytes),
    );
    expect(tally).toEqual({ opened: 1, released: 1 });
  });

  test('given no answer, it is sent once more with the same key and bytes, and reports nothing', async () => {
    const { url, received } = await gateway(
      (request, response, record, nth) => {
        if (nth === 1) {
          request.socket.destroy();
          return;
        }
        adds(request, response, record, nth);
      },
    );
    const { content, errors } = contentOf(url);
    const { source, tally } = counted(bytes(1024), 1024);

    await expect(
      content.putRepresentation(RESOURCE, added(source), { auth: TOKEN }),
    ).resolves.toEqual(ANSWER);

    expect(received).toHaveLength(2);
    expect(received[0]!.headers['idempotency-key']).toEqual(expect.any(String));
    expect(received[1]!.headers['idempotency-key']).toBe(
      received[0]!.headers['idempotency-key'],
    );
    expect(received[1]!.body!.equals(received[0]!.body!)).toBe(true);
    expect(tally).toEqual({ opened: 2, released: 2 });
    expect(errors).toEqual([]);
  });

  test('refused its credential, it is sent again with a renewed token and the same key', async () => {
    const { url, received } = await gateway(
      (request, response, record, nth) => {
        if (nth === 1) {
          response.writeHead(401, { 'content-type': 'application/json' });
          response.end(JSON.stringify({ error: 'The token has expired' }));
          return;
        }
        adds(request, response, record, nth);
      },
    );
    const { content, errors } = contentOf(url, {
      tokenRefresher: async () => 'second',
    });

    await expect(
      content.putRepresentation(RESOURCE, added(new Blob(['x'])), {
        auth: TOKEN,
      }),
    ).resolves.toEqual(ANSWER);

    expect(received.map((record) => record.headers.authorization)).toEqual([
      'Bearer first',
      'Bearer second',
    ]);
    expect(received[1]!.headers['idempotency-key']).toBe(
      received[0]!.headers['idempotency-key'],
    );
    expect(errors).toEqual([]);
  });

  test('refused, it fails as the refusal says, reported once and not sent again', async () => {
    const { url, received } = await gateway((_request, response) => {
      response.writeHead(404, { 'content-type': 'application/json' });
      response.end(JSON.stringify({ error: 'Resource not found' }));
    });
    const { content, errors } = contentOf(url);

    const failure = await content
      .putRepresentation(RESOURCE, added(new Blob(['x'])), { auth: TOKEN })
      .catch((error: unknown) => error);

    expect(failure).toMatchObject({
      name: 'APIError',
      code: 'not-found',
      status: 404,
    });
    expect(received).toHaveLength(1);
    expect(errors).toEqual([failure]);
  });

  test('answered with what is no representation, it is refused as the answer it is not', async () => {
    const { url } = await gateway(accepts);
    const { content, errors } = contentOf(url);

    const failure = await content
      .putRepresentation(RESOURCE, added(new Blob(['x'])), { auth: TOKEN })
      .catch((error: unknown) => error);

    expect(failure).toMatchObject({
      name: 'APIError',
      code: 'error',
      message:
        'POST /resources/res-1/representations answered what is not its declared body: it has no `representation`',
    });
    expect(errors).toEqual([failure]);
  });
});

describe("a file's anchored text added to its resource, outside a browser", () => {
  const RESOURCE = resourceId('res-1');
  const PACKED = 'application/vnd.xynolog.anchored-text+json';
  const READ_FROM = 'c0ffee';
  const ANSWER = {
    representation: {
      mediaType: PACKED,
      checksum: 'a'.repeat(64),
      rel: 'anchored-text',
      contentChecksum: READ_FROM,
    },
  };
  const adds: Answer = (_request, response) => {
    response.writeHead(201, { 'content-type': 'application/json' });
    response.end(JSON.stringify(ANSWER));
  };

  test("is POSTed to the resource's representations as what every anchored text is, with every member of its schema, and resolves with the representation answered", async () => {
    const { url, received } = await gateway(adds);
    const { content } = contentOf(url);
    const file = bytes(1024);

    const answer = await content.putAnchoredText(
      RESOURCE,
      {
        // What the file calls itself says nothing of what is sent.
        file: new File([new Uint8Array(file)], 'scan.json', {
          type: 'application/json',
        }),
        contentChecksum: READ_FROM,
        replaces: 'abad1dea',
        jobId: jobId('job-1'),
        attempt: JobAttempt(2),
        language: 'en',
        instrument: [{ name: 'tesseract', version: '5' }],
      },
      { auth: TOKEN },
    );

    expect(answer).toEqual(ANSWER);
    expect(received[0]!.asked).toBe('POST /resources/res-1/representations');
    expect(received[0]!.headers.authorization).toBe('Bearer first');
    expect(received[0]!.headers['idempotency-key']).toEqual(expect.any(String));
    const form = await formOf(received[0]!);
    const { file: part, ...stated } = Object.fromEntries(form.entries());
    expect(stated).toEqual({
      format: PACKED,
      rel: 'anchored-text',
      contentChecksum: READ_FROM,
      replaces: 'abad1dea',
      jobId: 'job-1',
      attempt: '2',
      language: 'en',
      instrument: '[{"name":"tesseract","version":"5"}]',
    });
    const sent = part as File;
    expect({ name: sent.name, type: sent.type }).toEqual({
      name: 'anchored-text',
      type: PACKED,
    });
    expect((await bytesOf(sent)).equals(file)).toBe(true);
  });

  test('sends nothing of what is not stated, and an empty language is none', async () => {
    const { url, received } = await gateway(adds);
    const { content } = contentOf(url);

    await content.putAnchoredText(
      RESOURCE,
      { file: new Blob(['x']), contentChecksum: READ_FROM, language: '' },
      { auth: TOKEN },
    );

    expect([...(await formOf(received[0]!)).keys()].sort()).toEqual([
      'contentChecksum',
      'file',
      'format',
      'rel',
    ]);
  });
});

describe('a message put to its turn, outside a browser', () => {
  const TALK = conversationId('c-1');
  const TURN = turnId('t-2');

  const said = (
    file: ByteSource,
    more: Partial<PutMessageRequest> = {},
  ): PutMessageRequest => ({
    name: 'In the hills',
    file,
    format: 'text/markdown',
    ...more,
  });

  test("is PUT to the turn's own path, each id one segment of it, with no key and every member of its schema, and resolves with the resource it is", async () => {
    const { url, received } = await gateway(accepts);
    const { content } = contentOf(url);
    const file = bytes(1024);

    // Not ids: their constructors refuse these. JavaScript does not ask.
    const answer = await content.putMessage(
      'what? 100% #1/x' as never,
      'a turn/{turnId}' as never,
      said(new Blob([new Uint8Array(file)]), {
        priorTurnId: turnId('t-1'),
        runId: runId('run-1'),
        instrument: [{ name: 'gemma3:27b', settings: { temperature: 0.7 } }],
      }),
      { auth: TOKEN },
    );

    expect(answer).toEqual({ resourceId: 'uploaded' });
    expect(received[0]!.asked).toBe(
      'PUT /conversations/what%3F%20100%25%20%231%2Fx/turns/a%20turn%2F%7BturnId%7D',
    );
    expect(received[0]!.headers.authorization).toBe('Bearer first');
    expect(received[0]!.headers).not.toHaveProperty('idempotency-key');
    const form = await formOf(received[0]!);
    expect([...form.keys()]).toEqual(membersOf('MessageUpload'));
    expect(form.get('name')).toBe('In the hills');
    expect(form.get('format')).toBe('text/markdown');
    expect(form.get('priorTurnId')).toBe('t-1');
    expect(form.get('runId')).toBe('run-1');
    expect(form.get('instrument')).toBe(
      '[{"name":"gemma3:27b","settings":{"temperature":0.7}}]',
    );
    expect((await fileOf(received[0]!)).equals(file)).toBe(true);
  });

  test("a first turn's states no turn before it, no run and no instrument", async () => {
    const { url, received } = await gateway(accepts);
    const { content } = contentOf(url);

    await content.putMessage(TALK, TURN, said(new Blob(['x'])), {
      auth: TOKEN,
    });

    expect([...(await formOf(received[0]!)).keys()]).toEqual([
      'name',
      'file',
      'format',
    ]);
  });

  for (const [what, file] of [
    ['a source', byteSourceOf(new Uint8Array(4))],
    [
      'a File, which has a name and a type of its own',
      new File(['x'], 'own.txt', { type: 'text/plain' }),
    ],
  ] as const) {
    test(`of ${what} has a file part named by the message's name, which writes nothing else in its head, of the format it states`, async () => {
      const { url, received } = await gateway(accepts);
      const { content } = contentOf(url);

      await content.putMessage(
        TALK,
        TURN,
        said(file, { name: 'a "b"\\c\r\nX-Header: d é' }),
        { auth: TOKEN },
      );

      expect(headsOf(received[0]!)).toEqual([
        '\r\nContent-Disposition: form-data; name="file"; filename="a %22b%22\\c%0D%0AX-Header: d é"\r\nContent-Type: text/markdown',
      ]);
    });
  }

  for (const format of BROKEN_FORMATS) {
    test(`whose format is ${JSON.stringify(format)} is refused with a TransportError coded error: its source is not opened, and nothing is sent`, async () => {
      const { url, received } = await gateway(accepts);
      const { content, errors } = contentOf(url);
      const { source, tally } = counted(bytes(1024), 1024);

      await expect(
        content.putMessage(TALK, TURN, said(source, { format }), {
          auth: TOKEN,
        }),
      ).rejects.toEqual(brokenFormat(format));

      expect(received).toEqual([]);
      expect(tally).toEqual({ opened: 0, released: 0 });
      expect(errors).toEqual([]);
    });
  }

  for (const [how, first, tokens] of [
    ['answered 503', unavailable, ['Bearer first', 'Bearer first']],
    ['given no answer', unanswering, ['Bearer first', 'Bearer first']],
    ['refused its credential', expired, ['Bearer first', 'Bearer second']],
  ] as const) {
    test(`${how}, it is sent once more to the same turn, with no key and the same fields and bytes, and reports nothing`, async () => {
      const { url, received } = await gateway(acceptsAfter(first));
      const { content, errors } = contentOf(url, {
        tokenRefresher: async () => 'second',
      });
      const { source, tally } = counted(bytes(200 * 1024), 200 * 1024);
      const reports: Report[] = [];

      await expect(
        content.putMessage(TALK, TURN, said(source), {
          auth: TOKEN,
          onProgress: (report) => reports.push(report),
        }),
      ).resolves.toEqual({ resourceId: 'uploaded' });

      expect(received.map(({ asked }) => asked)).toEqual([
        'PUT /conversations/c-1/turns/t-2',
        'PUT /conversations/c-1/turns/t-2',
      ]);
      expect(received.map(({ headers }) => headers.authorization)).toEqual(
        tokens,
      );
      for (const { headers } of received)
        expect(headers).not.toHaveProperty('idempotency-key');
      expect(received[1]!.body!.equals(received[0]!.body!)).toBe(true);
      expect(tally).toEqual({ opened: 2, released: 2 });
      expect(errors).toEqual([]);
      expect(reports.at(-1)).toEqual({
        bytesUploaded: 200 * 1024,
        totalBytes: 200 * 1024,
      });
    });
  }

  test('of a turn that is recorded otherwise is refused, reported once and not sent again', async () => {
    const { url, received } = await gateway((_request, response) => {
      response.writeHead(422, { 'content-type': 'application/json' });
      response.end(
        JSON.stringify({
          error: 'Another turn is recorded under this id: t-2',
        }),
      );
    });
    const { content, errors } = contentOf(url);

    const failure = await content
      .putMessage(TALK, TURN, said(new Blob(['x'])), { auth: TOKEN })
      .catch((error: unknown) => error);

    expect(failure).toMatchObject({ code: 'unprocessable', status: 422 });
    expect(received).toHaveLength(1);
    expect(errors).toEqual([failure]);
  });
});

describe('a text a model is given, outside a browser', () => {
  for (const [madeAs, format] of Object.entries(givenTextFormats) as [
    GivenTextKind,
    string,
  ][]) {
    for (const [what, file] of [
      ['a source', byteSourceOf(new Uint8Array(4))],
      [
        'a File, which has a name and a type of its own',
        new File(['x'], 'own.md', { type: 'text/markdown' }),
      ],
    ] as const) {
      test(`${madeAs}, of ${what}: POSTed with no key and every member of its schema, its file part named ${madeAs} and of ${format}`, async () => {
        const { url, received } = await gateway(accepts);
        const { content } = contentOf(url);

        await expect(
          content.putGivenText({ madeAs, file }, { auth: TOKEN }),
        ).resolves.toEqual({ resourceId: 'uploaded' });

        expect(received[0]!.asked).toBe('POST /given-texts');
        expect(received[0]!.headers).not.toHaveProperty('idempotency-key');
        const form = await formOf(received[0]!);
        expect([...form.keys()]).toEqual(membersOf('GivenTextUpload'));
        expect(form.get('madeAs')).toBe(madeAs);
        expect(headsOf(received[0]!)).toEqual([
          `\r\nContent-Disposition: form-data; name="file"; filename="${madeAs}"\r\nContent-Type: ${format}`,
        ]);
      });
    }
  }

  for (const [how, first] of [
    ['answered 503', unavailable],
    ['given no answer', unanswering],
  ] as const) {
    test(`${how}, it fails as unavailable, reported once, and is not sent again: nothing says a repeat is the same upload`, async () => {
      const { url, received } = await gateway(acceptsAfter(first));
      const { content, errors } = contentOf(url, {
        tokenRefresher: async () => 'second',
      });
      const { source, tally } = counted(bytes(1024), 1024);

      const failure = await content
        .putGivenText({ madeAs: 'instructions', file: source }, { auth: TOKEN })
        .catch((error: unknown) => error);

      expect(failure).toMatchObject({ name: 'APIError', code: 'unavailable' });
      await pause(REQUEST_RETRY_PAUSE_MS + 100);
      expect(received).toHaveLength(1);
      expect(tally).toEqual({ opened: 1, released: 1 });
      expect(errors).toEqual([failure]);
    });
  }

  test('refused its credential, it is sent again with a renewed token, no key, and the same fields and bytes', async () => {
    const { url, received } = await gateway(acceptsAfter(expired));
    const { content, errors } = contentOf(url, {
      tokenRefresher: async () => 'second',
    });
    const { source, tally } = counted(bytes(1024), 1024);

    await expect(
      content.putGivenText(
        { madeAs: 'instructions', file: source },
        { auth: TOKEN },
      ),
    ).resolves.toEqual({ resourceId: 'uploaded' });

    expect(received.map(({ headers }) => headers.authorization)).toEqual([
      'Bearer first',
      'Bearer second',
    ]);
    for (const { headers } of received)
      expect(headers).not.toHaveProperty('idempotency-key');
    expect(received[1]!.body!.equals(received[0]!.body!)).toBe(true);
    expect(tally).toEqual({ opened: 2, released: 2 });
    expect(errors).toEqual([]);
  });
});
