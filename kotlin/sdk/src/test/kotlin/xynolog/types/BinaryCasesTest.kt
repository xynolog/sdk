package xynolog.types

import kotlinx.serialization.json.Json
import kotlinx.serialization.json.JsonNull
import kotlinx.serialization.json.JsonObject
import kotlinx.serialization.json.JsonPrimitive
import kotlinx.serialization.json.jsonArray
import kotlinx.serialization.json.jsonObject
import kotlinx.serialization.json.jsonPrimitive
import org.junit.jupiter.api.Assertions.assertArrayEquals
import org.junit.jupiter.api.Assertions.assertEquals
import org.junit.jupiter.api.Assertions.assertTrue
import org.junit.jupiter.api.DynamicTest
import org.junit.jupiter.api.Test
import org.junit.jupiter.api.TestFactory
import xynolog.Spec
import xynolog.bus.readOf

/**
 * The text a Binary is held as in JSON, held to protocol/specs/src/json/binary-cases.json. Each
 * case's text is the data of a ResourceRepresentation read as the SDK reads one: a case with
 * bytes is read as them, and one without is refused, its data malformed. Each case's bytes are
 * written as its text.
 */
class BinaryCasesTest {
    private val cases: List<JsonObject> = Spec.read("json/binary-cases.json").jsonObject.getValue("cases").jsonArray.map { it.jsonObject }

    private fun JsonObject.text(name: String) = getValue(name).jsonPrimitive.content

    /** The bytes a case states in hexadecimal, two digits to a byte. */
    private fun bytesOf(hexadecimal: String): ByteArray = hexadecimal.split(' ').filter { it.isNotEmpty() }.map { it.toInt(16).toByte() }.toByteArray()

    /** A ResourceRepresentation's JSON, whose data is `text`. */
    private fun representationOf(text: String) = JsonObject(mapOf("data" to JsonPrimitive(text), "contentType" to JsonPrimitive("application/octet-stream")))

    @Test
    fun theRunnerFoundTheTablesCases() {
        assertTrue(cases.isNotEmpty(), "binary-cases.json states no case")
    }

    @TestFactory
    fun aTextIsReadAsTheBytesItsCaseStatesOrRefused(): List<DynamicTest> = cases.map { case ->
        DynamicTest.dynamicTest(case.text("why")) {
            val text = case.text("text")
            val read = readOf(ResourceRepresentation.serializer().descriptor, representationOf(text))
            if (case.getValue("bytes") is JsonNull) {
                assertEquals(Fault("data", FrameRefusalReason.Malformed), read.fault, "\"$text\"")
            } else {
                assertEquals(null, read.fault, "\"$text\"")
                val representation = wireJson.decodeFromJsonElement(ResourceRepresentation.serializer(), read.value)
                assertArrayEquals(bytesOf(case.text("bytes")), representation.data.value, "\"$text\"")
            }
        }
    }

    @TestFactory
    fun bytesAreWrittenAsTheTextTheirCaseStates(): List<DynamicTest> = cases.filter { it.getValue("bytes") !is JsonNull }.map { case ->
        DynamicTest.dynamicTest(case.text("why")) {
            val written = wireText(ResourceRepresentation.serializer(), ResourceRepresentation(data = Binary(bytesOf(case.text("bytes"))), contentType = "application/octet-stream"))
            assertEquals(JsonPrimitive(case.text("text")), Json.parseToJsonElement(written).jsonObject.getValue("data"))
        }
    }
}
