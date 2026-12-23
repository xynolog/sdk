package xynolog.http

import com.sun.net.httpserver.HttpExchange
import com.sun.net.httpserver.HttpServer
import kotlinx.coroutines.CancellationException
import kotlinx.coroutines.delay
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.toList
import kotlinx.coroutines.runBlocking
import kotlinx.coroutines.withTimeout
import org.junit.jupiter.api.Assertions.assertArrayEquals
import org.junit.jupiter.api.Assertions.assertEquals
import org.junit.jupiter.api.Assertions.assertNotNull
import org.junit.jupiter.api.Assertions.assertNull
import org.junit.jupiter.api.Assertions.assertThrows
import org.junit.jupiter.api.Assertions.assertTrue
import org.junit.jupiter.api.Test
import org.junit.jupiter.api.io.TempDir
import xynolog.Failing
import xynolog.Timings
import xynolog.TransportTiming
import xynolog.errors.TransportError
import xynolog.errors.TransportErrorCode
import xynolog.errors.XynologError
import xynolog.identifiers.AnnotationId
import xynolog.identifiers.JobId
import xynolog.identifiers.ResourceId
import xynolog.types.AgentSoftware
import xynolog.types.ByteSource
import xynolog.types.CreateResourceResponse
import xynolog.types.OriginLearned
import xynolog.types.PutBinaryRequest
import xynolog.types.ResourceOrigin
import xynolog.types.UploadProgress
import xynolog.types.UploadProgressFinished
import xynolog.types.UploadProgressProgress
import xynolog.types.UploadProgressStarted
import xynolog.types.byteSourceOf
import java.io.BufferedInputStream
import java.io.ByteArrayInputStream
import java.io.FilterInputStream
import java.io.IOException
import java.io.InputStream
import java.net.InetAddress
import java.net.InetSocketAddress
import java.net.ServerSocket
import java.net.Socket
import java.nio.file.Files
import java.nio.file.NoSuchFileException
import java.nio.file.Path
import java.nio.file.StandardOpenOption
import java.util.concurrent.ConcurrentLinkedDeque
import java.util.concurrent.CopyOnWriteArrayList
import java.util.concurrent.CountDownLatch
import java.util.concurrent.Executors
import java.util.concurrent.TimeUnit
import java.util.concurrent.atomic.AtomicInteger
import java.util.concurrent.atomic.AtomicLong

/** What the gateway does with one attempt at an upload, once it has read it whole. */
private sealed interface UploadReply

/** It answers `status`, with `body`. */
private class Answered(val status: Int, val body: String) : UploadReply

/** It closes the connection and answers nothing. */
private data object Unanswered : UploadReply

/** It answers nothing, and holds the connection until the gateway closes. */
private data object Holding : UploadReply

/** It reads none of the attempt's body, answers nothing, and holds the connection until the gateway closes. */
private data object Stalled : UploadReply

/** It does `change` as the attempt arrives, before it reads any of its body, reads what it can of it, and answers nothing. */
private class Changing(val change: () -> Unit) : UploadReply

/** It reads the attempt whole, does `change`, then closes the connection and answers nothing. */
private class ChangedUnanswered(val change: () -> Unit) : UploadReply

/** One attempt at `POST /resources` as the gateway read it: the key it carried, the length it stated, and its bytes. */
private class UploadAttempt(val key: String?, val length: String?, val body: ByteArray) {
    /** Whether `bytes` came in it whole. */
    fun carries(bytes: ByteArray): Boolean = String(body, Charsets.ISO_8859_1).contains(String(bytes, Charsets.ISO_8859_1))

    /** The form's fields but the file, each one's text by its name. */
    fun fields(): Map<String, String> =
        Regex("""name="([^"]+)"\r\n\r\n(.*?)\r\n--""", RegexOption.DOT_MATCHES_ALL).findAll(String(body, Charsets.UTF_8)).associate { it.groupValues[1] to it.groupValues[2] }
}

/** A gateway that takes uploads: it reads each attempt whole, keeps it, and replies as the test scripted, in order. */
private class UploadGateway(vararg replies: UploadReply) : AutoCloseable {
    private val script = ConcurrentLinkedDeque(replies.toList())
    private val handling = Executors.newCachedThreadPool()
    private val server = HttpServer.create(InetSocketAddress(InetAddress.getLoopbackAddress(), 0), 0)
    private val closing = CountDownLatch(1)
    val origin: String = "http://127.0.0.1:${server.address.port}"
    val attempts = CopyOnWriteArrayList<UploadAttempt>()

