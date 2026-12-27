@file:OptIn(kotlin.ExperimentalStdlibApi::class)

package xynolog.namespaces

import xynolog.Delegation
import xynolog.Timings
import xynolog.bus.Operations
import xynolog.channels.Channels
import xynolog.identifiers.ConversationId
import xynolog.identifiers.ResourceId
import xynolog.identifiers.RunId
import xynolog.identifiers.TurnId
import xynolog.mediatypes.cloneFormat
import xynolog.resources.primaryMediaType
import xynolog.transport.ContentTransport
import xynolog.transport.Upload
import xynolog.types.AddRepresentationResponse
import xynolog.types.AnchoredTextJobParams
import xynolog.types.CloneResourceWithTokenResponse
import xynolog.types.CreateFromTokenOptions
import xynolog.types.CreateResourceResponse
import xynolog.types.EmptyObject
import xynolog.types.GenerationJobParams
import xynolog.types.Instrument
import xynolog.types.PutAnchoredTextRequest
import xynolog.types.PutBinaryRequest
import xynolog.types.PutGivenTextRequest
import xynolog.types.PutMessageRequest
import xynolog.types.PutRepresentationRequest
import xynolog.types.ResourceDescriptor
import xynolog.types.YieldAddTurnCommand
import xynolog.types.YieldCloneResourceRequest
import xynolog.types.YieldCloneTokenRequest
import xynolog.types.YieldJobCompleteCommand
import xynolog.types.YieldJobCreateCommand
import xynolog.types.byteSourceOf
import java.util.concurrent.CompletableFuture

/**
 * How long a followed generation may run and say nothing before its follower
 * gives up on it: a floor, and a wait that grows with the length asked for. A
 * generation says nothing while its model writes, so the silence it is
 * allowed depends on how much it was asked to write.
 */
internal fun generationStallDeadlineMs(maxTokens: Long?): Long =
    maxOf(Timings.GENERATION_STALL_FLOOR_MS, Timings.GENERATION_STALL_PER_TOKEN_MS * (maxTokens ?: Timings.GENERATION_STALL_ASSUMED_TOKENS_COUNT))

/** Creating resources, by upload, by a generation delegated as a job or by cloning, and adding files to them; and a conversation's turns, each with its message. */
public class YieldNamespaceImpl internal constructor(private val links: Links, private val content: ContentTransport) : YieldNamespace {
    /** Upload a resource, and its further files with it: it began when this returns, and reports its size, what it has sent as it sends it, and the resource made. */
    override fun resource(data: PutBinaryRequest): Upload<CreateResourceResponse> = content.putBinary(data)

    /** Upload one more file of a resource, beside its display: it reports as `resource` does, and is answered with the representation as the resource holds it. */
    @JvmExposeBoxed
    override fun representation(resourceId: ResourceId, data: PutRepresentationRequest): Upload<AddRepresentationResponse> = content.putRepresentation(resourceId, data)

    /**
     * Upload the text of a file whose bytes are not its text, such as a PDF,
     * with where each word is, as one of its resource's files: it reports as
     * `resource` does, and is answered with the representation as the resource
     * holds it. `data` says which bytes it was read from, and, where those have
     * a text already, which one it replaces.
     */
    @JvmExposeBoxed
    override fun anchoredText(resourceId: ResourceId, data: PutAnchoredTextRequest): Upload<AddRepresentationResponse> = content.putAnchoredText(resourceId, data)

    /**
     * Upload a message and add it to a conversation as the turn `turnId`: it
     * reports as `resource` does, and is answered with the resource the
     * message is. The caller makes the turn's id, and the conversation's
     * before its first turn. An upload sent again under them is the same turn.
     */
    @JvmExposeBoxed
    override fun message(conversationId: ConversationId, turnId: TurnId, data: PutMessageRequest): Upload<CreateResourceResponse> =
        content.putMessage(conversationId, turnId, data)

    /** Add a resource the knowledge base has to a conversation as a turn: the resource is the turn's message. */
    override suspend fun turn(
        conversationId: ConversationId,
        turnId: TurnId,
        resourceId: ResourceId,
        priorTurnId: TurnId?,
        runId: RunId?,
        instrument: List<Instrument>?,
    ) {
        links.request(
            Operations.YIELD_ADD_TURN,
            YieldAddTurnCommand(
                conversationId = conversationId,
                turnId = turnId,
                priorTurnId = priorTurnId,
                resourceId = resourceId,
                runId = runId,
                instrument = instrument,
            ),
        )
    }

