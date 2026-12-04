package xynolog.annotations

import kotlinx.serialization.json.JsonObject
import kotlinx.serialization.json.jsonArray
import kotlinx.serialization.json.jsonObject
import kotlinx.serialization.json.jsonPrimitive
import org.junit.jupiter.api.Assertions.assertEquals
import org.junit.jupiter.api.Assertions.assertNotEquals
import org.junit.jupiter.api.Assertions.assertThrows
import org.junit.jupiter.api.Assertions.assertTrue
import org.junit.jupiter.api.DynamicTest
import org.junit.jupiter.api.Test
import org.junit.jupiter.api.TestFactory
import xynolog.Spec
import xynolog.identifiers.AnnotationId
import xynolog.identifiers.ResourceId
import xynolog.types.Motivation
import xynolog.types.wireJson

/** The id a builder gives an annotation, held to protocol/specs/src/annotations/id-cases.json. */
class AnnotationIdsTest {
    private val cases: List<JsonObject> = Spec.read("annotations/id-cases.json").jsonObject.getValue("cases").jsonArray.map { it.jsonObject }

    private fun JsonObject.text(name: String) = getValue(name).jsonPrimitive.content

    private fun motivation(case: JsonObject) = wireJson.decodeFromJsonElement(Motivation.serializer(), case.getValue("motivation"))

    @Test
    fun theRunnerFoundTheTablesCasesAndNoneStatesABodyThatIsNull() {
        assertTrue(cases.size >= 20)
        assertEquals(emptyList<String>(), cases.filter { it["body"] is kotlinx.serialization.json.JsonNull }.map { it.text("why") })
    }

    @TestFactory
    fun anAnnotationsIdIsWhatTheTableSays(): List<DynamicTest> = cases.map { case ->
        DynamicTest.dynamicTest(case.text("why")) {
            assertEquals(AnnotationId(case.text("id")), annotationIdFor(ResourceId(case.text("resourceId")), motivation(case), case.text("anchor"), case["body"]))
        }
    }

    @Test
    fun aWholeNumberIsItsDigitsHoweverItIsWritten() {
        // JSON has one kind of number: seven is 7 whether it is written 7 or 7.0.
        fun said(seven: String) = wireJson.parseToJsonElement("""{"type":"TextualBody","value":"seven","Value":$seven}""")
        assertEquals(annotationIdFor(ResourceId("res-1"), Motivation.Commenting, "0:1:a", said("7")), annotationIdFor(ResourceId("res-1"), Motivation.Commenting, "0:1:a", said("7.0")))
    }

    @Test
    fun aWholeNumberIsTheDigitsOfTheNumberItExactlyIs() {
        fun id(number: String) = annotationIdFor(ResourceId("res-1"), Motivation.Commenting, "0:1:a", wireJson.parseToJsonElement("""{"type":"TextualBody","value":"n","Value":$number}"""))
        for (zero in listOf("0e9223372036854775808", "-0.0", "0.0")) assertEquals(id("0"), id(zero), "$zero is exactly 0, whatever its exponent")
        assertEquals(id("9007199254740993"), id("9007199254740993.0"), "an integer keeps its digits, however it is written")
        assertNotEquals(id("9007199254740992"), id("9007199254740993"), "and is not the double nearest it")
        assertEquals(id("1000000000000000000000"), id("1e21"), "written as its digits, never with an exponent")
        for (unwritable in listOf("1e-9223372036854775809", "1e9223372036854775808")) {
            assertThrows(IllegalArgumentException::class.java, { id(unwritable) }, "$unwritable is no whole number a canonical text writes")
        }
    }

    @Test
    fun aNumberThatIsNotWholeHasNoFormTheRuleStatesAndIsRefused() {
        val half = wireJson.parseToJsonElement("""{"type":"TextualBody","value":"half","Value":0.5}""")
        val refused = assertThrows(IllegalArgumentException::class.java) { annotationIdFor(ResourceId("res-1"), Motivation.Commenting, "0:1:a", half) }
        assertTrue("whole" in refused.message.orEmpty())
    }
}
