@file:OptIn(kotlinx.coroutines.ExperimentalCoroutinesApi::class)

package xynolog.testing

import kotlinx.coroutines.async
import kotlinx.coroutines.flow.toList
import kotlinx.coroutines.launch
import kotlinx.coroutines.test.StandardTestDispatcher
import kotlinx.coroutines.test.TestScope
import kotlinx.coroutines.test.UnconfinedTestDispatcher
import kotlinx.coroutines.test.advanceTimeBy
import kotlinx.coroutines.test.runCurrent
import kotlinx.coroutines.test.runTest
import kotlinx.serialization.json.JsonElement
import kotlinx.serialization.json.JsonObject
import kotlinx.serialization.json.JsonPrimitive
import org.junit.jupiter.api.Assertions.assertEquals
import org.junit.jupiter.api.Assertions.assertFalse
import org.junit.jupiter.api.Assertions.assertNull
import org.junit.jupiter.api.Assertions.assertSame
import org.junit.jupiter.api.Assertions.assertTrue
import org.junit.jupiter.api.Test
import org.junit.jupiter.api.assertThrows
import org.junit.jupiter.api.io.TempDir
import xynolog.ClientTiming
import xynolog.Failing
import xynolog.bus.OPERATIONS
import xynolog.bus.Operations
import xynolog.bus.request
import xynolog.channels.BRIDGED_CHANNELS
import xynolog.channels.RESOURCE_SCOPED_CHANNELS
import xynolog.errors.BusRequestError
import xynolog.errors.BusRequestErrorCode
import xynolog.errors.TransportError
import xynolog.errors.TransportErrorCode
import xynolog.identifiers.ConversationId
import xynolog.identifiers.ResourceId
import xynolog.identifiers.RunId
import xynolog.identifiers.TurnId
import xynolog.resources.checksumOf
import xynolog.services.ServiceTexts
import xynolog.transport.Carried
import xynolog.transport.Frame
import xynolog.transport.Refused
import xynolog.types.AddedRepresentationRole
import xynolog.types.Binary
import xynolog.types.ByteSource
import xynolog.types.ConnectionState
import xynolog.types.Conversation
import xynolog.types.ConversationRunDetail
import xynolog.types.ExtractionDeclined
import xynolog.types.ExtractionDeclinedReason
import xynolog.types.FrameRefusal
import xynolog.types.FrameRefusalReason
import xynolog.types.GivenTextKind
import xynolog.types.Instrument
import xynolog.types.MediaUrl
import xynolog.types.PutAnchoredTextRequest
import xynolog.types.PutBinaryRequest
import xynolog.types.PutGivenTextRequest
import xynolog.types.PutMessageRequest
import xynolog.types.PutRepresentationRequest
import xynolog.types.Representation
import xynolog.types.RepresentationRel
import xynolog.types.ResourceRepresentation
import xynolog.types.UploadProgress
import xynolog.types.UploadProgressFinished
import xynolog.types.UploadProgressProgress
import xynolog.types.UploadProgressStarted
import xynolog.types.byteSourceOf
import xynolog.types.wireJson
import java.io.IOException
import java.nio.file.Files
import java.nio.file.Path
import java.util.concurrent.atomic.AtomicInteger
import kotlin.time.Duration.Companion.seconds

private fun obj(vararg pairs: Pair<String, JsonElement>): JsonObject = JsonObject(mapOf(*pairs))

private fun text(value: String): JsonPrimitive = JsonPrimitive(value)

private val RESOURCE = ResourceId("res-1")

private val WORDS = "the words".toByteArray()

private val STROKES = "strokes".toByteArray()

private val DRAWING =
    PutRepresentationRequest(file = byteSourceOf(STROKES), format = "application/vnd.apple.drawing", rel = AddedRepresentationRole.Source, storageUri = "file://sketch.drawing")

private val CONVERSATION = ConversationId("c-1")
private val TURN = TurnId("t-1")
private val RUN = RunId("run-1")

private val ASKED = PutMessageRequest(name = "Asked", file = byteSourceOf(WORDS), format = "text/markdown")

/** The SHA-256 of [WORDS], and of [STROKES]. */
private const val WORDS_CHECKSUM = "6ad71a0b2081adc8a0730fab6c56be70cdf99fac2a7e27aa8ff5d49a92490abf"
private const val STROKES_CHECKSUM = "1cf43c8d781b5d6181bc9f1bb074437e3a75d952be8c46578a1a726f202ad585"

/** Two anchored texts, each the smallest there is. */
private const val NO_TEXT_LAYER = """{"declined":"no-text-layer"}"""
private const val ENCRYPTED = """{"declined":"encrypted"}"""

/** The checksum a representation of a file that holds `text` states. */
private fun sumOf(text: String): String = checksumOf(text.toByteArray())

/** `packed` as an anchored text read from the bytes that hold `of`. */
private fun textOf(packed: String, of: String) = PutAnchoredTextRequest(file = byteSourceOf(packed.toByteArray()), contentChecksum = sumOf(of))

private fun InMemoryContent.seedPdf() = seed(RESOURCE, ResourceRepresentation(data = Binary("a PDF".toByteArray()), contentType = "application/pdf"))

/** A transport whose replies arrive on the test's clock. */
private fun TestScope.faulty(channels: Collection<String>, schedule: List<FaultAction> = emptyList(), respond: Respond = REFUSE_UNSCRIPTED): FaultyTransport =
    FaultyTransport(channels, schedule, respond, StandardTestDispatcher(testScheduler))

/** A request of the kb's description, as a client asks it. */
private suspend fun asked(transport: FaultyTransport, timeoutMs: Long = 1_000): JsonObject =
    request(transport, Operations.BROWSE_KB_REQUESTED, obj(), timeoutMs)

