@file:OptIn(kotlin.ExperimentalStdlibApi::class)

package xynolog.testing

import kotlinx.coroutines.CompletableDeferred
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.channels.Channel
import kotlinx.coroutines.flow.consumeAsFlow
import kotlinx.coroutines.flow.flowOf
import xynolog.errors.TransportError
import xynolog.errors.TransportErrorCode
import xynolog.http.givenTextFormat
import xynolog.identifiers.ConversationId
import xynolog.identifiers.ResourceId
import xynolog.identifiers.RunId
import xynolog.identifiers.TurnId
import xynolog.mediatypes.derivesTextOf
import xynolog.resources.checksumOf
import xynolog.resources.unpackAnchoredText
import xynolog.services.ServiceTexts
import xynolog.telemetry.futureOf
import xynolog.transport.ContentTransport
import xynolog.transport.Events
import xynolog.transport.GatewayOperations
import xynolog.transport.Upload
import xynolog.types.AddRepresentationResponse
import xynolog.types.AnchoredTextAnswer
import xynolog.types.AnchoredTextFieldsFormat
import xynolog.types.Binary
import xynolog.types.ByteSource
import xynolog.types.Conversation
import xynolog.types.ConversationRunDetail
import xynolog.types.CreateResourceResponse
import xynolog.types.GetAnnotationsResponse
import xynolog.types.GetResourceResponse
import xynolog.types.HealthResponse
import xynolog.types.MediaUrl
import xynolog.types.Opening
import xynolog.types.ProtectedResourceMetadata
import xynolog.types.PutAnchoredTextRequest
import xynolog.types.PutBinaryRequest
import xynolog.types.PutGivenTextRequest
import xynolog.types.PutMessageRequest
import xynolog.types.PutRepresentationRequest
import xynolog.types.Representation
import xynolog.types.RepresentationRel
import xynolog.types.ResourceRepresentation
import xynolog.types.ResourceRepresentationStream
import xynolog.types.SourceFailed
import xynolog.types.StatusResponse
import xynolog.types.UploadProgress
import xynolog.types.UploadProgressFinished
import xynolog.types.UploadProgressProgress
import xynolog.types.UploadProgressStarted
import xynolog.types.UserResponse
import xynolog.types.opening
import xynolog.types.totalOf
import java.util.concurrent.CompletableFuture

/** One call made of `InMemoryContent`. */
public sealed interface ContentCall

/** A call of `putBinary`, with what it was given. */
public data class PutBinary(public val request: PutBinaryRequest) : ContentCall

/** A call of `putRepresentation`, with what it was given. */
public data class PutRepresentation(@get:JvmExposeBoxed public val resourceId: ResourceId, public val request: PutRepresentationRequest) : ContentCall

/** A call of `putAnchoredText`, with what it was given. */
public data class PutAnchoredText(@get:JvmExposeBoxed public val resourceId: ResourceId, public val request: PutAnchoredTextRequest) : ContentCall

/** A call of `putMessage`, with what it was given. */
public data class PutMessage(
    @get:JvmExposeBoxed public val conversationId: ConversationId,
    @get:JvmExposeBoxed public val turnId: TurnId,
    public val request: PutMessageRequest,
) : ContentCall

/** A call of `putGivenText`, with what it was given. */
public data class PutGivenText(public val request: PutGivenTextRequest) : ContentCall

/** A call of `getBinary`, with the checksum it was given, null for the display's bytes. */
public data class GetBinary(@get:JvmExposeBoxed public val resourceId: ResourceId, public val checksum: String?) : ContentCall

/** A call of `getBinaryStream`, with the checksum it was given, null for the display's bytes. */
public data class GetBinaryStream(@get:JvmExposeBoxed public val resourceId: ResourceId, public val checksum: String?) : ContentCall

/** A call of `getAnchoredText`. */
public data class GetAnchoredText(@get:JvmExposeBoxed public val resourceId: ResourceId) : ContentCall

/** A call of `getResourceGraph`. */
public data class GetResourceGraph(@get:JvmExposeBoxed public val resourceId: ResourceId) : ContentCall

/** A call of `getAnnotations`. */
public data class GetAnnotations(@get:JvmExposeBoxed public val resourceId: ResourceId) : ContentCall

