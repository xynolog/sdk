package xynolog

import kotlinx.coroutines.CompletableDeferred
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.awaitCancellation
import kotlinx.coroutines.flow.emptyFlow
import kotlinx.serialization.builtins.ListSerializer
import kotlinx.serialization.json.JsonArray
import kotlinx.serialization.json.JsonElement
import kotlinx.serialization.json.JsonNull
import kotlinx.serialization.json.JsonObject
import kotlinx.serialization.json.JsonPrimitive
import xynolog.bus.OPERATIONS
import xynolog.errors.BusRequestError
import xynolog.errors.IdentityUnverifiableError
import xynolog.errors.JobError
import xynolog.errors.SessionError
import xynolog.errors.SignInError
import xynolog.errors.SpanRefusedError
import xynolog.errors.TransportError
import xynolog.errors.UnknownKbError
import xynolog.errors.XynologError
import xynolog.identifiers.ConversationId
import xynolog.identifiers.ResourceId
import xynolog.identifiers.RunId
import xynolog.identifiers.TurnId
import xynolog.transport.Broadcast
import xynolog.transport.Carried
import xynolog.transport.ContentTransport
import xynolog.transport.Events
import xynolog.transport.Frame
import xynolog.transport.FrameSink
import xynolog.transport.GatewayOperations
import xynolog.transport.PendingReply
import xynolog.transport.Refused
import xynolog.transport.ReplyRouter
import xynolog.transport.ResourceHold
import xynolog.transport.Transport
import xynolog.transport.Upload
import xynolog.transport.Variable
import xynolog.transport.Watched
import xynolog.types.AddRepresentationResponse
import xynolog.types.AnchoredTextAnswer
import xynolog.types.ByteSource
import xynolog.types.ConnectionState
import xynolog.types.Conversation
import xynolog.types.ConversationRunDetail
import xynolog.types.CreateResourceResponse
import xynolog.types.GetAnnotationsResponse
import xynolog.types.GetResourceResponse
import xynolog.types.HealthResponse
import xynolog.types.Instrument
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
import xynolog.types.UserResponse
import xynolog.types.opening
import xynolog.types.wireJson
import java.io.InputStream
import java.util.concurrent.CompletableFuture
import java.util.concurrent.ConcurrentHashMap
import java.util.concurrent.CopyOnWriteArrayList
import java.util.concurrent.atomic.AtomicInteger

/** What a call did: on which route, to what, with what. */
internal data class Did(val route: String, val name: String, val sends: JsonObject)

internal fun obj(vararg pairs: Pair<String, JsonElement>) = JsonObject(mapOf(*pairs))

/** This as the frame it is; a test that reads a frame's refusal here fails. */
internal fun Carried.frame(): Frame = when (this) {
    is Frame -> this
    is Refused -> throw AssertionError("refused: $this")
}

/**
 * A transport, a content transport and a gateway in one, which keep what each
 * call did and answer none but the requests a case answers, and the bytes a
 * test serves: a case holds what a call did, step by step, and not what it was
 * answered.
 */
