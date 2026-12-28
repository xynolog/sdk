package xynolog.http

import kotlinx.coroutines.asCoroutineDispatcher
import kotlinx.coroutines.delay
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.first
import kotlinx.coroutines.launch
import kotlinx.coroutines.runBlocking
import kotlinx.coroutines.withTimeout
import kotlinx.serialization.json.JsonNull
import kotlinx.serialization.json.JsonObject
import kotlinx.serialization.json.JsonPrimitive
import okhttp3.Interceptor
import okhttp3.OkHttpClient
import okhttp3.Protocol
import okhttp3.Response
import okhttp3.ResponseBody.Companion.asResponseBody
import okio.Buffer
import okio.Source
import okio.Timeout
import okio.buffer
import org.junit.jupiter.api.Assertions.assertEquals
import org.junit.jupiter.api.Assertions.assertNotNull
import org.junit.jupiter.api.Assertions.assertNull
import org.junit.jupiter.api.Assertions.assertThrows
import org.junit.jupiter.api.Assertions.assertTrue
import org.junit.jupiter.api.Test
import xynolog.TransportTiming
import xynolog.errors.TransportError
import xynolog.errors.TransportErrorCode
import xynolog.errors.XynologError
import xynolog.identifiers.ResourceId
import xynolog.types.ConnectionState
import xynolog.types.RetryBudget
import java.io.IOException
import java.net.InetAddress
import java.net.ServerSocket
import java.net.Socket
import java.util.concurrent.CopyOnWriteArrayList
import java.util.concurrent.CountDownLatch
import java.util.concurrent.LinkedBlockingQueue
import java.util.concurrent.ThreadPoolExecutor
import java.util.concurrent.TimeUnit
import java.util.concurrent.atomic.AtomicInteger
import kotlin.concurrent.thread

/** A gateway that accepts every connection, reads the request line of each, and never answers. */
private class Silent : AutoCloseable {
    private val server = ServerSocket(0, 50, InetAddress.getLoopbackAddress())
    val origin: String = "http://127.0.0.1:${server.localPort}"
    private val held = CopyOnWriteArrayList<Socket>()

    /** The request line of each connection, in the order they came. */
    val asked = CopyOnWriteArrayList<String>()

    init {
        thread(isDaemon = true) {
            while (!server.isClosed) {
                val socket = try {
                    server.accept()
                } catch (_: IOException) {
                    break
                }
                held += socket
                thread(isDaemon = true) {
                    try {
                        socket.getInputStream().bufferedReader().readLine()?.let { asked += it }
                    } catch (_: IOException) {
                        // Closed with the gateway.
                    }
                }
            }
        }
    }

    override fun close() {
        server.close()
        held.forEach { it.close() }
    }
}

/**
 * A gateway that answers every request with `answer`, written as it is, and
 * says nothing more: each connection is held until the gateway is closed, so
 * what the answer's head says of its body is all the client goes by.
 */
private class Answering(private val answer: String) : AutoCloseable {
    private val server = ServerSocket(0, 50, InetAddress.getLoopbackAddress())
    val origin: String = "http://127.0.0.1:${server.localPort}"
    private val held = CopyOnWriteArrayList<Socket>()

    init {
        thread(isDaemon = true) {
            while (!server.isClosed) {
                val socket = try {
                    server.accept()
                } catch (_: IOException) {
                    break
                }
                held += socket
                thread(isDaemon = true) {
                    try {
                        val reader = socket.getInputStream().bufferedReader()
                        while (reader.readLine()?.isNotEmpty() == true) {
                            // The request's head: what it asks is answered the same way whatever it is.
                        }
                        socket.getOutputStream().apply {
                            write(answer.toByteArray())
                            flush()
                        }
                    } catch (_: IOException) {
                        // Closed with the gateway.
                    }
                }
            }
        }
    }

    override fun close() {
        server.close()
        held.forEach { it.close() }
    }
}

