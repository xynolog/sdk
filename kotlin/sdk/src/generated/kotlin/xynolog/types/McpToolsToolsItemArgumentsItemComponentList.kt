// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

/** A list of a component, or of a member of one, by the argument's own name. */
@Generated
@Serializable
public data class McpToolsToolsItemArgumentsItemComponentList(
    /** The argument's name. */
    public val name: String,
    /** Whether the tool requires it. */
    public val required: Boolean,
    /** A list of a component, or of a member of one. */
    public val listOf: McpToolsToolsItemArgumentsItemComponentListListOf,
) : McpToolsToolsItemArgumentsItem {
    /** How Java makes a `McpToolsToolsItemArgumentsItemComponentList`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val name: String,
        private val required: Boolean,
        private val listOf: McpToolsToolsItemArgumentsItemComponentListListOf,
    ) {
        public fun build(): McpToolsToolsItemArgumentsItemComponentList = McpToolsToolsItemArgumentsItemComponentList(name = name, required = required, listOf = listOf)
    }

    public companion object {
        /** A builder of a `McpToolsToolsItemArgumentsItemComponentList` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(name: String, required: Boolean, listOf: McpToolsToolsItemArgumentsItemComponentListListOf): Builder = Builder(name, required, listOf)
    }
}
