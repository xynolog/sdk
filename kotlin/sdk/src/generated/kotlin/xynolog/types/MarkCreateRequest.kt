// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)
@file:OptIn(kotlinx.serialization.ExperimentalSerializationApi::class, kotlin.ExperimentalStdlibApi::class)

package xynolog.types

import kotlinx.serialization.Serializable
import kotlinx.serialization.json.JsonIgnoreUnknownKeys
import xynolog.Generated
import xynolog.identifiers.JobId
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
    /** The job this annotation is written for. The knowledge base takes it from the job's holder alone, and records whoever the job is for as who asked for it. Absent when the sender writes on their own account. */
    @get:JvmExposeBoxed
    public val jobId: JobId? = null,
    /** The attempt of that job in which this is written, which its sender holds. With `jobId`, and never without. */
    @get:JvmExposeBoxed
    public val attempt: JobAttempt? = null,
) {
    /** How Java makes a `MarkCreateRequest`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val resourceId: ResourceId,
        private val request: CreateAnnotationRequest,
    ) {
        private var instrument: kotlin.collections.List<Instrument>? = null
        private var jobId: JobId? = null
        private var attempt: JobAttempt? = null

        public fun instrument(instrument: kotlin.collections.List<Instrument>?): Builder = apply { this.instrument = instrument }

        @JvmExposeBoxed
        public fun jobId(jobId: JobId?): Builder = apply { this.jobId = jobId }

        @JvmExposeBoxed
        public fun attempt(attempt: JobAttempt?): Builder = apply { this.attempt = attempt }

        public fun build(): MarkCreateRequest = MarkCreateRequest(resourceId = resourceId, request = request, instrument = instrument, jobId = jobId, attempt = attempt)
    }

    public companion object {
        /** A builder of a `MarkCreateRequest` that states these, and what its setters add. */
        @JvmStatic
        @JvmExposeBoxed
        public fun builder(resourceId: ResourceId, request: CreateAnnotationRequest): Builder = Builder(resourceId, request)
    }
}
