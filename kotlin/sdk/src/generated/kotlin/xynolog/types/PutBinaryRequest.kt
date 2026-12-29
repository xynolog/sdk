// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)
@file:OptIn(kotlin.ExperimentalStdlibApi::class)

package xynolog.types

import xynolog.Generated
import xynolog.identifiers.AnnotationId
import xynolog.identifiers.JobId
import xynolog.identifiers.ResourceId

/** What uploading a resource is handed: its bytes, what the upload states of them, and, for a clone, its token. Each member is as a caller holds it; ResourceUpload is the multipart body the content transport sends of it. */
@Generated
public data class PutBinaryRequest(
    /** What the resource is called, for people to read. Not empty, and at most 1024 code points. */
    public val name: String,
    /** The bytes of the resource's display, opened for each sending of the upload: the multipart body's `file` part each time. */
    public val file: ByteSource,
    /** Media type of the content (e.g. text/plain, text/markdown, image/png) */
    public val format: String,
    /** Where the content lives (file://... for local). Required — the client names the location; the server does not derive one. No part of its path begins with a `.`, unless it is `.` alone. No other file is there, and no resource holds one there, by whatever name of the place, though the file be gone. */
    public val storageUri: String,
    /** IETF BCP 47 language tag (e.g., en, es-ES). */
    public val language: String? = null,
    /** Further files of the resource, beside the display: the multipart body's `representation` parts and its `representationFields`. */
    public val representations: kotlin.collections.List<PutRepresentationRequest>? = null,
    public val entityTypes: kotlin.collections.List<String>? = null,
    @get:JvmExposeBoxed
    public val sourceAnnotationId: AnnotationId? = null,
    @get:JvmExposeBoxed
    public val sourceResourceId: ResourceId? = null,
    /** What whoever made the content was asked for, in the words they were asked in. */
    public val generationPrompt: String? = null,
    public val originatedFrom: ResourceOrigin? = null,
    /** What the emitter does this with, each thing by its name, when they say: a model, an application, a pen. The knowledge base records it on each event this command appends, beside the emitter's DID, as their own word. Unlike `_userId`, which the gateway sets, nothing checks it. */
    public val instrument: kotlin.collections.List<Instrument>? = null,
    /** The job this resource is made for. Absent when it is made on its uploader's own account. */
    @get:JvmExposeBoxed
    public val jobId: JobId? = null,
    /** The attempt of that job in which this is written, which its sender holds. With `jobId`, and never without. */
    @get:JvmExposeBoxed
    public val attempt: JobAttempt? = null,
    public val isDraft: Boolean? = null,
    /** A clone token from `yield:clone-token-requested`. With it, the resource is created as a clone of the token's source, inheriting its entity types; `language`, `entityTypes`, `originatedFrom`, `sourceAnnotationId`, `sourceResourceId` and `generationPrompt` are then not read. `instrument` is: it says what the clone was made with. */
    public val cloneToken: String? = null,
    public val archiveOriginal: Boolean? = null,
) {
    /** How Java makes a `PutBinaryRequest`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val name: String,
        private val file: ByteSource,
        private val format: String,
        private val storageUri: String,
    ) {
        private var language: String? = null
        private var representations: kotlin.collections.List<PutRepresentationRequest>? = null
        private var entityTypes: kotlin.collections.List<String>? = null
        private var sourceAnnotationId: AnnotationId? = null
        private var sourceResourceId: ResourceId? = null
        private var generationPrompt: String? = null
        private var originatedFrom: ResourceOrigin? = null
        private var instrument: kotlin.collections.List<Instrument>? = null
        private var jobId: JobId? = null
        private var attempt: JobAttempt? = null
        private var isDraft: Boolean? = null
        private var cloneToken: String? = null
        private var archiveOriginal: Boolean? = null

        public fun language(language: String?): Builder = apply { this.language = language }
        public fun representations(representations: kotlin.collections.List<PutRepresentationRequest>?): Builder = apply { this.representations = representations }
        public fun entityTypes(entityTypes: kotlin.collections.List<String>?): Builder = apply { this.entityTypes = entityTypes }

        @JvmExposeBoxed
        public fun sourceAnnotationId(sourceAnnotationId: AnnotationId?): Builder = apply { this.sourceAnnotationId = sourceAnnotationId }

        @JvmExposeBoxed
        public fun sourceResourceId(sourceResourceId: ResourceId?): Builder = apply { this.sourceResourceId = sourceResourceId }

        public fun generationPrompt(generationPrompt: String?): Builder = apply { this.generationPrompt = generationPrompt }
        public fun originatedFrom(originatedFrom: ResourceOrigin?): Builder = apply { this.originatedFrom = originatedFrom }
        public fun instrument(instrument: kotlin.collections.List<Instrument>?): Builder = apply { this.instrument = instrument }

        @JvmExposeBoxed
        public fun jobId(jobId: JobId?): Builder = apply { this.jobId = jobId }

        @JvmExposeBoxed
        public fun attempt(attempt: JobAttempt?): Builder = apply { this.attempt = attempt }

        public fun isDraft(isDraft: Boolean?): Builder = apply { this.isDraft = isDraft }
        public fun cloneToken(cloneToken: String?): Builder = apply { this.cloneToken = cloneToken }
        public fun archiveOriginal(archiveOriginal: Boolean?): Builder = apply { this.archiveOriginal = archiveOriginal }

        public fun build(): PutBinaryRequest = PutBinaryRequest(name = name, file = file, format = format, storageUri = storageUri, language = language, representations = representations, entityTypes = entityTypes, sourceAnnotationId = sourceAnnotationId, sourceResourceId = sourceResourceId, generationPrompt = generationPrompt, originatedFrom = originatedFrom, instrument = instrument, jobId = jobId, attempt = attempt, isDraft = isDraft, cloneToken = cloneToken, archiveOriginal = archiveOriginal)
    }

    public companion object {
        /** A builder of a `PutBinaryRequest` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(name: String, file: ByteSource, format: String, storageUri: String): Builder = Builder(name, file, format, storageUri)
    }
}
