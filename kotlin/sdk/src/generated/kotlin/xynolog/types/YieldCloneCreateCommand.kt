// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)
@file:OptIn(kotlinx.serialization.ExperimentalSerializationApi::class, kotlin.ExperimentalStdlibApi::class)

package xynolog.types

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import kotlinx.serialization.json.JsonIgnoreUnknownKeys
import xynolog.Generated
import xynolog.identifiers.UserId

/** Bus command to create a cloned resource from a clone token. The copy's bytes are a file of the working tree BEFORE this command is emitted, because bytes never travel over the bus — the command carries the storage coordinates, never content. A copy whose bytes are uploaded is made by the upload, which carries the token. */
@Generated
@Serializable
@JsonIgnoreUnknownKeys
public data class YieldCloneCreateCommand(
    /** Authenticated user's DID, injected by the /bus/emit gateway. Clients do not set this. */
    @SerialName("_userId")
    @get:JvmExposeBoxed
    public val userId: UserId? = null,
    /** What the emitter does this with, each thing by its name, when they say: a model, an application, a pen. The knowledge base records it on each event this command appends, beside the emitter's DID, as their own word. Unlike `_userId`, which the gateway sets, nothing checks it. */
    public val instrument: kotlin.collections.List<Instrument>? = null,
    public val token: String,
    /** What the copy is called. Not empty, and at most 1024 code points. */
    public val name: String,
    /** Where the caller already wrote the clone's bytes — an instruction, not a copy of the stored fact (that lives on the clone's display). It names a file that is there already and that no resource holds, by whatever name of the place, though the file be gone. Working-tree URI, only file:// is supported. */
    public val storageUri: String,
    public val contentChecksum: String,
    public val byteSize: Long,
    @get:JvmExposeBoxed
    public val format: ContentFormat,
    public val archiveOriginal: Boolean? = null,
) {
    /** How Java makes a `YieldCloneCreateCommand`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val token: String,
        private val name: String,
        private val storageUri: String,
        private val contentChecksum: String,
        private val byteSize: Long,
        private val format: ContentFormat,
    ) {
        private var userId: UserId? = null
        private var instrument: kotlin.collections.List<Instrument>? = null
        private var archiveOriginal: Boolean? = null

        @JvmExposeBoxed
        public fun userId(userId: UserId?): Builder = apply { this.userId = userId }

        public fun instrument(instrument: kotlin.collections.List<Instrument>?): Builder = apply { this.instrument = instrument }
        public fun archiveOriginal(archiveOriginal: Boolean?): Builder = apply { this.archiveOriginal = archiveOriginal }

        public fun build(): YieldCloneCreateCommand = YieldCloneCreateCommand(userId = userId, instrument = instrument, token = token, name = name, storageUri = storageUri, contentChecksum = contentChecksum, byteSize = byteSize, format = format, archiveOriginal = archiveOriginal)
    }

    public companion object {
        /** A builder of a `YieldCloneCreateCommand` that states these, and what its setters add. */
        @JvmStatic
        @JvmExposeBoxed
        public fun builder(token: String, name: String, storageUri: String, contentChecksum: String, byteSize: Long, format: ContentFormat): Builder = Builder(token, name, storageUri, contentChecksum, byteSize, format)
    }
}
