// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)
@file:OptIn(kotlinx.serialization.ExperimentalSerializationApi::class, kotlin.ExperimentalStdlibApi::class)

package xynolog.types

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import kotlinx.serialization.json.JsonIgnoreUnknownKeys
import xynolog.Generated
import xynolog.identifiers.JobId
import xynolog.identifiers.UserId

/** Bus command to create a yielded resource in the knowledge base. Who made it and who asked for it are never sent: the knowledge base derives `generator`, `creator` and `wasAttributedTo` from the verified emitter and the cited job. */
@Generated
@Serializable
@JsonIgnoreUnknownKeys
public data class YieldCreateCommand(
    /** Authenticated user's DID, injected by the /bus/emit gateway. Clients do not set this. */
    @SerialName("_userId")
    @get:JvmExposeBoxed
    public val userId: UserId? = null,
    /** The emitter's capabilities (the token's `roles`), injected by the /bus/emit gateway. Clients do not set this. An emitter carrying the worker role must cite the job this resource fulfils in `jobId`; the Stower refuses the create otherwise. */
    @SerialName("_roles")
    public val roles: kotlin.collections.List<String>? = null,
    /** What the emitter does this with, each thing by its name, when they say: a model, an application, a pen. The knowledge base records it on each event this command appends, beside the emitter's DID, as their own word. Unlike `_userId`, which the gateway sets, nothing checks it. */
    public val instrument: kotlin.collections.List<Instrument>? = null,
    /** The job this resource fulfils. Required when the emitter carries the worker role; absent for self-initiated work (a person, or an agent acting on its own). The knowledge base derives who requested this resource from the cited job's own events — the emitter never says who the work was for. */
    @get:JvmExposeBoxed
    public val jobId: JobId? = null,
    public val name: String,
    /** The caller's instruction for WHERE the bytes are — not a copy of the stored fact. The stored location lives on the resource's display (`Representation.storageUri`), which is its single home; this field is the message that puts it there. It names a file that is there already and that no resource holds, by whatever name of the place, though the file be gone. Working-tree URI, only file:// is supported (e.g. file://docs/overview.md). */
    public val storageUri: String,
    public val contentChecksum: String,
    public val byteSize: Long,
    @get:JvmExposeBoxed
    public val format: ContentFormat,
    public val language: String? = null,
    public val entityTypes: kotlin.collections.List<String>? = null,
    public val isDraft: Boolean? = null,
    public val generatedFrom: YieldCreateCommandGeneratedFrom? = null,
    public val generationPrompt: String? = null,
    /** The address the content came from and how it was learned. Absent when the emitter knows none. */
    public val originatedFrom: ResourceOrigin? = null,
) {
    /** How Java makes a `YieldCreateCommand`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val name: String,
        private val storageUri: String,
        private val contentChecksum: String,
        private val byteSize: Long,
        private val format: ContentFormat,
    ) {
        private var userId: UserId? = null
        private var roles: kotlin.collections.List<String>? = null
        private var instrument: kotlin.collections.List<Instrument>? = null
        private var jobId: JobId? = null
        private var language: String? = null
        private var entityTypes: kotlin.collections.List<String>? = null
        private var isDraft: Boolean? = null
        private var generatedFrom: YieldCreateCommandGeneratedFrom? = null
        private var generationPrompt: String? = null
        private var originatedFrom: ResourceOrigin? = null

        @JvmExposeBoxed
        public fun userId(userId: UserId?): Builder = apply { this.userId = userId }

        public fun roles(roles: kotlin.collections.List<String>?): Builder = apply { this.roles = roles }
        public fun instrument(instrument: kotlin.collections.List<Instrument>?): Builder = apply { this.instrument = instrument }

        @JvmExposeBoxed
        public fun jobId(jobId: JobId?): Builder = apply { this.jobId = jobId }

        public fun language(language: String?): Builder = apply { this.language = language }
        public fun entityTypes(entityTypes: kotlin.collections.List<String>?): Builder = apply { this.entityTypes = entityTypes }
        public fun isDraft(isDraft: Boolean?): Builder = apply { this.isDraft = isDraft }
        public fun generatedFrom(generatedFrom: YieldCreateCommandGeneratedFrom?): Builder = apply { this.generatedFrom = generatedFrom }
        public fun generationPrompt(generationPrompt: String?): Builder = apply { this.generationPrompt = generationPrompt }
        public fun originatedFrom(originatedFrom: ResourceOrigin?): Builder = apply { this.originatedFrom = originatedFrom }

        public fun build(): YieldCreateCommand = YieldCreateCommand(userId = userId, roles = roles, instrument = instrument, jobId = jobId, name = name, storageUri = storageUri, contentChecksum = contentChecksum, byteSize = byteSize, format = format, language = language, entityTypes = entityTypes, isDraft = isDraft, generatedFrom = generatedFrom, generationPrompt = generationPrompt, originatedFrom = originatedFrom)
    }

    public companion object {
        /** A builder of a `YieldCreateCommand` that states these, and what its setters add. */
        @JvmStatic
        @JvmExposeBoxed
        public fun builder(name: String, storageUri: String, contentChecksum: String, byteSize: Long, format: ContentFormat): Builder = Builder(name, storageUri, contentChecksum, byteSize, format)
    }
}