/** A call of `getConversation`. */
public data class GetConversation(@get:JvmExposeBoxed public val conversationId: ConversationId) : ContentCall

/** A call of `getConversationRun`. */
public data class GetConversationRun(@get:JvmExposeBoxed public val conversationId: ConversationId, @get:JvmExposeBoxed public val runId: RunId) : ContentCall

private fun notFound(what: String, of: String): TransportError = TransportError(TransportErrorCode.NotFound, "InMemoryContent: no $what stored for $of", 404)

/** The refusal of an upload that no knowledge base takes, for `why`. */
private fun badRequest(why: String): TransportError = TransportError(TransportErrorCode.BadRequest, why, 400)

/** One of a resource's files: the representation its description would hold of it, and its bytes. */
private class HeldFile(val representation: Representation, val data: Binary)

/** `bytes`, as a file whose representation is `stated` with their size. */
private fun heldFile(bytes: ByteArray, stated: Representation): HeldFile =
    HeldFile(stated.copy(byteSize = bytes.size.toLong()), Binary(bytes))

/** `bytes`, as the file `request` adds to a resource. */
private fun addedFile(request: PutRepresentationRequest, bytes: ByteArray): HeldFile {
    val stated = Representation(
        mediaType = request.format,
        checksum = checksumOf(bytes),
        storageUri = request.storageUri,
        language = request.language?.takeIf { it.isNotEmpty() },
        rel = RepresentationRel.entries.single { it.value == request.rel.value },
        instrument = request.instrument,
    )
    return heldFile(bytes, stated)
}

/**
 * A `ContentTransport` with no wire, for tests. It keeps what an upload
 * brings and gives it back to a read, by its checksum or, for a resource's
 * display, without one, and records every call made of it. A resource holds
 * the same bytes once, as it does at a gateway. No upload replaces a file but
 * an anchored text, which names the one it replaces: bytes a resource does not
 * hold yet, sent to a `storageUri` where a file is already, of any resource or
 * of the same upload, fail as `conflict`, and nothing of that upload is
 * stored. A message put to a turn twice is one resource, and so
 * is a text a model is given, whoever gives it. What an upload says of a
 * conversation is kept nowhere but in `calls`: a conversation and a run are
 * read as a test seeded them. So is a resource's anchored text: the double
 * unpacks nothing that was put in it.
 * A read of a resource nobody stored, or a file added to one, fails as
 * `not-found`, as a gateway's would, so a test that forgot to seed its
 * content fails where it forgot, not on bytes the double made up; a read of
 * a conversation or a run nobody seeded fails the same way.
 * Nothing it does waits: a future of it runs on the thread that asks.
 */
public class InMemoryContent : ContentTransport {
    /** The files each resource holds, its display among them. */
    private val resources = mutableMapOf<ResourceId, List<HeldFile>>()
    private val anchoredTexts = mutableMapOf<ResourceId, AnchoredTextAnswer>()
    private val graphs = mutableMapOf<ResourceId, GetResourceResponse>()
    private val annotations = mutableMapOf<ResourceId, GetAnnotationsResponse>()

    /** The resource each turn's message is. */
    private val messages = mutableMapOf<Pair<ConversationId, TurnId>, ResourceId>()

    /** The resource each text a model is given is, by its bytes. */
    private val givenTexts = mutableMapOf<Binary, ResourceId>()
    private val conversations = mutableMapOf<ConversationId, Conversation>()
    private val conversationRuns = mutableMapOf<Pair<ConversationId, RunId>, ConversationRunDetail>()
    private val made = mutableListOf<ContentCall>()
    private val scope = CoroutineScope(SupervisorJob() + Dispatchers.Unconfined)

    /** Store `content` as the bytes of `resourceId`'s display. */
    @JvmExposeBoxed
    public fun seed(resourceId: ResourceId, content: ResourceRepresentation): Unit = synchronized(this) {
        val display = heldFile(content.data.value, Representation(mediaType = content.contentType, checksum = checksumOf(content.data.value), rel = RepresentationRel.Display))
        val beside = resources[resourceId].orEmpty().filter { it.representation.rel != RepresentationRel.Display && it.representation.checksum != display.representation.checksum }
        resources[resourceId] = listOf(display) + beside
    }

