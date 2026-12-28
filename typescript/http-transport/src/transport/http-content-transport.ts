/**
 * HttpContentTransport — binary I/O over HTTP.
 *
 * Narrow by design, because binary has different backpressure and streaming
 * characteristics than typed command payloads. A read goes through the
 * HttpTransport's ky instance and token, so it is authenticated, renewed,
 * logged and reported as any other request of the transport.
 *
 * An upload makes a resource, with its further files if it brings any
 * (`putBinary`), adds one file to a resource (`putRepresentation`), adds a
 * file's anchored text to its resource (`putAnchoredText`), puts a message to
 * its turn in a conversation (`putMessage`), or keeps a text a model is given
 * (`putGivenText`). All are sent by the same code, and what
 * follows is of each.
 *
 * It takes each file's bytes as a `ByteSource`, and opens it afresh for each
 * sending of the upload: a sending again after no answer, and the sending
 * with a renewed credential, each read it from its first byte. Each opening
 * is released however its sending ends; a release that fails is put on
 * `transport.errors$` as a `TransportError` coded `error`, its cause kept,
 * and never changes the upload's outcome: an upload answered 2xx resolves
 * with its answer, and a failed one fails as it failed. Its multipart body is
 * the form's bytes around each file's (`upload-form.ts`). How it is sent
 * depends on what the runtime offers:
 *
 *   - **A browser page**: through `XMLHttpRequest`, whose `upload.onprogress`
 *     is the only count of bytes sent every browser has, and which sends only
 *     a body the browser holds. A held source, a `Blob` or a `File`, is sent
 *     as it is, uncopied; a produced one is read into a `Blob` for each
 *     sending, since no browser can stream an upload with its progress.
 *   - **Anywhere else** (Node, as a worker, a script or the CLI runs it):
 *     through the transport's `fetch`, the body streamed, a held source
 *     through its own `stream()`, and each file opened when those before it
 *     have been sent. Its progress is each piece of a file the connection has
 *     asked for.
 *
 * Progress is one count of all the files' bytes, never the form's around
 * them, and states the sum of the sources' lengths as the total, or no total
 * where a source states no length. It never says less than it last said, and
 * by the time the upload resolves it has said every byte: the one report of
 * an upload of no bytes says none.
 *
 * Cancelled, an upload rejects with its `signal`'s reason, as an abandoned
 * bus request does, and nothing is put on `transport.errors$`: that stream
 * reports what the transport failed at, and this is the caller's own doing.
 * A source that cannot be opened, fails as it is read, or gives other than
 * the length it states ends the upload with a `TransportError` coded `error`,
 * whose cause is what the source failed with: it is not sent again, and is
 * put on `transport.errors$` as any failure is.
 *
 * An upload carries an `Idempotency-Key` where its route takes one, the same
 * on every attempt at it, and the gateway answers a repeat as it answered the
 * first. One with a key, or by a method that is repeatable without one, is
 * sent once more, as a read is, when the gateway gave no answer or a status
 * `RETRY_RULES.transport` retries for it: after the answer's `Retry-After`,
 * or else `REQUEST_RETRY_PAUSE_MS`. Any other is not: nothing says its repeat
 * is the same upload. A refused credential is renewed once instead, whatever
 * the route, through the transport, and the upload sent with the token given.
 * Only the failure of its last attempt is put on `transport.errors$`.
 *
 * An upload has no deadline (`httpRequestTimeoutMs` in
 * `protocol/specs/src/client/timing.json`): how long it takes is how large it is.
 */