/** A stream that says nothing, and ends once `ended`. */
private class SilentUntil(private val ended: CountDownLatch) : Source {
    override fun read(sink: Buffer, byteCount: Long): Long {
        ended.await()
        return -1
    }

    override fun timeout(): Timeout = Timeout.NONE

    override fun close() {
        // It ends when the test says, whether anybody reads it or not.
    }
}

/** A network of two streams: the first is open at once and ends once `firstEnds`, and the second opens once `secondOpens`. */
private class Handoff {
    val firstEnds = CountDownLatch(1)
    val secondOpens = CountDownLatch(1)
    val secondEnds = CountDownLatch(1)

    /** How many streams have been asked for. */
    val asked = AtomicInteger()

    val http: OkHttpClient = OkHttpClient.Builder().addInterceptor(
        Interceptor { chain ->
            val first = asked.incrementAndGet() == 1
            if (!first) secondOpens.await()
            Response.Builder()
                .request(chain.request())
                .protocol(Protocol.HTTP_1_1)
                .code(200)
                .message("")
                .addHeader("content-type", "text/event-stream")
                .body(SilentUntil(if (first) firstEnds else secondEnds).buffer().asResponseBody())
                .build()
        },
    ).build()
}

/** A refusal with status 503: `body`, after a head that says the body is `length` bytes. */
private fun unavailable(body: String, length: Int): String =
    "HTTP/1.1 503 Service Unavailable\r\nContent-Type: application/json\r\nContent-Length: $length\r\nConnection: close\r\n\r\n$body"

/** A transport's stream: opened once there is a token and something to carry; and the client it makes every request with. */
class HttpTransportTest {
    @Test
    fun aTransportGivenItsCallersClientMakesItsStreamItsEmitsAndItsRequestsWithIt() = runBlocking {
        Realm().use { realm ->
            val http = CallersHttp()
            HttpTransport(realm.origin, MutableStateFlow("token"), listOf("browse:kb-result"), TransportTiming(), http = http.client).use { transport ->
                withTimeout(5_000) {
                    while (realm.of("/bus/subscribe").isEmpty()) delay(5)
                }
                transport.emit("browse:kb-requested", JsonObject(emptyMap()), null, "c-1")
                transport.getProtectedResourceMetadata()
            }
            assertTrue(http.made.containsAll(listOf("/bus/subscribe", "/bus/emit", "/.well-known/oauth-protected-resource")), "${http.made}")
            realm.askedOnlyThrough(http)
        }
    }

    @Test
    fun aTransportThatCarriesNothingOpensNoStreamUntilAScopeGivesItSomething() = runBlocking {
        Realm().use { realm ->
            HttpTransport(realm.origin, MutableStateFlow("token"), emptyList(), TransportTiming(reconnectMs = 10, lazyRemoveMs = 10, lingerMs = 10)).use { transport ->
                // Held only for the gateway's own operations, or to ask who a token is: no request of the bus.
                delay(300)
                assertEquals(emptyList<String>(), realm.of("/bus/subscribe").map { it.path })
                assertEquals(ConnectionState.Initial, transport.state.value)
                transport.subscribeToResource(ResourceId("res-1")).use {
                    withTimeout(5_000) {
                        while (realm.of("/bus/subscribe").isEmpty()) delay(5)
                    }
                }
            }
        }
    }