    init {
        server.createContext("/resources") { exchange ->
            val reply = checkNotNull(script.pollFirst()) { "attempt ${attempts.size + 1} at the upload was not scripted" }
            val body = when (reply) {
                Stalled -> ByteArray(0)
                is Changing -> {
                    reply.change()
                    try {
                        exchange.requestBody.readAllBytes()
                    } catch (_: IOException) {
                        ByteArray(0)
                    }
                }
                else -> exchange.requestBody.readAllBytes()
            }
            attempts += UploadAttempt(exchange.requestHeaders.getFirst("Idempotency-Key"), exchange.requestHeaders.getFirst("Content-Length"), body)
            when (reply) {
                is Answered -> answer(exchange, reply)
                // Closed before any response was begun, the exchange closes its connection.
                Unanswered -> exchange.close()
                is ChangedUnanswered -> {
                    reply.change()
                    exchange.close()
                }
                Holding, Stalled -> closing.await()
                is Changing -> exchange.close()
            }
        }
        // Each attempt on a thread of its own: one held does not keep the next from being read.
        server.executor = handling
        server.start()
    }

    private fun answer(exchange: HttpExchange, reply: Answered) {
        val body = reply.body.toByteArray()
        exchange.responseHeaders.add("Content-Type", "application/json")
        exchange.sendResponseHeaders(reply.status, body.size.toLong())
        exchange.responseBody.write(body)
        exchange.close()
    }

    /** Two attempts, as one: under one key, and with the same bytes. */
    fun sentTwiceAsOne() {
        assertEquals(2, attempts.size)
        val (first, second) = attempts
        assertNotNull(first.key)
        assertEquals(first.key, second.key)
        assertArrayEquals(first.body, second.body)
    }

    override fun close() {
        closing.countDown()
        server.stop(0)
        handling.shutdownNow()
    }
}

/**
 * A gateway whose connection stalls: it reads an upload's head and the first
 * [PIECE] bytes of its body, says it has, and then reads nothing more and
 * answers nothing, holding the connection open until it is closed. Its
 * connection's receive buffer is one piece, so the kernel cannot take in the
 * rest of a large upload in its place.
 */
private class StallingGateway : AutoCloseable {
    private val listening = ServerSocket().apply {
        // Set before it listens, so the connection it accepts has it.
        receiveBufferSize = PIECE
        bind(InetSocketAddress(InetAddress.getLoopbackAddress(), 0), 1)
    }
    private val closing = CountDownLatch(1)
    val stalled = CountDownLatch(1)
    val origin: String = "http://127.0.0.1:${listening.localPort}"

    @Volatile
    private var accepted: Socket? = null
    private val holding = Thread {
        listening.accept().also { accepted = it }.use { connection ->
            val arriving = BufferedInputStream(connection.getInputStream())
            var ending = 0
            while (ending < 4) {
                val byte = arriving.read()
                check(byte >= 0) { "the connection ended before its head did" }
                ending = when (byte) {
                    HEAD_END[ending].toInt() -> ending + 1
                    HEAD_END[0].toInt() -> 1
                    else -> 0
                }
            }
            check(arriving.readNBytes(PIECE).size == PIECE) { "the connection ended before its body's first piece did" }
            stalled.countDown()
            closing.await()
        }
    }.apply { start() }

    /** Closes the connection, wherever its reading had got to: one the test gave up on before the gateway stalled is not waited for. */
    override fun close() {
        closing.countDown()
        listening.close()
        accepted?.close()
        holding.join()
    }

    private companion object {
        val HEAD_END = "\r\n\r\n".toByteArray()
    }
}

private const val CREATED = """{"resourceId":"res-2"}"""

private val words = "the words".toByteArray()

/** As many bytes as an upload sends in one piece. */
private const val PIECE = 64 * 1024

private val request = PutBinaryRequest(name = "a.txt", file = byteSourceOf(words), format = "text/plain", storageUri = "file://a.txt")

/** More bytes than the gateway's connection holds unread: a held file this large is still being read while the gateway reads none of it. */
private const val UNHELD = 24 * 1024 * 1024

/** Many more bytes than a stalling gateway reads: an upload of them is unanswered, and holds its source open, when the gateway stops reading. */
private const val STALLED_FILE = 32 * 1024 * 1024

/** `size` bytes, no two pieces alike, written to `file`: a held file of them. */
private fun heldFile(file: Path, size: Int): Pair<ByteSource.Held, ByteArray> {
    val bytes = ByteArray(size) { (it % 251).toByte() }
    Files.write(file, bytes)
    return ByteSource.Held(file) to bytes
}

