// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import xynolog.Generated

/** The query failed. */
@Generated
@Serializable
public enum class ConformanceDriverLineEmissionEmissionStateFailedStatus(
    /** The value as the wire spells it. */
    public val value: String,
) {
    @SerialName("failed")
    Failed("failed"),
}