    // The stream leaves `open` and reaches it again before a reader has run, so the states between are none it can be told.
    @Test
    fun aReaderIsToldOpenAgainWhenADropIsOverBeforeItLooks() = runBlocking {
        val waiting = LinkedBlockingQueue<Runnable>()
        val thread = ThreadPoolExecutor(1, 1, 0, TimeUnit.SECONDS, waiting)
        val context = thread.asCoroutineDispatcher()
        val network = Handoff()
        val told = CopyOnWriteArrayList<ConnectionState>()
        suspend fun once(holds: () -> Boolean) = withTimeout(5_000) { while (!holds()) delay(5) }

        HttpTransport("http://localhost:4000", MutableStateFlow("token"), listOf("beckon:focus"), TransportTiming(), http = network.http, context = context).use { transport ->
            val reading = launch(context) { transport.state.collect { told += it } }
            once { ConnectionState.Open in told }
            transport.subscribeToResource(ResourceId("res-1")).use {
                once { network.asked.get() == 2 }

                // The transport's one thread is held, so it finds the end and the opening both waiting for it.
                val held = CountDownLatch(1)
                val letGo = CountDownLatch(1)
                thread.execute {
                    held.countDown()
                    letGo.await()
                }
                held.await()
                network.firstEnds.countDown()
                once { waiting.size == 1 }
                network.secondOpens.countDown()
                once { waiting.size == 2 }
                letGo.countDown()

                once { told.count { it == ConnectionState.Open } == 2 }
                assertEquals(listOf(ConnectionState.Open, ConnectionState.Open), told.takeLast(2))
            }
            reading.cancel()
        }
        network.secondEnds.countDown()
        thread.shutdown()
    }

    @Test
    fun anAnswerWithAFaultIsRefusedNamingItsFirstFault() {
        val user = mapOf("did" to JsonPrimitive("did:web:example.org:users:alice"), "email" to JsonNull, "name" to JsonNull)
        Realm().use { realm ->
            realm.script("/api/users/me", Said(200, JsonObject(user + ("image" to JsonNull))))
            realm.script("/api/users/me", Said(200, JsonObject(user + ("domain" to JsonPrimitive("example.org")) + ("image" to JsonPrimitive(7)))))
            HttpTransport(realm.origin, MutableStateFlow("token"), emptyList(), TransportTiming()).use { transport ->
                val failures = List(2) { assertThrows(TransportError::class.java) { runBlocking { transport.getCurrentUser() } } }
                assertEquals(
                    listOf(
                        "GET /api/users/me answered what is not its declared body: it has no `domain`",
                        "GET /api/users/me answered what is not its declared body: its `image` is malformed",
                    ),
                    failures.map { it.message },
                )
                assertEquals(listOf(TransportErrorCode.Error to 200, TransportErrorCode.Error to 200), failures.map { it.reason to it.status })
            }
        }
    }

    @Test
    fun anOpenTheGatewayDoesNotAnswerHasFailedAtItsDeadlineAndTheStreamIsOpenedAgain() = runBlocking {
        Silent().use { gateway ->
            HttpTransport(gateway.origin, MutableStateFlow("token"), emptyList(), TransportTiming(reconnectMs = 10, lazyRemoveMs = 10, lingerMs = 10, streamOpenTimeoutMs = 200)).use { transport ->
                transport.subscribeToResource(ResourceId("res-1")).use {
                    withTimeout(5_000) {
                        while (gateway.asked.size < 2) delay(5)
                    }
                    assertEquals(listOf("POST /bus/subscribe HTTP/1.1", "POST /bus/subscribe HTTP/1.1"), gateway.asked.take(2))
                }
            }
        }
    }

    /** What a transport with `timing` reports of the stream's first refused open, through `gateway`. */
    private suspend fun firstRefusal(gateway: String, timing: TransportTiming): XynologError =
        HttpTransport(gateway, MutableStateFlow("token"), emptyList(), timing).use { transport ->
            transport.subscribeToResource(ResourceId("res-1")).use {
                withTimeout(5_000) { transport.failures().use { it.first() } }
            }
        }

    @Test
    fun aRefusedOpenIsReportedInTheGatewaysWords() = runBlocking {
        val words = """{"error":"the gateway is draining"}"""
        Answering(unavailable(words, words.length)).use { gateway ->
            assertEquals("SSE connect failed: 503: the gateway is draining", firstRefusal(gateway.origin, TransportTiming(reconnectMs = 10, lazyRemoveMs = 10, lingerMs = 10)).message)
        }
    }