import type {
  AccessToken,
  AddRepresentationResponse,
  AnchoredTextAbsent,
  AnchoredTextAnswer,
  ByteSource,
  Conversation,
  ConversationId,
  ConversationRunDetail,
  GetBinaryOptions,
  ResourceId,
  RunId,
  TurnId,
  PutBinaryOptions,
  PutBinaryProgress,
  CreateResourceResponse,
  GetResourceResponse,
  GetAnnotationsResponse,
} from '@xynolog/core';
import {
  REQUEST_RETRY_PAUSE_MS,
  RETRY_RULES,
  TransportError,
  Binary,
  busLog,
  gatewayQueryParameters,
  gatewayRequestHeaders,
  gatewayResponseHeaders,
  gatewayRoutes,
  givenTextFormats,
  heldOf,
  lengthOf,
  openSource,
  readOfShape,
  releaseFailure,
  repeatable,
  sourceFailure,
  sourcesOf,
  unpackAnchoredText,
  uuidV4,
} from '@xynolog/core';
import {
  ATTR_CONTENT_FORMAT,
  ATTR_CONTENT_SIZE_BYTES,
  ATTR_CONTENT_STREAM,
  ATTR_RESOURCE_ID,
  SPAN_CONTENT_GET,
  SPAN_CONTENT_GET_ANNOTATIONS,
  SPAN_CONTENT_GET_GRAPH,
  SPAN_CONTENT_PUT,
  SpanKind,
  getActiveTraceparent,
  withSpan,
} from '@xynolog/observability';
import type { HttpTransport } from './http-transport';
import { APIError, refusalBody } from './api-error';
import { declaredBody, type Schemas } from './declared-body';
import { pathOf } from './path-of';
import {
  ANCHORED_TEXT,
  anchoredTextFormOf,
  givenTextFormOf,
  messageFormOf,
  representationFormOf,
  resourceFormOf,
  type UploadForm,
} from './upload-form';
import type {
  IContentTransport,
  PutAnchoredTextRequest,
  PutBinaryRequest,
  PutGivenTextRequest,
  PutMessageRequest,
  PutRepresentationRequest,
  ResourceRepresentation,
  ResourceRepresentationStream,
} from '@xynolog/core';

/** An upload, before it is sent. */
interface Upload<Answer extends keyof Schemas> {
  readonly method: string;
  readonly path: string;
  /** Whether its route takes an `Idempotency-Key`. */
  readonly keyed: boolean;
  /** The schema its answer is read as. */
  readonly answer: Answer;
  /** Media type of the file it is about: a new resource's display, or the one added. */
  readonly format: string;
  /** What its line in the bus log says of it, but for its size. */
  readonly logged: Record<string, unknown>;
  /** How many bytes its sources state they are together, if every one states its own. */
  readonly length: number | undefined;
  readonly form: () => UploadForm;
}

/**
 * Why a resource has no anchored text to give, by the status and the body of
 * the refusal that says so; none of a refusal that says something else.
 */
const WHY_ABSENT: Readonly<
  Record<number, (body: unknown) => AnchoredTextAbsent['kind'] | undefined>
> = {
  406: (body) => {
    const said = readOfShape({ ref: 'RepresentationNotAcceptable' }, body);
    if ('fault' in said) return undefined;
    const { code } = said.read as Schemas['RepresentationNotAcceptable'];
    return code === 'not-yet' ? 'not-yet' : 'no-map';
  },
  404: (body) => {
    const said = readOfShape({ ref: 'RepresentationNotFound' }, body);
    if ('fault' in said) return undefined;
    const { code } = said.read as Schemas['RepresentationNotFound'];
    return code === 'representation' ? 'no-map' : undefined;
  },
};

export class HttpContentTransport implements IContentTransport {
  constructor(private readonly transport: HttpTransport) {}

  async putBinary(
    request: PutBinaryRequest,
    options?: PutBinaryOptions,
  ): Promise<{ resourceId: ResourceId }> {
    const { method, path, keyed } = gatewayRoutes.uploadResource;
    const { name, format, storageUri } = request;
    return this.upload(
      {
        method,
        path,
        keyed,
        answer: 'CreateResourceResponse',
        format,
        logged: { name, format, storageUri },
        length: lengthOf(...sourcesOf(request)),
        form: () => resourceFormOf(request),
      },
      options,
    );
  }

