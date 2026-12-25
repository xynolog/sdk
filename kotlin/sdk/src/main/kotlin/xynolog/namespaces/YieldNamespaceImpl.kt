@file:OptIn(kotlin.ExperimentalStdlibApi::class)

package xynolog.namespaces

import xynolog.Delegation
import xynolog.Timings
import xynolog.bus.Operations
import xynolog.channels.Channels
import xynolog.identifiers.ResourceId
import xynolog.mediatypes.cloneFormat
import xynolog.mediatypes.storageUri
import xynolog.resources.primaryMediaType
import xynolog.transport.ContentTransport
import xynolog.transport.Upload
import xynolog.types.AddRepresentationResponse
import xynolog.types.CloneResourceWithTokenResponse
import xynolog.types.CreateFromTokenOptions
import xynolog.types.CreateResourceResponse
import xynolog.types.EmptyObject
import xynolog.types.GenerationJobParams
import xynolog.types.PutBinaryRequest
import xynolog.types.PutRepresentationRequest
import xynolog.types.ResourceDescriptor
import xynolog.types.YieldCloneResourceRequest
import xynolog.types.YieldCloneTokenRequest
import xynolog.types.YieldJobCompleteCommand
import xynolog.types.YieldJobCreateCommand
import xynolog.types.byteSourceOf
import java.util.concurrent.CompletableFuture

/**
 * How long a followed generation may say nothing before its follower gives up
 * on it: a floor, and a wait that grows with the length asked for. A
 * generation says nothing while its model writes, so the silence it is
 * allowed depends on how much it was asked to write.
 */
internal fun generationStallDeadlineMs(maxTokens: Long?): Long =
    maxOf(Timings.GENERATION_STALL_FLOOR_MS, Timings.GENERATION_STALL_PER_TOKEN_MS * (maxTokens ?: Timings.GENERATION_STALL_ASSUMED_TOKENS_COUNT))

/** Creating resources, by upload, by a generation delegated as a job or by cloning, and adding files to them. */
public class YieldNamespaceImpl internal constructor(private val links: Links, private val content: ContentTransport) : YieldNamespace {
    /** Upload a resource, and its further files with it: it began when this returns, and reports its size, what it has sent as it sends it, and the resource made. */
    override fun resource(data: PutBinaryRequest): Upload<CreateResourceResponse> = content.putBinary(data)

    /** Upload one more file of a resource, beside its display: it reports as `resource` does, and is answered with the representation as the resource holds it. */
    @JvmExposeBoxed
    override fun representation(resourceId: ResourceId, data: PutRepresentationRequest): Upload<AddRepresentationResponse> = content.putRepresentation(resourceId, data)

    /**
     * Delegate the making of a resource from a gathered context, as a `yield`
     * job: its progress and its completion. The context's focus says what the
     * job is about, so the job names no resource. A follower that hears
     * nothing for `stallDeadlineMs`, or for a wait that grows with
     * `params.maxTokens` when none is stated, asks for that job to be
     * cancelled and ends as stalled.
     */
    override fun delegate(params: GenerationJobParams, stallDeadlineMs: Long?): Delegation<YieldJobCompleteCommand> =
        follow(links, YieldJobCreateCommand(params = params), YieldJobCompleteCommand::class.java, stallDeadlineMs ?: generationStallDeadlineMs(params.maxTokens))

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
     * path, in the format its source's allows and under a name made from its
     * own, with the `instrument` the options state. `archiveOriginal` archives
     * the source once the clone exists.
     */
    override suspend fun createFromToken(options: CreateFromTokenOptions): CreateResourceResponse {
        val format = cloneFormat(primaryMediaType(fromToken(options.token)))
        val clone = PutBinaryRequest(
            name = options.name,
            file = byteSourceOf(options.content.toByteArray()),
            format = format.mediaType,
            storageUri = storageUri(options.name, format),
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
