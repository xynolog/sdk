// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)
@file:OptIn(kotlinx.serialization.ExperimentalSerializationApi::class, kotlin.ExperimentalStdlibApi::class)

package xynolog.types

import kotlinx.serialization.Serializable
import kotlinx.serialization.json.JsonIgnoreUnknownKeys
import xynolog.Generated
import xynolog.identifiers.ResourceId

/** Payload for yield:cloned domain event */
@Generated
@Serializable
@JsonIgnoreUnknownKeys
public data class ResourceClonedPayload(
    public val name: String,
    @get:JvmExposeBoxed
    public val format: ContentFormat,
    public val contentChecksum: String,
    public val contentByteSize: Long? = null,
    /** Where the clone's bytes are, on the resource's display Representation — the same single home `yield:created` writes to. */
    public val storageUri: String? = null,
    @get:JvmExposeBoxed
    public val parentResourceId: ResourceId,
    public val entityTypes: kotlin.collections.List<String>? = null,
    public val language: String? = null,
    /** Who made the clone: its verified emitter, a person or software alike. Set by the knowledge base at write time, never sent by the emitter. */
    public val generator: Agent,
    /** Who asked for the clone. A clone fulfils no job, so this is its emitter, as `generator` is. Set by the knowledge base at write time, never sent by the emitter. */
    public val creator: Agent,
    /** PROV-O wasAttributedTo, derived at write time: the cloner alone. The value the resource view carries. */
    public val wasAttributedTo: OneOrMoreAgents,
) {
    /** How Java makes a `ResourceClonedPayload`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val name: String,
        private val format: ContentFormat,
        private val contentChecksum: String,
        private val parentResourceId: ResourceId,
        private val generator: Agent,
        private val creator: Agent,
        private val wasAttributedTo: OneOrMoreAgents,
    ) {
        private var contentByteSize: Long? = null
        private var storageUri: String? = null
        private var entityTypes: kotlin.collections.List<String>? = null
        private var language: String? = null

        public fun contentByteSize(contentByteSize: Long?): Builder = apply { this.contentByteSize = contentByteSize }
        public fun storageUri(storageUri: String?): Builder = apply { this.storageUri = storageUri }
        public fun entityTypes(entityTypes: kotlin.collections.List<String>?): Builder = apply { this.entityTypes = entityTypes }
        public fun language(language: String?): Builder = apply { this.language = language }

        public fun build(): ResourceClonedPayload = ResourceClonedPayload(name = name, format = format, contentChecksum = contentChecksum, contentByteSize = contentByteSize, storageUri = storageUri, parentResourceId = parentResourceId, entityTypes = entityTypes, language = language, generator = generator, creator = creator, wasAttributedTo = wasAttributedTo)
    }

    public companion object {
        /** A builder of a `ResourceClonedPayload` that states these, and what its setters add. */
        @JvmStatic
        @JvmExposeBoxed
        public fun builder(name: String, format: ContentFormat, contentChecksum: String, parentResourceId: ResourceId, generator: Agent, creator: Agent, wasAttributedTo: OneOrMoreAgents): Builder = Builder(name, format, contentChecksum, parentResourceId, generator, creator, wasAttributedTo)
    }
}
