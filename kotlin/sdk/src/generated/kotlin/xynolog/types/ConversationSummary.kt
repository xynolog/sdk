// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)
@file:OptIn(kotlin.ExperimentalStdlibApi::class)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated
import xynolog.identifiers.ConversationId

/** A conversation, as a list of them shows it. */
@Generated
@Serializable
public data class ConversationSummary(
    @get:JvmExposeBoxed
    public val conversationId: ConversationId,
    /** What to call the conversation: the name it was given, or else the name of its first turn's message. */
    public val title: String,
    /** When its first turn was recorded. */
    public val began: String,
    /** When its latest turn was recorded. Neither a run nor a new name moves it. */
    public val lastAddedTo: String,
    /** Who has written in it: whoever added a turn, each once, in the order of their first. */
    public val writers: kotlin.collections.List<Agent>,
) {
    /** How Java makes a `ConversationSummary`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val conversationId: ConversationId,
        private val title: String,
        private val began: String,
        private val lastAddedTo: String,
        private val writers: kotlin.collections.List<Agent>,
    ) {
        public fun build(): ConversationSummary = ConversationSummary(conversationId = conversationId, title = title, began = began, lastAddedTo = lastAddedTo, writers = writers)
    }

    public companion object {
        /** A builder of a `ConversationSummary` that states these, and what its setters add. */
        @JvmStatic
        @JvmExposeBoxed
        public fun builder(conversationId: ConversationId, title: String, began: String, lastAddedTo: String, writers: kotlin.collections.List<Agent>): Builder = Builder(conversationId, title, began, lastAddedTo, writers)
    }
}