/** What a consumer's tests are built on, held to what they say of themselves. */
class DoublesTest {
    @Test
    fun aRequestIsAnsweredWithWhatWasQueuedForItsOperationOneEachInOrder() = runTest(timeout = 10.seconds) {
        val transport = faulty(BRIDGED_CHANNELS)
        transport.queueReply("browse:kb-requested", listOf(obj("name" to text("first")), obj("name" to text("second"))))
        assertEquals(obj("response" to obj("name" to text("first"))), asked(transport))
        assertEquals(obj("response" to obj("name" to text("second"))), asked(transport))
        transport.close()
    }

    @Test
    fun aRequestNothingWasScriptedForIsRefusedByNameAndIsStillOnRecord() = runTest(timeout = 10.seconds) {
        val transport = faulty(BRIDGED_CHANNELS)
        val refused = assertThrows<TransportError> { asked(transport) }
        assertTrue(refused.message.contains("\"browse:kb-requested\""), refused.message)
        assertEquals(listOf("browse:kb-requested"), transport.requestLog.map { it.channel })
        transport.close()
    }

    @Test
    fun whatNoQueuedResponseAnswersTheTransportsOwnGatewayDoes() = runTest(timeout = 10.seconds) {
        val transport = faulty(BRIDGED_CHANNELS, respond = { operation, _ -> obj("asked" to text(operation)) })
        transport.queueReply("browse:kb-requested", listOf(null))
        assertEquals(obj(), asked(transport), "a queued reply that carries none")
        assertEquals(obj("response" to obj("asked" to text("browse:kb-requested"))), asked(transport))
        transport.close()
    }

    @Test
    fun eachRequestInTurnMeetsTheNextActionOfTheScheduleAndTheScheduleComesRoundAgain() = runTest(timeout = 10.seconds) {
        val transport = faulty(BRIDGED_CHANNELS, schedule = listOf(Deliver, DropReply, Delay(50), RejectEmit), respond = { _, _ -> obj() })
        asked(transport)
        assertEquals(BusRequestErrorCode.Timeout, assertThrows<BusRequestError> { asked(transport, timeoutMs = 100) }.reason)
        val delayed = async { asked(transport) }
        advanceTimeBy(49)
        runCurrent()
        assertFalse(delayed.isCompleted)
        advanceTimeBy(2)
        runCurrent()
        assertTrue(delayed.isCompleted)
        assertThrows<TransportError> { asked(transport) }
        asked(transport)
        assertEquals(listOf(Deliver, DropReply, Delay(50), RejectEmit, Deliver), transport.requestLog.map { it.action })
        transport.close()
    }

    @Test
    fun aDuplicatedReplyIsDeliveredTwice() = runTest(timeout = 10.seconds) {
        val transport = faulty(BRIDGED_CHANNELS, schedule = listOf(DuplicateReply), respond = { _, _ -> obj() })
        val replies = mutableListOf<Carried>()
        launch { transport.frames("browse:kb-result").collect { replies += it } }
        runCurrent()
        asked(transport)
        runCurrent()
        assertEquals(2, replies.size)
        transport.close()
    }

    /** A waiter no dispatcher carries runs on within the call that answers it, so it says what it has to before that call does anything more. */
    @Test
    fun aClientsBusIsGivenAReplyOrItsRefusalBeforeTheRequestThatAwaitsIt() = runTest(timeout = 10.seconds) {
        val channel = "match:search-failed"
        val refusal = FrameRefusal(channel = channel, member = "payload", reason = FrameRefusalReason.Malformed, correlationId = "asked-1")
        for (given in listOf(Frame(channel, obj(), "asked-1"), Refused(refusal))) {
            val transport = faulty(listOf(channel))
            val order = mutableListOf<String>()
            transport.bridgeInto { order += "the bus" }
            launch(UnconfinedTestDispatcher(testScheduler)) {
                assertEquals(given, transport.trackReply("asked-1", listOf(channel)).use { it.frame() })
                order += "the request"
            }
            transport.deliver(given)
            assertEquals(listOf("the bus", "the request"), order)
            transport.close()
        }
    }

    @Test
    fun aRequestTheGatewayRefusesIsAnsweredOnItsFailureChannelBeforeAnythingQueued() = runTest(timeout = 10.seconds) {
        val transport = faulty(BRIDGED_CHANNELS)
        transport.queueReply("browse:kb-requested", listOf(obj()))
        transport.refuseWhen { _, _ -> obj("code" to text("not-found"), "message" to text("no such kb")) }
        val refused = assertThrows<BusRequestError> { asked(transport) }
        assertEquals(BusRequestErrorCode.NotFound to "no such kb", refused.reason to refused.message)
        transport.close()
    }

    @Test
    fun aReplyThatNamesWhatItAnswersForNamesWhatItsRequestNamed() = runTest(timeout = 10.seconds) {
        val operation = OPERATIONS.values.first { it.replyNames.isNotEmpty() }
        val transport = faulty(BRIDGED_CHANNELS, respond = { _, _ -> obj() })
        val sent = JsonObject(operation.replyNames.associateWith { text("ref-1") } + ("other" to text("x")))
        val answered = request(transport, operation, sent, 1_000)
        assertEquals(JsonObject(operation.replyNames.associateWith { text("ref-1") } + ("response" to obj())), answered)
        transport.close()
    }

    @Test
    fun whatIsOnlySentIsDeliveredToWhoeverListensAndIntoAClientsBus() = runTest(timeout = 10.seconds) {
        val transport = faulty(BRIDGED_CHANNELS)
        val heard = mutableListOf<Carried>()
        launch { transport.frames("beckon:sparkle").collect { heard += it } }
        runCurrent()
        transport.emit("beckon:sparkle", obj("annotationId" to text("ann-1")), null, null)
        runCurrent()
        assertEquals(listOf("beckon:sparkle"), heard.map { it.channel })
        assertEquals(emptyList<RequestLogEntry>(), transport.requestLog, "what is only sent is no request")
        assertEquals(listOf("beckon:sparkle"), transport.emitted.map { it.channel })
        transport.close()
    }

