// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)
@file:OptIn(kotlinx.serialization.ExperimentalSerializationApi::class, kotlin.ExperimentalStdlibApi::class)

package xynolog.types

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import kotlinx.serialization.json.JsonIgnoreUnknownKeys
import xynolog.Generated
import xynolog.identifiers.CallId
import xynolog.identifiers.ConversationId
import xynolog.identifiers.RunId
import xynolog.identifiers.UserId

/** Bus command to record what became of one tool call, and what the model is told of it. */
@Generated
@Serializable
@JsonIgnoreUnknownKeys
public data class ConversationReturnToolCommand(
    @get:JvmExposeBoxed
    public val conversationId: ConversationId,
    @get:JvmExposeBoxed
    public val runId: RunId,
    @get:JvmExposeBoxed
    public val callId: CallId,
    public val outcome: ToolCallOutcome,
    /** What the model was told of it, word for word: the tool's result, its failure, or that the person declined. */
    public val told: String,
    /** Authenticated user's DID, injected by the /bus/emit gateway. Clients do not set this. */
    @SerialName("_userId")
    @get:JvmExposeBoxed
    public val userId: UserId? = null,
    /** What the emitter does this with, each thing by its name, when they say: a model, an application, a pen. The knowledge base records it on each event this command appends, beside the emitter's DID, as their own word. Unlike `_userId`, which the gateway sets, nothing checks it. */
    public val instrument: kotlin.collections.List<Instrument>? = null,
) {
    /** How Java makes a `ConversationReturnToolCommand`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val conversationId: ConversationId,
        private val runId: RunId,
        private val callId: CallId,
        private val outcome: ToolCallOutcome,
        private val told: String,
    ) {
        private var userId: UserId? = null
        private var instrument: kotlin.collections.List<Instrument>? = null

        @JvmExposeBoxed
        public fun userId(userId: UserId?): Builder = apply { this.userId = userId }

        public fun instrument(instrument: kotlin.collections.List<Instrument>?): Builder = apply { this.instrument = instrument }

        public fun build(): ConversationReturnToolCommand = ConversationReturnToolCommand(conversationId = conversationId, runId = runId, callId = callId, outcome = outcome, told = told, userId = userId, instrument = instrument)
    }

    public companion object {
        /** A builder of a `ConversationReturnToolCommand` that states these, and what its setters add. */
        @JvmStatic
        @JvmExposeBoxed
        public fun builder(conversationId: ConversationId, runId: RunId, callId: CallId, outcome: ToolCallOutcome, told: String): Builder = Builder(conversationId, runId, callId, outcome, told)
    }
}