/** How many of this process's open files are `file`, as Linux lists them: the tests run in a Linux container. */
private fun openings(file: Path): Int {
    val real = file.toRealPath()
    return Files.list(Path.of("/proc/self/fd")).use { fds ->
        fds.toList().count { fd -> runCatching { Files.readSymbolicLink(fd) == real }.getOrDefault(false) }
    }
}

/** A source of `bytes` that counts how often it was opened, and how often what it opened was closed. */
private class Counted(private val bytes: ByteArray, stated: Boolean) {
    val opened = AtomicInteger()
    val closed = AtomicInteger()
    val source = ByteSource.Produced(
        {
            opened.incrementAndGet()
            object : FilterInputStream(ByteArrayInputStream(bytes)) {
                override fun close() {
                    closed.incrementAndGet()
                    super.close()
                }
            }
        },
        if (stated) bytes.size.toLong() else null,
    )

    /** Opened `times`, and every opening closed. */
    fun openedAndClosed(times: Int) {
        assertEquals(times, opened.get(), "how often the source was opened")
        assertEquals(times, closed.get(), "how often an opening was closed")
    }
}

/** A source of `bytes` that states their length, each opening of which fails, with `thrown`, to be closed. */
private class Unclosable(private val bytes: ByteArray, private val thrown: Throwable) {
    val source = ByteSource.Produced(
        {
            object : FilterInputStream(ByteArrayInputStream(bytes)) {
                override fun close(): Unit = throw thrown
            }
        },
        bytes.size.toLong(),
    )
}

/** A source that gives zeroes for as long as it is read, and states no length. */
private class Endless {
    val opened = AtomicInteger()
    val closed = AtomicInteger()
    val read = AtomicLong()
    val source = ByteSource.Produced(
        {
            opened.incrementAndGet()
            object : InputStream() {
                override fun read(): Int = 0.also { read.incrementAndGet() }

                override fun read(into: ByteArray, off: Int, len: Int): Int {
                    into.fill(0, off, off + len)
                    read.addAndGet(len.toLong())
                    return len
                }

                override fun close() {
                    closed.incrementAndGet()
                }
            }
        },
        null,
    )
}

/** An upload sent once more under its key, when its attempt failed in a way a repeat cannot make worse; and never when it was refused or given up. */
class HttpContentTransportTest {
    @TempDir
    lateinit var directory: Path

    /** The resource an upload of `sent` through `gateway` created. */
    private suspend fun uploaded(gateway: UploadGateway, sent: PutBinaryRequest = request, refresher: TokenRefresher? = null): CreateResourceResponse =
        HttpTransport(gateway.origin, MutableStateFlow("token"), emptyList(), TransportTiming(), refresher = refresher).use { transport ->
            HttpContentTransport(transport).use { content ->
                withTimeout(10_000) { content.putBinary(sent).use { it.await() } }
            }
        }

    /** What an upload of `sent` through `gateway` reported, read to its end, and then what awaiting it gave or threw. */
    private suspend fun reported(gateway: UploadGateway, sent: PutBinaryRequest = request): Pair<List<UploadProgress>, Result<CreateResourceResponse>> =
        HttpTransport(gateway.origin, MutableStateFlow("token"), emptyList(), TransportTiming()).use { transport ->
            HttpContentTransport(transport).use { content ->
                withTimeout(10_000) {
                    content.putBinary(sent).use { upload -> upload.progress.toList() to runCatching { upload.await() } }
                }
            }
        }

    @Test
    fun anUploadSentAgainReportsItsSizeOnceItsBytesNeverLessThanItLastSaidAndThenTheResourceMade() = runBlocking {
        UploadGateway(Answered(503, """{"error":"not now"}"""), Answered(202, CREATED)).use { gateway ->
            val (reports, created) = reported(gateway)
            gateway.sentTwiceAsOne()
            // Its size is its source's length, the same for both sendings.
            val size = words.size.toLong()
            assertEquals(UploadProgressStarted(totalBytes = size), reports.first())
            assertEquals(UploadProgressFinished(resourceId = created.getOrThrow().resourceId), reports.last())
            val sending = reports.subList(1, reports.size - 1)
            val progress = sending.filterIsInstance<UploadProgressProgress>()
            assertEquals(sending, progress)
            assertTrue(progress.isNotEmpty())
            assertEquals(setOf(size), progress.map { it.totalBytes }.toSet())
            assertEquals(progress.map { it.bytesUploaded }.distinct().sorted(), progress.map { it.bytesUploaded }, "a count was said twice, or went back")
            assertEquals(size, progress.last().bytesUploaded)
        }
    }

