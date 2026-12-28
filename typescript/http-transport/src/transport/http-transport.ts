/**
 * HttpTransport — the HTTP/SSE implementation of ITransport.
 *
 * The remote half of a transport-agnostic client. Owns everything that
 * crosses the wire in remote mode: the bus actor (SSE + POST /bus/emit),
 * auth/admin/exchange/system HTTP endpoints, and connection-state plumbing.
 *
 * Does NOT own the local coordination bus — that lives on `XynologClient`.
 * `bridgeInto(bus)` wires SSE-received events into the caller-supplied bus
 * once at construction.
 */

import ky, {
  HTTPError,
  NetworkError,
  TimeoutError,
  type AfterResponseState,
  type KyInstance,
  type RetryOptions,
} from 'ky';
import { BehaviorSubject, Observable } from 'rxjs';
import type {
  AccessToken,
  BaseUrl,
  EventBus,
  EventMap,
  Logger,
  MediaTokenRequest,
  MediaUrl,
  ResourceId,
  ProtectedResourceMetadata,
} from '@xynolog/core';
import {
  KeptForFirstReader,
  TransportError,
  gatewayApiKeys,
  gatewayQueryParameters,
  gatewayRequestHeaders,
  gatewayResponseHeaders,
  gatewayRoutes,
  relayFrames,
  sendingTrace,
} from '@xynolog/core';
import {
  ATTR_BUS_CHANNEL,
  ATTR_BUS_SCOPE,
  SPAN_BUS_EMIT,
  SpanKind,
  TELEMETRY_CHANNEL,
  recordBusSent,
  withSpan,
  withTraceparent,
} from '@xynolog/observability';
import {
  createActorStateUnit,
  renewedToken,
  type ActorStateUnit,
} from './actor-state-unit';
import { APIError, refusalBody, refusesCredential } from './api-error';
import { declaredBody } from './declared-body';
import { fetchOf } from './fetch-of';
import { pathOf } from './path-of';
import type {
  ConnectionState,
  IGatewayOperations,
  ITransport,
  HealthResponse,
  StatusResponse,
  UserResponse,
} from '@xynolog/core';
import {
  asDeclared,
  REQUEST_RETRY_PAUSE_MS,
  RETRY_RULES,
  RESOURCE_SCOPED_CHANNELS,
  watched,
  type TransportTiming,
  type Watched,
} from '@xynolog/core';
import type { Envelope, Frame, Refused, TraceCarrier } from '@xynolog/core';

/**
 * Renews a token the gateway refused. `refused` is the token the refused
 * request carried, null when it carried none: a refresher that holds another
 * token by now answers with that one and renews nothing. It answers with the
 * token to send in place of `refused`, or null when there is none to give.
 */
export type TokenRefresher = (refused: string | null) => Promise<string | null>;

export interface HttpTransportConfig {
  baseUrl: BaseUrl;
  /** The token, read and never written here: headers read its current value. */
  token$?: Watched<AccessToken | null>;
  logger?: Logger;
  /**
   * Renews a refused credential (a 401, or a 429 `refusal-rate`): asked once
   * for a request, an emit, or an outage of the stream, which is then sent
   * again with the token it gives. Absent, a refused credential is final.
   */
  tokenRefresher?: TokenRefresher;
  /**
   * B17 — persistence thunks for the last seen persisted SSE id PER
   * SCOPE, passed through to the actor state unit. See
   * {@link ActorStateUnitOptions}.
   */
  loadLastEventIds?: () => ReadonlyMap<ResourceId, string> | null;
  saveLastEventId?: (scope: ResourceId, id: string) => void;
  /**
   * The global SSE channel set this transport subscribes; it assumes none of
   * its own. A full client gives it `BRIDGED_CHANNELS`: it must receive every
   * operation's reply channel, or its `Bus.request`s time out. A
   * narrow-profile process (the worker) gives it exactly the reply channels
   * for the operations it awaits, and is sent no frame on any other global
   * channel. A `Bus.request` on an operation whose replies are outside this
   * set fails fast with `bus.unsubscribed` (see `BusPrimitive`).
   */
  channels: readonly (keyof EventMap)[];
  /** The transport's timing: the deadlines, retry budget and cadence of its stream, its emits and its own requests. */
  timing: TransportTiming;
  /**
   * What every request of the transport is sent with: its stream, its emits,
   * its own requests and its content's. The certificates trusted, and the
   * proxy, are this fetch's. Absent, the runtime's own `fetch`.
   */
  fetch?: typeof fetch;
}

