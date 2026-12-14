// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import xynolog.Generated

/** running: its container runs. stopped: its container exists and does not run (containerState says how). reachable, unreachable: somebody else runs it, and its endpoint answers or does not. absent: there is no container of it. not-configured: the stack's documents ask for none. unknown: the runtime that would run it did not answer, so nothing of it was inspected. */
@Generated
@Serializable
public enum class ServiceStatusState(
    /** The value as the wire spells it. */
    public val value: String,
) {
    @SerialName("running")
    Running("running"),

    @SerialName("stopped")
    Stopped("stopped"),

    @SerialName("reachable")
    Reachable("reachable"),

    @SerialName("unreachable")
    Unreachable("unreachable"),

    @SerialName("absent")
    Absent("absent"),

    @SerialName("not-configured")
    NotConfigured("not-configured"),

    @SerialName("unknown")
    Unknown("unknown"),
}
