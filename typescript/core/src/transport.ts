/**
 * Transport interfaces — the shared contract for any wire-or-local
 * communication path consumed by `XynologClient`. Concrete implementations
 * live alongside the runtime they wrap (`HttpTransport` in
 * `@xynolog/http-transport`).
 *
 * Three interfaces:
 *
 *   ITransport          — bus primitives + lifecycle. Universal: every
 *                         concrete transport implements this.
 *   IGatewayOperations  — auth and system endpoints.
 *                         HTTP-shaped; a non-HTTP transport may
 *                         implement none, some, or a different set.
 *                         Optional on `XynologClient` — passed only when
 *                         the host has a gateway that supports them.
 *   IContentTransport   — binary I/O (putBinary / putRepresentation /
 *                         putMessage / putGivenText / getBinary), and the
 *                         reads as large as what they are of. Narrow by
 *                         design because binary has different backpressure
 *                         and streaming characteristics.
 *
 * The behavioral guarantees every implementation must honor are documented
 * in `protocol/contract/TRANSPORT-CONTRACT.md`.
 */

import type { Observable } from 'rxjs';

import type {
  AddRepresentationResponse,
  AnchoredTextAnswer,
  Conversation,
  ConversationId,
  ConversationRunDetail,
  CreateResourceResponse,
  PutBinaryRequest,
  PutGivenTextRequest,
  PutMessageRequest,
  PutAnchoredTextRequest,
  PutRepresentationRequest,
  ResourceRepresentationStream,
  UploadProgressProgress,
  GetResourceResponse,
  GetAnnotationsResponse,
  ProtectedResourceMetadata,
  HealthResponse,
  MediaUrl,
  StatusResponse,
  UserResponse,
  ConnectionState,
  ResourceId,
  ResourceRepresentation,
  RunId,
  Envelope,
  TraceCarrier,
  TurnId,
} from './types';
import type { BaseUrl } from './branded-types';
import type { AccessToken } from './held-kinds';
import type { EventMap } from './bus-protocol';
import type { Frame } from './event-bus';
import type { EventBus } from './event-bus';
import type { Refused } from './bus';
import type { TransportError } from './errors';

// ── Response types: the schemas the gateway's routes answer with ─────

// ── ITransport ──────────────────────────────────────────────────────────

export interface ITransport {
  /**
   * Base URL the transport speaks to. For HTTP this is `https://host[:port]`;
   * for a transport with no wire, an opaque identifier (e.g. `local://kb-id`).
   */
  readonly baseUrl: BaseUrl;

  // Bus primitives
  /**
   * Publish a payload on the named channel.
   *
   * The third argument is the ENVELOPE — the routing facts, none of which
   * belong in a channel's domain type. `scope`, when set, marks the emit as
   * a resource-scoped broadcast, delivered only to subscribers attached to
   * that resource's scope; `correlationId` pairs a reply with its request.
   *
   * Resolves with the number of subscribers the emit reached
   * (`/bus/emit` responds `{subscribers: n}`, so a signal that reached an
   * empty room is visible to its caller), or with `undefined` when there is
   * no count — a gateway on a broker signal plane, which cannot count and
   * omits `subscribers`, an unreadable body, or a transport with no wire, where
   * the question does not apply. The absence is carried through as an
   * absence: an uncounted emit must stay distinguishable from a genuine empty
   * room, and a number standing in for "unknown" would compare, add and print
   * as a count.
   *
   * `signal`, when given, is whoever emits giving the emit up: a request
   * aborts it when its deadline falls due or its caller abandons it. Once it
   * aborts, an attempt in flight is cancelled, no attempt is made after it,
   * and the emit rejects.
   *
   * `trace`, when given, is a held job's own, which every message the job
   * sends is in (WORKER-CONTRACT T1) whether or not a tracer is installed.
   * The emit is sent in it when a span of another trace is active, or none
   * is; a span of that trace that is active is kept, and the emit is sent in
   * it (`sendingTrace`).
   */
  emit<K extends keyof EventMap>(
    channel: K,
    payload: EventMap[K],
    envelope?: Envelope,
    signal?: AbortSignal,
    trace?: TraceCarrier,
  ): Promise<number | undefined>;
  on<K extends keyof EventMap>(
    channel: K,
    handler: (payload: EventMap[K] | Refused) => void,
  ): () => void;
  stream<K extends keyof EventMap>(
    channel: K,
  ): Observable<EventMap[K] | Refused>;

  /**
   * Subscribe to a resource-scoped channel set. HTTP attaches a scope to
   * its SSE connection; a transport with no wire may be a no-op because
   * it delivers events without scoping.
   *
   * Returns a disposer that detaches the scope when the last subscriber
   * unsubscribes (ref-counted).
   *
   * SDK-internal: this is the scope primitive the SDK's resource-scoped
   * `browse.*` live queries drive on subscribe/teardown (freshness follows
   * observation) — it is not part of the application-facing surface.
   * Distinct resources COMPOSE: each resource's subscriptions are
   * ref-counted independently, and one client may hold many resource scopes
   * at once on its single connection.
   */
  subscribeToResource(resourceId: ResourceId): () => void;