/**
 * The gateway's refusal of a request. `error.data` is its body: ky reads a
 * refused response before any hook runs, and nothing can be read from
 * `error.response` after it.
 */
function refusalOf(error: HTTPError): APIError {
  const { response, data } = error;
  return APIError.refusal(
    response.status,
    response.statusText,
    data,
    response.headers.get(gatewayResponseHeaders.retryAfter),
  );
}

/**
 * A refused response's body as text, read within `deadlineMs`, as ky reads
 * the refusal it reports: a body not read by then, or not read at all, is
 * `''`, a refusal that says nothing.
 */
async function refusalText(
  response: Response,
  deadlineMs: number,
): Promise<string> {
  if (response.body === null) return '';
  const reader = response.body.getReader();
  let cut = false;
  const deadline = setTimeout(() => {
    cut = true;
    reader.cancel().catch(() => {
      // The body was given up on: how its cancellation went changes nothing.
    });
  }, deadlineMs);
  try {
    const decoder = new TextDecoder();
    let text = '';
    for (;;) {
      const { done, value } = await reader.read();
      if (done) return cut ? '' : text + decoder.decode();
      text += decoder.decode(value, { stream: true });
    }
  } catch {
    return '';
  } finally {
    clearTimeout(deadline);
  }
}

/**
 * A request the gateway never answered: the connection failed, or the
 * request's own deadline passed.
 */
function unansweredOf(request: Request, error: Error): APIError {
  return APIError.withoutResponse(
    `${request.method} ${new URL(request.url).pathname} got no answer: ${error.message}`,
    error.name,
  );
}

/**
 * Ask ky for a request of `method` at `path`, and hand back what it answers.
 *
 * ky makes its request before any hook of its own runs, and the runtime
 * refuses to make one of a token that is no header value, or of an address
 * that is no URL or carries a credential. ky rejects with the refusal as the
 * runtime made it, a `TypeError`, the way `fetch` reports one. An `ask` that
 * reads the answer's body too rejects with one where the body stops coming. So
 * a `TypeError` is a request that was never made, or whose answer never came
 * whole, and either got no answer (`APIError.unanswered`): ky's own errors are
 * none, and by then its hooks have made each of them the error the caller is
 * given. `unanswered` is told of it before it is thrown. Anything else is
 * handed back as it is.
 */
async function asked<T>(
  method: string,
  path: string,
  ask: () => PromiseLike<T>,
  unanswered?: (failure: APIError) => void,
): Promise<T> {
  try {
    return await ask();
  } catch (error) {
    if (!(error instanceof TypeError)) throw error;
    const failure = APIError.unanswered(`${method} ${path}`, error);
    unanswered?.(failure);
    throw failure;
  }
}

/**
 * What a failed request is reported as: the gateway's refusal, or that it
 * never answered. Anything else — the caller's own abort, a fault in a
 * hook — is not the gateway's doing, and is handed back as it is.
 */
function reportedAs(request: Request, error: Error): Error {
  if (error instanceof HTTPError) return refusalOf(error);
  if (error instanceof NetworkError || error instanceof TimeoutError)
    return unansweredOf(request, error);
  return error;
}

