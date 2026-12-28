package xynolog.http

import com.sun.net.httpserver.HttpExchange
import com.sun.net.httpserver.HttpServer
import kotlinx.coroutines.CancellationException
import kotlinx.coroutines.delay
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.toList
import kotlinx.coroutines.runBlocking
import kotlinx.coroutines.withTimeout
import kotlinx.serialization.SerializationException
import kotlinx.serialization.descriptors.elementNames
import kotlinx.serialization.json.JsonPrimitive
import kotlinx.serialization.json.jsonArray
import kotlinx.serialization.json.jsonObject
import org.junit.jupiter.api.Assertions.assertArrayEquals
import org.junit.jupiter.api.Assertions.assertEquals
import org.junit.jupiter.api.Assertions.assertInstanceOf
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
import xynolog.identifiers.ConversationId
import xynolog.identifiers.JobId
import xynolog.identifiers.ResourceId
import xynolog.identifiers.RunId
import xynolog.identifiers.TurnId
import xynolog.types.AddRepresentationResponse
import xynolog.types.AddedRepresentationRole
import xynolog.types.AnchoredTextAbsent
import xynolog.types.AnchoredTextAbsentKind
import xynolog.types.AnchoredTextAnswer
import xynolog.types.ByteSource
import xynolog.types.Conversation
import xynolog.types.ConversationRunDetail
import xynolog.types.CreateResourceResponse
import xynolog.types.ExtractionDeclined
import xynolog.types.ExtractionDeclinedReason
import xynolog.types.GivenTextKind
import xynolog.types.Instrument
import xynolog.types.InstrumentSettingsValue
import xynolog.types.JobAttempt
import xynolog.types.OriginLearned
import xynolog.types.PutAnchoredTextRequest
import xynolog.types.PutBinaryRequest
import xynolog.types.PutGivenTextRequest
import xynolog.types.PutMessageRequest
import xynolog.types.PutRepresentationRequest
import xynolog.types.Representation
import xynolog.types.RepresentationFields
import xynolog.types.RepresentationRel
import xynolog.types.ResourceOrigin
import xynolog.types.UploadProgress
import xynolog.types.UploadProgressFinished
import xynolog.types.UploadProgressProgress
import xynolog.types.UploadProgressStarted
import xynolog.types.byteSourceOf
import xynolog.types.jsonOf
import xynolog.types.wireJson
import java.io.BufferedInputStream
import java.io.ByteArrayInputStream
import java.io.FilterInputStream
import java.io.IOException
import java.io.InputStream
import java.lang.reflect.Modifier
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

/** One part of a form: its head as it was sent, its name, the file name and media type it states, which a file's part does, and its bytes. */
private class Part(val head: String, val name: String, val filename: String?, val format: String?, val bytes: ByteArray)

/** One attempt at a request as the gateway read it: what it asked, the key it carried, the length it stated, what it accepts, and its bytes. */
private class UploadAttempt(val asked: String, val key: String?, val length: String?, val accept: String?, val body: ByteArray) {
    /** Whether `bytes` came in it whole. */
    fun carries(bytes: ByteArray): Boolean = String(body, Charsets.ISO_8859_1).contains(String(bytes, Charsets.ISO_8859_1))

    /** The form's parts, in order: what lies between one of its delimiters and the next. */
    fun parts(): List<Part> {
        val form = "\r\n" + String(body, Charsets.ISO_8859_1)
        val delimiter = form.take(form.indexOf("\r\n", 2))
        val between = form.split(delimiter)
        assertEquals("--\r\n", between.last(), "the form does not end with its last delimiter")
        return between.subList(1, between.size - 1).map { part ->
            val (sent, bytes) = part.split("\r\n\r\n", limit = 2)
            val head = String(sent.toByteArray(Charsets.ISO_8859_1), Charsets.UTF_8)
            val named = checkNotNull(Regex("""name="([^"]*)"(?:; filename="([^"]*)")?""").find(head)) { "a part has no name: $head" }
            Part(head, named.groupValues[1], named.groups[2]?.value, Regex("Content-Type: (.*)").find(head)?.groupValues?.get(1)?.trim(), bytes.toByteArray(Charsets.ISO_8859_1))
        }
    }

    /** The form's fields but its files, each one's text by its name. */
    fun fields(): Map<String, String> = parts().filter { it.filename == null }.associate { it.name to String(it.bytes, Charsets.UTF_8) }

    /** The form's files, in order. */
    fun files(): List<Part> = parts().filter { it.filename != null }
}

/** A gateway of resources' bytes and of conversations: it reads each attempt at an upload, or a read, whole, keeps it, and replies as the test scripted, in order. */
private class UploadGateway(vararg replies: UploadReply) : AutoCloseable {
    private val script = ConcurrentLinkedDeque(replies.toList())
    private val handling = Executors.newCachedThreadPool()
    private val server = HttpServer.create(InetSocketAddress(InetAddress.getLoopbackAddress(), 0), 0)
    private val closing = CountDownLatch(1)
    val origin: String = "http://127.0.0.1:${server.address.port}"
    val attempts = CopyOnWriteArrayList<UploadAttempt>()

    init {
        for (root in listOf("/resources", "/conversations", "/given-texts")) server.createContext(root, ::replied)
        // Each attempt on a thread of its own: one held does not keep the next from being read.
        server.executor = handling
        server.start()
    }

