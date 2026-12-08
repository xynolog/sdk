// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import xynolog.Generated

/** What a delegation's event reports of its job (contract/JOBS.md): created, the queue's naming of the job; progress; failed, a failure the queue will try again; refused, a frame of the job's that was refused; or complete, its completion. */
@Generated
@Serializable
public enum class JobEventKind(
    /** The value as the wire spells it. */
    public val value: String,
) {
    @SerialName("created")
    Created("created"),

    @SerialName("progress")
    Progress("progress"),

    @SerialName("failed")
    Failed("failed"),

    @SerialName("refused")
    Refused("refused"),

    @SerialName("complete")
    Complete("complete"),
}
