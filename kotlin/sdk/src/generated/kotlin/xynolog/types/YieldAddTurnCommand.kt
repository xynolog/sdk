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

/** Bus command to add a turn whose message is a resource the knowledge base already holds. A message that is not there yet is uploaded with its turn, at `PUT /conversations/{conversationId}/turns/{turnId}`. */
@Generated
@Serializable
@JsonIgnoreUnknownKeys
public data class YieldAddTurnCommand(
    @get:JvmExposeBoxed
    public val conversationId: ConversationId,
    @get:JvmExposeBoxed
    public val turnId: TurnId,
    /** The turn this one comes after. Absent for a turn that comes after none: the conversation's first, or a second beginning of it. */
    @get:JvmExposeBoxed
    public val priorTurnId: TurnId? = null,
    /** The resource that is the turn's message. */
    @get:JvmExposeBoxed
    public val resourceId: ResourceId,
    /** The run of a model that made the message. The turn ends it. Absent when no run did. */
    @get:JvmExposeBoxed
    public val runId: RunId? = null,
    /** Authenticated user's DID, injected by the /bus/emit gateway. Clients do not set this. */
    @SerialName("_userId")
    @get:JvmExposeBoxed
    public val userId: UserId? = null,
    /** What the emitter does this with, each thing by its name, when they say: a model, an application, a pen. The knowledge base records it on each event this command appends, beside the emitter's DID, as their own word. Unlike `_userId`, which the gateway sets, nothing checks it. */
    public val instrument: kotlin.collections.List<Instrument>? = null,
) {
    /** How Java makes a `YieldAddTurnCommand`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val conversationId: ConversationId,
        private val turnId: TurnId,
        private val resourceId: ResourceId,
    ) {
        private var priorTurnId: TurnId? = null
        private var runId: RunId? = null
        private var userId: UserId? = null
        private var instrument: kotlin.collections.List<Instrument>? = null

        @JvmExposeBoxed
        public fun priorTurnId(priorTurnId: TurnId?): Builder = apply { this.priorTurnId = priorTurnId }

        @JvmExposeBoxed
        public fun runId(runId: RunId?): Builder = apply { this.runId = runId }

        @JvmExposeBoxed
        public fun userId(userId: UserId?): Builder = apply { this.userId = userId }

        public fun instrument(instrument: kotlin.collections.List<Instrument>?): Builder = apply { this.instrument = instrument }

        public fun build(): YieldAddTurnCommand = YieldAddTurnCommand(conversationId = conversationId, turnId = turnId, priorTurnId = priorTurnId, resourceId = resourceId, runId = runId, userId = userId, instrument = instrument)
    }

    public companion object {
        /** A builder of a `YieldAddTurnCommand` that states these, and what its setters add. */
        @JvmStatic
        @JvmExposeBoxed
        public fun builder(conversationId: ConversationId, turnId: TurnId, resourceId: ResourceId): Builder = Builder(conversationId, turnId, resourceId)
    }
}
