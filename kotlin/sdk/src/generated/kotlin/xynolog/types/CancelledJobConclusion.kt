// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)
@file:OptIn(kotlinx.serialization.ExperimentalSerializationApi::class, kotlin.ExperimentalStdlibApi::class)

package xynolog.types

import kotlinx.serialization.EncodeDefault
import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import kotlinx.serialization.json.JsonIgnoreUnknownKeys
import xynolog.Generated
import xynolog.identifiers.JobId
import xynolog.identifiers.ResourceId
import xynolog.identifiers.UserId

/** The dispatcher's word that it moved a job to `cancelled`: a pending one on a `job:cancel-requested` or a `job:cancel`, or a running one its worker stopped and confirmed with `job:cancel`. */
@Generated
@Serializable
@JsonIgnoreUnknownKeys
public data class CancelledJobConclusion(
    /** The dispatcher's service DID, injected by the /bus/emit gateway. Clients do not set this. */
    @SerialName("_userId")
    @get:JvmExposeBoxed
    public val userId: UserId? = null,
    @get:JvmExposeBoxed
    public val jobId: JobId,
    public val jobType: JobType,
    /** The resource the job is about. */
    @get:JvmExposeBoxed
    public val resourceId: ResourceId,
    @EncodeDefault
    public val outcome: CancelledJobConclusionOutcome = CancelledJobConclusionOutcome.Cancelled,
    /** The DID of whoever the job is for: the principal whose `job:create` created it, or, where a `rule` asked for it, whom that rule says it is for. */
    @get:JvmExposeBoxed
    public val requester: UserId,
    /** The rule that asked for the job. Absent where somebody asked for it. */
    public val rule: JobRule? = null,
    /** The cancelled record's `cancelledBy`: the DID of the principal who asked for the cancellation. Absent when the record has none. */
    @get:JvmExposeBoxed
    public val cancelledBy: UserId? = null,
) : JobConclusion {
    /** How Java makes a `CancelledJobConclusion`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val jobId: JobId,
        private val jobType: JobType,
        private val resourceId: ResourceId,
        private val requester: UserId,
    ) {
        private var userId: UserId? = null
        private var rule: JobRule? = null
        private var cancelledBy: UserId? = null

        @JvmExposeBoxed
        public fun userId(userId: UserId?): Builder = apply { this.userId = userId }

        public fun rule(rule: JobRule?): Builder = apply { this.rule = rule }

        @JvmExposeBoxed
        public fun cancelledBy(cancelledBy: UserId?): Builder = apply { this.cancelledBy = cancelledBy }

        public fun build(): CancelledJobConclusion = CancelledJobConclusion(userId = userId, jobId = jobId, jobType = jobType, resourceId = resourceId, requester = requester, rule = rule, cancelledBy = cancelledBy)
    }

    public companion object {
        /** A builder of a `CancelledJobConclusion` that states these, and what its setters add. */
        @JvmStatic
        @JvmExposeBoxed
        public fun builder(jobId: JobId, jobType: JobType, resourceId: ResourceId, requester: UserId): Builder = Builder(jobId, jobType, resourceId, requester)
    }
}
