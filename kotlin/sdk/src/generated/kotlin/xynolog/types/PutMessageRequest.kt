// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)
@file:OptIn(kotlin.ExperimentalStdlibApi::class)

package xynolog.types

import xynolog.Generated
import xynolog.identifiers.RunId
import xynolog.identifiers.TurnId

/** What uploading a turn with its message is handed beside the conversation's id and the turn's: the message's bytes, and what the upload states of them and of the turn. Each member is as a caller holds it; MessageUpload is the multipart body the content transport sends of it. */
@Generated
public data class PutMessageRequest(
    /** The message's name, as its resource has it. The first turn's is the conversation's title until the conversation is named. */
    public val name: String,
    /** The message's bytes, opened for each sending of the upload: the multipart body's `file` part each time. */
    public val file: ByteSource,
    /** Media type of the message (e.g. text/markdown) */
    public val format: String,
    /** The turn this one comes after. Absent for a turn that comes after none: the conversation's first, or a second beginning of it. */
    @get:JvmExposeBoxed
    public val priorTurnId: TurnId? = null,
    /** The run of a model that made the message. The turn ends it. Absent when no run did. */
    @get:JvmExposeBoxed
    public val runId: RunId? = null,
    /** What the emitter does this with, each thing by its name, when they say: a model, an application, a pen. The knowledge base records it on each event this command appends, beside the emitter's DID, as their own word. Unlike `_userId`, which the gateway sets, nothing checks it. */
    public val instrument: kotlin.collections.List<Instrument>? = null,
) {
    /** How Java makes a `PutMessageRequest`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val name: String,
        private val file: ByteSource,
        private val format: String,
    ) {
        private var priorTurnId: TurnId? = null
        private var runId: RunId? = null
        private var instrument: kotlin.collections.List<Instrument>? = null

        @JvmExposeBoxed
        public fun priorTurnId(priorTurnId: TurnId?): Builder = apply { this.priorTurnId = priorTurnId }

        @JvmExposeBoxed
        public fun runId(runId: RunId?): Builder = apply { this.runId = runId }

        public fun instrument(instrument: kotlin.collections.List<Instrument>?): Builder = apply { this.instrument = instrument }

        public fun build(): PutMessageRequest = PutMessageRequest(name = name, file = file, format = format, priorTurnId = priorTurnId, runId = runId, instrument = instrument)
    }

    public companion object {
        /** A builder of a `PutMessageRequest` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(name: String, file: ByteSource, format: String): Builder = Builder(name, file, format)
    }
}