/** Whether ky's refused request had its credential refused: ky has read the body by the time it asks. */
const refusedCredential = (error: Error): boolean =>
  error instanceof HTTPError &&
  refusesCredential(error.response.status, error.data);

/**
 * How every request is made a second time, whether or not anything renews
 * its token: once, after `REQUEST_RETRY_PAUSE_MS`, for the statuses
 * `RETRY_RULES.transport` approves of its method and its `Idempotency-Key`,
 * or when it got no answer at all and a repeat cannot cause a second effect.
 * Where a refresher is configured, the renewal in the transport's
 * `afterResponse` hook spends the same one attempt. A refused credential is
 * never retried: it is renewed, or final.
 *
 * **`statusCodes` is a superset PRE-FILTER, not the decision**, and ky's
 * default `methods` are the idempotent ones: a request that carries a key,
 * an upload, adds its own method to them. `shouldRetry` is the
 * authoritative gate and rejects what the lists over-admit; the hooks
 * suite's census test pins that `statusCodes` stays a superset of what
 * `RETRY_RULES.transport` can approve, so the two cannot drift apart.
 */
const RETRY: RetryOptions = {
  limit: 1,
  statusCodes: [408, 413, 429, 500, 502, 503, 504],
  delay: () => REQUEST_RETRY_PAUSE_MS,
  // A refused credential first: it is never asked of the rule, which would
  // retry a 429 `refusal-rate` after its `Retry-After` with the token
  // refused. Then one rule, stated in core with its reasoning: every other
  // status only where a repeat cannot cause a second effect, on an
  // idempotent method or a request that carries an Idempotency-Key. A POST
  // with no key that got a 502 may already have been processed.
  //
  // Narrowing only — `false` or `undefined`, never `true`. A `true` here
  // would bypass ky's own remaining checks, including the one that retries
  // `413` only when the response carries a retry-timing header. Deferring
  // keeps that behavior exactly as it is.
  shouldRetry: ({ error }: { error: Error }): false | undefined =>
    refusedCredential(error) ||
    (error instanceof HTTPError &&
      !RETRY_RULES.transport.retryable({
        status: error.response.status,
        method: error.request.method,
        keyed: error.request.headers.has(gatewayRequestHeaders.idempotencyKey),
      }))
      ? false
      : undefined,
};

/**
 * How the ask of who a token is is made a second time: once, after
 * `REQUEST_RETRY_PAUSE_MS`, only when it got no answer at all. A status is an
 * answer, a 503 among them, so none is asked again: the `transport` rule's
 * status retries are not the ask's (session/cases.json, `startup`).
 */
const ASKED_AGAIN_ON_NO_ANSWER: RetryOptions = {
  limit: 1,
  statusCodes: [],
  delay: () => REQUEST_RETRY_PAUSE_MS,
};

const withoutTrailingSlash = (baseUrl: BaseUrl): BaseUrl =>
  (baseUrl.endsWith('/') ? baseUrl.slice(0, -1) : baseUrl) as BaseUrl;

const CURRENT_USER = gatewayRoutes.getCurrentUser;

/**
 * Ask the gateway at `baseUrl` who `token` is: one request, by a caller that
 * holds nothing else. There is no transport behind it, so no stream is
 * opened for it, and nothing renews the token: a refusal is the answer. A
 * session asks this of a credential it found stored, before it trusts it.
 * One that got no answer is sent once more, and the two are one ask; one
 * answered with any status is not (`ASKED_AGAIN_ON_NO_ANSWER`).
 * The request has `timing`'s `httpRequestTimeoutMs`, and is sent with
 * `fetch`, or the runtime's own.
 */