    @Test
    fun aFormCarriesEveryMemberARequestStates() = runBlocking {
        val whole = request.copy(
            language = "en",
            entityTypes = listOf("Person"),
            sourceAnnotationId = AnnotationId("ann-1"),
            sourceResourceId = ResourceId("res-1"),
            generationPrompt = "Write it.",
            originatedFrom = ResourceOrigin("https://example.org/a.txt?page=1", OriginLearned.Read),
            generator = AgentSoftware(name = "a-model"),
            jobId = JobId("job-1"),
            isDraft = true,
            cloneToken = "a-token",
            archiveOriginal = false,
        )
        UploadGateway(Answered(202, CREATED)).use { gateway ->
            uploaded(gateway, whole)
            // The generated form's members, so one it gains fails here until the upload sends it.
            assertEquals(UploadField.entries.filter { it != UploadField.File }.map { it.wire }.toSet(), gateway.attempts.single().fields().keys)
        }
    }

    @Test
    fun anUploadsOriginIsSentAsItsJsonTextAndNoneWhenItStatesNone() = runBlocking {
        val origin = ResourceOrigin("https://example.org/a.txt?page=1", OriginLearned.Given)
        UploadGateway(Answered(202, CREATED), Answered(202, CREATED)).use { gateway ->
            uploaded(gateway, request.copy(originatedFrom = origin))
            uploaded(gateway)
            val (stated, unstated) = gateway.attempts.map { it.fields()["originatedFrom"] }
            assertEquals("""{"address":"https://example.org/a.txt?page=1","learned":"given"}""", stated)
            assertNull(unstated)
        }
    }

    @Test
    fun anUploadAnsweredWithNoResourceFailsAndNeverSaysItFinished() = runBlocking {
        UploadGateway(Answered(202, "{}")).use { gateway ->
            val (reports, created) = reported(gateway)
            assertEquals(TransportErrorCode.Error, (created.exceptionOrNull() as TransportError).reason)
            assertEquals(UploadProgressStarted(totalBytes = words.size.toLong()), reports.first())
            assertEquals(emptyList<UploadProgressFinished>(), reports.filterIsInstance<UploadProgressFinished>())
        }
    }

    @Test
    fun anUploadAnswered503IsSentOnceMoreUnderItsKeyAndResolves() = runBlocking {
        UploadGateway(Answered(503, """{"error":"not now"}"""), Answered(202, CREATED)).use { gateway ->
            assertEquals(ResourceId("res-2"), uploaded(gateway).resourceId)
            gateway.sentTwiceAsOne()
        }
    }

    @Test
    fun anUploadThatGotNoAnswerIsSentOnceMoreUnderItsKeyAndResolves() = runBlocking {
        UploadGateway(Unanswered, Answered(202, CREATED)).use { gateway ->
            assertEquals(ResourceId("res-2"), uploaded(gateway).resourceId)
            gateway.sentTwiceAsOne()
        }
    }

    /** What an upload the gateway refuses with `status` fails with, once the gateway has been asked only once. */
    private fun refused(status: Int): TransportError =
        UploadGateway(Answered(status, """{"error":"refused"}""")).use { gateway ->
            val failure = assertThrows(TransportError::class.java) { runBlocking { uploaded(gateway) } }
            assertEquals(1, gateway.attempts.size)
            failure
        }

    @Test
    fun anUploadRefused400IsNotSentAgain() {
        assertEquals(TransportErrorCode.BadRequest, refused(400).reason)
    }

    @Test
    fun anUploadRefused422IsNotSentAgain() {
        assertEquals(TransportErrorCode.Unprocessable, refused(422).reason)
    }

    @Test
    fun anUploadWhoseSourceStatesNoLengthIsSentChunkedReportsNoSizeAndAllOfItsBytesByTheTimeItResolves() = runBlocking {
        val counted = Counted(words, stated = false)
        UploadGateway(Answered(202, CREATED)).use { gateway ->
            val (reports, created) = reported(gateway, request.copy(file = counted.source))
            val attempt = gateway.attempts.single()
            assertEquals(null, attempt.length)
            assertTrue(attempt.carries(words))
            assertEquals(UploadProgressStarted(totalBytes = null), reports.first())
            assertEquals(UploadProgressFinished(resourceId = created.getOrThrow().resourceId), reports.last())
            val progress = reports.filterIsInstance<UploadProgressProgress>()
            assertEquals(setOf<Long?>(null), progress.map { it.totalBytes }.toSet())
            assertEquals(words.size.toLong(), progress.last().bytesUploaded)
            counted.openedAndClosed(1)
        }
    }

