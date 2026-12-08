// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

/** A member of a component. */
@Generated
@Serializable
public data class McpToolsToolsItemResultMembersMembersValueResultMember(
    /** The component. */
    public val from: String,
    /** A property of the component, by its name. */
    public val member: String,
    /** Whether the tool requires it. */
    public val required: Boolean,
) : McpToolsToolsItemResultMembersMembersValue {
    /** How Java makes a `McpToolsToolsItemResultMembersMembersValueResultMember`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val from: String,
        private val member: String,
        private val required: Boolean,
    ) {
        public fun build(): McpToolsToolsItemResultMembersMembersValueResultMember = McpToolsToolsItemResultMembersMembersValueResultMember(from = from, member = member, required = required)
    }

    public companion object {
        /** A builder of a `McpToolsToolsItemResultMembersMembersValueResultMember` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(from: String, member: String, required: Boolean): Builder = Builder(from, member, required)
    }
}
