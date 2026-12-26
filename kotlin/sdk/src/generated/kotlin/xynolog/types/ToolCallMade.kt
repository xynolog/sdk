// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)
@file:OptIn(kotlin.ExperimentalStdlibApi::class)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated
import xynolog.identifiers.CallId

/** A tool call of a run, with what became of it. */
@Generated
@Serializable
public data class ToolCallMade(
    @get:JvmExposeBoxed
    public val callId: CallId,
    /** The tool's name, as the model was given it. */
    public val tool: String,
    @get:JvmExposeBoxed
    public val arguments: ToolArguments,
    /** What became of it. Absent until that is recorded: the call was cut off, or is under way. */
    public val result: ToolCallResult? = null,
) {
    /** How Java makes a `ToolCallMade`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val callId: CallId,
        private val tool: String,
        private val arguments: ToolArguments,
    ) {
        private var result: ToolCallResult? = null

        public fun result(result: ToolCallResult?): Builder = apply { this.result = result }

        public fun build(): ToolCallMade = ToolCallMade(callId = callId, tool = tool, arguments = arguments, result = result)
    }

    public companion object {
        /** A builder of a `ToolCallMade` that states these, and what its setters add. */
        @JvmStatic
        @JvmExposeBoxed
        public fun builder(callId: CallId, tool: String, arguments: ToolArguments): Builder = Builder(callId, tool, arguments)
    }
}
