// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import kotlinx.serialization.json.JsonElement
import xynolog.Generated

/** definitions/tables/mcp/tools.ml: the tools `xynolog mcp` serves, each with the client methods it calls and its arguments and result by where the spec states them, and every client method no tool calls. */
@Generated
@Serializable
public data class McpTools(
    /** The rule the table states, in prose. */
    @SerialName("\$comment")
    public val comment: String,
    /** The argument added to every tool that calls a client method: which knowledge base the call is for. */
    public val kb: JsonElement,
    /** Each tool, in the order tools/list gives them. */
    public val tools: kotlin.collections.List<McpToolsToolsItem>,
    /** Every client method no tool calls, by <namespace>.<method>, with why. */
    public val leftOut: kotlin.collections.Map<String, String>,
) {
    /** How Java makes a `McpTools`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val comment: String,
        private val kb: JsonElement,
        private val tools: kotlin.collections.List<McpToolsToolsItem>,
        private val leftOut: kotlin.collections.Map<String, String>,
    ) {
        public fun build(): McpTools = McpTools(comment = comment, kb = kb, tools = tools, leftOut = leftOut)
    }

    public companion object {
        /** A builder of a `McpTools` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(comment: String, kb: JsonElement, tools: kotlin.collections.List<McpToolsToolsItem>, leftOut: kotlin.collections.Map<String, String>): Builder = Builder(comment, kb, tools, leftOut)
    }
}
