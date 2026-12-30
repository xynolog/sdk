package xynolog.http

import com.sun.net.httpserver.HttpServer
import io.opentelemetry.api.trace.propagation.W3CTraceContextPropagator
import io.opentelemetry.context.propagation.ContextPropagators
import io.opentelemetry.sdk.OpenTelemetrySdk
import io.opentelemetry.sdk.common.CompletableResultCode
import io.opentelemetry.sdk.trace.SdkTracerProvider
import io.opentelemetry.sdk.trace.data.SpanData
import io.opentelemetry.sdk.trace.export.SimpleSpanProcessor
import io.opentelemetry.sdk.trace.export.SpanExporter
import kotlinx.coroutines.CoroutineStart
import kotlinx.coroutines.async
import kotlinx.coroutines.delay
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.filterIsInstance
import kotlinx.coroutines.flow.first
import kotlinx.coroutines.flow.take
import kotlinx.coroutines.flow.toList
import kotlinx.coroutines.runBlocking
import kotlinx.coroutines.withTimeout
import kotlinx.serialization.json.Json
import kotlinx.serialization.json.JsonObject
import kotlinx.serialization.json.JsonPrimitive
import org.junit.jupiter.api.Assertions.assertEquals
import org.junit.jupiter.api.Assertions.assertTrue
import org.junit.jupiter.api.Test
import xynolog.PROTOCOL
import xynolog.TransportTiming
import xynolog.bus.BusPart
import xynolog.bus.UNDECODED
import xynolog.bus.said
import xynolog.channels.Channels
import xynolog.identifiers.ConversationId
import xynolog.identifiers.ResourceId
import xynolog.identifiers.RunId
import xynolog.identifiers.TurnId
import xynolog.protocoldata.ProtocolData
import xynolog.services.ServiceEnvironmentVariable
import xynolog.transport.Frame
import xynolog.types.AddedRepresentationRole
import xynolog.types.BusEventMessageEvent
import xynolog.types.ByteSource
import xynolog.types.ConnectionState
import xynolog.types.GivenTextKind
import xynolog.types.PutAnchoredTextRequest
import xynolog.types.PutBinaryRequest
import xynolog.types.PutGivenTextRequest
import xynolog.types.PutMessageRequest
import xynolog.types.PutRepresentationRequest
import xynolog.types.ServiceTelemetryLogLinesBusOpsItem
import xynolog.types.byteSourceOf
import java.io.IOException
import java.net.InetAddress
import java.net.InetSocketAddress
import java.net.ServerSocket
import java.net.Socket
import java.nio.file.Path
import java.util.concurrent.CopyOnWriteArrayList
import java.util.concurrent.TimeUnit
import kotlin.concurrent.thread

private val CHANNEL = Channels.BECKON_FOCUS.name
private const val RESOURCE = "res-1"

/** What [TracedSending] says on its standard output before the path and the traceparent of what it sent. */
private const val SENT_WITH = "sent "

/** Where [TracedSending] adds a file to its resource, and where it reads that file. */
private val ADDED_TO = UPLOAD_REPRESENTATION.path.replace("{id}", RESOURCE)
private val READ_FROM = GET_RESOURCE_REPRESENTATION.path.replace("{id}", RESOURCE)

/** The resource [TracedSending] adds an anchored text to, and reads it of. */
private const val PAPER = "res-9"
private val TEXT_READ_FROM = GET_RESOURCE_REPRESENTATION.path.replace("{id}", PAPER)
private val TEXT_ADDED_TO = UPLOAD_REPRESENTATION.path.replace("{id}", PAPER)

/** The turn [TracedSending] puts a message to, and where it reads the turn's conversation and a run over it. */
private const val CONVERSATION = "c-1"
private const val TURN = "t-1"
private const val RUN = "run-1"
private val PUT_TO = UPLOAD_MESSAGE.path.replace("{conversationId}", CONVERSATION).replace("{turnId}", TURN)
private val CONVERSATION_FROM = GET_CONVERSATION.path.replace("{conversationId}", CONVERSATION)
private val RUN_FROM = GET_CONVERSATION_RUN.path.replace("{conversationId}", CONVERSATION).replace("{runId}", RUN)

