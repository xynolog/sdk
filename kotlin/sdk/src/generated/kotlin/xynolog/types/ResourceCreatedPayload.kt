// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)
@file:OptIn(kotlinx.serialization.ExperimentalSerializationApi::class, kotlin.ExperimentalStdlibApi::class)

package xynolog.types

import kotlinx.serialization.Serializable
import kotlinx.serialization.json.JsonIgnoreUnknownKeys
import xynolog.Generated
import xynolog.identifiers.JobId

/** Payload for yield:created domain event */
@Generated
@Serializable
@JsonIgnoreUnknownKeys
public data class ResourceCreatedPayload(
    public val name: String,
    @get:JvmExposeBoxed
    public val format: ContentFormat,
    /** SHA-256 of content */
    public val contentChecksum: String,
    public val contentByteSize: Long? = null,
    public val entityTypes: kotlin.collections.List<String>? = null,
    /** The creating instruction's URI, recorded on the event. Append-only, so this value never changes — the LOCATION the projection serves is maintained across moves and lives on the resource's display, relocated by yield:moved. Optional: a resource may have no bytes. Working-tree URI, only file:// is supported (e.g. file://docs/overview.md). */
    public val storageUri: String? = null,
    public val language: String? = null,
    public val isDraft: Boolean? = null,
    /** The job this resource was made in fulfilment of, when its create cited one. A write that cites the same job on this resource, by the one who made it, is attributed to that job's requester: the `creator` here. */
    @get:JvmExposeBoxed
    public val jobId: JobId? = null,
    /** What this resource was generated from: the resource, and the annotation on it when the generation was for one. The resource's descriptor names the resource as `wasDerivedFrom`. */
    public val generatedFrom: ResourceCreatedPayloadGeneratedFrom? = null,
    public val generationPrompt: String? = null,
    /** The address this resource came from and how it was learned, as the create stated them. The resource's descriptor carries the same. Absent when the create stated none. */
    public val originatedFrom: ResourceOrigin? = null,
    /** What this resource was made as, when it was made for a conversation. The Archivist's own word, of an upload that only it may make one by: no other command or upload carries it. Absent for any other resource. */
    public val madeAs: MadeAs? = null,
    /** Who made this resource: the verified emitter of the create, a person or software alike. Set by the knowledge base at write time, never sent by the emitter. */
    public val generator: Agent,
    /** Who requested this resource — derived by the knowledge base at write time, never sent by the emitter. For a resource created in fulfilment of a job, the requester recorded on that job's job:assigned; otherwise the emitter itself. */
    public val creator: Agent,
    /** PROV-O wasAttributedTo, derived at write time from `creator` and the executor: both parties when they differ, one when they are the same. The value the resource view carries; readers do not re-derive it. */
    public val wasAttributedTo: OneOrMoreAgents,
) {
    /** How Java makes a `ResourceCreatedPayload`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val name: String,
        private val format: ContentFormat,
        private val contentChecksum: String,
        private val generator: Agent,
        private val creator: Agent,
        private val wasAttributedTo: OneOrMoreAgents,
    ) {
        private var contentByteSize: Long? = null
        private var entityTypes: kotlin.collections.List<String>? = null
        private var storageUri: String? = null
        private var language: String? = null
        private var isDraft: Boolean? = null
        private var jobId: JobId? = null
        private var generatedFrom: ResourceCreatedPayloadGeneratedFrom? = null
        private var generationPrompt: String? = null
        private var originatedFrom: ResourceOrigin? = null
        private var madeAs: MadeAs? = null

        public fun contentByteSize(contentByteSize: Long?): Builder = apply { this.contentByteSize = contentByteSize }
        public fun entityTypes(entityTypes: kotlin.collections.List<String>?): Builder = apply { this.entityTypes = entityTypes }
        public fun storageUri(storageUri: String?): Builder = apply { this.storageUri = storageUri }
        public fun language(language: String?): Builder = apply { this.language = language }
        public fun isDraft(isDraft: Boolean?): Builder = apply { this.isDraft = isDraft }

        @JvmExposeBoxed
        public fun jobId(jobId: JobId?): Builder = apply { this.jobId = jobId }

        public fun generatedFrom(generatedFrom: ResourceCreatedPayloadGeneratedFrom?): Builder = apply { this.generatedFrom = generatedFrom }
        public fun generationPrompt(generationPrompt: String?): Builder = apply { this.generationPrompt = generationPrompt }
        public fun originatedFrom(originatedFrom: ResourceOrigin?): Builder = apply { this.originatedFrom = originatedFrom }
        public fun madeAs(madeAs: MadeAs?): Builder = apply { this.madeAs = madeAs }

        public fun build(): ResourceCreatedPayload = ResourceCreatedPayload(name = name, format = format, contentChecksum = contentChecksum, contentByteSize = contentByteSize, entityTypes = entityTypes, storageUri = storageUri, language = language, isDraft = isDraft, jobId = jobId, generatedFrom = generatedFrom, generationPrompt = generationPrompt, originatedFrom = originatedFrom, madeAs = madeAs, generator = generator, creator = creator, wasAttributedTo = wasAttributedTo)
    }

    public companion object {
        /** A builder of a `ResourceCreatedPayload` that states these, and what its setters add. */
        @JvmStatic
        @JvmExposeBoxed
        public fun builder(name: String, format: ContentFormat, contentChecksum: String, generator: Agent, creator: Agent, wasAttributedTo: OneOrMoreAgents): Builder = Builder(name, format, contentChecksum, generator, creator, wasAttributedTo)
    }
}
