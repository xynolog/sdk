/**
 * HttpContentTransport — binary I/O over HTTP.
 *
 * Narrow by design, because binary has different backpressure and streaming
 * characteristics than typed command payloads. A read goes through the
 * HttpTransport's ky instance and token, so it is authenticated, renewed,
 * logged and reported as any other request of the transport.
 *
 * An upload (`putBinary`) takes its bytes as a `ByteSource`, and opens it
 * afresh for each sending of the upload: a sending again after no answer, and
 * the sending with a renewed credential, each read it from its first byte.
 * Each opening is released however its sending ends; a release that fails is
 * put on `transport.errors$` as a `TransportError` coded `error`, its cause
 * kept, and never changes the upload's outcome: an upload answered 2xx
 * resolves with its resource, and a failed one fails as it failed. Its
 * multipart body is
 * the form's bytes before the file's, the file's, and the form's after
 * (`upload-form.ts`). How it is sent depends on what the runtime offers:
 *
 *   - **A browser page**: through `XMLHttpRequest`, whose `upload.onprogress`
 *     is the only count of bytes sent every browser has, and which sends only
 *     a body the browser holds. A held source, a `Blob` or a `File`, is sent
 *     as it is, uncopied; a produced one is read into a `Blob` for each
 *     sending, since no browser can stream an upload with its progress.
 *   - **Anywhere else** (Node, as a worker, a script or the CLI runs it):
 *     through the transport's `fetch`, the body streamed, a held source
 *     through its own `stream()`. Its progress is each piece of the source
 *     the connection has asked for.
 *
 * Progress counts the source's bytes, never the form's around them, and
 * states the source's length as the total, or no total where the source
 * states no length. It never says less than it last said, and by the time
 * the upload resolves it has said every byte: an empty source's one report
 * says none.
 *
 * Cancelled, an upload rejects with its `signal`'s reason, as an abandoned
 * bus request does, and nothing is put on `transport.errors$`: that stream
 * reports what the transport failed at, and this is the caller's own doing.
 * A source that cannot be opened, fails as it is read, or gives other than
 * the length it states ends the upload with a `TransportError` coded `error`,
 * whose cause is what the source failed with: it is not sent again, and is
 * put on `transport.errors$` as any failure is.
 *
 * An upload carries an `Idempotency-Key`, the same on every attempt at it,
 * and the gateway answers a repeat as it answered the first. So it is sent
 * once more, as a read is, when the gateway gave no answer or a status
 * `RETRY_RULES.transport` retries for a keyed request: after the answer's
 * `Retry-After`, or else `REQUEST_RETRY_PAUSE_MS`. A refused credential is
 * renewed once instead, through the transport, and the upload sent with the
 * token given. Only the failure of its last attempt is put on
 * `transport.errors$`.
 *
 * An upload has no deadline (`httpRequestTimeoutMs` in
 * `protocol/specs/src/client/timing.json`): how long it takes is how large it is.
 */

import type {
  AccessToken,
  AnchoredTextAnswer,
  ByteSource,
  ResourceId,
  PutBinaryOptions,
  PutBinaryProgress,
  components,
} from '@xynolog/core';
import {
  REQUEST_RETRY_PAUSE_MS,
  RETRY_RULES,
  TransportError,
  busLog,
  gatewayHeaders,
  gatewayRoutes,
  lengthOf,
  openSource,
  uuidV4,
} from '@xynolog/core';
import {
  ATTR_CONTENT_FORMAT,
  ATTR_CONTENT_SIZE_BYTES,
  ATTR_CONTENT_STREAM,
  ATTR_RESOURCE_ID,
  SPAN_CONTENT_GET,
  SPAN_CONTENT_GET_ANCHORED_TEXT,
  SPAN_CONTENT_GET_ANNOTATIONS,
  SPAN_CONTENT_GET_GRAPH,
  SPAN_CONTENT_PUT,
  SpanKind,
  getActiveTraceparent,
  withSpan,
} from '@xynolog/observability';
import type { HttpTransport } from './http-transport';
import { APIError, refusalBody } from './api-error';
import { declaredBody } from './declared-body';
import { uploadFormOf, type UploadForm } from './upload-form';
import type {
  IContentTransport,
  PutBinaryRequest,
  ResourceRepresentation,
  ResourceRepresentationStream,
} from '@xynolog/core';