    @Test
    fun theLogHoldsEachRequestAsItWasSentAndARequestMadeAgainUnderOneKey() {
        assertEquals(retryKeyOf("job:claim", obj("b" to text("2"), "a" to text("1"))), retryKeyOf("job:claim", obj("a" to text("1"), "_userId" to text("u"), "b" to text("2"))))
        assertFalse(retryKeyOf("job:claim", obj("a" to text("1"))) == retryKeyOf("job:claim", obj("a" to text("2"))))
    }

    @Test
    fun aTestSaysWhatTheWireDoesItsStateItsFailuresAndWhatItCarries() = runTest(timeout = 10.seconds) {
        val transport = faulty(BRIDGED_CHANNELS)
        val states = mutableListOf<ConnectionState>()
        launch { transport.state.collect { states += it } }
        val failures = mutableListOf<String>()
        launch { transport.failures().collect { failures += it.message } }
        runCurrent()
        transport.setState(ConnectionState.Reconnecting)
        transport.fail(TransportError(TransportErrorCode.Unavailable, "the gateway is down"))
        runCurrent()
        assertEquals(listOf(ConnectionState.Open, ConnectionState.Reconnecting), states)
        assertEquals(listOf("the gateway is down"), failures)
        transport.close()
    }

    @Test
    fun theHoldsOnEachResourcesScopeAreCounted() = runTest(timeout = 10.seconds) {
        val transport = faulty(BRIDGED_CHANNELS)
        val one = transport.subscribeToResource(RESOURCE)
        val other = transport.subscribeToResource(RESOURCE)
        assertEquals(2 to listOf(RESOURCE), transport.holds(RESOURCE) to transport.scopes)
        one.close()
        other.close()
        assertEquals(0 to emptyList<ResourceId>(), transport.holds(RESOURCE) to transport.scopes)
        transport.close()
    }

    @Test
    fun aTransportToldItsChannelsDeliversNoOther() = runTest(timeout = 10.seconds) {
        val transport = faulty(listOf("beckon:sparkle"))
        assertTrue(transport.isSubscribed("beckon:sparkle"))
        assertFalse(transport.isSubscribed("beckon:focus"))
        assertEquals(BusRequestErrorCode.Unsubscribed, assertThrows<BusRequestError> { transport.frames("beckon:focus") }.reason)
        transport.close()
    }

    @Test
    fun aFrameArrivesOnlyWhereTheStreamCarriesIt() = runTest(timeout = 10.seconds) {
        val scoped = RESOURCE_SCOPED_CHANNELS.first()
        val transport = faulty(listOf("beckon:sparkle"))
        val heard = mutableListOf<String>()
        transport.bridgeInto { heard += it.channel }
        transport.deliver(Frame("beckon:focus", obj()))
        transport.deliver(Frame(scoped, obj(), null, RESOURCE))
        assertEquals(emptyList<String>(), heard, "a channel the stream does not name, and a scope nobody holds")
        val hold = transport.subscribeToResource(RESOURCE)
        transport.deliver(Frame(scoped, obj(), null, RESOURCE))
        transport.deliver(Frame("beckon:sparkle", obj()))
        transport.deliver(Frame("beckon:sparkle", obj(), null, RESOURCE))
        assertEquals(listOf(scoped, "beckon:sparkle"), heard, "a held scope carries only what a scope carries")
        hold.close()
        transport.deliver(Frame(scoped, obj(), null, RESOURCE))
        assertEquals(listOf(scoped, "beckon:sparkle"), heard, "a scope let go of carries nothing more")
        transport.close()
    }

    @Test
    fun aClosedTransportHasEndedEverythingAndDoesNothingMore() = runTest(timeout = 10.seconds) {
        val transport = faulty(BRIDGED_CHANNELS)
        val states = async { transport.state.toList() }
        runCurrent()
        transport.close()
        runCurrent()
        assertEquals(ConnectionState.Closed, states.await().last())
        assertNull(transport.emit("beckon:sparkle", obj(), null, null))
        assertEquals(emptyList<Frame>(), transport.emitted)
    }

    @Test
    fun aTransportThatClosesTellsEveryRequestThatWaitsWhateverTheFirstToldThenDoes() = runTest(timeout = 10.seconds) {
        val transport = faulty(BRIDGED_CHANNELS)
        val told = mutableListOf<Carried?>()
        repeat(2) { n ->
            launch(UnconfinedTestDispatcher(testScheduler)) {
                told += transport.trackReply("asked-$n", listOf("browse:kb-result")).use { it.frame() }
            }
        }
        transport.close()
        assertEquals(listOf(null, null), told)
    }

    @Test
    fun aTransportThatClosesEndsEveryListenersFramesWhateverTheFirstEndedThenDoes() = runTest(timeout = 10.seconds) {
        val transport = faulty(BRIDGED_CHANNELS)
        val (one, other, later) = BRIDGED_CHANNELS.toList()
        val ended = mutableListOf<String>()
        for (channel in listOf(one, other)) {
            launch(UnconfinedTestDispatcher(testScheduler)) {
                transport.frames(channel).collect {}
                transport.frames(later).collect {}
                ended += channel
            }
        }
        transport.close()
        assertEquals(listOf(one, other), ended)
    }

    @Test
    fun contentInMemoryGivenASourceThatStatesNoLengthKeepsItsBytesAndReportsNoSize() = runTest(timeout = 10.seconds) {
        val content = InMemoryContent()
        val unsized = ByteSource.Produced({ "the words".byteInputStream() }, null)
        val upload = content.putBinary(PutBinaryRequest(name = "a.txt", file = unsized, format = "text/plain", storageUri = "file://a.txt"))
        val made = upload.await().resourceId
        assertEquals(
            listOf(UploadProgressStarted(totalBytes = null), UploadProgressProgress(bytesUploaded = 9, totalBytes = null), UploadProgressFinished(resourceId = made)),
            upload.progress.toList(),
        )
        assertEquals("the words", String(content.getBinary(made).data.value))
    }

