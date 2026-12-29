// Generated from protocol/specs/src/client/surface.json; do not edit.
// Regenerate: make generate (codegen/lib/surface/kotlin.ml)

package xynolog.namespaces

import xynolog.Delegation
import xynolog.Running
import xynolog.bus.Typed
import xynolog.cache.Cached
import xynolog.identifiers.AnnotationId
import xynolog.identifiers.CallId
import xynolog.identifiers.ConversationId
import xynolog.identifiers.JobId
import xynolog.identifiers.ResourceId
import xynolog.identifiers.RunId
import xynolog.identifiers.TurnId
import xynolog.identifiers.UserId
import xynolog.jobs.Claims
import xynolog.jobs.Worker
import xynolog.transport.Upload
import xynolog.types.AddRepresentationResponse
import xynolog.types.Agent
import xynolog.types.AnchorRect
import xynolog.types.AnchoredTextAnswer
import xynolog.types.AnchoredTextJobParams
import xynolog.types.Annotation
import xynolog.types.AnnotationSelector
import xynolog.types.AttributedEvent
import xynolog.types.BindBodyOperation
import xynolog.types.BindInitiateCommand
import xynolog.types.BrowseConversationsRequest
import xynolog.types.BrowseDirectoryRequestSort
import xynolog.types.BrowseDirectoryResultResponse
import xynolog.types.BrowseResourcesRequest
import xynolog.types.ClaimOptions
import xynolog.types.CloneResourceWithTokenResponse
import xynolog.types.Conversation
import xynolog.types.ConversationRunDetail
import xynolog.types.CreateFromTokenOptions
import xynolog.types.CreateResourceResponse
import xynolog.types.EnginesWithLimits
import xynolog.types.GatherAnnotationComplete
import xynolog.types.GatherAnnotationOptions
import xynolog.types.GatherResourceOptions
import xynolog.types.GatheredContext
import xynolog.types.GenerationJobParams
import xynolog.types.GetAnnotationHistoryResponse
import xynolog.types.GetReferencedByResponse
import xynolog.types.GetResourceResponse
import xynolog.types.HealthResponse
import xynolog.types.Instrument
import xynolog.types.Job
import xynolog.types.JobAnnouncement
import xynolog.types.JobDescription
import xynolog.types.JobListRequest
import xynolog.types.JobListResponse
import xynolog.types.JobReached
import xynolog.types.JobReply
import xynolog.types.JobResult
import xynolog.types.JobRunning
import xynolog.types.JobTakeReply
import xynolog.types.JobWorkersOfAccount
import xynolog.types.KbDescription
import xynolog.types.ListConversationsResponse
import xynolog.types.ListResourcesResponse
import xynolog.types.MarkAnnotationRequest
import xynolog.types.MarkCreateOkResponse
import xynolog.types.MarkJobParams
import xynolog.types.MarkSubmitEvent
import xynolog.types.MatchResourcesResponse
import xynolog.types.MatchSearchOptions
import xynolog.types.MatchSearchRequest
import xynolog.types.MatchSearchResult
import xynolog.types.MediaUrl
import xynolog.types.Motivation
import xynolog.types.ProtectedResourceMetadata
import xynolog.types.PutAnchoredTextRequest
import xynolog.types.PutBinaryRequest
import xynolog.types.PutGivenTextRequest
import xynolog.types.PutMessageRequest
import xynolog.types.PutRepresentationRequest
import xynolog.types.ReferencedByFilters
import xynolog.types.ResourceDescriptor
import xynolog.types.ResourceErrorEvent
import xynolog.types.ResourceRepresentation
import xynolog.types.ResourceRepresentationStream
import xynolog.types.ResourceSearchFilters
import xynolog.types.RunEnd
import xynolog.types.StatusResponse
import xynolog.types.TagSchema
import xynolog.types.ToolCall
import xynolog.types.ToolCallOutcome
import xynolog.types.UserResponse
import java.util.concurrent.CompletableFuture

/** The knowledge base's vocabulary: what kinds of things exist. */
public interface FrameNamespace {
    public suspend fun addEntityType(type: String, instrument: kotlin.collections.List<Instrument>? = null): Boolean

    /** `addEntityType`, for Java. */
    public fun addEntityTypeFuture(type: String, instrument: kotlin.collections.List<Instrument>? = null): CompletableFuture<Boolean>

    public suspend fun addEntityTypes(types: kotlin.collections.List<String>, instrument: kotlin.collections.List<Instrument>? = null): kotlin.collections.List<String>

