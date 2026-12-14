// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import xynolog.Generated

/** A container runtime the launcher drives, as --runtime names it: Apple container, Podman or Docker, listed in the order the launcher prefers them when nothing chooses one, which is the order runtimes.status answers them in. */
@Generated
@Serializable
public enum class Runtime(
    /** The value as the wire spells it. */
    public val value: String,
) {
    @SerialName("container")
    Container("container"),

    @SerialName("podman")
    Podman("podman"),

    @SerialName("docker")
    Docker("docker"),
}
