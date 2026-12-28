package xynolog.live

import kotlinx.coroutines.CompletableDeferred
import kotlinx.coroutines.CoroutineDispatcher
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.Job
import kotlinx.coroutines.Runnable
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.cancel
import kotlinx.coroutines.channels.Channel
import kotlinx.coroutines.delay
import kotlinx.coroutines.launch
import kotlinx.coroutines.withTimeout
import kotlinx.coroutines.withTimeoutOrNull
import kotlinx.serialization.json.Json
import kotlinx.serialization.json.JsonElement
import kotlinx.serialization.json.JsonNull
import kotlinx.serialization.json.JsonObject
import kotlinx.serialization.json.JsonPrimitive
import kotlinx.serialization.json.jsonObject
import org.junit.jupiter.api.Assertions.assertTrue
import xynolog.ClientTiming
import xynolog.Recording
import xynolog.XynologClient
import xynolog.bus.OPERATIONS
import xynolog.cache.CacheQuery
import xynolog.cache.CacheRefreshTrigger
import xynolog.cache.CacheRefreshWhen
import xynolog.cache.Cached
import xynolog.errors.TransportError
import xynolog.identifiers.AnnotationId
import xynolog.identifiers.ConversationId
import xynolog.identifiers.ResourceId
import xynolog.identifiers.RunId
import xynolog.identifiers.TurnId
import xynolog.storage.CachePersistence
import xynolog.transport.Broadcast
import xynolog.transport.Carried
import xynolog.transport.ContentTransport
import xynolog.transport.Events
import xynolog.transport.Frame
import xynolog.transport.FrameSink
import xynolog.transport.PendingReply
import xynolog.transport.ReplyRouter
import xynolog.transport.ResourceHold
import xynolog.transport.Transport
import xynolog.transport.Upload
import xynolog.transport.Variable
import xynolog.transport.Watched
import xynolog.types.AddRepresentationResponse
import xynolog.types.AnchoredTextAnswer
import xynolog.types.CacheState
import xynolog.types.ConnectionState
import xynolog.types.Conversation
import xynolog.types.ConversationRunDetail
import xynolog.types.CreateResourceResponse
import xynolog.types.GetAnnotationsResponse
import xynolog.types.GetResourceResponse
import xynolog.types.PutAnchoredTextRequest
import xynolog.types.PutBinaryRequest
import xynolog.types.PutGivenTextRequest
import xynolog.types.PutMessageRequest
import xynolog.types.PutRepresentationRequest
import xynolog.types.ResourceRepresentation
import xynolog.types.ResourceRepresentationStream
import xynolog.types.wireJson
import java.util.concurrent.CompletableFuture
import java.util.concurrent.ConcurrentHashMap
import java.util.concurrent.CopyOnWriteArrayList
import kotlin.coroutines.CoroutineContext
import kotlin.time.TimeSource

/*
 * A knowledge base's answers and events, as small as their shapes allow: what
 * a test of a client's live queries scripts.
 */

internal val RESOURCE = ResourceId("res-1")
internal val OTHER = ResourceId("res-2")

/** An annotation of `RESOURCE`, and one of `OTHER`. */
internal val ANNOTATION = AnnotationId("ann-1")
internal val ELSEWHERE = AnnotationId("ann-2")

/** A conversation and a run over it, and another conversation, with one over that. */
internal val CONVERSATION = ConversationId("c-1")
internal val RUN = RunId("run-1")
internal val OTHER_CONVERSATION = ConversationId("c-2")
internal val OTHER_RUN = RunId("run-2")

internal val LIMITS = listOf("gather:limits-requested", "match:limits-requested")

