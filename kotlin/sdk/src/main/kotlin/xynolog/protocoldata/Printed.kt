package xynolog.protocoldata

import kotlinx.serialization.DeserializationStrategy
import kotlinx.serialization.KSerializer
import kotlinx.serialization.SerializationException
import kotlinx.serialization.builtins.nullable
import kotlinx.serialization.descriptors.SerialDescriptor
import kotlinx.serialization.encoding.Decoder
import kotlinx.serialization.encoding.Encoder
import kotlinx.serialization.json.JsonArray
import kotlinx.serialization.json.JsonDecoder
import kotlinx.serialization.json.JsonElement
import kotlinx.serialization.json.JsonNull
import kotlinx.serialization.json.JsonObject
import kotlinx.serialization.json.JsonPrimitive
import kotlinx.serialization.json.booleanOrNull
import xynolog.types.jsonOf
import xynolog.types.wireJson
import java.math.BigDecimal
import java.nio.file.Path
import kotlin.io.path.readText

/**
 * The file `file` of Protocol's printed tree laid at `root`, as its JSON:
 * read by [jsonOf], as every JSON text the SDK reads is.
 */
internal fun readJson(root: Path, file: String): JsonElement = jsonOf(root.resolve(file).readText())

/**
 * The file `file` of Protocol's printed tree laid at `root`, read as a value
 * of the type `serializer` reads: strictly, so a member its type does not
 * state is refused, and so is one it requires that is left out. Each whole
 * number is held at the exact value its text states, as [exactly] holds it.
 */
internal fun <T> readTable(root: Path, file: String, serializer: DeserializationStrategy<T>): T =
    wireJson.decodeFromJsonElement(serializer, exactly(readJson(root, file)))

/**
 * `value`, with each number written with a fraction or an exponent that is a
 * whole number a `Long` holds, and not the double nearest its text, as that
 * `Long` (`9007199254740993.0`, `9.007199254740993e15`): a type writes a
 * number its text spells so through the double, and would write it back as
 * another number. Every other value is as it was read.
 */
private fun exactly(value: JsonElement): JsonElement = when (value) {
    is JsonObject -> JsonObject(value.mapValues { (_, member) -> exactly(member) })
    is JsonArray -> JsonArray(value.map(::exactly))
    is JsonPrimitive -> wholeBeyondItsDouble(value)?.let(::JsonPrimitive) ?: value
}

/** The whole number `value` exactly is, when it is a number spelled with a fraction or an exponent, a `Long` holds it, and the double nearest it is another. */
private fun wholeBeyondItsDouble(value: JsonPrimitive): Long? {
    if (value.isString || value is JsonNull || value.booleanOrNull != null || value.content.toLongOrNull() != null) return null
    val exact = value.content.toBigDecimalOrNull() ?: return null
    if (exact.precision() - exact.scale() > MOST_DIGITS_OF_A_LONG || exact.compareTo(BigDecimal(value.content.toDouble())) == 0) return null
    return try {
        exact.longValueExact()
    } catch (_: ArithmeticException) {
        null
    }
}

/** The most digits a `Long` has. */
private const val MOST_DIGITS_OF_A_LONG = 19

/** A table of Protocol's: its loader's name in [ProtocolData], and how it reads. */
public class Table<T> internal constructor(
    /** Its loader's name in [ProtocolData]. */
    public val name: String,
    private val file: String,
    private val serializer: KSerializer<T>,
) {
    /** The table, of the tree laid at `root`, read as its type. */
    public fun load(root: Path): T = readTable(root, file, serializer)

    /** The table, of the tree laid at `root`, as the JSON it is. */
    public fun json(root: Path): JsonElement = readJson(root, file)

    /** `value`, written as its type writes it. */
    public fun written(value: T): JsonElement = wireJson.encodeToJsonElement(serializer, value)
}

/** A case of a suite of the conformance corpus: its name, and its JSON. */
public data class CorpusCase(
    public val name: String,
    public val json: JsonElement,
)

/**
 * A member that is JSON and may be left out: one stated null is read as
 * JSON's null, apart from one left out, which is null, and is written back
 * as it was read.
 */
internal object StatedJsonSerializer : KSerializer<JsonElement?> {
    private val written = JsonElement.serializer().nullable

    override val descriptor: SerialDescriptor = written.descriptor

    override fun deserialize(decoder: Decoder): JsonElement? {
        val json = decoder as? JsonDecoder ?: throw SerializationException("JSON is read from JSON alone")
        return json.decodeJsonElement()
    }

    override fun serialize(encoder: Encoder, value: JsonElement?) {
        encoder.encodeSerializableValue(written, value)
    }
}