export function currentUserOf(
  baseUrl: BaseUrl,
  token: AccessToken,
  timing: TransportTiming,
  fetch?: typeof globalThis.fetch,
): Promise<UserResponse> {
  return asked(CURRENT_USER.method, CURRENT_USER.path, async () =>
    declaredBody(
      'UserResponse',
      CURRENT_USER.method,
      CURRENT_USER.path,
      await ky.get(`${withoutTrailingSlash(baseUrl)}${CURRENT_USER.path}`, {
        headers: { Authorization: `Bearer ${token}` },
        timeout: timing.httpRequestTimeoutMs,
        retry: ASKED_AGAIN_ON_NO_ANSWER,
        fetch: fetchOf(fetch),
        hooks: {
          beforeError: [
            async ({ request, error }) => {
              const reported = reportedAs(request, error);
              if (reported !== error) throw reported;
              return error;
            },
          ],
        },
      }),
    ),
  );
}

export class HttpTransport implements ITransport, IGatewayOperations {
  readonly baseUrl: BaseUrl;
  private readonly http: KyInstance;
  private readonly token$: Watched<AccessToken | null>;
  private readonly logger?: Logger;
  private readonly failures = new KeptForFirstReader<TransportError>();
  /**
   * Stream of `APIError` instances surfaced from any HTTP request just
   * before the transport throws to the caller. Satisfies the `ITransport`
   * `errors$` contract — see `@xynolog/core/transport.ts`. Of the failures
   * met before its first reader, the latest
   * `ERRORS_KEPT_FOR_FIRST_READER_COUNT` are kept for it, in the order met;
   * what is still kept when the transport is disposed is dropped.
   */
  readonly errors$: Observable<TransportError> = this.failures.said$;

  private _actor: ActorStateUnit | null = null;
  private _actorStarted = false;
  private disposed = false;

  /**
   * Per-resource subscription ref-counts. Distinct
   * resources COMPOSE — each key's first subscribe adds its scoped channels
   * to the actor's matrix, its last release removes them; keys are fully
   * independent. Local fan-out for scoped channels is a SINGLETON wired in
   * the actor getter (one delivery per event regardless of how many scopes
   * are held), so entries here are counts only.
   */
  private readonly scopeRefCounts = new Map<ResourceId, number>();

  /** Buses we've been asked to bridge wire events into. */
  private readonly bridges: EventBus[] = [];

  private readonly config: HttpTransportConfig;
  private readonly timing: TransportTiming;

  /**
   * The fetch every request of the transport is sent with. ky sends the
   * transport's own requests with it, and `HttpContentTransport` sends an
   * upload outside a browser with it, its body opened afresh for each sending.
   */
  readonly fetch: typeof fetch;