    private fun replied(exchange: HttpExchange) {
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
        attempts += UploadAttempt(
            "${exchange.requestMethod} ${exchange.requestURI}",
            exchange.requestHeaders.getFirst("Idempotency-Key"),
            exchange.requestHeaders.getFirst("Content-Length"),
            exchange.requestHeaders.getFirst("Accept"),
            body,
        )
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

    private fun answer(exchange: HttpExchange, reply: Answered) {
        val body = reply.body.toByteArray()
        exchange.responseHeaders.add("Content-Type", "application/json")
        exchange.sendResponseHeaders(reply.status, body.size.toLong())
        exchange.responseBody.write(body)
        exchange.close()
    }

    /** Two attempts at one request: to one route, and with the same bytes. */
    private fun sentTwice(): Pair<UploadAttempt, UploadAttempt> {
        assertEquals(2, attempts.size)
        val (first, second) = attempts
        assertEquals(first.asked, second.asked)
        assertArrayEquals(first.body, second.body)
        return first to second
    }

    /** Two attempts, as one: under one key. */
    fun sentTwiceAsOne() {
        val (first, second) = sentTwice()
        assertNotNull(first.key)
        assertEquals(first.key, second.key)
    }

    /** Two attempts at a request to a route that takes no key: under none. */
    fun sentTwiceUnderNoKey() {
        val (first, second) = sentTwice()
        assertEquals(null to null, first.key to second.key)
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

/** The media type an anchored text is asked for by. */
private const val READING = "application/vnd.xynolog.anchored-text+json"

/** As many bytes as an upload sends in one piece. */
private const val PIECE = 64 * 1024

private val request = PutBinaryRequest(name = "a.txt", file = byteSourceOf(words), format = "text/plain", storageUri = "file://a.txt")

private val RESOURCE = ResourceId("res-1")

/** Every byte there is, and what ends a line and begins a delimiter among them. */
private val strokes = ByteArray(256) { it.toByte() } + "\r\n--\r\n".toByteArray()

private val drawing =
    PutRepresentationRequest(file = byteSourceOf(strokes), format = "application/vnd.apple.drawing", rel = AddedRepresentationRole.Source, storageUri = "file://art/sketch.drawing")

private val small = "a small picture".toByteArray()

private val thumbnail =
    PutRepresentationRequest(file = byteSourceOf(small), format = "image/png", rel = AddedRepresentationRole.Thumbnail, storageUri = "file://sketch-small.png", language = "en")

/** What a model wrote was made with, and the text a form carries it as. */
private val written = listOf(
    Instrument(name = "gemma3:27b", provider = "ollama", settings = mapOf("temperature" to InstrumentSettingsValue.Number(0.2))),
    Instrument(name = "notes-app", version = "3.1"),
)
private const val WRITTEN = """[{"name":"gemma3:27b","provider":"ollama","settings":{"temperature":0.2}},{"name":"notes-app","version":"3.1"}]"""

/** What a drawing was made with, and the text a form carries it as. */
private val drawn = listOf(Instrument(name = "Apple Pencil"))
private const val DRAWN = """[{"name":"Apple Pencil"}]"""

private const val CHECKSUM = "9f86d081884c7d659a2feaa0c55ad015a3bf4f1b2b0b822cd15d6c15b0f00a08"

/** The anchored text of a PDF, the smallest there is, with all an upload of one can state and with only what it must. */
private val packed = """{"declined":"encrypted"}""".toByteArray()
private val leastText = PutAnchoredTextRequest(file = byteSourceOf(packed), contentChecksum = "cccc")
private val wholeText = leastText.copy(replaces = "aaaa", jobId = JobId("job-1"), attempt = JobAttempt(2), language = "es", instrument = written)

/** What a gateway answers a further file with, here a drawing it held already: neither its `rel` nor where it is are the upload's. */
private const val ADDED = """{"representation":{"mediaType":"application/vnd.apple.drawing","storageUri":"file://held/first.drawing","byteSize":262,"checksum":"$CHECKSUM","rel":"other"}}"""

private val CONVERSATION = ConversationId("c-1")
private val ANSWER = TurnId("t-2")
private val RUN = RunId("run-1")

/** A turn that comes after none, and one that a run made after another. */
private val question = PutMessageRequest(name = "Where does it begin?", file = byteSourceOf(words), format = "text/markdown")
private val answer = question.copy(name = "In the hills", priorTurnId = TurnId("t-1"), runId = RUN, instrument = written)

private val instructions = PutGivenTextRequest(GivenTextKind.Instructions, byteSourceOf(words))

/** A conversation and a run over it, as a gateway answers a read of each. */
private const val A_CONVERSATION = """{"conversationId":"c-1","title":"Where does it begin?","turns":[{"turnId":"t-1","message":{"resourceId":"res-1","contentChecksum":"$CHECKSUM"},""" +
    """"by":{"@type":"Person","@id":"did:web:example.org:users:alice"},"added":"2026-10-06T00:00:00.000Z"}],"runs":[]}"""
private const val A_RUN = """{"conversationId":"c-1","run":{"runId":"run-1","answersTurnId":"t-1","given":[],"shownFromTurnId":"t-1",""" +
    """"by":{"@type":"Person","@id":"did:web:example.org:users:alice"},"started":"2026-10-06T00:00:00.000Z","state":"open"},"steps":[]}"""

/** Where a file goes, and the filename its part's head states for it: what would end the value, or the line, is written as `%XX`. */
private val FILENAMES = listOf(
    "file://uploads/" to "",
    "file://uploads/a \"b\"\\c\r\nX-Header: d é.txt" to "a %22b%22\\c%0D%0AX-Header: d é.txt",
)

/** Media types that would write a line of their own in a part's head. */
private val BROKEN_FORMATS = listOf("image/png\r\nX-Header: d", "image/png\r", "image/png\n")

/** `request` states every member it has, so a census of what is sent of it is of them all. */
private fun statesAll(request: Any) {
    for (member in request.javaClass.declaredFields.filter { !Modifier.isStatic(it.modifiers) }) {
        member.isAccessible = true
        assertNotNull(member.get(request), "the request states no ${member.name}")
    }
}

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

/** What renews a refused credential. */
private val renewed = object : TokenRefresher {
    override suspend fun refresh(refused: String?): String = "renewed"
}

/**
 * An upload's form, and its sending: once more under its key, when its attempt failed in a way a repeat cannot make
 * worse; and never when it was refused or given up. And a read of a resource's bytes, by a checksum or without one.
 */
class HttpContentTransportTest {
    @TempDir
    lateinit var directory: Path

    /** What `asked` gives of a content transport to `gateway`. */
    private suspend fun <T> through(gateway: UploadGateway, refresher: TokenRefresher? = null, asked: suspend (HttpContentTransport) -> T): T =
        HttpTransport(gateway.origin, MutableStateFlow("token"), emptyList(), TransportTiming(), refresher = refresher).use { transport ->
            HttpContentTransport(transport).use { content -> withTimeout(10_000) { asked(content) } }
        }

    /** The resource an upload of `sent` through `gateway` created. */
    private suspend fun uploaded(gateway: UploadGateway, sent: PutBinaryRequest = request, refresher: TokenRefresher? = null): CreateResourceResponse =
        through(gateway, refresher) { content -> content.putBinary(sent).use { it.await() } }

    /** What a further file of [RESOURCE], uploaded through `gateway`, was answered with. */
    private suspend fun added(gateway: UploadGateway, sent: PutRepresentationRequest = drawing, refresher: TokenRefresher? = null): AddRepresentationResponse =
        through(gateway, refresher) { content -> content.putRepresentation(RESOURCE, sent).use { it.await() } }

    /** What an anchored text of [RESOURCE], uploaded through `gateway`, was answered with. */
    private suspend fun textAdded(gateway: UploadGateway, sent: PutAnchoredTextRequest): AddRepresentationResponse =
        through(gateway) { content -> content.putAnchoredText(RESOURCE, sent).use { it.await() } }

    /** The resource a message put to the turn [ANSWER] through `gateway` is. */
    private suspend fun put(gateway: UploadGateway, sent: PutMessageRequest = question, refresher: TokenRefresher? = null): CreateResourceResponse =
        through(gateway, refresher) { content -> content.putMessage(CONVERSATION, ANSWER, sent).use { it.await() } }

    /** The resource that holds a text a model is given, uploaded through `gateway`. */
    private suspend fun given(gateway: UploadGateway, sent: PutGivenTextRequest = instructions, refresher: TokenRefresher? = null): CreateResourceResponse =
        through(gateway, refresher) { content -> content.putGivenText(sent).use { it.await() } }

    /** What an upload of `sent` through `gateway` reported, read to its end, and then what awaiting it gave or threw. */
    private suspend fun reported(gateway: UploadGateway, sent: PutBinaryRequest = request): Pair<List<UploadProgress>, Result<CreateResourceResponse>> =
        through(gateway) { content -> content.putBinary(sent).use { upload -> upload.progress.toList() to runCatching { upload.await() } } }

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
        val further = thumbnail.copy(instrument = drawn)
        val whole = request.copy(
            language = "en",
            entityTypes = listOf("Person"),
            sourceAnnotationId = AnnotationId("ann-1"),
            sourceResourceId = ResourceId("res-1"),
            generationPrompt = "Write it.",
            originatedFrom = ResourceOrigin("https://example.org/a.txt?page=1", OriginLearned.Read),
            instrument = written,
            jobId = JobId("job-1"),
            attempt = JobAttempt(2),
            isDraft = true,
            cloneToken = "a-token",
            archiveOriginal = false,
            representations = listOf(further),
        )
        statesAll(whole)
        statesAll(further)
        statesAll(answer)
        statesAll(instructions)
        statesAll(wholeText)
        UploadGateway(Answered(202, CREATED), Answered(202, ADDED), Answered(202, CREATED), Answered(202, CREATED), Answered(202, ADDED)).use { gateway ->
            uploaded(gateway, whole)
            added(gateway, further)
            put(gateway, answer)
            given(gateway)
            textAdded(gateway, wholeText)
            val (resource, representation, message, text, anchored) = gateway.attempts
            // The generated forms' members, so one a form gains fails here until its upload sends it.
            assertEquals(ResourceUploadField.entries.map { it.wire }.toSet(), resource.parts().map { it.name }.toSet())
            assertEquals(RepresentationUploadField.entries.map { it.wire }.toSet(), representation.parts().map { it.name }.toSet())
            assertEquals(MessageUploadField.entries.map { it.wire }.toSet(), message.parts().map { it.name }.toSet())
            assertEquals(GivenTextUploadField.entries.map { it.wire }.toSet(), text.parts().map { it.name }.toSet())
            assertEquals(AnchoredTextUploadField.entries.map { it.wire }.toSet(), anchored.parts().map { it.name }.toSet())
            val stated = jsonOf(resource.fields().getValue(ResourceUploadField.RepresentationFields.wire)).jsonArray.single().jsonObject
            assertEquals(RepresentationFields.serializer().descriptor.elementNames.toSet(), stated.keys)
        }
    }

    @Test
    fun aFormCarriesOnlyWhatItMustOfARequestThatStatesNothingMore() = runBlocking {
        UploadGateway(Answered(202, CREATED), Answered(202, CREATED), Answered(202, ADDED), Answered(202, CREATED), Answered(202, ADDED)).use { gateway ->
            uploaded(gateway)
            uploaded(gateway, request.copy(representations = emptyList()))
            added(gateway)
            put(gateway)
            textAdded(gateway, leastText)
            val (none, empty, representation, message, anchored) = gateway.attempts.map { attempt -> attempt.parts().map { it.name } }
            val required = ResourceUploadField.entries.filter { it.required }.map { it.wire }.sorted()
            assertEquals(required, none.sorted())
            assertEquals(required, empty.sorted())
            assertEquals(RepresentationUploadField.entries.filter { it.required }.map { it.wire }.sorted(), representation.sorted())
            assertEquals(MessageUploadField.entries.filter { it.required }.map { it.wire }.sorted(), message.sorted())
            assertEquals(AnchoredTextUploadField.entries.filter { it.required }.map { it.wire }.sorted(), anchored.sorted())
        }
    }

    @Test
    fun anUploadsFurtherFilesAreEachAPartInOrderAfterItsDisplayWithWhatIsStatedOfThemInTheSameOrder() = runBlocking {
        UploadGateway(Answered(202, CREATED)).use { gateway ->
            uploaded(gateway, request.copy(representations = listOf(drawing, thumbnail)))
            val attempt = gateway.attempts.single()
            assertEquals("POST /resources", attempt.asked)
            assertEquals(
                listOf(
                    listOf("file", "a.txt", "text/plain"),
                    listOf("representation", "sketch.drawing", "application/vnd.apple.drawing"),
                    listOf("representation", "sketch-small.png", "image/png"),
                ),
                attempt.files().map { listOf(it.name, it.filename, it.format) },
            )
            listOf(words, strokes, small).zip(attempt.files()).forEach { (bytes, part) -> assertArrayEquals(bytes, part.bytes) }
            assertEquals(
                """[{"format":"application/vnd.apple.drawing","rel":"source","storageUri":"file://art/sketch.drawing"},""" +
                    """{"format":"image/png","rel":"thumbnail","storageUri":"file://sketch-small.png","language":"en"}]""",
                attempt.fields()["representationFields"],
            )
            assertEquals(attempt.body.size.toString(), attempt.length)
        }
    }

    @Test
    fun anUploadOfSeveralFilesReportsOneCountOfTheBytesOfThemAllAndOpensEachAgainWhenSentAgain() = runBlocking {
        val files = listOf(ByteArray(PIECE + 7), ByteArray(PIECE * 2), words).map { Counted(it, stated = true) }
        val size = PIECE * 3L + 7 + words.size
        val sent = request.copy(file = files[0].source, representations = listOf(drawing.copy(file = files[1].source), thumbnail.copy(file = files[2].source)))
        UploadGateway(Unanswered, Answered(202, CREATED)).use { gateway ->
            val (reports, created) = reported(gateway, sent)
            gateway.sentTwiceAsOne()
            assertEquals(UploadProgressStarted(totalBytes = size), reports.first())
            assertEquals(UploadProgressFinished(resourceId = created.getOrThrow().resourceId), reports.last())
            val progress = reports.filterIsInstance<UploadProgressProgress>()
            assertEquals(setOf<Long?>(size), progress.map { it.totalBytes }.toSet())
            assertEquals(progress.map { it.bytesUploaded }.distinct().sorted(), progress.map { it.bytesUploaded }, "a count was said twice, or went back")
            assertEquals(size, progress.last().bytesUploaded)
            files.forEach { it.openedAndClosed(2) }
        }
    }

    @Test
    fun anUploadOfSeveralFilesOneOfWhichStatesNoLengthReportsNoSizeAndIsSentChunked() = runBlocking {
        val unsized = Counted(strokes, stated = false)
        UploadGateway(Answered(202, CREATED)).use { gateway ->
            val (reports, _) = reported(gateway, request.copy(representations = listOf(drawing.copy(file = unsized.source), thumbnail)))
            val attempt = gateway.attempts.single()
            assertNull(attempt.length)
            assertArrayEquals(strokes, attempt.files()[1].bytes)
            assertEquals(UploadProgressStarted(totalBytes = null), reports.first())
            val progress = reports.filterIsInstance<UploadProgressProgress>()
            assertEquals(setOf<Long?>(null), progress.map { it.totalBytes }.toSet())
            assertEquals(words.size.toLong() + strokes.size + small.size, progress.last().bytesUploaded)
            unsized.openedAndClosed(1)
        }
    }

    @Test
    fun anUploadOneOfWhoseFurtherFilesFailsToBeReadFailsAsAnErrorOfItsSourceAndClosesEveryFile() = runBlocking {
        val display = Counted(words, stated = true)
        val last = Counted(small, stated = true)
        val broken = IOException("the disk went away")
        val failing = Failing(strokes, broken, null)
        val (failed, reported, _) = sourceFailure(display.source, listOf(drawing.copy(file = failing.source), thumbnail.copy(file = last.source)))
        assertEquals(TransportErrorCode.Error, failed.reason)
        assertEquals(broken, failed.cause)
        assertEquals(failed, reported)
        display.openedAndClosed(1)
        last.openedAndClosed(1)
        assertEquals(1, failing.opened.get(), "how often the source was opened")
        assertEquals(1, failing.closed.get(), "how often an opening was closed")
    }

    @Test
    fun anUploadOneOfWhoseFurtherFilesCannotBeOpenedFailsAsAnErrorOfItsSourceIsNotSentAndClosesTheFilesBeforeIt() = runBlocking {
        val display = Counted(words, stated = true)
        val refused = IOException("no such file")
        val (failed, reported, attempts) = sourceFailure(display.source, listOf(drawing.copy(file = ByteSource.Produced({ throw refused }, 9))))
        assertEquals(TransportErrorCode.Error, failed.reason)
        assertEquals(refused, failed.cause)
        assertEquals(failed, reported)
        assertEquals(0, attempts)
        display.openedAndClosed(1)
    }

    @Test
    fun anUploadOneOfWhoseFurtherHeldFilesIsMissingBeginsStatingNoSizeIsNotSentAndClosesTheFilesBeforeIt() = runBlocking {
        val (held, _) = heldFile(directory.resolve("display.bin"), PIECE)
        val missing = drawing.copy(file = ByteSource.Held(directory.resolve("missing.bin")))
        UploadGateway(Answered(202, CREATED)).use { gateway ->
            val (reports, created) = reported(gateway, request.copy(file = held, representations = listOf(missing)))
            val failed = created.exceptionOrNull() as TransportError
            assertEquals(TransportErrorCode.Error, failed.reason)
            assertTrue(failed.cause is NoSuchFileException, "its cause is ${failed.cause}")
            assertEquals(listOf<UploadProgress>(UploadProgressStarted(totalBytes = null)), reports)
            assertEquals(0, gateway.attempts.size)
            assertEquals(0, openings(held.path), "a held file left open")
        }
    }

    @Test
    fun aFurtherFileIsSentToItsResourceReportsAsAnUploadDoesAndGivesTheRepresentationItIsAnsweredWith() = runBlocking {
        UploadGateway(Answered(202, ADDED)).use { gateway ->
            val (reports, answer) = through(gateway) { content ->
                content.putRepresentation(RESOURCE, drawing).use { upload -> upload.progress.toList() to upload.await() }
            }
            val attempt = gateway.attempts.single()
            assertEquals("POST /resources/res-1/representations", attempt.asked)
            assertNotNull(attempt.key)
            assertEquals(attempt.body.size.toString(), attempt.length)
            assertEquals(mapOf("format" to "application/vnd.apple.drawing", "rel" to "source", "storageUri" to "file://art/sketch.drawing"), attempt.fields())
            val file = attempt.files().single()
            assertEquals(listOf("file", "sketch.drawing", "application/vnd.apple.drawing"), listOf(file.name, file.filename, file.format))
            assertArrayEquals(strokes, file.bytes)
            assertEquals(
                Representation(
                    mediaType = "application/vnd.apple.drawing",
                    storageUri = "file://held/first.drawing",
                    byteSize = 262,
                    checksum = CHECKSUM,
                    rel = RepresentationRel.Other,
                ),
                answer.representation,
            )
            val size = strokes.size.toLong()
            assertEquals(
                listOf(UploadProgressStarted(totalBytes = size), UploadProgressProgress(bytesUploaded = size, totalBytes = size), UploadProgressFinished(resourceId = RESOURCE)),
                reports,
            )
        }
    }

    @Test
    fun aFurtherFileThatGotNoAnswerIsSentOnceMoreUnderItsKey() = runBlocking {
        val counted = Counted(strokes, stated = true)
        UploadGateway(Unanswered, Answered(202, ADDED)).use { gateway ->
            assertEquals(RepresentationRel.Other, added(gateway, drawing.copy(file = counted.source)).representation.rel)
            gateway.sentTwiceAsOne()
            counted.openedAndClosed(2)
        }
    }

    @Test
    fun aFurtherFileIsSentAgainUnderItsKeyWithARenewedCredential() = runBlocking {
        UploadGateway(Answered(401, """{"error":"expired"}"""), Answered(202, ADDED)).use { gateway ->
            assertEquals(RepresentationRel.Other, added(gateway, refresher = renewed).representation.rel)
            gateway.sentTwiceAsOne()
        }
    }

    /**
     * An anchored text goes where any file added to a resource does. Its caller
     * names no place and no type for it: its file is named by what it is of its
     * resource.
     */
    @Test
    fun anAnchoredTextIsSentToItsResourcesRepresentations() = runBlocking {
        val what = listOf("format" to "application/vnd.xynolog.anchored-text+json", "rel" to "anchored-text", "contentChecksum" to "cccc")
        val more = listOf("replaces" to "aaaa", "jobId" to "job-1", "attempt" to "2", "language" to "es", "instrument" to WRITTEN)
        for ((sent, stated) in listOf(wholeText to what + more, leastText to what, leastText.copy(language = "") to what)) {
            UploadGateway(Answered(202, ADDED)).use { gateway ->
                val answer = textAdded(gateway, sent)
                assertEquals(CHECKSUM, answer.representation.checksum)
                val attempt = gateway.attempts.single()
                assertEquals("POST /resources/res-1/representations", attempt.asked)
                assertNotNull(attempt.key)
                assertEquals(stated, attempt.fields().toList())
                val file = attempt.parts().last()
                assertEquals(listOf("file", "anchored-text", "application/vnd.xynolog.anchored-text+json"), listOf(file.name, file.filename, file.format))
                assertArrayEquals(packed, file.bytes)
            }
        }
    }

    @Test
    fun aMessageIsPutToItsTurnUnderNoKeyWithWhatIsStatedOfItBeforeItsFileAndGivesTheResourceItIs() = runBlocking {
        UploadGateway(Answered(202, CREATED)).use { gateway ->
            val (reports, made) = through(gateway) { content ->
                content.putMessage(CONVERSATION, ANSWER, answer).use { upload -> upload.progress.toList() to upload.await() }
            }
            val attempt = gateway.attempts.single()
            assertEquals("PUT /conversations/c-1/turns/t-2", attempt.asked)
            assertNull(attempt.key)
            assertEquals(attempt.body.size.toString(), attempt.length)
            assertEquals(
                mapOf("name" to "In the hills", "format" to "text/markdown", "priorTurnId" to "t-1", "runId" to "run-1", "instrument" to WRITTEN),
                attempt.fields(),
            )
            val file = attempt.parts().last()
            assertEquals(listOf("file", "In the hills", "text/markdown"), listOf(file.name, file.filename, file.format))
            assertArrayEquals(words, file.bytes)
            assertEquals(ResourceId("res-2"), made.resourceId)
            val size = words.size.toLong()
            assertEquals(
                listOf(UploadProgressStarted(totalBytes = size), UploadProgressProgress(bytesUploaded = size, totalBytes = size), UploadProgressFinished(resourceId = made.resourceId)),
                reports,
            )
        }
    }

    @Test
    fun aMessageThatWasAnswered503OrGotNoAnswerIsSentOnceMoreToItsTurnUnderNoKey() = runBlocking {
        for (failed in listOf(Answered(503, """{"error":"not now"}"""), Unanswered)) {
            UploadGateway(failed, Answered(202, CREATED)).use { gateway ->
                assertEquals(ResourceId("res-2"), put(gateway).resourceId)
                gateway.sentTwiceUnderNoKey()
            }
        }
    }

    @Test
    fun aMessageIsSentAgainToItsTurnUnderNoKeyWithARenewedCredential() = runBlocking {
        UploadGateway(Answered(401, """{"error":"expired"}"""), Answered(202, CREATED)).use { gateway ->
            assertEquals(ResourceId("res-2"), put(gateway, refresher = renewed).resourceId)
            gateway.sentTwiceUnderNoKey()
        }
    }

    @Test
    fun aGivenTextIsPostedUnderNoKeyAsWhichTextItIsAndThenItsFileInThatTextsFormat() = runBlocking {
        UploadGateway(*Array(GivenTextKind.entries.size) { Answered(202, CREATED) }).use { gateway ->
            for (kind in GivenTextKind.entries) assertEquals(ResourceId("res-2"), given(gateway, instructions.copy(madeAs = kind)).resourceId)
            assertEquals(List(GivenTextKind.entries.size) { "POST /given-texts" to null }, gateway.attempts.map { it.asked to it.key })
            assertEquals(
                listOf(
                    listOf("instructions", "file", "instructions", "text/plain"),
                    listOf("tool-definitions", "file", "tool-definitions", "application/json"),
                ),
                gateway.attempts.map { attempt -> attempt.parts().last().let { listOf(attempt.fields()["madeAs"], it.name, it.filename, it.format) } },
            )
            for (attempt in gateway.attempts) assertArrayEquals(words, attempt.files().single().bytes)
        }
    }

    @Test
    fun aGivenTextThatWasAnswered503OrGotNoAnswerIsNotSentAgain() = runBlocking {
        for (failed in listOf(Answered(503, """{"error":"not now"}"""), Unanswered)) {
            UploadGateway(failed, Answered(202, CREATED)).use { gateway ->
                val failure = runCatching { given(gateway) }.exceptionOrNull()
                assertEquals(TransportErrorCode.Unavailable, (failure as? TransportError)?.reason, "it ended with $failure")
                assertEquals(1, gateway.attempts.size)
            }
        }
    }

    @Test
    fun aGivenTextIsSentAgainUnderNoKeyWithARenewedCredential() = runBlocking {
        UploadGateway(Answered(401, """{"error":"expired"}"""), Answered(202, CREATED)).use { gateway ->
            assertEquals(ResourceId("res-2"), given(gateway, refresher = renewed).resourceId)
            gateway.sentTwiceUnderNoKey()
        }
    }

    @Test
    fun aConversationAndARunOverItAreReadWhereTheirIdsSayAndOneTheGatewayLacksIsNotFound() = runBlocking {
        val lacking = Answered(404, """{"error":"no such conversation"}""")
        UploadGateway(Answered(200, A_CONVERSATION), Answered(200, A_RUN), lacking, lacking).use { gateway ->
            HttpTransport(gateway.origin, MutableStateFlow("token"), emptyList(), TransportTiming()).use { transport ->
                val failures = transport.failures()
                HttpContentTransport(transport).use { content ->
                    withTimeout(10_000) {
                        assertEquals(wireJson.decodeFromJsonElement(Conversation.serializer(), jsonOf(A_CONVERSATION)), content.getConversation(CONVERSATION))
                        assertEquals(wireJson.decodeFromJsonElement(ConversationRunDetail.serializer(), jsonOf(A_RUN)), content.getConversationRun(CONVERSATION, RUN))
                        val missing = listOf(runCatching { content.getConversation(CONVERSATION) }, runCatching { content.getConversationRun(CONVERSATION, RUN) }).map { it.exceptionOrNull() }
                        assertEquals(List(2) { TransportErrorCode.NotFound to 404 }, missing.map { (it as? TransportError)?.let { failed -> failed.reason to failed.status } }, "they ended with $missing")
                        assertEquals(missing, failures.firstOf(2))
                    }
                }
            }
            val (conversation, run) = "GET /conversations/c-1" to "GET /conversations/c-1/runs/run-1"
            assertEquals(listOf(conversation, run, conversation, run), gateway.attempts.map { it.asked })
        }
    }

    @Test
    fun aFurtherFilesFilenameIsTheLastSegmentOfWhereItGoesAndWritesNothingElseInItsPartsHead() = runBlocking {
        UploadGateway(Answered(202, CREATED), *Array(FILENAMES.size) { Answered(202, ADDED) }).use { gateway ->
            uploaded(gateway, request.copy(representations = FILENAMES.map { (storageUri, _) -> thumbnail.copy(storageUri = storageUri) }))
            for ((storageUri, _) in FILENAMES) added(gateway, thumbnail.copy(storageUri = storageUri))

            /** The head of a part `name` that states `filename`, of a [thumbnail]. */
            fun head(name: String, filename: String) = "\r\nContent-Disposition: form-data; name=\"$name\"; filename=\"$filename\"\r\nContent-Type: image/png"
            assertEquals(FILENAMES.map { (_, filename) -> head("representation", filename) }, gateway.attempts.first().files().drop(1).map { it.head })
            assertEquals(FILENAMES.map { (_, filename) -> listOf(head("file", filename)) }, gateway.attempts.drop(1).map { attempt -> attempt.files().map { it.head } })
        }
    }

    @Test
    fun aFileWhoseFormatHoldsALineBreakIsRefusedAsAnErrorAndNeitherOpenedNorSent() = runBlocking {
        for (format in BROKEN_FORMATS) {
            val display = Counted(words, stated = true)
            val further = Counted(small, stated = true)
            val beside = thumbnail.copy(file = further.source)
            UploadGateway().use { gateway ->
                through(gateway) { content ->
                    val uploads = listOf(
                        content.putBinary(request.copy(file = display.source, format = format, representations = listOf(beside))),
                        content.putBinary(request.copy(file = display.source, representations = listOf(beside.copy(format = format)))),
                        content.putRepresentation(RESOURCE, beside.copy(format = format)),
                        content.putMessage(CONVERSATION, ANSWER, question.copy(file = display.source, format = format)),
                    )
                    for (upload in uploads) {
                        val (reports, answer) = upload.use { it.progress.toList() to runCatching { it.await() } }
                        val refused = answer.exceptionOrNull()
                        assertTrue(refused is TransportError, "it ended with $answer")
                        assertEquals(TransportErrorCode.Error, (refused as TransportError).reason)
                        assertEquals("the format of an upload's file holds a line break: ${JsonPrimitive(format)}", refused.message)
                        assertEquals(emptyList<UploadProgress>(), reports)
                    }
                }
                assertEquals(0, gateway.attempts.size)
            }
            display.openedAndClosed(0)
            further.openedAndClosed(0)
        }
    }

    @Test
    fun aReadGivenAChecksumAsksForTheRepresentationThatHasItAndOneGivenNoneForTheDisplay() = runBlocking {
        UploadGateway(*Array(4) { Answered(200, "the words") }).use { gateway ->
            val read = through(gateway) { content ->
                listOf(
                    content.getBinary(RESOURCE).data.value,
                    content.getBinary(RESOURCE, "sha256:9f86 d081").data.value,
                    content.getBinaryStream(RESOURCE).stream.toList().reduce(ByteArray::plus),
                    content.getBinaryStream(RESOURCE, "sha256:9f86 d081").stream.toList().reduce(ByteArray::plus),
                )
            }
            read.forEach { assertArrayEquals(words, it) }
            val display = "GET /resources/res-1"
            val byChecksum = "GET /resources/res-1?checksum=sha256%3A9f86%20d081"
            assertEquals(listOf(display, byChecksum, display, byChecksum), gateway.attempts.map { it.asked })
        }
    }

    /** What a read of [RESOURCE]'s anchored text gives where the gateway answers `answer`, and each failure reported meanwhile. */
    private fun textRead(answer: Answered): Pair<Result<AnchoredTextAnswer>, List<TransportError>> = runBlocking {
        UploadGateway(answer).use { gateway ->
            HttpTransport(gateway.origin, MutableStateFlow("token"), emptyList(), TransportTiming()).use { transport ->
                val failures = transport.failures()
                val read = HttpContentTransport(transport).use { content -> runCatching { withTimeout(10_000) { content.getAnchoredText(RESOURCE) } } }
                transport.close()
                assertEquals(listOf("GET /resources/res-1" to READING), gateway.attempts.map { it.asked to it.accept })
                read to withTimeout(5_000) { failures.toList() }
            }
        }
    }

    @Test
    fun anAnchoredTextIsOneRequestForItsMediaTypeAndWhyThereIsNoneIsAnAnswerAndNoFailure() {
        val answers = mapOf(
            Answered(200, """{"declined":"no-text-layer"}""") to ExtractionDeclined(declined = ExtractionDeclinedReason.NoTextLayer),
            Answered(406, """{"error":"None was made of what it holds now","code":"not-yet"}""") to AnchoredTextAbsent(AnchoredTextAbsentKind.NotYet),
            Answered(406, """{"error":"It is an image","code":"no-such-type"}""") to AnchoredTextAbsent(AnchoredTextAbsentKind.NoMap),
            Answered(404, """{"error":"It shows nothing","code":"representation"}""") to AnchoredTextAbsent(AnchoredTextAbsentKind.NoMap),
        )
        for ((answer, text) in answers) {
            val (read, reported) = textRead(answer)
            assertEquals(text, read.getOrThrow())
            assertEquals(emptyList<TransportError>(), reported, answer.body)
        }
    }

    @Test
    fun anAnswerThatDoesNotSayThereIsNoAnchoredTextIsAFailureAndIsReported() {
        val answers = mapOf(
            Answered(404, """{"error":"Nobody has it","code":"resource"}""") to TransportErrorCode.NotFound,
            Answered(404, "no such page") to TransportErrorCode.NotFound,
            Answered(404, """{"error":"No such page"}""") to TransportErrorCode.NotFound,
            Answered(404, """{"error":"No such page","code":"not-yet"}""") to TransportErrorCode.NotFound,
            Answered(406, """{"error":"Not acceptable"}""") to TransportErrorCode.Error,
            Answered(403, """{"error":"Not yours","code":"representation"}""") to TransportErrorCode.Forbidden,
            Answered(200, "no text at all") to TransportErrorCode.Error,
        )
        for ((answer, code) in answers) {
            val (read, reported) = textRead(answer)
            val failure = assertInstanceOf(TransportError::class.java, read.exceptionOrNull(), answer.body)
            assertEquals(code, failure.reason, answer.body)
            assertEquals(listOf(failure), reported, answer.body)
        }
    }

    @Test
    fun aDescriptionIsAskedForByItsMediaTypeAtTheResourcesOwnAddress() = runBlocking {
        val described = """{"resource":{"@context":"https://schema.org/","@id":"res-1","name":"A page","representations":[]},"annotations":[]}"""
        UploadGateway(Answered(200, described)).use { gateway ->
            assertEquals("A page", through(gateway) { content -> content.getResourceGraph(RESOURCE) }.resource.name)
            assertEquals(listOf("GET /resources/res-1" to "application/ld+json"), gateway.attempts.map { it.asked to it.accept })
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
    fun anUploadsInstrumentIsSentAsItsJsonTextThoughItNamesNothingAndNoneWhenItStatesNone() = runBlocking {
        UploadGateway(Answered(202, CREATED), Answered(202, CREATED), Answered(202, CREATED)).use { gateway ->
            uploaded(gateway, request.copy(instrument = written))
            uploaded(gateway, request.copy(instrument = emptyList()))
            uploaded(gateway)
            assertEquals(listOf(WRITTEN, "[]", null), gateway.attempts.map { it.fields()["instrument"] })
        }
    }

    @Test
    fun aFurtherFilesInstrumentIsItsOwnAndSentWithWhatElseIsStatedOfIt() = runBlocking {
        UploadGateway(Answered(202, CREATED), Answered(202, CREATED), Answered(202, ADDED), Answered(202, ADDED)).use { gateway ->
            uploaded(gateway, request.copy(instrument = written, representations = listOf(drawing.copy(instrument = drawn), drawing, thumbnail.copy(instrument = emptyList()))))
            uploaded(gateway, request.copy(representations = listOf(drawing.copy(instrument = drawn))))
            added(gateway, drawing.copy(instrument = drawn))
            added(gateway)
            val (each, further, alone, unstated) = gateway.attempts.map { it.fields() }
            fun ofFurtherFiles(fields: Map<String, String>) = jsonOf(fields.getValue("representationFields")).jsonArray.map { it.jsonObject["instrument"] }
            assertEquals(WRITTEN to listOf(JsonPrimitive(DRAWN), null, JsonPrimitive("[]")), each["instrument"] to ofFurtherFiles(each))
            assertEquals(null to listOf(JsonPrimitive(DRAWN)), further["instrument"] to ofFurtherFiles(further))
            assertEquals(DRAWN to null, alone["instrument"] to unstated["instrument"])
        }
    }

    @Test
    fun anInstrumentsSettingThatIsNotFiniteIsRefusedInTheCallersCallAndNothingIsSent() = runBlocking {
        UploadGateway().use { gateway ->
            through(gateway) { content ->
                for (number in listOf(Double.NaN, Double.POSITIVE_INFINITY, Double.NEGATIVE_INFINITY)) {
                    val notFinite = listOf(Instrument(name = "gemma3:27b", settings = mapOf("temperature" to InstrumentSettingsValue.Number(number))))
                    val calls = listOf<() -> Any>(
                        { content.putBinary(request.copy(instrument = notFinite)) },
                        { content.putBinary(request.copy(representations = listOf(drawing.copy(instrument = notFinite)))) },
                        { content.putRepresentation(RESOURCE, drawing.copy(instrument = notFinite)) },
                        { content.putMessage(CONVERSATION, ANSWER, question.copy(instrument = notFinite)) },
                    )
                    for (call in calls) assertEquals("$number is no JSON number", assertThrows(SerializationException::class.java) { call() }.message)
                }
            }
            assertEquals(0, gateway.attempts.size)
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

    /** What an upload of `source`, and of `further` files, through a gateway that would take it failed with, the failure the transport reported, and how many attempts at it the gateway read. */
    private suspend fun sourceFailure(source: ByteSource, further: List<PutRepresentationRequest>? = null): Triple<TransportError, XynologError, Int> =
        UploadGateway(Answered(202, CREATED), Answered(202, CREATED)).use { gateway ->
            HttpTransport(gateway.origin, MutableStateFlow("token"), emptyList(), TransportTiming()).use { transport ->
                val failures = transport.failures()
                HttpContentTransport(transport).use { content ->
                    val failed = withTimeout(10_000) {
                        content.putBinary(request.copy(file = source, representations = further)).use { upload -> runCatching { upload.await() }.exceptionOrNull() }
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