    @Test
    fun anUploadWhoseSourceStatesItsLengthSendsThatLength() = runBlocking {
        val counted = Counted(words, stated = true)
        UploadGateway(Answered(202, CREATED)).use { gateway ->
            uploaded(gateway, request.copy(file = counted.source))
            val attempt = gateway.attempts.single()
            assertEquals(attempt.body.size.toString(), attempt.length)
            assertTrue(attempt.carries(words))
            counted.openedAndClosed(1)
        }
    }

    @Test
    fun anUploadWhoseSourceStatesNoLengthAndGotNoAnswerOpensItAgainAndSendsItWhole() = runBlocking {
        val counted = Counted(words, stated = false)
        UploadGateway(Unanswered, Answered(202, CREATED)).use { gateway ->
            assertEquals(ResourceId("res-2"), uploaded(gateway, request.copy(file = counted.source)).resourceId)
            gateway.sentTwiceAsOne()
            assertTrue(gateway.attempts.all { it.carries(words) })
            counted.openedAndClosed(2)
        }
    }

    @Test
    fun anUploadSentAgainWithARenewedCredentialOpensItsSourceAgain() = runBlocking {
        val counted = Counted(words, stated = true)
        val renewed = object : TokenRefresher {
            override suspend fun refresh(refused: String?): String = "renewed"
        }
        UploadGateway(Answered(401, """{"error":"expired"}"""), Answered(202, CREATED)).use { gateway ->
            assertEquals(ResourceId("res-2"), uploaded(gateway, request.copy(file = counted.source), renewed).resourceId)
            gateway.sentTwiceAsOne()
            counted.openedAndClosed(2)
        }
    }

    @Test
    fun anUploadRefusedClosesWhatItOpened() = runBlocking {
        val counted = Counted(words, stated = true)
        UploadGateway(Answered(400, """{"error":"refused"}""")).use { gateway ->
            assertThrows(TransportError::class.java) { runBlocking { uploaded(gateway, request.copy(file = counted.source)) } }
            counted.openedAndClosed(1)
        }
    }

    /** What an upload of `source` through a gateway that would take it failed with, the failure the transport reported, and how many attempts at it the gateway read. */
    private suspend fun sourceFailure(source: ByteSource): Triple<TransportError, XynologError, Int> =
        UploadGateway(Answered(202, CREATED), Answered(202, CREATED)).use { gateway ->
            HttpTransport(gateway.origin, MutableStateFlow("token"), emptyList(), TransportTiming()).use { transport ->
                val failures = transport.failures()
                HttpContentTransport(transport).use { content ->
                    val failed = withTimeout(10_000) {
                        content.putBinary(request.copy(file = source)).use { upload -> runCatching { upload.await() }.exceptionOrNull() }
                    }
                    assertTrue(failed is TransportError, "it failed with $failed")
                    Triple(failed as TransportError, withTimeout(5_000) { failures.firstOf(1) }.single(), gateway.attempts.size)
                }
            }
        }

    /** That an upload of `failing` ended, once, as an error of its source's: code `error`, its cause `cause`, reported, not sent again, and what it opened closed. */
    private fun endsAsTheSources(failing: Failing, cause: Throwable?) = runBlocking {
        val (failed, reported, _) = sourceFailure(failing.source)
        assertEquals(TransportErrorCode.Error, failed.reason)
        assertTrue(failed.message.startsWith("the upload's source "), failed.message)
        assertEquals(cause, failed.cause)
        assertEquals(failed, reported)
        assertEquals(1, failing.opened.get(), "how often the source was opened")
        assertEquals(1, failing.closed.get(), "how often an opening was closed")
    }

    @Test
    fun anUploadWhoseSourceCannotBeOpenedFailsAsAnErrorOfItsSourcesAndIsNotSentAgain() = runBlocking {
        val refused = IOException("no such file")
        val opened = AtomicInteger()
        val unopenable = ByteSource.Produced(
            {
                opened.incrementAndGet()
                throw refused
            },
            9,
        )
        val (failed, reported, _) = sourceFailure(unopenable)
        assertEquals(TransportErrorCode.Error, failed.reason)
        assertEquals(refused, failed.cause)
        assertEquals(failed, reported)
        assertEquals(1, opened.get())
    }

    @Test
    fun anUploadWhoseSourceFailsToBeReadFailsAsAnErrorOfItsSourcesAndIsNotSentAgain() {
        val broken = IOException("the disk went away")
        endsAsTheSources(Failing(ByteArray(PIECE * 2), broken, null), broken)
    }