  /**
   * Hand the given bus to the transport so the transport can publish
   * the events it receives into it. The reference flows
   * client → transport (the client owns the bus); transports never
   * construct or replace it. Concrete transports decide what "receives"
   * means: HTTP bridges every channel it observes on its SSE wire;
   * a transport with no wire bridges from its own source. Each frame is
   * published in the trace the transport delivered it in
   * (`EventBus.emitFrame`), its payload as its channel types it
   * (`asDeclared`), and one that has a fault as its channel's is published
   * as its frame's `Refused`, in its place, as a frame the transport refused
   * is.
   */
  bridgeInto(bus: EventBus): void;

  // ── Connection state + lifecycle ──────────────────────────────────────

  /**
   * Transport-level connection state. For HTTP, reflects the SSE
   * connection's health; for a transport with no wire, typically `'open'`
   * from construction onward (no connection to lose).
   *
   * Load-bearing beyond UI: `Bus.request` gates its emit on this
   * (`BusPrimitive.state$`) — no correlated emit before the reply path exists. Implementers back it
   * with a `BehaviorSubject` so the current state arrives synchronously
   * on subscribe.
   */
  readonly state$: Observable<ConnectionState>;

  /**
   * Correlated-reply retention, client side. `Bus.request` registers its
   * correlationId here before emitting and releases on settle; a wire
   * transport includes the tracked set as `pendingReplies` on each subscribe
   * body so a reply published while the connection was down replays from the
   * server's retention buffer. Required of every transport: one that cannot
   * lose a reply has nothing to track and returns a disposer
   * that does nothing, which is its true answer.
   */
  trackReply(correlationId: string): () => void;

  /**
   * Whether this transport's receive path delivers `channel`
   * (`BusPrimitive.isSubscribed` — every `ITransport` is a `Bus`'s
   * transport, so it answers the same question). REQUIRED: a transport
   * with no wire answers `true` for every channel because it delivers every
   * emit, which is the true answer and not a stub.
   */
  isSubscribed(channel: keyof EventMap): boolean;

  /**
   * The ENVELOPE view (`BusPrimitive.frames`): each frame, or in place of
   * one the transport refused that names the channel, its `Refused`.
   * `Bus.request` matches a reply on `frame.correlationId`, so the key never
   * enters a channel's domain type. Required: every transport can answer it.
   */
  frames<K extends keyof EventMap>(
    channel: K,
  ): Observable<Frame<EventMap[K] | Refused>>;

  /**
   * Stream of transport-level errors surfaced from typed-wire methods or
   * other transport-mediated round-trips, just before they're thrown to
   * the caller, and of each line the stream carried that names no reader.
   * Each emission is a `TransportError` (or subclass — HTTP emits `APIError`
   * for a refusal, other transports emit whatever subclass is
   * appropriate). Consumers can subscribe for global error handling
   * (e.g. surfacing 401/403 as modals, logging) without wrapping every
   * call site in try/catch. Distinct from bus-level errors, which are
   * surfaced via the channel-correlation pattern in `Bus.request`.
   * Of the failures met before its first reader, the latest
   * `ERRORS_KEPT_FOR_FIRST_READER_COUNT` are kept for it, in the order met
   * (protocol/contract/TRANSPORT-CONTRACT.md § Failures).
   */
  readonly errors$: Observable<TransportError>;

  dispose(): void;
}

// ── IGatewayOperations ──────────────────────────────────────────────────

/**
 * Auth and system endpoints. HTTP-shaped —
 * `HttpTransport` implements both this and `ITransport`; the
 * `XynologClient` constructor takes a `IGatewayOperations` argument
 * separately from the bus transport so non-HTTP transports
 * can implement just the bus surface and the
 * XynologClient cleanly omits `client.auth` / `client.system`.
 *
 * Implementations should map their native error codes to
 * `TransportErrorCode` (protocol/specs/src/errors/codes.json) so the routing layer
 * (`XynologBrowser`) stays transport-neutral.
 */
export interface IGatewayOperations {
  // ── Auth ──────────────────────────────────────────────────────────────

  getCurrentUser(): Promise<UserResponse>;
  /**
   * An address that opens, by itself, the one file of the resource that has
   * the checksum (protocol/contract/TRANSPORT-HTTP.md § An address that opens
   * one file). The gateway is asked for each.
   */
  getMediaUrl(resourceId: ResourceId, checksum: string): Promise<MediaUrl>;
  /** RFC 9728: which issuer the knowledge base trusts. Public; read before any token exists. */
  getProtectedResourceMetadata(): Promise<ProtectedResourceMetadata>;

  // ── System ────────────────────────────────────────────────────────────

  healthCheck(): Promise<HealthResponse>;
  getStatus(): Promise<StatusResponse>;
}

// ── IContentTransport ───────────────────────────────────────────────────