/** The operations each live query asks, or the read of the content transport it makes, as client/surface.json names that read. */
internal val ASKS: Map<CacheQuery, List<String>> = mapOf(
    CacheQuery.Resource to listOf("browse:resource-requested"),
    CacheQuery.Annotations to listOf("getAnnotations"),
    CacheQuery.Annotation to listOf("browse:annotation-requested"),
    CacheQuery.Events to listOf("browse:events-requested"),
    CacheQuery.ReferencedBy to listOf("gather:referenced-by-requested"),
    CacheQuery.Resources to listOf("browse:resources-requested"),
    CacheQuery.MatchedResources to listOf("match:resources-requested"),
    CacheQuery.EntityTypes to listOf("browse:entity-types-requested"),
    CacheQuery.TagSchemas to listOf("browse:tag-schemas-requested"),
    CacheQuery.Engines to listOf("browse:engines-requested") + LIMITS,
    CacheQuery.Conversations to listOf("browse:conversations-requested"),
    CacheQuery.Conversation to listOf("getConversation"),
    CacheQuery.ConversationRun to listOf("getConversationRun"),
)

internal fun json(text: String): JsonObject = Json.parseToJsonElement(text).jsonObject

internal fun descriptor(resource: ResourceId, name: String = "A resource"): JsonObject =
    json("""{"@context":"https://schema.org","@id":"${resource.value}","name":"$name","representations":[]}""")

internal fun annotation(annotationId: AnnotationId, resource: ResourceId, modified: String? = null): JsonObject = JsonObject(
    json(
        """{"@context":"http://www.w3.org/ns/anno.jsonld","type":"Annotation","id":"${annotationId.value}","motivation":"highlighting","target":"${resource.value}","created":"2026-10-06T00:00:00.000Z"}""",
    ) + listOfNotNull(modified?.let { "modified" to JsonPrimitive(it) }),
)

private val PAGE = json("""{"resources":[],"total":0,"offset":0,"limit":100}""")

private val ANSWERS: Map<String, JsonElement> = mapOf(
    "browse:resource-requested" to JsonObject(mapOf("resource" to descriptor(RESOURCE), "lastSequence" to JsonPrimitive(1))),
    "browse:annotation-requested" to JsonObject(mapOf("annotation" to annotation(ANNOTATION, RESOURCE), "resource" to JsonNull, "resolvedResource" to JsonNull)),
    "browse:events-requested" to json("""{"events":[],"total":0,"resourceId":"${RESOURCE.value}"}"""),
    "gather:referenced-by-requested" to json("""{"referencedBy":[],"total":0,"offset":0,"limit":50}"""),
    "browse:resources-requested" to PAGE,
    "match:resources-requested" to JsonObject(PAGE + ("matchKind" to JsonPrimitive("lexical"))),
    "browse:entity-types-requested" to json("""{"entityTypes":["Person"]}"""),
    "browse:tag-schemas-requested" to json("""{"tagSchemas":[]}"""),
    "browse:engines-requested" to json("""{"engines":[]}"""),
    "browse:conversations-requested" to json("""{"conversations":[],"total":0,"offset":0,"limit":50}"""),
) + LIMITS.associateWith { json("""{"limits":[]}""") }

/**
 * A gateway's transport as a test of live queries meets it. It answers each
 * operation a live query asks with a small knowledge base's answer, as often
 * as it is asked, or, `answered` false, answers none: the test does. It
 * delivers what a test gives it, keeps each hold on a resource's scope, and
 * goes down and up as a test says.
 */
internal class Kb(private val answered: Boolean = true) : Transport {
    val emitted = CopyOnWriteArrayList<Frame>()
    private val router = ReplyRouter(Dispatchers.Unconfined)
    private var sink: FrameSink? = null
    private val now = Variable(ConnectionState.Open)
    private val holds = ConcurrentHashMap<ResourceId, Int>()
    private val queued = ConcurrentHashMap<String, ArrayDeque<JsonElement>>()
    private val refused = ConcurrentHashMap.newKeySet<String>()
    private val holding = ConcurrentHashMap.newKeySet<String>()

    /** Answer the next requests of `operation` with these responses, one each, before what the knowledge base would. */
    fun queue(operation: String, vararg responses: JsonElement) {
        synchronized(queued) { queued.getOrPut(operation) { ArrayDeque() }.addAll(responses) }
    }