type GetResourceResponse = components['schemas']['GetResourceResponse'];
type GetAnnotationsResponse = components['schemas']['GetAnnotationsResponse'];

const UPLOAD = gatewayRoutes.uploadResource;

export class HttpContentTransport implements IContentTransport {
  constructor(private readonly transport: HttpTransport) {}

  async putBinary(
    request: PutBinaryRequest,
    options?: PutBinaryOptions,
  ): Promise<{ resourceId: ResourceId }> {
    const length = lengthOf(request.file);
    busLog('PUT', 'content', {
      name: request.name,
      format: request.format,
      storageUri: request.storageUri,
      ...(length === undefined ? {} : { sizeBytes: length }),
    });
    return withSpan(
      SPAN_CONTENT_PUT,
      async () => {
        const token = options?.auth ?? this.transport.getToken();
        const form = uploadFormOf(request);
        // One key for this upload, the same on every attempt at it.
        const headers = {
          ...this.requestHeaders(token),
          [gatewayHeaders.idempotencyKey]: uuidV4(),
          'Content-Type': form.contentType,
        };
        const signal = options?.signal;
        const report = (err: TransportError): void =>
          this.transport.pushError(err);
        const upload = {
          url: `${this.transport.baseUrl}${UPLOAD.path}`,
          form,
          source: request.file,
          length,
          onProgress: options?.onProgress
            ? neverLess(options.onProgress)
            : undefined,
          signal,
          onReleaseFailure: report,
        };
        const fetch = this.transport.fetch;
        const send = (
          sentHeaders: Record<string, string>,
          onFailure: Sending['onFailure'],
        ) => {
          const sending = { ...upload, headers: sentHeaders, onFailure };
          return typeof XMLHttpRequest === 'undefined'
            ? uploadViaFetch(fetch, sending)
            : uploadViaXhr(sending);
        };
        const sentAgain = (err: APIError, unanswered: boolean): boolean =>
          !signal?.aborted &&
          (unanswered ||
            RETRY_RULES.transport.retryable({
              status: err.status,
              method: UPLOAD.method,
              keyed: true,
            }));
        // One more sending: either a refused credential is renewed once and
        // the upload sent with the token given
        // (protocol/contract/TRANSPORT-CONTRACT.md § A refused credential),
        // or the upload is sent again after a failure `sentAgain` accepts.
        // The first failure is reported only when nothing follows it: an
        // upload accepted the second time reports nothing.
        const held: { failure?: APIError } = {};
        try {
          return await send(headers, (err, unanswered) => {
            if (!(err instanceof APIError)) report(err);
            else if (err.code === 'unauthorized') return;
            else if (sentAgain(err, unanswered)) held.failure = err;
            else report(err);
          });
        } catch (error) {
          if (error instanceof APIError && error.code === 'unauthorized') {
            const renewed = await this.transport.renewal(
              token === undefined ? null : token,
            );
            if (renewed === null) {
              report(error);
              throw error;
            }
            return send(
              { ...headers, Authorization: `Bearer ${renewed}` },
              report,
            );
          }
          if (!(error instanceof APIError) || error !== held.failure)
            throw error;
          await pause(pauseBefore(error), signal);
          return send(headers, report);
        }
      },
      {
        kind: SpanKind.CLIENT,
        attrs: {
          [ATTR_CONTENT_FORMAT]: request.format,
          ...(length === undefined
            ? {}
            : { [ATTR_CONTENT_SIZE_BYTES]: length }),
        },
      },
    );
  }

  async getBinary(
    resourceId: ResourceId,
    options?: { auth?: AccessToken },
  ): Promise<ResourceRepresentation> {
    busLog('GET', 'content', { resourceId });
    return withSpan(
      SPAN_CONTENT_GET,
      async () => {
        // Pure pipe: no Accept header — the route serves the stored bytes
        // verbatim with their real Content-Type.
        const route = gatewayRoutes.getResourceRepresentation;
        const path = this.pathOf(route, resourceId);
        const response = await this.transport.ask(route.method, path, (http) =>
          http.get(`${this.transport.baseUrl}${path}`, {
            headers: this.requestHeaders(options?.auth),
          }),
        );
        const contentType =
          response.headers.get('content-type') || 'application/octet-stream';
        const data = await response.blob();
        return { data, contentType };
      },
      {
        kind: SpanKind.CLIENT,
        attrs: { [ATTR_RESOURCE_ID]: resourceId as unknown as string },
      },
    );
  }

