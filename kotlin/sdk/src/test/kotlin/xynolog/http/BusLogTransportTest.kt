package xynolog.http

import com.sun.net.httpserver.HttpServer
import io.opentelemetry.api.trace.propagation.W3CTraceContextPropagator
import io.opentelemetry.context.propagation.ContextPropagators
import io.opentelemetry.sdk.OpenTelemetrySdk
import io.opentelemetry.sdk.trace.SdkTracerProvider
import kotlinx.coroutines.CoroutineStart
import kotlinx.coroutines.async
import kotlinx.coroutines.delay
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.filterIsInstance
import kotlinx.coroutines.flow.first
import kotlinx.coroutines.runBlocking
import kotlinx.coroutines.withTimeout
import kotlinx.serialization.json.Json
import kotlinx.serialization.json.JsonPrimitive
import kotlinx.serialization.json.jsonArray
import kotlinx.serialization.json.jsonObject
import kotlinx.serialization.json.jsonPrimitive
import org.junit.jupiter.api.Assertions.assertEquals
import org.junit.jupiter.api.Assertions.assertTrue
import org.junit.jupiter.api.Test
import xynolog.Spec
import xynolog.TransportTiming
import xynolog.bus.BusOp
import xynolog.bus.BusPart
import xynolog.channels.Channels
import xynolog.identifiers.ResourceId
import xynolog.services.ServiceEnvironmentVariable
import xynolog.transport.Frame
import xynolog.types.BusEventMessageEvent
import xynolog.types.ConnectionState
import xynolog.types.PutBinaryRequest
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

/** What [TracedUpload] says on its standard output before the traceparent its upload carried. */
private const val SENT_WITH = "sent with "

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

    /** Sends a frame on `channel` of the resource, saying `said`, as event `id`, on `stream` alone. */
    fun send(stream: Socket, id: String, said: String) {
        val data = """{"channel":"$CHANNEL","payload":{"annotationId":"$said"},"scope":"$RESOURCE"}"""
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
                        gateway.send(gateway.streams[1], "e-handed-off", "handed-off")
                        handedOff.await()
                        gateway.send(gateway.streams[0], "e-lingering", "lingering")
                        delivered.await()
                    }
                }
            }
        }
    }
}

/**
 * Uploads sixteen bytes to a gateway in this process, which answers that the resource is made, with
 * OpenTelemetry installed as an application installs it, so that the upload is sent in its span's
 * trace. Says on its standard output the traceparent the upload carried.
 */
internal object TracedUpload {
    @JvmStatic
    fun main(args: Array<String>): Unit = runBlocking {
        OpenTelemetrySdk.builder()
            .setTracerProvider(SdkTracerProvider.builder().build())
            .setPropagators(ContextPropagators.create(W3CTraceContextPropagator.getInstance()))
            .buildAndRegisterGlobal()
        val sentWith = CopyOnWriteArrayList<String>()
        val gateway = HttpServer.create(InetSocketAddress(InetAddress.getLoopbackAddress(), 0), 0)
        gateway.createContext("/") { exchange ->
            exchange.requestHeaders.getFirst("traceparent")?.let { sentWith += it }
            exchange.requestBody.readAllBytes()
            val created = """{"resourceId":"res-2"}""".toByteArray()
            exchange.responseHeaders.add("Content-Type", "application/json")
            exchange.sendResponseHeaders(202, created.size.toLong())
            exchange.responseBody.use { it.write(created) }
        }
        gateway.start()
        try {
            HttpTransport("http://127.0.0.1:${gateway.address.port}", MutableStateFlow<String?>("a-token"), emptyList(), TransportTiming()).use { transport ->
                HttpContentTransport(transport).use { content ->
                    val upload = PutBinaryRequest(name = "A name", file = byteSourceOf("sixteen bytes!!!".toByteArray()), format = "text/plain", storageUri = "file://uploads/a-name.txt")
                    withTimeout(20_000) { content.putBinary(upload).use { it.await() } }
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
    private val bus = Spec.read("service-telemetry/log-lines.json").jsonObject.getValue("bus").jsonObject

    /** The table's head, with `op`'s text and `channel` in it. */
    private fun head(op: BusOp, channel: String): String = bus.getValue("line").jsonPrimitive.content.replace("{op}", op.text).replace("{channel}", channel)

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
        assertTrue(bus.getValue("ops").jsonArray.any { it.jsonPrimitive.content == BusOp.Linger.text })
        val (_, lines) = logged(RetiredDelivery)
        val lingered = "${head(BusOp.Linger, CHANNEL)} ${bus.getValue("lingerNote").jsonPrimitive.content}"
        val received = lines.indexOfFirst { it.startsWith("${head(BusOp.Recv, CHANNEL)} ") && "\"lingering\"" in it }
        assertTrue(received >= 0, "no RECV line of the lingering frame: $lines")
        assertEquals(lingered, lines.getOrNull(received + 1), "$lines")
        assertEquals(1, lines.count { it == lingered }, "$lines")
        val handedOff = lines.indexOfFirst { it.startsWith("${head(BusOp.Recv, CHANNEL)} ") && "\"handed-off\"" in it }
        assertTrue(handedOff >= 0, "no RECV line of the frame the new stream delivered: $lines")
        assertTrue(lines.getOrNull(handedOff + 1) != lingered, "a frame the new stream delivered was said to linger: $lines")
    }

    @Test
    fun anUploadIsWrittenOnceInTheTraceItIsSentIn() {
        val (said, lines) = logged(TracedUpload)
        val sentWith = said.filter { it.startsWith(SENT_WITH) }.map { it.removePrefix(SENT_WITH) }
        assertEquals(1, sentWith.size, "the upload was sent with $said")
        // A traceparent's second field is the trace's id.
        val traceId = sentWith.single().split('-')[1]
        val placeholder = "{${BusPart.TraceId.text}}"
        val traced = bus.getValue("parts").jsonArray.map { it.jsonObject }.single { placeholder in it.getValue("text").jsonPrimitive.content }
        val shownOfIt = traced["characters"]?.jsonPrimitive?.content?.toInt()?.let { traceId.take(it) } ?: traceId
        val tag = "${head(BusOp.Put, "content")}${traced.getValue("text").jsonPrimitive.content.replace(placeholder, shownOfIt)} "
        val put = lines.filter { it.startsWith(head(BusOp.Put, "content")) }
        assertEquals(1, put.size, "$lines")
        assertTrue(put.single().startsWith(tag), "${put.single()} does not begin $tag")
        assertEquals(
            Json.parseToJsonElement("""{"name":"A name","format":"text/plain","storageUri":"file://uploads/a-name.txt","sizeBytes":16}"""),
            Json.parseToJsonElement(put.single().removePrefix(tag)),
        )
    }
}
