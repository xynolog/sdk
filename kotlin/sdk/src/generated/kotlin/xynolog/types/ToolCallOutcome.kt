// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import xynolog.Generated

/** What became of a tool call: the tool `returned`, it `failed`, or the person `declined` the call, so that it was never made. */
@Generated
@Serializable
public enum class ToolCallOutcome(
    /** The value as the wire spells it. */
    public val value: String,
) {
    @SerialName("returned")
    Returned("returned"),

    @SerialName("failed")
    Failed("failed"),

    @SerialName("declined")
    Declined("declined"),
}
