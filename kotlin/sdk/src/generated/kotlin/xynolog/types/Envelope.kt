// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)
@file:OptIn(kotlin.ExperimentalStdlibApi::class)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated
import xynolog.identifiers.ResourceId

/** What a frame carries beside its channel and its payload, as an emitter gives it: BusFrame's correlation id, and the scope it is published on, each absent when the frame carries none. */
@Generated
@Serializable
public data class Envelope(
    /** The request this frame answers. Present on correlated replies; absent otherwise. */
    public val correlationId: String? = null,
    /** The resource scope to publish the frame on; absent to publish on none. */
    @get:JvmExposeBoxed
    public val scope: ResourceId? = null,
) {
    /** How Java makes a `Envelope`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor() {
        private var correlationId: String? = null
        private var scope: ResourceId? = null

        public fun correlationId(correlationId: String?): Builder = apply { this.correlationId = correlationId }

        @JvmExposeBoxed
        public fun scope(scope: ResourceId?): Builder = apply { this.scope = scope }

        public fun build(): Envelope = Envelope(correlationId = correlationId, scope = scope)
    }

    public companion object {
        /** A builder of a `Envelope` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(): Builder = Builder()
    }
}