/** The channel [TracedSending] emits on. */
private val HOVERED = Channels.BECKON_HOVER.name

/**
 * A gateway that answers each subscribe with an event stream it holds open, and each other
 * request with a 404. A test writes to a stream it holds.
 */
private class HoldingGateway : AutoCloseable {
    private val server = ServerSocket(0, 50, InetAddress.getLoopbackAddress())
    val origin: String = "http://127.0.0.1:${server.localPort}"

    /** The streams it holds open, in the order they were asked for. */
    val streams = CopyOnWriteArrayList<Socket>()

    init {
        thread(isDaemon = true) {
            while (!server.isClosed) {
                val socket = try {
                    server.accept()
                } catch (_: IOException) {
                    break
                }
                thread(isDaemon = true) { answer(socket) }
            }
        }
    }

    private fun answer(socket: Socket) {
        try {
            val reader = socket.getInputStream().bufferedReader()
            val asked = reader.readLine() ?: return
            while (reader.readLine()?.isNotEmpty() == true) {
                // The rest of the request's head: a stream is answered whatever it says.
            }
            val out = socket.getOutputStream()
            if (asked.split(" ").getOrNull(1) == "/bus/subscribe") {
                out.write("HTTP/1.1 200 OK\r\nContent-Type: text/event-stream\r\nCache-Control: no-cache\r\n\r\n".toByteArray())
                out.flush()
                streams += socket
            } else {
                out.write("HTTP/1.1 404 Not Found\r\nContent-Length: 0\r\nConnection: close\r\n\r\n".toByteArray())
                out.flush()
                socket.close()
            }
        } catch (_: IOException) {
            // Closed with the gateway.
        }
    }

    /** Sends a frame on `channel` of the resource, carrying `payload` as it is written, as event `id`, on `stream` alone. */
    fun send(stream: Socket, id: String, payload: String) {
        val data = """{"channel":"$CHANNEL","payload":$payload,"scope":"$RESOURCE"}"""
        stream.getOutputStream().apply {
            write("event: ${BusEventMessageEvent.BusEvent.value}\nid: $id\ndata: $data\n\n".toByteArray())
            flush()
        }
    }

    override fun close() {
        server.close()
        streams.forEach { it.close() }
    }
}

/**
 * Opens a transport's stream to a gateway in this process, and hands it off to a second stream by
 * holding a resource. A frame the second stream delivers shows the handoff is done, so the first
 * is retired and read for `lingerMs`; the gateway then sends a frame on the first alone. Exits once
 * the transport has delivered both.
 */
internal object RetiredDelivery {
    @JvmStatic
    fun main(args: Array<String>): Unit = runBlocking {
        HoldingGateway().use { gateway ->
            HttpTransport(gateway.origin, MutableStateFlow<String?>("a-token"), listOf(CHANNEL), TransportTiming(lingerMs = 60_000)).use { transport ->
                withTimeout(20_000) {
                    val delivered = async(start = CoroutineStart.UNDISPATCHED) {
                        transport.frames(CHANNEL).filterIsInstance<Frame>().first { it.payload["annotationId"] == JsonPrimitive("lingering") }
                    }
                    val handedOff = async(start = CoroutineStart.UNDISPATCHED) {
                        transport.frames(CHANNEL).filterIsInstance<Frame>().first { it.payload["annotationId"] == JsonPrimitive("handed-off") }
                    }
                    while (transport.state.value != ConnectionState.Open) delay(5)
                    transport.subscribeToResource(ResourceId(RESOURCE)).use {
                        while (gateway.streams.size < 2) delay(5)
                        gateway.send(gateway.streams[1], "e-handed-off", """{"annotationId":"handed-off"}""")
                        handedOff.await()
                        gateway.send(gateway.streams[0], "e-lingering", """{"annotationId":"lingering"}""")
                        delivered.await()
                    }
                }
            }
        }
    }
}

/** The bare words [BareWordDelivery]'s gateway sends a frame's payload holding, each a line that is no JSON. */
private val BARE_WORDS = listOf("NaN", "Infinity", "-Infinity", "foo")

