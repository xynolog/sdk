// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)
@file:OptIn(kotlin.ExperimentalStdlibApi::class)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated
import xynolog.identifiers.ConversationId

/** A conversation, as its log adds it up: its turns, and the runs of a model over it with how each stands. The words of its messages are their resources', and what a run called is in ConversationRunDetail. */
@Generated
@Serializable
public data class Conversation(
    @get:JvmExposeBoxed
    public val conversationId: ConversationId,
    /** What to call the conversation: the name it was given, or else the name of its first turn's message. */
    public val title: String,
    /** The name it was given last. Absent when it was given none. */
    public val name: String? = null,
    /** Its turns, in the order they were recorded. Each says which it comes after, so two that come after one turn are two branches. */
    public val turns: kotlin.collections.List<ConversationTurn>,
    /** Its runs, in the order they were started. */
    public val runs: kotlin.collections.List<ConversationRun>,
) {
    /** How Java makes a `Conversation`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val conversationId: ConversationId,
        private val title: String,
        private val turns: kotlin.collections.List<ConversationTurn>,
        private val runs: kotlin.collections.List<ConversationRun>,
    ) {
        private var name: String? = null

        public fun name(name: String?): Builder = apply { this.name = name }

        public fun build(): Conversation = Conversation(conversationId = conversationId, title = title, name = name, turns = turns, runs = runs)
    }

    public companion object {
        /** A builder of a `Conversation` that states these, and what its setters add. */
        @JvmStatic
        @JvmExposeBoxed
        public fun builder(conversationId: ConversationId, title: String, turns: kotlin.collections.List<ConversationTurn>, runs: kotlin.collections.List<ConversationRun>): Builder = Builder(conversationId, title, turns, runs)
    }
}