    @Test
    fun anUploadWhoseSourceThrowsWhatIsNoIOExceptionFailsAsAnErrorOfItsSourcesToo() {
        val broken = IllegalStateException("a bug in the source")
        endsAsTheSources(Failing(ByteArray(PIECE * 2), broken, 1_000_000), broken)
    }

    @Test
    fun anUploadWhoseSourceGivesFewerBytesThanItStatesFailsAsAnErrorOfItsSources() {
        endsAsTheSources(Failing(words, null, words.size + 1L), null)
    }

    @Test
    fun anUploadWhoseSourceGivesMoreBytesThanItStatesFailsAsAnErrorOfItsSources() {
        endsAsTheSources(Failing(words, null, words.size - 1L), null)
    }

    @Test
    fun anUploadCancelledInTheMiddleOfItsBytesClosesWhatItOpened() = runBlocking {
        val endless = Endless()
        UploadGateway(Stalled).use { gateway ->
            HttpTransport(gateway.origin, MutableStateFlow("token"), emptyList(), TransportTiming()).use { transport ->
                HttpContentTransport(transport).use { content ->
                    val upload = content.putBinary(request.copy(file = endless.source))
                    // Sent until the gateway, reading none of it, holds the rest back.
                    withTimeout(10_000) {
                        while (endless.read.get() < PIECE * 4) delay(5)
                    }
                    assertEquals(0, endless.closed.get(), "closed before it was cancelled")
                    upload.close()
                    assertThrows(CancellationException::class.java) { runBlocking { upload.await() } }
                    withTimeout(10_000) {
                        while (endless.closed.get() < 1) delay(5)
                    }
                    assertEquals(1, endless.opened.get())
                    assertEquals(1, endless.closed.get())
                }
            }
        }
    }

    @Test
    fun anUploadCancelledWhileItsConnectionIsStalledReleasesItsOpening() = runBlocking {
        val counted = Counted(ByteArray(STALLED_FILE), stated = true)
        StallingGateway().use { gateway ->
            HttpTransport(gateway.origin, MutableStateFlow("token"), emptyList(), TransportTiming()).use { transport ->
                HttpContentTransport(transport).use { content ->
                    val upload = content.putBinary(request.copy(file = counted.source))
                    assertTrue(gateway.stalled.await(10, TimeUnit.SECONDS), "the gateway never read the upload's first piece")
                    // Stalled, the upload holds its opening.
                    assertEquals(1, counted.opened.get(), "how often the source was opened")
                    assertEquals(0, counted.closed.get(), "closed before it was cancelled")
                    upload.close()
                    assertThrows(CancellationException::class.java) { runBlocking { upload.await() } }
                    // Released while the gateway still holds the connection, so by the upload, not by the connection's end.
                    withTimeout(5_000) {
                        while (counted.closed.get() < 1) delay(5)
                    }
                    counted.openedAndClosed(1)
                }
            }
        }
    }

    @Test
    fun anUploadTheNetworkFailsIsSentOnceMoreThenFailsUnavailableAndClosesWhatItOpenedEachTime() = runBlocking {
        val counted = Counted(words, stated = true)
        UploadGateway(Unanswered, Unanswered).use { gateway ->
            val failed = assertThrows(TransportError::class.java) { runBlocking { uploaded(gateway, request.copy(file = counted.source)) } }
            assertEquals(TransportErrorCode.Unavailable, failed.reason)
            assertEquals(2, gateway.attempts.size)
            counted.openedAndClosed(2)
        }
    }

    @Test
    fun anUploadOfAnEmptySourceReportsThatItBeganThenNoneSentThenTheResourceMade() = runBlocking {
        val counted = Counted(ByteArray(0), stated = true)
        UploadGateway(Answered(202, CREATED)).use { gateway ->
            val (reports, created) = reported(gateway, request.copy(file = counted.source))
            assertEquals(
                listOf(UploadProgressStarted(totalBytes = 0), UploadProgressProgress(bytesUploaded = 0, totalBytes = 0), UploadProgressFinished(resourceId = created.getOrThrow().resourceId)),
                reports,
            )
            counted.openedAndClosed(1)
        }
    }

    @Test
    fun anUploadAnswered2xxWhoseSourceCannotBeClosedResolvesWithItsResourceAndReportsTheClose() = runBlocking {
        val stuck = IOException("the file would not close")
        UploadGateway(Answered(202, CREATED)).use { gateway ->
            HttpTransport(gateway.origin, MutableStateFlow("token"), emptyList(), TransportTiming()).use { transport ->
                val failures = transport.failures()
                HttpContentTransport(transport).use { content ->
                    val created = withTimeout(10_000) { content.putBinary(request.copy(file = Unclosable(words, stuck).source)).use { it.await() } }
                    assertEquals(ResourceId("res-2"), created.resourceId)
                    val reported = withTimeout(5_000) { failures.firstOf(1) }.single()
                    assertEquals(TransportErrorCode.Error, reported.reason)
                    assertEquals(stuck, reported.cause)
                    assertEquals(1, gateway.attempts.size)
                }
            }
        }
    }

