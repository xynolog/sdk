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

/** Payload for job:cancelled: the job stopped, because somebody asked. Its holder let go of it after that, or nobody held it and it ended at once, without `attempt` and `holder`. */
@Generated
@Serializable
@JsonIgnoreUnknownKeys
public data class JobCancelledPayload(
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
    /** The attempt that is over, if one was open. */
    @get:JvmExposeBoxed
    public val attempt: JobAttempt? = null,
    /** The DID of whoever let go of the job. */
    @get:JvmExposeBoxed
    public val holder: UserId? = null,
    /** The DID of whoever the job is for: the principal whose `job:create` created it, or, where a `rule` asked for it, whom that rule says it is for. */
    @get:JvmExposeBoxed
    public val requester: UserId,
    /** The rule that asked for the job. Absent where somebody asked for it. */
    public val rule: JobRule? = null,
    /** The DID of the one principal the job was asked of by name. Absent, anybody could take it. */
    @get:JvmExposeBoxed
    public val askedOf: UserId? = null,
    /** The DID of whoever asked for the stop. */
    @get:JvmExposeBoxed
    public val cancelRequestedBy: UserId,
    /** What was made for the job by then. The Archivist fills it in from the record, whatever the command said. Absent when a job that makes a resource or a text made none. */
    public val made: JobMade? = null,
) {
    /** How Java makes a `JobCancelledPayload`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val jobId: JobId,
        private val jobType: JobType,
        private val requester: UserId,
        private val cancelRequestedBy: UserId,
    ) {
        private var yields: JobYield? = null
        private var annotationId: AnnotationId? = null
        private var instrument: kotlin.collections.List<Instrument>? = null
        private var attempt: JobAttempt? = null
        private var holder: UserId? = null
        private var rule: JobRule? = null
        private var askedOf: UserId? = null
        private var made: JobMade? = null

        public fun yields(yields: JobYield?): Builder = apply { this.yields = yields }

        @JvmExposeBoxed
        public fun annotationId(annotationId: AnnotationId?): Builder = apply { this.annotationId = annotationId }

        public fun instrument(instrument: kotlin.collections.List<Instrument>?): Builder = apply { this.instrument = instrument }

        @JvmExposeBoxed
        public fun attempt(attempt: JobAttempt?): Builder = apply { this.attempt = attempt }

        @JvmExposeBoxed
        public fun holder(holder: UserId?): Builder = apply { this.holder = holder }

        public fun rule(rule: JobRule?): Builder = apply { this.rule = rule }

        @JvmExposeBoxed
        public fun askedOf(askedOf: UserId?): Builder = apply { this.askedOf = askedOf }

        public fun made(made: JobMade?): Builder = apply { this.made = made }

        public fun build(): JobCancelledPayload = JobCancelledPayload(jobId = jobId, jobType = jobType, yields = yields, annotationId = annotationId, instrument = instrument, attempt = attempt, holder = holder, requester = requester, rule = rule, askedOf = askedOf, cancelRequestedBy = cancelRequestedBy, made = made)
    }

    public companion object {
        /** A builder of a `JobCancelledPayload` that states these, and what its setters add. */
        @JvmStatic
        @JvmExposeBoxed
        public fun builder(jobId: JobId, jobType: JobType, requester: UserId, cancelRequestedBy: UserId): Builder = Builder(jobId, jobType, requester, cancelRequestedBy)
    }
}