internal class Recording :
    Transport,
    GatewayOperations,
    ContentTransport {
    val did = CopyOnWriteArrayList<Did>()
    private val router = ReplyRouter(Dispatchers.Unconfined)
    private val answers = ConcurrentHashMap<String, JsonElement>()

    /** A resource's bytes, served to whoever reads any resource's: nothing is served when it is none. */
    var serves: ResourceRepresentation? = null

    private fun saw(route: String, name: String, sends: JsonObject) {
        did += Did(route, name, sends)
    }

    /** Answer the next request on `channel` with `response` on its operation's result channel, once: a reply that carries none when it is `JsonNull`. */
    fun answer(channel: String, response: JsonElement) {
        answers[channel] = response
    }

    override val baseUrl: String = "http://kb.test"
    override val state: Watched<ConnectionState> = Variable(ConnectionState.Open).reading()

    override suspend fun emit(channel: String, payload: JsonObject, scope: ResourceId?, correlationId: String?): Long? {
        saw("emit", channel, payload)
        answers.remove(channel)?.let { response ->
            val reply = if (response is JsonNull) obj() else obj("response" to response)
            router.route(Frame(OPERATIONS.getValue(channel).result.name, reply, correlationId))
        }
        return 1
    }

    override fun emitFuture(channel: String, payload: JsonObject, scope: ResourceId?, correlationId: String?): CompletableFuture<Long?> =
        throw UnsupportedOperationException("the client emits by its own future")

    override fun frames(channel: String): Events<Carried> = Broadcast<Carried>().listen()

    override fun isSubscribed(channel: String): Boolean = true

    override fun subscribeToResource(resourceId: ResourceId): ResourceHold = ResourceHold {}

    override fun failures(): Events<TransportError> = Broadcast<TransportError>().listen()

    override fun bridgeInto(bus: FrameSink) = Unit

    override fun trackReply(correlationId: String, replyChannels: Collection<String>): PendingReply = router.track(correlationId, replyChannels)

    override fun close() = router.close()

    private suspend fun <T> asked(route: String, name: String, sends: JsonObject = obj()): T {
        saw(route, name, sends)
        awaitCancellation()
    }

    private fun resource(resourceId: ResourceId) = obj("resourceId" to JsonPrimitive(resourceId.value))

    private fun unasked(): Nothing = throw UnsupportedOperationException("the client asks by its suspending call")

    override suspend fun getCurrentUser(): UserResponse = asked("gateway", "getCurrentUser")

    override fun getCurrentUserFuture(): CompletableFuture<UserResponse> = unasked()

    override suspend fun getMediaUrl(resourceId: ResourceId, checksum: String): MediaUrl = asked("gateway", "getMediaUrl", bytes(resourceId, checksum))

    override fun getMediaUrlFuture(resourceId: ResourceId, checksum: String): CompletableFuture<MediaUrl> = unasked()

    override suspend fun getProtectedResourceMetadata(): ProtectedResourceMetadata = asked("gateway", "getProtectedResourceMetadata")

    override fun getProtectedResourceMetadataFuture(): CompletableFuture<ProtectedResourceMetadata> = unasked()

    override suspend fun healthCheck(): HealthResponse = asked("gateway", "healthCheck")

    override fun healthCheckFuture(): CompletableFuture<HealthResponse> = unasked()

    override suspend fun getStatus(): StatusResponse = asked("gateway", "getStatus")

    override fun getStatusFuture(): CompletableFuture<StatusResponse> = unasked()

    override fun putBinary(request: PutBinaryRequest): Upload<CreateResourceResponse> {
        saw(
            "content",
            "putBinary",
            obj(
                "name" to JsonPrimitive(request.name),
                "content" to JsonPrimitive(whole(request.file).toString(Charsets.UTF_8)),
                "format" to JsonPrimitive(request.format),
                "storageUri" to JsonPrimitive(request.storageUri),
                *listOfNotNull(
                    request.cloneToken?.let { "cloneToken" to JsonPrimitive(it) },
                    request.archiveOriginal?.let { "archiveOriginal" to JsonPrimitive(it) },
                    request.representations?.let { further -> "representations" to JsonArray(further.map(::added)) },
                    request.instrument?.let(::madeWith),
                ).toTypedArray(),
            ),
        )
        return Upload(CompletableDeferred(), Events(emptyFlow()) {})
    }

    override fun putRepresentation(resourceId: ResourceId, request: PutRepresentationRequest): Upload<AddRepresentationResponse> {
        saw("content", "putRepresentation", JsonObject(resource(resourceId) + added(request)))
        return Upload(CompletableDeferred(), Events(emptyFlow()) {})
    }

    override fun putAnchoredText(resourceId: ResourceId, request: PutAnchoredTextRequest): Upload<AddRepresentationResponse> {
        saw(
            "content",
            "putAnchoredText",
            obj(
                "resourceId" to JsonPrimitive(resourceId.value),
                "content" to JsonPrimitive(whole(request.file).toString(Charsets.UTF_8)),
                "contentChecksum" to JsonPrimitive(request.contentChecksum),
                *listOfNotNull(
                    request.replaces?.let { "replaces" to JsonPrimitive(it) },
                    request.jobId?.let { "jobId" to JsonPrimitive(it.value) },
                    request.attempt?.let { "attempt" to JsonPrimitive(it.value) },
                    request.language?.let { "language" to JsonPrimitive(it) },
                    request.instrument?.let(::madeWith),
                ).toTypedArray(),
            ),
        )
        return Upload(CompletableDeferred(), Events(emptyFlow()) {})
    }

    override fun putMessage(conversationId: ConversationId, turnId: TurnId, request: PutMessageRequest): Upload<CreateResourceResponse> {
        saw(
            "content",
            "putMessage",
            obj(
                "conversationId" to JsonPrimitive(conversationId.value),
                "turnId" to JsonPrimitive(turnId.value),
                "name" to JsonPrimitive(request.name),
                "content" to JsonPrimitive(whole(request.file).toString(Charsets.UTF_8)),
                "format" to JsonPrimitive(request.format),
                *listOfNotNull(
                    request.priorTurnId?.let { "priorTurnId" to JsonPrimitive(it.value) },
                    request.runId?.let { "runId" to JsonPrimitive(it.value) },
                    request.instrument?.let(::madeWith),
                ).toTypedArray(),
            ),
        )
        return Upload(CompletableDeferred(), Events(emptyFlow()) {})
    }

    override fun putGivenText(request: PutGivenTextRequest): Upload<CreateResourceResponse> {
        saw(
            "content",
            "putGivenText",
            obj("madeAs" to JsonPrimitive(request.madeAs.value), "content" to JsonPrimitive(whole(request.file).toString(Charsets.UTF_8))),
        )
        return Upload(CompletableDeferred(), Events(emptyFlow()) {})
    }

    private fun added(request: PutRepresentationRequest) = obj(
        "content" to JsonPrimitive(whole(request.file).toString(Charsets.UTF_8)),
        "format" to JsonPrimitive(request.format),
        "rel" to JsonPrimitive(request.rel.value),
        "storageUri" to JsonPrimitive(request.storageUri),
        *listOfNotNull(request.language?.let { "language" to JsonPrimitive(it) }, request.instrument?.let(::madeWith)).toTypedArray(),
    )

    private fun madeWith(instrument: List<Instrument>) = "instrument" to wireJson.encodeToJsonElement(ListSerializer(Instrument.serializer()), instrument)

    /** What a read of a resource's bytes, or an address of them, asks for: `checksum` too, where it is given one. */
    private fun bytes(resourceId: ResourceId, checksum: String?) = JsonObject(resource(resourceId) + listOfNotNull(checksum?.let { "checksum" to JsonPrimitive(it) }))

    override suspend fun getBinary(resourceId: ResourceId, checksum: String?): ResourceRepresentation = serves ?: asked("content", "getBinary", bytes(resourceId, checksum))

    override fun getBinaryFuture(resourceId: ResourceId, checksum: String?): CompletableFuture<ResourceRepresentation> = unasked()

    override suspend fun getBinaryStream(resourceId: ResourceId, checksum: String?): ResourceRepresentationStream =
        asked("content", "getBinaryStream", bytes(resourceId, checksum))

    override fun getBinaryStreamFuture(resourceId: ResourceId, checksum: String?): CompletableFuture<ResourceRepresentationStream> = unasked()

    override suspend fun getAnchoredText(resourceId: ResourceId): AnchoredTextAnswer = asked("content", "getAnchoredText", resource(resourceId))

    override fun getAnchoredTextFuture(resourceId: ResourceId): CompletableFuture<AnchoredTextAnswer> = unasked()

    override suspend fun getResourceGraph(resourceId: ResourceId): GetResourceResponse = asked("content", "getResourceGraph", resource(resourceId))

    override fun getResourceGraphFuture(resourceId: ResourceId): CompletableFuture<GetResourceResponse> = unasked()

    override suspend fun getAnnotations(resourceId: ResourceId): GetAnnotationsResponse = asked("content", "getAnnotations", resource(resourceId))

    override fun getAnnotationsFuture(resourceId: ResourceId): CompletableFuture<GetAnnotationsResponse> = unasked()

    override suspend fun getConversation(conversationId: ConversationId): Conversation =
        asked("content", "getConversation", obj("conversationId" to JsonPrimitive(conversationId.value)))

    override fun getConversationFuture(conversationId: ConversationId): CompletableFuture<Conversation> = unasked()

    override suspend fun getConversationRun(conversationId: ConversationId, runId: RunId): ConversationRunDetail =
        asked("content", "getConversationRun", obj("conversationId" to JsonPrimitive(conversationId.value), "runId" to JsonPrimitive(runId.value)))

    override fun getConversationRunFuture(conversationId: ConversationId, runId: RunId): CompletableFuture<ConversationRunDetail> = unasked()
}

