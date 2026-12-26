// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import xynolog.Generated

/** How a run stands: `answered`, once a turn has its answer; `failed` or `stopped`, as it was ended; and `open` until then. An open run is under way, or was cut off, and nothing in the record tells the two apart. */
@Generated
@Serializable
public enum class ConversationRunState(
    /** The value as the wire spells it. */
    public val value: String,
) {
    @SerialName("open")
    Open("open"),

    @SerialName("answered")
    Answered("answered"),

    @SerialName("failed")
    Failed("failed"),

    @SerialName("stopped")
    Stopped("stopped"),
}