    /** `turn`, for Java. */
    @JvmExposeBoxed
    override fun turnFuture(
        conversationId: ConversationId,
        turnId: TurnId,
        resourceId: ResourceId,
        priorTurnId: TurnId?,
        runId: RunId?,
        instrument: List<Instrument>?,
    ): CompletableFuture<Unit> = links.future { turn(conversationId, turnId, resourceId, priorTurnId, runId, instrument) }

    /**
     * Upload a text a model is given beside a conversation, its instructions
     * or the definitions of its tools: it reports as `resource` does, and is
     * answered with the resource that holds the text, which
     * `conversation.startRun` takes.
     */
    override fun givenText(data: PutGivenTextRequest): Upload<CreateResourceResponse> = content.putGivenText(data)

    /**
     * Delegate the making of a resource from a gathered context, as a `yield`
     * job: its progress and its completion. The context's focus says what the
     * job is about, so the job names no resource. A follower whose job runs
     * and says nothing for `stallDeadlineMs`, or for a wait that grows with
     * `params.maxTokens` when none is stated, asks for that job to be
     * cancelled and ends as stalled. A job that waits for a worker, the first
     * time or to be tried again, is not given up on, however long it waits.
     */
    override fun delegate(params: GenerationJobParams, stallDeadlineMs: Long?): Delegation<YieldJobCompleteCommand> =
        follow(links, YieldJobCreateCommand(params = params), YieldJobCompleteCommand::class.java, stallDeadlineMs ?: generationStallDeadlineMs(params.maxTokens))

    /**
     * Delegate the reading of a resource's file for its text, as a `yield` job:
     * its progress and its completion, whose result says what became of the
     * text. It says nothing while it reads a page, and a scan's page may take
     * minutes, so it is followed for as long as it runs.
     */
    @JvmExposeBoxed
    override fun delegateAnchoredText(resourceId: ResourceId, params: AnchoredTextJobParams): Delegation<YieldJobCompleteCommand> =
        follow(links, YieldJobCreateCommand(resourceId = resourceId, params = params), YieldJobCompleteCommand::class.java, null)

    /** A token another knowledge base, or this one, clones a resource by. */
    override suspend fun cloneToken(resourceId: ResourceId): CloneResourceWithTokenResponse =
        links.request(Operations.YIELD_CLONE_TOKEN_REQUESTED, YieldCloneTokenRequest(resourceId = resourceId)).response

    /** `cloneToken`, for Java. */
    @JvmExposeBoxed
    override fun cloneTokenFuture(resourceId: ResourceId): CompletableFuture<CloneResourceWithTokenResponse> = links.future { cloneToken(resourceId) }

    /** The resource a clone token reads. */
    override suspend fun fromToken(token: String): ResourceDescriptor =
        links.request(Operations.YIELD_CLONE_RESOURCE_REQUESTED, YieldCloneResourceRequest(token = token)).response.sourceResource

    /** `fromToken`, for Java. */
    override fun fromTokenFuture(token: String): CompletableFuture<ResourceDescriptor> = links.future { fromToken(token) }

    /**
     * Create a resource as a clone of the one `options.token` was made from.
     * The source is read first; the clone's content then goes by the upload
     * path to the options' `storageUri`, in the format its source's allows
     * (`cloneFormat`), with the `instrument` the options state.
     * `archiveOriginal` archives the source once the clone exists.
     */
    override suspend fun createFromToken(options: CreateFromTokenOptions): CreateResourceResponse {
        val source = fromToken(options.token)
        val clone = PutBinaryRequest(
            name = options.name,
            file = byteSourceOf(options.content.toByteArray()),
            format = cloneFormat(primaryMediaType(source)),
            storageUri = options.storageUri,
            cloneToken = options.token,
            archiveOriginal = options.archiveOriginal,
            instrument = options.instrument,
        )
        return content.putBinary(clone).use { it.await() }
    }

    /** `createFromToken`, for Java. */
    override fun createFromTokenFuture(options: CreateFromTokenOptions): CompletableFuture<CreateResourceResponse> =
        links.future { createFromToken(options) }

    /** Signal: a clone is begun in this viewer. */
    override fun clone(): Unit = links.signal(Channels.YIELD_CLONE, EmptyObject)
}