    /** Store `answer` as what a read of `resourceId`'s anchored text gives. */
    @JvmExposeBoxed
    public fun seedAnchoredText(resourceId: ResourceId, answer: AnchoredTextAnswer): Unit = synchronized(this) { anchoredTexts[resourceId] = answer }

    /** Store `graph` as the description of `resourceId`. */
    @JvmExposeBoxed
    public fun seedGraph(resourceId: ResourceId, graph: GetResourceResponse): Unit = synchronized(this) { graphs[resourceId] = graph }

    /** Store `annotations` as the annotations of `resourceId`. */
    @JvmExposeBoxed
    public fun seedAnnotations(resourceId: ResourceId, annotations: GetAnnotationsResponse): Unit = synchronized(this) { this.annotations[resourceId] = annotations }

    /** Store `conversation` as what a read of it gives. */
    public fun seedConversation(conversation: Conversation): Unit = synchronized(this) { conversations[conversation.conversationId] = conversation }

    /** Store `run` as what a read of it gives. */
    public fun seedConversationRun(run: ConversationRunDetail): Unit = synchronized(this) { conversationRuns[run.conversationId to run.run.runId] = run }

    /** What `resourceId` says of each file it holds, its display first: what its description has as its representations. None for a resource nobody stored. */
    @JvmExposeBoxed
    public fun representations(resourceId: ResourceId): List<Representation> = synchronized(this) { resources[resourceId].orEmpty().map { it.representation } }

    /** Every call made, in order. */
    public val calls: List<ContentCall> get() = synchronized(this) { made.toList() }

    private fun <T> called(call: ContentCall, read: () -> T): T = synchronized(this) {
        made += call
        read()
    }

    /**
     * Stored under an id of this double's making, `test-content-<n>`, its
     * further files beside it.
     */
    override fun putBinary(request: PutBinaryRequest): Upload<CreateResourceResponse> {
        val beside = request.representations.orEmpty()
        return uploaded(listOf(request.file) + beside.map { it.file }, { it.resourceId }) { files ->
            made += PutBinary(request)
            val display = Representation(
                mediaType = request.format,
                checksum = checksumOf(files.first()),
                storageUri = request.storageUri,
                language = request.language?.takeIf { it.isNotEmpty() },
                rel = RepresentationRel.Display,
                instrument = request.instrument,
            )
            val brought = listOf(heldFile(files.first(), display)) + beside.zip(files.drop(1)) { added, bytes -> addedFile(added, bytes) }
            val held = brought.fold(emptyList<HeldFile>()) { held, file -> (held + heldAs(held, file, ServiceTexts::archivistMessagesHttpUploadPlaceTaken)).distinct() }
            CreateResourceResponse(resourceId = newResource(held))
        }
    }

    /** A resource of this double's making, `test-content-<n>`, that holds `files`, its display first. */
    private fun newResource(files: List<HeldFile>): ResourceId =
        ResourceId("test-content-${resources.size + 1}").also { resources[it] = files }

    /**
     * Stored beside the resource's display, and answered with the
     * representation as the resource holds it: of bytes it held already, the
     * one that held them.
     */
    @JvmExposeBoxed
    override fun putRepresentation(resourceId: ResourceId, request: PutRepresentationRequest): Upload<AddRepresentationResponse> =
        uploaded(listOf(request.file), { resourceId }) { files ->
            made += PutRepresentation(resourceId, request)
            val held = resources[resourceId] ?: throw notFound("content", resourceId.value)
            val file = heldAs(held, addedFile(request, files.single()), ServiceTexts::archivistMessagesHttpRepresentationPlaceTaken)
            resources[resourceId] = (held + file).distinct()
            AddRepresentationResponse(representation = file.representation)
        }

