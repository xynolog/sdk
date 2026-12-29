package xynolog.transport

import kotlinx.coroutines.Deferred
import kotlinx.coroutines.future.asCompletableFuture
import xynolog.identifiers.ConversationId
import xynolog.identifiers.ResourceId
import xynolog.identifiers.RunId
import xynolog.identifiers.TurnId
import xynolog.types.AddRepresentationResponse
import xynolog.types.AnchoredTextAnswer
import xynolog.types.Conversation
import xynolog.types.ConversationRunDetail
import xynolog.types.CreateResourceResponse
import xynolog.types.GetAnnotationsResponse
import xynolog.types.GetResourceResponse
import xynolog.types.HealthResponse
import xynolog.types.MediaUrl
import xynolog.types.ProtectedResourceMetadata
import xynolog.types.PutAnchoredTextRequest
import xynolog.types.PutBinaryRequest
import xynolog.types.PutGivenTextRequest
import xynolog.types.PutMessageRequest
import xynolog.types.PutRepresentationRequest
import xynolog.types.ResourceRepresentation
import xynolog.types.ResourceRepresentationStream
import xynolog.types.StatusResponse
import xynolog.types.UploadProgress
import xynolog.types.UserResponse
import java.util.concurrent.CompletableFuture

/**
 * An upload under way: what it reports as it goes, and what the knowledge
 * base answers it with. It began when it was made. Its reports are read once:
 * `started` with its size before any bytes are sent, `progress` as they are
 * sent, and `finished` with the resource it made, or added a file to, once
 * the knowledge base has answered. Its size is its files' bytes together,
 * never the form's around them, and it states none when a source of them
 * states no length. An upload that fails throws to its awaiter, and its
 * reports end without `finished`. Closing it gives up the upload, which then
 * reports nothing more.
 */
public class Upload<T : Any> internal constructor(
    private val sending: Deferred<T>,
    /** What it reports, the bytes sent never less than it last said, ending when it has ended. */
    public val progress: Events<UploadProgress>,
) : AutoCloseable {
    /** What the knowledge base answered it with. */
    public suspend fun await(): T = sending.await()

    /** `await`, for Java. */
    public fun awaitFuture(): CompletableFuture<T> = sending.asCompletableFuture()

    /** Give the upload up: its connection is closed, and it reports nothing more. */
    override fun close(): Unit = sending.cancel()
}

/** Content over whatever carries it: bytes, which never ride the bus, a resource's description and annotations, and a conversation and its runs. */
public interface ContentTransport : AutoCloseable {
    /** Upload a resource, and its further files with it. */
    public fun putBinary(request: PutBinaryRequest): Upload<CreateResourceResponse>

    /** Upload one more file of a resource, beside its display. */
    public fun putRepresentation(resourceId: ResourceId, request: PutRepresentationRequest): Upload<AddRepresentationResponse>

    /** Upload the anchored text of what a resource shows, or showed: one more file of it, whose place no upload names. */
    public fun putAnchoredText(resourceId: ResourceId, request: PutAnchoredTextRequest): Upload<AddRepresentationResponse>

    /** Upload a message as a turn of a conversation. The two ids name the upload, so one sent again is the same turn. */
    public fun putMessage(conversationId: ConversationId, turnId: TurnId, request: PutMessageRequest): Upload<CreateResourceResponse>

    /** Upload a text a model is given beside a conversation. The same text is one resource, whoever sends it. */
    public fun putGivenText(request: PutGivenTextRequest): Upload<CreateResourceResponse>

    /** A resource's bytes, whole: its display's, or, given `checksum`, those of its representation that has it. */
    public suspend fun getBinary(resourceId: ResourceId, checksum: String? = null): ResourceRepresentation

    /** `getBinary`, for Java. */
    public fun getBinaryFuture(resourceId: ResourceId, checksum: String? = null): CompletableFuture<ResourceRepresentation>

    /** The same, as they arrive. */
    public suspend fun getBinaryStream(resourceId: ResourceId, checksum: String? = null): ResourceRepresentationStream

    /** `getBinaryStream`, for Java. */
    public fun getBinaryStreamFuture(resourceId: ResourceId, checksum: String? = null): CompletableFuture<ResourceRepresentationStream>

    /**
     * A resource's anchored text, unpacked: the one read from its display's
     * present bytes, or the decline that says why there is none; or that there
     * is no such text here (`no-map`) or none yet (`not-yet`).
     */
    public suspend fun getAnchoredText(resourceId: ResourceId): AnchoredTextAnswer

    /** `getAnchoredText`, for Java. */
    public fun getAnchoredTextFuture(resourceId: ResourceId): CompletableFuture<AnchoredTextAnswer>

    /** A resource's description, with its annotations, as the gateway answers it. */
    public suspend fun getResourceGraph(resourceId: ResourceId): GetResourceResponse

    /** `getResourceGraph`, for Java. */
    public fun getResourceGraphFuture(resourceId: ResourceId): CompletableFuture<GetResourceResponse>

    /** A resource's annotations, as the gateway answers them. */
    public suspend fun getAnnotations(resourceId: ResourceId): GetAnnotationsResponse

    /** `getAnnotations`, for Java. */
    public fun getAnnotationsFuture(resourceId: ResourceId): CompletableFuture<GetAnnotationsResponse>

    /** A conversation: its turns, and the runs of models over it. */
    public suspend fun getConversation(conversationId: ConversationId): Conversation

    /** `getConversation`, for Java. */
    public fun getConversationFuture(conversationId: ConversationId): CompletableFuture<Conversation>

    /** One run over a conversation, with each tool it called and what came of the call. */
    public suspend fun getConversationRun(conversationId: ConversationId, runId: RunId): ConversationRunDetail

    /** `getConversationRun`, for Java. */
    public fun getConversationRunFuture(conversationId: ConversationId, runId: RunId): CompletableFuture<ConversationRunDetail>
}

/** What a gateway answers of itself. A transport with no gateway behind it does not implement this. */
public interface GatewayOperations {
    public suspend fun getCurrentUser(): UserResponse

    /** `getCurrentUser`, for Java. */
    public fun getCurrentUserFuture(): CompletableFuture<UserResponse>

    /** An address that opens, by itself, the one file of a resource that has `checksum`. Each call asks the gateway for a new one. */
    public suspend fun getMediaUrl(resourceId: ResourceId, checksum: String): MediaUrl

    /** `getMediaUrl`, for Java. */
    public fun getMediaUrlFuture(resourceId: ResourceId, checksum: String): CompletableFuture<MediaUrl>

    public suspend fun getProtectedResourceMetadata(): ProtectedResourceMetadata

    /** `getProtectedResourceMetadata`, for Java. */
    public fun getProtectedResourceMetadataFuture(): CompletableFuture<ProtectedResourceMetadata>

    public suspend fun healthCheck(): HealthResponse

    /** `healthCheck`, for Java. */
    public fun healthCheckFuture(): CompletableFuture<HealthResponse>

    public suspend fun getStatus(): StatusResponse

    /** `getStatus`, for Java. */
    public fun getStatusFuture(): CompletableFuture<StatusResponse>
}
