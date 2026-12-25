// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)
@file:OptIn(kotlinx.serialization.ExperimentalSerializationApi::class)

package xynolog.types

import kotlinx.serialization.Serializable
import kotlinx.serialization.json.JsonIgnoreUnknownKeys
import xynolog.Generated

/** What an upload states of a file it adds to a resource beside its display. */
@Generated
@Serializable
@JsonIgnoreUnknownKeys
public data class RepresentationFields(
    /** Media type of the file (e.g. application/pdf, image/png): one the media-type registry has. */
    public val format: String,
    public val rel: AddedRepresentationRole,
    /** Where the file goes in the working tree (file://...). No part of its path begins with a `.`, unless it is `.` alone. No other file is there, and no resource holds one there, by whatever name of the place, though the file be gone. */
    public val storageUri: String,
    /** IETF BCP 47 language tag (e.g., en, es-ES). */
    public val language: String? = null,
    /** What this file was made with, when the uploader says: a JSON-stringified array of Instrument, never empty. The knowledge base records it on the event that adds the file, as the uploader's own word, and the representation shows it. The display, and each other file, says its own. */
    public val instrument: String? = null,
) {
    /** How Java makes a `RepresentationFields`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val format: String,
        private val rel: AddedRepresentationRole,
        private val storageUri: String,
    ) {
        private var language: String? = null
        private var instrument: String? = null

        public fun language(language: String?): Builder = apply { this.language = language }
        public fun instrument(instrument: String?): Builder = apply { this.instrument = instrument }

        public fun build(): RepresentationFields = RepresentationFields(format = format, rel = rel, storageUri = storageUri, language = language, instrument = instrument)
    }

    public companion object {
        /** A builder of a `RepresentationFields` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(format: String, rel: AddedRepresentationRole, storageUri: String): Builder = Builder(format, rel, storageUri)
    }
}
