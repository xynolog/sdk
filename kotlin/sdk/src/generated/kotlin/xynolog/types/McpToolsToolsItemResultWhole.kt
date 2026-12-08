// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

/** A whole component. */
@Generated
@Serializable
public data class McpToolsToolsItemResultWhole(
    /** The component. */
    public val component: String,
) : McpToolsToolsItemResult {
    /** How Java makes a `McpToolsToolsItemResultWhole`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val component: String,
    ) {
        public fun build(): McpToolsToolsItemResultWhole = McpToolsToolsItemResultWhole(component = component)
    }

    public companion object {
        /** A builder of a `McpToolsToolsItemResultWhole` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(component: String): Builder = Builder(component)
    }
}
