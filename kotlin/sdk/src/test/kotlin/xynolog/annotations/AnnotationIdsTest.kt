package xynolog.annotations

import kotlinx.serialization.json.JsonElement
import kotlinx.serialization.json.JsonNull
import kotlinx.serialization.json.JsonObject
import kotlinx.serialization.json.JsonPrimitive
import org.junit.jupiter.api.Assertions.assertEquals
import org.junit.jupiter.api.Assertions.assertThrows
import org.junit.jupiter.api.Assertions.assertTrue
import org.junit.jupiter.api.DynamicTest
import org.junit.jupiter.api.Test
import org.junit.jupiter.api.TestFactory
import xynolog.PROTOCOL
import xynolog.identifiers.AnnotationId
import xynolog.identifiers.ResourceId
import xynolog.protocoldata.AnnotationsIdCasesCasesItem
import xynolog.protocoldata.AnnotationsIdCasesMotivation
import xynolog.protocoldata.ProtocolData
import xynolog.types.Motivation
import xynolog.types.wireJson
import java.math.BigInteger

/** The id a builder gives an annotation, held to protocol/specs/src/annotations/id-cases.json. */
class AnnotationIdsTest {
    private val cases = ProtocolData.annotationsIdCases(PROTOCOL).cases

    /** The SDK's motivation the table states, read from the word the wire spells it as. */
    private fun motivationOf(stated: AnnotationsIdCasesMotivation) = wireJson.decodeFromJsonElement(Motivation.serializer(), JsonPrimitive(stated.value))

    /** What a case says of the annotation: its words for it, and its body. */
    private fun AnnotationsIdCasesCasesItem.said(): Pair<String, JsonElement?> = when (this) {
        is AnnotationsIdCasesCasesItem.Derived -> value.why to value.body
        is AnnotationsIdCasesCasesItem.Refused -> value.why to value.body
    }

    /** The refusal of a body holding a whole number past 2^53, as `derive` throws it. */
    private fun assertRefusedPast2To53(why: String, derive: () -> AnnotationId) {
        val refused = assertThrows(IllegalArgumentException::class.java, { val _ = derive() }, why)
        assertTrue("past 2^53" in refused.message.orEmpty(), refused.message)
    }

    @Test
    fun theRunnerFoundTheTablesCasesOfBothKindsAndNoneStatesABodyThatIsNull() {
        assertTrue(cases.size >= 20)
        assertTrue(cases.any { it is AnnotationsIdCasesCasesItem.Derived })
        assertTrue(cases.any { it is AnnotationsIdCasesCasesItem.Refused })
        assertEquals(emptyList<String>(), cases.map { it.said() }.filter { (_, body) -> body is JsonNull }.map { (why) -> why })
    }

    @TestFactory
    fun anAnnotationsIdIsWhatTheTableSays(): List<DynamicTest> = cases.map { case ->
        when (case) {
            is AnnotationsIdCasesCasesItem.Derived -> with(case.value) {
                DynamicTest.dynamicTest(why) {
                    assertEquals(AnnotationId(id), annotationIdFor(ResourceId(resourceId), motivationOf(motivation), anchor, body))
                }
            }
            is AnnotationsIdCasesCasesItem.Refused -> with(case.value) {
                DynamicTest.dynamicTest(why) {
                    assertRefusedPast2To53(why) { annotationIdFor(ResourceId(resourceId), motivationOf(motivation), anchor, body) }
                }
            }
        }
    }

    @Test
    fun aWholeNumberIsItsDigitsHoweverItIsWritten() {
        // JSON has one kind of number: seven is 7 whether it is written 7 or 7.0.
        fun said(seven: String) = wireJson.parseToJsonElement("""{"type":"TextualBody","value":"seven","Value":$seven}""")
        assertEquals(annotationIdFor(ResourceId("res-1"), Motivation.Commenting, "0:1:a", said("7")), annotationIdFor(ResourceId("res-1"), Motivation.Commenting, "0:1:a", said("7.0")))
    }

    private fun idOf(number: JsonElement) = annotationIdFor(ResourceId("res-1"), Motivation.Commenting, "0:1:a", JsonObject(mapOf("type" to JsonPrimitive("TextualBody"), "value" to JsonPrimitive("n"), "Value" to number)))

    private fun idOf(number: String) = idOf(wireJson.parseToJsonElement(number))

    @Test
    fun aWholeNumberIsTheDigitsOfTheNumberItExactlyIs() {
        for (zero in listOf("0e9223372036854775808", "-0.0", "0.0")) assertEquals(idOf("0"), idOf(zero), "$zero is exactly 0, whatever its exponent")
        for (twoTo53 in listOf("9007199254740992.0", "9.007199254740992e15")) assertEquals(idOf("9007199254740992"), idOf(twoTo53), "$twoTo53 is 2^53, written as its digits")
        assertEquals(idOf("1000000"), idOf("1e6"), "written as its digits, never with an exponent")
        for (unwritable in listOf("1e-9223372036854775809", "1e9223372036854775808")) {
            assertThrows(IllegalArgumentException::class.java, { idOf(unwritable) }, "$unwritable is no whole number a canonical text writes")
        }
        for (past in listOf("9007199254740993", "9007199254740993.0", "9.007199254740993e15", "-9007199254740993", "1e21", "1e999999999")) {
            assertRefusedPast2To53("$past is past 2^53") { idOf(past) }
        }
    }

    @Test
    fun aWholeNumberACallerGivesPast2To53IsRefusedWhateverItsType() {
        val twoTo53 = 9007199254740992L
        for (past in listOf<Number>(twoTo53 + 1, -twoTo53 - 1, Long.MIN_VALUE, BigInteger.TWO.pow(63), 9007199254740994.0, -9007199254740994.0, 1e21)) {
            assertRefusedPast2To53("$past is past 2^53") { idOf(JsonPrimitive(past)) }
        }
        assertEquals(idOf(JsonPrimitive(twoTo53)), idOf(JsonPrimitive(twoTo53.toDouble())), "the double 2^53 is 2^53, written as its digits")
        assertEquals(idOf(JsonPrimitive(-twoTo53)), idOf(JsonPrimitive(-twoTo53.toDouble())))
    }

    @Test
    fun aNumberThatIsNotWholeHasNoFormTheRuleStatesAndIsRefused() {
        val half = wireJson.parseToJsonElement("""{"type":"TextualBody","value":"half","Value":0.5}""")
        val refused = assertThrows(IllegalArgumentException::class.java) { annotationIdFor(ResourceId("res-1"), Motivation.Commenting, "0:1:a", half) }
        assertTrue("not a whole number" in refused.message.orEmpty(), refused.message)
    }
}
