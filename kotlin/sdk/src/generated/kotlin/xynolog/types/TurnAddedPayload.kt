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

/** Payload for yield:turn-added domain event: a message joined a conversation. */
@Generated
@Serializable
@JsonIgnoreUnknownKeys
public data class TurnAddedPayload(
    @get:JvmExposeBoxed
    public val conversationId: ConversationId,
    @get:JvmExposeBoxed
    public val turnId: TurnId,
    /** The turn this one comes after. Absent for a turn that comes after none: the conversation's first, or a second beginning of it. */
    @get:JvmExposeBoxed
    public val priorTurnId: TurnId? = null,
    /** The resource that is the turn's message, and the content it then had. */
    public val message: ResourceAtChecksum,
    /** The run of a model that made the message. The turn ends it. Absent when no run did. */
    @get:JvmExposeBoxed
    public val runId: RunId? = null,
) {
    /** How Java makes a `TurnAddedPayload`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val conversationId: ConversationId,
        private val turnId: TurnId,
        private val message: ResourceAtChecksum,
    ) {
        private var priorTurnId: TurnId? = null
        private var runId: RunId? = null

        @JvmExposeBoxed
        public fun priorTurnId(priorTurnId: TurnId?): Builder = apply { this.priorTurnId = priorTurnId }

        @JvmExposeBoxed
        public fun runId(runId: RunId?): Builder = apply { this.runId = runId }

        public fun build(): TurnAddedPayload = TurnAddedPayload(conversationId = conversationId, turnId = turnId, priorTurnId = priorTurnId, message = message, runId = runId)
    }

    public companion object {
        /** A builder of a `TurnAddedPayload` that states these, and what its setters add. */
        @JvmStatic
        @JvmExposeBoxed
        public fun builder(conversationId: ConversationId, turnId: TurnId, message: ResourceAtChecksum): Builder = Builder(conversationId, turnId, message)
    }
}
