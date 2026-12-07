package xynolog.protocoldata

import kotlinx.serialization.DeserializationStrategy
import kotlinx.serialization.KSerializer
import kotlinx.serialization.SerializationException
import kotlinx.serialization.builtins.nullable
import kotlinx.serialization.descriptors.SerialDescriptor
import kotlinx.serialization.encoding.Decoder
import kotlinx.serialization.encoding.Encoder
import kotlinx.serialization.json.JsonDecoder
import kotlinx.serialization.json.JsonElement
import kotlinx.serialization.json.JsonNull
import xynolog.types.jsonOf
import xynolog.types.wireJson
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
 * state is refused, and so is one it requires that is left out.
 */
internal fun <T> readTable(root: Path, file: String, serializer: DeserializationStrategy<T>): T =
    wireJson.decodeFromJsonElement(serializer, readJson(root, file))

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

    override fun toString(): String = name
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
    override val descriptor: SerialDescriptor = JsonElement.serializer().nullable.descriptor

    override fun deserialize(decoder: Decoder): JsonElement? {
        val json = decoder as? JsonDecoder ?: throw SerializationException("JSON is read from JSON alone")
        return json.decodeJsonElement()
    }

    override fun serialize(encoder: Encoder, value: JsonElement?) {
        encoder.encodeSerializableValue(JsonElement.serializer(), value ?: JsonNull)
    }
}
