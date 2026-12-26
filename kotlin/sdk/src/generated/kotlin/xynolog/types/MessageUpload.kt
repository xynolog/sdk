// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)
@file:OptIn(kotlinx.serialization.ExperimentalSerializationApi::class, kotlin.ExperimentalStdlibApi::class)

package xynolog.types

import kotlinx.serialization.Serializable
import kotlinx.serialization.json.JsonIgnoreUnknownKeys
import xynolog.Generated
import xynolog.identifiers.RunId
import xynolog.identifiers.TurnId

/** The multipart upload of a turn with its message. A client sends it to the gateway's `PUT /conversations/{conversationId}/turns/{turnId}`, which forwards it untouched to the Archivist's route of the same path. The Archivist makes the message a resource, chooses where its file goes, and adds the turn. The two ids of the path name the turn, so an upload sent again under them is the same one. */
@Generated
@Serializable
@JsonIgnoreUnknownKeys
public data class MessageUpload(
    /** The message's name, as its resource has it. The first turn's is the conversation's title until the conversation is named. */
    public val name: String,
    /** The message's bytes, as the part carries them. */
    public val file: Binary,
    /** Media type of the message (e.g. text/markdown) */
    public val format: String,
    /** The turn this one comes after. Absent for a turn that comes after none: the conversation's first, or a second beginning of it. */
    @get:JvmExposeBoxed
    public val priorTurnId: TurnId? = null,
    /** The run of a model that made the message. The turn ends it. Absent when no run did. */
    @get:JvmExposeBoxed
    public val runId: RunId? = null,
    /** What the message was written with, when the uploader says: a JSON-stringified array of Instrument, never empty. The knowledge base records it on the event that makes the resource and on the one that adds the turn, as the uploader's own word. */
    public val instrument: String? = null,
) {
    /** How Java makes a `MessageUpload`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val name: String,
        private val file: Binary,
        private val format: String,
    ) {
        private var priorTurnId: TurnId? = null
        private var runId: RunId? = null
        private var instrument: String? = null

        @JvmExposeBoxed
        public fun priorTurnId(priorTurnId: TurnId?): Builder = apply { this.priorTurnId = priorTurnId }

        @JvmExposeBoxed
        public fun runId(runId: RunId?): Builder = apply { this.runId = runId }

        public fun instrument(instrument: String?): Builder = apply { this.instrument = instrument }

        public fun build(): MessageUpload = MessageUpload(name = name, file = file, format = format, priorTurnId = priorTurnId, runId = runId, instrument = instrument)
    }

    public companion object {
        /** A builder of a `MessageUpload` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(name: String, file: Binary, format: String): Builder = Builder(name, file, format)
    }
}
