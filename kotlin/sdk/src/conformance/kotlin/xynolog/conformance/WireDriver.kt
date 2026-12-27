package xynolog.conformance

import io.opentelemetry.api.GlobalOpenTelemetry
import io.opentelemetry.api.trace.propagation.W3CTraceContextPropagator
import io.opentelemetry.context.Context
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.Job
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.cancel
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.joinAll
import kotlinx.coroutines.launch
import kotlinx.coroutines.runBlocking
import kotlinx.coroutines.withContext
import kotlinx.serialization.KSerializer
import kotlinx.serialization.json.JsonElement
import kotlinx.serialization.json.JsonNull
import kotlinx.serialization.json.JsonObject
import kotlinx.serialization.json.JsonPrimitive
import kotlinx.serialization.json.booleanOrNull
import xynolog.bus.OPERATIONS
import xynolog.bus.request
import xynolog.http.HttpContentTransport
import xynolog.http.HttpTransport
import xynolog.http.TokenRefresher
import xynolog.identifiers.AnnotationId
import xynolog.identifiers.ConversationId
import xynolog.identifiers.JobId
import xynolog.identifiers.ResourceId
import xynolog.identifiers.RunId
import xynolog.identifiers.TurnId
import xynolog.telemetry.continuing
import xynolog.transport.Frame
import xynolog.transport.Refused
import xynolog.transport.ResourceHold
import xynolog.transport.Upload
import xynolog.types.ByteSource
import xynolog.types.ConformanceDriverLineErrorStream
import xynolog.types.ConformanceDriverLineFrame
import xynolog.types.ConformanceDriverLineFrameFrame
import xynolog.types.ConformanceDriverLineProgress
import xynolog.types.ConformanceDriverLineProgressProgress
import xynolog.types.ConformanceDriverLineState
import xynolog.types.ConnectionState
import xynolog.types.CreateResourceResponse
import xynolog.types.GivenTextKind
import xynolog.types.PutAnchoredTextRequest
import xynolog.types.PutBinaryRequest
import xynolog.types.PutGivenTextRequest
import xynolog.types.PutMessageRequest
import xynolog.types.PutRepresentationRequest
import xynolog.types.TraceCarrier
import xynolog.types.UploadProgressProgress
import xynolog.types.byteSourceOf
import java.io.ByteArrayInputStream
import java.nio.file.Files
import java.nio.file.Path
import java.util.Base64
import kotlin.system.exitProcess

/**
 * The Kotlin SDK's wire driver: the program the SDK conformance suite talks
 * to in the Kotlin SDK's place (protocol/conformance/sdk/README.md, The driver
 * protocol). It holds a transport, and reaches it only as an application
 * does, through what the SDK makes public.
 */
public fun main() {
    exporting().use { serve { abandon -> WireDriver(abandon) } }
}

/** The refresher a case's renewals give the client: each time it is asked, the next of them, made the client's token; none once they run out. */
private class Renewals(tokens: List<String>, private val token: MutableStateFlow<String?>) : TokenRefresher {
    private val left = ArrayDeque(tokens)

    override suspend fun refresh(refused: String?): String? {
        val renewed = synchronized(left) { left.removeFirstOrNull() } ?: return null
        token.value = renewed
        return renewed
    }
}

private class Client(val token: MutableStateFlow<String?>, val transport: HttpTransport, val content: HttpContentTransport)

private class WireDriver(private val abandon: (Long) -> Boolean) : Driver {
    override val operations = setOf(
        "open", "close", "set-token", "listen", "subscribe-resource", "release-resource", "emit", "request", "abandon",
        "put", "upload", "upload-unsized", "upload-held", "resize-held", "put-representation", "put-anchored-text", "get", "get-stream",
        "graph", "annotations",
        "put-message", "put-given-text", "conversation", "conversation-run",
        "health", "status", "current-user", "media-url", "protected-resource-metadata", "sync",
    )
    override val inTurn = emptySet<String>()

    private var client: Client? = null
    private val held = mutableMapOf<String, MutableList<ResourceHold>>()
    private var reported: ConnectionState? = null
    private val reporting = CoroutineScope(SupervisorJob() + Dispatchers.Default)
    private val reporters = mutableListOf<Job>()

    /** Where the files an `upload-held` writes are kept, made when the first is written. */
    private val holding by lazy { Files.createTempDirectory("xynolog-wire-driver") }

    /** Each file an `upload-held` wrote, by the name it gave it. */
    private val files = mutableMapOf<String, Path>()

    private fun current(): Client = synchronized(this) { client } ?: throw Misuse("no transport is open")

    /** Report the state the transport is in, unless it is the one last reported. */
    private fun report(state: ConnectionState) {
        synchronized(this) {
            if (reported == state) return
            reported = state
        }
        Say.line(ConformanceDriverLineState(state.value))
    }

