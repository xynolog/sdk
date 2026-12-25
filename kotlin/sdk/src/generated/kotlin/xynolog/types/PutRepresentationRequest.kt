// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import xynolog.Generated

/** What uploading one more file of a resource is handed: its bytes, and what the upload states of them. RepresentationUpload is the multipart body the content transport sends of it. */
@Generated
public data class PutRepresentationRequest(
    /** The bytes, opened for each sending of the upload. */
    public val file: ByteSource,
    /** Media type of the file (e.g. application/pdf, image/png): one the media-type registry has. */
    public val format: String,
    public val rel: AddedRepresentationRole,
    /** Where the file goes in the working tree (file://...). No part of its path begins with a `.`, unless it is `.` alone. No other file is there, and no resource holds one there, by whatever name of the place, though the file be gone. */
    public val storageUri: String,
    /** IETF BCP 47 language tag (e.g., en, es-ES). */
    public val language: String? = null,
    /** What this rendition was made with, each thing by its name, as the upload or command that gave its bytes states: their own word, which nothing checks. New bytes for a resource's display are a new rendition, so the display carries what they were made with, or nothing where nothing was stated. A rendition read from the graph, as a search's may be, does not carry it. */
    public val instrument: kotlin.collections.List<Instrument>? = null,
) {
    /** How Java makes a `PutRepresentationRequest`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val file: ByteSource,
        private val format: String,
        private val rel: AddedRepresentationRole,
        private val storageUri: String,
    ) {
        private var language: String? = null
        private var instrument: kotlin.collections.List<Instrument>? = null

        public fun language(language: String?): Builder = apply { this.language = language }
        public fun instrument(instrument: kotlin.collections.List<Instrument>?): Builder = apply { this.instrument = instrument }

        public fun build(): PutRepresentationRequest = PutRepresentationRequest(file = file, format = format, rel = rel, storageUri = storageUri, language = language, instrument = instrument)
    }

    public companion object {
        /** A builder of a `PutRepresentationRequest` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(file: ByteSource, format: String, rel: AddedRepresentationRole, storageUri: String): Builder = Builder(file, format, rel, storageUri)
    }
}
