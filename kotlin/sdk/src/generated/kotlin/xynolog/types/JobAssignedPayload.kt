// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)
@file:OptIn(kotlinx.serialization.ExperimentalSerializationApi::class, kotlin.ExperimentalStdlibApi::class)

package xynolog.types

import kotlinx.serialization.Serializable
import kotlinx.serialization.json.JsonIgnoreUnknownKeys
import xynolog.Generated
import xynolog.identifiers.JobId
import xynolog.identifiers.ResourceId
import xynolog.identifiers.UserId

/** Payload for job:assigned — the dispatcher's own record that it accepted a claim. Emitted by the dispatcher under its service identity after a successful job:claim (the correlated job:claimed reply is unchanged). This is the one fact only the dispatcher can vouch for: which holder took which job, and whom it is for. The Stower persists it beside job:started so that a write citing `jobId` can be checked against the holder and its `creator` derived from the requester with no read outside the event log. */
@Generated
@Serializable
@JsonIgnoreUnknownKeys
public data class JobAssignedPayload(
    @get:JvmExposeBoxed
    public val jobId: JobId,
    public val jobType: JobType,
    /** What the job yields. On a `yield` job, and on no other. */
    public val yields: JobYield? = null,
    /** The job's resource — for a generation, the source it generates from. Job events are scoped here. */
    @get:JvmExposeBoxed
    public val resourceId: ResourceId,
    /** DID of the emitter whose claim the dispatcher accepted. The bus stamped it on the job:claim as `_userId`; the dispatcher restates it here under its own identity. */
    @get:JvmExposeBoxed
    public val holder: UserId,
    /** The DID of whoever the job is for: the principal whose `job:create` created it, or, where a `rule` asked for it, whom that rule says it is for. */
    @get:JvmExposeBoxed
    public val requester: UserId,
    /** The rule that asked for the job. Absent where somebody asked for it. */
    public val rule: JobRule? = null,
) {
    /** How Java makes a `JobAssignedPayload`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val jobId: JobId,
        private val jobType: JobType,
        private val resourceId: ResourceId,
        private val holder: UserId,
        private val requester: UserId,
    ) {
        private var yields: JobYield? = null
        private var rule: JobRule? = null

        public fun yields(yields: JobYield?): Builder = apply { this.yields = yields }
        public fun rule(rule: JobRule?): Builder = apply { this.rule = rule }

        public fun build(): JobAssignedPayload = JobAssignedPayload(jobId = jobId, jobType = jobType, yields = yields, resourceId = resourceId, holder = holder, requester = requester, rule = rule)
    }

    public companion object {
        /** A builder of a `JobAssignedPayload` that states these, and what its setters add. */
        @JvmStatic
        @JvmExposeBoxed
        public fun builder(jobId: JobId, jobType: JobType, resourceId: ResourceId, holder: UserId, requester: UserId): Builder = Builder(jobId, jobType, resourceId, holder, requester)
    }
}
