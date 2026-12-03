// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.Serializable

/** Bytes held whole: all of them at once, read as often as wanted. In JSON, the standard base64 of the bytes, padded (RFC 4648 section 4), as json/binary-cases.json states it. */
@Serializable(with = Binary.Serializer::class)
public class Binary(
    public val value: ByteArray,
) {
    override fun equals(other: Any?): Boolean = other is Binary && value.contentEquals(other.value)

    override fun hashCode(): Int = listOf(value.contentHashCode()).hashCode()

    internal object Serializer : WrapperSerializer<Binary, ByteArray>(Binary::class, kotlinx.serialization.serializer(), { Binary(it) }, Binary::value)
}
