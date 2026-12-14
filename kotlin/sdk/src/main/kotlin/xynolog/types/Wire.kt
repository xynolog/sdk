package xynolog.types

import kotlinx.serialization.KSerializer
import kotlinx.serialization.Serializable
import kotlinx.serialization.SerializationException
import kotlinx.serialization.SerializationStrategy
import kotlinx.serialization.descriptors.PrimitiveKind
import kotlinx.serialization.descriptors.PrimitiveSerialDescriptor
import kotlinx.serialization.descriptors.SerialDescriptor
import kotlinx.serialization.encoding.Decoder
import kotlinx.serialization.encoding.Encoder
import kotlinx.serialization.json.Json
import kotlinx.serialization.json.JsonArray
import kotlinx.serialization.json.JsonDecoder
import kotlinx.serialization.json.JsonElement
import kotlinx.serialization.json.JsonEncoder
import kotlinx.serialization.json.JsonNull
import kotlinx.serialization.json.JsonObject
import kotlinx.serialization.json.JsonPrimitive
import kotlinx.serialization.json.JsonUnquotedLiteral
import kotlinx.serialization.json.booleanOrNull
import java.math.BigDecimal
import java.math.MathContext
import java.math.RoundingMode
import kotlin.math.abs

/**
 * How the SDK reads and writes the protocol. A property left out stays left
 * out (no defaults are written), a null stays null, and a property an object
 * does not name is refused by an object whose schema admits none and ignored
 * by the rest, which the generator marks to ignore what a later gateway adds.
 */
internal val wireJson: Json = Json { encodeDefaults = false }

/** JSON's number (RFC 8259 § 6). */
internal val JSON_NUMBER = Regex("-?(?:0|[1-9][0-9]*)(?:\\.[0-9]+)?(?:[eE][+-]?[0-9]+)?")

/**
 * `text` read as JSON (RFC 8259): the SDK's one reader of a JSON text. Every
 * response body, stored value and token's claims the SDK reads is read by it,
 * and so is each line a conformance driver is sent. Text that is no JSON is
 * refused with a [SerializationException], as [lineJsonOf] refuses it, and so
 * is text holding, anywhere, a number whose text rounds past the greatest
 * finite double (`1e400`), which no SDK can hold (I-JSON, RFC 7493 § 2.2).
 */
public fun jsonOf(text: String): JsonElement {
    val value = lineJsonOf(text)
    if (holdsPastDouble(value)) throw SerializationException("a number past the greatest finite double is no JSON")
    return value
}

/**
 * `text`, a line of the stream, read as JSON: as [jsonOf] reads it, but a
 * number past the greatest finite double is held as its text, so that the
 * stream refuses its frame at the member that holds it. Text that is no JSON
 * is refused with a [SerializationException], and so is text holding a bare
 * word anywhere (`NaN`, `Infinity`, `undefined`), which kotlinx's reader takes
 * for a literal, or a string holding a raw character below U+0020, in a value
 * or a member's name, which kotlinx's reader takes as it came.
 */
internal fun lineJsonOf(text: String): JsonElement {
    val value = wireJson.parseToJsonElement(text)
    bareWordIn(value)?.let { throw SerializationException("$it is no JSON") }
    rawControlIn(text)?.let { throw SerializationException("a raw U+%04X in a string is no JSON".format(it.code)) }
    return value
}

/** The first literal `value` holds that JSON has none of: one neither `true`, `false`, `null` nor a number. */
private fun bareWordIn(value: JsonElement): String? = when (value) {
    is JsonObject -> value.values.firstNotNullOfOrNull(::bareWordIn)
    is JsonArray -> value.firstNotNullOfOrNull(::bareWordIn)
    is JsonPrimitive -> value.content.takeUnless { value.isString || value is JsonNull || it == "true" || it == "false" || JSON_NUMBER.matches(it) }
}

/** The first character below U+0020 a string of the JSON `text` holds raw, which RFC 8259 (§ 7) has escaped. */
private fun rawControlIn(text: String): Char? {
    var inString = false
    var escaped = false
    for (c in text) {
        when {
            !inString -> inString = c == '"'
            escaped -> escaped = false
            c == '\\' -> escaped = true
            c == '"' -> inString = false
            c < ' ' -> return c
        }
    }
    return null
}

/** Whether `value` holds, anywhere, a number whose text rounds past the greatest finite double, to an infinity. */
private fun holdsPastDouble(value: JsonElement): Boolean = when (value) {
    is JsonObject -> value.values.any(::holdsPastDouble)
    is JsonArray -> value.any(::holdsPastDouble)
    is JsonPrimitive -> isPastDouble(value)
}

/** Whether `value` is a number whose text rounds past the greatest finite double, to an infinity. */
internal fun isPastDouble(value: JsonPrimitive): Boolean = numberOf(value)?.isInfinite() == true

/**
 * The number `value` is, when it is one: the double nearest its text, however
 * it is written (protocol/specs/src/json/number-cases.json). So `1`, `1.0` and
 * `1e0` are one number, and `0e9223372036854775808` and
 * `1e-9223372036854775809` are each 0. A literal that is no number, a bare
 * word [jsonOf] refuses, is none. Every reading of a number the SDK makes is
 * this one.
 */
internal fun numberOf(value: JsonElement): Double? =
    (value as? JsonPrimitive)?.takeUnless { it.isString || it is JsonNull || it.booleanOrNull != null }?.content?.toDoubleOrNull()