    override suspend fun run(id: Long, op: String, args: JsonObject): JsonElement = when (op) {
        "open" -> open(args)
        "close" -> JsonNull.also { current().transport.close() }
        "set-token" -> JsonNull.also { current().token.value = args.text("token") }
        "listen" -> listen(args)
        "subscribe-resource" -> JsonNull.also {
            val text = args.text("resource")
            val hold = current().transport.subscribeToResource(resource(text, "resource"))
            synchronized(held) { held.getOrPut(text) { mutableListOf() } += hold }
        }
        "release-resource" -> JsonNull.also {
            val text = args.text("resource")
            val hold = synchronized(held) { held[text]?.removeLastOrNull() } ?: throw Misuse("nothing holds $text")
            hold.close()
        }
        "emit" -> emit(args)
        "request" -> request(args)
        "abandon" -> JsonNull.also { if (!abandon(args.count("request"))) throw Misuse("no such request is unsettled") }
        "put" -> put(id, args, reporting = false, ::byteSourceOf)
        "upload" -> put(id, args, reporting = true, ::byteSourceOf)
        "upload-unsized" -> put(id, args, reporting = true) { bytes -> ByteSource.Produced({ ByteArrayInputStream(bytes) }, null) }
        "upload-held" -> put(id, args, reporting = true) { bytes -> ByteSource.Held(kept(args.text("file"), bytes)) }
        "resize-held" -> JsonNull.also {
            val name = args.text("file")
            val file = synchronized(files) { files[name] } ?: throw Misuse("no upload-held wrote $name")
            Files.write(file, decoded(args))
        }
        "put-representation" -> answered(current().content.putRepresentation(resource(args.text("resource"), "resource"), further(args)).await())
        "put-anchored-text" -> putAnchoredText(args)
        "get", "get-stream" -> get(args, op == "get-stream")
        "graph" -> answered(current().content.getResourceGraph(resource(args.text("resource"), "resource")))
        "annotations" -> answered(current().content.getAnnotations(resource(args.text("resource"), "resource")))
        "put-message" -> putMessage(args)
        "put-given-text" -> putGivenText(args)
        "conversation" -> answered(current().content.getConversation(conversation(args)))
        "conversation-run" -> answered(current().content.getConversationRun(conversation(args), run(args.text("run"), "run")))
        "media-url" -> answered(current().transport.getMediaUrl(resource(args.text("resource"), "resource"), args.text("checksum")))
        "health" -> answered(current().transport.healthCheck())
        "status" -> answered(current().transport.getStatus())
        "current-user" -> answered(current().transport.getCurrentUser())
        "protected-resource-metadata" -> answered(current().transport.getProtectedResourceMetadata())
        "sync" -> JsonNull.also { synchronized(this) { client }?.let { report(it.transport.state.value) } }
        else -> throw Misuse("$op is not an operation of this driver")
    }

    /** An answer the gateway gave, written back as the JSON it was. */
    private inline fun <reified T> answered(value: T): JsonElement = xynolog.conformance.encode(value)

    private fun resource(text: String, name: String): ResourceId = ResourceId.parse(text) ?: throw Misuse("$name: $text is not a resource's id")

    private fun conversation(args: JsonObject): ConversationId =
        args.text("conversation").let { ConversationId.parse(it) ?: throw Misuse("conversation: $it is not a conversation's id") }

    private fun turn(text: String, name: String): TurnId = TurnId.parse(text) ?: throw Misuse("$name: $text is not a turn's id")

    private fun run(text: String, name: String): RunId = RunId.parse(text) ?: throw Misuse("$name: $text is not a run's id")

    private fun open(args: JsonObject): JsonElement {
        if (synchronized(this) { client } != null) throw Misuse("a transport is already open")
        val timing = Stated.transportTiming(args["timing"] as? JsonObject ?: JsonObject(emptyMap()))
        val token = MutableStateFlow<String?>(args.text("token"))
        val refresher = if ("renewals" in args) Renewals(args.texts("renewals"), token) else null
        val transport = HttpTransport(args.text("baseUrl"), token, args.texts("channels"), timing, refresher)
        // Taken at once, so every failure from the first request on is heard.
        val failures = transport.failures()
        synchronized(this) { client = Client(token, transport, HttpContentTransport(transport)) }
        reporters += reporting.launch { transport.state.collect { report(it) } }
        reporters += reporting.launch { failures.collect { Say.line(ConformanceDriverLineErrorStream(failure(it))) } }
        return JsonNull
    }

