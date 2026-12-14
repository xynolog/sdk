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

/**
 * Texts that are no JSON (RFC 8259): a bare word, and a string holding a raw
 * character below U+0020, wherever they are.
 */
private val NO_JSON = listOf(
    "NaN", "Infinity", "-Infinity", "undefined", "foo", "TRUE", "True", "False", "NULL", "nul",
    """{"a":NaN}""", """{"a":{"b":[1,Infinity]}}""", """[-Infinity]""", """{"a":undefined}""", """[true,TRUE]""",
    "01", "+1", ".5", "1.", "0x1", "1e", "-",
    "{foo:1}", """{"a":1,}""", "[1,]", "'a'", """{"a":1} x""", "[1 2]", "",
) + listOf('\u0000', '\u0001', '\t', '\n', '\r', '\u001f').flatMap { raw ->
    listOf("\"a${raw}b\"", """{"a${raw}b":1}""", """{"a":["x","b$raw"]}""", """{"a":"\\$raw"}""")
}

/** Texts the stream reads as JSON that are none off it, each with the value the stream holds: each holds a number past the greatest finite double. */
private val PAST_DOUBLE = listOf("1e400", "-1e400", "1" + "0".repeat(400), "1e9223372036854775808").map { it to JsonUnquotedLiteral(it) } + listOf(
    """{"a":{"b":[1,1e400]}}""" to JsonObject(mapOf("a" to JsonObject(mapOf("b" to JsonArray(listOf(JsonUnquotedLiteral("1"), JsonUnquotedLiteral("1e400"))))))),
    """{"a":1,"b":-1e400}""" to JsonObject(mapOf("a" to JsonUnquotedLiteral("1"), "b" to JsonUnquotedLiteral("-1e400"))),
)

/** JSON texts, each with the value it holds. */
private val JSON = listOf(
    "\"NaN\"" to JsonPrimitive("NaN"),
    "true" to JsonPrimitive(true),
    "null" to JsonNull,
    "1e-9223372036854775809" to JsonUnquotedLiteral("1e-9223372036854775809"),
    "0e9223372036854775808" to JsonUnquotedLiteral("0e9223372036854775808"),
    "1.7976931348623157e308" to JsonUnquotedLiteral("1.7976931348623157e308"),
    "\"a\\u0001b\\u001fc\"" to JsonPrimitive("a\u0001b\u001fc"),
    "\"a\u007fb\"" to JsonPrimitive("a\u007fb"),
    """{"a\nb":"\\"}""" to JsonObject(mapOf("a\nb" to JsonPrimitive("\\"))),
    """{"a":[-0.5E+3,"x",null,false,{}]}""" to JsonObject(
        mapOf("a" to JsonArray(listOf(JsonUnquotedLiteral("-0.5E+3"), JsonPrimitive("x"), JsonNull, JsonPrimitive(false), JsonObject(emptyMap())))),
    ),
)

/** `text` as a test is named: a character below U+0020 escaped, as a test report can hold no other. */
private fun shown(text: String): String = text.take(40).map { if (it < ' ') "\\u%04x".format(it.code) else "$it" }.joinToString("")

/** The SDK reads what it is given as JSON, and nothing else. */
class JsonTextTest {
    @TestFactory
    fun aTextThatIsNoJsonIsRefusedABareWordAnywhereAmongThem(): List<DynamicTest> = NO_JSON.map { text ->
        DynamicTest.dynamicTest("the text ${shown(text)}") {
            assertThrows(SerializationException::class.java) { jsonOf(text) }
            assertThrows(SerializationException::class.java) { lineJsonOf(text) }
        }
    }

    @TestFactory
    fun aNumberPastTheGreatestDoubleIsNoJsonOffTheStream(): List<DynamicTest> = PAST_DOUBLE.map { (text, value) ->
        DynamicTest.dynamicTest("the text ${shown(text)}") {
            assertThrows(SerializationException::class.java) { jsonOf(text) }
            assertEquals(value, lineJsonOf(text))
        }
    }

    @TestFactory
    fun aJsonTextIsReadAsTheValueItHolds(): List<DynamicTest> = JSON.map { (text, value) ->
        DynamicTest.dynamicTest("the text ${shown(text)}") {
            assertEquals(value, jsonOf(text))
            assertEquals(value, lineJsonOf(text))
        }
    }
}
