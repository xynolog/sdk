// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import xynolog.Generated

/** Its stack runs in a GitHub codespace whose knowledge base is forwarded here. */
@Generated
@Serializable
public enum class CodespaceRootPlacement(
    /** The value as the wire spells it. */
    public val value: String,
) {
    @SerialName("codespace")
    Codespace("codespace"),
}
