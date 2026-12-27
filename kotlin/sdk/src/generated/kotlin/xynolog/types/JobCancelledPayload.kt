// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)
@file:OptIn(kotlinx.serialization.ExperimentalSerializationApi::class, kotlin.ExperimentalStdlibApi::class)

package xynolog.types

import kotlinx.serialization.Serializable
import kotlinx.serialization.json.JsonIgnoreUnknownKeys
import xynolog.Generated
import xynolog.identifiers.JobId
import xynolog.identifiers.UserId

/** Payload for the job:cancelled domain event: the dispatcher's `job:conclude` of a cancellation, recorded in the job's resource's stream. */
@Generated
@Serializable
@JsonIgnoreUnknownKeys
public data class JobCancelledPayload(
    @get:JvmExposeBoxed
    public val jobId: JobId,
    public val jobType: JobType,
    /** The DID of whoever the job is for: the principal whose `job:create` created it, or, where a `rule` asked for it, whom that rule says it is for. */
    @get:JvmExposeBoxed
    public val requester: UserId,
    /** The rule that asked for the job. Absent where somebody asked for it. */
    public val rule: JobRule? = null,
    /** The DID of the principal who asked for the cancellation. Absent when the `job:conclude` names nobody. */
    @get:JvmExposeBoxed
    public val cancelledBy: UserId? = null,
) {
    /** How Java makes a `JobCancelledPayload`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val jobId: JobId,
        private val jobType: JobType,
        private val requester: UserId,
    ) {
        private var rule: JobRule? = null
        private var cancelledBy: UserId? = null

        public fun rule(rule: JobRule?): Builder = apply { this.rule = rule }

        @JvmExposeBoxed
        public fun cancelledBy(cancelledBy: UserId?): Builder = apply { this.cancelledBy = cancelledBy }

        public fun build(): JobCancelledPayload = JobCancelledPayload(jobId = jobId, jobType = jobType, requester = requester, rule = rule, cancelledBy = cancelledBy)
    }

    public companion object {
        /** A builder of a `JobCancelledPayload` that states these, and what its setters add. */
        @JvmStatic
        @JvmExposeBoxed
        public fun builder(jobId: JobId, jobType: JobType, requester: UserId): Builder = Builder(jobId, jobType, requester)
    }
}
