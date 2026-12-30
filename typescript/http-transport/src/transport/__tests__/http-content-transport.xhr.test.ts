/**
 * The upload path a browser page takes: each of `HttpContentTransport`'s
 * uploads through `XMLHttpRequest`, wherever there is one. Where there is none the
 * upload goes through the transport's `fetch`, and
 * `http-content-transport.upload.test.ts` holds that against a real server;
 * `http-transport.http-paths.test.ts` holds the form's shape.
 *
 * We stub `globalThis.XMLHttpRequest` with a fake that exposes the same
 * event surface (`upload.onprogress`, `onload`, `onerror`) and lets each
 * test drive the lifecycle deterministically.
 */

import util from 'node:util';
import { describe, test, expect, beforeEach, afterEach, vi } from 'vitest';
import {
  BRIDGED_CHANNELS,
  JobAttempt,
  REQUEST_RETRY_PAUSE_MS,
  TransportError,
  baseUrl,
  byteSourceOf,
  conversationId,
  jobId,
  resourceId,
  turnId,
  DEFAULT_TRANSPORT_TIMING,
  type ByteSource,
  type PutBinaryRequest,
} from '@xynolog/core';
import type { KyInstance } from 'ky';

vi.mock('ky', () => ({
  default: { create: vi.fn() },
}));

import ky from 'ky';
import { HttpTransport } from '../http-transport';
import { APIError } from '../api-error';
import { HttpContentTransport } from '../http-content-transport';
import { BehaviorSubject } from 'rxjs';

// The transport is constructed with a live token, so its bus actor
// auto-starts and would otherwise issue a REAL /bus/subscribe fetch. This
// suite is about the XHR upload path only — park the SSE fetch on a
// never-resolving promise.
vi.stubGlobal(
  'fetch',
  vi.fn(() => new Promise(() => {})),
);

class FakeXHR {
  static instances: FakeXHR[] = [];

  // Public surface mirroring the parts the upload path uses.
  upload = { onprogress: null as ((e: ProgressEvent) => void) | null };
  onload: (() => void) | null = null;
  onerror: (() => void) | null = null;

  status = 0;
  statusText = '';
  responseText = '';
  /** The response's headers, by lower-case name: none unless a test gives one. */
  responseHeaders: Record<string, string> = {};
  getResponseHeader(name: string): string | null {
    return this.responseHeaders[name.toLowerCase()] ?? null;
  }

  // Captured by the fake so tests can assert on them.
  openCalls: Array<{ method: string; url: string }> = [];
  setRequestHeaderCalls: Array<{ name: string; value: string }> = [];
  sendCalls: unknown[] = [];
  abortCalled = 0;

  constructor() {
    FakeXHR.instances.push(this);
  }

  open(method: string, url: string): void {
    this.openCalls.push({ method, url });
  }
  setRequestHeader(name: string, value: string): void {
    this.setRequestHeaderCalls.push({ name, value });
  }
  send(body: unknown): void {
    this.sendCalls.push(body);
  }
  abort(): void {
    this.abortCalled++;
  }

  // Test helpers — fire the lifecycle events explicitly.
  fireProgress(loaded: number, total: number, lengthComputable = true): void {
    this.upload.onprogress?.({
      loaded,
      total,
      lengthComputable,
    } as ProgressEvent);
  }
  fireSuccess(status: number, body: unknown): void {
    this.status = status;
    this.statusText = 'OK';
    this.responseText = JSON.stringify(body);
    this.onload?.();
  }
  fireFailure(status: number, statusText: string, body: unknown): void {
    this.status = status;
    this.statusText = statusText;
    this.responseText = typeof body === 'string' ? body : JSON.stringify(body);
    this.onload?.();
  }
  fireNetworkError(): void {
    this.onerror?.();
  }
}

const testBaseUrl = baseUrl('http://test.example.com');

/** The form `xhr` sent, as the runtime's own form reads it. */
async function formOf(xhr: FakeXHR): Promise<FormData> {
  const type = xhr.setRequestHeaderCalls.find(
    (h) => h.name === 'Content-Type',
  )?.value;
  return new Response(xhr.sendCalls[0] as Blob, {
    headers: { 'content-type': type! },
  }).formData();
}

/** How many of the bytes `xhr` sent come before `file`'s, which they hold once. */
async function beforeFile(xhr: FakeXHR, file: string): Promise<number> {
  const text = await (xhr.sendCalls[0] as Blob).text();
  return new TextEncoder().encode(text.slice(0, text.indexOf(file))).byteLength;
}

/** `xhr` says it has sent `sent` of `file`'s bytes, and all the form's before them. */
async function fireFileProgress(
  xhr: FakeXHR,
  file: string,
  sent: number,
): Promise<void> {
  const before = await beforeFile(xhr, file);
  xhr.fireProgress(before + sent, (xhr.sendCalls[0] as Blob).size);
}

/** A hundred bytes, which no form's own bytes hold. */
const HUNDRED = 'x'.repeat(100);

function makeTransportAndContent(
  tokenRefresher?: () => Promise<string | null>,
) {
  const mockKy: Partial<KyInstance> = {
    post: vi.fn(),
    get: vi.fn(),
    extend: vi.fn(() => mockKy as KyInstance),
  };
  vi.mocked(ky.create).mockReturnValue(mockKy as KyInstance);

  const token$ = new BehaviorSubject<string | null>('test-token-abc');
  const transport = new HttpTransport({
    baseUrl: testBaseUrl,
    channels: BRIDGED_CHANNELS,
    token$: token$ as never,
    ...(tokenRefresher ? { tokenRefresher } : {}),
    timing: DEFAULT_TRANSPORT_TIMING,
  });
  const content = new HttpContentTransport(transport);
  return { transport, content, mockKy, token$ };
}

