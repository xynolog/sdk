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

/** Payload for job:assigned: somebody took the job, by its id or by a claim, and holds it from here until an event says that this attempt is over. A write that cites the job is taken from its holder alone, and is attributed to its requester, by this event. */
@Generated
@Serializable
@JsonIgnoreUnknownKeys
public data class JobAssignedPayload(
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
    /** The attempt that begins here. */
    @get:JvmExposeBoxed
    public val attempt: JobAttempt,
    /** The DID of whoever took the job. */
    @get:JvmExposeBoxed
    public val holder: UserId,
    /** The DID of whoever the job is for: the principal whose `job:create` created it, or, where a `rule` asked for it, whom that rule says it is for. */
    @get:JvmExposeBoxed
    public val requester: UserId,
    /** The rule that asked for the job. Absent where somebody asked for it. */
    public val rule: JobRule? = null,
    /** The DID of the one principal the job was asked of by name. Absent, anybody could take it. */
    @get:JvmExposeBoxed
    public val askedOf: UserId? = null,
) {
    /** How Java makes a `JobAssignedPayload`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val jobId: JobId,
        private val jobType: JobType,
        private val attempt: JobAttempt,
        private val holder: UserId,
        private val requester: UserId,
    ) {
        private var yields: JobYield? = null
        private var annotationId: AnnotationId? = null
        private var instrument: kotlin.collections.List<Instrument>? = null
        private var rule: JobRule? = null
        private var askedOf: UserId? = null

        public fun yields(yields: JobYield?): Builder = apply { this.yields = yields }

        @JvmExposeBoxed
        public fun annotationId(annotationId: AnnotationId?): Builder = apply { this.annotationId = annotationId }

        public fun instrument(instrument: kotlin.collections.List<Instrument>?): Builder = apply { this.instrument = instrument }
        public fun rule(rule: JobRule?): Builder = apply { this.rule = rule }

        @JvmExposeBoxed
        public fun askedOf(askedOf: UserId?): Builder = apply { this.askedOf = askedOf }

        public fun build(): JobAssignedPayload = JobAssignedPayload(jobId = jobId, jobType = jobType, yields = yields, annotationId = annotationId, instrument = instrument, attempt = attempt, holder = holder, requester = requester, rule = rule, askedOf = askedOf)
    }

    public companion object {
        /** A builder of a `JobAssignedPayload` that states these, and what its setters add. */
        @JvmStatic
        @JvmExposeBoxed
        public fun builder(jobId: JobId, jobType: JobType, attempt: JobAttempt, holder: UserId, requester: UserId): Builder = Builder(jobId, jobType, attempt, holder, requester)
    }
}