  constructor(config: HttpTransportConfig) {
    const { baseUrl, logger, tokenRefresher } = config;
    this.config = config;
    this.fetch = fetchOf(config.fetch);
    this.timing = config.timing;
    const { httpRequestTimeoutMs } = this.timing;

    this.baseUrl = withoutTrailingSlash(baseUrl);
    this.token$ =
      config.token$ ?? watched(new BehaviorSubject<AccessToken | null>(null));
    this.logger = logger;

    this.http = ky.create({
      timeout: httpRequestTimeoutMs,
      retry: RETRY,
      fetch: this.fetch,
      hooks: {
        beforeRequest: [
          ({ request }) => {
            if (this.logger) {
              this.logger.debug('HTTP Request', {
                type: 'http_request',
                url: request.url,
                method: request.method,
                timestamp: Date.now(),
                hasAuth: request.headers.has('Authorization'),
              });
            }
          },
        ],
        afterResponse: [
          ({ request, response }) => {
            if (this.logger) {
              this.logger.debug('HTTP Response', {
                type: 'http_response',
                url: request.url,
                method: request.method,
                status: response.status,
                statusText: response.statusText,
              });
            }
            return response;
          },
          ...(tokenRefresher
            ? [
                // A refused credential is renewed, never retried
                // (protocol/contract/TRANSPORT-CONTRACT.md § A refused credential):
                // the refresher is asked once, and the request sent again at
                // once with the token it gives. ky's forced retry is what sends
                // it: it neither waits out a `Retry-After` nor asks
                // `shouldRetry`. Given no token, or the one refused, the
                // refusal goes on to `beforeError` as `unauthorized`. So does a
                // refusal of the renewed token: the forced retry spent the one
                // attempt `limit` allows, so nothing sends it a third time.
                async ({
                  request,
                  response,
                  retryCount,
                }: AfterResponseState) => {
                  if (response.ok || retryCount > 0) return undefined;
                  const said = await refusalText(
                    response,
                    httpRequestTimeoutMs,
                  );
                  if (!refusesCredential(response.status, refusalBody(said)))
                    return undefined;
                  const sent = request.headers.get('Authorization');
                  const renewed = await this.renewal(
                    sent === null ? null : sent.replace(/^Bearer /, ''),
                  );
                  if (renewed === null) return undefined;
                  try {
                    request.headers.set('Authorization', `Bearer ${renewed}`);
                  } catch {
                    // A token the runtime will not carry is no renewal either,
                    // and the runtime says the token in refusing it.
                    return undefined;
                  }
                  return ky.retry({ delay: 0, code: 'credential-renewed' });
                },
              ]
            : []),
        ],
        beforeError: [
          async ({ request, error }) => {
            const reported = reportedAs(request, error);
            if (reported === error) return error;
            // A refusal and a request that was never answered are both on
            // `errors$`, as the `APIError` the caller is also given.
            if (reported instanceof APIError) {
              if (error instanceof HTTPError) this.refused(request, reported);
              else this.failures.say(reported);
            }
            throw reported;
          },
        ],
      },
    });

    // Auto-start the bus actor once a token arrives.
    this.token$.subscribe((token) => {
      if (token && !this._actorStarted && !this.disposed) {
        this._actorStarted = true;
        this.actor.start();
      }
    });
  }

  // ── Lazy actor construction + per-channel fan-in to bridges ───────────
  //
  // The stream's machinery, made when it is first needed. It is the
  // transport's own: callers use emit/on/stream/state$.

  private get actor(): ActorStateUnit {
    if (!this._actor) {
      this._actor = createActorStateUnit({
        baseUrl: this.baseUrl,
        token: () => this.token$.getValue() ?? '',
        channels: [...this.config.channels],
        timing: this.timing,
        ...(this.config.loadLastEventIds
          ? { loadLastEventIds: this.config.loadLastEventIds }
          : {}),
        ...(this.config.saveLastEventId
          ? { saveLastEventId: this.config.saveLastEventId }
          : {}),
        ...(this.config.fetch ? { fetch: this.config.fetch } : {}),
        // The SAME hook a refused request is renewed with — the stream asks
        // it once per outage before parking `unauthenticated`, an emit once
        // per emit, and no second refresh mechanism exists.
        ...(this.config.tokenRefresher
          ? { tokenRefresher: this.config.tokenRefresher }
          : {}),
      });
      // Refused connects surface on the transport's contract stream too —
      // an SSE subscribe IS an HTTP request, refused as an `APIError` like
      // any other.
      this._actor.errors$.subscribe((e) => this.failures.say(e));
      // One fan-in per channel, wired once for the actor's lifetime — the
      // globally-subscribed set AND the resource-scoped set (disjoint by the
      // bus-invariants guard). Scoped events only arrive for scopes in the
      // actor's matrix (gateway-authoritative filtering), so an always-on
      // scoped fan-in delivers nothing while no scope is held — and exactly
      // ONCE per event however many scopes are held (a bridge
      // subscription per scope would duplicate delivery N×).
      //
      // `relayFrames` owns the hop itself (envelope and trace carried, scope
      // not). The sink fans out to `this.bridges`, which `bridgeInto` appends
      // to after this is wired, so it must be read per frame rather than
      // captured.
      relayFrames(
        this._actor,
        {
          emitFrame: (channel, frame) => {
            // A payload that is not its channel's is published as its refusal.
            const declared = {
              ...frame,
              payload: asDeclared(channel, frame.payload, frame),
            };
            for (const bus of this.bridges) bus.emitFrame(channel, declared);
          },
        },
        [...this.config.channels, ...RESOURCE_SCOPED_CHANNELS],
        // `EventBus.emitFrame` is synchronous, so this never fires; it is the
        // honest answer rather than an omission the relay has to guard against.
        (channel, error) =>
          this.logger?.error('Bridge relay failed', { channel, error }),
      );
    }
    return this._actor;
  }

