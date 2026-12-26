// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)
@file:OptIn(kotlinx.serialization.ExperimentalSerializationApi::class, kotlin.ExperimentalStdlibApi::class)

package xynolog.types

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import kotlinx.serialization.json.JsonIgnoreUnknownKeys
import xynolog.Generated
import xynolog.identifiers.ConversationId
import xynolog.identifiers.ResourceId
import xynolog.identifiers.RunId
import xynolog.identifiers.TurnId
import xynolog.identifiers.UserId

/** Bus command to record that a model is being given a conversation to answer. It is sent before the model is asked. */
@Generated
@Serializable
@JsonIgnoreUnknownKeys
public data class ConversationStartRunCommand(
    @get:JvmExposeBoxed
    public val conversationId: ConversationId,
    @get:JvmExposeBoxed
    public val runId: RunId,
    /** The turn the run answers. */
    @get:JvmExposeBoxed
    public val answersTurnId: TurnId,
    /** Each text the model is given beside the conversation, by the resource that holds it, in the order it is given them: one that `POST /given-texts` made. Empty when it is given none. */
    public val givenResourceIds: kotlin.collections.List<ResourceId>,
    /** The oldest turn whose message the model was shown: a turn on the way back from the one it answers, or that one. */
    @get:JvmExposeBoxed
    public val shownFromTurnId: TurnId,
    /** The oldest turn from which on the model was also shown the tool calls and results of the runs that made the messages it was shown. Absent when it was shown none. */
    @get:JvmExposeBoxed
    public val callsShownFromTurnId: TurnId? = null,
    /** Authenticated user's DID, injected by the /bus/emit gateway. Clients do not set this. */
    @SerialName("_userId")
    @get:JvmExposeBoxed
    public val userId: UserId? = null,
    /** What the emitter does this with, each thing by its name, when they say: a model, an application, a pen. The knowledge base records it on each event this command appends, beside the emitter's DID, as their own word. Unlike `_userId`, which the gateway sets, nothing checks it. */
    public val instrument: kotlin.collections.List<Instrument>? = null,
) {
    /** How Java makes a `ConversationStartRunCommand`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val conversationId: ConversationId,
        private val runId: RunId,
        private val answersTurnId: TurnId,
        private val givenResourceIds: kotlin.collections.List<ResourceId>,
        private val shownFromTurnId: TurnId,
    ) {
        private var callsShownFromTurnId: TurnId? = null
        private var userId: UserId? = null
        private var instrument: kotlin.collections.List<Instrument>? = null

        @JvmExposeBoxed
        public fun callsShownFromTurnId(callsShownFromTurnId: TurnId?): Builder = apply { this.callsShownFromTurnId = callsShownFromTurnId }

        @JvmExposeBoxed
        public fun userId(userId: UserId?): Builder = apply { this.userId = userId }

        public fun instrument(instrument: kotlin.collections.List<Instrument>?): Builder = apply { this.instrument = instrument }

        public fun build(): ConversationStartRunCommand = ConversationStartRunCommand(conversationId = conversationId, runId = runId, answersTurnId = answersTurnId, givenResourceIds = givenResourceIds, shownFromTurnId = shownFromTurnId, callsShownFromTurnId = callsShownFromTurnId, userId = userId, instrument = instrument)
    }

    public companion object {
        /** A builder of a `ConversationStartRunCommand` that states these, and what its setters add. */
        @JvmStatic
        @JvmExposeBoxed
        public fun builder(conversationId: ConversationId, runId: RunId, answersTurnId: TurnId, givenResourceIds: kotlin.collections.List<ResourceId>, shownFromTurnId: TurnId): Builder = Builder(conversationId, runId, answersTurnId, givenResourceIds, shownFromTurnId)
    }
}