describe('HttpContentTransport.putBinary — XHR path', () => {
  let originalXHR: typeof globalThis.XMLHttpRequest;

  beforeEach(() => {
    originalXHR = globalThis.XMLHttpRequest;
    FakeXHR.instances = [];
    (
      globalThis as unknown as { XMLHttpRequest: typeof FakeXHR }
    ).XMLHttpRequest = FakeXHR;
  });

  afterEach(() => {
    globalThis.XMLHttpRequest = originalXHR;
    vi.clearAllMocks();
  });

  test('a token the browser will not carry: the upload got no answer, said by the kind of error and in none of the token', async () => {
    // A browser refuses a header value that is none, in words that say the value. This stand-in refuses as one does.
    const carried = 'eyJhbGciOiJSUzI1NiJ9.eyJuIjo3fQ.c2lnbmF0dXJl';
    class RefusingXHR extends FakeXHR {
      override setRequestHeader(name: string, value: string): void {
        if (name === 'Authorization') {
          throw new DOMException(
            `Failed to execute 'setRequestHeader' on 'XMLHttpRequest': '${value}' is not a valid HTTP header field value.`,
            'SyntaxError',
          );
        }
        super.setRequestHeader(name, value);
      }
    }
    (
      globalThis as unknown as { XMLHttpRequest: typeof FakeXHR }
    ).XMLHttpRequest = RefusingXHR;
    const { transport, content, token$ } = makeTransportAndContent();
    token$.next(`one line\nand ${carried}`);
    const reported: unknown[] = [];
    transport.errors$.subscribe((error) => reported.push(error));

    const failure: unknown = await content
      .putBinary(
        {
          name: 'a note',
          file: new Blob(['a note']),
          format: 'text/plain',
          storageUri: 'file://a-note.txt',
        },
        { onProgress: vi.fn() },
      )
      .catch((e: unknown) => e);

    expect(util.inspect(failure, { depth: 6 })).not.toContain(
      carried.slice(0, 6),
    );
    expect(failure).toMatchObject({
      name: 'APIError',
      code: 'unavailable',
      message: 'POST /resources got no answer: SyntaxError',
    });
    expect(reported).toEqual([failure]);
    expect(FakeXHR.instances[0]!.sendCalls).toEqual([]);
  });

  test('sends the cited job and its attempt as form fields, beside the other provenance fields', async () => {
    // The form names a fixed list of fields (upload-form.ts), so a new one is
    // dropped silently unless it is named there. `jobId` and `attempt` are how a
    // worker's create reaches the gateway route that forwards them onto
    // yield:create.
    const { content } = makeTransportAndContent();

    const promise = content.putBinary(
      {
        name: 'gen.md',
        file: new Blob(['generated']),
        format: 'text/markdown',
        storageUri: 'file://gen.md',
        sourceResourceId: resourceId('res-source'),
        jobId: jobId('job-42'),
        attempt: JobAttempt(3),
      },
      { onProgress: vi.fn() },
    );

    const sent = await formOf(FakeXHR.instances[0]!);
    expect(sent.get('jobId')).toBe('job-42');
    expect(sent.get('attempt')).toBe('3');
    expect(sent.get('sourceResourceId')).toBe('res-source');

    FakeXHR.instances[0]!.fireSuccess(201, { resourceId: 'new-res-2' });
    await expect(promise).resolves.toEqual({ resourceId: 'new-res-2' });
  });

  test("refuses a format that would write a line of its own in its file's part, and makes no request", async () => {
    const { content } = makeTransportAndContent();

    await expect(
      content.putBinary({
        name: 'a',
        file: new Blob(['a']),
        format: 'text/plain\r\nX-Header: d',
        storageUri: 'file://a',
      }),
    ).rejects.toMatchObject({ name: 'TransportError', code: 'error' });

    expect(FakeXHR.instances).toEqual([]);
  });

  test('sends a held source through XMLHttpRequest as it is, asked for progress or not', async () => {
    const { content } = makeTransportAndContent();

    const promise = content.putBinary({
      name: 'doc.md',
      file: new Blob(['hello world']),
      format: 'text/markdown',
      storageUri: 'file://docs/doc.md',
    });

    expect(FakeXHR.instances).toHaveLength(1);
    const xhr = FakeXHR.instances[0]!;
    expect(xhr.openCalls).toEqual([
      { method: 'POST', url: `${testBaseUrl}/resources` },
    ]);
    expect(xhr.sendCalls).toHaveLength(1);

    xhr.fireSuccess(201, { resourceId: 'new-res-1' });
    await expect(promise).resolves.toEqual({ resourceId: 'new-res-1' });
  });

  test("reports the source's bytes sent, of its length: never the form's around them", async () => {
    const { content } = makeTransportAndContent();
    const onProgress = vi.fn();

    const promise = content.putBinary(
      {
        name: 'a',
        file: new Blob([HUNDRED]),
        format: 'text/plain',
        storageUri: 'file://a',
      },
      { onProgress },
    );

    const xhr = FakeXHR.instances[0]!;
    const before = await beforeFile(xhr, HUNDRED);
    const size = (xhr.sendCalls[0] as Blob).size;
    xhr.fireProgress(before - 1, size);
    xhr.fireProgress(before + 40, size);
    xhr.fireProgress(before + 100, size);
    xhr.fireProgress(size, size);

    expect(onProgress.mock.calls.map(([report]) => report)).toEqual([
      { bytesUploaded: 40, totalBytes: 100 },
      { bytesUploaded: 100, totalBytes: 100 },
    ]);

    xhr.fireSuccess(201, { resourceId: 'r' });
    await promise;
  });

  test('reads a source it opens into a Blob, opened afresh for each sending, and reports no total where it states no length', async () => {
    const { content } = makeTransportAndContent();
    const progress: unknown[] = [];
    let opened = 0;
    const file = byteSourceOf(new TextEncoder().encode(HUNDRED));

    const promise = content.putBinary(
      {
        name: 'a',
        file: {
          open: () => {
            opened += 1;
            return file.open();
          },
        },
        format: 'text/plain',
        storageUri: 'file://a',
      },
      { onProgress: (report) => progress.push(report) },
    );

    await vi.waitFor(() => expect(FakeXHR.instances).toHaveLength(1));
    const first = FakeXHR.instances[0]!;
    expect((await formOf(first)).get('file')).toBeInstanceOf(Blob);
    await fireFileProgress(first, HUNDRED, 60);
    vi.useFakeTimers();
    try {
      first.fireNetworkError();
      await vi.advanceTimersByTimeAsync(REQUEST_RETRY_PAUSE_MS);
      await vi.waitFor(() => expect(FakeXHR.instances).toHaveLength(2));
      const second = FakeXHR.instances[1]!;
      expect(await (second.sendCalls[0] as Blob).text()).toBe(
        await (first.sendCalls[0] as Blob).text(),
      );
      await fireFileProgress(second, HUNDRED, 100);
      second.fireSuccess(202, { resourceId: 'r' });

      await expect(promise).resolves.toEqual({ resourceId: 'r' });
      expect(opened).toBe(2);
      expect(progress).toEqual([{ bytesUploaded: 60 }, { bytesUploaded: 100 }]);
    } finally {
      vi.useRealTimers();
    }
  });

  test('cancelled while it reads a source it opens, it releases the opening and sends nothing', async () => {
    const { content, transport } = makeTransportAndContent();
    const errors: unknown[] = [];
    transport.errors$.subscribe((e) => errors.push(e));
    let released = false;
    const caller = new AbortController();

    const promise = content.putBinary(
      {
        name: 'a',
        file: {
          open: () =>
            new ReadableStream<Uint8Array>({
              pull: () => new Promise(() => {}),
              cancel: () => {
                released = true;
              },
            }),
        },
        format: 'text/plain',
        storageUri: 'file://a',
      },
      { signal: caller.signal },
    );
    caller.abort();

    expect(await promise.catch((e: unknown) => e)).toBe(caller.signal.reason);
    await vi.waitFor(() => expect(released).toBe(true));
    expect(FakeXHR.instances).toEqual([]);
    expect(errors).toEqual([]);
  });

  test('an empty source is reported once, as none sent, before it resolves', async () => {
    const { content } = makeTransportAndContent();
    const progress: unknown[] = [];

    const promise = content.putBinary(
      {
        name: 'a',
        file: new Blob([]),
        format: 'text/plain',
        storageUri: 'file://a',
      },
      { onProgress: (report) => progress.push(report) },
    );
    const xhr = FakeXHR.instances[0]!;
    xhr.fireProgress(10, (xhr.sendCalls[0] as Blob).size);
    xhr.fireSuccess(202, { resourceId: 'r' });

    await expect(promise).resolves.toEqual({ resourceId: 'r' });
    expect(progress).toEqual([{ bytesUploaded: 0, totalBytes: 0 }]);
  });

  test('answered, it says every byte of its source sent, where the browser said less', async () => {
    const { content } = makeTransportAndContent();
    const progress: unknown[] = [];

    const promise = content.putBinary(
      {
        name: 'a',
        file: new Blob([HUNDRED]),
        format: 'text/plain',
        storageUri: 'file://a',
      },
      { onProgress: (report) => progress.push(report) },
    );
    const xhr = FakeXHR.instances[0]!;
    await fireFileProgress(xhr, HUNDRED, 40);
    xhr.fireSuccess(202, { resourceId: 'r' });

    await expect(promise).resolves.toEqual({ resourceId: 'r' });
    expect(progress).toEqual([
      { bytesUploaded: 40, totalBytes: 100 },
      { bytesUploaded: 100, totalBytes: 100 },
    ]);
  });

  /** An upload of a hundred bytes, and beside them what `further` gives. */
  const withFurther = (...further: ByteSource[]): PutBinaryRequest => ({
    name: 'a',
    file: new Blob([HUNDRED]),
    format: 'text/plain',
    storageUri: 'file://a',
    representations: further.map((file, at) => ({
      file,
      format: 'image/png',
      rel: 'other',
      storageUri: `file://further/${at}.png`,
    })),
  });

  test("progress is one count of all the files' bytes: never the form's between them", async () => {
    const { content } = makeTransportAndContent();
    const progress: unknown[] = [];
    const [second, third] = ['y'.repeat(50), 'z'.repeat(25)] as const;

    const promise = content.putBinary(
      withFurther(new Blob([second]), new Blob([third])),
      { onProgress: (report) => progress.push(report) },
    );
    const xhr = FakeXHR.instances[0]!;
    await fireFileProgress(xhr, HUNDRED, 100);
    await fireFileProgress(xhr, second, 0);
    await fireFileProgress(xhr, second, 20);
    await fireFileProgress(xhr, third, 5);
    xhr.fireSuccess(202, { resourceId: 'r' });

    await expect(promise).resolves.toEqual({ resourceId: 'r' });
    expect(progress).toEqual([
      { bytesUploaded: 100, totalBytes: 175 },
      { bytesUploaded: 120, totalBytes: 175 },
      { bytesUploaded: 155, totalBytes: 175 },
      { bytesUploaded: 175, totalBytes: 175 },
    ]);
    const parts = (await formOf(xhr)).getAll('representation') as File[];
    expect(parts.map(({ name }) => name)).toEqual(['0.png', '1.png']);
    expect(await Promise.all(parts.map((part) => part.text()))).toEqual([
      second,
      third,
    ]);
  });

  test('one source that states no length leaves the upload with no total', async () => {
    const { content } = makeTransportAndContent();
    const progress: unknown[] = [];

    const promise = content.putBinary(
      withFurther({ open: byteSourceOf(new Uint8Array(50)).open }),
      { onProgress: (report) => progress.push(report) },
    );
    await vi.waitFor(() => expect(FakeXHR.instances).toHaveLength(1));
    FakeXHR.instances[0]!.fireSuccess(202, { resourceId: 'r' });

    await expect(promise).resolves.toEqual({ resourceId: 'r' });
    expect(progress).toEqual([{ bytesUploaded: 150 }]);
  });

  test('a further file whose source fails ends the upload with a TransportError coded error, reported and sent nowhere, and every opening is released', async () => {
    const { content, transport } = makeTransportAndContent();
    const errors: unknown[] = [];
    transport.errors$.subscribe((e) => errors.push(e));
    let released = 0;
    let opened = 0;
    const endless = {
      open: () => {
        opened += 1;
        return new ReadableStream<Uint8Array>({
          pull(controller) {
            controller.enqueue(new Uint8Array(4));
          },
          cancel() {
            released += 1;
          },
        });
      },
      length: 8,
    };

    const failure = await content
      .putBinary(withFurther(byteSourceOf(new Uint8Array(3)), endless))
      .catch((e: unknown) => e);

    expect(failure).toBeInstanceOf(TransportError);
    expect(failure).toMatchObject({ code: 'error' });
    expect(errors).toEqual([failure]);
    expect({ opened, released }).toEqual({ opened: 1, released: 1 });
    expect(FakeXHR.instances).toEqual([]);
  });

  test('a file added to a resource is sent as a new resource is: its route, its parts, its progress, its key kept, its answer returned', async () => {
    const refresher = vi.fn(async () => 'renewed-token');
    const { content } = makeTransportAndContent(refresher);
    const progress: unknown[] = [];
    const answer = {
      representation: {
        mediaType: 'image/png',
        checksum: 'a'.repeat(64),
        rel: 'preview',
        storageUri: 'file://small/a.png',
      },
    };

    const promise = content.putRepresentation(
      resourceId('res-1'),
      {
        file: new Blob([HUNDRED]),
        format: 'image/png',
        rel: 'preview',
        storageUri: 'file://small/a.png',
      },
      { onProgress: (report) => progress.push(report) },
    );
    const first = FakeXHR.instances[0]!;
    await fireFileProgress(first, HUNDRED, 40);
    first.fireFailure(401, 'Unauthorized', { error: 'Invalid token' });
    await vi.waitFor(() => expect(FakeXHR.instances).toHaveLength(2));
    const second = FakeXHR.instances[1]!;
    second.fireSuccess(202, answer);

    await expect(promise).resolves.toEqual(answer);
    expect(second.openCalls).toEqual([
      { method: 'POST', url: `${testBaseUrl}/resources/res-1/representations` },
    ]);
    const headerOf = (xhr: FakeXHR, name: string) =>
      xhr.setRequestHeaderCalls.find((h) => h.name === name)?.value;
    expect(headerOf(first, 'Idempotency-Key')).toEqual(expect.any(String));
    expect(headerOf(second, 'Idempotency-Key')).toBe(
      headerOf(first, 'Idempotency-Key'),
    );
    expect(headerOf(second, 'Authorization')).toBe('Bearer renewed-token');
    const form = await formOf(second);
    expect(form.get('rel')).toBe('preview');
    expect((form.get('file') as File).name).toBe('a.png');
    expect(progress).toEqual([
      { bytesUploaded: 40, totalBytes: 100 },
      { bytesUploaded: 100, totalBytes: 100 },
    ]);
  });

  test('a message is PUT to its turn with no key, and given no answer is sent once more to the same turn, the same form', async () => {
    const { content, transport } = makeTransportAndContent();
    const errors: unknown[] = [];
    transport.errors$.subscribe((e) => errors.push(e));
    vi.useFakeTimers();
    try {
      const promise = content.putMessage(conversationId('c-1'), turnId('t-1'), {
        name: 'Asked',
        file: new Blob([HUNDRED]),
        format: 'text/markdown',
      });
      const first = FakeXHR.instances[0]!;
      first.fireNetworkError();
      await vi.advanceTimersByTimeAsync(REQUEST_RETRY_PAUSE_MS);
      expect(FakeXHR.instances).toHaveLength(2);
      const second = FakeXHR.instances[1]!;
      second.fireSuccess(202, { resourceId: 'res-asked' });

      await expect(promise).resolves.toEqual({ resourceId: 'res-asked' });
      for (const { openCalls, setRequestHeaderCalls } of [first, second]) {
        expect(openCalls).toEqual([
          {
            method: 'PUT',
            url: `${testBaseUrl}/conversations/c-1/turns/t-1`,
          },
        ]);
        expect(setRequestHeaderCalls.map(({ name }) => name)).not.toContain(
          'Idempotency-Key',
        );
      }
      expect(await (second.sendCalls[0] as Blob).text()).toBe(
        await (first.sendCalls[0] as Blob).text(),
      );
      expect(errors).toEqual([]);
    } finally {
      vi.useRealTimers();
    }
  });

  test('a text a model is given is POSTed with no key, and given no answer fails, and is not sent again', async () => {
    const { content, transport } = makeTransportAndContent();
    const errors: unknown[] = [];
    transport.errors$.subscribe((e) => errors.push(e));
    vi.useFakeTimers();
    try {
      const settled = content
        .putGivenText({ madeAs: 'instructions', file: new Blob([HUNDRED]) })
        .catch((error: unknown) => error);
      const xhr = FakeXHR.instances[0]!;
      xhr.fireNetworkError();
      await vi.advanceTimersByTimeAsync(REQUEST_RETRY_PAUSE_MS * 2);

      const failure = await settled;
      expect(failure).toMatchObject({ name: 'APIError', code: 'unavailable' });
      expect(FakeXHR.instances).toHaveLength(1);
      expect(xhr.openCalls).toEqual([
        { method: 'POST', url: `${testBaseUrl}/given-texts` },
      ]);
      expect(xhr.setRequestHeaderCalls.map(({ name }) => name)).not.toContain(
        'Idempotency-Key',
      );
      expect(errors).toEqual([failure]);
    } finally {
      vi.useRealTimers();
    }
  });

  for (const [fails, source] of [
    [
      'cannot be opened',
      {
        open: (): ReadableStream<Uint8Array> => {
          throw new Error('the disk went away');
        },
      },
    ],
    [
      'fails as it is read',
      {
        open: () =>
          new ReadableStream<Uint8Array>({
            pull(controller) {
              controller.error(new Error('the disk went away'));
            },
          }),
      },
    ],
    [
      'gives other than the length it states',
      { ...byteSourceOf(new Uint8Array(4)), length: 5 },
    ],
  ] as const) {
    test(`a source that ${fails} ends the upload with a TransportError coded error, its cause the source's own, reported and sent nowhere`, async () => {
      const { content, transport } = makeTransportAndContent();
      const errors: unknown[] = [];
      transport.errors$.subscribe((e) => errors.push(e));

      const failure = await content
        .putBinary({
          name: 'a',
          file: source,
          format: 'text/plain',
          storageUri: 'file://a',
        })
        .catch((e: unknown) => e);

      expect(failure).toBeInstanceOf(TransportError);
      expect(failure).toMatchObject({ code: 'error' });
      expect((failure as Error).cause).toBeInstanceOf(Error);
      expect(errors).toEqual([failure]);
      expect(FakeXHR.instances).toEqual([]);
    });
  }

  test('a source that gives more than the length it states is read no further, and its opening is released', async () => {
    const { content } = makeTransportAndContent();
    let released = false;
    const endless = {
      open: () =>
        new ReadableStream<Uint8Array>({
          pull(controller) {
            controller.enqueue(new Uint8Array(4));
          },
          cancel() {
            released = true;
          },
        }),
      length: 8,
    };

    const failure = await content
      .putBinary({
        name: 'a',
        file: endless,
        format: 'text/plain',
        storageUri: 'file://a',
      })
      .catch((e: unknown) => e);

    expect(failure).toMatchObject({
      code: 'error',
      message:
        "the upload's source could not be read: it gave more bytes than the 8 it states",
    });
    expect(released).toBe(true);
    expect(FakeXHR.instances).toEqual([]);
  });

  test('a release that fails after the source failed changes nothing: the upload fails with the source failure, and both are reported', async () => {
    const { content, transport } = makeTransportAndContent();
    const errors: unknown[] = [];
    transport.errors$.subscribe((e) => errors.push(e));
    const unreleasable = {
      open: () =>
        new ReadableStream<Uint8Array>({
          pull(controller) {
            controller.enqueue(new Uint8Array(4));
          },
          cancel() {
            throw new Error('the handle would not close');
          },
        }),
      length: 8,
    };

    const failure = await content
      .putBinary({
        name: 'a',
        file: unreleasable,
        format: 'text/plain',
        storageUri: 'file://a',
      })
      .catch((e: unknown) => e);

    expect(failure).toMatchObject({
      code: 'error',
      message:
        "the upload's source could not be read: it gave more bytes than the 8 it states",
    });
    expect(errors).toHaveLength(2);
    expect(errors).toContain(failure);
    expect(errors).toContainEqual(
      expect.objectContaining({
        name: 'TransportError',
        code: 'error',
        message:
          "the upload's source could not be released: the handle would not close",
        cause: new Error('the handle would not close'),
      }),
    );
    expect(FakeXHR.instances).toEqual([]);
  });

  test('sets Authorization and (when active) traceparent headers on the XHR', async () => {
    const { content } = makeTransportAndContent();

    const promise = content.putBinary(
      {
        name: 'a',
        file: new Blob(['xx']),
        format: 'text/plain',
        storageUri: 'file://a',
      },
      { onProgress: vi.fn() },
    );

    const xhr = FakeXHR.instances[0]!;
    const authHeader = xhr.setRequestHeaderCalls.find(
      (h) => h.name === 'Authorization',
    );
    expect(authHeader).toEqual({
      name: 'Authorization',
      value: 'Bearer test-token-abc',
    });

    xhr.fireSuccess(201, { resourceId: 'r' });
    await promise;
  });

  test('rejects with APIError on 4xx and routes the error to transport.errors$', async () => {
    const { content, transport } = makeTransportAndContent();
    const onProgress = vi.fn();

    const errors: unknown[] = [];
    transport.errors$.subscribe((e) => errors.push(e));

    const promise = content.putBinary(
      {
        name: 'a',
        file: new Blob(['xx']),
        format: 'text/plain',
        storageUri: 'file://a',
      },
      { onProgress },
    );

    FakeXHR.instances[0]!.fireFailure(403, 'Forbidden', {
      error: 'no permission',
    });

    await expect(promise).rejects.toBeInstanceOf(APIError);
    await promise.catch((err) => {
      expect(err.status).toBe(403);
      expect(err.code).toBe('forbidden');
      expect(err.message).toBe('no permission');
    });

    expect(errors).toHaveLength(1);
    expect(errors[0]).toBeInstanceOf(APIError);
  });

  test('an upload answered with what is no JSON is refused as malformed, as every SDK refuses it, and routed to transport.errors$', async () => {
    const { content, transport } = makeTransportAndContent();
    const errors: unknown[] = [];
    transport.errors$.subscribe((e) => errors.push(e));

    const promise = content.putBinary(
      {
        name: 'a',
        file: new Blob(['xx']),
        format: 'text/plain',
        storageUri: 'file://a',
      },
      { onProgress: vi.fn() },
    );
    const xhr = FakeXHR.instances[0]!;
    xhr.status = 200;
    xhr.statusText = 'OK';
    xhr.responseText = '<html>a proxy page</html>';
    xhr.onload?.();

    const refusal = await promise.then(
      () => undefined,
      (thrown: unknown) => thrown,
    );
    expect(refusal).toBeInstanceOf(APIError);
    expect(refusal).toMatchObject({
      code: 'error',
      status: 200,
      message:
        'POST /resources answered what is not its declared body: it is malformed',
    });
    expect(errors).toEqual([refusal]);
  });

  test('a refused credential is renewed once and the upload sent again: nothing is reported, and progress never goes back', async () => {
    const refresher = vi.fn(async () => 'renewed-token');
    const { content, transport } = makeTransportAndContent(refresher);
    const errors: unknown[] = [];
    transport.errors$.subscribe((e) => errors.push(e));
    const progress: number[] = [];

    const promise = content.putBinary(
      {
        name: 'a',
        file: new Blob([HUNDRED]),
        format: 'text/plain',
        storageUri: 'file://a',
      },
      { onProgress: ({ bytesUploaded }) => progress.push(bytesUploaded) },
    );
    const first = FakeXHR.instances[0]!;
    await fireFileProgress(first, HUNDRED, 60);
    first.fireFailure(401, 'Unauthorized', { error: 'Invalid token' });

    await vi.waitFor(() => expect(FakeXHR.instances).toHaveLength(2));
    const second = FakeXHR.instances[1]!;
    expect(second.setRequestHeaderCalls).toContainEqual({
      name: 'Authorization',
      value: 'Bearer renewed-token',
    });
    const keyOf = (xhr: FakeXHR) =>
      xhr.setRequestHeaderCalls.find((h) => h.name === 'Idempotency-Key')
        ?.value;
    expect(keyOf(first)).toEqual(expect.any(String));
    expect(keyOf(second), 'the second sending is the same upload').toBe(
      keyOf(first),
    );
    await fireFileProgress(second, HUNDRED, 30);
    await fireFileProgress(second, HUNDRED, 100);
    second.fireSuccess(201, { resourceId: 'r-1' });

    await expect(promise).resolves.toEqual({ resourceId: 'r-1' });
    expect(refresher).toHaveBeenCalledTimes(1);
    expect(errors, 'a renewed upload that is accepted reports nothing').toEqual(
      [],
    );
    expect(
      progress,
      'the second sending is reported only past the first',
    ).toEqual([60, 100]);
  });

  test('a 429 refusal-rate is renewed as a 401 is; refused again, it fails as unauthorized with its 429, once, and is not sent a third time', async () => {
    const refresher = vi.fn(async () => 'renewed-token');
    const { content, transport } = makeTransportAndContent(refresher);
    const errors: unknown[] = [];
    transport.errors$.subscribe((e) => errors.push(e));
    const refused = {
      error:
        'The requests this holder has had refused have used their allowance',
      code: 'refusal-rate',
    };

    const promise = content.putBinary(
      {
        name: 'a',
        file: new Blob(['xx']),
        format: 'text/plain',
        storageUri: 'file://a',
      },
      { onProgress: vi.fn() },
    );
    FakeXHR.instances[0]!.fireFailure(429, 'Too Many Requests', refused);
    await vi.waitFor(() => expect(FakeXHR.instances).toHaveLength(2));
    FakeXHR.instances[1]!.fireFailure(429, 'Too Many Requests', refused);

    const err = (await promise.catch((e: unknown) => e)) as APIError;
    expect(err).toBeInstanceOf(APIError);
    expect(err).toMatchObject({ code: 'unauthorized', status: 429 });
    expect(errors).toHaveLength(1);
    expect(FakeXHR.instances).toHaveLength(2);
    expect(refresher).toHaveBeenCalledTimes(1);
  });

  test('with nothing to renew it, a refused credential fails at once as unauthorized, and is reported', async () => {
    const { content, transport } = makeTransportAndContent();
    const errors: unknown[] = [];
    transport.errors$.subscribe((e) => errors.push(e));

    const promise = content.putBinary(
      {
        name: 'a',
        file: new Blob(['xx']),
        format: 'text/plain',
        storageUri: 'file://a',
      },
      { onProgress: vi.fn() },
    );
    FakeXHR.instances[0]!.fireFailure(401, 'Unauthorized', {
      error: 'Invalid token',
    });

    const err = (await promise.catch((e: unknown) => e)) as APIError;
    expect(err).toMatchObject({ code: 'unauthorized', status: 401 });
    expect(errors).toHaveLength(1);
    expect(FakeXHR.instances).toHaveLength(1);
  });

  test('refused 503 on both sendings, it rejects with APIError classified "unavailable"', async () => {
    const { content } = makeTransportAndContent();
    vi.useFakeTimers();
    try {
      const promise = content.putBinary(
        {
          name: 'a',
          file: new Blob(['xx']),
          format: 'text/plain',
          storageUri: 'file://a',
        },
        { onProgress: vi.fn() },
      );

      FakeXHR.instances[0]!.fireFailure(503, 'Service Unavailable', {
        error: 'down',
      });
      await vi.advanceTimersByTimeAsync(REQUEST_RETRY_PAUSE_MS - 1);
      expect(FakeXHR.instances).toHaveLength(1);
      await vi.advanceTimersByTimeAsync(1);
      expect(FakeXHR.instances).toHaveLength(2);
      FakeXHR.instances[1]!.fireFailure(503, 'Service Unavailable', {
        error: 'down',
      });

      const err = (await promise.catch((e) => e)) as APIError;
      expect(err).toBeInstanceOf(APIError);
      expect(err.status).toBe(503);
      expect(err.code).toBe('unavailable');
    } finally {
      vi.useRealTimers();
    }
  });

  test('unanswered on both sendings, it rejects with APIError classified "unavailable", reported once', async () => {
    const { content, transport } = makeTransportAndContent();

    const errors: unknown[] = [];
    transport.errors$.subscribe((e) => errors.push(e));
    vi.useFakeTimers();
    try {
      const promise = content.putBinary(
        {
          name: 'a',
          file: new Blob(['xx']),
          format: 'text/plain',
          storageUri: 'file://a',
        },
        { onProgress: vi.fn() },
      );

      FakeXHR.instances[0]!.fireNetworkError();
      await vi.advanceTimersByTimeAsync(REQUEST_RETRY_PAUSE_MS - 1);
      expect(FakeXHR.instances).toHaveLength(1);
      await vi.advanceTimersByTimeAsync(1);
      expect(FakeXHR.instances).toHaveLength(2);
      FakeXHR.instances[1]!.fireNetworkError();

      const err = (await promise.catch((e) => e)) as APIError;
      expect(err).toBeInstanceOf(APIError);
      expect(err.status).toBe(0);
      expect(err.statusText).toBe('network-error');
      expect(err.code).toBe('unavailable');
      expect(errors).toEqual([err]);
    } finally {
      vi.useRealTimers();
    }
  });

  describe('sent once more, with the same key and form, when a repeat is answered as the first was', () => {
    const note = {
      name: 'a',
      file: new Blob([HUNDRED]),
      format: 'text/plain',
      storageUri: 'file://a',
    } as const;
    const keyOf = (xhr: FakeXHR) =>
      xhr.setRequestHeaderCalls.find((h) => h.name === 'Idempotency-Key')
        ?.value;

    test('answered 503, then 202: it resolves, the 503 is not reported, and progress never goes back', async () => {
      const { content, transport } = makeTransportAndContent();
      const errors: unknown[] = [];
      transport.errors$.subscribe((e) => errors.push(e));
      const progress: number[] = [];

      const promise = content.putBinary(note, {
        onProgress: ({ bytesUploaded }) => progress.push(bytesUploaded),
      });
      const first = FakeXHR.instances[0]!;
      await fireFileProgress(first, HUNDRED, 60);
      vi.useFakeTimers();
      try {
        first.fireFailure(503, 'Service Unavailable', {
          error: 'The Archivist is not answering',
        });

        await vi.advanceTimersByTimeAsync(REQUEST_RETRY_PAUSE_MS - 1);
        expect(FakeXHR.instances).toHaveLength(1);
        await vi.advanceTimersByTimeAsync(1);
        expect(FakeXHR.instances).toHaveLength(2);
        const second = FakeXHR.instances[1]!;
        expect(keyOf(first)).toEqual(expect.any(String));
        expect(keyOf(second), 'the second sending is the same upload').toBe(
          keyOf(first),
        );
        expect(
          await (second.sendCalls[0] as Blob).text(),
          'the same fields and bytes',
        ).toBe(await (first.sendCalls[0] as Blob).text());
        await fireFileProgress(second, HUNDRED, 30);
        await fireFileProgress(second, HUNDRED, 100);
        second.fireSuccess(202, { resourceId: 'r-1' });

        await expect(promise).resolves.toEqual({ resourceId: 'r-1' });
        expect(
          errors,
          'an upload accepted the second time reports nothing',
        ).toEqual([]);
        expect(progress).toEqual([60, 100]);
      } finally {
        vi.useRealTimers();
      }
    });

    test('given no answer, then 202: it resolves, and the failure is not reported', async () => {
      const { content, transport } = makeTransportAndContent();
      const errors: unknown[] = [];
      transport.errors$.subscribe((e) => errors.push(e));
      vi.useFakeTimers();
      try {
        const promise = content.putBinary(note, { onProgress: vi.fn() });
        FakeXHR.instances[0]!.fireNetworkError();

        await vi.advanceTimersByTimeAsync(REQUEST_RETRY_PAUSE_MS - 1);
        expect(FakeXHR.instances).toHaveLength(1);
        await vi.advanceTimersByTimeAsync(1);
        expect(FakeXHR.instances).toHaveLength(2);
        expect(keyOf(FakeXHR.instances[1]!)).toBe(keyOf(FakeXHR.instances[0]!));
        FakeXHR.instances[1]!.fireSuccess(202, { resourceId: 'r-2' });

        await expect(promise).resolves.toEqual({ resourceId: 'r-2' });
        expect(errors).toEqual([]);
      } finally {
        vi.useRealTimers();
      }
    });

    for (const [stated, waited] of [
      [undefined, REQUEST_RETRY_PAUSE_MS],
      ['2', 2000],
    ] as const) {
      test(`waits ${waited} ms first${stated === undefined ? '' : ', the Retry-After its answer states'}`, async () => {
        const { content } = makeTransportAndContent();
        vi.useFakeTimers();
        try {
          const promise = content.putBinary(note, { onProgress: vi.fn() });
          const first = FakeXHR.instances[0]!;
          if (stated !== undefined)
            first.responseHeaders['retry-after'] = stated;
          first.fireFailure(503, 'Service Unavailable', { error: 'busy' });

          await vi.advanceTimersByTimeAsync(waited - 1);
          expect(FakeXHR.instances).toHaveLength(1);
          await vi.advanceTimersByTimeAsync(1);
          expect(FakeXHR.instances).toHaveLength(2);

          FakeXHR.instances[1]!.fireSuccess(202, { resourceId: 'r-3' });
          await expect(promise).resolves.toEqual({ resourceId: 'r-3' });
        } finally {
          vi.useRealTimers();
        }
      });
    }

    for (const [status, statusText, code] of [
      [400, 'Bad Request', 'bad-request'],
      [422, 'Unprocessable Content', 'unprocessable'],
    ] as const) {
      test(`answered ${status}, it is not sent again: a key makes a repeat harmless, not a refused upload acceptable`, async () => {
        const { content, transport } = makeTransportAndContent();
        const errors: unknown[] = [];
        transport.errors$.subscribe((e) => errors.push(e));

        const promise = content.putBinary(note, { onProgress: vi.fn() });
        FakeXHR.instances[0]!.fireFailure(status, statusText, {
          error: 'refused',
        });

        const err = (await promise.catch((e: unknown) => e)) as APIError;
        expect(err).toMatchObject({ name: 'APIError', status, code });
        expect(errors).toEqual([err]);
        await new Promise((waited) =>
          setTimeout(waited, REQUEST_RETRY_PAUSE_MS + 100),
        );
        expect(FakeXHR.instances).toHaveLength(1);
      });
    }

    test("cancelled as its sending fails, before the wait begins, it rejects with its caller's reason and is not sent again", async () => {
      const { content, transport } = makeTransportAndContent();
      const errors: unknown[] = [];
      transport.errors$.subscribe((e) => errors.push(e));
      const controller = new AbortController();

      const promise = content.putBinary(note, {
        onProgress: vi.fn(),
        signal: controller.signal,
      });
      FakeXHR.instances[0]!.fireFailure(503, 'Service Unavailable', {
        error: 'busy',
      });
      controller.abort();

      expect(await promise.catch((e: unknown) => e)).toBe(
        controller.signal.reason,
      );
      await new Promise((waited) =>
        setTimeout(waited, REQUEST_RETRY_PAUSE_MS + 100),
      );
      expect(FakeXHR.instances).toHaveLength(1);
      expect(
        errors,
        'a cancellation its caller asked for is not a transport failure',
      ).toEqual([]);
    });

    test("cancelled while it waits to be sent again, it rejects with its caller's reason and is not sent again", async () => {
      const { content, transport } = makeTransportAndContent();
      const errors: unknown[] = [];
      transport.errors$.subscribe((e) => errors.push(e));
      const controller = new AbortController();
      vi.useFakeTimers();
      try {
        const outcome = content
          .putBinary(note, { onProgress: vi.fn(), signal: controller.signal })
          .catch((e: unknown) => e);
        FakeXHR.instances[0]!.fireFailure(503, 'Service Unavailable', {
          error: 'busy',
        });
        await vi.advanceTimersByTimeAsync(REQUEST_RETRY_PAUSE_MS - 1);
        controller.abort();

        expect(await outcome).toBe(controller.signal.reason);
        await vi.advanceTimersByTimeAsync(REQUEST_RETRY_PAUSE_MS);
        expect(FakeXHR.instances).toHaveLength(1);
        expect(
          errors,
          'a cancellation its caller asked for is not a transport failure',
        ).toEqual([]);
      } finally {
        vi.useRealTimers();
      }
    });

    test("given its caller's signal, never cancelled, it is sent again once the wait is over", async () => {
      const { content } = makeTransportAndContent();
      const controller = new AbortController();
      vi.useFakeTimers();
      try {
        const promise = content.putBinary(note, {
          onProgress: vi.fn(),
          signal: controller.signal,
        });
        FakeXHR.instances[0]!.fireFailure(503, 'Service Unavailable', {
          error: 'busy',
        });

        await vi.advanceTimersByTimeAsync(REQUEST_RETRY_PAUSE_MS - 1);
        expect(FakeXHR.instances).toHaveLength(1);
        await vi.advanceTimersByTimeAsync(1);
        expect(FakeXHR.instances).toHaveLength(2);

        FakeXHR.instances[1]!.fireSuccess(202, { resourceId: 'r-4' });
        await expect(promise).resolves.toEqual({ resourceId: 'r-4' });
      } finally {
        vi.useRealTimers();
      }
    });
  });

  test('aborts the in-flight XHR when the AbortSignal fires', async () => {
    const { content, transport } = makeTransportAndContent();
    const controller = new AbortController();

    const errors: unknown[] = [];
    transport.errors$.subscribe((e) => errors.push(e));

    const promise = content.putBinary(
      {
        name: 'a',
        file: new Blob(['xx']),
        format: 'text/plain',
        storageUri: 'file://a',
      },
      { onProgress: vi.fn(), signal: controller.signal },
    );

    const xhr = FakeXHR.instances[0]!;
    expect(xhr.abortCalled).toBe(0);

    controller.abort();

    expect(xhr.abortCalled).toBe(1);
    // Cancelled, it rejects with its caller's reason, as an abandoned bus
    // request does, and as the upload does where there is no XMLHttpRequest.
    expect(await promise.catch((e: unknown) => e)).toBe(
      controller.signal.reason,
    );
    // A cancel the caller asked for is theirs alone, not a transport error.
    expect(errors).toEqual([]);
  });

  test('rejects immediately if signal is already aborted at call time', async () => {
    const { content, transport } = makeTransportAndContent();
    const controller = new AbortController();
    controller.abort();

    const errors: unknown[] = [];
    transport.errors$.subscribe((e) => errors.push(e));

    const promise = content.putBinary(
      {
        name: 'a',
        file: new Blob(['xx']),
        format: 'text/plain',
        storageUri: 'file://a',
      },
      { signal: controller.signal },
    );

    // No XHR should have been opened.
    expect(FakeXHR.instances).toHaveLength(1);
    expect(FakeXHR.instances[0]!.sendCalls).toHaveLength(0);

    expect(await promise.catch((e: unknown) => e)).toBe(
      controller.signal.reason,
    );
    expect(errors).toEqual([]);
  });
});

