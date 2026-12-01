/**
 * @xynolog/core
 *
 * Core domain logic and utilities for the Xynolog semantic knowledge platform.
 * The spec's component schemas are generated here as types and exported for
 * use across the monorepo.
 */

// Protocol's types: the spec's component schemas, and each type of its own a
// schema states in place, by its name
export type * from './types';

// Branded types (compile-time type safety)
export type {
  // OpenAPI types
  Motivation,
  // System identifiers
  EntityType,
  BaseUrl,
} from './branded-types';
export {
  // Helper functions
  entityType,
  baseUrl,
} from './branded-types';

// The types that hold a value of another, generated from the spec
export type {
  AccessToken,
  Binary,
  ContentFormat,
  CursorsPath,
  EnginesWithLimits,
  EphemeralEventId,
  HttpStatus,
  Image,
  KbDid,
  LastEventIds,
  PersistedEventId,
  ReplyEventId,
  RunInstance,
} from './held-kinds';
export {
  accessToken,
  binary,
  contentFormat,
  cursorsPath,
  enginesWithLimits,
  ephemeralEventId,
  httpStatus,
  image,
  kbDid,
  lastEventIds,
  persistedEventId,
  replyEventId,
  runInstance,
} from './held-kinds';

// The kinds of id, generated from the spec
export type { ResourceId, AnnotationId, JobId, UserId } from './identifiers';
export {
  resourceId,
  annotationId,
  jobId,
  userId,
  isResourceId,
  isAnnotationId,
  isJobId,
  isUserId,
} from './identifiers';

// Whether a job matches a filter: a claim's, or a party's own before it claims.
export { jobMatchesFilter, type FilterableJob } from './job-filter';

// Job storage names and the job-type census, generated from the spec.
export {
  JOBS_STREAM,
  JOBS_SUBJECT_ROOT,
  JOBS_STREAM_SUBJECTS,
  JOBS_CONSUMER,
  JOBS_BUCKET,
  JOB_TYPES,
  MARK_MOTIVATIONS,
} from './job-storage';
export { jobSubject } from './job-subject';

// Graph types
export type { ResourceDescriptor } from './graph';

// Event base types (persistence model foundations)
export type {
  EventBase,
  EventMetadata,
  StoredEvent,
  EnrichedEvent,
  AttributedEvent,
} from './event-base';

// Persisted events (the event types written to the log)
export type {
  EventOfType,
  PersistedEvent,
  PersistedEventType,
  EventInput,
} from './persisted-events';
export { PERSISTED_EVENT_TYPES } from './persisted-events';

// Bus protocol (unified EventMap — all channels on the EventBus)
export type { EventMap, EventName, EmittableChannel } from './bus-protocol';
export {
  ENRICHED_EVENT_TYPES,
  CHANNEL_SCHEMAS,
  TRACE_FIELD,
} from './bus-protocol';
export type { EnrichedEventType } from './bus-protocol';

// Payload type aliases (OpenAPI schema shortcuts used across the codebase)
export type {
  AnchorRect,
  Selector,
  GatheredContext,
  MarkJobParams,
  JobFilter,
  JobResult,
  MarkJobDone,
  YieldJobDone,
  MarkJobResult,
  YieldJobResult,
  UnitCursor,
  GenerationJobParams,
  JobType,
  EngineEntry,
  EngineWithLimits,
  ResourceRepresentation,
  KbDescription,
  DiscoveryDocument,
  DiscoveredKB,
  KbTarget,
  KnowledgeBase,
  NewKnowledgeBase,
  KbRead,
  KbEndpoint,
  HttpEndpoint,
  LocalEndpoint,
  OpenResource,
  AnnotationBody,
  BodyOperation,
  ConnectionIdentity,
  Expected,
  SignInOutcome,
  KbReadVerdict,
  TabCheck,
  KbSessionStatus,
  SessionEnded,
  PermissionDenied,
  KbIdentityConflict,
  SessionEndReason,
  StoredSession,
  PendingAuthorization,
  AnchorMethod,
  MatchQuality,
  FrameRefusalReason,
  DiscoveryAbsentReason,
  DiscoveryAbsent,
  DiscoveryManaged,
  DiscoveryUnchanged,
  DiscoveryState,
  DiscoveryRead,
  DiscoveryDiff,
  BeginAuthorizationOptions,
  DeviceCode,
  IssuedTokens,
  PdfCoordinate,
  PendingAnnotation,
  QuotedText,
  TextSpan,
  ReconciledSpan,
  UploadProgress,
  ClaimOptions,
  CreateFromTokenOptions,
  GatherResourceOptions,
  JobPollOptions,
  MatchSearchOptions,
  ResourceSearchFilters,
  TraceCarrier,
  ConnectionState,
  WorkerVitals,
  WorkerActiveJob,
  HeldJobStall,
  ClaimRefusal,
  JobCheckpoint,
  JobFailure,
  JobReached,
  HeldJobRecord,
  Fault,
  FrameRefusal,
  RequestFailureCode,
  DelegationFailureCode,
} from './payload-types';