    /** Refuse every request of `operation` from now on. */
    fun refuse(operation: String) {
        refused += operation
    }

    /** Answer no request of `operation` from now on: each waits for the test to answer or refuse it. */
    fun hold(operation: String) {
        holding += operation
    }

    /** Every request of `operation`, in the order they were made. */
    fun askedFor(operation: String): List<Frame> = emitted.filter { it.channel == operation }

    /** How many hold the scope of `resource`. */
    fun holds(resource: ResourceId): Int = holds[resource] ?: 0

    /** The resources whose scope something holds. */
    fun scopes(): List<ResourceId> = holds.filterValues { it > 0 }.keys.sortedBy { it.value }

    fun setState(state: ConnectionState) {
        now.set(state)
    }

    /** Deliver a frame as the bus would: to the client, published to everyone there whatever scope it came on, as a transport bridges it, and to the request it answers. */
    fun deliver(frame: Frame) {
        sink?.deliver(frame.copy(scope = null))
        router.route(frame)
    }

    /** Answer a request with `response`, as the service that answers its operation would: naming what the request named. */
    fun answer(request: Frame, response: JsonElement) {
        val operation = OPERATIONS.getValue(request.channel)
        val named = operation.replyNames.associateWith { request.payload.getValue(it) }
        deliver(Frame(operation.result.name, JsonObject(named + ("response" to response)), request.correlationId))
    }

    /** Answer a request as the knowledge base would. */
    fun answer(request: Frame): Unit = answer(request, ANSWERS.getValue(request.channel))

    /** Answer a request with a failure. */
    fun refuse(request: Frame, message: String = "the service refused") {
        deliver(Frame(OPERATIONS.getValue(request.channel).failure.name, json("""{"code":"rejected","message":"$message"}"""), request.correlationId))
    }

    override val baseUrl: String = "http://kb.test"
    override val state: Watched<ConnectionState> = now.reading()

    override suspend fun emit(channel: String, payload: JsonObject, scope: ResourceId?, correlationId: String?): Long? {
        val request = Frame(channel, payload, correlationId, scope)
        emitted += request
        if (!answered || correlationId == null || channel in holding) return 1
        when {
            channel in refused -> refuse(request, "the scripted gateway refuses $channel")
            else -> {
                val response = synchronized(queued) { queued[channel]?.removeFirstOrNull() } ?: ANSWERS[channel]
                if (response != null) answer(request, response) else refuse(request, "nothing scripted answers $channel")
            }
        }
        return 1
    }

    override fun emitFuture(channel: String, payload: JsonObject, scope: ResourceId?, correlationId: String?): CompletableFuture<Long?> =
        throw UnsupportedOperationException("the client emits by its own future")

    override fun frames(channel: String): Events<Carried> = Broadcast<Carried>().listen()

    override fun isSubscribed(channel: String): Boolean = true

    override fun subscribeToResource(resourceId: ResourceId): ResourceHold {
        holds.merge(resourceId, 1, Int::plus)
        return ResourceHold { holds.merge(resourceId, -1, Int::plus) }
    }

    override fun failures(): Events<TransportError> = Broadcast<TransportError>().listen()

    override fun bridgeInto(bus: FrameSink) {
        sink = bus
    }

    override fun trackReply(correlationId: String, replyChannels: Collection<String>): PendingReply = router.track(correlationId, replyChannels)

    override fun close() {
        now.set(ConnectionState.Closed)
        now.end()
        router.close()
    }
}

/**
 * A content transport that answers the reads a live query makes: a resource's
 * annotations with `RESOURCE`'s one, and a conversation or a run over one with
 * one of the id asked for; each at once, or, `answered` false, once the test
 * `answer`s.
 */
internal class KbContent(private val answered: Boolean = true) : ContentTransport {
    /** The resources whose annotations were read, in order. */
    val reads = CopyOnWriteArrayList<ResourceId>()