    @Test
    fun aRefusedOpenWhoseBodySaysNothingIsReportedByItsStatus() = runBlocking {
        Answering(unavailable("", 0)).use { gateway ->
            assertEquals("SSE connect failed: 503", firstRefusal(gateway.origin, TransportTiming(reconnectMs = 10, lazyRemoveMs = 10, lingerMs = 10)).message)
        }
    }

    @Test
    fun aRefusedOpenWhoseBodyNeverEndsIsReportedAtTheRequestDeadlineWithNoWords() = runBlocking {
        Answering(unavailable("""{"error":"ne""", 100)).use { gateway ->
            val refused = firstRefusal(gateway.origin, TransportTiming(reconnectMs = 10, lazyRemoveMs = 10, lingerMs = 10, httpRequestTimeoutMs = 200))
            assertEquals("SSE connect failed: 503", refused.message)
        }
    }

    @Test
    fun aRefusedEmitWhoseBodySaysNothingIsReportedByItsStatus() = runBlocking {
        Answering(unavailable("", 0)).use { gateway ->
            // Carrying nothing, the transport opens no stream: the emit is its only request.
            HttpTransport(gateway.origin, MutableStateFlow("token"), emptyList(), TransportTiming(emitRetry = RetryBudget(attempts = 1, initialDelayMs = 1, maxDelayMs = 1))).use { transport ->
                val refused = try {
                    transport.emit("beckon:focus", JsonObject(emptyMap()), null, null)
                    null
                } catch (error: TransportError) {
                    error
                }
                assertEquals("/bus/emit 503", refused?.message)
            }
        }
    }

    @Test
    fun aRefusedRequestWhoseBodyNeverEndsIsReportedAtTheRequestDeadlineWithNoWords() = runBlocking {
        Answering(unavailable("""{"error":"ne""", 100)).use { gateway ->
            HttpTransport(gateway.origin, MutableStateFlow("token"), emptyList(), TransportTiming(httpRequestTimeoutMs = 200)).use { transport ->
                val refused = withTimeout(5_000) {
                    try {
                        transport.getCurrentUser()
                        null
                    } catch (error: TransportError) {
                        error
                    }
                }
                assertEquals("HTTP 503", refused?.message)
                assertEquals(503, refused?.status)
            }
        }
    }

    /** The read of the gateway's resource metadata, by a transport that holds no token, so opens no stream: the read is its only request. */
    private suspend fun metadataRead(gateway: CountingGateway, http: OkHttpClient): TransportError? =
        HttpTransport(gateway.origin, MutableStateFlow<String?>(null), emptyList(), TransportTiming(), http = http).use { transport ->
            try {
                transport.getProtectedResourceMetadata()
                null
            } catch (error: TransportError) {
                error
            }
        }

    // The caller's client would send a request again on a connection that failed, and the first connection it tries
    // is the one it kept from the request before: no client beneath the transport sends the read again, the caller's
    // neither, so the gateway is sent the transport's two.
    @Test
    fun aReadThatGotNoAnswerReachesTheGatewayTwice() = runBlocking {
        CountingGateway { read -> if (read == 0) ANSWERED else null }.use { gateway ->
            val http = OkHttpClient()
            gateway.warm(http)
            val unanswered = metadataRead(gateway, http)
            assertNotNull(unanswered)
            assertNull(unanswered?.status)
            assertEquals(2, gateway.asked(GET_PROTECTED_RESOURCE_METADATA.path), "${gateway.asked}")
        }
    }

    // A 503 that says to come back at once is sent again by the transport, once, and by no client beneath it.
    @Test
    fun aReadAnsweredWithA503ThatSaysToComeBackAtOnceReachesTheGatewayTwice() = runBlocking {
        CountingGateway { BACK_AT_ONCE }.use { gateway ->
            val refused = metadataRead(gateway, OkHttpClient())
            assertEquals(503, refused?.status)
            assertEquals(0L, refused?.retryAfterMs)
            assertEquals(2, gateway.asked(GET_PROTECTED_RESOURCE_METADATA.path), "${gateway.asked}")
        }
    }
}