    @Test
    fun contentInMemoryGivenAHeldFileKeepsItsBytesAndReportsItsSize(@TempDir directory: Path) = runTest(timeout = 10.seconds) {
        val file = Files.write(directory.resolve("a.txt"), "the words".toByteArray())
        val content = InMemoryContent()
        val upload = content.putBinary(PutBinaryRequest(name = "a.txt", file = ByteSource.Held(file), format = "text/plain", storageUri = "file://a.txt"))
        val made = upload.await().resourceId
        assertEquals(
            listOf(UploadProgressStarted(totalBytes = 9), UploadProgressProgress(bytesUploaded = 9, totalBytes = 9), UploadProgressFinished(resourceId = made)),
            upload.progress.toList(),
        )
        assertEquals("the words", String(content.getBinary(made).data.value))
    }

    @Test
    fun contentInMemoryGivenAMissingHeldFileBeginsStatingNoSizeAndFailsAsAnErrorOfItsSource(@TempDir directory: Path) = runTest(timeout = 10.seconds) {
        val content = InMemoryContent()
        val upload = content.putBinary(PutBinaryRequest(name = "a.txt", file = ByteSource.Held(directory.resolve("missing.txt")), format = "text/plain", storageUri = "file://a.txt"))
        val failed = assertThrows<TransportError> { upload.await() }
        assertEquals(TransportErrorCode.Error, failed.reason)
        assertEquals(listOf(UploadProgressStarted(totalBytes = null)), upload.progress.toList())
        assertTrue(content.calls.isEmpty())
    }

    @Test
    fun contentInMemoryGivenAHeldDirectoryBeginsStatingNoSizeAndFailsAsNoRegularFile(@TempDir directory: Path) = runTest(timeout = 10.seconds) {
        val content = InMemoryContent()
        val upload = content.putBinary(PutBinaryRequest(name = "a.txt", file = ByteSource.Held(directory), format = "text/plain", storageUri = "file://a.txt"))
        val failed = assertThrows<TransportError> { upload.await() }
        assertEquals(TransportErrorCode.Error, failed.reason)
        assertEquals("the upload's source could not be opened: it is not a regular file", failed.message)
        assertNull(failed.cause)
        assertEquals(listOf(UploadProgressStarted(totalBytes = null)), upload.progress.toList())
        assertTrue(content.calls.isEmpty())
    }

    @Test
    fun contentInMemoryKeepsWhatItIsGivenGivesItBackAndRefusesWhatNobodyStored() = runTest(timeout = 10.seconds) {
        val content = InMemoryContent()
        val upload = content.putBinary(PutBinaryRequest(name = "a.txt", file = byteSourceOf("the words".toByteArray()), format = "text/plain", storageUri = "file://a.txt"))
        val made = upload.await().resourceId
        assertEquals("test-content-1", made.value)
        assertEquals(
            listOf(UploadProgressStarted(totalBytes = 9), UploadProgressProgress(bytesUploaded = 9, totalBytes = 9), UploadProgressFinished(resourceId = made)),
            upload.progress.toList(),
        )
        assertEquals("the words", String(content.getBinary(made).data.value))
        content.seed(RESOURCE, ResourceRepresentation(data = Binary("seeded".toByteArray()), contentType = "text/plain"))
        assertEquals("seeded", String(content.getBinaryStream(RESOURCE).stream.toList().single()))
        val missing = assertThrows<TransportError> { content.getAnnotations(ResourceId("res-9")) }
        assertEquals(TransportErrorCode.NotFound, missing.reason)
        // Bytes nobody stored are not found, never read as none.
        assertEquals(TransportErrorCode.NotFound, assertThrows<TransportError> { content.getBinary(ResourceId("res-9")) }.reason)
        assertEquals(listOf(PutBinary::class, GetBinary::class, GetBinaryStream::class, GetAnnotations::class, GetBinary::class), content.calls.map { it::class })
    }

    @Test
    fun contentInMemoryKeepsAnUploadsFurtherFilesAndGivesEachBackByItsChecksum() = runTest(timeout = 10.seconds) {
        val content = InMemoryContent()
        val sent = PutBinaryRequest(name = "a.txt", file = byteSourceOf(WORDS), format = "text/plain", storageUri = "file://a.txt", representations = listOf(DRAWING))
        val upload = content.putBinary(sent)
        val made = upload.await().resourceId
        val size = WORDS.size.toLong() + STROKES.size
        assertEquals(
            listOf(UploadProgressStarted(totalBytes = size), UploadProgressProgress(bytesUploaded = size, totalBytes = size), UploadProgressFinished(resourceId = made)),
            upload.progress.toList(),
        )
        assertEquals("the words", String(content.getBinary(made).data.value))
        assertEquals("the words", String(content.getBinary(made, WORDS_CHECKSUM).data.value))
        val strokes = content.getBinary(made, STROKES_CHECKSUM)
        assertEquals("strokes" to DRAWING.format, String(strokes.data.value) to strokes.contentType)
        assertEquals("strokes", String(content.getBinaryStream(made, STROKES_CHECKSUM).stream.toList().single()))
        assertEquals(TransportErrorCode.NotFound, assertThrows<TransportError> { content.getBinary(made, "none has it") }.reason)
        assertEquals(
            listOf(
                PutBinary(sent),
                GetBinary(made, null),
                GetBinary(made, WORDS_CHECKSUM),
                GetBinary(made, STROKES_CHECKSUM),
                GetBinaryStream(made, STROKES_CHECKSUM),
                GetBinary(made, "none has it"),
            ),
            content.calls,
        )
    }

