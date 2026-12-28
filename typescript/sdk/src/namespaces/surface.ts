// Generated from protocol/specs/src/client/surface.json; do not edit.
// Regenerate: make generate (codegen/lib/surface/typescript.ml)

import type {
  BrowseDirectoryRequestSort,
  PutAnchoredTextRequest,
  PutBinaryRequest,
  PutGivenTextRequest,
  PutMessageRequest,
  PutRepresentationRequest,
  Refused,
  ResourceRepresentationStream,
  components,
  records,
} from '@xynolog/core';

import type {
  CacheObservable,
  DelegationObservable,
  StreamObservable,
  UploadObservable,
} from '../awaitable';

import type { ClaimsObservable, Worker } from '../claims';

import type { Observable } from 'rxjs';

/** The knowledge base's vocabulary: what kinds of things exist. */
export interface FrameNamespace {
  addEntityType: (
    type: string,
    instrument?: components['schemas']['Instrument'][],
  ) => Promise<boolean>;
  addEntityTypes: (
    types: string[],
    instrument?: components['schemas']['Instrument'][],
  ) => Promise<string[]>;
  addTagSchema: (
    schema: components['schemas']['TagSchema'],
    instrument?: components['schemas']['Instrument'][],
  ) => Promise<boolean>;
}

/** Reads: live queries, one-shot reads, and this viewer's own signals. */
export interface BrowseNamespace {
  resource: (
    resourceId: components['schemas']['ResourceId'],
  ) => CacheObservable<components['schemas']['ResourceDescriptor']>;
  resources: (
    filters?: components['schemas']['BrowseResourcesRequest'],
  ) => CacheObservable<components['schemas']['ListResourcesResponse']>;
  annotations: (
    resourceId: components['schemas']['ResourceId'],
  ) => CacheObservable<components['schemas']['Annotation'][]>;
  annotation: (
    resourceId: components['schemas']['ResourceId'],
    annotationId: components['schemas']['AnnotationId'],
  ) => CacheObservable<components['schemas']['Annotation']>;
  conversations: (
    filters?: components['schemas']['BrowseConversationsRequest'],
  ) => CacheObservable<components['schemas']['ListConversationsResponse']>;
  conversation: (
    conversationId: components['schemas']['ConversationId'],
  ) => CacheObservable<components['schemas']['Conversation']>;
  conversationRun: (
    conversationId: components['schemas']['ConversationId'],
    runId: components['schemas']['RunId'],
  ) => CacheObservable<components['schemas']['ConversationRunDetail']>;
  entityTypes: () => CacheObservable<string[]>;
  tagSchemas: () => CacheObservable<components['schemas']['TagSchema'][]>;
  engines: () => CacheObservable<records['EnginesWithLimits']>;
  profiles: (
    dids?: components['schemas']['UserId'][],
  ) => Promise<components['schemas']['Agent'][]>;
  events: (
    resourceId: components['schemas']['ResourceId'],
  ) => CacheObservable<components['schemas']['AttributedEvent'][]>;
  resourceContent: (
    resourceId: components['schemas']['ResourceId'],
  ) => Promise<string>;
  resourceGraph: (
    resourceId: components['schemas']['ResourceId'],
  ) => Promise<components['schemas']['GetResourceResponse']>;
  resourceAnchoredText: (
    resourceId: components['schemas']['ResourceId'],
  ) => Promise<components['schemas']['AnchoredTextAnswer']>;
  resourceRepresentation: (
    resourceId: components['schemas']['ResourceId'],
    checksum?: string,
  ) => Promise<records['ResourceRepresentation']>;
  resourceRepresentationStream: (
    resourceId: components['schemas']['ResourceId'],
    checksum?: string,
  ) => Promise<ResourceRepresentationStream>;
  resourceEvents: (
    resourceId: components['schemas']['ResourceId'],
  ) => Promise<components['schemas']['AttributedEvent'][]>;
  annotationHistory: (
    resourceId: components['schemas']['ResourceId'],
    annotationId: components['schemas']['AnnotationId'],
  ) => Promise<components['schemas']['GetAnnotationHistoryResponse']>;
  files: (
    dirPath?: string,
    sort?: BrowseDirectoryRequestSort,
  ) => Promise<components['schemas']['BrowseDirectoryResultResponse']>;
  kb: () => Promise<components['schemas']['KbDescription']>;
  click: (
    annotationId: components['schemas']['AnnotationId'],
    anchorRect?: components['schemas']['AnchorRect'],
  ) => void;
  openResource: (resourceId: components['schemas']['ResourceId']) => void;
  resourceViewed: (resourceId: components['schemas']['ResourceId']) => void;
}

/**
 * Annotations: their creation and removal, a resource's own metadata, and the
 * annotating of a resource delegated as a job.
 */
