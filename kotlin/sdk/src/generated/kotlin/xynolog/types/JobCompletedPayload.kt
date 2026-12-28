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

/** Payload for job:completed: its holder said that the job is done. */
@Generated
@Serializable
@JsonIgnoreUnknownKeys
public data class JobCompletedPayload(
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
    /** The DID of whoever did the job. */
    @get:JvmExposeBoxed
    public val holder: UserId,
    /** What was made for the job by then. The Archivist fills it in from the record, whatever the command said. Absent when a job that makes a resource or a text made none. */
    public val made: JobMade? = null,
    /** The holder's own account of the work, when they gave one. */
    public val result: JobResult? = null,
) {
    /** How Java makes a `JobCompletedPayload`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val jobId: JobId,
        private val jobType: JobType,
        private val attempt: JobAttempt,
        private val holder: UserId,
    ) {
        private var yields: JobYield? = null
        private var annotationId: AnnotationId? = null
        private var instrument: kotlin.collections.List<Instrument>? = null
        private var made: JobMade? = null
        private var result: JobResult? = null

        public fun yields(yields: JobYield?): Builder = apply { this.yields = yields }

        @JvmExposeBoxed
        public fun annotationId(annotationId: AnnotationId?): Builder = apply { this.annotationId = annotationId }

        public fun instrument(instrument: kotlin.collections.List<Instrument>?): Builder = apply { this.instrument = instrument }
        public fun made(made: JobMade?): Builder = apply { this.made = made }
        public fun result(result: JobResult?): Builder = apply { this.result = result }

        public fun build(): JobCompletedPayload = JobCompletedPayload(jobId = jobId, jobType = jobType, yields = yields, annotationId = annotationId, instrument = instrument, attempt = attempt, holder = holder, made = made, result = result)
    }

    public companion object {
        /** A builder of a `JobCompletedPayload` that states these, and what its setters add. */
        @JvmStatic
        @JvmExposeBoxed
        public fun builder(jobId: JobId, jobType: JobType, attempt: JobAttempt, holder: UserId): Builder = Builder(jobId, jobType, attempt, holder)
    }
}