    @Test
    fun aClientsFurtherFileOfAResourceReportsAsItIsSentAndGivesTheRepresentationTheDoubleKept() = runTest(timeout = 10.seconds) {
        val made = TestClient(ClientTiming())
        made.content.seed(RESOURCE, ResourceRepresentation(data = Binary(WORDS), contentType = "text/plain"))
        val sent = DRAWING.copy(language = "en", instrument = listOf(Instrument(name = "Apple Pencil")))
        val upload = made.client.yield.representation(RESOURCE, sent)
        val size = STROKES.size.toLong()
        assertEquals(
            listOf(UploadProgressStarted(totalBytes = size), UploadProgressProgress(bytesUploaded = size, totalBytes = size), UploadProgressFinished(resourceId = RESOURCE)),
            upload.progress.toList(),
        )
        assertEquals(
            Representation(
                mediaType = "application/vnd.apple.drawing",
                storageUri = "file://sketch.drawing",
                byteSize = size,
                checksum = STROKES_CHECKSUM,
                language = "en",
                rel = RepresentationRel.Source,
                instrument = listOf(Instrument(name = "Apple Pencil")),
            ),
            upload.await().representation,
        )
        assertEquals("strokes", String(made.client.browse.resourceRepresentation(RESOURCE, STROKES_CHECKSUM).data.value))
        assertEquals("the words", String(made.client.browse.resourceRepresentation(RESOURCE).data.value))
        assertEquals(listOf(PutRepresentation(RESOURCE, sent), GetBinary(RESOURCE, STROKES_CHECKSUM), GetBinary(RESOURCE, null)), made.content.calls)
        made.client.close()
        made.transport.close()
    }

    /** A text of a PDF is one of the PDF's files, and what its description has as one of its representations. */
    @Test
    fun anAnchoredTextPutInMemoryIsDescribedAndOneSeededIsRead() = runTest(timeout = 10.seconds) {
        val made = TestClient(ClientTiming(), StandardTestDispatcher(testScheduler), testScheduler.timeSource)
        made.content.seedPdf()
        val sent = textOf(NO_TEXT_LAYER, "a PDF").copy(language = "en", instrument = listOf(Instrument(name = "a reader")))
        val answered = made.client.yield.anchoredText(RESOURCE, sent).await().representation
        // Nobody names where it is kept.
        assertEquals(
            Representation(
                mediaType = "application/vnd.xynolog.anchored-text+json",
                rel = RepresentationRel.AnchoredText,
                checksum = sumOf(NO_TEXT_LAYER),
                contentChecksum = sumOf("a PDF"),
                byteSize = NO_TEXT_LAYER.length.toLong(),
                language = "en",
                instrument = listOf(Instrument(name = "a reader")),
            ),
            answered,
        )
        assertEquals(listOf(PutAnchoredText(RESOURCE, sent)), made.content.calls)

        val held = made.content.representations(RESOURCE)
        assertEquals(listOf(RepresentationRel.Display, RepresentationRel.AnchoredText), held.map { it.rel })
        assertEquals(answered, held.last())
        // What is read as the resource's text is what a test seeded: the double unpacks nothing it was given.
        assertEquals(TransportErrorCode.NotFound, assertThrows<TransportError> { made.client.browse.resourceAnchoredText(RESOURCE) }.reason)
        val seeded = ExtractionDeclined(declined = ExtractionDeclinedReason.Encrypted)
        made.content.seedAnchoredText(RESOURCE, seeded)
        assertEquals(seeded, made.client.browse.resourceAnchoredText(RESOURCE))
        assertEquals(List(2) { GetAnchoredText(RESOURCE) }, made.content.calls.drop(1))
        made.client.close()
        made.transport.close()
    }

    /**
     * The bytes of a display have at most one text. Another takes its place
     * where the upload names the one that is there, and one sent again is there
     * already, whatever it names.
     */
    @Test
    fun anAnchoredTextInMemoryTakesThePlaceOfTheOneItNamesAlone() = runTest(timeout = 10.seconds) {
        val content = InMemoryContent()
        content.seedPdf()
        suspend fun put(packed: String, replaces: String?) = content.putAnchoredText(RESOURCE, textOf(packed, "a PDF").copy(replaces = replaces)).await().representation
        val first = put(NO_TEXT_LAYER, null)
        for (replaces in listOf(null, sumOf("never there"))) {
            val refused = assertThrows<TransportError> { put(ENCRYPTED, replaces) }
            assertEquals(
                Triple(TransportErrorCode.Conflict, 409, ServiceTexts.archivistMessagesHttpRepresentationTextReplaced(sumOf(NO_TEXT_LAYER))),
                Triple(refused.reason, refused.status, refused.message),
            )
            assertEquals(first, put(NO_TEXT_LAYER, replaces))
        }
        val second = put(ENCRYPTED, sumOf(NO_TEXT_LAYER))
        assertEquals(listOf(sumOf("a PDF"), second.checksum), content.representations(RESOURCE).map { it.checksum })
        assertEquals(TransportErrorCode.NotFound, assertThrows<TransportError> { content.getBinary(RESOURCE, sumOf(NO_TEXT_LAYER)) }.reason)
    }

    /** It is refused as a knowledge base refuses it, and nothing is stored. */
    @Test
    fun anAnchoredTextInMemoryThatIsNoneOrIsOfAnotherContentIsRefused() = runTest(timeout = 10.seconds) {
        val content = InMemoryContent()
        val sketch = ResourceId("res-2")
        content.seedPdf()
        content.seed(sketch, ResourceRepresentation(data = Binary("a picture".toByteArray()), contentType = "image/png"))
        val of = textOf(NO_TEXT_LAYER, "a PDF")
        val refusals = listOf(
            Triple(RESOURCE, textOf("no text", "a PDF"), Triple(TransportErrorCode.BadRequest, 400, "The file is not an anchored text: it is no JSON")),
            Triple(
                sketch,
                textOf(NO_TEXT_LAYER, "a picture"),
                Triple(TransportErrorCode.BadRequest, 400, ServiceTexts.archivistMessagesHttpRepresentationTextNotDerived("image/png")),
            ),
            Triple(
                RESOURCE,
                textOf(NO_TEXT_LAYER, "a picture"),
                Triple(TransportErrorCode.BadRequest, 400, ServiceTexts.archivistMessagesHttpRepresentationTextOfOtherContent()),
            ),
            Triple(
                RESOURCE,
                of.copy(replaces = sumOf("never there")),
                Triple(TransportErrorCode.Conflict, 409, ServiceTexts.archivistMessagesHttpRepresentationTextReplaced("none")),
            ),
            Triple(ResourceId("res-3"), of, Triple(TransportErrorCode.NotFound, 404, "InMemoryContent: no content stored for res-3")),
        )
        for ((resource, sent, said) in refusals) {
            val before = content.representations(resource)
            val refused = assertThrows<TransportError> { content.putAnchoredText(resource, sent).await() }
            assertEquals(said, Triple(refused.reason, refused.status, refused.message))
            assertEquals(before, content.representations(resource))
        }
    }

