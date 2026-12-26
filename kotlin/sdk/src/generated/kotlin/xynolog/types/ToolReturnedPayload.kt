// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)
@file:OptIn(kotlinx.serialization.ExperimentalSerializationApi::class, kotlin.ExperimentalStdlibApi::class)

package xynolog.types

import kotlinx.serialization.Serializable
import kotlinx.serialization.json.JsonIgnoreUnknownKeys
import xynolog.Generated
import xynolog.identifiers.CallId
import xynolog.identifiers.ConversationId
import xynolog.identifiers.RunId

/** Payload for conversation:tool-returned domain event: what became of one tool call, and what the model was told. */
@Generated
@Serializable
@JsonIgnoreUnknownKeys
public data class ToolReturnedPayload(
    @get:JvmExposeBoxed
    public val conversationId: ConversationId,
    @get:JvmExposeBoxed
    public val runId: RunId,
    @get:JvmExposeBoxed
    public val callId: CallId,
    public val outcome: ToolCallOutcome,
    /** What the model was told of it, word for word: the tool's result, its failure, or that the person declined. */
    public val told: String,
) {
    /** How Java makes a `ToolReturnedPayload`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val conversationId: ConversationId,
        private val runId: RunId,
        private val callId: CallId,
        private val outcome: ToolCallOutcome,
        private val told: String,
    ) {
        public fun build(): ToolReturnedPayload = ToolReturnedPayload(conversationId = conversationId, runId = runId, callId = callId, outcome = outcome, told = told)
    }

    public companion object {
        /** A builder of a `ToolReturnedPayload` that states these, and what its setters add. */
        @JvmStatic
        @JvmExposeBoxed
        public fun builder(conversationId: ConversationId, runId: RunId, callId: CallId, outcome: ToolCallOutcome, told: String): Builder = Builder(conversationId, runId, callId, outcome, told)
    }
}
