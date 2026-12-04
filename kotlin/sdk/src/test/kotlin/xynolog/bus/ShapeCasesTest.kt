package xynolog.bus

import kotlinx.serialization.json.JsonElement
import kotlinx.serialization.json.JsonObject
import kotlinx.serialization.json.JsonPrimitive
import kotlinx.serialization.json.boolean
import kotlinx.serialization.json.jsonArray
import kotlinx.serialization.json.jsonObject
import kotlinx.serialization.json.jsonPrimitive
import org.junit.jupiter.api.Assertions.assertEquals
import org.junit.jupiter.api.Assertions.assertNotEquals
import org.junit.jupiter.api.Assertions.assertTrue
import org.junit.jupiter.api.DynamicTest
import org.junit.jupiter.api.Test
import org.junit.jupiter.api.TestFactory
import xynolog.Spec
import xynolog.errors.CODE_VOCABULARIES
import xynolog.types.Fault
import xynolog.types.FrameRefusalReason
import xynolog.types.wireJson
import kotlin.io.path.name

/** The first fault of a value as a schema Protocol states, held to protocol/specs/src/client/shape-cases.json. */
class ShapeCasesTest {
    private val cases: List<JsonObject> = Spec.read("client/shape-cases.json").jsonObject.getValue("cases").jsonArray.map { it.jsonObject }

    private fun JsonObject.text(name: String) = getValue(name).jsonPrimitive.content

    /** The fault a case states: none for a value that is read, and its `member` and `reason` for one that is refused. */
    private fun stated(case: JsonObject): Fault? =
        if (case["refused"]?.jsonPrimitive?.boolean == true) {
            Fault(case.text("member"), wireJson.decodeFromJsonElement(FrameRefusalReason.serializer(), case.getValue("reason")))
        } else {
            null
        }

    @Test
    fun theRunnerFoundTheTablesCases() {
        assertTrue(cases.isNotEmpty(), "shape-cases.json states no case")
    }

    @TestFactory
    fun aValuesFirstFaultIsTheOneTheTableStates(): List<DynamicTest> = cases.map { case ->
        DynamicTest.dynamicTest(case.text("why")) {
            val schema = case.text("schema")
            assertTrue(schema in REQUIRED_SCHEMAS, "the table has no schema $schema")
            assertEquals(stated(case), faultOfSchema(schema, case.getValue("value")), "${case.getValue("value")} as $schema")
        }
    }

    /** What the schema [schema], its file under specs/src, states is a code (`x-xynolog-codes`): each vocabulary it names, by its member, empty for the value itself. */
    private fun codedMembers(schema: String): Map<String, List<String>> {
        val file = Spec.jsonFiles(Spec.src).single { it.name == "$schema.json" }
        val stated = Spec.read(Spec.src.relativize(file).toString()).jsonObject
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
            val value = case.getValue("value")
            val refusedAt = if (case["refused"]?.jsonPrimitive?.boolean == true) case.text("member") else null
            for ((member, names) in codedMembers(case.text("schema"))) {
                val at: JsonElement? = if (member.isEmpty()) value else (value as? JsonObject)?.get(member)
                val code = (at as? JsonPrimitive)?.takeIf { it.isString }?.content ?: continue
                held++
                val isCode = names.any { code in CODE_VOCABULARIES.getValue(it) }
                assertNotEquals(refusedAt == member, isCode, "${case.text("why")}: $code is a code of $names")
            }
        }
        assertTrue(held > 0, "no case's schema states x-xynolog-codes")
    }
}
