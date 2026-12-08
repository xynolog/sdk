package xynolog.identifiers

import kotlinx.serialization.KSerializer
import kotlinx.serialization.SerializationException
import kotlinx.serialization.json.JsonPrimitive
import kotlinx.serialization.json.jsonArray
import kotlinx.serialization.json.jsonObject
import kotlinx.serialization.json.jsonPrimitive
import kotlinx.serialization.serializer
import org.junit.jupiter.api.Assertions.assertEquals
import org.junit.jupiter.api.Assertions.assertNull
import org.junit.jupiter.api.Assertions.assertThrows
import org.junit.jupiter.api.Assertions.assertTrue
import org.junit.jupiter.api.Test
import xynolog.Spec
import xynolog.types.wireJson

/** Each kind of id holds what protocol/specs/src/identifiers/kinds.json says it accepts and refuses, made, parsed and decoded alike. */
class KindsTest {
    private val kinds = Spec.read("identifiers/kinds.json").jsonObject.getValue("kinds").jsonArray.map { it.jsonObject }

    /** How each kind is made and parsed: a census of the kinds, held to the table below. */
    private val made: Map<String, (String) -> Any> = mapOf("ResourceId" to ::ResourceId, "AnnotationId" to ::AnnotationId, "JobId" to ::JobId, "UserId" to ::UserId, "KbDid" to ::KbDid)
    private val parsed: Map<String, (String) -> Any?> =
        mapOf("ResourceId" to ResourceId::parse, "AnnotationId" to AnnotationId::parse, "JobId" to JobId::parse, "UserId" to UserId::parse, "KbDid" to KbDid::parse)

    private fun decoded(kind: String, id: String): Any {
        val type: KSerializer<Any> = serializer(Class.forName("xynolog.identifiers.$kind"))
        return wireJson.decodeFromString(type, JsonPrimitive(id).toString())
    }

    private fun cases(kind: Map<String, *>, said: String): List<String> =
        (kind.getValue(said) as kotlinx.serialization.json.JsonArray).map { it.jsonObject.getValue("id").jsonPrimitive.content }

    @Test
    fun everyKindTheTableNamesIsMadeAndParsedHere() {
        val named = kinds.map { it.getValue("schema").jsonPrimitive.content }.toSet()
        assertEquals(named, made.keys)
        assertEquals(named, parsed.keys)
    }

    @Test
    fun eachKindAcceptsWhatItsRuleAccepts() {
        var held = 0
        for (kind in kinds) {
            val name = kind.getValue("schema").jsonPrimitive.content
            for (id in cases(kind, "accepts")) {
                val id1 = made.getValue(name)(id)
                assertEquals(id1, parsed.getValue(name)(id), "$name.parse(\"$id\")")
                assertEquals(id1, decoded(name, id), "$name decoded from \"$id\"")
                assertEquals(id, id1.toString(), "$name(\"$id\") as text")
                held += 1
            }
        }
        assertTrue(held >= 8)
    }

    @Test
    fun eachKindRefusesWhatItsRuleRefuses() {
        var held = 0
        for (kind in kinds) {
            val name = kind.getValue("schema").jsonPrimitive.content
            for (id in cases(kind, "refuses")) {
                val refused = assertThrows(InvalidIdentifier::class.java, { made.getValue(name)(id) }, "$name(\"$id\")")
                assertEquals(name, refused.kind)
                assertEquals(id, refused.value)
                assertNull(parsed.getValue(name)(id), "$name.parse(\"$id\")")
                assertThrows(SerializationException::class.java, { decoded(name, id) }, "$name decoded from \"$id\"")
                held += 1
            }
        }
        assertTrue(held >= 8)
    }

    @Test
    fun aRefusalSaysTheRuleItWasHeldTo() {
        val refused = assertThrows(InvalidIdentifier::class.java) { ResourceId("a b") }
        assertEquals(ResourceId.PATTERN, refused.pattern)
        assertEquals(Spec.read("components/schemas/ResourceId.json").jsonObject.getValue("pattern").jsonPrimitive.content, ResourceId.PATTERN)
    }

    /** Every code point the spec's `\s` names: ECMA-262's white space and line terminators. */
    private val ecmaWhiteSpace =
        (0x09..0x0D) + listOf(0x20, 0xA0, 0x1680) + (0x2000..0x200A) + listOf(0x2028, 0x2029, 0x202F, 0x205F, 0x3000, 0xFEFF)

    private fun around(point: Int) = "did:web:a" + String(Character.toChars(point)) + "b"

    @Test
    fun aUserIdHoldsWhiteSpaceAsEcma262ReadsIt() {
        for (point in ecmaWhiteSpace) assertNull(UserId.parse(around(point)), "U+%04X".format(point))
        for (point in listOf(0x1C, 0x1F, 0x85, 0x180E, 0x200B)) assertEquals(around(point), UserId.parse(around(point))?.value, "U+%04X".format(point))
    }
}
