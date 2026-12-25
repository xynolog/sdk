// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)
@file:OptIn(kotlinx.serialization.ExperimentalSerializationApi::class, kotlin.ExperimentalStdlibApi::class)

package xynolog.types

import kotlinx.serialization.Serializable
import kotlinx.serialization.json.JsonIgnoreUnknownKeys
import xynolog.Generated
import xynolog.identifiers.ResourceId

/** Raw annotation creation intent — bus handler assembles the W3C annotation */
@Generated
@Serializable
@JsonIgnoreUnknownKeys
public data class MarkCreateRequest(
    @get:JvmExposeBoxed
    public val resourceId: ResourceId,
    public val request: CreateAnnotationRequest,
    /** What the emitter does this with, each thing by its name, when they say: a model, an application, a pen. The knowledge base records it on each event this command appends, beside the emitter's DID, as their own word. Unlike `_userId`, which the gateway sets, nothing checks it. */
    public val instrument: kotlin.collections.List<Instrument>? = null,
) {
    /** How Java makes a `MarkCreateRequest`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val resourceId: ResourceId,
        private val request: CreateAnnotationRequest,
    ) {
        private var instrument: kotlin.collections.List<Instrument>? = null

        public fun instrument(instrument: kotlin.collections.List<Instrument>?): Builder = apply { this.instrument = instrument }

        public fun build(): MarkCreateRequest = MarkCreateRequest(resourceId = resourceId, request = request, instrument = instrument)
    }

    public companion object {
        /** A builder of a `MarkCreateRequest` that states these, and what its setters add. */
        @JvmStatic
        @JvmExposeBoxed
        public fun builder(resourceId: ResourceId, request: CreateAnnotationRequest): Builder = Builder(resourceId, request)
    }
}
