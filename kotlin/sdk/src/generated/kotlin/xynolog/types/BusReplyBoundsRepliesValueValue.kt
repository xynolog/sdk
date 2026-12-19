// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

@Generated
@Serializable(with = BusReplyBoundsRepliesValueValueSerializer::class)
public sealed interface BusReplyBoundsRepliesValueValue

@Generated
internal object BusReplyBoundsRepliesValueValueSerializer : SignatureUnionSerializer<BusReplyBoundsRepliesValueValue>(
    BusReplyBoundsRepliesValueValue::class,
    members = listOf(
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("by"),
                allowed = listOf("by"),
                fixed = emptyList(),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("never"),
                allowed = listOf("never"),
                fixed = emptyList(),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("grows"),
                allowed = listOf("grows"),
                fixed = emptyList(),
                values = null,
            ),
        ),
    ),
    variants = {
        listOf(
            BusReplyBoundsRepliesValueValueBy.serializer(),
            BusReplyBoundsRepliesValueValueNever.serializer(),
            BusReplyBoundsRepliesValueValueGrows.serializer(),
        )
    },
)