    /** `addEntityTypes`, for Java. */
    public fun addEntityTypesFuture(types: kotlin.collections.List<String>, instrument: kotlin.collections.List<Instrument>? = null): CompletableFuture<kotlin.collections.List<String>>

    public suspend fun addTagSchema(schema: TagSchema, instrument: kotlin.collections.List<Instrument>? = null): Boolean

    /** `addTagSchema`, for Java. */
    public fun addTagSchemaFuture(schema: TagSchema, instrument: kotlin.collections.List<Instrument>? = null): CompletableFuture<Boolean>
}

/** Reads: live queries, one-shot reads, and this viewer's own signals. */
public interface BrowseNamespace {
    public fun resource(resourceId: ResourceId): Cached<ResourceDescriptor>

    public fun resources(filters: BrowseResourcesRequest? = null): Cached<ListResourcesResponse>

    public fun annotations(resourceId: ResourceId): Cached<kotlin.collections.List<Annotation>>

    public fun annotation(resourceId: ResourceId, annotationId: AnnotationId): Cached<Annotation>

    public fun conversations(filters: BrowseConversationsRequest? = null): Cached<ListConversationsResponse>

    public fun conversation(conversationId: ConversationId): Cached<Conversation>

    public fun conversationRun(conversationId: ConversationId, runId: RunId): Cached<ConversationRunDetail>

    public fun entityTypes(): Cached<kotlin.collections.List<String>>

    public fun tagSchemas(): Cached<kotlin.collections.List<TagSchema>>

    public fun engines(): Cached<EnginesWithLimits>

    public suspend fun profiles(dids: kotlin.collections.List<UserId>? = null): kotlin.collections.List<Agent>

    /** `profiles`, for Java. */
    public fun profilesFuture(dids: kotlin.collections.List<UserId>? = null): CompletableFuture<kotlin.collections.List<Agent>>

    public fun events(resourceId: ResourceId): Cached<kotlin.collections.List<AttributedEvent>>

    public suspend fun resourceContent(resourceId: ResourceId): String

    /** `resourceContent`, for Java. */
    public fun resourceContentFuture(resourceId: ResourceId): CompletableFuture<String>

    public suspend fun resourceGraph(resourceId: ResourceId): GetResourceResponse

    /** `resourceGraph`, for Java. */
    public fun resourceGraphFuture(resourceId: ResourceId): CompletableFuture<GetResourceResponse>

    public suspend fun resourceAnchoredText(resourceId: ResourceId): AnchoredTextAnswer

    /** `resourceAnchoredText`, for Java. */
    public fun resourceAnchoredTextFuture(resourceId: ResourceId): CompletableFuture<AnchoredTextAnswer>

    public suspend fun resourceRepresentation(resourceId: ResourceId, checksum: String? = null): ResourceRepresentation

    /** `resourceRepresentation`, for Java. */
    public fun resourceRepresentationFuture(resourceId: ResourceId, checksum: String? = null): CompletableFuture<ResourceRepresentation>

    public suspend fun resourceRepresentationStream(resourceId: ResourceId, checksum: String? = null): ResourceRepresentationStream

    /** `resourceRepresentationStream`, for Java. */
    public fun resourceRepresentationStreamFuture(resourceId: ResourceId, checksum: String? = null): CompletableFuture<ResourceRepresentationStream>

    public suspend fun resourceEvents(resourceId: ResourceId): kotlin.collections.List<AttributedEvent>

    /** `resourceEvents`, for Java. */
    public fun resourceEventsFuture(resourceId: ResourceId): CompletableFuture<kotlin.collections.List<AttributedEvent>>

    public suspend fun annotationHistory(resourceId: ResourceId, annotationId: AnnotationId): GetAnnotationHistoryResponse

    /** `annotationHistory`, for Java. */
    public fun annotationHistoryFuture(resourceId: ResourceId, annotationId: AnnotationId): CompletableFuture<GetAnnotationHistoryResponse>

    public suspend fun files(dirPath: String? = null, sort: BrowseDirectoryRequestSort? = null): BrowseDirectoryResultResponse

    /** `files`, for Java. */
    public fun filesFuture(dirPath: String? = null, sort: BrowseDirectoryRequestSort? = null): CompletableFuture<BrowseDirectoryResultResponse>

    public suspend fun kb(): KbDescription

    /** `kb`, for Java. */
    public fun kbFuture(): CompletableFuture<KbDescription>

    public fun click(annotationId: AnnotationId, anchorRect: AnchorRect? = null): Unit

    public fun openResource(resourceId: ResourceId): Unit