  async putRepresentation(
    resourceId: ResourceId,
    request: PutRepresentationRequest,
    options?: PutBinaryOptions,
  ): Promise<AddRepresentationResponse> {
    const route = gatewayRoutes.uploadRepresentation;
    const { format, rel, storageUri } = request;
    return this.upload(
      {
        method: route.method,
        path: pathOf(route.path, { id: resourceId }),
        keyed: route.keyed,
        answer: 'AddRepresentationResponse',
        format,
        logged: { resourceId, format, rel, storageUri },
        length: lengthOf(request.file),
        form: () => representationFormOf(request),
      },
      options,
    );
  }

  async putAnchoredText(
    resourceId: ResourceId,
    request: PutAnchoredTextRequest,
    options?: PutBinaryOptions,
  ): Promise<AddRepresentationResponse> {
    const route = gatewayRoutes.uploadRepresentation;
    const { format, rel } = ANCHORED_TEXT;
    const { contentChecksum } = request;
    return this.upload(
      {
        method: route.method,
        path: pathOf(route.path, { id: resourceId }),
        keyed: route.keyed,
        answer: 'AddRepresentationResponse',
        format,
        logged: { resourceId, format, rel, contentChecksum },
        length: lengthOf(request.file),
        form: () => anchoredTextFormOf(request),
      },
      options,
    );
  }

  async putMessage(
    conversationId: ConversationId,
    turnId: TurnId,
    request: PutMessageRequest,
    options?: PutBinaryOptions,
  ): Promise<CreateResourceResponse> {
    const route = gatewayRoutes.uploadMessage;
    const { name, format } = request;
    return this.upload(
      {
        method: route.method,
        path: pathOf(route.path, { conversationId, turnId }),
        keyed: route.keyed,
        answer: 'CreateResourceResponse',
        format,
        logged: { conversationId, turnId, name, format },
        length: lengthOf(request.file),
        form: () => messageFormOf(request),
      },
      options,
    );
  }

  async putGivenText(
    request: PutGivenTextRequest,
    options?: PutBinaryOptions,
  ): Promise<CreateResourceResponse> {
    const { method, path, keyed } = gatewayRoutes.uploadGivenText;
    const { madeAs, file } = request;
    const format = givenTextFormats[madeAs];
    return this.upload(
      {
        method,
        path,
        keyed,
        answer: 'CreateResourceResponse',
        format,
        logged: { madeAs, format },
        length: lengthOf(file),
        form: () => givenTextFormOf(request),
      },
      options,
    );
  }

