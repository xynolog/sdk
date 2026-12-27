// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)
@file:OptIn(kotlin.ExperimentalStdlibApi::class)

package xynolog.types

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import xynolog.Generated
import xynolog.identifiers.JobId
import xynolog.identifiers.UserId

/** Have the queue hold a job that a rule asks for. Only a service may send it. The job is not the sender's: `requester` is whom it is for, and `rule` says that they did not ask for it. The sender gives the job its id, so an ask that is sent twice is one job: where the queue has a job of that id, however it stands, nothing is changed. */
@Generated
@Serializable
public data class JobAskCommand(
    /** The emitter's verified DID, injected by the gateway. Clients do not set this. */
    @SerialName("_userId")
    @get:JvmExposeBoxed
    public val userId: UserId? = null,
    /** The emitter's roles, injected by the gateway when it has any. Clients do not set this. */
    @SerialName("_roles")
    public val roles: kotlin.collections.List<String>? = null,
    /** The id the job is to have, which its sender derives from what is asked for (definitions/tables/steward/id_cases.ml). */
    @get:JvmExposeBoxed
    public val jobId: JobId,
    /** The DID of whoever the job is for: the principal whose `job:create` created it, or, where a `rule` asked for it, whom that rule says it is for. */
    @get:JvmExposeBoxed
    public val requester: UserId,
    /** The rule that asks for the job. */
    public val rule: JobRule,
    /** What is asked for, as the `job:create` for it would say it. What it says of an emitter is not read. */
    public val job: JobCreateCommand,
) {
    /** How Java makes a `JobAskCommand`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val jobId: JobId,
        private val requester: UserId,
        private val rule: JobRule,
        private val job: JobCreateCommand,
    ) {
        private var userId: UserId? = null
        private var roles: kotlin.collections.List<String>? = null

        @JvmExposeBoxed
        public fun userId(userId: UserId?): Builder = apply { this.userId = userId }

        public fun roles(roles: kotlin.collections.List<String>?): Builder = apply { this.roles = roles }

        public fun build(): JobAskCommand = JobAskCommand(userId = userId, roles = roles, jobId = jobId, requester = requester, rule = rule, job = job)
    }

    public companion object {
        /** A builder of a `JobAskCommand` that states these, and what its setters add. */
        @JvmStatic
        @JvmExposeBoxed
        public fun builder(jobId: JobId, requester: UserId, rule: JobRule, job: JobCreateCommand): Builder = Builder(jobId, requester, rule, job)
    }
}