    /**
     * Stored as the anchored text of the resource's display, in place of the
     * one it has, and answered with what the resource then says of it. One
     * sent again is the one it has, whatever it `replaces`. It is refused in
     * the order and the words of the Archivist's refusals: bytes that are
     * none, a display whose text is not derived, a text of other bytes, and
     * one in place of another than it has.
     */
    @JvmExposeBoxed
    override fun putAnchoredText(resourceId: ResourceId, request: PutAnchoredTextRequest): Upload<AddRepresentationResponse> =
        uploaded(listOf(request.file), { resourceId }) { files ->
            made += PutAnchoredText(resourceId, request)
            val held = resources[resourceId] ?: throw notFound("content", resourceId.value)
            try {
                unpackAnchoredText(files.single())
            } catch (none: TransportError) {
                throw badRequest(none.message)
            }
            val display = held.single { it.representation.rel == RepresentationRel.Display }.representation
            if (!derivesTextOf(display.mediaType)) throw badRequest(ServiceTexts.archivistMessagesHttpRepresentationTextNotDerived(display.mediaType))
            if (display.checksum != request.contentChecksum) throw badRequest(ServiceTexts.archivistMessagesHttpRepresentationTextOfOtherContent())
            val stated = Representation(
                mediaType = AnchoredTextFieldsFormat.ApplicationVndXynologAnchoredTextPlusJson.value,
                checksum = checksumOf(files.single()),
                rel = RepresentationRel.AnchoredText,
                contentChecksum = request.contentChecksum,
                language = request.language?.takeIf { it.isNotEmpty() },
                instrument = request.instrument,
            )
            val text = heldFile(files.single(), stated)
            val had = held.firstOrNull { it.representation.rel == RepresentationRel.AnchoredText }
            if (had?.representation != text.representation) {
                if (had?.representation?.checksum != request.replaces) {
                    throw TransportError(TransportErrorCode.Conflict, ServiceTexts.archivistMessagesHttpRepresentationTextReplaced(had?.representation?.checksum ?: "none"), 409)
                }
                resources[resourceId] = held - listOfNotNull(had).toSet() + text
            }
            AddRepresentationResponse(representation = text.representation)
        }

    /** Answered with the resource the turn's message is: one of this double's making, or the one put there before. */
    @JvmExposeBoxed
    override fun putMessage(conversationId: ConversationId, turnId: TurnId, request: PutMessageRequest): Upload<CreateResourceResponse> =
        uploaded(listOf(request.file), { it.resourceId }) { files ->
            made += PutMessage(conversationId, turnId, request)
            val display = Representation(mediaType = request.format, checksum = checksumOf(files.single()), rel = RepresentationRel.Display, instrument = request.instrument)
            CreateResourceResponse(resourceId = messages.getOrPut(conversationId to turnId) { newResource(listOf(heldFile(files.single(), display))) })
        }

    /** Answered with the resource that holds the text: one of this double's making, or the one that held it before. */
    override fun putGivenText(request: PutGivenTextRequest): Upload<CreateResourceResponse> =
        uploaded(listOf(request.file), { it.resourceId }) { files ->
            made += PutGivenText(request)
            val display = Representation(mediaType = givenTextFormat(request.madeAs), checksum = checksumOf(files.single()), rel = RepresentationRel.Display)
            CreateResourceResponse(resourceId = givenTexts.getOrPut(Binary(files.single())) { newResource(listOf(heldFile(files.single(), display))) })
        }

    /** The file of `held`, a resource's, that has the bytes of `file`, or `file` where none does: refused, in the words of `placeTaken`, where one of them or of any resource is at its place. */
    private fun heldAs(held: List<HeldFile>, file: HeldFile, placeTaken: (String) -> String): HeldFile {
        held.firstOrNull { it.representation.checksum == file.representation.checksum }?.let { return it }
        val place = file.representation.storageUri!!
        if ((resources.values.flatten() + held).any { it.representation.storageUri == place }) throw TransportError(TransportErrorCode.Conflict, placeTaken(place), 409)
        return file
    }

