// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.Serializable
import kotlinx.serialization.json.JsonElement
import xynolog.Generated

/** An argument of the tool's own, by its name. */
@Generated
@Serializable
public data class McpToolsToolsItemArgumentsItemOwn(
    /** The argument's name. */
    public val name: String,
    /** Whether the tool requires it. */
    public val required: Boolean,
    /** The MCP layer's own schema, not the spec's. */
    public val own: JsonElement,
) : McpToolsToolsItemArgumentsItem {
    /** How Java makes a `McpToolsToolsItemArgumentsItemOwn`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val name: String,
        private val required: Boolean,
        private val own: JsonElement,
    ) {
        public fun build(): McpToolsToolsItemArgumentsItemOwn = McpToolsToolsItemArgumentsItemOwn(name = name, required = required, own = own)
    }

    public companion object {
        /** A builder of a `McpToolsToolsItemArgumentsItemOwn` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(name: String, required: Boolean, own: JsonElement): Builder = Builder(name, required, own)
    }
}
