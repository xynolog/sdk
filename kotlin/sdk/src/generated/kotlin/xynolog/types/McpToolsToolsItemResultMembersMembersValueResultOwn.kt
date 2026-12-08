// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.Serializable
import kotlinx.serialization.json.JsonElement
import xynolog.Generated

/** A member of the tool's own. */
@Generated
@Serializable
public data class McpToolsToolsItemResultMembersMembersValueResultOwn(
    /** Whether the tool requires it. */
    public val required: Boolean,
    /** The MCP layer's own schema, not the spec's. */
    public val own: JsonElement,
) : McpToolsToolsItemResultMembersMembersValue {
    /** How Java makes a `McpToolsToolsItemResultMembersMembersValueResultOwn`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val required: Boolean,
        private val own: JsonElement,
    ) {
        public fun build(): McpToolsToolsItemResultMembersMembersValueResultOwn = McpToolsToolsItemResultMembersMembersValueResultOwn(required = required, own = own)
    }

    public companion object {
        /** A builder of a `McpToolsToolsItemResultMembersMembersValueResultOwn` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(required: Boolean, own: JsonElement): Builder = Builder(required, own)
    }
}