    /**
     * An upload of `sources`, each read once, as the HTTP transport reads it,
     * and given to `store`, which answers it: it reports their size together
     * where each states its own, that all of it was sent, and the resource
     * `resourceOf` its answer. A source that cannot be opened or read, or
     * gives other than the length it states, fails the upload as the
     * transport's does, and nothing is stored or recorded; one `store`
     * refuses fails as it was refused. What it opened is closed; a close that
     * fails changes nothing of the upload, and this double, with no error
     * stream, reports it nowhere.
     */
    private fun <T : Any> uploaded(sources: List<ByteSource>, resourceOf: (T) -> ResourceId, store: (List<ByteArray>) -> T): Upload<T> {
        val progress = Channel<UploadProgress>(3)
        val sending = CompletableDeferred<T>()
        val opened = mutableListOf<Opening>()
        try {
            try {
                sources.mapTo(opened) { it.opening() }
            } catch (failed: SourceFailed) {
                // A held file that cannot be opened has no size: the upload begins stating none, and ends with its failure.
                progress.trySend(UploadProgressStarted(totalBytes = null))
                throw failed
            }
            val stated = totalOf(opened.map { it.stated })
            progress.trySend(UploadProgressStarted(totalBytes = stated))
            val files = opened.map { it.whole() }
            progress.trySend(UploadProgressProgress(bytesUploaded = files.sumOf { it.size.toLong() }, totalBytes = stated))
            val answer = synchronized(this) { store(files) }
            progress.trySend(UploadProgressFinished(resourceId = resourceOf(answer)))
            sending.complete(answer)
        } catch (failed: SourceFailed) {
            sending.completeExceptionally(failed.transportError())
        } catch (refused: TransportError) {
            sending.completeExceptionally(refused)
        } finally {
            opened.forEach { it.release {} }
            progress.close()
        }
        return Upload(sending, Events(progress.consumeAsFlow()) { progress.close() })
    }

    /** What is stored of `resourceId`'s bytes: its display, or, given `checksum`, whichever of its files has it. */
    private fun bytesOf(resourceId: ResourceId, checksum: String?): ResourceRepresentation {
        val found = resources[resourceId].orEmpty().firstOrNull {
            if (checksum == null) it.representation.rel == RepresentationRel.Display else it.representation.checksum == checksum
        } ?: throw notFound("content", resourceId.value)
        return ResourceRepresentation(data = found.data, contentType = found.representation.mediaType)
    }

    override suspend fun getBinary(resourceId: ResourceId, checksum: String?): ResourceRepresentation = called(GetBinary(resourceId, checksum)) { bytesOf(resourceId, checksum) }

    @JvmExposeBoxed
    override fun getBinaryFuture(resourceId: ResourceId, checksum: String?): CompletableFuture<ResourceRepresentation> = scope.futureOf { getBinary(resourceId, checksum) }

    override suspend fun getBinaryStream(resourceId: ResourceId, checksum: String?): ResourceRepresentationStream {
        val content = called(GetBinaryStream(resourceId, checksum)) { bytesOf(resourceId, checksum) }
        return ResourceRepresentationStream(stream = Events(flowOf(content.data.value)) {}, contentType = content.contentType)
    }

    @JvmExposeBoxed
    override fun getBinaryStreamFuture(resourceId: ResourceId, checksum: String?): CompletableFuture<ResourceRepresentationStream> =
        scope.futureOf { getBinaryStream(resourceId, checksum) }

    override suspend fun getAnchoredText(resourceId: ResourceId): AnchoredTextAnswer =
        called(GetAnchoredText(resourceId)) { anchoredTexts[resourceId] ?: throw notFound("anchored text", resourceId.value) }

    @JvmExposeBoxed
    override fun getAnchoredTextFuture(resourceId: ResourceId): CompletableFuture<AnchoredTextAnswer> = scope.futureOf { getAnchoredText(resourceId) }

    override suspend fun getResourceGraph(resourceId: ResourceId): GetResourceResponse =
        called(GetResourceGraph(resourceId)) { graphs[resourceId] ?: throw notFound("description", resourceId.value) }

    @JvmExposeBoxed
    override fun getResourceGraphFuture(resourceId: ResourceId): CompletableFuture<GetResourceResponse> = scope.futureOf { getResourceGraph(resourceId) }

    override suspend fun getAnnotations(resourceId: ResourceId): GetAnnotationsResponse =
        called(GetAnnotations(resourceId)) { annotations[resourceId] ?: throw notFound("annotations", resourceId.value) }

    @JvmExposeBoxed
    override fun getAnnotationsFuture(resourceId: ResourceId): CompletableFuture<GetAnnotationsResponse> = scope.futureOf { getAnnotations(resourceId) }

