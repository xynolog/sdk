// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)
@file:OptIn(kotlinx.serialization.ExperimentalSerializationApi::class, kotlin.ExperimentalStdlibApi::class)

package xynolog.types

import kotlinx.serialization.Serializable
import kotlinx.serialization.json.JsonIgnoreUnknownKeys
import xynolog.Generated
import xynolog.identifiers.ConversationId
import xynolog.identifiers.RunId

/** Payload for conversation:run-ended domain event: a run ended without an answer. */
@Generated
@Serializable
@JsonIgnoreUnknownKeys
public data class RunEndedPayload(
    @get:JvmExposeBoxed
    public val conversationId: ConversationId,
    @get:JvmExposeBoxed
    public val runId: RunId,
    public val outcome: RunEnd,
    /** Why, in words: a failure's message, or what cut the run off. Absent when there is nothing to say. */
    public val reason: String? = null,
) {
    /** How Java makes a `RunEndedPayload`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val conversationId: ConversationId,
        private val runId: RunId,
        private val outcome: RunEnd,
    ) {
        private var reason: String? = null

        public fun reason(reason: String?): Builder = apply { this.reason = reason }

        public fun build(): RunEndedPayload = RunEndedPayload(conversationId = conversationId, runId = runId, outcome = outcome, reason = reason)
    }

    public companion object {
        /** A builder of a `RunEndedPayload` that states these, and what its setters add. */
        @JvmStatic
        @JvmExposeBoxed
        public fun builder(conversationId: ConversationId, runId: RunId, outcome: RunEnd): Builder = Builder(conversationId, runId, outcome)
    }
}