    @Test
    fun anUploadRefusedWhoseSourceCannotBeClosedFailsAsItWasRefused() = runBlocking {
        val stuck = IOException("the file would not close")
        UploadGateway(Answered(400, """{"error":"refused"}""")).use { gateway ->
            val failed = assertThrows(TransportError::class.java) { runBlocking { uploaded(gateway, request.copy(file = Unclosable(words, stuck).source)) } }
            assertEquals(TransportErrorCode.BadRequest, failed.reason)
            assertEquals(1, gateway.attempts.size)
        }
    }

    @Test
    fun aCancelledUploadIsNotSentAgainAndClosesWhatItOpened() = runBlocking {
        val counted = Counted(words, stated = false)
        UploadGateway(Holding).use { gateway ->
            HttpTransport(gateway.origin, MutableStateFlow("token"), emptyList(), TransportTiming()).use { transport ->
                HttpContentTransport(transport).use { content ->
                    val upload = content.putBinary(request.copy(file = counted.source))
                    withTimeout(10_000) {
                        while (gateway.attempts.isEmpty()) delay(5)
                    }
                    upload.close()
                    assertThrows(CancellationException::class.java) { runBlocking { upload.await() } }
                    // Longer than the pause before a resend.
                    delay(Timings.REQUEST_RETRY_PAUSE_MS * 3)
                    assertEquals(1, gateway.attempts.size)
                    counted.openedAndClosed(1)
                }
            }
        }
    }

    @Test
    fun aHeldFileUploadsWithItsSizeAsItsTotalAndIsReadAgainFromItsFirstByteWhenSentAgain() = runBlocking {
        val (held, bytes) = heldFile(directory.resolve("held.bin"), PIECE * 2 + 5)
        UploadGateway(Unanswered, Answered(202, CREATED)).use { gateway ->
            val (reports, created) = reported(gateway, request.copy(file = held))
            gateway.sentTwiceAsOne()
            assertTrue(gateway.attempts.all { it.carries(bytes) && it.length == it.body.size.toString() })
            val size = bytes.size.toLong()
            assertEquals(UploadProgressStarted(totalBytes = size), reports.first())
            assertEquals(UploadProgressFinished(resourceId = created.getOrThrow().resourceId), reports.last())
            val progress = reports.filterIsInstance<UploadProgressProgress>()
            assertEquals(setOf<Long?>(size), progress.map { it.totalBytes }.toSet())
            assertEquals(size, progress.last().bytesUploaded)
            assertEquals(0, openings(held.path), "a held file left open")
        }
    }

    @Test
    fun aHeldFileThatIsMissingBeginsStatingNoSizeAndFailsAsAnErrorOfItsSourceWithItsCauseAndIsNotSent() = runBlocking {
        val missing = ByteSource.Held(directory.resolve("missing.bin"))
        val (failed, reported, attempts) = sourceFailure(missing)
        assertEquals(TransportErrorCode.Error, failed.reason)
        assertEquals("the upload's source could not be opened", failed.message)
        assertTrue(failed.cause is NoSuchFileException, "its cause is ${failed.cause}")
        assertEquals(failed, reported)
        assertEquals(0, attempts)
        UploadGateway(Answered(202, CREATED)).use { gateway ->
            val (reports, _) = reported(gateway, request.copy(file = missing))
            assertEquals(listOf<UploadProgress>(UploadProgressStarted(totalBytes = null)), reports)
            assertEquals(0, gateway.attempts.size)
        }
    }

    @Test
    fun aHeldDirectoryIsNoRegularFileBeginsStatingNoSizeFailsAsAnErrorOfItsSourceAndIsNotSent() = runBlocking {
        // A directory opens as a file does, on every platform, and is no regular file.
        val held = ByteSource.Held(Files.createDirectory(directory.resolve("a directory")))
        val (failed, reported, attempts) = sourceFailure(held)
        assertEquals(TransportErrorCode.Error, failed.reason)
        assertEquals("the upload's source could not be opened: it is not a regular file", failed.message)
        assertNull(failed.cause)
        assertEquals(failed, reported)
        assertEquals(0, attempts)
        assertEquals(0, openings(held.path), "a held file left open")
        UploadGateway(Answered(202, CREATED)).use { gateway ->
            val (reports, _) = reported(gateway, request.copy(file = held))
            assertEquals(listOf<UploadProgress>(UploadProgressStarted(totalBytes = null)), reports)
            assertEquals(0, gateway.attempts.size)
        }
    }

