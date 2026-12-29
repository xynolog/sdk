// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)
@file:OptIn(kotlinx.serialization.ExperimentalSerializationApi::class, kotlin.ExperimentalStdlibApi::class)

package xynolog.types

import kotlinx.serialization.EncodeDefault
import kotlinx.serialization.Serializable
import kotlinx.serialization.json.JsonIgnoreUnknownKeys
import xynolog.Generated
import xynolog.identifiers.JobId

/** The multipart upload that adds an anchored text to a resource: the file, and its AnchoredTextFields. It is sent and forwarded as a RepresentationUpload is, and by the same routes. */
@Generated
@Serializable
@JsonIgnoreUnknownKeys
public data class AnchoredTextUpload(
    /** The media type of an anchored text, which no upload gives a file of another `rel`. The bytes are a PageAnchoredText. */
    @EncodeDefault
    public val format: AnchoredTextFieldsFormat = AnchoredTextFieldsFormat.ApplicationVndXynologAnchoredTextPlusJson,
    @EncodeDefault
    public val rel: AnchoredTextFieldsRel = AnchoredTextFieldsRel.AnchoredText,
    /** The checksum of the bytes this text was read from: the display's, or those of a content it had before, as when it was given new content while the text was read. The upload is refused where the display never had them. */
    public val contentChecksum: String,
    /** The checksum of the anchored text this one takes the place of, which is the one read from the same bytes. Absent where there is none. The upload is refused where those bytes have another by now. */
    public val replaces: String? = null,
    /** The job this text is made for: one that yields it, or the one that made the resource. The knowledge base takes it from the job's holder alone. Absent when the uploader adds it on their own account. */
    @get:JvmExposeBoxed
    public val jobId: JobId? = null,
    /** The attempt of that job in which this is written, which its sender holds. With `jobId`, and never without. In decimal digits. */
    public val attempt: String? = null,
    /** IETF BCP 47 language tag (e.g., en, es-ES). */
    public val language: String? = null,
    /** What this file was made with, when the uploader says: a JSON-stringified array of Instrument, never empty. The knowledge base records it on the event that adds the file, as the uploader's own word, and the representation shows it. The display, and each other file, says its own. */
    public val instrument: String? = null,
    /** The bytes, as the part carries them. */
    public val file: Binary,
) {
    /** How Java makes a `AnchoredTextUpload`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val contentChecksum: String,
        private val file: Binary,
    ) {
        private var replaces: String? = null
        private var jobId: JobId? = null
        private var attempt: String? = null
        private var language: String? = null
        private var instrument: String? = null

        public fun replaces(replaces: String?): Builder = apply { this.replaces = replaces }

        @JvmExposeBoxed
        public fun jobId(jobId: JobId?): Builder = apply { this.jobId = jobId }

        public fun attempt(attempt: String?): Builder = apply { this.attempt = attempt }
        public fun language(language: String?): Builder = apply { this.language = language }
        public fun instrument(instrument: String?): Builder = apply { this.instrument = instrument }

        public fun build(): AnchoredTextUpload = AnchoredTextUpload(contentChecksum = contentChecksum, replaces = replaces, jobId = jobId, attempt = attempt, language = language, instrument = instrument, file = file)
    }

    public companion object {
        /** A builder of a `AnchoredTextUpload` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(contentChecksum: String, file: Binary): Builder = Builder(contentChecksum, file)
    }
}
