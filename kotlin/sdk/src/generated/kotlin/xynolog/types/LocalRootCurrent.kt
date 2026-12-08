// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import xynolog.Generated

/** How the control server's own directory selects it, when it does — standing in it (cwd), or XYNOLOG_ROOT. */
@Generated
@Serializable
public enum class LocalRootCurrent(
    /** The value as the wire spells it. */
    public val value: String,
) {
    @SerialName("cwd")
    Cwd("cwd"),

    @SerialName("xynolog-root")
    XynologRoot("xynolog-root"),
}
