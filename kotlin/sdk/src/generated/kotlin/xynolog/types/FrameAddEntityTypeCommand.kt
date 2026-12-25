// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)
@file:OptIn(kotlinx.serialization.ExperimentalSerializationApi::class, kotlin.ExperimentalStdlibApi::class)

package xynolog.types

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import kotlinx.serialization.json.JsonIgnoreUnknownKeys
import xynolog.Generated
import xynolog.identifiers.UserId

/** Bus command to add a new entity type to the KB's vocabulary. Carried on the `frame:add-entity-type` channel — Frame is the schema-layer flow that owns vocabulary writes. */
@Generated
@Serializable
@JsonIgnoreUnknownKeys
public data class FrameAddEntityTypeCommand(
    public val tag: String,
    /** Authenticated user's DID, injected by the /bus/emit gateway. Clients do not set this. */
    @SerialName("_userId")
    @get:JvmExposeBoxed
    public val userId: UserId? = null,
    /** What the emitter does this with, each thing by its name, when they say: a model, an application, a pen. The knowledge base records it on each event this command appends, beside the emitter's DID, as their own word. Unlike `_userId`, which the gateway sets, nothing checks it. */
    public val instrument: kotlin.collections.List<Instrument>? = null,
) {
    /** How Java makes a `FrameAddEntityTypeCommand`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val tag: String,
    ) {
        private var userId: UserId? = null
        private var instrument: kotlin.collections.List<Instrument>? = null

        @JvmExposeBoxed
        public fun userId(userId: UserId?): Builder = apply { this.userId = userId }

        public fun instrument(instrument: kotlin.collections.List<Instrument>?): Builder = apply { this.instrument = instrument }

        public fun build(): FrameAddEntityTypeCommand = FrameAddEntityTypeCommand(tag = tag, userId = userId, instrument = instrument)
    }

    public companion object {
        /** A builder of a `FrameAddEntityTypeCommand` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(tag: String): Builder = Builder(tag)
    }
}