  /** Sends an upload, again where that is right, and reads its answer. */
  private upload<Answer extends keyof Schemas>(
    {
      method,
      path,
      keyed,
      answer,
      format,
      logged,
      length,
      form,
    }: Upload<Answer>,
    options: PutBinaryOptions | undefined,
  ): Promise<Schemas[Answer]> {
    return withSpan(
      SPAN_CONTENT_PUT,
      async () => {
        // Made before its line is written: an upload whose form is refused is not sent.
        const body = form();
        busLog(
          'PUT',
          'content',
          {
            ...logged,
            ...(length === undefined ? {} : { sizeBytes: length }),
          },
          undefined,
          undefined,
          getActiveTraceparent(),
        );
        const token = options?.auth ?? this.transport.getToken();
        // A key is one for this upload, the same on every attempt at it.
        const headers = {
          ...this.requestHeaders(token),
          ...(keyed
            ? { [gatewayRequestHeaders.idempotencyKey]: uuidV4() }
            : {}),
          'Content-Type': body.contentType,
        };
        const signal = options?.signal;
        const report = (err: TransportError): void =>
          this.transport.pushError(err);
        const upload = {
          baseUrl: this.transport.baseUrl,
          method,
          path,
          answer,
          form: body,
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
          onFailure: Sending<Answer>['onFailure'],
        ) => {
          const sending = { ...upload, headers: sentHeaders, onFailure };
          return typeof XMLHttpRequest === 'undefined'
            ? uploadViaFetch(fetch, sending)
            : uploadViaXhr(sending);
        };
        const sentAgain = (err: APIError, unanswered: boolean): boolean =>
          !signal?.aborted &&
          (unanswered
            ? repeatable({ method, keyed })
            : RETRY_RULES.transport.retryable({
                status: err.status,
                method,
                keyed,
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
          [ATTR_CONTENT_FORMAT]: format,
          ...(length === undefined
            ? {}
            : { [ATTR_CONTENT_SIZE_BYTES]: length }),
        },
      },
    );
  }

  async getBinary(
    resourceId: ResourceId,
    options?: GetBinaryOptions,
  ): Promise<ResourceRepresentation> {
    return withSpan(
      SPAN_CONTENT_GET,
      async () => {
        const { bytes, contentType } = await this.bytesOf(
          resourceId,
          options,
          {},
          async (response) =>
            Binary(new Uint8Array(await response.arrayBuffer())),
        );
        return { data: bytes, contentType };
      },
      {
        kind: SpanKind.CLIENT,
        attrs: { [ATTR_RESOURCE_ID]: resourceId as unknown as string },
      },
    );
  }

  async getBinaryStream(
    resourceId: ResourceId,
    options?: GetBinaryOptions,
  ): Promise<ResourceRepresentationStream> {
    return withSpan(
      SPAN_CONTENT_GET,
      async () => {
        const { bytes, contentType } = await this.bytesOf(
          resourceId,
          options,
          { stream: true },
          async (response) => {
            if (!response.body) {
              throw new Error('Response body is null - cannot create stream');
            }
            return response.body;
          },
        );
        return { stream: bytes, contentType };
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
   * The answer to a read of a resource's bytes: its display's, or those of
   * the representation whose checksum `options` gives. `taken` is what the
   * bus log says of how they are read, and `read` reads them: what ends the
   * connection before it is done is a failure of the request.
   */
  private async bytesOf<Bytes>(
    resourceId: ResourceId,
    options: GetBinaryOptions | undefined,
    taken: { stream?: true },
    read: (response: Response) => Promise<Bytes>,
  ): Promise<{ bytes: Bytes; contentType: string }> {
    const checksum = options?.checksum;
    busLog(
      'GET',
      'content',
      { resourceId, ...(checksum === undefined ? {} : { checksum }), ...taken },
      undefined,
      undefined,
      getActiveTraceparent(),
    );
    const route = gatewayRoutes.getResourceRepresentation;
    const path = pathOf(route.path, { id: resourceId });
    const query =
      checksum === undefined
        ? ''
        : `?${gatewayQueryParameters.checksum}=${encodeURIComponent(checksum)}`;
    // Pure pipe: this asks for no media type, so the route serves the stored
    // bytes verbatim with their real Content-Type.
    return this.transport.ask(route.method, path, async (http) => {
      const response = await http.get(
        `${this.transport.baseUrl}${path}${query}`,
        { headers: this.requestHeaders(options?.auth) },
      );
      return {
        bytes: await read(response),
        contentType:
          response.headers.get('content-type') || 'application/octet-stream',
      };
    });
  }

  /**
   * A resource's anchored text, asked for by its media type: which of the
   * resource's files that is, the knowledge base says. A refusal that says why
   * there is none is an answer, and is not on `transport.errors$`; bytes that
   * are no anchored text are a failure, and are.
   */
  async getAnchoredText(
    resourceId: ResourceId,
    options?: { auth?: AccessToken },
  ): Promise<AnchoredTextAnswer> {
    return withSpan(
      SPAN_CONTENT_GET,
      async () => {
        busLog(
          'GET',
          'content',
          { resourceId, accept: ANCHORED_TEXT.format },
          undefined,
          undefined,
          getActiveTraceparent(),
        );
        const route = gatewayRoutes.getResourceRepresentation;
        const path = pathOf(route.path, { id: resourceId });
        const url = `${this.transport.baseUrl}${path}`;
        const read = await this.transport.ask(
          route.method,
          path,
          async (http) => {
            const response = await http.get(url, {
              headers: {
                ...this.requestHeaders(options?.auth),
                Accept: ANCHORED_TEXT.format,
              },
              throwHttpErrors: (status) => !(status in WHY_ABSENT),
            });
            if (response.ok)
              return new Uint8Array(await response.arrayBuffer());
            const body = await this.transport.refusalBodyOf(response);
            const kind = WHY_ABSENT[response.status]?.(body);
            if (kind !== undefined) return { kind };
            const refusal = APIError.refusal(
              response.status,
              response.statusText,
              body,
              response.headers.get(gatewayResponseHeaders.retryAfter),
            );
            this.transport.refused({ url, method: route.method }, refusal);
            throw refusal;
          },
        );
        if (!(read instanceof Uint8Array)) return read;
        try {
          return unpackAnchoredText(read);
        } catch (error) {
          if (error instanceof TransportError) this.transport.pushError(error);
          throw error;
        }
      },
      {
        kind: SpanKind.CLIENT,
        attrs: { [ATTR_RESOURCE_ID]: resourceId as unknown as string },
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
    return withSpan(
      SPAN_CONTENT_GET_GRAPH,
      () => {
        busLog(
          'GET',
          'content',
          { resourceId, graph: true },
          undefined,
          undefined,
          getActiveTraceparent(),
        );
        const route = gatewayRoutes.getResourceRepresentationAsLdJson;
        const path = pathOf(route.path, { id: resourceId });
        return this.transport.ask(route.method, path, async (http) =>
          declaredBody(
            'GetResourceResponse',
            route.method,
            path,
            await http.get(`${this.transport.baseUrl}${path}`, {
              headers: {
                ...this.requestHeaders(options?.auth),
                Accept: route.answers,
              },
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
    return withSpan(
      SPAN_CONTENT_GET_ANNOTATIONS,
      () => {
        busLog(
          'GET',
          'content',
          { resourceId, annotations: true },
          undefined,
          undefined,
          getActiveTraceparent(),
        );
        const route = gatewayRoutes.getResourceAnnotations;
        const path = pathOf(route.path, { id: resourceId });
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
   * A conversation, from the gateway's `GET /conversations/:conversationId`:
   * the body is the answer.
   */
  async getConversation(
    conversationId: ConversationId,
    options?: { auth?: AccessToken },
  ): Promise<Conversation> {
    const route = gatewayRoutes.getConversation;
    return this.read(
      'Conversation',
      route.method,
      pathOf(route.path, { conversationId }),
      { conversationId },
      options?.auth,
    );
  }

  /**
   * A run over a conversation, from the gateway's
   * `GET /conversations/:conversationId/runs/:runId`: the body is the answer.
   */
  async getConversationRun(
    conversationId: ConversationId,
    runId: RunId,
    options?: { auth?: AccessToken },
  ): Promise<ConversationRunDetail> {
    const route = gatewayRoutes.getConversationRun;
    return this.read(
      'ConversationRunDetail',
      route.method,
      pathOf(route.path, { conversationId, runId }),
      { conversationId, runId },
      options?.auth,
    );
  }

  /** Asks for `path`, and reads the body as `answer`. `logged` is what the bus log says it is a read of. */
  private read<Answer extends keyof Schemas>(
    answer: Answer,
    method: string,
    path: string,
    logged: Record<string, unknown>,
    auth: AccessToken | undefined,
  ): Promise<Schemas[Answer]> {
    busLog(
      'GET',
      'content',
      logged,
      undefined,
      undefined,
      getActiveTraceparent(),
    );
    return this.transport.ask(method, path, async (http) =>
      declaredBody(
        answer,
        method,
        path,
        await http.get(`${this.transport.baseUrl}${path}`, {
          headers: this.requestHeaders(auth),
        }),
        (failure) => this.transport.pushError(failure),
      ),
    );
  }

  dispose(): void {
    // HttpContentTransport has no resources of its own; HttpTransport owns
    // the ky instance and token subject. No-op is correct here.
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

/** One sending of an upload: its body is made afresh from its sources. */
interface Sending<Answer extends keyof Schemas> {
  readonly baseUrl: string;
  readonly method: string;
  readonly path: string;
  /** The schema its answer is read as. */
  readonly answer: Answer;
  readonly form: UploadForm;
  /** How many bytes its sources state they are together, if every one states its own. */
  readonly length: number | undefined;
  readonly headers: Record<string, string>;
  readonly onProgress: PutBinaryProgress | undefined;
  readonly signal: AbortSignal | undefined;
  /**
   * Told of each failure before the promise rejects with it, and whether it
   * is a sending the gateway never answered: its connection failed, or closed
   * before any response. One the runtime would not make is not that, and nor
   * is a source's own failure.
   */
  readonly onFailure: (error: TransportError, unanswered: boolean) => void;
  /**
   * Told when releasing an opening of a source fails: reported, and never
   * the upload's outcome, which is its answer's, or the failure that ended
   * its sending.
   */
  readonly onReleaseFailure: (error: TransportError) => void;
}

/** How many of the files' bytes are sent, and how many their sources state they are. */
const progressOf = (
  bytesUploaded: number,
  length: number | undefined,
): Parameters<PutBinaryProgress>[0] =>
  length === undefined
    ? { bytesUploaded }
    : { bytesUploaded, totalBytes: length };

/**
 * One sending's body, outside a browser: for each file, the form's bytes
 * before it, then its source opened afresh and handed to the connection a
 * piece at a time, and at the end the form's bytes after. A piece is reported
 * when the connection asks for it and never ahead of that, so what is
 * reported is what has been handed over, counted in the files' bytes alone.
 * Once its caller has cancelled, it hands over and reports nothing more.
 *
 * The first source is opened, and its first bytes read, by `opened`, which
 * the sending awaits before its request is made: a source that fails there,
 * as a held file found another size does, fails the sending with nothing
 * sent. Each after it is opened once the one before has been sent, so one is
 * open at a time. It is released once read to its end, or by `release`, which
 * the sending calls however it ends: answered, failed or cancelled. Once
 * released, the body gives no more. A source that fails, or gives other than
 * the length it states, ends the body, and `failure` says why.
 */
function streamedBody(sending: Sending<keyof Schemas>): {
  body: ReadableStream<Uint8Array>;
  opened: () => Promise<TransportError | undefined>;
  failure: () => TransportError | undefined;
  release: () => Promise<void>;
} {
  const { form, length, onProgress, signal, onReleaseFailure } = sending;
  const unsent = [...form.files];
  let file = unsent.shift();
  /** Whether the form's bytes before `file`'s are sent, and its own are next. */
  let begun = false;
  let reader: ReadableStreamDefaultReader<Uint8Array> | undefined;
  let rest: Uint8Array | undefined;
  let ended = false;
  /** How many of `file`'s bytes are sent, and how many of all the files'. */
  let given = 0;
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
  // The next bytes of `source`, into `rest`, or its end, which is held to the
  // length it states: every byte before it has been sent by then.
  const fill = async (source: ByteSource): Promise<void> => {
    while (rest === undefined && !ended) {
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
        const stated = lengthOf(source);
        if (stated !== undefined && given !== stated)
          throw new Error(`it gave ${given} bytes, and states ${stated}`);
        ended = true;
      } else if (read.value.byteLength > 0) rest = read.value;
    }
  };
  const filled = async (
    source: ByteSource,
  ): Promise<TransportError | undefined> => {
    try {
      await fill(source);
      return undefined;
    } catch (error) {
      failed = sourceFailure(error);
      await release();
      return failed;
    }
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
        if (file !== undefined && begun) {
          const { source } = file;
          const unread = await filled(source);
          if (unread !== undefined) {
            controller.error(unread);
            return;
          }
          if (rest !== undefined) {
            const piece = rest.subarray(0, UPLOAD_PIECE_BYTES);
            rest =
              piece.byteLength < rest.byteLength
                ? rest.subarray(piece.byteLength)
                : undefined;
            given += piece.byteLength;
            const stated = lengthOf(source);
            if (stated !== undefined && given > stated) {
              failed = sourceFailure(
                new Error(`it gave more bytes than the ${stated} it states`),
              );
              await release();
              controller.error(failed);
              return;
            }
            sent += piece.byteLength;
            controller.enqueue(piece);
            onProgress?.(progressOf(sent, length));
            return;
          }
          file = unsent.shift();
          begun = false;
          ended = false;
          given = 0;
        }
        if (file !== undefined) {
          begun = true;
          controller.enqueue(file.before);
          return;
        }
        // An upload of no bytes is reported too: none of it, all of it.
        if (sent === 0) onProgress?.(progressOf(0, length));
        controller.enqueue(form.after);
        controller.close();
      },
      cancel: release,
    },
    { highWaterMark: 0 },
  );
  return {
    body,
    opened: async () => file && filled(file.source),
    failure: () => failed,
    release,
  };
}

/**
 * How much of a file is handed to the connection at a time: the grain an
 * upload's progress is reported in.
 */
const UPLOAD_PIECE_BYTES = 64 * 1024;

/**
 * One sending outside a browser (Node, as a worker, a script or the CLI runs
 * it): a request through the transport's `fetch`, its body streamed
 * (`streamedBody`). When every source states its length, the whole body's is
 * stated in `Content-Length`, as it is for a body that is not streamed; when
 * one states none, the body is sent chunked. A refusal (4xx/5xx) is the
 * `APIError` every refusal is, and `onFailure` is told of it before the
 * promise rejects. So is a connection that failed, and an answer that is not
 * its declared body. A request the runtime will not make, of a token that is
 * no header value, is one that got no answer, and was never sent. A
 * cancellation rejects with the signal's reason, and `onFailure` is not told
 * of it.
 */
async function uploadViaFetch<Answer extends keyof Schemas>(
  fetch: typeof globalThis.fetch,
  sending: Sending<Answer>,
): Promise<Schemas[Answer]> {
  const { method, path, form, length, headers, signal, onFailure } = sending;
  if (signal?.aborted) throw signal.reason;
  const { body, opened, failure, release } = streamedBody(sending);
  try {
    const unread = await opened();
    if (unread !== undefined) {
      onFailure(unread, false);
      throw unread;
    }
    // A streamed body is sent as it is read, before any answer: `duplex`,
    // which the DOM's `RequestInit` does not name yet.
    const init: RequestInit & { duplex: 'half' } = {
      method,
      headers:
        length === undefined
          ? headers
          : {
              ...headers,
              'Content-Length': String(
                form.files.reduce(
                  (bytes, { before }) => bytes + before.byteLength,
                  length + form.after.byteLength,
                ),
              ),
            },
      body,
      duplex: 'half',
      ...(signal ? { signal } : {}),
    };
    let request: Request;
    try {
      request = new Request(`${sending.baseUrl}${path}`, init);
    } catch (error) {
      const unmade = APIError.unanswered(`${method} ${path}`, error);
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
      const unanswered = APIError.unanswered(`${method} ${path}`, error);
      onFailure(unanswered, true);
      throw unanswered;
    }
    try {
      if (!response.ok) {
        const refused = APIError.refusal(
          response.status,
          response.statusText,
          refusalBody(await response.text()),
          response.headers.get(gatewayResponseHeaders.retryAfter),
        );
        onFailure(refused, false);
        throw refused;
      }
      return await declaredBody(sending.answer, method, path, response, (err) =>
        onFailure(err, false),
      );
    } catch (error) {
      if (signal?.aborted) throw signal.reason;
      throw error;
    }
  } finally {
    await release();
  }
}

/**
 * One sending in a browser page: a request through `XMLHttpRequest`, for its
 * `upload.onprogress`, the only count of bytes sent every browser has. Its
 * body is a `Blob` of the form's bytes around the files', which the browser
 * reads as it sends; progress is the part of that count that is the files'.
 * A refusal (4xx/5xx) is the `APIError` every refusal is, and `onFailure` is
 * told of it before the promise rejects. So is a connection that failed, and
 * an answer that is not its declared body. A cancellation rejects with the
 * signal's reason, and `onFailure` is not told of it.
 */
async function uploadViaXhr<Answer extends keyof Schemas>(
  sending: Sending<Answer>,
): Promise<Schemas[Answer]> {
  const { form, signal, onFailure, onReleaseFailure } = sending;
  const files: { before: Uint8Array<ArrayBuffer>; held: Blob }[] = [];
  try {
    for (const { before, source } of form.files)
      files.push({
        before,
        // A produced source is read whole into a `Blob` for each sending,
        // since no browser sends a streamed body with its progress.
        held:
          source instanceof Blob
            ? source
            : await heldOf(source, signal, onReleaseFailure),
      });
  } catch (error) {
    // A source's own failure; a cancel is its caller's, and not told.
    if (error instanceof TransportError) onFailure(error, false);
    throw error;
  }
  return sentViaXhr(sending, files);
}

/** One sending through `XMLHttpRequest`, of `files`, each source as a `Blob`. */
function sentViaXhr<Answer extends keyof Schemas>(
  sending: Sending<Answer>,
  files: readonly { before: Uint8Array<ArrayBuffer>; held: Blob }[],
): Promise<Schemas[Answer]> {
  const { method, path, form, length, headers, onProgress, signal, onFailure } =
    sending;
  const body = new Blob([
    ...files.flatMap(({ before, held }) => [before, held]),
    form.after,
  ]);
  // How many of the files' bytes are among the body's first `loaded`: never
  // the form's between them.
  const sentOf = (loaded: number): number => {
    let at = 0;
    let sent = 0;
    for (const { before, held } of files) {
      at += before.byteLength;
      sent += Math.min(Math.max(loaded - at, 0), held.size);
      at += held.size;
    }
    return sent;
  };

  return new Promise((resolve, reject) => {
    const xhr = new XMLHttpRequest();

    if (signal?.aborted) {
      reject(signal.reason);
      return;
    }

    try {
      xhr.open(method, `${sending.baseUrl}${path}`);
      for (const [name, value] of Object.entries(headers)) {
        xhr.setRequestHeader(name, value);
      }
    } catch (error) {
      // What a browser will not make a request of, it refuses in words that
      // say it: a token that is no header value among them.
      const unmade = APIError.unanswered(`${method} ${path}`, error);
      onFailure(unmade, false);
      reject(unmade);
      return;
    }

    if (onProgress) {
      xhr.upload.onprogress = (e: ProgressEvent) => {
        const sent = sentOf(e.loaded);
        if (sent > 0) onProgress(progressOf(sent, length));
      };
    }

    xhr.onload = () => {
      if (xhr.status >= 200 && xhr.status < 300) {
        // Answered, every file was sent whole: said even where the browser
        // said less, and of an upload of no bytes.
        onProgress?.(progressOf(sentOf(body.size), length));
        const answered = {
          status: xhr.status,
          statusText: xhr.statusText,
          text: async (): Promise<string> => xhr.responseText,
        };
        declaredBody(sending.answer, method, path, answered, (err) =>
          onFailure(err, false),
        ).then(resolve, reject);
        return;
      }
      const err = APIError.refusal(
        xhr.status,
        xhr.statusText,
        refusalBody(xhr.responseText),
        xhr.getResponseHeader(gatewayResponseHeaders.retryAfter),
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