    /** The conversations read, in order. */
    val conversationsRead = CopyOnWriteArrayList<ConversationId>()

    /** The runs read, in order, each with its conversation. */
    val runsRead = CopyOnWriteArrayList<Pair<ConversationId, RunId>>()
    private val released = CompletableDeferred<Unit>()

    /** Answer every read, those waiting and those to come. */
    fun answer() {
        released.complete(Unit)
    }

    override suspend fun getAnnotations(resourceId: ResourceId): GetAnnotationsResponse {
        reads += resourceId
        if (!answered) released.await()
        return wireJson.decodeFromJsonElement(
            GetAnnotationsResponse.serializer(),
            JsonObject(mapOf("annotations" to kotlinx.serialization.json.JsonArray(listOf(annotation(ANNOTATION, RESOURCE))), "total" to JsonPrimitive(1))),
        )
    }

    override suspend fun getConversation(conversationId: ConversationId): Conversation {
        conversationsRead += conversationId
        if (!answered) released.await()
        val turn = """{"turnId":"t-1","message":{"resourceId":"res-1","contentChecksum":"9f86d081"},"by":{"@type":"Person","@id":"did:web:example.org:users:alice"},"added":"2026-10-06T00:00:00.000Z"}"""
        return wireJson.decodeFromJsonElement(Conversation.serializer(), json("""{"conversationId":"${conversationId.value}","title":"A conversation","turns":[$turn],"runs":[]}"""))
    }

    override suspend fun getConversationRun(conversationId: ConversationId, runId: RunId): ConversationRunDetail {
        runsRead += conversationId to runId
        if (!answered) released.await()
        val run = """{"runId":"${runId.value}","answersTurnId":"t-1","given":[],"shownFromTurnId":"t-1","by":{"@type":"Person","@id":"did:web:example.org:users:alice"},"started":"2026-10-06T00:00:00.000Z","state":"open"}"""
        return wireJson.decodeFromJsonElement(ConversationRunDetail.serializer(), json("""{"conversationId":"${conversationId.value}","run":$run,"steps":[]}"""))
    }

    private fun unasked(): Nothing = throw AssertionError("a live query makes no other call of the content")

    override fun putBinary(request: PutBinaryRequest): Upload<CreateResourceResponse> = unasked()

    override fun putRepresentation(resourceId: ResourceId, request: PutRepresentationRequest): Upload<AddRepresentationResponse> = unasked()

    override suspend fun getBinary(resourceId: ResourceId, checksum: String?): ResourceRepresentation = unasked()

    override fun getBinaryFuture(resourceId: ResourceId, checksum: String?): CompletableFuture<ResourceRepresentation> = unasked()

    override suspend fun getBinaryStream(resourceId: ResourceId, checksum: String?): ResourceRepresentationStream = unasked()

    override fun getBinaryStreamFuture(resourceId: ResourceId, checksum: String?): CompletableFuture<ResourceRepresentationStream> = unasked()

    override suspend fun getAnchoredText(resourceId: ResourceId): AnchoredTextAnswer = unasked()

    override fun getAnchoredTextFuture(resourceId: ResourceId): CompletableFuture<AnchoredTextAnswer> = unasked()

    override suspend fun getResourceGraph(resourceId: ResourceId): GetResourceResponse = unasked()

    override fun getResourceGraphFuture(resourceId: ResourceId): CompletableFuture<GetResourceResponse> = unasked()

    override fun getAnnotationsFuture(resourceId: ResourceId): CompletableFuture<GetAnnotationsResponse> = unasked()

    override fun putAnchoredText(resourceId: ResourceId, request: PutAnchoredTextRequest): Upload<AddRepresentationResponse> = unasked()

    override fun putMessage(conversationId: ConversationId, turnId: TurnId, request: PutMessageRequest): Upload<CreateResourceResponse> = unasked()