    private fun listen(args: JsonObject): JsonElement {
        val channel = args.text("channel")
        val frames = current().transport.frames(channel)
        reporters += reporting.launch {
            frames.collect { carried ->
                val frame = when (carried) {
                    is Frame -> carried
                    // The suite's backend sends only frames BusFrame allows, and its lines have none for a
                    // refusal: a frame the transport refused is its bug, which ends the driver.
                    is Refused -> {
                        System.err.println("the transport refused a frame on $channel: ${carried.refusal.reason.value}, at its `${carried.refusal.member}`")
                        exitProcess(1)
                    }
                }
                Say.line(ConformanceDriverLineFrame(ConformanceDriverLineFrameFrame(channel, frame.payload, frame.correlationId, frame.scope, frame.trace)))
            }
        }
        return JsonNull
    }

    private suspend fun emit(args: JsonObject): JsonElement {
        val scope = args.optionalText("scope")?.let { resource(it, "scope") }
        val subscribers = madeIn(args) { current().transport.emit(args.text("channel"), args.obj("payload"), scope, args.optionalText("correlationId")) }
        return if (subscribers == null) JsonObject(emptyMap()) else JsonObject(mapOf("subscribers" to JsonPrimitive(subscribers)))
    }

    /**
     * `made`, made as code serving something else makes it: given `continuing`, a W3C traceparent, in a span of the
     * driver's own, `caller`, whose parent is that trace context, and given `child` as well, in caller's child, `callee`.
     */
    private suspend fun <T> madeIn(args: JsonObject, made: suspend () -> T): T {
        val child = args.flag("child")
        val traceparent = args.optionalText("continuing")
            ?: if (child) throw Misuse("child is a child of the span continuing opens") else return made()
        return inSpan(TraceCarrier.builder(traceparent).build(), "caller") { caller ->
            if (child) inSpan(caller, "callee") { made() } else made()
        }
    }

    /** `made`, in a span of the driver's own, `name`, a child of the span `parent` states, and current while it is made. */
    private suspend fun <T> inSpan(parent: TraceCarrier, name: String, made: suspend (TraceCarrier) -> T): T {
        val span = continuing(parent) { GlobalOpenTelemetry.getTracer("xynolog-conformance-driver").spanBuilder(name).startSpan() }
        try {
            val stated = mutableMapOf<String, String>()
            W3CTraceContextPropagator.getInstance().inject(Context.root().with(span), stated) { carrier, key, value -> carrier!![key] = value }
            val current = TraceCarrier.builder(stated.getValue("traceparent")).build()
            return withContext(continuing(current)) { made(current) }
        } finally {
            span.end()
        }
    }

    private suspend fun request(args: JsonObject): JsonElement {
        val name = args.text("operation")
        val operation = OPERATIONS[name] ?: throw Misuse("$name is not an operation of the registry")
        val result = request(current().transport, operation, args.obj("payload"), args.count("timeoutMs"))
        val response = result["response"]
        return if (response == null) JsonObject(emptyMap()) else JsonObject(mapOf("response" to response))
    }

    /** The bytes `args` gives, in base64. */
    private fun decoded(args: JsonObject): ByteArray = try {
        Base64.getDecoder().decode(args.text("bytes"))
    } catch (_: IllegalArgumentException) {
        throw Misuse("bytes is not base64")
    }

    /** A file of `bytes` the driver keeps under `name`, in place of one it kept under it before. */
    private fun kept(name: String, bytes: ByteArray): Path {
        val file = holding.resolve(name).normalize()
        if (file.parent != holding) throw Misuse("file: $name names no file of the driver's own")
        Files.write(file, bytes)
        synchronized(files) { files[name] = file }
        return file
    }

    /** A file beside a resource's display, as `stated` has it. */
    private fun further(stated: JsonObject): PutRepresentationRequest {
        val fields = Stated.representation(stated)
        return PutRepresentationRequest(
            file = byteSourceOf(decoded(stated)),
            format = fields.format,
            rel = fields.rel,
            storageUri = fields.storageUri,
            language = fields.language,
            instrument = stated["instrument"]?.let(Stated::instrument),
        )
    }

    /** An upload of `args`' bytes as the anchored text of what a resource shows, or showed. */
    private suspend fun putAnchoredText(args: JsonObject): JsonElement {
        val request = PutAnchoredTextRequest(
            file = byteSourceOf(decoded(args)),
            contentChecksum = args.text("contentChecksum"),
            replaces = args.optionalText("replaces"),
            jobId = args.optionalText("jobId")?.let { JobId.parse(it) ?: throw Misuse("jobId: $it is not a job's id") },
            language = args.optionalText("language"),
            instrument = args["instrument"]?.let(Stated::instrument),
        )
        return answered(current().content.putAnchoredText(resource(args.text("resource"), "resource"), request).await())
    }

