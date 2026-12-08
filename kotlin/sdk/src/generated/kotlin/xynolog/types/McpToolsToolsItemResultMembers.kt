// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

/** An object of members, by name. */
@Generated
@Serializable
public data class McpToolsToolsItemResultMembers(
    /** Each member, by its name. */
    public val members: kotlin.collections.Map<String, McpToolsToolsItemResultMembersMembersValue>,
) : McpToolsToolsItemResult {
    /** How Java makes a `McpToolsToolsItemResultMembers`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val members: kotlin.collections.Map<String, McpToolsToolsItemResultMembersMembersValue>,
    ) {
        public fun build(): McpToolsToolsItemResultMembers = McpToolsToolsItemResultMembers(members = members)
    }

    public companion object {
        /** A builder of a `McpToolsToolsItemResultMembers` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(members: kotlin.collections.Map<String, McpToolsToolsItemResultMembersMembersValue>): Builder = Builder(members)
    }
}