    override suspend fun getConversation(conversationId: ConversationId): Conversation =
        called(GetConversation(conversationId)) { conversations[conversationId] ?: throw notFound("conversation", conversationId.value) }

    @JvmExposeBoxed
    override fun getConversationFuture(conversationId: ConversationId): CompletableFuture<Conversation> = scope.futureOf { getConversation(conversationId) }

    override suspend fun getConversationRun(conversationId: ConversationId, runId: RunId): ConversationRunDetail =
        called(GetConversationRun(conversationId, runId)) { conversationRuns[conversationId to runId] ?: throw notFound("run", "${conversationId.value}/${runId.value}") }

    @JvmExposeBoxed
    override fun getConversationRunFuture(conversationId: ConversationId, runId: RunId): CompletableFuture<ConversationRunDetail> =
        scope.futureOf { getConversationRun(conversationId, runId) }

    override fun close(): Unit = Unit
}

/**
 * A `GatewayOperations` for tests that answers only what it was told to. An
 * operation nobody scripted is refused, naming it: a double that answered it
 * with a value of its own making would hand its caller a success nobody
 * decided on. Every call is recorded, answered or not. Nothing it does
 * waits: a future of it runs on the thread that asks.
 */
public class StubGateway : GatewayOperations {
    private var currentUser: UserResponse? = null
    private var mediaUrl: MediaUrl? = null
    private var protectedResourceMetadata: ProtectedResourceMetadata? = null
    private var health: HealthResponse? = null
    private var status: StatusResponse? = null
    private val made = mutableListOf<String>()
    private val scope = CoroutineScope(SupervisorJob() + Dispatchers.Unconfined)

    /** What `getCurrentUser` answers. */
    public fun currentUser(answer: UserResponse): Unit = synchronized(this) { currentUser = answer }

    /** What `getMediaUrl` answers, of any file of any resource. */
    public fun mediaUrl(answer: MediaUrl): Unit = synchronized(this) { mediaUrl = answer }

    /** What `getProtectedResourceMetadata` answers. */
    public fun protectedResourceMetadata(answer: ProtectedResourceMetadata): Unit = synchronized(this) { protectedResourceMetadata = answer }

    /** What `healthCheck` answers. */
    public fun health(answer: HealthResponse): Unit = synchronized(this) { health = answer }

    /** What `getStatus` answers. */
    public fun status(answer: StatusResponse): Unit = synchronized(this) { status = answer }

    /** Every operation called, in order: its name and, when it is of a file, the file's resource and its checksum (`getMediaUrl res-1 9f86d081`). */
    public val calls: List<String> get() = synchronized(this) { made.toList() }

    private fun <T : Any> answered(operation: String, scripted: () -> T?, vararg of: String): T = synchronized(this) {
        made += listOf(operation, *of).joinToString(" ")
        scripted() ?: throw TransportError(TransportErrorCode.Error, "StubGateway: not scripted: $operation")
    }

    override suspend fun getCurrentUser(): UserResponse = answered("getCurrentUser", { currentUser })

    override fun getCurrentUserFuture(): CompletableFuture<UserResponse> = scope.futureOf { getCurrentUser() }

    override suspend fun getMediaUrl(resourceId: ResourceId, checksum: String): MediaUrl = answered("getMediaUrl", { mediaUrl }, resourceId.value, checksum)

    @JvmExposeBoxed
    override fun getMediaUrlFuture(resourceId: ResourceId, checksum: String): CompletableFuture<MediaUrl> = scope.futureOf { getMediaUrl(resourceId, checksum) }

    override suspend fun getProtectedResourceMetadata(): ProtectedResourceMetadata = answered("getProtectedResourceMetadata", { protectedResourceMetadata })

    override fun getProtectedResourceMetadataFuture(): CompletableFuture<ProtectedResourceMetadata> = scope.futureOf { getProtectedResourceMetadata() }

    override suspend fun healthCheck(): HealthResponse = answered("healthCheck", { health })

    override fun healthCheckFuture(): CompletableFuture<HealthResponse> = scope.futureOf { healthCheck() }

    override suspend fun getStatus(): StatusResponse = answered("getStatus", { status })

    override fun getStatusFuture(): CompletableFuture<StatusResponse> = scope.futureOf { getStatus() }
}