  async getBinaryStream(
    resourceId: ResourceId,
    options?: { auth?: AccessToken },
  ): Promise<ResourceRepresentationStream> {
    busLog('GET', 'content', { resourceId, stream: true });
    return withSpan(
      SPAN_CONTENT_GET,
      async () => {
        // Pure pipe: no Accept header (see getBinary).
        const route = gatewayRoutes.getResourceRepresentation;
        const path = this.pathOf(route, resourceId);
        const response = await this.transport.ask(route.method, path, (http) =>
          http.get(`${this.transport.baseUrl}${path}`, {
            headers: this.requestHeaders(options?.auth),
          }),
        );
        const contentType =
          response.headers.get('content-type') || 'application/octet-stream';
        if (!response.body) {
          throw new Error('Response body is null - cannot create stream');
        }
        return { stream: response.body, contentType };
      },
      {
        kind: SpanKind.CLIENT,
        attrs: {
          [ATTR_RESOURCE_ID]: resourceId as unknown as string,
          [ATTR_CONTENT_STREAM]: true,
        },
      },
    );
  }

  /**
   * Dereference the resource's JSON-LD graph over HTTP — the LD face an
   * external linked-data client sees. Deliberately HTTP, not the bus: the
   * JSON-LD panel shows exactly what such a client gets.
   */
  async getResourceGraph(
    resourceId: ResourceId,
    options?: { auth?: AccessToken },
  ): Promise<GetResourceResponse> {
    busLog('GET', 'content', { resourceId, graph: true });
    return withSpan(
      SPAN_CONTENT_GET_GRAPH,
      () => {
        const route = gatewayRoutes.getResourceJsonLd;
        const path = this.pathOf(route, resourceId);
        return this.transport.ask(route.method, path, async (http) =>
          declaredBody(
            'GetResourceResponse',
            route.method,
            path,
            await http.get(`${this.transport.baseUrl}${path}`, {
              headers: this.requestHeaders(options?.auth),
            }),
            (failure) => this.transport.pushError(failure),
          ),
        );
      },
      {
        kind: SpanKind.CLIENT,
        attrs: { [ATTR_RESOURCE_ID]: resourceId as unknown as string },
      },
    );
  }

  /**
   * A resource's annotations, from the gateway's
   * `GET /resources/:id/annotations`: the body is the answer.
   */
  async getAnnotations(
    resourceId: ResourceId,
    options?: { auth?: AccessToken },
  ): Promise<GetAnnotationsResponse> {
    busLog('GET', 'content', { resourceId, annotations: true });
    return withSpan(
      SPAN_CONTENT_GET_ANNOTATIONS,
      () => {
        const route = gatewayRoutes.getResourceAnnotations;
        const path = this.pathOf(route, resourceId);
        return this.transport.ask(route.method, path, async (http) =>
          declaredBody(
            'GetAnnotationsResponse',
            route.method,
            path,
            await http.get(`${this.transport.baseUrl}${path}`, {
              headers: this.requestHeaders(options?.auth),
            }),
            (failure) => this.transport.pushError(failure),
          ),
        );
      },
      {
        kind: SpanKind.CLIENT,
        attrs: { [ATTR_RESOURCE_ID]: resourceId as unknown as string },
      },
    );
  }

  /**
   * A resource's anchored text, from the gateway's
   * `GET /resources/:id/anchored-text`: the body is the answer. With no text
   * stored yet, the Archivist holds the request while it waits on the
   * Smelter (protocol/contract/ARCHIVIST.md says how long) before it answers
   * `not-yet`, and the deadline on a request (`httpRequestTimeoutMs`)
   * outlasts that wait.
   */
  async getAnchoredText(
    resourceId: ResourceId,
    options?: { auth?: AccessToken },
  ): Promise<AnchoredTextAnswer> {
    busLog('GET', 'content', { resourceId, anchoredText: true });
    return withSpan(
      SPAN_CONTENT_GET_ANCHORED_TEXT,
      () => {
        const route = gatewayRoutes.getResourceAnchoredText;
        const path = this.pathOf(route, resourceId);
        return this.transport.ask(route.method, path, async (http) =>
          declaredBody(
            'AnchoredTextAnswer',
            route.method,
            path,
            await http.get(`${this.transport.baseUrl}${path}`, {
              headers: this.requestHeaders(options?.auth),
            }),
            (failure) => this.transport.pushError(failure),
          ),
        );
      },
      {
        kind: SpanKind.CLIENT,
        attrs: { [ATTR_RESOURCE_ID]: resourceId as unknown as string },
      },
    );
  }

