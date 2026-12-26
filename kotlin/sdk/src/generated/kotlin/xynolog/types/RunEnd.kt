// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import xynolog.Generated

/** How a run ended without an answer: it `failed`, or somebody `stopped` it. A run that answers is ended by its turn. */
@Generated
@Serializable
public enum class RunEnd(
    /** The value as the wire spells it. */
    public val value: String,
) {
    @SerialName("failed")
    Failed("failed"),

    @SerialName("stopped")
    Stopped("stopped"),
}
