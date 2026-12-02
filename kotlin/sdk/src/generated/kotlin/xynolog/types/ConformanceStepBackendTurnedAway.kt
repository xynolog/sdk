// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.Serializable

/** On an `emit` alone: its payload is one a client turns away, and how (conformance/sdk/README.md, "Backend directives"). Every corpus walk reads it, and reads every other payload whole. */
@Serializable(with = ConformanceStepBackendTurnedAwaySerializer::class)
public sealed interface ConformanceStepBackendTurnedAway {
    /** A member that is a `String`, as the value itself. */
    @Serializable(with = Text.Serializer::class)
    public data class Text(public val value: String) : ConformanceStepBackendTurnedAway {
        internal object Serializer : WrapperSerializer<Text, String>(Text::class, kotlinx.serialization.serializer(), { Text(it) }, Text::value)
    }
}

internal object ConformanceStepBackendTurnedAwaySerializer : SignatureUnionSerializer<ConformanceStepBackendTurnedAway>(
    ConformanceStepBackendTurnedAway::class,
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
                kind = Kind.OBJECT,
                required = listOf("readWithout"),
                allowed = listOf("readWithout"),
                fixed = emptyList(),
                values = null,
            ),
        ),
    ),
    variants = {
        listOf(
            ConformanceStepBackendTurnedAway.Text.serializer(),
            ConformanceStepBackendTurnedAwayObject.serializer(),
        )
    },
)