  dispose(): void {
    // HttpContentTransport has no resources of its own; HttpTransport owns
    // the ky instance and token subject. No-op is correct here.
  }

  /**
   * Where a resource is read: the route's path, its id as one segment of
   * it. A `ResourceId` needs no encoding, by its rule; a caller with no type
   * checker can hand over any text, and that text is one segment too.
   */
  private pathOf(route: { path: string }, resourceId: ResourceId): string {
    return route.path.replace('{id}', encodeURIComponent(resourceId));
  }

  /** Auth header + W3C trace propagation for the active span. */
  private requestHeaders(override?: AccessToken): Record<string, string> {
    const token = override ?? this.transport.getToken();
    const headers: Record<string, string> = token
      ? { Authorization: `Bearer ${token}` }
      : {};
    const trace = getActiveTraceparent();
    if (trace) {
      headers['traceparent'] = trace.traceparent;
      if (trace.tracestate) headers['tracestate'] = trace.tracestate;
    }
    return headers;
  }
}

/**
 * The wait before an upload is sent once more: `REQUEST_RETRY_PAUSE_MS`, or
 * the `Retry-After` the gateway's answer states when that is longer.
 */
function pauseBefore(failure: APIError): number {
  return failure.retryAfterMs === undefined
    ? REQUEST_RETRY_PAUSE_MS
    : Math.max(failure.retryAfterMs, REQUEST_RETRY_PAUSE_MS);
}

/** Waits `ms`, or rejects with `signal`'s reason once its caller cancels. */
function pause(ms: number, signal: AbortSignal | undefined): Promise<void> {
  return new Promise((resolve, reject) => {
    if (signal === undefined) {
      setTimeout(resolve, ms);
      return;
    }
    if (signal.aborted) {
      reject(signal.reason);
      return;
    }
    const timer = setTimeout(() => {
      signal.removeEventListener('abort', cancelled);
      resolve();
    }, ms);
    const cancelled = (): void => {
      clearTimeout(timer);
      reject(signal.reason);
    };
    signal.addEventListener('abort', cancelled, { once: true });
  });
}

/**
 * Progress that only goes forward: after the first report, each says more
 * bytes sent than the one before it, so one that says no more is not made.
 * An upload sent a second time reports again only once it is past what the
 * first sending reported.
 */
function neverLess(onProgress: PutBinaryProgress): PutBinaryProgress {
  let reported: number | undefined;
  return (progress) => {
    if (reported !== undefined && progress.bytesUploaded <= reported) return;
    reported = progress.bytesUploaded;
    onProgress(progress);
  };
}

/** One sending of an upload: its body is made afresh from its source. */
interface Sending {
  readonly url: string;
  readonly form: UploadForm;
  readonly source: ByteSource;
  /** How many bytes the source states it is, if it states any. */
  readonly length: number | undefined;
  readonly headers: Record<string, string>;
  readonly onProgress: PutBinaryProgress | undefined;
  readonly signal: AbortSignal | undefined;
  /**
   * Told of each failure before the promise rejects with it, and whether it
   * is a sending the gateway never answered: its connection failed, or closed
   * before any response. One the runtime would not make is not that, and nor
   * is the source's own failure.
   */
  readonly onFailure: (error: TransportError, unanswered: boolean) => void;
  /**
   * Told when releasing an opening of the source fails: reported, and never
   * the upload's outcome, which is its answer's, or the failure that ended
   * its sending.
   */
  readonly onReleaseFailure: (error: TransportError) => void;
}

/** How many of the source's bytes are sent, and how many it states it is. */
const progressOf = (
  bytesUploaded: number,
  length: number | undefined,
): Parameters<PutBinaryProgress>[0] =>
  length === undefined
    ? { bytesUploaded }
    : { bytesUploaded, totalBytes: length };

/**
 * What an upload's source failed with: it could not be opened, a read of it
 * failed, or it gave other than the length it states. Its own failure, not
 * the network's, so the upload ends with it, sent no more, and it is reported
 * as any failure of the transport is. It carries what the source failed with
 * as its cause.
 */
