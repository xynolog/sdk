// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)
@file:OptIn(kotlin.ExperimentalStdlibApi::class)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated
import xynolog.identifiers.RunId
import xynolog.identifiers.TurnId

/** A run of a model over a conversation, as the conversation's log recorded it: what it was given, and how it stands. Its calls are in ConversationRunDetail. */
@Generated
@Serializable
public data class ConversationRun(
    @get:JvmExposeBoxed
    public val runId: RunId,
    /** The turn the run answers. */
    @get:JvmExposeBoxed
    public val answersTurnId: TurnId,
    /** Each text the model was given beside the conversation, its instructions and its tool definitions, in the order it was given them. Empty when it was given none. */
    public val given: kotlin.collections.List<ResourceAtChecksum>,
    /** The oldest turn whose message the model was shown: a turn on the way back from the one it answers, or that one. */
    @get:JvmExposeBoxed
    public val shownFromTurnId: TurnId,
    /** The oldest turn from which on the model was also shown the tool calls and results of the runs that made the messages it was shown. Absent when it was shown none. */
    @get:JvmExposeBoxed
    public val callsShownFromTurnId: TurnId? = null,
    /** Who started the run: the event's `userId`. */
    public val by: Agent,
    /** What they ran, by their own account: the model and its settings, and the application. Absent when they said nothing. */
    public val instrument: kotlin.collections.List<Instrument>? = null,
    /** When the run's start was recorded. */
    public val started: String,
    public val state: ConversationRunState,
    /** When what ended the run was recorded: its turn, or its end. Absent while it is open. */
    public val ended: String? = null,
    /** Why, in words: a failure's message, or what cut the run off. Absent when there is nothing to say. */
    public val reason: String? = null,
) {
    /** How Java makes a `ConversationRun`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val runId: RunId,
        private val answersTurnId: TurnId,
        private val given: kotlin.collections.List<ResourceAtChecksum>,
        private val shownFromTurnId: TurnId,
        private val by: Agent,
        private val started: String,
        private val state: ConversationRunState,
    ) {
        private var callsShownFromTurnId: TurnId? = null
        private var instrument: kotlin.collections.List<Instrument>? = null
        private var ended: String? = null
        private var reason: String? = null

        @JvmExposeBoxed
        public fun callsShownFromTurnId(callsShownFromTurnId: TurnId?): Builder = apply { this.callsShownFromTurnId = callsShownFromTurnId }

        public fun instrument(instrument: kotlin.collections.List<Instrument>?): Builder = apply { this.instrument = instrument }
        public fun ended(ended: String?): Builder = apply { this.ended = ended }
        public fun reason(reason: String?): Builder = apply { this.reason = reason }

        public fun build(): ConversationRun = ConversationRun(runId = runId, answersTurnId = answersTurnId, given = given, shownFromTurnId = shownFromTurnId, callsShownFromTurnId = callsShownFromTurnId, by = by, instrument = instrument, started = started, state = state, ended = ended, reason = reason)
    }

    public companion object {
        /** A builder of a `ConversationRun` that states these, and what its setters add. */
        @JvmStatic
        @JvmExposeBoxed
        public fun builder(runId: RunId, answersTurnId: TurnId, given: kotlin.collections.List<ResourceAtChecksum>, shownFromTurnId: TurnId, by: Agent, started: String, state: ConversationRunState): Builder = Builder(runId, answersTurnId, given, shownFromTurnId, by, started, state)
    }
}
