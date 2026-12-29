// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)
@file:OptIn(kotlin.ExperimentalStdlibApi::class)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated
import xynolog.identifiers.JobId
import xynolog.identifiers.ResourceId

/** A job a worker driver's worker holds, as its claimed line reports it (conformance/worker/README.md, "The worker driver"): every member of its HeldJobRecord, as the worker read the record, and the held job's `description`. */
@Generated
@Serializable
public data class ConformanceHeldJob(
    @get:JvmExposeBoxed
    public val jobId: JobId,
    public val jobType: JobType,
    @get:JvmExposeBoxed
    public val resourceId: ResourceId,
    public val params: JobParams,
    /** The attempt in which the worker holds it. Everything it says or writes for the job names it. */
    @get:JvmExposeBoxed
    public val attempt: JobAttempt,
    /** The units a worker has finished, merged across checkpoints and failures as a set. */
    public val completedUnits: kotlin.collections.List<String>,
    /** The furthest each unit begun got, keyed by unit, with what it had counted there. A finished unit keeps its cursor: where it ended, and its final counts. */
    public val unitCursors: kotlin.collections.Map<String, UnitCursor>,
    public val retryCount: Long,
    /** How many transient failures the queue retries, which definitions/tables/jobs/budgets.ml states for each kind of job. */
    public val maxRetries: Long,
    /** The params the worker hands out, as its verb's: a `mark` job's MarkJobParams, a `yield` job's YieldJobParams, without what the dispatcher adds (contract/WORKER-CONTRACT.md R3). */
    public val description: ConformanceHeldJobDescription,
) {
    /** How Java makes a `ConformanceHeldJob`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val jobId: JobId,
        private val jobType: JobType,
        private val resourceId: ResourceId,
        private val params: JobParams,
        private val attempt: JobAttempt,
        private val completedUnits: kotlin.collections.List<String>,
        private val unitCursors: kotlin.collections.Map<String, UnitCursor>,
        private val retryCount: Long,
        private val maxRetries: Long,
        private val description: ConformanceHeldJobDescription,
    ) {
        public fun build(): ConformanceHeldJob = ConformanceHeldJob(jobId = jobId, jobType = jobType, resourceId = resourceId, params = params, attempt = attempt, completedUnits = completedUnits, unitCursors = unitCursors, retryCount = retryCount, maxRetries = maxRetries, description = description)
    }

    public companion object {
        /** A builder of a `ConformanceHeldJob` that states these, and what its setters add. */
        @JvmStatic
        @JvmExposeBoxed
        public fun builder(jobId: JobId, jobType: JobType, resourceId: ResourceId, params: JobParams, attempt: JobAttempt, completedUnits: kotlin.collections.List<String>, unitCursors: kotlin.collections.Map<String, UnitCursor>, retryCount: Long, maxRetries: Long, description: ConformanceHeldJobDescription): Builder = Builder(jobId, jobType, resourceId, params, attempt, completedUnits, unitCursors, retryCount, maxRetries, description)
    }
}