/** A source that counts its openings and their closings, each opening reading `first` and then throwing `thrown`, or ending, with none, and stating `length`. */
internal class Failing(private val first: ByteArray, private val thrown: Throwable?, length: Long?) {
    val opened = AtomicInteger()
    val closed = AtomicInteger()
    val source = ByteSource.Produced(
        {
            opened.incrementAndGet()
            object : InputStream() {
                private var at = 0

                override fun read(): Int = if (at < first.size) first[at++].toInt() and 0xFF else thrown?.let { throw it } ?: -1

                override fun read(into: ByteArray, off: Int, len: Int): Int {
                    if (len == 0) return 0
                    if (at == first.size) return read()
                    val n = minOf(len, first.size - at)
                    first.copyInto(into, off, at, at + n)
                    at += n
                    return n
                }

                override fun close() {
                    closed.incrementAndGet()
                }
            }
        },
        length,
    )
}

/** Every byte of `source`, read as an upload reads it, and what was opened closed. */
private fun whole(source: ByteSource): ByteArray {
    val opened = source.opening()
    return try {
        opened.whole()
    } finally {
        opened.release { throw it }
    }
}

/** The code `error` carries, as a case states it, or none for a caller's mistake, which carries none. */
internal fun codeOf(error: XynologError): String? = when (error) {
    is TransportError -> error.code
    is BusRequestError -> error.code
    is SignInError -> error.code
    is SessionError -> error.code
    is JobError -> error.code
    is IdentityUnverifiableError -> error.code
    is SpanRefusedError -> error.code
    is UnknownKbError -> null
}