    override fun putGivenText(request: PutGivenTextRequest): Upload<CreateResourceResponse> = unasked()

    override fun getConversationFuture(conversationId: ConversationId): CompletableFuture<Conversation> = unasked()

    override fun getConversationRunFuture(conversationId: ConversationId, runId: RunId): CompletableFuture<ConversationRunDetail> = unasked()

    override fun close() = Unit
}

/**
 * A client over a knowledge base that answers every read a live query makes,
 * or none, keeping its queries where `persistence` says. The client's work and
 * its watchers' run on `context`, whose waits keep `clock`'s time.
 */
internal class KbWorld(context: CoroutineContext, clock: TimeSource, windowMs: Long = 100, answered: Boolean = true, persistence: CachePersistence? = null) {
    val kb = Kb(answered)
    val content = KbContent(answered)
    val client = XynologClient(kb, content, Recording(), ClientTiming(invalidationWindowMs = windowMs), persistence, context, clock)
    private val watching = CoroutineScope(SupervisorJob() + context)

    /** How often each operation is asked, and each read of the content made, so far. */
    fun asked(): Map<String, Int> {
        val read = content.reads.map { "getAnnotations" } + content.conversationsRead.map { "getConversation" } + content.runsRead.map { "getConversationRun" }
        return (kb.emitted.map { it.channel } + read).groupingBy { it }.eachCount()
    }

    /** A collector of `query`, from now on. */
    fun <T : Any> watch(query: Cached<T>): Watcher<T> = Watcher(query, watching)

    fun close() {
        client.close()
        watching.cancel()
    }
}

/** One collector of a live query: the states it is given, in order, and its end. */
internal class Watcher<T : Any>(query: Cached<T>, scope: CoroutineScope) {
    private val given = Channel<CacheState<T>>(Channel.UNLIMITED)
    val ended = CompletableDeferred<Unit>()
    private val collecting: Job = scope.launch {
        try {
            query.collect { given.send(it) }
        } finally {
            ended.complete(Unit)
        }
    }

    /** The next state it is given, which is to come soon. */
    suspend fun next(): CacheState<T> = withTimeout(5_000) { given.receive() }

    /** The next state it is given that is a value. */
    suspend fun ready(): CacheState.Ready<T> {
        while (true) (next() as? CacheState.Ready<T>)?.let { return it }
    }

    /** It is given nothing for `ms`. */
    suspend fun nothingFor(ms: Long = 200) {
        val given = withTimeoutOrNull(ms) { this@Watcher.given.receive() }
        assertTrue(given == null, "it was given $given")
    }

    /** Its states end soon, with nothing more given. */
    suspend fun ends() {
        withTimeout(5_000) { ended.await() }
        assertTrue(given.tryReceive().getOrNull() == null, "it was given something before it ended")
    }

    /** It stops collecting. */
    fun leave(): Unit = collecting.cancel()
}

/**
 * Where a watcher can collect, which a test keeps busy: while it is, the
 * watcher lags, and when it catches up it is given only the latest state. What
 * runs here runs on `beneath`, the test's dispatcher, once it is let go.
 */
internal class Lagging(private val beneath: CoroutineDispatcher) :
    CoroutineDispatcher(),
    AutoCloseable {
    private val waiting = ArrayDeque<Pair<CoroutineContext, Runnable>>()
    private var busy = false
    val scope = CoroutineScope(SupervisorJob() + this)

    override fun dispatch(context: CoroutineContext, block: Runnable) {
        if (busy) waiting.addLast(context to block) else beneath.dispatch(context, block)
    }

    /** Do `block` while it is busy, and let it go after. */
    suspend fun <R> whileBusy(block: suspend () -> R): R {
        busy = true
        try {
            return block()
        } finally {
            busy = false
            while (waiting.isNotEmpty()) waiting.removeFirst().let { (context, work) -> beneath.dispatch(context, work) }
        }
    }

    override fun close(): Unit = scope.cancel()
}

