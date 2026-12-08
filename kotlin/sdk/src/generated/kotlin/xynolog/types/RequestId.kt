// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

/** The request a notification is about: the JSON-RPC id its client gave it, as the client gave it. */
@Generated
@Serializable(with = RequestIdSerializer::class)
public sealed interface RequestId {
    /** A member that is a `String`, as the value itself. */
    @Serializable(with = Text.Serializer::class)
    public data class Text(public val value: String) : RequestId {
        internal object Serializer : WrapperSerializer<Text, String>(Text::class, kotlinx.serialization.serializer(), { Text(it) }, Text::value)
    }

    /** A member that is a `Long`, as the value itself. */
    @Serializable(with = Integer.Serializer::class)
    public data class Integer(public val value: Long) : RequestId {
        internal object Serializer : WrapperSerializer<Integer, Long>(Integer::class, kotlinx.serialization.serializer(), { Integer(it) }, Integer::value)
    }
}

@Generated
internal object RequestIdSerializer : SignatureUnionSerializer<RequestId>(
    RequestId::class,
    members = listOf(
        listOf(
            Signature(
                kind = Kind.TEXT,
                required = emptyList(),
                allowed = null,
                fixed = emptyList(),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.INTEGER,
                required = emptyList(),
                allowed = null,
                fixed = emptyList(),
                values = null,
            ),
        ),
    ),
    variants = {
        listOf(
            RequestId.Text.serializer(),
            RequestId.Integer.serializer(),
        )
    },
)