    @Test
    fun contentInMemoryRefusesAFileForAResourceNobodyStoredAndHoldsNoneOfIt() = runTest(timeout = 10.seconds) {
        val content = InMemoryContent()
        val upload = content.putRepresentation(RESOURCE, DRAWING)
        val reports = upload.progress.toList()
        val refused = assertThrows<TransportError> { upload.await() }
        assertEquals(TransportErrorCode.NotFound to 404, refused.reason to refused.status)
        val size = STROKES.size.toLong()
        assertEquals(listOf(UploadProgressStarted(totalBytes = size), UploadProgressProgress(bytesUploaded = size, totalBytes = size)), reports)
        assertEquals(TransportErrorCode.NotFound, assertThrows<TransportError> { content.getBinary(RESOURCE, STROKES_CHECKSUM) }.reason)
        assertEquals(listOf(PutRepresentation(RESOURCE, DRAWING), GetBinary(RESOURCE, STROKES_CHECKSUM)), content.calls)
    }

    @Test
    fun contentInMemoryRefusesAFileAtAPlaceAnotherHasAndStoresNothingOfItsUpload() = runTest(timeout = 10.seconds) {
        val content = InMemoryContent()

        fun beside(bytes: String, place: String) = DRAWING.copy(file = byteSourceOf(bytes.toByteArray()), storageUri = place)

        fun put(bytes: String, place: String, vararg further: PutRepresentationRequest) = PutBinaryRequest(
            name = "a.txt",
            file = byteSourceOf(bytes.toByteArray()),
            format = "text/plain",
            storageUri = place,
            representations = further.toList().ifEmpty { null },
        )

        val made = content.putBinary(put("notes", "file://a.txt", beside("outline", "file://a.md"))).await().resourceId
        val refusals = listOf(
            // The bytes the other resource has there are no reason to share its file.
            content.putBinary(put("notes", "file://a.txt")) to "file://a.txt",
            content.putBinary(put("other", "file://a.md")) to "file://a.md",
            content.putBinary(put("other", "file://b.txt", beside("more", "file://a.md"))) to "file://a.md",
            content.putBinary(put("other", "file://b.txt", beside("more", "file://b.txt"))) to "file://b.txt",
            content.putRepresentation(made, beside("more", "file://a.txt")) to "file://a.txt",
        )
        for ((upload, place) in refusals) {
            val refused = assertThrows<TransportError> { upload.await() }
            assertEquals(TransportErrorCode.Conflict to 409, refused.reason to refused.status)
            assertEquals("Another file is at this storage URI: $place", refused.message)
        }
        // Each was made, as a call that is answered is.
        assertEquals(6, content.calls.size)

        // Nothing of a refused upload was stored: its own place is free, and its id.
        // Its further file has the display's bytes, which the resource holds already.
        val next = content.putBinary(put("other", "file://b.txt", beside("other", "file://a.txt"))).await()
        assertEquals(ResourceId("test-content-2"), next.resourceId)
        val taken = assertThrows<TransportError> { content.putRepresentation(made, beside("more", "file://b.txt")).await() }
        assertEquals(TransportErrorCode.Conflict to "Another file is at this storage URI: file://b.txt", taken.reason to taken.message)
        assertEquals("file://a.md", content.putRepresentation(made, beside("outline", "file://b.txt")).await().representation.storageUri)
    }

    @Test
    fun contentInMemoryHoldsTheSameBytesOnceAndAnswersWithTheRepresentationThatHoldsThem() = runTest(timeout = 10.seconds) {
        val content = InMemoryContent()
        val again = DRAWING.copy(format = "application/octet-stream", rel = AddedRepresentationRole.Other, storageUri = "file://again.drawing")
        val sent = PutBinaryRequest(
            name = "a.txt",
            file = byteSourceOf(WORDS),
            format = "text/plain",
            storageUri = "file://a.txt",
            language = "en",
            representations = listOf(DRAWING, again),
            instrument = listOf(Instrument(name = "gemma3:27b", provider = "ollama")),
        )
        val made = content.putBinary(sent).await().resourceId
        assertEquals(
            Representation(
                mediaType = "application/vnd.apple.drawing",
                storageUri = "file://sketch.drawing",
                byteSize = STROKES.size.toLong(),
                checksum = STROKES_CHECKSUM,
                rel = RepresentationRel.Source,
            ),
            content.putRepresentation(made, again).await().representation,
        )
        assertEquals(DRAWING.format, content.getBinary(made, STROKES_CHECKSUM).contentType)
        // The display is one of the resource's files, so its bytes added again are the display still.
        assertEquals(
            Representation(
                mediaType = "text/plain",
                storageUri = "file://a.txt",
                byteSize = WORDS.size.toLong(),
                checksum = WORDS_CHECKSUM,
                language = "en",
                rel = RepresentationRel.Display,
                instrument = listOf(Instrument(name = "gemma3:27b", provider = "ollama")),
            ),
            content.putRepresentation(made, again.copy(file = byteSourceOf(WORDS))).await().representation,
        )
    }