    @Test
    fun aHeldFileWhoseSizeChangesWhileItIsSentFailsAsALengthOtherThanItStatedAndIsClosed() = runBlocking {
        val file = directory.resolve("growing.bin")
        val (held, bytes) = heldFile(file, UNHELD)
        val grow = Changing { Files.write(file, words, StandardOpenOption.APPEND) }
        UploadGateway(grow).use { gateway ->
            HttpTransport(gateway.origin, MutableStateFlow("token"), emptyList(), TransportTiming()).use { transport ->
                HttpContentTransport(transport).use { content ->
                    val failed = withTimeout(30_000) { content.putBinary(request.copy(file = held)).use { upload -> runCatching { upload.await() }.exceptionOrNull() } }
                    assertTrue(failed is TransportError, "it failed with $failed")
                    assertEquals(TransportErrorCode.Error, (failed as TransportError).reason)
                    assertEquals("the upload's source gave more than the ${bytes.size} bytes it states", failed.message)
                }
            }
        }
        assertEquals(0, openings(file), "a held file left open")
    }

    @Test
    fun aHeldFileWhoseSizeChangesBeforeItIsSentAgainFailsAsALengthOtherThanItStatedAndIsNotSentAgain() = runBlocking {
        val file = directory.resolve("resized.bin")
        val (held, bytes) = heldFile(file, PIECE + 5)
        val grow = ChangedUnanswered { Files.write(file, words, StandardOpenOption.APPEND) }
        UploadGateway(grow, Answered(202, CREATED)).use { gateway ->
            HttpTransport(gateway.origin, MutableStateFlow("token"), emptyList(), TransportTiming()).use { transport ->
                val failures = transport.failures()
                HttpContentTransport(transport).use { content ->
                    val (reports, created) = withTimeout(10_000) {
                        content.putBinary(request.copy(file = held)).use { upload -> upload.progress.toList() to runCatching { upload.await() } }
                    }
                    val failed = created.exceptionOrNull()
                    assertTrue(failed is TransportError, "it failed with $failed")
                    assertEquals(TransportErrorCode.Error, (failed as TransportError).reason)
                    assertEquals("the upload's source is ${bytes.size + words.size} bytes, not the ${bytes.size} it states", failed.message)
                    assertEquals(failed, withTimeout(5_000) { failures.firstOf(1) }.single())
                    assertEquals(1, gateway.attempts.size, "how often it was sent")
                    // One upload, one length: every total is the size the file had as the upload began.
                    val size = bytes.size.toLong()
                    assertEquals(UploadProgressStarted(totalBytes = size), reports.first())
                    assertEquals(setOf<Long?>(size), reports.filterIsInstance<UploadProgressProgress>().map { it.totalBytes }.toSet())
                }
            }
        }
        assertEquals(0, openings(file), "a held file left open")
    }

    @Test
    fun aHeldFileOfAnUploadRefusedIsClosed() = runBlocking {
        val (held, _) = heldFile(directory.resolve("refused.bin"), PIECE + 1)
        UploadGateway(Answered(400, """{"error":"refused"}""")).use { gateway ->
            val failed = assertThrows(TransportError::class.java) { runBlocking { uploaded(gateway, request.copy(file = held)) } }
            assertEquals(TransportErrorCode.BadRequest, failed.reason)
            assertEquals(0, openings(held.path), "a held file left open")
        }
    }

    @Test
    fun aHeldFileOfAnUploadCancelledInTheMiddleOfItsBytesIsClosed() = runBlocking {
        val (held, _) = heldFile(directory.resolve("cancelled.bin"), UNHELD)
        UploadGateway(Stalled).use { gateway ->
            HttpTransport(gateway.origin, MutableStateFlow("token"), emptyList(), TransportTiming()).use { transport ->
                HttpContentTransport(transport).use { content ->
                    val upload = content.putBinary(request.copy(file = held))
                    // Sent until the gateway, reading none of it, holds the rest back.
                    withTimeout(10_000) {
                        while (gateway.attempts.isEmpty() || openings(held.path) == 0) delay(5)
                    }
                    upload.close()
                    assertThrows(CancellationException::class.java) { runBlocking { upload.await() } }
                    withTimeout(10_000) {
                        while (openings(held.path) > 0) delay(5)
                    }
                }
            }
        }
    }
}
