// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)
@file:OptIn(kotlinx.serialization.ExperimentalSerializationApi::class, kotlin.ExperimentalStdlibApi::class)

package xynolog.types

import kotlinx.serialization.Serializable
import kotlinx.serialization.json.JsonIgnoreUnknownKeys
import xynolog.Generated
import xynolog.identifiers.ConversationId
import xynolog.identifiers.RunId
import xynolog.identifiers.TurnId

/** Payload for conversation:run-started domain event: a model was given a conversation to answer. With the texts it was given, the turns from the oldest it was shown to the one it answers, and the calls and results of their runs, what it read can be put together again. */
@Generated
@Serializable
@JsonIgnoreUnknownKeys
public data class RunStartedPayload(
    @get:JvmExposeBoxed
    public val conversationId: ConversationId,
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
) {
    /** How Java makes a `RunStartedPayload`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val conversationId: ConversationId,
        private val runId: RunId,
        private val answersTurnId: TurnId,
        private val given: kotlin.collections.List<ResourceAtChecksum>,
        private val shownFromTurnId: TurnId,
    ) {
        private var callsShownFromTurnId: TurnId? = null

        @JvmExposeBoxed
        public fun callsShownFromTurnId(callsShownFromTurnId: TurnId?): Builder = apply { this.callsShownFromTurnId = callsShownFromTurnId }

        public fun build(): RunStartedPayload = RunStartedPayload(conversationId = conversationId, runId = runId, answersTurnId = answersTurnId, given = given, shownFromTurnId = shownFromTurnId, callsShownFromTurnId = callsShownFromTurnId)
    }

    public companion object {
        /** A builder of a `RunStartedPayload` that states these, and what its setters add. */
        @JvmStatic
        @JvmExposeBoxed
        public fun builder(conversationId: ConversationId, runId: RunId, answersTurnId: TurnId, given: kotlin.collections.List<ResourceAtChecksum>, shownFromTurnId: TurnId): Builder = Builder(conversationId, runId, answersTurnId, given, shownFromTurnId)
    }
}