  // ── ITransport — bus primitives ───────────────────────────────────────

  async emit<K extends keyof EventMap>(
    channel: K,
    payload: EventMap[K],
    envelope?: Envelope,
    signal?: AbortSignal,
    trace?: TraceCarrier,
  ): Promise<number | undefined> {
    recordBusSent(channel as string, envelope?.scope);
    // The emit's span is begun in the trace it is sent in: the given one,
    // unless the active span is of that trace and is kept. So its request is
    // sent in that trace whatever tracer is installed. Where no context
    // manager carries it, the actor sends in it all the same.
    const sending = () =>
      this.emitInSpan(channel, payload, envelope, signal, trace);
    return sendingTrace(trace) === trace
      ? withTraceparent(trace, sending)
      : sending();
  }

  private emitInSpan<K extends keyof EventMap>(
    channel: K,
    payload: EventMap[K],
    envelope: Envelope | undefined,
    signal: AbortSignal | undefined,
    trace: TraceCarrier | undefined,
  ): Promise<number | undefined> {
    return withSpan(
      SPAN_BUS_EMIT.replace(TELEMETRY_CHANNEL, channel as string),
      async () => {
        try {
          return await this.actor.emit(
            channel,
            payload,
            envelope,
            signal,
            trace,
          );
        } catch (error) {
          // A refused emit is a transport failure like any other, so it is
          // reported where the others are before its caller hears it. One
          // its caller gave up is not the transport's failure.
          if (error instanceof TransportError && !signal?.aborted)
            this.pushError(error);
          throw error;
        }
      },
      {
        kind: SpanKind.PRODUCER,
        attrs: {
          [ATTR_BUS_CHANNEL]: channel as string,
          ...(envelope?.scope ? { [ATTR_BUS_SCOPE]: envelope.scope } : {}),
        },
      },
    );
  }

  on<K extends keyof EventMap>(
    channel: K,
    handler: (payload: EventMap[K] | Refused) => void,
  ): () => void {
    const sub = this.actor.stream(channel).subscribe(handler);
    return () => sub.unsubscribe();
  }

  stream<K extends keyof EventMap>(
    channel: K,
  ): Observable<EventMap[K] | Refused> {
    return this.actor.stream(channel);
  }

  frames<K extends keyof EventMap>(
    channel: K,
  ): Observable<Frame<EventMap[K] | Refused>> {
    return this.actor.frames(channel);
  }

  /**
   * Wire this transport's SSE fan-in into the given bus. Every global
   * channel it was given (and subsequently per-resource scoped channels
   * opened by `subscribeToResource`) is published on the bus, as its
   * channel types it; one that is not its channel's, or that the stream
   * refused, is published as its `Refused`, in its place.
   * Safe to call multiple times — each bus is added to the fan-out list.
   */
  bridgeInto(bus: EventBus): void {
    this.bridges.push(bus);
  }

  /**
   * B17 — the places kept for the stream's scopes, read once persistence
   * attaches after the transport was made: each fills a scope this
   * transport holds no place for, and is sent from the next connect on.
   */
  restoreLastEventIds(places: ReadonlyMap<ResourceId, string>): void {
    this.actor.restoreLastEventIds(places);
  }