/** Wait until `done`, as soon as it is so. */
internal suspend fun eventually(done: () -> Boolean) = withTimeout(5_000) {
    while (!done()) delay(5)
}

/** A recorded event, as the stream carries it. */
internal fun recorded(kind: String, resource: ResourceId?, payload: JsonObject = JsonObject(emptyMap())): JsonObject = JsonObject(
    json("""{"id":"evt-1","type":"$kind","timestamp":"2026-10-06T00:00:00.000Z","userId":"did:web:example.org:users:alice","version":1,"metadata":{"sequenceNumber":1}}""") +
        ("payload" to payload) + listOfNotNull(resource?.let { "resourceId" to JsonPrimitive(it.value) }),
)

/** An event that is `trigger`, about `resource` and its annotation `of`, which the stream carries on its resource's scope, or about `conversation` and `run`, where it names one. */
internal fun event(
    trigger: CacheRefreshTrigger,
    whenIs: CacheRefreshWhen? = null,
    resource: ResourceId = RESOURCE,
    of: AnnotationId = ANNOTATION,
    conversation: ConversationId = CONVERSATION,
    run: RunId? = RUN,
): Frame {
    val name = trigger.wire
    val named = json("""{"annotationId":"${of.value}"}""")
    return when (trigger) {
        CacheRefreshTrigger.Reopened -> throw AssertionError("a reopening is no event")
        // Its channel's reading takes it, and the annotation id its row names is present and is no AnnotationId.
        CacheRefreshTrigger.Unreadable -> Frame("mark:removed", recorded("mark:removed", resource, json("""{"annotationId":"not an annotation id"}""")), null, resource)
        CacheRefreshTrigger.BusResumeGap -> Frame(name, json("""{"scope":"${resource.value}","lastSeenId":"p-${resource.value}-1","reason":"retention-exceeded"}"""))
        CacheRefreshTrigger.MarkDeleteOk -> Frame(name, json("""{"response":{"annotationId":"${of.value}"}}"""), "cid-delete")
        CacheRefreshTrigger.MarkRemoved -> Frame(name, recorded(name, resource, named), null, resource)
        CacheRefreshTrigger.MarkBodyUpdated -> {
            val updated = recorded(name, resource, named)
            val carried = if (whenIs == CacheRefreshWhen.Enriched) JsonObject(updated + ("annotation" to annotation(of, resource, "2026-10-06T01:00:00.000Z"))) else updated
            Frame(name, carried, null, resource)
        }
        CacheRefreshTrigger.MarkAdded, CacheRefreshTrigger.MarkEntityTagAdded, CacheRefreshTrigger.MarkEntityTagRemoved,
        CacheRefreshTrigger.MarkArchived, CacheRefreshTrigger.MarkUnarchived,
        CacheRefreshTrigger.YieldRepresentationAdded, CacheRefreshTrigger.YieldRepresentationRemoved,
        -> Frame(name, recorded(name, resource), null, resource)
        // Heard by every client, on no scope.
        CacheRefreshTrigger.YieldCreated, CacheRefreshTrigger.YieldUpdated, CacheRefreshTrigger.YieldCloned, CacheRefreshTrigger.YieldMoved ->
            Frame(name, recorded(name, resource))
        CacheRefreshTrigger.YieldTurnAdded, CacheRefreshTrigger.ConversationRunStarted, CacheRefreshTrigger.ConversationRunEnded -> {
            val about = listOfNotNull("conversationId" to JsonPrimitive(conversation.value), run?.let { "runId" to JsonPrimitive(it.value) })
            Frame(name, recorded(name, null, JsonObject(about.toMap())))
        }
        CacheRefreshTrigger.MarkConversationNamed -> Frame(name, recorded(name, null, json("""{"conversationId":"${conversation.value}","name":"A name"}""")))
        CacheRefreshTrigger.FrameEntityTypeAdded, CacheRefreshTrigger.FrameTagSchemaAdded -> Frame(name, recorded(name, null))
    }
}
