// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

@Generated
@Serializable(with = InstrumentSettingsValueSerializer::class)
public sealed interface InstrumentSettingsValue {
    /** A member that is a `WireNumber`, as the value itself. */
    @Serializable(with = Number.Serializer::class)
    public data class Number(public val value: WireNumber) : InstrumentSettingsValue {
        internal object Serializer : WrapperSerializer<Number, WireNumber>(Number::class, WireNumberSerializer, { Number(it) }, Number::value)
    }

    /** A member that is a `Boolean`, as the value itself. */
    @Serializable(with = Boolean.Serializer::class)
    public data class Boolean(public val value: kotlin.Boolean) : InstrumentSettingsValue {
        internal object Serializer : WrapperSerializer<Boolean, kotlin.Boolean>(Boolean::class, kotlinx.serialization.serializer(), { Boolean(it) }, Boolean::value)
    }

    /** A member that is a `String`, as the value itself. */
    @Serializable(with = Text.Serializer::class)
    public data class Text(public val value: String) : InstrumentSettingsValue {
        internal object Serializer : WrapperSerializer<Text, String>(Text::class, kotlinx.serialization.serializer(), { Text(it) }, Text::value)
    }
}

@Generated
internal object InstrumentSettingsValueSerializer : SignatureUnionSerializer<InstrumentSettingsValue>(
    InstrumentSettingsValue::class,
    members = listOf(
        listOf(
            Signature(
                kind = Kind.NUMBER,
                required = emptyList(),
                allowed = null,
                fixed = emptyList(),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.BOOLEAN,
                required = emptyList(),
                allowed = null,
                fixed = emptyList(),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.TEXT,
                required = emptyList(),
                allowed = null,
                fixed = emptyList(),
                values = null,
            ),
        ),
    ),
    variants = {
        listOf(
            InstrumentSettingsValue.Number.serializer(),
            InstrumentSettingsValue.Boolean.serializer(),
            InstrumentSettingsValue.Text.serializer(),
        )
    },
)
