package xynolog.types

import kotlinx.serialization.json.Json
import kotlinx.serialization.json.JsonObject
import kotlinx.serialization.json.JsonPrimitive
import kotlinx.serialization.json.jsonObject
import org.junit.jupiter.api.Assertions.assertArrayEquals
import org.junit.jupiter.api.Assertions.assertEquals
import org.junit.jupiter.api.Assertions.assertTrue
import org.junit.jupiter.api.DynamicTest
import org.junit.jupiter.api.Test
import org.junit.jupiter.api.TestFactory
import xynolog.PROTOCOL
import xynolog.bus.readOf
import xynolog.protocoldata.ProtocolData

/**
 * The text a Binary is held as in JSON, held to protocol/specs/src/json/binary-cases.json. Each
 * case's text is the data of a ResourceRepresentation read as the SDK reads one: a case with
 * bytes is read as them, and one without is refused, its data malformed. Each case's bytes are
 * written as its text.
 */
class BinaryCasesTest {
    private val cases = ProtocolData.jsonBinaryCases(PROTOCOL).cases

    /** The bytes a case states in hexadecimal, two digits to a byte. */
    private fun bytesOf(hexadecimal: String): ByteArray = hexadecimal.split(' ').filter { it.isNotEmpty() }.map { it.toInt(16).toByte() }.toByteArray()

    /** A ResourceRepresentation's JSON, whose data is `text`. */
    private fun representationOf(text: String) = JsonObject(mapOf("data" to JsonPrimitive(text), "contentType" to JsonPrimitive("application/octet-stream")))

    @Test
    fun theRunnerFoundTheTablesCases() {
        assertTrue(cases.isNotEmpty(), "the table states no case")
    }

    @TestFactory
    fun aTextIsReadAsTheBytesItsCaseStatesOrRefused(): List<DynamicTest> = cases.map { case ->
        DynamicTest.dynamicTest(case.why) {
            val text = case.text
            val read = readOf(ResourceRepresentation.serializer().descriptor, representationOf(text))
            val bytes = case.bytes
            if (bytes == null) {
                assertEquals(Fault("data", FrameRefusalReason.Malformed), read.fault, "\"$text\"")
            } else {
                assertEquals(null, read.fault, "\"$text\"")
                val representation = wireJson.decodeFromJsonElement(ResourceRepresentation.serializer(), read.value)
                assertArrayEquals(bytesOf(bytes), representation.data.value, "\"$text\"")
            }
        }
    }

    @TestFactory
    fun bytesAreWrittenAsTheTextTheirCaseStates(): List<DynamicTest> = cases.mapNotNull { case ->
        val bytes = case.bytes ?: return@mapNotNull null
        DynamicTest.dynamicTest(case.why) {
            val written = wireText(ResourceRepresentation.serializer(), ResourceRepresentation(data = Binary(bytesOf(bytes)), contentType = "application/octet-stream"))
            assertEquals(JsonPrimitive(case.text), Json.parseToJsonElement(written).jsonObject.getValue("data"))
        }
    }
}