export interface MarkNamespace {
  annotation: (
    input: records['MarkAnnotationRequest'],
    instrument?: components['schemas']['Instrument'][],
  ) => Promise<components['schemas']['MarkCreateOkResponse']>;
  delete: (
    resourceId: components['schemas']['ResourceId'],
    annotationId: components['schemas']['AnnotationId'],
    instrument?: components['schemas']['Instrument'][],
  ) => Promise<void>;
  archive: (
    resourceId: components['schemas']['ResourceId'],
    instrument?: components['schemas']['Instrument'][],
  ) => Promise<void>;
  unarchive: (
    resourceId: components['schemas']['ResourceId'],
    instrument?: components['schemas']['Instrument'][],
  ) => Promise<void>;
  updateEntityTypes: (
    resourceId: components['schemas']['ResourceId'],
    current: string[],
    updated: string[],
    instrument?: components['schemas']['Instrument'][],
  ) => Promise<void>;
  nameConversation: (
    conversationId: components['schemas']['ConversationId'],
    name: string,
    instrument?: components['schemas']['Instrument'][],
  ) => Promise<void>;
  delegate: (
    resourceId: components['schemas']['ResourceId'],
    params: components['schemas']['MarkJobParams'],
    askedOf?: components['schemas']['UserId'],
  ) => DelegationObservable;
  request: (
    source: components['schemas']['ResourceId'],
    selector: components['schemas']['AnnotationSelector'],
    motivation: components['schemas']['Motivation'],
  ) => void;
  submit: (input: components['schemas']['MarkSubmitEvent']) => void;
  reportDeleteError: (
    input: components['schemas']['ResourceErrorEvent'],
  ) => void;
}

/** Linking a reference to what it refers to. */
export interface BindNamespace {
  body: (
    resourceId: components['schemas']['ResourceId'],
    annotationId: components['schemas']['AnnotationId'],
    operations: components['schemas']['BindBodyOperation'][],
    instrument?: components['schemas']['Instrument'][],
  ) => Promise<void>;
  initiate: (input: components['schemas']['BindInitiateCommand']) => void;
  reportBodyError: (input: components['schemas']['ResourceErrorEvent']) => void;
}

/** Assembling the context a model is given, and what refers to a resource. */
export interface GatherNamespace {
  annotation: (
    resourceId: components['schemas']['ResourceId'],
    annotationId: components['schemas']['AnnotationId'],
    options?: components['schemas']['GatherAnnotationOptions'],
  ) => StreamObservable<components['schemas']['GatherAnnotationComplete']>;
  resource: (
    resourceId: components['schemas']['ResourceId'],
    options?: records['GatherResourceOptions'],
  ) => Promise<components['schemas']['GatheredContext']>;
  referencedBy: (
    resourceId: components['schemas']['ResourceId'],
    filters?: records['ReferencedByFilters'],
  ) => CacheObservable<components['schemas']['GetReferencedByResponse']>;
}

/**
 * Searching: for what a reference could refer to, and for resources by text.
 */
export interface MatchNamespace {
  search: (
    resourceId: components['schemas']['ResourceId'],
    referenceId: components['schemas']['AnnotationId'],
    context: components['schemas']['GatheredContext'],
    options?: records['MatchSearchOptions'],
  ) => StreamObservable<components['schemas']['MatchSearchResult']>;
  requestSearch: (
    input: components['schemas']['MatchSearchRequest'],
    correlationId: string,
  ) => void;
  resources: (
    search: string,
    filters?: records['ResourceSearchFilters'],
  ) => CacheObservable<components['schemas']['MatchResourcesResponse']>;
}

/**
 * Creating resources: by upload, by a generation delegated as a job, by
 * cloning; and adding to a conversation, whose messages are resources.
 */
export interface YieldNamespace {
  resource: (
    data: PutBinaryRequest,
  ) => UploadObservable<components['schemas']['CreateResourceResponse']>;
  representation: (
    resourceId: components['schemas']['ResourceId'],
    data: PutRepresentationRequest,
  ) => UploadObservable<components['schemas']['AddRepresentationResponse']>;
  anchoredText: (
    resourceId: components['schemas']['ResourceId'],
    data: PutAnchoredTextRequest,
  ) => UploadObservable<components['schemas']['AddRepresentationResponse']>;
  message: (
    conversationId: components['schemas']['ConversationId'],
    turnId: components['schemas']['TurnId'],
    data: PutMessageRequest,
  ) => UploadObservable<components['schemas']['CreateResourceResponse']>;
  turn: (
    conversationId: components['schemas']['ConversationId'],
    turnId: components['schemas']['TurnId'],
    resourceId: components['schemas']['ResourceId'],
    priorTurnId?: components['schemas']['TurnId'],
    runId?: components['schemas']['RunId'],
    instrument?: components['schemas']['Instrument'][],
  ) => Promise<void>;
  givenText: (
    data: PutGivenTextRequest,
  ) => UploadObservable<components['schemas']['CreateResourceResponse']>;
  delegate: (
    params: components['schemas']['GenerationJobParams'],
    askedOf?: components['schemas']['UserId'],
  ) => DelegationObservable;
  delegateAnchoredText: (
    resourceId: components['schemas']['ResourceId'],
    params: components['schemas']['AnchoredTextJobParams'],
    askedOf?: components['schemas']['UserId'],
  ) => DelegationObservable;
  cloneToken: (
    resourceId: components['schemas']['ResourceId'],
  ) => Promise<components['schemas']['CloneResourceWithTokenResponse']>;
  fromToken: (
    token: string,
  ) => Promise<components['schemas']['ResourceDescriptor']>;
  createFromToken: (
    options: records['CreateFromTokenOptions'],
  ) => Promise<components['schemas']['CreateResourceResponse']>;
  clone: () => void;
}

