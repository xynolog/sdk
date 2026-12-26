// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)
@file:OptIn(kotlinx.serialization.ExperimentalSerializationApi::class, kotlin.ExperimentalStdlibApi::class)

package xynolog.types

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import kotlinx.serialization.json.JsonIgnoreUnknownKeys
import xynolog.Generated
import xynolog.identifiers.ConversationId
import xynolog.identifiers.RunId
import xynolog.identifiers.UserId

/** Bus command to record that a run ended without an answer. An application that starts again sends one for each run it left open. */
@Generated
@Serializable
@JsonIgnoreUnknownKeys
public data class ConversationEndRunCommand(
    @get:JvmExposeBoxed
    public val conversationId: ConversationId,
    @get:JvmExposeBoxed
    public val runId: RunId,
    public val outcome: RunEnd,
    /** Why, in words: a failure's message, or what cut the run off. Absent when there is nothing to say. */
    public val reason: String? = null,
    /** Authenticated user's DID, injected by the /bus/emit gateway. Clients do not set this. */
    @SerialName("_userId")
    @get:JvmExposeBoxed
    public val userId: UserId? = null,
    /** What the emitter does this with, each thing by its name, when they say: a model, an application, a pen. The knowledge base records it on each event this command appends, beside the emitter's DID, as their own word. Unlike `_userId`, which the gateway sets, nothing checks it. */
    public val instrument: kotlin.collections.List<Instrument>? = null,
) {
    /** How Java makes a `ConversationEndRunCommand`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val conversationId: ConversationId,
        private val runId: RunId,
        private val outcome: RunEnd,
    ) {
        private var reason: String? = null
        private var userId: UserId? = null
        private var instrument: kotlin.collections.List<Instrument>? = null

        public fun reason(reason: String?): Builder = apply { this.reason = reason }

        @JvmExposeBoxed
        public fun userId(userId: UserId?): Builder = apply { this.userId = userId }

        public fun instrument(instrument: kotlin.collections.List<Instrument>?): Builder = apply { this.instrument = instrument }

        public fun build(): ConversationEndRunCommand = ConversationEndRunCommand(conversationId = conversationId, runId = runId, outcome = outcome, reason = reason, userId = userId, instrument = instrument)
    }

    public companion object {
        /** A builder of a `ConversationEndRunCommand` that states these, and what its setters add. */
        @JvmStatic
        @JvmExposeBoxed
        public fun builder(conversationId: ConversationId, runId: RunId, outcome: RunEnd): Builder = Builder(conversationId, runId, outcome)
    }
}
