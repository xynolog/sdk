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

/** Bus command to record new bytes of a resource's display. */
@Generated
@Serializable
@JsonIgnoreUnknownKeys
public data class YieldUpdateCommand(
    /** Authenticated user's DID, injected by the /bus/emit gateway. Clients do not set this. */
    @SerialName("_userId")
    @get:JvmExposeBoxed
    public val userId: UserId? = null,
    /** What the emitter does this with, each thing by its name, when they say: a model, an application, a pen. The knowledge base records it on each event this command appends, beside the emitter's DID, as their own word. Unlike `_userId`, which the gateway sets, nothing checks it. */
    public val instrument: kotlin.collections.List<Instrument>? = null,
    @get:JvmExposeBoxed
    public val resourceId: ResourceId,
    /** Where the new bytes are: the place of the resource's display, which an update leaves where it is. Any other is refused. Working-tree URI, only file:// is supported (e.g. file://docs/overview.md). */
    public val storageUri: String,
    public val contentChecksum: String,
    public val byteSize: Long,
) {
    /** How Java makes a `YieldUpdateCommand`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val resourceId: ResourceId,
        private val storageUri: String,
        private val contentChecksum: String,
        private val byteSize: Long,
    ) {
        private var userId: UserId? = null
        private var instrument: kotlin.collections.List<Instrument>? = null

        @JvmExposeBoxed
        public fun userId(userId: UserId?): Builder = apply { this.userId = userId }

        public fun instrument(instrument: kotlin.collections.List<Instrument>?): Builder = apply { this.instrument = instrument }

        public fun build(): YieldUpdateCommand = YieldUpdateCommand(userId = userId, instrument = instrument, resourceId = resourceId, storageUri = storageUri, contentChecksum = contentChecksum, byteSize = byteSize)
    }

    public companion object {
        /** A builder of a `YieldUpdateCommand` that states these, and what its setters add. */
        @JvmStatic
        @JvmExposeBoxed
        public fun builder(resourceId: ResourceId, storageUri: String, contentChecksum: String, byteSize: Long): Builder = Builder(resourceId, storageUri, contentChecksum, byteSize)
    }
}
