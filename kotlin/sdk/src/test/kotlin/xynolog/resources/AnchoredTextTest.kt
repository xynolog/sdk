package xynolog.resources

import kotlinx.coroutines.runBlocking
import kotlinx.coroutines.withTimeout
import kotlinx.serialization.json.JsonElement
import kotlinx.serialization.json.JsonObject
import kotlinx.serialization.json.JsonPrimitive
import org.junit.jupiter.api.Assertions.assertEquals
import org.junit.jupiter.api.Assertions.assertInstanceOf
import org.junit.jupiter.api.Assertions.assertThrows
import org.junit.jupiter.api.Assertions.assertTrue
import org.junit.jupiter.api.DynamicTest
import org.junit.jupiter.api.Test
import org.junit.jupiter.api.TestFactory
import xynolog.ClientTiming
import xynolog.PROTOCOL
import xynolog.XynologClient
import xynolog.channels.BRIDGED_CHANNELS
import xynolog.errors.TransportError
import xynolog.errors.TransportErrorCode
import xynolog.identifiers.ResourceId
import xynolog.protocoldata.ProtocolData
import xynolog.protocoldata.TextAnchoredTextCasesCasesItem.Absent
import xynolog.protocoldata.TextAnchoredTextCasesCasesItem.Taken
import xynolog.protocoldata.TextUnpackCasesCasesItem.Refused
import xynolog.protocoldata.TextUnpackCasesCasesItem.Unpacked
import xynolog.testing.FaultyTransport
import xynolog.testing.GetBinary
import xynolog.testing.InMemoryContent
import xynolog.testing.StubGateway
import xynolog.transport.ContentTransport
import xynolog.types.AnchoredTextAbsent
import xynolog.types.AnchoredTextAbsentKind
import xynolog.types.AnchoredTextAnswer
import xynolog.types.Binary
import xynolog.types.ExtractionDeclined
import xynolog.types.ExtractionDeclinedReason
import xynolog.types.ExtractionOutcome
import xynolog.types.ResourceDescriptor
import xynolog.types.ResourceRepresentation
import xynolog.types.jsonOf
import xynolog.types.wireJson

private val RESOURCE = ResourceId("res-1")

/** Two anchored texts, each the smallest there is. */
private const val NO_TEXT_LAYER = """{"declined":"no-text-layer"}"""
private const val ENCRYPTED = """{"declined":"encrypted"}"""

/** The checksum a description states of a file that holds `text`. */
private fun sumOf(text: String): String = checksumOf(text.toByteArray())

/** What a read of a file gives in place of the double's answer. */
private sealed interface Read {
    class Gives(val bytes: String) : Read

    class Fails(val code: TransportErrorCode) : Read
}

private val GONE = Read.Fails(TransportErrorCode.NotFound)
private val ANOTHER = Read.Gives(ENCRYPTED)

/** Content whose next reads give what a test queued for them, one each, and which is the double it holds otherwise. */
private class ScriptedContent(val held: InMemoryContent, reads: List<Read>) : ContentTransport by held {
    private val reads = ArrayDeque(reads)

    override suspend fun getBinary(resourceId: ResourceId, checksum: String?): ResourceRepresentation {
        // The double notes that it was asked, whatever is answered.
        val answered = runCatching { held.getBinary(resourceId, checksum) }
        return when (val next = reads.removeFirstOrNull()) {
            null -> answered.getOrThrow()
            is Read.Gives -> ResourceRepresentation(data = Binary(next.bytes.toByteArray()), contentType = "application/vnd.xynolog.anchored-text+json")
            is Read.Fails -> throw TransportError(next.code, "scripted")
        }
    }
}

/** What a read of res-1's anchored text gave, how often its description was asked for, and the checksum of each file it read. */
private class TextRead(val answer: Result<AnchoredTextAnswer>, val described: Int, val files: List<String?>) {
    val failure: TransportError get() = assertInstanceOf(TransportError::class.java, answer.exceptionOrNull())
}

