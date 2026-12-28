package xynolog.resources

import org.junit.jupiter.api.Assertions.assertEquals
import org.junit.jupiter.api.Assertions.assertThrows
import org.junit.jupiter.api.Assertions.assertTrue
import org.junit.jupiter.api.DynamicTest
import org.junit.jupiter.api.Test
import org.junit.jupiter.api.TestFactory
import xynolog.PROTOCOL
import xynolog.errors.TransportError
import xynolog.errors.TransportErrorCode
import xynolog.protocoldata.ProtocolData
import xynolog.protocoldata.TextUnpackCasesCasesItem.Refused
import xynolog.protocoldata.TextUnpackCasesCasesItem.Unpacked
import xynolog.types.ExtractionOutcome
import xynolog.types.wireJson

/** A resource's anchored text, unpacked as the table every SDK keeps to says. */
class AnchoredTextTest {
    private val unpack = ProtocolData.textUnpackCases(PROTOCOL).cases

    @Test
    fun theRunnerFoundTheTablesCases() {
        assertTrue(unpack.any { it is Unpacked } && unpack.any { it is Refused })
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
}