/** The number `value` is, when it is an integer: a number whose double has no fractional part, whatever its exponent. */
internal fun integerOf(value: JsonElement): Double? = numberOf(value)?.takeIf { it % 1.0 == 0.0 }

/** Whether `value` is `one`: a number is one whose double is its, and a text, a boolean and null are each only themselves. */
internal fun isValue(one: JsonPrimitive, value: JsonElement): Boolean = when {
    value !is JsonPrimitive -> false
    one is JsonNull || value is JsonNull -> one == value
    one.isString || value.isString -> one.isString && value.isString && one.content == value.content
    one.booleanOrNull != null || value.booleanOrNull != null -> one.booleanOrNull == value.booleanOrNull
    else -> numberOf(one).let { it != null && it == numberOf(value) }
}

/**
 * The text the SDK writes `value` as, on the wire and off it: [wireJson]'s,
 * with each number in it by [numbered]. A number a payload carries without
 * reading it, as an open payload's member, is written by the rule as a
 * `number` member is.
 */
internal fun <T> wireText(serializer: SerializationStrategy<T>, value: T): String = numbered(wireJson.encodeToJsonElement(serializer, value)).toString()

/**
 * `value`, each number in it written as [WireNumberSerializer] writes one
 * (protocol/specs/src/json/number-cases.json): the double nearest its text, by
 * [numberText], whatever text it was read as. An integer within 2^53 in
 * magnitude is written as its digits, so a typed one its schema bounds there
 * keeps them.
 */
internal fun numbered(value: JsonElement): JsonElement = when (value) {
    is JsonObject -> JsonObject(value.mapValues { (_, member) -> numbered(member) })
    is JsonArray -> JsonArray(value.map { numbered(it) })
    is JsonPrimitive -> numberOf(value)?.let { JsonUnquotedLiteral(numberText(finite(it))) } ?: value
}

/**
 * A protocol `number`: a `Double`, written as [WireNumberSerializer] writes
 * it. The generated types hold every `number` as one.
 */
public typealias WireNumber =
    @Serializable(with = WireNumberSerializer::class)
    Double

/**
 * A `number` as RFC 8785 writes it (§ 3.2.2.3), as ECMA-262's
 * Number::toString writes the double, in the fewest digits that read back as
 * it: a whole one below 10^21 in magnitude as its digits (`3`, `100`), one of
 * at least 10^-6 below 10^21 as a decimal (`0.5`, `0.000001`), any other with
 * an exponent (`1e+21`, `1e-7`), and `-0.0` as `0`. It is read as the double
 * nearest its text.
 */
internal object WireNumberSerializer : KSerializer<Double> {
    // Named outside xynolog.types, whose names the Required table reads as component schemas.
    override val descriptor: SerialDescriptor = PrimitiveSerialDescriptor("xynolog.number", PrimitiveKind.DOUBLE)

    override fun serialize(encoder: Encoder, value: Double) {
        val json = encoder as? JsonEncoder ?: throw SerializationException("a number is written as JSON alone")
        json.encodeJsonElement(JsonUnquotedLiteral(numberText(finite(value))))
    }

    override fun deserialize(decoder: Decoder): Double {
        val json = decoder as? JsonDecoder ?: throw SerializationException("a number is read from JSON alone")
        return json.decodeDouble()
    }
}

/** `value`, when it is finite: JSON has no text for a NaN or an infinity, so one is refused (RFC 8785 § 3.2.2.3). */
internal fun finite(value: Double): Double = if (value.isFinite()) value else throw SerializationException("$value is no JSON number")

/**
 * The text of a finite `value`, as ECMA-262's Number::toString lays out its
 * shortest digits d1..dk and exponent n, where `value` is 0.d1..dk × 10^n.
 */
internal fun numberText(value: Double): String {
    if (value == 0.0) return "0"
    val shortest = shortestDecimal(abs(value))
    val digits = shortest.unscaledValue().toString()
    val k = digits.length
    val n = k - shortest.scale()
    val magnitude = when {
        n in k..21 -> digits + "0".repeat(n - k)
        n in 1..21 -> "${digits.substring(0, n)}.${digits.substring(n)}"
        n in -5..0 -> "0.${"0".repeat(-n)}$digits"
        else -> {
            val point = if (k == 1) digits else "${digits[0]}.${digits.substring(1)}"
            val exponent = n - 1
            "${point}e${if (exponent < 0) "-" else "+"}${abs(exponent)}"
        }
    }
    return if (value < 0) "-$magnitude" else magnitude
}

/**
 * The decimal of fewest digits that reads back as `magnitude`, and of those
 * the nearest it. The JVM's (`Double.toString`) is that wherever it has two
 * digits or more, but it writes no fewer than two: where one digit reads back,
 * it writes the nearest of two, `4.9E-324` where ECMA-262 writes `5e-324`.
 */
private fun shortestDecimal(magnitude: Double): BigDecimal {
    val jvm = BigDecimal(magnitude.toString()).stripTrailingZeros()
    if (jvm.precision() != 2) return jvm
    val exact = BigDecimal(magnitude)
    val oneDigit = listOf(RoundingMode.DOWN, RoundingMode.UP).map { jvm.round(MathContext(1, it)) }.filter { it.toDouble() == magnitude }
    return if (oneDigit.isEmpty()) jvm else oneDigit.minBy { it.subtract(exact).abs() }
}
