// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)
@file:OptIn(kotlinx.serialization.ExperimentalSerializationApi::class, kotlin.ExperimentalStdlibApi::class)

package xynolog.types

import kotlinx.serialization.Serializable
import kotlinx.serialization.json.JsonIgnoreUnknownKeys
import xynolog.Generated
import xynolog.identifiers.AnnotationId
import xynolog.identifiers.JobId
import xynolog.identifiers.UserId

/** Payload for job:released: its holder gave the job back. It waits again, and no retry is spent. */
@Generated
@Serializable
@JsonIgnoreUnknownKeys
public data class JobReleasedPayload(
    @get:JvmExposeBoxed
    public val jobId: JobId,
    public val jobType: JobType,
    /** What the job yields. On a `yield` job, and on no other. */
    public val yields: JobYield? = null,
    /** The annotation the job is about: that of a `yield` job whose context is focused on one. Absent for any other. */
    @get:JvmExposeBoxed
    public val annotationId: AnnotationId? = null,
    /** What whoever sent the request this event records did that with, each thing by its name: their own word, which nothing checks. It stands here because the event's own `userId` is the dispatcher's. Absent when they said nothing. */
    public val instrument: kotlin.collections.List<Instrument>? = null,
    /** The attempt that is over. */
    @get:JvmExposeBoxed
    public val attempt: JobAttempt,
    /** The DID of whoever gave the job back. */
    @get:JvmExposeBoxed
    public val holder: UserId,
) {
    /** How Java makes a `JobReleasedPayload`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val jobId: JobId,
        private val jobType: JobType,
        private val attempt: JobAttempt,
        private val holder: UserId,
    ) {
        private var yields: JobYield? = null
        private var annotationId: AnnotationId? = null
        private var instrument: kotlin.collections.List<Instrument>? = null

        public fun yields(yields: JobYield?): Builder = apply { this.yields = yields }

        @JvmExposeBoxed
        public fun annotationId(annotationId: AnnotationId?): Builder = apply { this.annotationId = annotationId }

        public fun instrument(instrument: kotlin.collections.List<Instrument>?): Builder = apply { this.instrument = instrument }

        public fun build(): JobReleasedPayload = JobReleasedPayload(jobId = jobId, jobType = jobType, yields = yields, annotationId = annotationId, instrument = instrument, attempt = attempt, holder = holder)
    }

    public companion object {
        /** A builder of a `JobReleasedPayload` that states these, and what its setters add. */
        @JvmStatic
        @JvmExposeBoxed
        public fun builder(jobId: JobId, jobType: JobType, attempt: JobAttempt, holder: UserId): Builder = Builder(jobId, jobType, attempt, holder)
    }
}
