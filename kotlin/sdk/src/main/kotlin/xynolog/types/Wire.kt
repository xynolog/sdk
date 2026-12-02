package xynolog.types

import kotlinx.serialization.KSerializer
import kotlinx.serialization.Serializable
import kotlinx.serialization.SerializationException
import kotlinx.serialization.descriptors.PrimitiveKind
import kotlinx.serialization.descriptors.PrimitiveSerialDescriptor
import kotlinx.serialization.descriptors.SerialDescriptor
import kotlinx.serialization.encoding.Decoder
import kotlinx.serialization.encoding.Encoder
import kotlinx.serialization.json.Json
import kotlinx.serialization.json.JsonDecoder
import kotlinx.serialization.json.JsonEncoder
import kotlin.math.abs
import kotlin.math.pow

/**
 * How the SDK reads and writes the protocol. A property left out stays left
 * out (no defaults are written), a null stays null, and a property an object
 * does not name is refused by an object whose schema admits none and ignored
 * by the rest, which the generator marks to ignore what a later gateway adds.
 */
internal val wireJson: Json = Json { encodeDefaults = false }

/**
 * A protocol `number`: a `Double`, written as [WireNumberSerializer] writes
 * it. The generated types hold every `number` as one.
 */
public typealias WireNumber =
    @Serializable(with = WireNumberSerializer::class)
    Double

/** The magnitude below which every whole number is one a JSON reader holds exactly: 2^53. */
private val EXACT_BELOW: Double = 2.0.pow(53)

/**
 * A `number`: a whole one below 2^53 in magnitude as the integer it is
 * (`3`, not `3.0`), as every Xynolog SDK writes it, and `-0.0` as `0`; any
 * other as a Double is written. It is read as a Double is.
 */
internal object WireNumberSerializer : KSerializer<Double> {
    // Named outside xynolog.types, whose names the Required table reads as component schemas.
    override val descriptor: SerialDescriptor = PrimitiveSerialDescriptor("xynolog.number", PrimitiveKind.DOUBLE)

    override fun serialize(encoder: Encoder, value: Double) {
        val json = encoder as? JsonEncoder ?: throw SerializationException("a number is written as JSON alone")
        if (value % 1.0 == 0.0 && abs(value) < EXACT_BELOW) json.encodeLong(value.toLong()) else json.encodeDouble(value)
    }

    override fun deserialize(decoder: Decoder): Double {
        val json = decoder as? JsonDecoder ?: throw SerializationException("a number is read from JSON alone")
        return json.decodeDouble()
    }
}