  subscribeToResource(resourceId: ResourceId): () => void {
    const count = this.scopeRefCounts.get(resourceId) ?? 0;
    this.scopeRefCounts.set(resourceId, count + 1);
    if (count === 0) {
      this.actor.addChannels([...RESOURCE_SCOPED_CHANNELS], resourceId);
    }

    let called = false;
    return () => {
      if (called) return;
      called = true;
      const remaining = (this.scopeRefCounts.get(resourceId) ?? 0) - 1;
      if (remaining > 0) {
        this.scopeRefCounts.set(resourceId, remaining);
        return;
      }
      this.scopeRefCounts.delete(resourceId);
      this.actor.removeChannels([...RESOURCE_SCOPED_CHANNELS], resourceId);
    };
  }

  get state$(): Observable<ConnectionState> {
    return this.actor.state$;
  }

  /**
   * Correlated-reply retention, client side (see
   * `protocol/contract/TRANSPORT-HTTP.md`): `Bus.request` registers its cid
   * here before emitting; the actor carries the tracked set as
   * `pendingReplies` on every subscribe body, so a reply published while
   * the connection was down replays from the server's retention buffer on
   * reconnect instead of being lost.
   */
  trackReply(correlationId: string): () => void {
    return this.actor.trackReply(correlationId);
  }

  /**
   * `Bus.request`'s fail-fast probe (`BusPrimitive.isSubscribed`):
   * whether the actor's global subscription set delivers `channel`. On a
   * full client (given `BRIDGED_CHANNELS`) every bridged reply channel is
   * subscribed and this never gates; on a narrowed transport it turns a
   * doomed request into an immediate `bus.unsubscribed` error.
   */
  isSubscribed(channel: keyof EventMap): boolean {
    return this.actor.isSubscribed(channel);
  }

  dispose(): void {
    if (this.disposed) return;
    this.disposed = true;
    this.scopeRefCounts.clear();
    // The disposed actor is kept, and built first if nothing ever touched it:
    // a caller arriving later must find a closed bus. Dropping it would let
    // the getter build a fresh one that nothing would ever start, and a
    // request would wait out its whole timeout on a stream that cannot open.
    this.actor.dispose();
    this.failures.end();
  }

  /**
   * Route a transport-level error onto `errors$`. Used by sibling adapters
   * (e.g. `HttpContentTransport`'s `XMLHttpRequest` upload) that don't go
   * through the `ky` `beforeError` hook and need to surface failures on the
   * same stream the rest of the transport publishes to.
   */
  pushError(error: TransportError): void {
    if (this.disposed) return;
    this.failures.say(error);
  }

  // ── Auth ──────────────────────────────────────────────────────────────

  private authHeaders(): Record<string, string> {
    const token = this.token$.getValue() ?? undefined;
    return token ? { Authorization: `Bearer ${token}` } : {};
  }

  async getCurrentUser(): Promise<UserResponse> {
    return this.ask(CURRENT_USER.method, CURRENT_USER.path, async (http) =>
      declaredBody(
        'UserResponse',
        CURRENT_USER.method,
        CURRENT_USER.path,
        await http.get(`${this.baseUrl}${CURRENT_USER.path}`, {
          headers: this.authHeaders(),
        }),
        (failure) => this.pushError(failure),
      ),
    );
  }

  async getProtectedResourceMetadata(): Promise<ProtectedResourceMetadata> {
    const { method, path } = gatewayRoutes.getProtectedResourceMetadata;
    return this.ask(method, path, async (http) =>
      declaredBody(
        'ProtectedResourceMetadata',
        method,
        path,
        await http.get(`${this.baseUrl}${path}`),
        (failure) => this.pushError(failure),
      ),
    );
  }