function sourceFailure(cause: unknown): TransportError {
  return new TransportError(
    `the upload's source could not be read: ${cause instanceof Error ? cause.message : String(cause)}`,
    'error',
    undefined,
    { cause },
  );
}

/**
 * What releasing an opening of an upload's source failed with, carried as its
 * cause. Reported, and never the upload's outcome.
 */
function releaseFailure(cause: unknown): TransportError {
  return new TransportError(
    `the upload's source could not be released: ${cause instanceof Error ? cause.message : String(cause)}`,
    'error',
    undefined,
    { cause },
  );
}

/**
 * One sending's body, outside a browser: the form's bytes before the file,
 * the source opened afresh and handed to the connection a piece at a time,
 * and the form's bytes after. A piece is reported when the connection asks
 * for it and never ahead of that, so what is reported is what has been
 * handed over, counted in the source's bytes alone. Once its caller has
 * cancelled, it hands over and reports nothing more.
 *
 * The source is opened when the connection first asks for its bytes, and
 * released once read to its end, or by `release`, which the sending calls
 * however it ends: answered, failed or cancelled. Once released, the body
 * gives no more. A source that fails, or
 * gives other than the length it states, ends the body, and `failure` says
 * why.
 */
function streamedBody(sending: Sending): {
  body: ReadableStream<Uint8Array>;
  failure: () => TransportError | undefined;
  release: () => Promise<void>;
} {
  const { form, source, length, onProgress, signal, onReleaseFailure } =
    sending;
  let stage: 'before' | 'source' | 'after' = 'before';
  let reader: ReadableStreamDefaultReader<Uint8Array> | undefined;
  let rest: Uint8Array | undefined;
  let sent = 0;
  let failed: TransportError | undefined;
  let released = false;
  const release = async (): Promise<void> => {
    released = true;
    const open = reader;
    reader = undefined;
    await open
      ?.cancel()
      .catch((error: unknown) => onReleaseFailure(releaseFailure(error)));
  };
  const body = new ReadableStream<Uint8Array>(
    {
      async pull(controller) {
        if (signal?.aborted) return;
        // Its sending is over: whatever still reads the body gets no more of
        // it, and the source is not opened again.
        if (released) {
          controller.error(new Error("the upload's sending is over"));
          return;
        }
        if (stage === 'before') {
          stage = 'source';
          controller.enqueue(form.before);
          return;
        }
        if (stage === 'source') {
          try {
            while (rest === undefined) {
              reader ??= openSource(source).getReader();
              let read: ReadableStreamReadResult<Uint8Array>;
              try {
                read = await reader.read();
              } catch (error) {
                // Its stream failed: nothing of it is left to release.
                reader = undefined;
                throw error;
              }
              if (read.done) {
                reader = undefined;
                if (length !== undefined && sent !== length)
                  throw new Error(
                    `it gave ${sent} bytes, and states ${length}`,
                  );
                // An empty source is reported too: none of it, all of it.
                if (sent === 0) onProgress?.(progressOf(0, length));
                stage = 'after';
                break;
              }
              if (read.value.byteLength > 0) rest = read.value;
            }
          } catch (error) {
            failed = sourceFailure(error);
            await release();
            controller.error(failed);
            return;
          }
          if (rest !== undefined) {
            const piece = rest.subarray(0, UPLOAD_PIECE_BYTES);
            rest =
              piece.byteLength < rest.byteLength
                ? rest.subarray(piece.byteLength)
                : undefined;
            sent += piece.byteLength;
            if (length !== undefined && sent > length) {
              failed = sourceFailure(
                new Error(`it gave more bytes than the ${length} it states`),
              );
              await release();
              controller.error(failed);
              return;
            }
            controller.enqueue(piece);
            onProgress?.(progressOf(sent, length));
            return;
          }
        }
        controller.enqueue(form.after);
        controller.close();
      },
      cancel: release,
    },
    { highWaterMark: 0 },
  );
  return { body, failure: () => failed, release };
}

/**
 * How much of a source is handed to the connection at a time: the grain its
 * progress is reported in.
 */
const UPLOAD_PIECE_BYTES = 64 * 1024;

