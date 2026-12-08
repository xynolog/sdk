// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)
@file:OptIn(kotlin.ExperimentalStdlibApi::class)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated
import xynolog.identifiers.ResourceId
import xynolog.identifiers.UserId

/** A frame delivered on a channel, its payload a P, what the channel carries: with its envelope, who emitted it and the trace its reader's work continues, each absent where there is none. */
@Generated
@Serializable
public data class Delivered<P>(
    /** The frame's payload, as its channel's typed read gives it. */
    public val payload: P,
    /** The request this frame answers. Present on correlated replies; absent otherwise. */
    public val correlationId: String? = null,
    /** The resource scope it was published on; absent when it names none. */
    @get:JvmExposeBoxed
    public val scope: ResourceId? = null,
    /** Who emitted it: the user the gateway stamped on its payload (definitions/tables/bus/registry.ml `stamps`). */
    @get:JvmExposeBoxed
    public val userId: UserId? = null,
    /** The trace its reader's work continues: the trace it was sent under (definitions/tables/bus/registry.ml `trace`). A frame sent under no trace is received in a `bus.recv:{channel}` span with no parent (definitions/tables/sdk_telemetry/telemetry.ml), and its trace is that span's when the installed OpenTelemetry tracer records it; it is absent when no tracer is installed or the sampler drops the span, since a trace nothing recorded has nothing to join. A held job is the exception: it always states a trace (WORKER-CONTRACT T1). */
    public val trace: TraceCarrier? = null,
) {
    /** How Java makes a `Delivered`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder<P> internal constructor(
        private val payload: P,
    ) {
        private var correlationId: String? = null
        private var scope: ResourceId? = null
        private var userId: UserId? = null
        private var trace: TraceCarrier? = null

        public fun correlationId(correlationId: String?): Builder<P> = apply { this.correlationId = correlationId }

        @JvmExposeBoxed
        public fun scope(scope: ResourceId?): Builder<P> = apply { this.scope = scope }

        @JvmExposeBoxed
        public fun userId(userId: UserId?): Builder<P> = apply { this.userId = userId }

        public fun trace(trace: TraceCarrier?): Builder<P> = apply { this.trace = trace }

        public fun build(): Delivered<P> = Delivered(payload = payload, correlationId = correlationId, scope = scope, userId = userId, trace = trace)
    }

    public companion object {
        /** A builder of a `Delivered` that states these, and what its setters add. */
        @JvmStatic
        public fun <P> builder(payload: P): Builder<P> = Builder(payload)
    }
}