/** Read res-1's anchored text where its description is each of `described`, one each time it is asked for, and its files read as `reads`. */
private fun readingText(described: List<JsonElement>, vararg reads: Read): TextRead = runBlocking {
    val transport = FaultyTransport(BRIDGED_CHANNELS)
    transport.queueReply("browse:resource-requested", described.map { JsonObject(mapOf("resource" to it, "lastSequence" to JsonPrimitive(1))) })
    val content = ScriptedContent(InMemoryContent(), reads.toList())
    val client = XynologClient(transport, content, StubGateway(), ClientTiming())
    try {
        val answer = runCatching { withTimeout(10_000) { client.browse.resourceAnchoredText(RESOURCE) } }
        TextRead(answer, transport.requestLog.size, content.held.calls.map { assertInstanceOf(GetBinary::class.java, it).checksum })
    } finally {
        client.close()
        transport.close()
    }
}

/** A PDF's description: its anchored text is `packed`, or it has none. */
private fun aPaper(packed: String?): JsonElement {
    val display = sumOf("a PDF")
    val beside = packed?.let { """,{"mediaType":"application/vnd.xynolog.anchored-text+json","rel":"anchored-text","checksum":"${sumOf(it)}","contentChecksum":"$display"}""" }.orEmpty()
    return jsonOf(
        """{"@context":"https://schema.org/","@id":"res-1","name":"A paper","representations":[{"mediaType":"application/pdf","rel":"display","checksum":"$display"}$beside]}""",
    )
}

/**
 * A resource's anchored text, chosen, read and unpacked: the two tables every
 * SDK keeps to, and what a read does when the file a description names is not
 * there, or holds other bytes.
 */
class AnchoredTextTest {
    private val unpack = ProtocolData.textUnpackCases(PROTOCOL).cases
    private val choice = ProtocolData.textAnchoredTextCases(PROTOCOL).cases

    @Test
    fun theRunnerFoundBothTablesCases() {
        assertTrue(unpack.any { it is Unpacked } && unpack.any { it is Refused })
        assertTrue(choice.any { it is Taken } && choice.any { it is Absent })
    }

    @TestFactory
    fun anAnchoredTextIsUnpackedOrRefusedAsTheTableSays(): List<DynamicTest> = unpack.map { case ->
        when (case) {
            is Unpacked -> DynamicTest.dynamicTest(case.value.why) {
                // What the file does not say is absent from what is written.
                assertEquals(case.value.unpacked, wireJson.encodeToJsonElement(ExtractionOutcome.serializer(), unpackAnchoredText(case.value.packed.toByteArray())))
            }
            is Refused -> DynamicTest.dynamicTest(case.value.why) {
                val refused = assertThrows(TransportError::class.java) { unpackAnchoredText(case.value.packed.toByteArray()) }
                assertEquals(TransportErrorCode.Error, refused.reason)
                assertTrue(refused.message.startsWith("The file is not an anchored text: "), refused.message)
            }
        }
    }

    @Test
    fun aRefusedAnchoredTextSaysWhatIsWrongWithIt() {
        val stray = """{"text":"Ada","lines":[{"p":1,"y":0,"h":1,"words":[[0,1,0,3]]},{"p":1,"y":0,"h":1,"words":[[0,1,0,3],[0,1,3,4]]}],"method":"ocr"}"""
        val faults = mapOf(
            "no text at all".toByteArray() to "it is no JSON",
            // A byte that no UTF-8 has, inside a string of what is JSON otherwise.
            """{"declined":"""".toByteArray() + 0xFF.toByte() + "\"}".toByteArray() to "it is no JSON",
            """{"text":"Ada","lines":[]}""".toByteArray() to "it has no `method`",
            stray.toByteArray() to "its `lines[1].words[1]` is no stretch of its text",
        )
        for ((packed, why) in faults) {
            assertEquals("The file is not an anchored text: $why", assertThrows(TransportError::class.java) { unpackAnchoredText(packed) }.message)
        }
    }

