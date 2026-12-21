package xynolog.bus

import kotlinx.serialization.json.JsonElement
import kotlinx.serialization.json.JsonObject
import kotlinx.serialization.json.JsonPrimitive
import kotlinx.serialization.json.jsonArray
import kotlinx.serialization.json.jsonObject
import kotlinx.serialization.json.jsonPrimitive
import org.junit.jupiter.api.Assertions.assertEquals
import org.junit.jupiter.api.Assertions.assertNotEquals
import org.junit.jupiter.api.Assertions.assertNull
import org.junit.jupiter.api.Assertions.assertTrue
import org.junit.jupiter.api.DynamicTest
import org.junit.jupiter.api.Test
import org.junit.jupiter.api.TestFactory
import xynolog.PROTOCOL
import xynolog.errors.CODE_VOCABULARIES
import xynolog.protocoldata.ClientShapeCasesCasesItem
import xynolog.protocoldata.ClientShapeCasesFrameRefusalReason
import xynolog.protocoldata.ProtocolData
import xynolog.schemaNamed
import xynolog.types.Fault
import xynolog.types.FrameRefusalReason
import xynolog.types.wireJson

/** The first fault of a value as a schema Protocol states, held to protocol/specs/src/client/shape-cases.json. */
class ShapeCasesTest {
    private val cases: List<ClientShapeCasesCasesItem> = ProtocolData.clientShapeCases(PROTOCOL).cases

    /** What every case states, read or refused: why, the schema, and the value. */
    private fun ClientShapeCasesCasesItem.stated(): Triple<String, String, JsonElement> = when (this) {
        is ClientShapeCasesCasesItem.ShapeAccepted -> Triple(value.why, value.schema, value.value)
        is ClientShapeCasesCasesItem.ShapeRefused -> Triple(value.why, value.schema, value.value)
    }

    /** `reason`, as the SDK states a refusal's reason. */
    private fun reasonOf(reason: ClientShapeCasesFrameRefusalReason): FrameRefusalReason = wireJson.decodeFromJsonElement(FrameRefusalReason.serializer(), JsonPrimitive(reason.value))

    /** The fault a case states: none for a value that is read, and its `member` and `reason` for one that is refused. */
    private fun fault(case: ClientShapeCasesCasesItem): Fault? = when (case) {
        is ClientShapeCasesCasesItem.ShapeAccepted -> null
        is ClientShapeCasesCasesItem.ShapeRefused -> Fault(case.value.member, reasonOf(case.value.reason))
    }

    @Test
    fun theRunnerFoundTheTablesCases() {
        assertTrue(cases.isNotEmpty(), "the table states no case")
    }

    @TestFactory
    fun aValuesFirstFaultIsTheOneTheTableStates(): List<DynamicTest> = cases.map { case ->
        val (why, schema, value) = case.stated()
        DynamicTest.dynamicTest(why) {
            assertTrue(schema in REQUIRED_SCHEMAS, "the table has no schema $schema")
            assertEquals(fault(case), faultOfSchema(schema, value), "$value as $schema")
        }
    }

    /** A text's repetitions are longer than a reader that calls itself for each of them reads. */
    @Test
    fun aTextOfAnyLengthIsHeldToItsPattern() {
        val repeated = "a" + "-b".repeat(100_000)
        assertNull(faultOfSchema("RunInstance", JsonPrimitive(repeated)))
        assertEquals(Fault("", FrameRefusalReason.Malformed), faultOfSchema("RunInstance", JsonPrimitive("$repeated-")))
    }

    /** What the schema [schema], the one whose file is `[schema].json`, states is a code (`x-xynolog-codes`): each vocabulary it names, by its member, empty for the value itself. */
    private fun codedMembers(schema: String): Map<String, List<String>> {
        val stated = schemaNamed(schema).jsonObject
        val members = mapOf("" to stated) + (stated["properties"]?.jsonObject ?: emptyMap())
        return members.mapNotNull { (member, held) ->
            (held as? JsonObject)?.get("x-xynolog-codes")?.let { names -> member to names.jsonArray.map { it.jsonPrimitive.content } }
        }.toMap()
    }

    /** Each case's text that its schema states is a code (`x-xynolog-codes`) is one of the codes [CODE_VOCABULARIES] gives the vocabularies the keyword names, unless the case refuses it there. */
    @Test
    fun aCodeIsOneOfTheCodesOfTheVocabulariesItsSchemaNames() {
        var held = 0
        for (case in cases) {
            val (why, schema, value) = case.stated()
            val refusedAt = fault(case)?.member
            for ((member, names) in codedMembers(schema)) {
                val at: JsonElement? = if (member.isEmpty()) value else (value as? JsonObject)?.get(member)
                val code = (at as? JsonPrimitive)?.takeIf { it.isString }?.content ?: continue
                held++
                val isCode = names.any { code in CODE_VOCABULARIES.getValue(it) }
                assertNotEquals(refusedAt == member, isCode, "$why: $code is a code of $names")
            }
        }
        assertTrue(held > 0, "no case's schema states x-xynolog-codes")
    }
}