    /** An upload of `args`' bytes, as the source `source` makes of them, and of the further files `args` states. */
    private suspend fun put(id: Long, args: JsonObject, reporting: Boolean, source: (ByteArray) -> ByteSource): JsonElement {
        val request = PutBinaryRequest(
            name = args.text("name"),
            file = source(decoded(args)),
            format = args.text("format"),
            storageUri = args.text("storageUri"),
            entityTypes = if ("entityTypes" in args) args.texts("entityTypes") else null,
            language = args.optionalText("language"),
            representations = if ("representations" in args) args.objects("representations").map(::further) else null,
            sourceAnnotationId = args.optionalText("sourceAnnotationId")?.let { AnnotationId.parse(it) ?: throw Misuse("sourceAnnotationId: $it is not an annotation's id") },
            sourceResourceId = args.optionalText("sourceResourceId")?.let { resource(it, "sourceResourceId") },
            generationPrompt = args.optionalText("generationPrompt"),
            originatedFrom = args["originatedFrom"]?.let(Stated::origin),
            instrument = args["instrument"]?.let(Stated::instrument),
            jobId = args.optionalText("jobId")?.let { JobId.parse(it) ?: throw Misuse("jobId: $it is not a job's id") },
            isDraft = if ("isDraft" in args) (args["isDraft"] as? JsonPrimitive)?.booleanOrNull ?: throw Misuse("isDraft must be a boolean") else null,
        )
        val upload = current().content.putBinary(request)
        try {
            if (reporting) {
                upload.progress.collect { progress ->
                    // The driver protocol reports the bytes sent: the upload's start and its end are its answer's.
                    if (progress is UploadProgressProgress) {
                        Say.line(ConformanceDriverLineProgress(ConformanceDriverLineProgressProgress(id, progress.bytesUploaded, progress.totalBytes)))
                    }
                }
            }
            return created(upload)
        } finally {
            // An upload its caller gave up is closed with it.
            upload.close()
        }
    }

    /** What `upload` made, once it is answered. */
    private suspend fun created(upload: Upload<CreateResourceResponse>): JsonElement = JsonObject(mapOf("resourceId" to JsonPrimitive(upload.await().resourceId.value)))

    /** An upload of `args`' bytes as a message, the turn of a conversation they name. */
    private suspend fun putMessage(args: JsonObject): JsonElement {
        val request = PutMessageRequest(
            name = args.text("name"),
            file = byteSourceOf(decoded(args)),
            format = args.text("format"),
            priorTurnId = args.optionalText("priorTurnId")?.let { turn(it, "priorTurnId") },
            runId = args.optionalText("runId")?.let { run(it, "runId") },
            instrument = args["instrument"]?.let(Stated::instrument),
        )
        return current().content.putMessage(conversation(args), turn(args.text("turn"), "turn"), request).use { created(it) }
    }

    /** An upload of `args`' bytes as a text a model is given. */
    private suspend fun putGivenText(args: JsonObject): JsonElement {
        val word = args.text("madeAs")
        val madeAs = GivenTextKind.entries.firstOrNull { it.value == word } ?: throw Misuse("madeAs: $word is no text a model is given")
        return current().content.putGivenText(PutGivenTextRequest(madeAs, byteSourceOf(decoded(args)))).use { created(it) }
    }

    private suspend fun get(args: JsonObject, asStream: Boolean): JsonElement {
        val id = resource(args.text("resource"), "resource")
        val checksum = args.optionalText("checksum")
        val (contentType, bytes) = if (asStream) {
            val stream = current().content.getBinaryStream(id, checksum)
            val read = java.io.ByteArrayOutputStream()
            stream.stream.collect { read.write(it) }
            stream.contentType to read.toByteArray()
        } else {
            val content = current().content.getBinary(id, checksum)
            content.contentType to content.data.value
        }
        return JsonObject(mapOf("contentType" to JsonPrimitive(contentType), "bytes" to JsonPrimitive(Base64.getEncoder().encodeToString(bytes))))
    }

    override fun finish() {
        synchronized(this) { client }?.let {
            it.transport.close()
            it.content.close()
        }
        runBlocking { reporters.toList().joinAll() }
        reporting.cancel()
        synchronized(files) {
            files.values.forEach { Files.deleteIfExists(it) }
            if (files.isNotEmpty()) Files.deleteIfExists(holding)
        }
    }
}

/** A value of the SDK's, written as the JSON the wire carries it as. */
internal inline fun <reified T> encode(value: T): JsonElement {
    val serializer: KSerializer<T> = kotlinx.serialization.serializer()
    return wire.encodeToJsonElement(serializer, value)
}

/**
 * How the driver writes the SDK's values: as the SDK writes them, defaults
 * left out. The driver reaches the SDK only through what it makes public, so
 * this restates the SDK's own configuration; WireTest holds the two equal.
 */
public val wire: kotlinx.serialization.json.Json = kotlinx.serialization.json.Json { encodeDefaults = false }
