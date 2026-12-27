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

/** The dispatcher's word that the dead-worker sweep concluded a running job whose worker had gone silent, as a `job:fail` would have: it is retried when its budget allows, and failed otherwise. */
@Generated
@Serializable
@JsonIgnoreUnknownKeys
public data class FailedJobConclusion(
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
    public val outcome: FailedJobConclusionOutcome = FailedJobConclusionOutcome.Failed,
    /** The DID of whoever the job is for: the principal whose `job:create` created it, or, where a `rule` asked for it, whom that rule says it is for. */
    @get:JvmExposeBoxed
    public val requester: UserId,
    /** Which attempt the sweep concluded, 1-based: the job's `retryCount` before it, and one. */
    public val attempt: Long,
    /** The sweep's error, the `presumed-dead` of definitions/tables/dispatcher/messages.ml. */
    public val error: String,
    public val failureClass: FailureClass,
    /** Whether the job was put back to `pending` to be tried again, by the predicate a `job:fail` is judged by. */
    public val willRetry: Boolean,
) : JobConclusion {
    /** How Java makes a `FailedJobConclusion`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val jobId: JobId,
        private val jobType: JobType,
        private val resourceId: ResourceId,
        private val requester: UserId,
        private val attempt: Long,
        private val error: String,
        private val failureClass: FailureClass,
        private val willRetry: Boolean,
    ) {
        private var userId: UserId? = null

        @JvmExposeBoxed
        public fun userId(userId: UserId?): Builder = apply { this.userId = userId }

        public fun build(): FailedJobConclusion = FailedJobConclusion(userId = userId, jobId = jobId, jobType = jobType, resourceId = resourceId, requester = requester, attempt = attempt, error = error, failureClass = failureClass, willRetry = willRetry)
    }

    public companion object {
        /** A builder of a `FailedJobConclusion` that states these, and what its setters add. */
        @JvmStatic
        @JvmExposeBoxed
        public fun builder(jobId: JobId, jobType: JobType, resourceId: ResourceId, requester: UserId, attempt: Long, error: String, failureClass: FailureClass, willRetry: Boolean): Builder = Builder(jobId, jobType, resourceId, requester, attempt, error, failureClass, willRetry)
    }
}