/**
 * An upload names no Node global: with `globalThis.Buffer` deleted, as in a
 * browser, putBinary still sends a `File`, under its own name and type.
 */
describe('HttpContentTransport.putBinary — runtime fallback when Buffer is unavailable', () => {
  let savedBuffer: typeof globalThis.Buffer | undefined;
  let savedXHR: typeof globalThis.XMLHttpRequest;

  beforeEach(() => {
    savedBuffer = globalThis.Buffer;
    delete (globalThis as unknown as { Buffer?: unknown }).Buffer;
    savedXHR = globalThis.XMLHttpRequest;
    FakeXHR.instances = [];
    (
      globalThis as unknown as { XMLHttpRequest: typeof FakeXHR }
    ).XMLHttpRequest = FakeXHR;
  });

  afterEach(() => {
    if (savedBuffer !== undefined) {
      (globalThis as unknown as { Buffer: typeof globalThis.Buffer }).Buffer =
        savedBuffer;
    }
    globalThis.XMLHttpRequest = savedXHR;
    vi.clearAllMocks();
  });

  test('putBinary with a File works when Buffer is undefined (browser case)', async () => {
    const { content } = makeTransportAndContent();

    const file = new File(['hello'], 'doc.md', { type: 'text/markdown' });
    const promise = content.putBinary({
      name: 'A doc',
      file,
      format: 'text/plain',
      storageUri: 'file://docs/doc.md',
    });
    const xhr = FakeXHR.instances[0]!;
    const sent = await (xhr.sendCalls[0] as Blob).text();
    expect(sent).toContain(
      'name="file"; filename="doc.md"\r\nContent-Type: text/markdown\r\n\r\nhello\r\n',
    );
    xhr.fireSuccess(202, { resourceId: 'browser-result' });

    await expect(promise).resolves.toEqual({
      resourceId: resourceId('browser-result'),
    });
  });
});