// Event utilities
export { getAnnotationIdFromEvent } from './event-utils';

// Event bus (RxJS-based, framework-agnostic)
export {
  EventBus,
  ScopedEventBus,
  type BusFrame,
  type BusEnvelope,
} from './event-bus';
export { relayFrames, type FrameSource, type FrameSink } from './relay-frames';

// Which failures are worth another attempt, per context — one catalog so the
// contexts' disagreements are visible rather than distributed.
export { RETRY_RULES } from './retry-rules';
export type { RetryRule, RetryFacts } from './retry-rules';

// Logger interface (framework-agnostic)
export type { Logger } from './logger';

// Bus logging — Tier 1 cross-wire observability
export {
  BUS_OPS,
  busLog,
  busLogEnabled,
  busLogTagOf,
  setBusLogTraceIdProvider,
  type BusLogTag,
  type BusOp,
} from './bus-log';

// The annotation builders: what a worker turns a model's words into
// annotations with. Every SDK has the three, and
// protocol/specs/src/annotations/builder-cases.json holds them to one answer.
export {
  reconcile,
  annotationOfSpan,
  annotationOfResource,
  SpanRefusedError,
} from './annotation-builders';

// W3C Web Annotation accessors (target/body/selector helpers + type guards)
export {
  getTextPositionSelector,
  getSvgSelector,
  getFragmentSelector,
  getBodySource,
  isBodyResolved,
  getTargetSource,
  getTargetSelector,
  isHighlight,
  isReference,
  isAssessment,
  isComment,
  isTag,
  getCommentText,
  isStubReference,
  isResolvedReference,
  getExactText,
  getAnnotationExactText,
  getTextQuoteSelector,
  getEntityTypes,
  getTagCategory,
  getTagSchemaId,
} from './web-annotation-utils';
export type {
  TextPositionSelector,
  TextQuoteSelector,
  SvgSelector,
  FragmentSelector,
} from './web-annotation-utils';

// PDF viewrect FragmentSelector codec (peer of the W3C FragmentSelector wrapper)
export {
  createFragmentSelector,
  parseFragmentSelector,
} from './pdf-coordinates';

// PDF text <-> geometry anchoring (locate/textUnder are inverses)
export { locate, textUnder } from './pdf-anchoring';
export type {
  AnchoredText,
  AnchoredTextAnswer,
  PdfTextItem,
} from './pdf-anchoring';

// ResourceDescriptor accessors
export {
  getResourceId,
  getPrimaryRepresentation,
  getPrimaryMediaType,
  getLanguage,
  getStorageUri,
  isArchived,
  getResourceEntityTypes,
  isDraft,
  decodeRepresentation,
} from './resource-utils';

// Transport contract — interfaces every concrete transport must satisfy.
export type {
  ITransport,
  IGatewayOperations,
  IContentTransport,
  PutBinaryOptions,
  PutBinaryProgress,
  HealthCheckResponse,
  StatusResponse,
  UserResponse,
} from './transport';
// An upload's bytes made from whole bytes, how long a source states it is,
// an opening of any source, a source read whole, and what its failures are.
export {
  byteSourceOf,
  heldOf,
  lengthOf,
  openSource,
  releaseFailure,
  sourceFailure,
} from './byte-source';

// Channel set every concrete transport bridges into the client's bus.
export {
  RESOURCE_SCOPED_CHANNELS,
  type ResourceScopedChannel,
  type UnscopedChannel,
} from './bridged-channels';
export {
  BRIDGED_CHANNELS,
  isResourceScopedChannel,
  type BridgedChannel,
} from './bridging';

// Request/reply over the bus — the transport-neutral primitive.
export {
  replyChannelsFor,
  BusRequestError,
  requestFailureCode,
} from './bus-request';
export { Bus, Refused, asDeclared, type BusPrimitive, type Heard } from './bus';
// The client's deadlines, retry budgets and stream cadence, generated from
// protocol/specs/src/client/timing.json — the table every SDK generates from.
export * from './client-timing';
export * from './service-environment';

// What each event on the bus refreshes in a client's cache, generated from
// protocol/specs/src/client/refresh.json — the table every SDK generates from.
export * from './cache-refresh';
// The client error vocabularies and their classifiers, generated from
// protocol/specs/src/errors/codes.json — the table every SDK generates from.
export {
  transportErrorCodeForStatus,
  limitRefusalTransportCodes,
  type BusRequestErrorCode,
  type TransportErrorCode,
  type JobErrorCode,
  type XynologSessionErrorCode,
  type SignInErrorCode,
  type IdentityUnverifiableReason,
  type SpanRefusal,
  type ControlErrorCode,
  controlRpcCodes,
  type ControlRpcCode,
  controlErrorCodeAnswers,
} from './error-codes';