/**
 * Attention: driving the other participants' viewers, and this viewer's own
 * signals.
 */
export interface BeckonNamespace {
  attention: (
    resourceId: components['schemas']['ResourceId'],
    annotationId?: components['schemas']['AnnotationId'],
  ) => Promise<number | undefined>;
  click: (
    annotationId: components['schemas']['AnnotationId'],
  ) => Promise<number | undefined>;
  openResource: (
    resourceId: components['schemas']['ResourceId'],
  ) => Promise<number | undefined>;
  sparkleAll: (
    annotationId: components['schemas']['AnnotationId'],
  ) => Promise<number | undefined>;
  hover: (annotationId: components['schemas']['AnnotationId'] | null) => void;
  sparkle: (annotationId: components['schemas']['AnnotationId']) => void;
}

/**
 * Jobs: asking for one, taking one and ending one's attempt at it, asking for
 * one to be stopped, how each stands, by itself, in a list and as it is
 * announced, who takes which, and, for a worker, the claiming of them.
 */
export interface JobNamespace {
  readonly announce$: Observable<
    components['schemas']['JobAnnouncement'] | Refused
  >;
  status: (
    jobId: components['schemas']['JobId'],
  ) => Promise<components['schemas']['Job']>;
  list: (
    page: components['schemas']['JobListRequest'],
  ) => Promise<components['schemas']['JobListResponse']>;
  create: (
    job: components['schemas']['JobDescription'],
    askedOf?: components['schemas']['UserId'],
  ) => Promise<components['schemas']['Job']>;
  take: (
    job: components['schemas']['Job'],
    instrument?: components['schemas']['Instrument'][],
  ) => Promise<components['schemas']['JobTakeReply']>;
  complete: (
    job: components['schemas']['JobRunning'],
    result?: components['schemas']['JobResult'],
    instrument?: components['schemas']['Instrument'][],
  ) => Promise<components['schemas']['JobReply']>;
  release: (
    job: components['schemas']['JobRunning'],
    reached?: records['JobReached'],
    instrument?: components['schemas']['Instrument'][],
  ) => Promise<components['schemas']['JobReply']>;
  cancel: (
    jobId: components['schemas']['JobId'],
    instrument?: components['schemas']['Instrument'][],
  ) => Promise<components['schemas']['JobReply']>;
  workers: () => Promise<components['schemas']['JobWorkersOfAccount'][]>;
  claim: (
    worker: Worker,
    options?: records['ClaimOptions'],
  ) => ClaimsObservable;
}

/**
 * Running a model over a conversation: what is recorded of a run before the
 * model is asked, of each tool it calls before that is run, and of a run that
 * ends with no answer. A run that answers is ended by its turn
 * (`yield.message`).
 */
export interface ConversationNamespace {
  startRun: (
    conversationId: components['schemas']['ConversationId'],
    runId: components['schemas']['RunId'],
    answersTurnId: components['schemas']['TurnId'],
    shownFromTurnId: components['schemas']['TurnId'],
    givenResourceIds: components['schemas']['ResourceId'][],
    callsShownFromTurnId?: components['schemas']['TurnId'],
    instrument?: components['schemas']['Instrument'][],
  ) => Promise<void>;
  callTools: (
    conversationId: components['schemas']['ConversationId'],
    runId: components['schemas']['RunId'],
    calls: components['schemas']['ToolCall'][],
    said?: string,
    instrument?: components['schemas']['Instrument'][],
  ) => Promise<void>;
  returnTool: (
    conversationId: components['schemas']['ConversationId'],
    runId: components['schemas']['RunId'],
    callId: components['schemas']['CallId'],
    outcome: components['schemas']['ToolCallOutcome'],
    told: string,
    instrument?: components['schemas']['Instrument'][],
  ) => Promise<void>;
  endRun: (
    conversationId: components['schemas']['ConversationId'],
    runId: components['schemas']['RunId'],
    outcome: components['schemas']['RunEnd'],
    reason?: string,
    instrument?: components['schemas']['Instrument'][],
  ) => Promise<void>;
}

/**
 * The gateway's view of who is signed in. Present when the client was given a
 * gateway.
 */
export interface AuthNamespace {
  me: () => Promise<components['schemas']['UserResponse']>;
  mediaUrl: (
    resourceId: components['schemas']['ResourceId'],
    checksum: string,
  ) => Promise<records['MediaUrl']>;
  protectedResourceMetadata: () => Promise<
    components['schemas']['ProtectedResourceMetadata']
  >;
}

/**
 * What the knowledge base says about itself. Present when the client was given
 * a gateway.
 */
export interface SystemNamespace {
  healthCheck: () => Promise<components['schemas']['HealthResponse']>;
  status: () => Promise<components['schemas']['StatusResponse']>;
}
