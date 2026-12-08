// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

/** A list of a component, or of a member of one. */
@Generated
@Serializable
public data class McpToolsToolsItemResultMembersMembersValueResultComponentList(
    /** Whether the tool requires it. */
    public val required: Boolean,
    /** A list of a component, or of a member of one. */
    public val listOf: McpToolsToolsItemResultMembersMembersValueResultComponentListListOf,
) : McpToolsToolsItemResultMembersMembersValue {
    /** How Java makes a `McpToolsToolsItemResultMembersMembersValueResultComponentList`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val required: Boolean,
        private val listOf: McpToolsToolsItemResultMembersMembersValueResultComponentListListOf,
    ) {
        public fun build(): McpToolsToolsItemResultMembersMembersValueResultComponentList = McpToolsToolsItemResultMembersMembersValueResultComponentList(required = required, listOf = listOf)
    }

    public companion object {
        /** A builder of a `McpToolsToolsItemResultMembersMembersValueResultComponentList` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(required: Boolean, listOf: McpToolsToolsItemResultMembersMembersValueResultComponentListListOf): Builder = Builder(required, listOf)
    }
}
