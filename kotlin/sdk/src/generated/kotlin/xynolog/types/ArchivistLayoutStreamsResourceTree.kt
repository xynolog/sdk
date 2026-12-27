// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import xynolog.Generated

/** The tree the file is in: `root`, the working tree, or `stateHome`, the state directory. */
@Generated
@Serializable
public enum class ArchivistLayoutStreamsResourceTree(
    /** The value as the wire spells it. */
    public val value: String,
) {
    @SerialName("root")
    Root("root"),

    @SerialName("stateHome")
    StateHome("stateHome"),
}
