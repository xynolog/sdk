// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

@Generated
@Serializable
public data class McpToolsToolsItem(
    /** The tool's name, as tools/list gives it. */
    public val name: String,
    /** The tool's title, and its annotations' title. */
    public val title: String,
    /** What the tool does, for a model. */
    public val description: String,
    /** The client methods the tool calls. A tool that calls none takes no kb. */
    public val calls: kotlin.collections.List<String>,
    /** The tool changes nothing: its readOnlyHint. Absent, it may. */
    public val readOnly: McpToolsToolsItemReadOnly? = null,
    /** The tool may destroy what it changes: its destructiveHint. Absent, it does not. */
    public val destructive: McpToolsToolsItemDestructive? = null,
    /** The tool's arguments, besides kb. */
    public val arguments: kotlin.collections.List<McpToolsToolsItemArgumentsItem>,
    /** The tool's structured result. A tool with none answers in text alone. */
    public val result: McpToolsToolsItemResult? = null,
) {
    /** How Java makes a `McpToolsToolsItem`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val name: String,
        private val title: String,
        private val description: String,
        private val calls: kotlin.collections.List<String>,
        private val arguments: kotlin.collections.List<McpToolsToolsItemArgumentsItem>,
    ) {
        private var readOnly: McpToolsToolsItemReadOnly? = null
        private var destructive: McpToolsToolsItemDestructive? = null
        private var result: McpToolsToolsItemResult? = null

        public fun readOnly(readOnly: McpToolsToolsItemReadOnly?): Builder = apply { this.readOnly = readOnly }
        public fun destructive(destructive: McpToolsToolsItemDestructive?): Builder = apply { this.destructive = destructive }
        public fun result(result: McpToolsToolsItemResult?): Builder = apply { this.result = result }

        public fun build(): McpToolsToolsItem = McpToolsToolsItem(name = name, title = title, description = description, calls = calls, readOnly = readOnly, destructive = destructive, arguments = arguments, result = result)
    }

    public companion object {
        /** A builder of a `McpToolsToolsItem` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(name: String, title: String, description: String, calls: kotlin.collections.List<String>, arguments: kotlin.collections.List<McpToolsToolsItemArgumentsItem>): Builder = Builder(name, title, description, calls, arguments)
    }
}
