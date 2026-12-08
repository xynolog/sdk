// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import xynolog.Generated

/** A client refuses the payload: it reads none of it. */
@Generated
@Serializable
public enum class ConformanceStepBackendTurnedAwayRefused(
    /** The value as the wire spells it. */
    public val value: String,
) : ConformanceStepBackendTurnedAway {
    @SerialName("refused")
    Refused("refused"),
}
