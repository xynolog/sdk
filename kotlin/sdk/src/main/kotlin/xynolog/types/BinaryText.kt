package xynolog.types

import kotlinx.serialization.KSerializer
import kotlinx.serialization.descriptors.PrimitiveKind
import kotlinx.serialization.descriptors.PrimitiveSerialDescriptor
import kotlinx.serialization.descriptors.SerialDescriptor
import kotlinx.serialization.encoding.Decoder
import kotlinx.serialization.encoding.Encoder
import java.util.Base64

/**
 * Bytes held as a `Binary`, written and read as the text JSON holds them as
 * (protocol/specs/src/json/binary-cases.json): the standard base64 of the
 * bytes, padded (RFC 4648 section 4). A text of another alphabet is refused
 * with an IllegalArgumentException.
 */
internal object StandardBase64Serializer : KSerializer<ByteArray> {
    // Named outside xynolog.types, whose names the Required table reads as component schemas.
    override val descriptor: SerialDescriptor = PrimitiveSerialDescriptor("xynolog.standardBase64", PrimitiveKind.STRING)

    override fun serialize(encoder: Encoder, value: ByteArray) {
        encoder.encodeString(Base64.getEncoder().encodeToString(value))
    }

    override fun deserialize(decoder: Decoder): ByteArray = Base64.getDecoder().decode(decoder.decodeString())
}