/**
 * One sending outside a browser (Node, as a worker, a script or the CLI runs
 * it): a POST through the transport's `fetch`, its body streamed
 * (`streamedBody`). With a length, the whole body's is stated in
 * `Content-Length`, as it is for a body that is not streamed; with none, the
 * body is sent chunked. A refusal (4xx/5xx) is the `APIError` every refusal
 * is, and `onFailure` is told of it before the promise rejects. So is a
 * connection that failed, and an answer that is not its declared body. A
 * request the runtime will not make, of a token that is no header value, is
 * one that got no answer, and was never sent. A cancellation rejects with the
 * signal's reason, and `onFailure` is not told of it.
 */
async function uploadViaFetch(
  fetch: typeof globalThis.fetch,
  sending: Sending,
): Promise<{ resourceId: ResourceId }> {
  const { url, form, length, headers, signal, onFailure } = sending;
  if (signal?.aborted) throw signal.reason;
  const { body, failure, release } = streamedBody(sending);
  try {
    // A streamed body is sent as it is read, before any answer: `duplex`,
    // which the DOM's `RequestInit` does not name yet.
    const init: RequestInit & { duplex: 'half' } = {
      method: UPLOAD.method,
      headers:
        length === undefined
          ? headers
          : {
              ...headers,
              'Content-Length': String(
                form.before.byteLength + length + form.after.byteLength,
              ),
            },
      body,
      duplex: 'half',
      ...(signal ? { signal } : {}),
    };
    let request: Request;
    try {
      request = new Request(url, init);
    } catch (error) {
      const unmade = APIError.unanswered(
        `${UPLOAD.method} ${UPLOAD.path}`,
        error,
      );
      onFailure(unmade, false);
      throw unmade;
    }
    let response: Response;
    try {
      response = await fetch(request);
    } catch (error) {
      if (signal?.aborted) throw signal.reason;
      const own = failure();
      if (own !== undefined) {
        onFailure(own, false);
        throw own;
      }
      const unanswered = APIError.unanswered(
        `${UPLOAD.method} ${UPLOAD.path}`,
        error,
      );
      onFailure(unanswered, true);
      throw unanswered;
    }
    try {
      if (!response.ok) {
        const refused = APIError.refusal(
          response.status,
          response.statusText,
          refusalBody(await response.text()),
          response.headers.get(gatewayHeaders.retryAfter),
        );
        onFailure(refused, false);
        throw refused;
      }
      const answered = await declaredBody(
        'CreateResourceResponse',
        UPLOAD.method,
        UPLOAD.path,
        response,
        (err) => onFailure(err, false),
      );
      return { resourceId: answered.resourceId };
    } catch (error) {
      if (signal?.aborted) throw signal.reason;
      throw error;
    }
  } finally {
    await release();
  }
}

/**
 * A produced source as a `Blob`, which is what `XMLHttpRequest` sends: opened
 * afresh and read whole, since no browser sends a streamed body with its
 * progress. The opening is released however the reading ends: read through,
 * failed, or cancelled by `signal`, which rejects with its reason. A release
 * that fails is told to `onReleaseFailure`, and the reading ends as it would
 * have.
 */
async function heldOf(
  source: Exclude<ByteSource, Blob>,
  { length, signal, onReleaseFailure }: Sending,
): Promise<Blob> {
  if (signal?.aborted) throw signal.reason;
  let reader: ReadableStreamDefaultReader<Uint8Array>;
  try {
    reader = source.open().getReader();
  } catch (error) {
    throw sourceFailure(error);
  }
  let released: Promise<void> | undefined;
  const release = (reason: unknown): Promise<void> =>
    (released ??= reader.cancel(reason).catch((error: unknown) => {
      onReleaseFailure(releaseFailure(error));
    }));
  const cancelled = (): void => void release(signal?.reason);
  signal?.addEventListener('abort', cancelled, { once: true });
  const pieces: Uint8Array<ArrayBuffer>[] = [];
  let given = 0;
  try {
    for (;;) {
      let read: ReadableStreamReadResult<Uint8Array>;
      try {
        read = await reader.read();
      } catch (error) {
        // Its stream failed: nothing of it is left to release.
        released ??= Promise.resolve();
        if (signal?.aborted) throw signal.reason;
        throw sourceFailure(error);
      }
      if (signal?.aborted) throw signal.reason;
      if (read.done) {
        const file = new Blob(pieces);
        if (length !== undefined && file.size !== length)
          throw sourceFailure(
            new Error(`it gave ${file.size} bytes, and states ${length}`),
          );
        return file;
      }
      given += read.value.byteLength;
      if (length !== undefined && given > length)
        throw sourceFailure(
          new Error(`it gave more bytes than the ${length} it states`),
        );
      // A `Blob` takes bytes of an `ArrayBuffer` of their own.
      pieces.push(new Uint8Array(read.value));
    }
  } catch (error) {
    await release(error);
    throw error;
  } finally {
    signal?.removeEventListener('abort', cancelled);
  }
}

