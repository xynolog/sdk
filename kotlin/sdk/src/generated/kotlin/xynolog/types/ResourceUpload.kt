// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)
@file:OptIn(kotlinx.serialization.ExperimentalSerializationApi::class, kotlin.ExperimentalStdlibApi::class)

package xynolog.types

import kotlinx.serialization.Serializable
import kotlinx.serialization.json.JsonIgnoreUnknownKeys
import xynolog.Generated
import xynolog.identifiers.AnnotationId
import xynolog.identifiers.JobId
import xynolog.identifiers.ResourceId

/** The multipart upload that creates a resource. A client sends it to the gateway's `POST /resources`; the gateway forwards it untouched to the Archivist's `POST /resources`, which stores the bytes and records the resource. One body, two hops. Who made the resource and who asked for it are never sent: the knowledge base derives `generator`, `creator` and `wasAttributedTo` from the verified uploader and the cited job. */
@Generated
@Serializable
@JsonIgnoreUnknownKeys
public data class ResourceUpload(
    /** What the resource is called, for people to read. Not empty, and at most 1024 code points. */
    public val name: String,
    /** The bytes, as the part carries them: the resource's display. */
    public val file: Binary,
    /** Further files of the resource, a part each: its representations beside the display. Each is stored and recorded as `POST /resources/{id}/representations` does. */
    public val representation: kotlin.collections.List<Binary>? = null,
    /** What the `representation` parts are: a JSON-stringified array of RepresentationFields, one for each part, in the parts' order. Absent when there is none. */
    public val representationFields: String? = null,
    /** Media type of the content (e.g. text/plain, text/markdown, image/png) */
    public val format: String,
    /** Where the content lives (file://... for local). Required — the client names the location; the server does not derive one. No part of its path begins with a `.`, unless it is `.` alone. No other file is there, and no resource holds one there, by whatever name of the place, though the file be gone. */
    public val storageUri: String,
    /** IETF BCP 47 language tag (e.g., en, es-ES). */
    public val language: String? = null,
    /** JSON-stringified array of entity type names */
    public val entityTypes: String? = null,
    /** The annotation the content was made for, when it was made for one. Nested into generatedFrom.annotationId on the persisted event. */
    @get:JvmExposeBoxed
    public val sourceAnnotationId: AnnotationId? = null,
    /** The resource the content was made from, which that annotation is on. Nested into generatedFrom.resourceId on the persisted event. */
    @get:JvmExposeBoxed
    public val sourceResourceId: ResourceId? = null,
    /** What whoever made the content was asked for, in the words they were asked in. */
    public val generationPrompt: String? = null,
    /** The address the content came from and how it was learned: a JSON-stringified ResourceOrigin. Absent when the uploader knows none. */
    public val originatedFrom: String? = null,
    /** What the content was made with, when the uploader says: a JSON-stringified array of Instrument, never empty. The knowledge base records it on the event that creates the resource, as the uploader's own word. Each file of `representation` states its own in `representationFields`. */
    public val instrument: String? = null,
    /** The job this resource is made for, of which it is the one resource. The knowledge base takes it from the job's holder alone, and records whoever the job is for as who asked for it. Absent when the uploader makes it on their own account. */
    @get:JvmExposeBoxed
    public val jobId: JobId? = null,
    /** The attempt of that job in which this is written, which its sender holds. With `jobId`, and never without. In decimal digits. */
    public val attempt: String? = null,
    /** 'true' or 'false' — whether the resource is a draft */
    public val isDraft: String? = null,
    /** A clone token from `yield:clone-token-requested`. With it, the resource is created as a clone of the token's source, inheriting its entity types; `language`, `entityTypes`, `originatedFrom`, `sourceAnnotationId`, `sourceResourceId` and `generationPrompt` are then not read. `instrument` is: it says what the clone was made with. */
    public val cloneToken: String? = null,
    /** With `cloneToken`: 'true' archives the source once the clone exists. */
    public val archiveOriginal: String? = null,
) {
    /** How Java makes a `ResourceUpload`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val name: String,
        private val file: Binary,
        private val format: String,
        private val storageUri: String,
    ) {
        private var representation: kotlin.collections.List<Binary>? = null
        private var representationFields: String? = null
        private var language: String? = null
        private var entityTypes: String? = null
        private var sourceAnnotationId: AnnotationId? = null
        private var sourceResourceId: ResourceId? = null
        private var generationPrompt: String? = null
        private var originatedFrom: String? = null
        private var instrument: String? = null
        private var jobId: JobId? = null
        private var attempt: String? = null
        private var isDraft: String? = null
        private var cloneToken: String? = null
        private var archiveOriginal: String? = null

        public fun representation(representation: kotlin.collections.List<Binary>?): Builder = apply { this.representation = representation }
        public fun representationFields(representationFields: String?): Builder = apply { this.representationFields = representationFields }
        public fun language(language: String?): Builder = apply { this.language = language }
        public fun entityTypes(entityTypes: String?): Builder = apply { this.entityTypes = entityTypes }

        @JvmExposeBoxed
        public fun sourceAnnotationId(sourceAnnotationId: AnnotationId?): Builder = apply { this.sourceAnnotationId = sourceAnnotationId }

        @JvmExposeBoxed
        public fun sourceResourceId(sourceResourceId: ResourceId?): Builder = apply { this.sourceResourceId = sourceResourceId }

        public fun generationPrompt(generationPrompt: String?): Builder = apply { this.generationPrompt = generationPrompt }
        public fun originatedFrom(originatedFrom: String?): Builder = apply { this.originatedFrom = originatedFrom }
        public fun instrument(instrument: String?): Builder = apply { this.instrument = instrument }

        @JvmExposeBoxed
        public fun jobId(jobId: JobId?): Builder = apply { this.jobId = jobId }

        public fun attempt(attempt: String?): Builder = apply { this.attempt = attempt }
        public fun isDraft(isDraft: String?): Builder = apply { this.isDraft = isDraft }
        public fun cloneToken(cloneToken: String?): Builder = apply { this.cloneToken = cloneToken }
        public fun archiveOriginal(archiveOriginal: String?): Builder = apply { this.archiveOriginal = archiveOriginal }

        public fun build(): ResourceUpload = ResourceUpload(name = name, file = file, representation = representation, representationFields = representationFields, format = format, storageUri = storageUri, language = language, entityTypes = entityTypes, sourceAnnotationId = sourceAnnotationId, sourceResourceId = sourceResourceId, generationPrompt = generationPrompt, originatedFrom = originatedFrom, instrument = instrument, jobId = jobId, attempt = attempt, isDraft = isDraft, cloneToken = cloneToken, archiveOriginal = archiveOriginal)
    }

    public companion object {
        /** A builder of a `ResourceUpload` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(name: String, file: Binary, format: String, storageUri: String): Builder = Builder(name, file, format, storageUri)
    }
}