/**
 * Optional byte-progress hook of an upload: how many of the bytes of its
 * files are sent so far, and how many their sources state there are, as
 * `UploadProgress`'s `progress` phase says them.
 * Several files are one count. Derived shapes (percentage, ETA) are the
 * caller's responsibility. An upload with a source that states no length is
 * reported with no `totalBytes`.
 */
export type PutBinaryProgress = (
  event: Omit<UploadProgressProgress, 'phase'>,
) => void;

/** How an upload is sent, whatever it makes. */
export interface PutBinaryOptions {
  auth?: AccessToken;
  /**
   * Called as the files' bytes are sent: how much has gone and how much
   * there is, never less than it last said, and all of it by the time the
   * upload resolves. An upload of no bytes is reported once, as none sent.
   */
  onProgress?: PutBinaryProgress;
  /**
   * Cancels the upload. Over HTTP its connection is closed, nothing more is
   * reported, and it rejects with this signal's reason.
   */
  signal?: AbortSignal;
}

/** How a resource's bytes are read, whole or as a stream. */
export interface GetBinaryOptions {
  auth?: AccessToken;
  /**
   * Which of the resource's representations to read, by the `checksum` its
   * description gives it. Absent, the display.
   */
  checksum?: string;
}

export interface IContentTransport {
  /**
   * Create a resource: `request.file` is its display, and
   * `request.representations` the further files it comes with.
   */
  putBinary(
    request: PutBinaryRequest,
    options?: PutBinaryOptions,
  ): Promise<{ resourceId: ResourceId }>;

  /**
   * Add one more file to a resource, beside its display. The answer is the
   * representation as the resource holds it: of bytes it held already, the
   * one that held them.
   */
  putRepresentation(
    resourceId: ResourceId,
    request: PutRepresentationRequest,
    options?: PutBinaryOptions,
  ): Promise<AddRepresentationResponse>;

  /**
   * Add the anchored text of a file whose bytes are not its text, such as a
   * PDF, to the resource that shows it. `request.contentChecksum` names the
   * bytes it was read from, and `request.replaces` the anchored text of theirs
   * it takes the place of. The answer is its representation: of a text the
   * resource held already, the one that held it.
   */
  putAnchoredText(
    resourceId: ResourceId,
    request: PutAnchoredTextRequest,
    options?: PutBinaryOptions,
  ): Promise<AddRepresentationResponse>;

  /**
   * Make a message, and add it to the conversation as the turn. The answer
   * names the resource the message is. The two ids are the upload's name, so
   * the same message put to the same turn again is that turn.
   */
  putMessage(
    conversationId: ConversationId,
    turnId: TurnId,
    request: PutMessageRequest,
    options?: PutBinaryOptions,
  ): Promise<CreateResourceResponse>;

  /**
   * Keep a text a model is given. The answer names the resource it is: of a
   * text kept already, the one that has it.
   */
  putGivenText(
    request: PutGivenTextRequest,
    options?: PutBinaryOptions,
  ): Promise<CreateResourceResponse>;

  getBinary(
    resourceId: ResourceId,
    options?: GetBinaryOptions,
  ): Promise<ResourceRepresentation>;

  getBinaryStream(
    resourceId: ResourceId,
    options?: GetBinaryOptions,
  ): Promise<ResourceRepresentationStream>;

  /**
   * A resource's anchored text, unpacked: the one read from its display's
   * present bytes, or why there is none. The HTTP transport asks the gateway's
   * `GET /resources/:id` for it by its media type.
   */
  getAnchoredText(
    resourceId: ResourceId,
    options?: { auth?: AccessToken },
  ): Promise<AnchoredTextAnswer>;

  /**
   * Fetch the resource's JSON-LD metadata graph (descriptor + annotations).
   * The HTTP transport asks `GET /resources/:id` for `application/ld+json`, as
   * an external linked-data client does.
   */
  getResourceGraph(
    resourceId: ResourceId,
    options?: { auth?: AccessToken },
  ): Promise<GetResourceResponse>;

  /**
   * Fetch the resource's annotations, with the principals they mention named,
   * and how many there are. The HTTP transport asks the gateway's
   * `GET /resources/:id/annotations`, which grows without a bound and so is
   * never a bus message.
   */
  getAnnotations(
    resourceId: ResourceId,
    options?: { auth?: AccessToken },
  ): Promise<GetAnnotationsResponse>;

  /**
   * Fetch a conversation: its turns, and the runs over it. It grows without a
   * bound and so is never a bus message. The HTTP transport asks the
   * gateway's `GET /conversations/:conversationId`.
   */
  getConversation(
    conversationId: ConversationId,
    options?: { auth?: AccessToken },
  ): Promise<Conversation>;

  /**
   * Fetch a run over a conversation, with each tool it called. The HTTP
   * transport asks the gateway's
   * `GET /conversations/:conversationId/runs/:runId`.
   */
  getConversationRun(
    conversationId: ConversationId,
    runId: RunId,
    options?: { auth?: AccessToken },
  ): Promise<ConversationRunDetail>;

  dispose(): void;
}
