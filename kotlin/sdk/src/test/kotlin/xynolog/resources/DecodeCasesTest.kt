package xynolog.resources

import kotlinx.coroutines.runBlocking
import org.junit.jupiter.api.Assertions.assertEquals
import org.junit.jupiter.api.Assertions.assertThrows
import org.junit.jupiter.api.Assertions.assertTrue
import org.junit.jupiter.api.DynamicTest
import org.junit.jupiter.api.Test
import org.junit.jupiter.api.TestFactory
import xynolog.ClientTiming
import xynolog.PROTOCOL
import xynolog.Recording
import xynolog.XynologClient
import xynolog.errors.TransportError
import xynolog.identifiers.ResourceId
import xynolog.mediatypes.textSourceOf
import xynolog.protocoldata.ProtocolData
import xynolog.protocoldata.TextDecodeCasesCasesItem
import xynolog.protocoldata.TextEncodingCasesCasesItem
import xynolog.types.Binary
import xynolog.types.ResourceRepresentation

private val RESOURCE = ResourceId("res-1")
private val EVERY_BYTE = ByteArray(256) { it.toByte() }

private fun bytesOf(hexadecimal: String): ByteArray =
    if (hexadecimal.isEmpty()) ByteArray(0) else hexadecimal.split(' ').map { it.toInt(16).toByte() }.toByteArray()

/** What a client reads of some bytes, served with a content type. */
private fun read(contentType: String, data: ByteArray): String = runBlocking {
    val recording = Recording()
    recording.serves = ResourceRepresentation(data = Binary(data), contentType = contentType)
    XynologClient(recording, recording, recording, ClientTiming()).use { it.browse.resourceContent(RESOURCE) }
}

/** The reading is refused as a transport's failure, and the refusal names what it refuses: a label, or a media type. */
private fun refused(contentType: String, data: ByteArray, named: String) {
    val refusal = assertThrows(TransportError::class.java) { read(contentType, data) }
    assertEquals("error", refusal.code)
    assertTrue(named in refusal.message.orEmpty(), "the refusal names $named: ${refusal.message}")
}

/**
 * What text a resource's bytes are, held to the two tables every reader of a
 * resource's text runs: text/decode-cases.json, written by hand, and
 * text/encoding-cases.json, generated. A worker reads a resource's text with
 * `browse.resourceContent` and counts its offsets in what that gives, so each
 * case is read through a client, from bytes its content transport serves with
 * the case's content type.
 */
class DecodeCasesTest {
    private val cases = ProtocolData.textDecodeCases(PROTOCOL).cases
    private val encodings = ProtocolData.textEncodingCases(PROTOCOL).cases

    private fun encodingOf(stated: TextEncodingCasesCasesItem): String = when (stated) {
        is TextEncodingCasesCasesItem.EveryByte -> stated.value.encoding
        is TextEncodingCasesCasesItem.Bytes -> stated.value.encoding
        is TextEncodingCasesCasesItem.Refused -> stated.value.encoding
    }

    private fun labelsOf(stated: TextEncodingCasesCasesItem): List<String> = when (stated) {
        is TextEncodingCasesCasesItem.EveryByte -> stated.value.labels
        is TextEncodingCasesCasesItem.Bytes -> stated.value.labels
        is TextEncodingCasesCasesItem.Refused -> stated.value.labels
    }

    private val labels: List<Pair<TextEncodingCasesCasesItem, String>> = encodings.flatMap { stated -> labelsOf(stated).map { stated to it } }

    @Test
    fun theRunnerFoundTheTablesCases() {
        assertTrue(cases.size >= 90)
        // A refusal is of a charset, where the type is one that is decoded, or of the type itself: the table has one
        // whose text is derived from its bytes, and one with no text.
        assertEquals(setOf("decode", "pdf-text-layer", "none"), cases.filterIsInstance<TextDecodeCasesCasesItem.Refused>().map { textSourceOf(it.value.contentType).word }.toSet())
        assertTrue(encodings.count { it is TextEncodingCasesCasesItem.EveryByte } >= 29)
        assertTrue(encodings.any { it is TextEncodingCasesCasesItem.Bytes } && encodings.any { it is TextEncodingCasesCasesItem.Refused })
        assertTrue(labels.size >= 180)
    }

    @TestFactory
    fun aResourcesBytesAreTheTextTheTableSays(): List<DynamicTest> = cases.map { stated ->
        when (stated) {
            is TextDecodeCasesCasesItem.Refused -> stated.value.let { case ->
                DynamicTest.dynamicTest(case.why) { refused(case.contentType, bytesOf(case.bytes), case.refused) }
            }
            is TextDecodeCasesCasesItem.Text -> stated.value.let { case ->
                DynamicTest.dynamicTest(case.why) { assertEquals(case.text, read(case.contentType, bytesOf(case.bytes))) }
            }
        }
    }

    @TestFactory
    fun everyLabelOfTheStandardNamesItsEncodingAndEveryByteIsItsCharacter(): List<DynamicTest> = labels.map { (stated, label) ->
        DynamicTest.dynamicTest("${encodingOf(stated)}: $label") {
            val contentType = "text/plain; charset=$label"
            when (stated) {
                is TextEncodingCasesCasesItem.EveryByte -> assertEquals(stated.value.everyByte, read(contentType, EVERY_BYTE))
                is TextEncodingCasesCasesItem.Bytes -> assertEquals(stated.value.text, read(contentType, bytesOf(stated.value.bytes)))
                is TextEncodingCasesCasesItem.Refused -> refused(contentType, EVERY_BYTE, label)
            }
        }
    }
}
