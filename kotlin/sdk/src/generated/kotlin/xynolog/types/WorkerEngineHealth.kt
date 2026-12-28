// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

/** One engine at one knowledge base: which it is, the jobs it claims, and what its claims can say of themselves (WORKER-CONTRACT V1). */
@Generated
@Serializable
public data class WorkerEngineHealth(
    /** The provider and model. Absent for one that reads files for their text, which has none. */
    public val engine: Engine? = null,
    /** The jobs it takes, as it is listed with them where it claims. */
    public val jobs: kotlin.collections.List<JobFilter>,
    /** When it last heard of a job that waits, one it takes or not, or null. */
    public val lastQueuedEventAt: String?,
    /** When it was last given a job, or null. A claim answered with none pending is not one. */
    public val lastClaimAt: String?,
    /** When a job it held last settled, or null. */
    public val lastFinishedAt: String?,
    /** When it was last active, or null. */
    public val lastActivityAt: String?,
    public val activeJob: WorkerActiveJob?,
    /** How many jobs it has completed since the service started. */
    public val jobsCompleted: Long,
) {
    /** How Java makes a `WorkerEngineHealth`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val jobs: kotlin.collections.List<JobFilter>,
        private val lastQueuedEventAt: String?,
        private val lastClaimAt: String?,
        private val lastFinishedAt: String?,
        private val lastActivityAt: String?,
        private val activeJob: WorkerActiveJob?,
        private val jobsCompleted: Long,
    ) {
        private var engine: Engine? = null

        public fun engine(engine: Engine?): Builder = apply { this.engine = engine }

        public fun build(): WorkerEngineHealth = WorkerEngineHealth(engine = engine, jobs = jobs, lastQueuedEventAt = lastQueuedEventAt, lastClaimAt = lastClaimAt, lastFinishedAt = lastFinishedAt, lastActivityAt = lastActivityAt, activeJob = activeJob, jobsCompleted = jobsCompleted)
    }

    public companion object {
        /** A builder of a `WorkerEngineHealth` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(jobs: kotlin.collections.List<JobFilter>, lastQueuedEventAt: String?, lastClaimAt: String?, lastFinishedAt: String?, lastActivityAt: String?, activeJob: WorkerActiveJob?, jobsCompleted: Long): Builder = Builder(jobs, lastQueuedEventAt, lastClaimAt, lastFinishedAt, lastActivityAt, activeJob, jobsCompleted)
    }
}