/** What [BareWordDelivery] says on its standard output before each failure it heard. */
private const val FAILED = "failed "

/** What [BareWordDelivery] says on its standard output before the payload of the first frame it was delivered. */
private const val DELIVERED = "delivered "

/** What [BareWordDelivery] says on its standard output before its transport's state once it was delivered it. */
private const val STATE = "state "

/**
 * Opens a transport's stream to a gateway in this process, which sends, for each of [BARE_WORDS], a frame whose
 * payload holds it, and then a frame that is JSON. Says on its standard output each failure the transport reported of
 * the first, the payload of the first frame it delivered, and its state then.
 */
internal object BareWordDelivery {
    @JvmStatic
    fun main(args: Array<String>): Unit = runBlocking {
        HoldingGateway().use { gateway ->
            HttpTransport(gateway.origin, MutableStateFlow<String?>("a-token"), listOf(CHANNEL), TransportTiming()).use { transport ->
                withTimeout(20_000) {
                    val delivered = async(start = CoroutineStart.UNDISPATCHED) { transport.frames(CHANNEL).filterIsInstance<Frame>().first() }
                    val failed = async(start = CoroutineStart.UNDISPATCHED) { transport.failures().take(BARE_WORDS.size).toList() }
                    while (gateway.streams.isEmpty()) delay(5)
                    BARE_WORDS.forEachIndexed { at, word -> gateway.send(gateway.streams[0], "e-$at", """{"annotationId":"a-1","at":$word}""") }
                    gateway.send(gateway.streams[0], "e-after", """{"annotationId":"after"}""")
                    failed.await().forEach { println("$FAILED${it.message}") }
                    println("$DELIVERED${delivered.await().payload.getValue("annotationId")}")
                    println("$STATE${transport.state.value}")
                }
            }
        }
    }
}

/** An exporter that keeps none of the spans it is given. */
private object Dropped : SpanExporter {
    override fun export(spans: Collection<SpanData>): CompletableResultCode = CompletableResultCode.ofSuccess()

    override fun flush(): CompletableResultCode = CompletableResultCode.ofSuccess()

    override fun shutdown(): CompletableResultCode = CompletableResultCode.ofSuccess()
}

/**
 * Emits a frame, uploads a resource of sixteen bytes with a further file of seven, uploads that file
 * alone, and again from a source that states no length, and reads the resource's bytes by a checksum
 * and by none. Puts a message to a turn and uploads a text a model is given, each again from a source
 * that states no length, and reads the conversation and a run over it. All of it is of a gateway in
 * this process, which accepts each, with OpenTelemetry installed as an application installs it, so
 * that each that has a span is sent in its trace. Says on its standard output, for each, in the order
 * they were sent, the path it was sent to and the traceparent it carried.
 */
