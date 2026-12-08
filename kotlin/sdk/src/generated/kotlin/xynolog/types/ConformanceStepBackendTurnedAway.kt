// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

/** On an `emit` alone: its payload is one a client turns away, and how (conformance/sdk/README.md, "Backend directives"). Every corpus walk reads it, and reads every other payload whole. */
@Generated
@Serializable(with = ConformanceStepBackendTurnedAwaySerializer::class)
public sealed interface ConformanceStepBackendTurnedAway

@Generated
internal object ConformanceStepBackendTurnedAwaySerializer : SignatureUnionSerializer<ConformanceStepBackendTurnedAway>(
    ConformanceStepBackendTurnedAway::class,
    members = listOf(
        listOf(
            Signature(
                kind = Kind.TEXT,
                required = emptyList(),
                allowed = null,
                fixed = emptyList(),
                values = listOf(Literal.Text("refused")),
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
            ConformanceStepBackendTurnedAwayRefused.serializer(),
            ConformanceStepBackendTurnedAwayObject.serializer(),
        )
    },
)
