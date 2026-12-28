// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

/** What creating a resource from a clone token is told: the token, the clone's name and text, where its text goes, what it was made with, and whether the source is archived once the clone exists. */
@Generated
@Serializable
public data class CreateFromTokenOptions(
    public val token: String,
    /** What the copy is called. Not empty, and at most 1024 code points. */
    public val name: String,
    /** The clone's text, uploaded as its content. */
    public val content: String,
    /** Where the content lives (file://... for local). Required — the client names the location; the server does not derive one. No part of its path begins with a `.`, unless it is `.` alone. No other file is there, and no resource holds one there, by whatever name of the place, though the file be gone. */
    public val storageUri: String,
    /** What the emitter does this with, each thing by its name, when they say: a model, an application, a pen. The knowledge base records it on each event this command appends, beside the emitter's DID, as their own word. Unlike `_userId`, which the gateway sets, nothing checks it. */
    public val instrument: kotlin.collections.List<Instrument>? = null,
    public val archiveOriginal: Boolean? = null,
) {
    /** How Java makes a `CreateFromTokenOptions`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val token: String,
        private val name: String,
        private val content: String,
        private val storageUri: String,
    ) {
        private var instrument: kotlin.collections.List<Instrument>? = null
        private var archiveOriginal: Boolean? = null

        public fun instrument(instrument: kotlin.collections.List<Instrument>?): Builder = apply { this.instrument = instrument }
        public fun archiveOriginal(archiveOriginal: Boolean?): Builder = apply { this.archiveOriginal = archiveOriginal }

        public fun build(): CreateFromTokenOptions = CreateFromTokenOptions(token = token, name = name, content = content, storageUri = storageUri, instrument = instrument, archiveOriginal = archiveOriginal)
    }

    public companion object {
        /** A builder of a `CreateFromTokenOptions` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(token: String, name: String, content: String, storageUri: String): Builder = Builder(token, name, content, storageUri)
    }
}
