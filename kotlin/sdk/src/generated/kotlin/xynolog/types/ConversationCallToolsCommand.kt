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

/** Bus command to record the tool calls a model made at once. It is sent before any of them is run, and a call whose recording is refused is not made. */
@Generated
@Serializable
@JsonIgnoreUnknownKeys
public data class ConversationCallToolsCommand(
    @get:JvmExposeBoxed
    public val conversationId: ConversationId,
    @get:JvmExposeBoxed
    public val runId: RunId,
    /** What the model said beside its calls, in its own words. Absent when it said nothing. */
    public val said: String? = null,
    /** Each call, in the order the model made them. */
    public val calls: kotlin.collections.List<ToolCall>,
    /** Authenticated user's DID, injected by the /bus/emit gateway. Clients do not set this. */
    @SerialName("_userId")
    @get:JvmExposeBoxed
    public val userId: UserId? = null,
    /** What the emitter does this with, each thing by its name, when they say: a model, an application, a pen. The knowledge base records it on each event this command appends, beside the emitter's DID, as their own word. Unlike `_userId`, which the gateway sets, nothing checks it. */
    public val instrument: kotlin.collections.List<Instrument>? = null,
) {
    /** How Java makes a `ConversationCallToolsCommand`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val conversationId: ConversationId,
        private val runId: RunId,
        private val calls: kotlin.collections.List<ToolCall>,
    ) {
        private var said: String? = null
        private var userId: UserId? = null
        private var instrument: kotlin.collections.List<Instrument>? = null

        public fun said(said: String?): Builder = apply { this.said = said }

        @JvmExposeBoxed
        public fun userId(userId: UserId?): Builder = apply { this.userId = userId }

        public fun instrument(instrument: kotlin.collections.List<Instrument>?): Builder = apply { this.instrument = instrument }

        public fun build(): ConversationCallToolsCommand = ConversationCallToolsCommand(conversationId = conversationId, runId = runId, said = said, calls = calls, userId = userId, instrument = instrument)
    }

    public companion object {
        /** A builder of a `ConversationCallToolsCommand` that states these, and what its setters add. */
        @JvmStatic
        @JvmExposeBoxed
        public fun builder(conversationId: ConversationId, runId: RunId, calls: kotlin.collections.List<ToolCall>): Builder = Builder(conversationId, runId, calls)
    }
}
