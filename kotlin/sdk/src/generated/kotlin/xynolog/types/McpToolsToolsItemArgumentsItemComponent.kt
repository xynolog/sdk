// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

/** A whole component, by the argument's own name. */
@Generated
@Serializable
public data class McpToolsToolsItemArgumentsItemComponent(
    /** The argument's name. */
    public val name: String,
    /** Whether the tool requires it. */
    public val required: Boolean,
    /** The component. */
    public val schema: String,
) : McpToolsToolsItemArgumentsItem {
    /** How Java makes a `McpToolsToolsItemArgumentsItemComponent`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val name: String,
        private val required: Boolean,
        private val schema: String,
    ) {
        public fun build(): McpToolsToolsItemArgumentsItemComponent = McpToolsToolsItemArgumentsItemComponent(name = name, required = required, schema = schema)
    }

    public companion object {
        /** A builder of a `McpToolsToolsItemArgumentsItemComponent` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(name: String, required: Boolean, schema: String): Builder = Builder(name, required, schema)
    }
}