    public fun resourceViewed(resourceId: ResourceId): Unit
}

/** Annotations: their creation and removal, a resource's own metadata, and the annotating of a resource delegated as a job. */
public interface MarkNamespace {
    public suspend fun annotation(input: MarkAnnotationRequest, instrument: kotlin.collections.List<Instrument>? = null): MarkCreateOkResponse

    /** `annotation`, for Java. */
    public fun annotationFuture(input: MarkAnnotationRequest, instrument: kotlin.collections.List<Instrument>? = null): CompletableFuture<MarkCreateOkResponse>

    public suspend fun delete(resourceId: ResourceId, annotationId: AnnotationId, instrument: kotlin.collections.List<Instrument>? = null)

    /** `delete`, for Java. */
    public fun deleteFuture(resourceId: ResourceId, annotationId: AnnotationId, instrument: kotlin.collections.List<Instrument>? = null): CompletableFuture<Unit>

    public suspend fun archive(resourceId: ResourceId, instrument: kotlin.collections.List<Instrument>? = null)

    /** `archive`, for Java. */
    public fun archiveFuture(resourceId: ResourceId, instrument: kotlin.collections.List<Instrument>? = null): CompletableFuture<Unit>

    public suspend fun unarchive(resourceId: ResourceId, instrument: kotlin.collections.List<Instrument>? = null)

    /** `unarchive`, for Java. */
    public fun unarchiveFuture(resourceId: ResourceId, instrument: kotlin.collections.List<Instrument>? = null): CompletableFuture<Unit>

    public suspend fun updateEntityTypes(resourceId: ResourceId, current: kotlin.collections.List<String>, updated: kotlin.collections.List<String>, instrument: kotlin.collections.List<Instrument>? = null)

    /** `updateEntityTypes`, for Java. */
    public fun updateEntityTypesFuture(resourceId: ResourceId, current: kotlin.collections.List<String>, updated: kotlin.collections.List<String>, instrument: kotlin.collections.List<Instrument>? = null): CompletableFuture<Unit>

    public suspend fun nameConversation(conversationId: ConversationId, name: String, instrument: kotlin.collections.List<Instrument>? = null)

    /** `nameConversation`, for Java. */
    public fun nameConversationFuture(conversationId: ConversationId, name: String, instrument: kotlin.collections.List<Instrument>? = null): CompletableFuture<Unit>

    public fun delegate(resourceId: ResourceId, params: MarkJobParams, askedOf: UserId? = null): Delegation

    public fun request(source: ResourceId, selector: AnnotationSelector, motivation: Motivation): Unit

    public fun submit(input: MarkSubmitEvent): Unit

    public fun reportDeleteError(input: ResourceErrorEvent): Unit
}

/** Linking a reference to what it refers to. */
public interface BindNamespace {
    public suspend fun body(resourceId: ResourceId, annotationId: AnnotationId, operations: kotlin.collections.List<BindBodyOperation>, instrument: kotlin.collections.List<Instrument>? = null)

    /** `body`, for Java. */
    public fun bodyFuture(resourceId: ResourceId, annotationId: AnnotationId, operations: kotlin.collections.List<BindBodyOperation>, instrument: kotlin.collections.List<Instrument>? = null): CompletableFuture<Unit>

    public fun initiate(input: BindInitiateCommand): Unit

    public fun reportBodyError(input: ResourceErrorEvent): Unit
}

/** Assembling the context a model is given, and what refers to a resource. */
public interface GatherNamespace {
    public fun annotation(resourceId: ResourceId, annotationId: AnnotationId, options: GatherAnnotationOptions? = null): Running<GatherAnnotationComplete>

    public suspend fun resource(resourceId: ResourceId, options: GatherResourceOptions? = null): GatheredContext

    /** `resource`, for Java. */
    public fun resourceFuture(resourceId: ResourceId, options: GatherResourceOptions? = null): CompletableFuture<GatheredContext>

    public fun referencedBy(resourceId: ResourceId, filters: ReferencedByFilters? = null): Cached<GetReferencedByResponse>
}

/** Searching: for what a reference could refer to, and for resources by text. */
public interface MatchNamespace {
    public fun search(resourceId: ResourceId, referenceId: AnnotationId, context: GatheredContext, options: MatchSearchOptions? = null): Running<MatchSearchResult>

    public fun requestSearch(input: MatchSearchRequest, correlationId: String): Unit

    public fun resources(search: String, filters: ResourceSearchFilters? = null): Cached<MatchResourcesResponse>
}

