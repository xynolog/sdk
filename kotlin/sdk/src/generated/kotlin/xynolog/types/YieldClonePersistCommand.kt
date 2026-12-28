// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)
@file:OptIn(kotlinx.serialization.ExperimentalSerializationApi::class, kotlin.ExperimentalStdlibApi::class)

package xynolog.types

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import kotlinx.serialization.json.JsonIgnoreUnknownKeys
import xynolog.Generated
import xynolog.identifiers.ResourceId
import xynolog.identifiers.UserId

/**
 * Command: take a clone's file, which is in the working tree already, into the record and append `yield:cloned`.
 *
 * The INNER half of the clone flow. `yield:clone-create` reaches the CloneTokenManager, which alone can validate the token and read the source's entity types; it then emits this so the Stower — the only appendEvent caller — writes the domain event.
 *
 * Distinct from `yield:create` because a clone is a distinct operation, not a creation with an extra field. It REQUIRES a parent, and that requirement is what a separate command expresses: an optional `parentResourceId` on the create command could not say that a clone without a parent is not a clone. `ResourceClonedPayload` requires it for the same reason.
 *
 * Generated resources are NOT clones: they carry provenance in `generatedFrom` and stay on `yield:create`.
 */
@Generated
@Serializable
@JsonIgnoreUnknownKeys
public data class YieldClonePersistCommand(
    /** Injected by the gateway from the authenticated principal; never supplied by a wire caller. */
    @SerialName("_userId")
    @get:JvmExposeBoxed
    public val userId: UserId? = null,
    /** What the emitter does this with, each thing by its name, when they say: a model, an application, a pen. The knowledge base records it on each event this command appends, beside the emitter's DID, as their own word. Unlike `_userId`, which the gateway sets, nothing checks it. */
    public val instrument: kotlin.collections.List<Instrument>? = null,
    /** What the copy is called. Not empty, and at most 1024 code points. */
    public val name: String,
    /** The caller's instruction for WHERE the bytes are: a file that is there already and that no resource holds, by whatever name of the place, though the file be gone. The stored location lives on the clone's display, the one home of a storage URI. */
    public val storageUri: String,
    public val contentChecksum: String,
    public val byteSize: Long,
    @get:JvmExposeBoxed
    public val format: ContentFormat,
    public val language: String? = null,
    /** Inherited from the source resource by the CloneTokenManager, which is the only party that knows the token is valid. */
    public val entityTypes: kotlin.collections.List<String>? = null,
    /** The resource this one is cloned FROM. Required: it is what makes this a clone rather than a creation. */
    @get:JvmExposeBoxed
    public val parentResourceId: ResourceId,
) {
    /** How Java makes a `YieldClonePersistCommand`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val name: String,
        private val storageUri: String,
        private val contentChecksum: String,
        private val byteSize: Long,
        private val format: ContentFormat,
        private val parentResourceId: ResourceId,
    ) {
        private var userId: UserId? = null
        private var instrument: kotlin.collections.List<Instrument>? = null
        private var language: String? = null
        private var entityTypes: kotlin.collections.List<String>? = null

        @JvmExposeBoxed
        public fun userId(userId: UserId?): Builder = apply { this.userId = userId }

        public fun instrument(instrument: kotlin.collections.List<Instrument>?): Builder = apply { this.instrument = instrument }
        public fun language(language: String?): Builder = apply { this.language = language }
        public fun entityTypes(entityTypes: kotlin.collections.List<String>?): Builder = apply { this.entityTypes = entityTypes }

        public fun build(): YieldClonePersistCommand = YieldClonePersistCommand(userId = userId, instrument = instrument, name = name, storageUri = storageUri, contentChecksum = contentChecksum, byteSize = byteSize, format = format, language = language, entityTypes = entityTypes, parentResourceId = parentResourceId)
    }

    public companion object {
        /** A builder of a `YieldClonePersistCommand` that states these, and what its setters add. */
        @JvmStatic
        @JvmExposeBoxed
        public fun builder(name: String, storageUri: String, contentChecksum: String, byteSize: Long, format: ContentFormat, parentResourceId: ResourceId): Builder = Builder(name, storageUri, contentChecksum, byteSize, format, parentResourceId)
    }
}
