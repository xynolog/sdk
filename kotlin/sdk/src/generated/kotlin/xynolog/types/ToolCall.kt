// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)
@file:OptIn(kotlin.ExperimentalStdlibApi::class)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated
import xynolog.identifiers.CallId

/** A model's call of a tool: which tool, and with what. */
@Generated
@Serializable
public data class ToolCall(
    @get:JvmExposeBoxed
    public val callId: CallId,
    /** The tool's name, as the model was given it. */
    public val tool: String,
    @get:JvmExposeBoxed
    public val arguments: ToolArguments,
) {
    /** How Java makes a `ToolCall`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val callId: CallId,
        private val tool: String,
        private val arguments: ToolArguments,
    ) {
        public fun build(): ToolCall = ToolCall(callId = callId, tool = tool, arguments = arguments)
    }

    public companion object {
        /** A builder of a `ToolCall` that states these, and what its setters add. */
        @JvmStatic
        @JvmExposeBoxed
        public fun builder(callId: CallId, tool: String, arguments: ToolArguments): Builder = Builder(callId, tool, arguments)
    }
}