/** Creating resources: by upload, by a generation delegated as a job, by cloning; and adding to a conversation, whose messages are resources. */
public interface YieldNamespace {
    public fun resource(data: PutBinaryRequest): Upload<CreateResourceResponse>

    public fun representation(resourceId: ResourceId, data: PutRepresentationRequest): Upload<AddRepresentationResponse>

    public fun anchoredText(resourceId: ResourceId, data: PutAnchoredTextRequest): Upload<AddRepresentationResponse>

    public fun message(conversationId: ConversationId, turnId: TurnId, data: PutMessageRequest): Upload<CreateResourceResponse>

    public suspend fun turn(conversationId: ConversationId, turnId: TurnId, resourceId: ResourceId, priorTurnId: TurnId? = null, runId: RunId? = null, instrument: kotlin.collections.List<Instrument>? = null)

    /** `turn`, for Java. */
    public fun turnFuture(conversationId: ConversationId, turnId: TurnId, resourceId: ResourceId, priorTurnId: TurnId? = null, runId: RunId? = null, instrument: kotlin.collections.List<Instrument>? = null): CompletableFuture<Unit>

    public fun givenText(data: PutGivenTextRequest): Upload<CreateResourceResponse>

    public fun delegate(params: GenerationJobParams, askedOf: UserId? = null): Delegation

    public fun delegateAnchoredText(resourceId: ResourceId, params: AnchoredTextJobParams, askedOf: UserId? = null): Delegation

    public suspend fun cloneToken(resourceId: ResourceId): CloneResourceWithTokenResponse

    /** `cloneToken`, for Java. */
    public fun cloneTokenFuture(resourceId: ResourceId): CompletableFuture<CloneResourceWithTokenResponse>

    public suspend fun fromToken(token: String): ResourceDescriptor

    /** `fromToken`, for Java. */
    public fun fromTokenFuture(token: String): CompletableFuture<ResourceDescriptor>

    public suspend fun createFromToken(options: CreateFromTokenOptions): CreateResourceResponse

    /** `createFromToken`, for Java. */
    public fun createFromTokenFuture(options: CreateFromTokenOptions): CompletableFuture<CreateResourceResponse>

    public fun clone(): Unit
}

/** Attention: driving the other participants' viewers, and this viewer's own signals. */
public interface BeckonNamespace {
    public suspend fun attention(resourceId: ResourceId, annotationId: AnnotationId? = null): Long?

    /** `attention`, for Java. */
    public fun attentionFuture(resourceId: ResourceId, annotationId: AnnotationId? = null): CompletableFuture<Long?>

    public suspend fun click(annotationId: AnnotationId): Long?

    /** `click`, for Java. */
    public fun clickFuture(annotationId: AnnotationId): CompletableFuture<Long?>

    public suspend fun openResource(resourceId: ResourceId): Long?

    /** `openResource`, for Java. */
    public fun openResourceFuture(resourceId: ResourceId): CompletableFuture<Long?>

    public suspend fun sparkleAll(annotationId: AnnotationId): Long?

    /** `sparkleAll`, for Java. */
    public fun sparkleAllFuture(annotationId: AnnotationId): CompletableFuture<Long?>

    public fun hover(annotationId: AnnotationId?): Unit

    public fun sparkle(annotationId: AnnotationId): Unit
}

/** Jobs: asking for one, taking one and ending one's attempt at it, asking for one to be stopped, how each stands, by itself, in a list and as it is announced, who takes which, and, for a worker, the claiming of them. */
public interface JobNamespace {
    public fun announce(): Typed<JobAnnouncement>

    public suspend fun status(jobId: JobId): Job

    /** `status`, for Java. */
    public fun statusFuture(jobId: JobId): CompletableFuture<Job>

    public suspend fun list(page: JobListRequest): JobListResponse

    /** `list`, for Java. */
    public fun listFuture(page: JobListRequest): CompletableFuture<JobListResponse>

    public suspend fun create(job: JobDescription, askedOf: UserId? = null): Job

    /** `create`, for Java. */
    public fun createFuture(job: JobDescription, askedOf: UserId? = null): CompletableFuture<Job>

    public suspend fun take(job: Job, instrument: kotlin.collections.List<Instrument>? = null): JobTakeReply

    /** `take`, for Java. */
    public fun takeFuture(job: Job, instrument: kotlin.collections.List<Instrument>? = null): CompletableFuture<JobTakeReply>

    public suspend fun complete(job: JobRunning, result: JobResult? = null, instrument: kotlin.collections.List<Instrument>? = null): JobReply

