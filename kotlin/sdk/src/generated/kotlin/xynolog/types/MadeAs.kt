// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import xynolog.Generated

/** What a resource was made as, when it was made for a conversation: a `message` of one, or a text a model was given, its `instructions` or its `tool-definitions`. It is the Archivist's word, written when the resource is made, and names no conversation: which one points to the resource is in the conversation's own log. */
@Generated
@Serializable
public enum class MadeAs(
    /** The value as the wire spells it. */
    public val value: String,
) {
    @SerialName("message")
    Message("message"),

    @SerialName("instructions")
    Instructions("instructions"),

    @SerialName("tool-definitions")
    ToolDefinitions("tool-definitions"),
}
