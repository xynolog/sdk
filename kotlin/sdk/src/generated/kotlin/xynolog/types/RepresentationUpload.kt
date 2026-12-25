// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)
@file:OptIn(kotlinx.serialization.ExperimentalSerializationApi::class)

package xynolog.types

import kotlinx.serialization.Serializable
import kotlinx.serialization.json.JsonIgnoreUnknownKeys
import xynolog.Generated

/** The multipart upload that adds a representation to a resource: the file, and its RepresentationFields. A client sends it to the gateway's `POST /resources/{id}/representations`; the gateway forwards it untouched to the Archivist's, which stores the bytes and records the representation. */
@Generated
@Serializable
@JsonIgnoreUnknownKeys
public data class RepresentationUpload(
    /** Media type of the file (e.g. application/pdf, image/png): one the media-type registry has. */
    public val format: String,
    public val rel: AddedRepresentationRole,
    /** Where the file goes in the working tree (file://...). No part of its path begins with a `.`, unless it is `.` alone. No other file is there, and no resource holds one there, by whatever name of the place, though the file be gone. */
    public val storageUri: String,
    /** IETF BCP 47 language tag (e.g., en, es-ES). */
    public val language: String? = null,
    /** What this file was made with, when the uploader says: a JSON-stringified array of Instrument, never empty. The knowledge base records it on the event that adds the file, as the uploader's own word, and the representation shows it. The display, and each other file, says its own. */
    public val instrument: String? = null,
    /** The bytes, as the part carries them. */
    public val file: Binary,
) {
    /** How Java makes a `RepresentationUpload`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val format: String,
        private val rel: AddedRepresentationRole,
        private val storageUri: String,
        private val file: Binary,
    ) {
        private var language: String? = null
        private var instrument: String? = null

        public fun language(language: String?): Builder = apply { this.language = language }
        public fun instrument(instrument: String?): Builder = apply { this.instrument = instrument }

        public fun build(): RepresentationUpload = RepresentationUpload(format = format, rel = rel, storageUri = storageUri, language = language, instrument = instrument, file = file)
    }

    public companion object {
        /** A builder of a `RepresentationUpload` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(format: String, rel: AddedRepresentationRole, storageUri: String, file: Binary): Builder = Builder(format, rel, storageUri, file)
    }
}
