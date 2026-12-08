// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

/** A whole component. */
@Generated
@Serializable
public data class McpToolsToolsItemResultMembersMembersValueResultComponent(
    /** Whether the tool requires it. */
    public val required: Boolean,
    /** The component. */
    public val schema: String,
) : McpToolsToolsItemResultMembersMembersValue {
    /** How Java makes a `McpToolsToolsItemResultMembersMembersValueResultComponent`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val required: Boolean,
        private val schema: String,
    ) {
        public fun build(): McpToolsToolsItemResultMembersMembersValueResultComponent = McpToolsToolsItemResultMembersMembersValueResultComponent(required = required, schema = schema)
    }

    public companion object {
        /** A builder of a `McpToolsToolsItemResultMembersMembersValueResultComponent` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(required: Boolean, schema: String): Builder = Builder(required, schema)
    }
}
