// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)
@file:OptIn(kotlin.ExperimentalStdlibApi::class)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated
import xynolog.identifiers.RunId
import xynolog.identifiers.TurnId

/** A turn of a conversation, as its log recorded it. */
@Generated
@Serializable
public data class ConversationTurn(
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
    /** Who added the turn: the event's `userId`. */
    public val by: Agent,
    /** What they added it with, by their own account. Absent when they said nothing. */
    public val instrument: kotlin.collections.List<Instrument>? = null,
    /** When the turn was recorded. */
    public val added: String,
) {
    /** How Java makes a `ConversationTurn`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val turnId: TurnId,
        private val message: ResourceAtChecksum,
        private val by: Agent,
        private val added: String,
    ) {
        private var priorTurnId: TurnId? = null
        private var runId: RunId? = null
        private var instrument: kotlin.collections.List<Instrument>? = null

        @JvmExposeBoxed
        public fun priorTurnId(priorTurnId: TurnId?): Builder = apply { this.priorTurnId = priorTurnId }

        @JvmExposeBoxed
        public fun runId(runId: RunId?): Builder = apply { this.runId = runId }

        public fun instrument(instrument: kotlin.collections.List<Instrument>?): Builder = apply { this.instrument = instrument }

        public fun build(): ConversationTurn = ConversationTurn(turnId = turnId, priorTurnId = priorTurnId, message = message, runId = runId, by = by, instrument = instrument, added = added)
    }

    public companion object {
        /** A builder of a `ConversationTurn` that states these, and what its setters add. */
        @JvmStatic
        @JvmExposeBoxed
        public fun builder(turnId: TurnId, message: ResourceAtChecksum, by: Agent, added: String): Builder = Builder(turnId, message, by, added)
    }
}