    @Test
    fun aTurnsMessageIsOneResourceHoweverOftenItIsPutAndAnotherTurnsIsAnother() = runTest(timeout = 10.seconds) {
        val made = TestClient(ClientTiming())
        val upload = made.client.yield.message(CONVERSATION, TURN, ASKED)
        val asked = upload.await().resourceId
        val size = WORDS.size.toLong()
        assertEquals(
            listOf(UploadProgressStarted(totalBytes = size), UploadProgressProgress(bytesUploaded = size, totalBytes = size), UploadProgressFinished(resourceId = asked)),
            upload.progress.toList(),
        )
        assertEquals(asked, made.client.yield.message(CONVERSATION, TURN, ASKED).await().resourceId)
        // A turn's id is its conversation's own, so another conversation's turn of the same id is another turn.
        val others = listOf(CONVERSATION to TurnId("t-2"), ConversationId("c-2") to TURN).map { (conversation, turn) -> made.client.yield.message(conversation, turn, ASKED).await().resourceId }
        assertEquals(listOf("test-content-1", "test-content-2", "test-content-3"), (listOf(asked) + others).map { it.value })
        val read = made.client.browse.resourceRepresentation(asked)
        assertEquals("the words" to "text/markdown", String(read.data.value) to read.contentType)
        assertEquals(
            listOf(
                PutMessage(CONVERSATION, TURN, ASKED),
                PutMessage(CONVERSATION, TURN, ASKED),
                PutMessage(CONVERSATION, TurnId("t-2"), ASKED),
                PutMessage(ConversationId("c-2"), TURN, ASKED),
                GetBinary(asked, null),
            ),
            made.content.calls,
        )
        made.client.close()
        made.transport.close()
    }

    @Test
    fun aTextAModelIsGivenIsOneResourceHoweverOftenItIsGivenInTheFormatOfWhatItIs() = runTest(timeout = 10.seconds) {
        val made = TestClient(ClientTiming())
        suspend fun given(madeAs: GivenTextKind, text: String) = made.client.yield.givenText(PutGivenTextRequest(madeAs, byteSourceOf(text.toByteArray()))).await().resourceId
        val instructions = given(GivenTextKind.Instructions, "Answer in one sentence.")
        assertEquals(instructions, given(GivenTextKind.Instructions, "Answer in one sentence."))
        val tools = given(GivenTextKind.ToolDefinitions, "[]")
        assertEquals(listOf("test-content-1", "test-content-2"), listOf(instructions, tools).map { it.value })
        assertEquals(
            listOf("Answer in one sentence." to "text/plain", "[]" to "application/json"),
            listOf(instructions, tools).map { made.client.browse.resourceRepresentation(it) }.map { String(it.data.value) to it.contentType },
        )
        made.client.close()
        made.transport.close()
    }

    @Test
    fun aMessageThatFailsToBeReadIsNoTurnsUntilItIsPutAgain() = runTest(timeout = 10.seconds) {
        val content = InMemoryContent()
        val failing = Failing(STROKES, IOException("the disk went away"), null)
        assertEquals(TransportErrorCode.Error, assertThrows<TransportError> { content.putMessage(CONVERSATION, TURN, ASKED.copy(file = failing.source)).await() }.reason)
        assertEquals(1 to 1, failing.opened.get() to failing.closed.get())
        assertTrue(content.calls.isEmpty())
        val put = content.putMessage(CONVERSATION, TURN, ASKED).await().resourceId
        assertEquals("the words", String(content.getBinary(put).data.value))
    }

    @Test
    fun aConversationAndARunOverItAreReadAsTheTestSeededThemAndOneNobodySeededIsNotFound() = runTest(timeout = 10.seconds) {
        val made = TestClient(ClientTiming())
        val browse = made.client.browse
        val missing = listOf(
            assertThrows<TransportError> { browse.conversation(CONVERSATION).fresh() },
            assertThrows<TransportError> { browse.conversationRun(CONVERSATION, RUN).fresh() },
        )
        assertEquals(
            listOf(
                Triple(TransportErrorCode.NotFound, 404, "InMemoryContent: no conversation stored for c-1"),
                Triple(TransportErrorCode.NotFound, 404, "InMemoryContent: no run stored for c-1/run-1"),
            ),
            missing.map { Triple(it.reason, it.status, it.message) },
        )
        val conversation = wireJson.decodeFromString(
            Conversation.serializer(),
            """{"conversationId":"c-1","title":"Asked","turns":[{"turnId":"t-1","message":{"resourceId":"res-1","contentChecksum":"9f86d081"},"by":{"@type":"Person","@id":"did:web:example.org:users:alice"},"added":"2026-10-06T00:00:00.000Z"}],"runs":[]}""",
        )
        val run = wireJson.decodeFromString(
            ConversationRunDetail.serializer(),
            """{"conversationId":"c-1","run":{"runId":"run-1","answersTurnId":"t-1","given":[],"shownFromTurnId":"t-1","by":{"@type":"Person","@id":"did:web:example.org:users:alice"},"started":"2026-10-06T00:00:00.000Z","state":"open"},"steps":[]}""",
        )
        made.content.seedConversation(conversation)
        made.content.seedConversationRun(run)
        assertEquals(conversation, browse.conversation(CONVERSATION).fresh())
        assertEquals(run, browse.conversationRun(CONVERSATION, RUN).fresh())
        assertEquals(listOf(GetConversation(CONVERSATION), GetConversationRun(CONVERSATION, RUN)), made.content.calls.takeLast(2))
        // Read as content is, and asked of nobody over the bus.
        assertEquals(emptyList<Frame>(), made.transport.emitted)
        made.client.close()
        made.transport.close()
    }

