// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import xynolog.Generated

/** Which text a model is given beside a conversation: its `instructions`, or its `tool-definitions`. Each is what the text's resource was made as. */
@Generated
@Serializable
public enum class GivenTextKind(
    /** The value as the wire spells it. */
    public val value: String,
) {
    @SerialName("instructions")
    Instructions("instructions"),

    @SerialName("tool-definitions")
    ToolDefinitions("tool-definitions"),
}