    /** `complete`, for Java. */
    public fun completeFuture(job: JobRunning, result: JobResult? = null, instrument: kotlin.collections.List<Instrument>? = null): CompletableFuture<JobReply>

    public suspend fun release(job: JobRunning, reached: JobReached? = null, instrument: kotlin.collections.List<Instrument>? = null): JobReply

    /** `release`, for Java. */
    public fun releaseFuture(job: JobRunning, reached: JobReached? = null, instrument: kotlin.collections.List<Instrument>? = null): CompletableFuture<JobReply>

    public suspend fun cancel(jobId: JobId, instrument: kotlin.collections.List<Instrument>? = null): JobReply

    /** `cancel`, for Java. */
    public fun cancelFuture(jobId: JobId, instrument: kotlin.collections.List<Instrument>? = null): CompletableFuture<JobReply>

    public suspend fun workers(): kotlin.collections.List<JobWorkersOfAccount>

    /** `workers`, for Java. */
    public fun workersFuture(): CompletableFuture<kotlin.collections.List<JobWorkersOfAccount>>

    public fun claim(worker: Worker, options: ClaimOptions? = null): Claims
}

/** Running a model over a conversation: what is recorded of a run before the model is asked, of each tool it calls before that is run, and of a run that ends with no answer. A run that answers is ended by its turn (`yield.message`). */
public interface ConversationNamespace {
    public suspend fun startRun(conversationId: ConversationId, runId: RunId, answersTurnId: TurnId, shownFromTurnId: TurnId, givenResourceIds: kotlin.collections.List<ResourceId>, callsShownFromTurnId: TurnId? = null, instrument: kotlin.collections.List<Instrument>? = null)

    /** `startRun`, for Java. */
    public fun startRunFuture(conversationId: ConversationId, runId: RunId, answersTurnId: TurnId, shownFromTurnId: TurnId, givenResourceIds: kotlin.collections.List<ResourceId>, callsShownFromTurnId: TurnId? = null, instrument: kotlin.collections.List<Instrument>? = null): CompletableFuture<Unit>

    public suspend fun callTools(conversationId: ConversationId, runId: RunId, calls: kotlin.collections.List<ToolCall>, said: String? = null, instrument: kotlin.collections.List<Instrument>? = null)

    /** `callTools`, for Java. */
    public fun callToolsFuture(conversationId: ConversationId, runId: RunId, calls: kotlin.collections.List<ToolCall>, said: String? = null, instrument: kotlin.collections.List<Instrument>? = null): CompletableFuture<Unit>

    public suspend fun returnTool(conversationId: ConversationId, runId: RunId, callId: CallId, outcome: ToolCallOutcome, told: String, instrument: kotlin.collections.List<Instrument>? = null)

    /** `returnTool`, for Java. */
    public fun returnToolFuture(conversationId: ConversationId, runId: RunId, callId: CallId, outcome: ToolCallOutcome, told: String, instrument: kotlin.collections.List<Instrument>? = null): CompletableFuture<Unit>

    public suspend fun endRun(conversationId: ConversationId, runId: RunId, outcome: RunEnd, reason: String? = null, instrument: kotlin.collections.List<Instrument>? = null)

    /** `endRun`, for Java. */
    public fun endRunFuture(conversationId: ConversationId, runId: RunId, outcome: RunEnd, reason: String? = null, instrument: kotlin.collections.List<Instrument>? = null): CompletableFuture<Unit>
}

/** The gateway's view of who is signed in. Present when the client was given a gateway. */
public interface AuthNamespace {
    public suspend fun me(): UserResponse

    /** `me`, for Java. */
    public fun meFuture(): CompletableFuture<UserResponse>

    public suspend fun mediaUrl(resourceId: ResourceId, checksum: String): MediaUrl

    /** `mediaUrl`, for Java. */
    public fun mediaUrlFuture(resourceId: ResourceId, checksum: String): CompletableFuture<MediaUrl>

    public suspend fun protectedResourceMetadata(): ProtectedResourceMetadata

    /** `protectedResourceMetadata`, for Java. */
    public fun protectedResourceMetadataFuture(): CompletableFuture<ProtectedResourceMetadata>
}

/** What the knowledge base says about itself. Present when the client was given a gateway. */
public interface SystemNamespace {
    public suspend fun healthCheck(): HealthResponse

    /** `healthCheck`, for Java. */
    public fun healthCheckFuture(): CompletableFuture<HealthResponse>

    public suspend fun status(): StatusResponse

    /** `status`, for Java. */
    public fun statusFuture(): CompletableFuture<StatusResponse>
}
