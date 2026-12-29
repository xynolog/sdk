// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)
@file:OptIn(kotlin.ExperimentalStdlibApi::class)

package xynolog.types

import xynolog.Generated
import xynolog.identifiers.JobId

/** What uploading a resource's anchored text is handed: its bytes, a PageAnchoredText, and what the upload states of them. The transport states the rest of AnchoredTextFields, which is the same for every one: its `format` and its `rel`. AnchoredTextUpload is the multipart body the content transport sends of it. */
@Generated
public data class PutAnchoredTextRequest(
    /** The bytes, opened for each sending of the upload. */
    public val file: ByteSource,
    /** What this rendition was made with, each thing by its name, as the upload or command that gave its bytes states: their own word, which nothing checks. New bytes for a resource's display are a new rendition, so the display carries what they were made with, or nothing where nothing was stated. A rendition read from the graph, as a search's may be, does not carry it. */
    public val instrument: kotlin.collections.List<Instrument>? = null,
    /** The job this text is made for: one that yields it, or the one that made the resource. Absent when it is added on its uploader's own account. */
    @get:JvmExposeBoxed
    public val jobId: JobId? = null,
    /** The attempt of that job in which this is written, which its sender holds. With `jobId`, and never without. */
    @get:JvmExposeBoxed
    public val attempt: JobAttempt? = null,
    /** The checksum of the bytes this text was read from: the display's, or those of a content it had before, as when it was given new content while the text was read. The upload is refused where the display never had them. */
    public val contentChecksum: String,
    /** The checksum of the anchored text this one takes the place of, which is the one read from the same bytes. Absent where there is none. The upload is refused where those bytes have another by now. */
    public val replaces: String? = null,
    /** IETF BCP 47 language tag (e.g., en, es-ES). */
    public val language: String? = null,
) {
    /** How Java makes a `PutAnchoredTextRequest`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val file: ByteSource,
        private val contentChecksum: String,
    ) {
        private var instrument: kotlin.collections.List<Instrument>? = null
        private var jobId: JobId? = null
        private var attempt: JobAttempt? = null
        private var replaces: String? = null
        private var language: String? = null

        public fun instrument(instrument: kotlin.collections.List<Instrument>?): Builder = apply { this.instrument = instrument }

        @JvmExposeBoxed
        public fun jobId(jobId: JobId?): Builder = apply { this.jobId = jobId }

        @JvmExposeBoxed
        public fun attempt(attempt: JobAttempt?): Builder = apply { this.attempt = attempt }

        public fun replaces(replaces: String?): Builder = apply { this.replaces = replaces }
        public fun language(language: String?): Builder = apply { this.language = language }

        public fun build(): PutAnchoredTextRequest = PutAnchoredTextRequest(file = file, instrument = instrument, jobId = jobId, attempt = attempt, contentChecksum = contentChecksum, replaces = replaces, language = language)
    }

    public companion object {
        /** A builder of a `PutAnchoredTextRequest` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(file: ByteSource, contentChecksum: String): Builder = Builder(file, contentChecksum)
    }
}