    @Test
    fun contentInMemoryGivenAFurtherFileThatFailsToBeReadStoresNoneOfTheUploadAndClosesEveryFile() = runTest(timeout = 10.seconds) {
        val display = Failing(WORDS, null, null)
        val failing = Failing(STROKES, IOException("the disk went away"), null)
        val failed = failedInMemory(display.source, listOf(DRAWING.copy(file = failing.source)))
        assertEquals("the upload's source could not be read", failed.message)
        assertEquals(listOf(1, 1, 1, 1), listOf(display.opened, display.closed, failing.opened, failing.closed).map { it.get() })
    }

    /** What an upload of `source`, and of `further` files, to a content double failed with: an error of its source's, nothing recorded or stored and no resource said to be made. */
    private suspend fun failedInMemory(source: ByteSource, further: List<PutRepresentationRequest>? = null): TransportError {
        val content = InMemoryContent()
        val upload = content.putBinary(PutBinaryRequest(name = "a.txt", file = source, format = "text/plain", storageUri = "file://a.txt", representations = further))
        val reports = upload.progress.toList()
        val failed = assertThrows<TransportError> { upload.await() }
        assertEquals(TransportErrorCode.Error, failed.reason)
        assertEquals(emptyList<UploadProgressFinished>(), reports.filterIsInstance<UploadProgressFinished>())
        assertEquals(emptyList<ContentCall>(), content.calls)
        assertEquals(TransportErrorCode.NotFound, assertThrows<TransportError> { content.getBinary(ResourceId("test-content-1")) }.reason)
        return failed
    }

    @Test
    fun contentInMemoryGivenASourceThatCannotBeOpenedFailsAsAnErrorOfItsSourceWithItsCause() = runTest(timeout = 10.seconds) {
        val refused = IOException("no such file")
        val opened = AtomicInteger()
        val failed = failedInMemory(
            ByteSource.Produced(
                {
                    opened.incrementAndGet()
                    throw refused
                },
                9,
            ),
        )
        assertEquals("the upload's source could not be opened", failed.message)
        assertSame(refused, failed.cause)
        assertEquals(1, opened.get())
    }

    @Test
    fun contentInMemoryGivenASourceThatFailsToBeReadFailsAsAnErrorOfItsSourceWithItsCauseAndClosesIt() = runTest(timeout = 10.seconds) {
        val broken = IOException("the disk went away")
        val failing = Failing(WORDS, broken, null)
        val failed = failedInMemory(failing.source)
        assertEquals("the upload's source could not be read", failed.message)
        assertSame(broken, failed.cause)
        assertEquals(1, failing.opened.get(), "how often the source was opened")
        assertEquals(1, failing.closed.get(), "how often an opening was closed")
    }

    @Test
    fun contentInMemoryGivenASourceThatGivesFewerBytesThanItStatesFailsAsAnErrorOfItsSourceAndClosesIt() = runTest(timeout = 10.seconds) {
        val failing = Failing(WORDS, null, WORDS.size + 1L)
        val failed = failedInMemory(failing.source)
        assertEquals("the upload's source gave ${WORDS.size} bytes, not the ${WORDS.size + 1} it states", failed.message)
        assertNull(failed.cause)
        assertEquals(1, failing.opened.get(), "how often the source was opened")
        assertEquals(1, failing.closed.get(), "how often an opening was closed")
    }

    @Test
    fun contentInMemoryGivenASourceThatGivesMoreBytesThanItStatesFailsAsAnErrorOfItsSourceAndClosesIt() = runTest(timeout = 10.seconds) {
        val failing = Failing(WORDS, null, WORDS.size - 1L)
        val failed = failedInMemory(failing.source)
        assertEquals("the upload's source gave more than the ${WORDS.size - 1} bytes it states", failed.message)
        assertNull(failed.cause)
        assertEquals(1, failing.opened.get(), "how often the source was opened")
        assertEquals(1, failing.closed.get(), "how often an opening was closed")
    }

    @Test
    fun aStubGatewayAnswersOnlyWhatItWasToldToAndRecordsEveryCall() = runTest(timeout = 10.seconds) {
        val gateway = StubGateway()
        val refused = assertThrows<TransportError> { gateway.getMediaUrl(RESOURCE, "9f86d081") }
        assertTrue(refused.message.contains("getMediaUrl"), refused.message)
        val address = MediaUrl(url = "http://kb.test/the-picture", expiresInSeconds = 90)
        gateway.mediaUrl(address)
        assertSame(address, gateway.getMediaUrl(RESOURCE, "60303ae2"))
        val health = wireJson.decodeFromJsonElement(xynolog.types.HealthResponse.serializer(), obj("status" to text("ok"), "message" to text("all well"), "timestamp" to text("2026-01-01T00:00:00.000Z"), "version" to text("1")))
        gateway.health(health)
        assertSame(health, gateway.healthCheck())
        assertEquals(listOf("getMediaUrl res-1 9f86d081", "getMediaUrl res-1 60303ae2", "healthCheck"), gateway.calls)
    }

    @Test
    fun aTestClientIsARealClientOverTheDoublesItIsGivenOrMakes() = runTest(timeout = 10.seconds) {
        val transport = faulty(BRIDGED_CHANNELS)
        val content = InMemoryContent()
        val gateway = StubGateway()
        val made = TestClient(ClientTiming(), StandardTestDispatcher(testScheduler), testScheduler.timeSource, transport, content, gateway)
        assertSame(transport, made.client.transport)
        assertSame(transport, made.transport)
        assertSame(content, made.content)
        assertSame(gateway, made.gateway)
        // A request of the client goes over the transport the test scripted.
        transport.queueReply("browse:kb-requested", listOf(obj("name" to text("A KB"))))
        assertEquals(obj("response" to obj("name" to text("A KB"))), request(made.client.transport, Operations.BROWSE_KB_REQUESTED, obj(), 1_000))
        made.client.close()
        transport.close()
        // Given nothing, it makes doubles that answer nothing.
        val bare = TestClient(ClientTiming())
        assertTrue(bare.transport.requestLog.isEmpty() && bare.content.calls.isEmpty() && bare.gateway.calls.isEmpty())
        bare.client.close()
        bare.transport.close()
    }
}
