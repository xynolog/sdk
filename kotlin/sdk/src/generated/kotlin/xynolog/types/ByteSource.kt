// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.Serializable

/** Bytes opened afresh each time they are to be sent. Each opening reads them from the first byte, in order, once, and gives the same bytes as every other; whoever opened them releases what they opened. Their length is stated when it is known and stated by nothing when it is not. An upload takes its bytes so: held whole, a file larger than memory could not be sent at all, and read once, as a ByteStream is, an upload sent again would have nothing left to send. */
@Serializable(with = ByteSource.Serializer::class)
public class ByteSource(
    public val value: ByteArray,
) {
    override fun equals(other: Any?): Boolean = other is ByteSource && value.contentEquals(other.value)

    override fun hashCode(): Int = listOf(value.contentHashCode()).hashCode()

    internal object Serializer : WrapperSerializer<ByteSource, ByteArray>(ByteSource::class, kotlinx.serialization.serializer(), { ByteSource(it) }, ByteSource::value)
}