internal object TracedSending {
    @JvmStatic
    fun main(args: Array<String>): Unit = runBlocking {
        OpenTelemetrySdk.builder()
            // A provider with no processor records nothing, and its spans carry no trace.
            .setTracerProvider(SdkTracerProvider.builder().addSpanProcessor(SimpleSpanProcessor.create(Dropped)).build())
            .setPropagators(ContextPropagators.create(W3CTraceContextPropagator.getInstance()))
            .buildAndRegisterGlobal()
        val sentWith = CopyOnWriteArrayList<String>()
        val gateway = HttpServer.create(InetSocketAddress(InetAddress.getLoopbackAddress(), 0), 0)
        val answers = listOf(
            EMIT_ON_BUS.path to "{}",
            UPLOAD_RESOURCE.path to """{"resourceId":"res-2"}""",
            ADDED_TO to """{"representation":{"mediaType":"application/vnd.apple.drawing","checksum":"9f86d081884c7d659a2feaa0c55ad015a3bf4f1b2b0b822cd15d6c15b0f00a08"}}""",
            TEXT_ADDED_TO to """{"representation":{"mediaType":"application/vnd.xynolog.anchored-text+json","checksum":"9f86d081884c7d659a2feaa0c55ad015a3bf4f1b2b0b822cd15d6c15b0f00a08"}}""",
            READ_FROM to "strokes",
            TEXT_READ_FROM to """{"declined":"encrypted"}""",
            PUT_TO to """{"resourceId":"res-3"}""",
            UPLOAD_GIVEN_TEXT.path to """{"resourceId":"res-4"}""",
            CONVERSATION_FROM to """{"conversationId":"c-1","title":"A name","turns":[{"turnId":"t-1","message":{"resourceId":"res-1","contentChecksum":"9f86d081"},""" +
                """"by":{"@type":"Person","@id":"did:web:example.org:users:alice"},"added":"2026-10-06T00:00:00.000Z"}],"runs":[]}""",
            RUN_FROM to """{"conversationId":"c-1","run":{"runId":"run-1","answersTurnId":"t-1","given":[],"shownFromTurnId":"t-1",""" +
                """"by":{"@type":"Person","@id":"did:web:example.org:users:alice"},"started":"2026-10-06T00:00:00.000Z","state":"open"},"steps":[]}""",
        )
        for ((path, answer) in answers) {
            gateway.createContext(path) { exchange ->
                sentWith += "$path ${exchange.requestHeaders.getFirst("traceparent")}"
                exchange.requestBody.readAllBytes()
                val answered = answer.toByteArray()
                exchange.responseHeaders.add("Content-Type", "application/json")
                exchange.sendResponseHeaders(202, answered.size.toLong())
                exchange.responseBody.use { it.write(answered) }
            }
        }
        gateway.start()
        try {
            HttpTransport("http://127.0.0.1:${gateway.address.port}", MutableStateFlow<String?>("a-token"), emptyList(), TransportTiming()).use { transport ->
                HttpContentTransport(transport).use { content ->
                    val drawing = PutRepresentationRequest(
                        file = byteSourceOf("strokes".toByteArray()),
                        format = "application/vnd.apple.drawing",
                        rel = AddedRepresentationRole.Source,
                        storageUri = "file://uploads/a-name.drawing",
                    )
                    val upload = PutBinaryRequest(
                        name = "A name",
                        file = byteSourceOf("sixteen bytes!!!".toByteArray()),
                        format = "text/plain",
                        storageUri = "file://uploads/a-name.txt",
                        representations = listOf(drawing),
                    )
                    withTimeout(20_000) {
                        transport.emit(HOVERED, JsonObject(mapOf("annotationId" to JsonPrimitive("a-1"))))
                        content.putBinary(upload).use { it.await() }
                        content.putRepresentation(ResourceId(RESOURCE), drawing).use { it.await() }
                        content.putRepresentation(ResourceId(RESOURCE), drawing.copy(file = ByteSource.Produced({ "strokes".byteInputStream() }, null))).use { it.await() }
                        val text = PutAnchoredTextRequest(file = byteSourceOf("""{"declined":"encrypted"}""".toByteArray()), contentChecksum = "a-checksum", language = "en")
                        content.putAnchoredText(ResourceId(PAPER), text).use { it.await() }
                        content.getAnchoredText(ResourceId(PAPER))
                        content.getBinary(ResourceId(RESOURCE), "9f86d081")
                        content.getBinary(ResourceId(RESOURCE))
                        val conversation = ConversationId(CONVERSATION)
                        val sized = byteSourceOf("the words".toByteArray())
                        val unsized = ByteSource.Produced({ "the words".byteInputStream() }, null)
                        for (file in listOf(sized, unsized)) {
                            content.putMessage(conversation, TurnId(TURN), PutMessageRequest(name = "A name", file = file, format = "text/markdown")).use { it.await() }
                            content.putGivenText(PutGivenTextRequest(GivenTextKind.ToolDefinitions, file)).use { it.await() }
                        }
                        content.getConversation(conversation)
                        content.getConversationRun(conversation, RunId(RUN))
                    }
                }
            }
        } finally {
            gateway.stop(0)
        }
        sentWith.forEach { println("$SENT_WITH$it") }
    }
}