/**
 * One sending in a browser page: a POST through `XMLHttpRequest`, for its
 * `upload.onprogress`, the only count of bytes sent every browser has. Its
 * body is a `Blob` of the form's bytes around the source's, which the browser
 * reads as it sends; progress is the part of that count that is the source's.
 * A refusal (4xx/5xx) is the `APIError` every refusal is, and `onFailure` is
 * told of it before the promise rejects. So is a connection that failed, and
 * an answer that is not its declared body. A cancellation rejects with the
 * signal's reason, and `onFailure` is not told of it.
 */
function uploadViaXhr(sending: Sending): Promise<{ resourceId: ResourceId }> {
  const { source, onFailure } = sending;
  if (source instanceof Blob) return sentViaXhr(sending, source);
  return heldOf(source, sending).then(
    (file) => sentViaXhr(sending, file),
    (error: unknown) => {
      // The source's own failure; a cancel is its caller's, and not told.
      if (error instanceof TransportError) onFailure(error, false);
      throw error;
    },
  );
}

/** One sending through `XMLHttpRequest`, of `file`, the source as a `Blob`. */
function sentViaXhr(
  sending: Sending,
  file: Blob,
): Promise<{ resourceId: ResourceId }> {
  const { url, form, length, headers, onProgress, signal, onFailure } = sending;
  const body = new Blob([form.before, file, form.after]);

  return new Promise((resolve, reject) => {
    const xhr = new XMLHttpRequest();

    if (signal?.aborted) {
      reject(signal.reason);
      return;
    }

    try {
      xhr.open(UPLOAD.method, url);
      for (const [name, value] of Object.entries(headers)) {
        xhr.setRequestHeader(name, value);
      }
    } catch (error) {
      // What a browser will not make a request of, it refuses in words that
      // say it: a token that is no header value among them.
      const unmade = APIError.unanswered(
        `${UPLOAD.method} ${UPLOAD.path}`,
        error,
      );
      onFailure(unmade, false);
      reject(unmade);
      return;
    }

    if (onProgress) {
      xhr.upload.onprogress = (e: ProgressEvent) => {
        // The body's bytes sent so far, less the form's before the file's,
        // and never more than the file's.
        const sent = Math.min(
          Math.max(e.loaded - form.before.byteLength, 0),
          file.size,
        );
        if (sent > 0) onProgress(progressOf(sent, length));
      };
    }

    xhr.onload = () => {
      if (xhr.status >= 200 && xhr.status < 300) {
        // Answered, the whole source was sent: said even where the browser
        // said less, and of an empty one.
        onProgress?.(progressOf(file.size, length));
        const answer = {
          status: xhr.status,
          statusText: xhr.statusText,
          json: async (): Promise<unknown> => JSON.parse(xhr.responseText),
        };
        declaredBody(
          'CreateResourceResponse',
          UPLOAD.method,
          UPLOAD.path,
          answer,
          (err) => onFailure(err, false),
        ).then(
          (answered) => resolve({ resourceId: answered.resourceId }),
          reject,
        );
        return;
      }
      const err = APIError.refusal(
        xhr.status,
        xhr.statusText,
        refusalBody(xhr.responseText),
        xhr.getResponseHeader(gatewayHeaders.retryAfter),
      );
      onFailure(err, false);
      reject(err);
    };

    xhr.onerror = () => {
      // Network-level failure (DNS, TCP reset, CORS). XHR gives no status
      // here; the vocabulary files a failed network under `unavailable`.
      const err = APIError.withoutResponse(
        'Network error during upload',
        'network-error',
      );
      onFailure(err, true);
      reject(err);
    };

    signal?.addEventListener(
      'abort',
      () => {
        xhr.abort();
        reject(signal.reason);
      },
      { once: true },
    );

    xhr.send(body);
  });
}