    /**
     * The text of a resource is the one the table says, and a read takes it by
     * its checksum. Where there is none to take, the answer says so, and no
     * file is read.
     */
    @TestFactory
    fun theAnchoredTextOfAResourceIsTheOneTheTableSays(): List<DynamicTest> = choice.map { case ->
        when (case) {
            is Taken -> DynamicTest.dynamicTest(case.value.why) {
                assertEquals(case.value.taken, chosen(case.value.resource))
                val read = readingText(listOf(case.value.resource), Read.Fails(TransportErrorCode.Forbidden))
                assertEquals(TransportErrorCode.Forbidden, read.failure.reason)
                assertEquals(1 to listOf(case.value.taken), read.described to read.files)
            }
            is Absent -> DynamicTest.dynamicTest(case.value.why) {
                val absent = AnchoredTextAbsent(AnchoredTextAbsentKind.entries.single { it.value == case.value.absent.value })
                assertEquals(absent, chosen(case.value.resource))
                val read = readingText(listOf(case.value.resource))
                assertEquals(absent, read.answer.getOrThrow())
                assertEquals(1 to emptyList<String>(), read.described to read.files)
            }
        }
    }

    /** What `anchoredTextChecksum` says of `resource`: a checksum, or an `AnchoredTextAbsent`. */
    private fun chosen(resource: JsonElement): Any = anchoredTextChecksum<Any>(wireJson.decodeFromJsonElement(ResourceDescriptor.serializer(), resource), { it }, { it })

    /** The file may be written over between the description and the read. What is there now is what a new description names, so it is asked for once more. */
    @TestFactory
    fun anAnchoredTextGoneOrAnotherIsReadAsANewDescriptionNamesIt(): List<DynamicTest> = listOf("gone" to GONE, "another" to ANOTHER).map { (what, first) ->
        DynamicTest.dynamicTest(what) {
            val read = readingText(listOf(aPaper(NO_TEXT_LAYER), aPaper(ENCRYPTED)), first, Read.Gives(ENCRYPTED))
            assertEquals(ExtractionDeclined(declined = ExtractionDeclinedReason.Encrypted), read.answer.getOrThrow())
            assertEquals(2 to listOf(sumOf(NO_TEXT_LAYER), sumOf(ENCRYPTED)), read.described to read.files)
        }
    }

    @Test
    fun aNewDescriptionThatNamesNoAnchoredTextIsTheAnswer() {
        val read = readingText(listOf(aPaper(NO_TEXT_LAYER), aPaper(null)), GONE)
        assertEquals(AnchoredTextAbsent(AnchoredTextAbsentKind.NotYet), read.answer.getOrThrow())
        assertEquals(2 to listOf(sumOf(NO_TEXT_LAYER)), read.described to read.files)
    }

    @TestFactory
    fun anAnchoredTextGoneOrAnotherTwiceIsAFailureAndIsNotAskedForAgain(): List<DynamicTest> = listOf(
        Triple("gone twice", GONE, GONE),
        Triple("another twice", ANOTHER, ANOTHER),
        Triple("gone, then another", GONE, ANOTHER),
        Triple("another, then gone", ANOTHER, GONE),
    ).map { (what, first, second) ->
        DynamicTest.dynamicTest(what) {
            val read = readingText(listOf(aPaper(NO_TEXT_LAYER), aPaper(NO_TEXT_LAYER)), first, second)
            val said = if (second is Read.Fails) {
                TransportErrorCode.NotFound to "scripted"
            } else {
                TransportErrorCode.Error to "The file read as res-1's anchored text is not the one of checksum ${sumOf(NO_TEXT_LAYER)}"
            }
            assertEquals(said, read.failure.reason to read.failure.message)
            assertEquals(2 to 2, read.described to read.files.size)
        }
    }

    /** A file with the checksum its description says is the file. That it is no anchored text is not put right by reading it again, and nor is a refusal. */
    @Test
    fun aFileThatIsNoAnchoredTextAndAReadThatIsRefusedFailAtOnce() {
        val none = readingText(listOf(aPaper("no text at all")), Read.Gives("no text at all"))
        assertEquals(TransportErrorCode.Error to "The file is not an anchored text: it is no JSON", none.failure.reason to none.failure.message)
        assertEquals(1 to 1, none.described to none.files.size)
        val refused = readingText(listOf(aPaper(NO_TEXT_LAYER)), Read.Fails(TransportErrorCode.Unauthorized))
        assertEquals(TransportErrorCode.Unauthorized, refused.failure.reason)
        assertEquals(1 to 1, refused.described to refused.files.size)
    }
}