  async getMediaUrl(
    resourceId: ResourceId,
    checksum: string,
  ): Promise<MediaUrl> {
    const { method, path } = gatewayRoutes.createMediaToken;
    const request: MediaTokenRequest = { resourceId, checksum };
    const { token, expiresInSeconds } = await this.ask(
      method,
      path,
      async (http) =>
        declaredBody(
          'MediaTokenResponse',
          method,
          path,
          await http.post(`${this.baseUrl}${path}`, {
            json: request,
            headers: this.authHeaders(),
          }),
          (failure) => this.pushError(failure),
        ),
    );
    const file = pathOf(
      gatewayRoutes.getResourceRepresentationWithMediaToken.path,
      { id: resourceId },
    );
    const query = [
      `${gatewayQueryParameters.checksum}=${encodeURIComponent(checksum)}`,
      `${gatewayApiKeys.mediaToken.name}=${encodeURIComponent(token)}`,
    ].join('&');
    return { url: `${this.baseUrl}${file}?${query}`, expiresInSeconds };
  }

  // ── System status ─────────────────────────────────────────────────────

  async healthCheck(): Promise<HealthResponse> {
    const { method, path } = gatewayRoutes.getHealth;
    return this.ask(method, path, async (http) =>
      declaredBody(
        'HealthResponse',
        method,
        path,
        await http.get(`${this.baseUrl}${path}`, {
          headers: this.authHeaders(),
        }),
        (failure) => this.pushError(failure),
      ),
    );
  }

  async getStatus(): Promise<StatusResponse> {
    const { method, path } = gatewayRoutes.getStatus;
    return this.ask(method, path, async (http) =>
      declaredBody(
        'StatusResponse',
        method,
        path,
        await http.get(`${this.baseUrl}${path}`, {
          headers: this.authHeaders(),
        }),
        (failure) => this.pushError(failure),
      ),
    );
  }

  // ── Internal: how the content transport asks ──────────────────────────

  /**
   * Ask this transport's `ky` instance for a request of `method` at `path`.
   * Every request of the transport is asked here, and `HttpContentTransport`
   * asks its reads here: they pass through the same hooks, and
   * one the runtime will not make is reported as the others are, as a
   * request that got no answer, on `errors$`.
   */
  ask<T>(
    method: string,
    path: string,
    make: (http: KyInstance) => PromiseLike<T>,
  ): Promise<T> {
    return asked(
      method,
      path,
      () => make(this.http),
      (failure) => this.pushError(failure),
    );
  }

  /**
   * The body of `response`, a refusal that its asker had ky hand back, read
   * within the request's deadline, as ky reads that of one it throws. One not
   * read by then says nothing.
   */
  async refusalBodyOf(response: Response): Promise<unknown> {
    return refusalBody(
      await refusalText(response, this.timing.httpRequestTimeoutMs),
    );
  }

  /** Say, in the log and on `errors$`, that the gateway refused `request` with `refusal`. */
  refused(
    { url, method }: Pick<Request, 'url' | 'method'>,
    refusal: APIError,
  ): void {
    this.logger?.error('HTTP Request Failed', {
      type: 'http_error',
      url,
      method,
      status: refusal.status,
      statusText: refusal.statusText,
      error: refusal.message,
    });
    this.failures.say(refusal);
  }

  /**
   * The access token (synchronously read from the token source). Used by
   * the content transport, which sets its own `Authorization` header.
   */
  getToken(): AccessToken | undefined {
    return this.token$.getValue() ?? undefined;
  }

  /**
   * The token to send a request again with once the gateway has refused
   * `refused`: the refresher's, asked once, when it gives another
   * (protocol/contract/TRANSPORT-CONTRACT.md § A refused credential). None without
   * a refresher. The `ky` hook renews through it, and so does
   * `HttpContentTransport`'s upload, which `ky` does not send.
   */
  async renewal(refused: string | null): Promise<string | null> {
    if (!this.config.tokenRefresher) return null;
    return renewedToken(this.config.tokenRefresher, refused);
  }
}

// Re-export for convenience
export type { ConnectionState } from '@xynolog/core';