// The launcher's control API, generated from protocol/specs/src/control/methods.json:
// each method's params and result, each notification's params, by their schemas.
export {
  CONTROL_API_VERSION,
  CONTROL_METHODS,
  CONTROL_NOTIFICATIONS,
  type ControlMethod,
  type ControlParams,
  type ControlResult,
  type ControlNotification,
  type ControlNotificationParams,
  type ControlErrorData,
} from './control-methods';
export * from './oauth-clients';
// The keys a registry and its sessions keep what they keep under, generated
// from protocol/specs/src/session/stored.json — the table every SDK generates from.
export * from './stored';
// The gateway's routes, headers and client secret form, generated from
// protocol/specs/src/openapi.json and its paths.
export * from './gateway-http';
export * from './archivist-http';
// The tables the services keep to, each typed as its schema, and the
// schemas of what the Librarian asks a model for.
export * from './service-tables';
export * from './librarian-elements';
export * from './sign-in';
export {
  BUS_OPERATIONS,
  type BusOperationKey,
  type BusOperationSpec,
} from './bus-operations';
export { LIMITS_OPERATIONS, type LimitsOperation } from './limits-operations';
export {
  CHANNEL_ATTRS,
  type ChannelAttrs,
  type ChannelDelivery,
  type ChannelDirection,
} from './bus-classification';
export { channelAttrsOf, channelWrites } from './channel-attrs';

// Render-time anchoring (combines position + quote selectors with scoring)
export { anchorAnnotation } from './anchor-annotation';
export type {
  AnchorStrategy,
  AnchorConfidence,
  RenderedAnchor,
  AnchorSelectors,
} from './anchor-annotation';

// Locale info table
export { LOCALES, LOCALE_CODES, formatLocaleDisplay } from './locales';
export type { LocaleCode, LocaleInfo } from './locales';

// SVG utilities
export {
  createRectangleSvg,
  createPolygonSvg,
  createCircleSvg,
  parseSvgSelector,
  scaleSvgToNative,
} from './svg-utils';
export type { Point } from './svg-utils';

// Text offsets, and the context of a span of a text
export { textOffsets, type TextOffsets } from './text-offsets';
export { extractContext } from './text-context';

// The text some bytes are, in the charset their content type states
export { decodeWithCharset } from './text-encoding';

// Schema validation helpers
export { JWTTokenSchema, validateData, isValidEmail } from './validation';
export type {
  ValidationSuccess,
  ValidationFailure,
  ValidationResult,
} from './validation';

// Media-type registry (capability-tiered, keyed by the spec's SupportedMediaType enum)
export {
  MEDIA_TYPES,
  baseMediaType,
  isSupportedMediaType,
  capabilitiesOf,
  cloneFormat,
  extensionForMediaType,
  mediaTypeForExtension,
  textSourceOf,
  yieldsGeometryOf,
  derivesTextOf,
  AUTHORABLE_MEDIA_TYPES,
  GENERATABLE_MEDIA_TYPES,
} from './media-types';
export type {
  SupportedMediaType,
  MediaTypeCapabilities,
  RenderMode,
  AnchoringModel,
  TextSource,
} from './media-types';

// Annotation types
export type { Annotation } from './annotation-types';

// Tag-schema type aliases (the schemas themselves are runtime-registered per KB)
export type { TagSchema, TagCategory } from './tag-schemas';

// ID generation
export { uuidV4 } from './id-generation';

// State-unit pattern — the disposable contract shared by every layer (sdk,
// http-transport, react-ui, …). The axiom harness lives in `@xynolog/core/testing`.
export type { StateUnit } from './state-unit';
export { watched, type Watched } from './watched';
// What a stream of errors keeps for its first reader: a transport's failures
// (@xynolog/http-transport), and a session's, a registry's and a worker's (@xynolog/sdk).
export { KeptForFirstReader } from './kept-for-first-reader';

// Utility functions
export * from './storage-uri';
export * from './type-guards';
export * from './errors';
export * from './did-utils';
export * from './service-account';
export { jwtPayload, refreshDelayMs, renewalDelayMs } from './token-renewal';
export { base64url } from './base64url';
export { sha256 } from './sha256';
export { privateKeyFromPem } from './client-assertion';
export { SignInError } from './sign-in-error';
export { UnansweredError, jsonOf, whyUnanswered } from './unanswered';
export { withinDeadline } from './deadline';
export { faultOf, isPlace, isSchemaName, membersOf, said } from './required';

// Knowledge-graph view derivation — pure fn over the KnowledgeGraph type,
// run by @xynolog/react-ui.
export { deriveViews } from './knowledge-graph-views';
export type { GraphViews } from './knowledge-graph-views';

// Bounded retry with backoff, inside a budget client timing states.
export {
  retryWithBackoff,
  equalJitter,
  isRetryableRequestError,
  retryAfterMs,
} from './retry';
export type { HttpStatusError, RetryBudget } from './retry';

// Browser ↔ launcher KB discovery — the canonical served URL of the
// launcher's discovery document.
export { DISCOVERY_URL_PATH } from './discovery';