/** A transport's lines, as the bus log writes them. */
class BusLogTransportTest {
    private val bus = ProtocolData.serviceTelemetryLogLines(PROTOCOL).bus

    /** The table's head, with `op`'s text and `channel` in it. */
    private fun head(op: ServiceTelemetryLogLinesBusOpsItem, channel: String): String = bus.line.replace("{op}", op.value).replace("{channel}", channel)

    /**
     * What `main` says on its standard output, and then on its standard error, run in a process of its own that sets
     * the bus log's variable: the bus log reads it once, when it first would write.
     */
    private fun logged(main: Any): Pair<List<String>, List<String>> {
        val java = Path.of(System.getProperty("java.home"), "bin", "java").toString()
        val run = ProcessBuilder(java, "--enable-native-access=ALL-UNNAMED", "-cp", System.getProperty("java.class.path"), main::class.java.name)
        run.environment()[ServiceEnvironmentVariable.XYNOLOG_BUS_LOG] = "1"
        val process = run.start()
        val written = CopyOnWriteArrayList<String>()
        val reading = thread { process.errorStream.bufferedReader().forEachLine { written += it } }
        val said = process.inputStream.bufferedReader().readLines()
        assertTrue(process.waitFor(30, TimeUnit.SECONDS), "the transport's process did not end: $written")
        reading.join()
        assertEquals(0, process.exitValue(), "the transport's process failed: $written")
        return said to written.toList()
    }

    @Test
    fun aFrameARetiredConnectionDeliversIsWrittenAsReceivedThenAsLingering() {
        assertTrue(ServiceTelemetryLogLinesBusOpsItem.LINGER in bus.ops)
        val (_, lines) = logged(RetiredDelivery)
        val lingered = "${head(ServiceTelemetryLogLinesBusOpsItem.LINGER, CHANNEL)} ${bus.lingerNote}"
        val received = lines.indexOfFirst { it.startsWith("${head(ServiceTelemetryLogLinesBusOpsItem.RECV, CHANNEL)} ") && "\"lingering\"" in it }
        assertTrue(received >= 0, "no RECV line of the lingering frame: $lines")
        assertEquals(lingered, lines.getOrNull(received + 1), "$lines")
        assertEquals(1, lines.count { it == lingered }, "$lines")
        val handedOff = lines.indexOfFirst { it.startsWith("${head(ServiceTelemetryLogLinesBusOpsItem.RECV, CHANNEL)} ") && "\"handed-off\"" in it }
        assertTrue(handedOff >= 0, "no RECV line of the frame the new stream delivered: $lines")
        assertTrue(lines.getOrNull(handedOff + 1) != lingered, "a frame the new stream delivered was said to linger: $lines")
    }

    @Test
    fun aLineHoldingABareWordIsNoFrameAndTheStreamGoesOnWithNothingWrittenOfIt() {
        val (said, lines) = logged(BareWordDelivery)
        assertEquals(
            BARE_WORDS.map { "${FAILED}the stream carried what is not a frame: ${UNDECODED.said()}" } + "$DELIVERED\"after\"" + "$STATE${ConnectionState.Open}",
            said,
            "$lines",
        )
        val received = lines.filter { it.startsWith("${head(ServiceTelemetryLogLinesBusOpsItem.RECV, CHANNEL)} ") }
        assertEquals(1, received.size, "$lines")
        assertTrue(received.single().endsWith("""{"annotationId":"after"}"""), "$received")
    }

