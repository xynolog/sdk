package xynolog.types

import kotlinx.serialization.SerializationException
import kotlinx.serialization.json.JsonArray
import kotlinx.serialization.json.JsonNull
import kotlinx.serialization.json.JsonObject
import kotlinx.serialization.json.JsonPrimitive
import kotlinx.serialization.json.JsonUnquotedLiteral
import org.junit.jupiter.api.Assertions.assertEquals
import org.junit.jupiter.api.Assertions.assertThrows
import org.junit.jupiter.api.DynamicTest
import org.junit.jupiter.api.TestFactory

/** Texts that are no JSON (RFC 8259), a bare word among them wherever it is. */
private val NO_JSON = listOf(
    "NaN", "Infinity", "-Infinity", "undefined", "foo", "TRUE", "True", "False", "NULL", "nul",
    """{"a":NaN}""", """{"a":{"b":[1,Infinity]}}""", """[-Infinity]""", """{"a":undefined}""", """[true,TRUE]""",
    "01", "+1", ".5", "1.", "0x1", "1e", "-",
    "{foo:1}", """{"a":1,}""", "[1,]", "'a'", """{"a":1} x""", "[1 2]", "",
)

/** JSON texts, each with the value it holds. */
private val JSON = listOf(
    "\"NaN\"" to JsonPrimitive("NaN"),
    "true" to JsonPrimitive(true),
    "null" to JsonNull,
    "1e-9223372036854775809" to JsonUnquotedLiteral("1e-9223372036854775809"),
    "0e9223372036854775808" to JsonUnquotedLiteral("0e9223372036854775808"),
    "1e400" to JsonUnquotedLiteral("1e400"),
    """{"a":[-0.5E+3,"x",null,false,{}]}""" to JsonObject(
        mapOf("a" to JsonArray(listOf(JsonUnquotedLiteral("-0.5E+3"), JsonPrimitive("x"), JsonNull, JsonPrimitive(false), JsonObject(emptyMap())))),
    ),
)

/** The SDK reads what it is given as JSON, and nothing else. */
class JsonTextTest {
    @TestFactory
    fun aTextThatIsNoJsonIsRefusedABareWordAnywhereAmongThem(): List<DynamicTest> = NO_JSON.map { text ->
        DynamicTest.dynamicTest("the text $text") {
            assertThrows(SerializationException::class.java) { jsonOf(text) }
        }
    }

    @TestFactory
    fun aJsonTextIsReadAsTheValueItHolds(): List<DynamicTest> = JSON.map { (text, value) ->
        DynamicTest.dynamicTest("the text $text") {
            assertEquals(value, jsonOf(text))
        }
    }
}
