// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)
@file:OptIn(kotlin.ExperimentalStdlibApi::class)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated
import xynolog.identifiers.ConversationId

/** A run of a model over a conversation, with each tool it called. */
@Generated
@Serializable
public data class ConversationRunDetail(
    @get:JvmExposeBoxed
    public val conversationId: ConversationId,
    public val run: ConversationRun,
    /** Each time the model called tools, in order. */
    public val steps: kotlin.collections.List<ToolCallsMade>,
) {
    /** How Java makes a `ConversationRunDetail`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val conversationId: ConversationId,
        private val run: ConversationRun,
        private val steps: kotlin.collections.List<ToolCallsMade>,
    ) {
        public fun build(): ConversationRunDetail = ConversationRunDetail(conversationId = conversationId, run = run, steps = steps)
    }

    public companion object {
        /** A builder of a `ConversationRunDetail` that states these, and what its setters add. */
        @JvmStatic
        @JvmExposeBoxed
        public fun builder(conversationId: ConversationId, run: ConversationRun, steps: kotlin.collections.List<ToolCallsMade>): Builder = Builder(conversationId, run, steps)
    }
}