    @Test
    fun whatIsSentIsWrittenOnceInTheTraceItIsSentWithAndUntracedWhereItHasNoSpan() {
        val (said, lines) = logged(TracedSending)
        val sentWith = said.filter { it.startsWith(SENT_WITH) }.map { it.removePrefix(SENT_WITH).split(' ', limit = 2) }
        val placeholder = "{${BusPart.TraceId.text}}"
        val traced = bus.parts.single { placeholder in it.text }

        /** The payload of a line that begins `tag`, its members in the order they are written. */
        fun payloadOf(line: String, tag: String): String = Json.parseToJsonElement(line.removePrefix(tag)).toString()

        /** The payload, its members in the order they are written, of the one line of `op` on `channel` written in the trace of each traceparent sent to `path`, in the order they were sent. */
        fun written(op: ServiceTelemetryLogLinesBusOpsItem, channel: String, path: String): List<String> = sentWith.filter { it[0] == path }.map { (_, traceparent) ->
            // A traceparent's second field is the trace's id.
            val traceId = checkNotNull(traceparent.split('-').getOrNull(1)) { "$path was sent with no traceparent: $said, $lines" }
            val shownOfIt = traced.characters?.let { traceId.take(it.toInt()) } ?: traceId
            val tag = "${head(op, channel)}${traced.text.replace(placeholder, shownOfIt)} "
            val of = lines.filter { it.startsWith(tag) }
            assertEquals(1, of.size, "how many lines begin $tag: $lines")
            payloadOf(of.single(), tag)
        }

        assertEquals(sentWith.size, lines.size, "$lines")
        assertEquals(listOf("""{"annotationId":"a-1"}"""), written(ServiceTelemetryLogLinesBusOpsItem.EMIT, HOVERED, EMIT_ON_BUS.path))
        assertEquals(
            listOf("""{"name":"A name","format":"text/plain","storageUri":"file://uploads/a-name.txt","sizeBytes":23}"""),
            written(ServiceTelemetryLogLinesBusOpsItem.PUT, "content", UPLOAD_RESOURCE.path),
        )
        assertEquals(
            listOf(
                """{"resourceId":"res-1","format":"application/vnd.apple.drawing","rel":"source","storageUri":"file://uploads/a-name.drawing","sizeBytes":7}""",
                """{"resourceId":"res-1","format":"application/vnd.apple.drawing","rel":"source","storageUri":"file://uploads/a-name.drawing"}""",
            ),
            written(ServiceTelemetryLogLinesBusOpsItem.PUT, "content", ADDED_TO),
        )
        assertEquals(
            listOf("""{"resourceId":"res-9","format":"application/vnd.xynolog.anchored-text+json","rel":"anchored-text","contentChecksum":"a-checksum","sizeBytes":24}"""),
            written(ServiceTelemetryLogLinesBusOpsItem.PUT, "content", TEXT_ADDED_TO),
        )
        assertEquals(
            listOf("""{"resourceId":"res-9","accept":"application/vnd.xynolog.anchored-text+json"}"""),
            written(ServiceTelemetryLogLinesBusOpsItem.GET, "content", TEXT_READ_FROM),
        )
        assertEquals(
            listOf("""{"resourceId":"res-1","checksum":"9f86d081"}""", """{"resourceId":"res-1"}"""),
            written(ServiceTelemetryLogLinesBusOpsItem.GET, "content", READ_FROM),
        )
        assertEquals(
            listOf(
                """{"conversationId":"c-1","turnId":"t-1","name":"A name","format":"text/markdown","sizeBytes":9}""",
                """{"conversationId":"c-1","turnId":"t-1","name":"A name","format":"text/markdown"}""",
            ),
            written(ServiceTelemetryLogLinesBusOpsItem.PUT, "content", PUT_TO),
        )
        assertEquals(
            listOf("""{"madeAs":"tool-definitions","format":"application/json","sizeBytes":9}""", """{"madeAs":"tool-definitions","format":"application/json"}"""),
            written(ServiceTelemetryLogLinesBusOpsItem.PUT, "content", UPLOAD_GIVEN_TEXT.path),
        )
        // The reads of a conversation have no span: each was sent with no traceparent, and its line names no trace.
        assertEquals(listOf(listOf(CONVERSATION_FROM, "null"), listOf(RUN_FROM, "null")), sentWith.filter { it[0] == CONVERSATION_FROM || it[0] == RUN_FROM })
        val untraced = "${head(ServiceTelemetryLogLinesBusOpsItem.GET, "content")} "
        assertEquals(
            listOf("""{"conversationId":"c-1"}""", """{"conversationId":"c-1","runId":"run-1"}"""),
            lines.filter { it.startsWith("$untraced{") }.map { payloadOf(it, untraced) },
        )
    }
}
