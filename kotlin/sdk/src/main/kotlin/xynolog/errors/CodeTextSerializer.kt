package xynolog.errors

import kotlinx.serialization.KSerializer
import kotlinx.serialization.SerializationException
import kotlinx.serialization.descriptors.PrimitiveKind
import kotlinx.serialization.descriptors.PrimitiveSerialDescriptor
import kotlinx.serialization.descriptors.SerialDescriptor
import kotlinx.serialization.encoding.Decoder
import kotlinx.serialization.encoding.Encoder
import kotlin.reflect.KClass

/**
 * A code of several vocabularies, `T`, read and written as the code's text:
 * read as the one of `codes`, its vocabularies' codes, that is that text.
 */
internal open class CodeTextSerializer<T : Any>(
    type: KClass<T>,
    private val codes: List<T>,
    private val text: (T) -> String,
) : KSerializer<T> {
    private val name: String = type.qualifiedName ?: throw IllegalArgumentException("$type has no qualified name")

    override val descriptor: SerialDescriptor = PrimitiveSerialDescriptor(name, PrimitiveKind.STRING)

    override fun serialize(encoder: Encoder, value: T): Unit = encoder.encodeString(text(value))

    override fun deserialize(decoder: Decoder): T {
        val read = decoder.decodeString()
        return codes.singleOrNull { text(it) == read } ?: throw SerializationException("$read is no ${name.substringAfterLast('.')}")
    }
}
