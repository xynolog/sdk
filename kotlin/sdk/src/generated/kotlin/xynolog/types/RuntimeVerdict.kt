// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import xynolog.Generated

/** Whether a container runtime answers the launcher's check of it: answers: the check succeeded. refuses: the check ran and failed: the runtime's service or daemon is not running. no-verdict: the check did not end within its bound, or could not be run, as for a runtime this machine does not have. */
@Generated
@Serializable
public enum class RuntimeVerdict(
    /** The value as the wire spells it. */
    public val value: String,
) {
    @SerialName("answers")
    Answers("answers"),

    @SerialName("refuses")
    Refuses("refuses"),

    @SerialName("no-verdict")
    NoVerdict("no-verdict"),
}
