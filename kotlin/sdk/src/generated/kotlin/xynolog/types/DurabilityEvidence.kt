// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import xynolog.Generated

/** How a job's annotations were established as durable — the OBSERVATION, never a conclusion drawn from it. 'acknowledged': the event log confirmed the batch (mark:commit-ok). 'probe-confirmed': the acknowledgement was lost and a later read found the batch's last annotation present — true, but a weaker claim than an ack, since it rests on the log appending a batch in order and stopping at the first failure. 'probe-refused': the acknowledgement was lost, and the service that answers the read refused it, under any code or none. This does NOT assert the annotations are absent, since a read that failed for its own reasons is refused too. 'probe-unreachable': the acknowledgement was lost, and that service did not answer the read, so nothing was established either way: no reply came, or the reply was `peer-unavailable`, the gateway's word that no service is connected to answer. Every other code is the service's own answer, one added later included. ABSENT means the question never arose: a job that committed no annotations. Never defaulted: a manufactured value here is a claim nobody made, in a log nobody can rewrite. */
@Generated
@Serializable
public enum class DurabilityEvidence(
    /** The value as the wire spells it. */
    public val value: String,
) {
    @SerialName("acknowledged")
    Acknowledged("acknowledged"),

    @SerialName("probe-confirmed")
    ProbeConfirmed("probe-confirmed"),

    @SerialName("probe-refused")
    ProbeRefused("probe-refused"),

    @SerialName("probe-unreachable")
    ProbeUnreachable("probe-unreachable"),
}
