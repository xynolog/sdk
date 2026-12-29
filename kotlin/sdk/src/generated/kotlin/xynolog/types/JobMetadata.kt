// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)
@file:OptIn(kotlin.ExperimentalStdlibApi::class)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated
import xynolog.identifiers.JobId
import xynolog.identifiers.UserId

/** What the dispatcher records about a job beside its parameters. `completedUnits` and `unitCursors` appear once a worker has checkpointed. `retryCount` counts the times the queue has put the job back to pending after a failure it classes as transient. */
@Generated
@Serializable
public data class JobMetadata(
    /** The job's id: `job-` followed by 32 lowercase hex digits, which are derived from what is asked for: by definitions/tables/jobs/id_cases.ml where somebody asked for the job, and by definitions/tables/steward/id_cases.ml where a `rule` did. */
    @get:JvmExposeBoxed
    public val id: JobId,
    public val type: JobType,
    /** The DID of whoever the job is for: the principal whose `job:create` created it, or, where a `rule` asked for it, whom that rule says it is for. */
    @get:JvmExposeBoxed
    public val userId: UserId,
    /** The rule that asked for the job. Absent where somebody asked for it. */
    public val rule: JobRule? = null,
    /** The DID of the one principal who may take the job: it was asked of them by name. Absent: anybody may. */
    @get:JvmExposeBoxed
    public val askedOf: UserId? = null,
    /** When the job was created, as an ISO 8601 timestamp. */
    public val created: String,
    /** How many times the job has been written: 1 when it is created, and one more at every write after. Of two copies of a job, the one with the higher revision is the later, whichever arrived last. */
    public val revision: Long,
    public val retryCount: Long,
    /** How many transient failures the queue retries, which definitions/tables/jobs/budgets.ml states for each kind of job. */
    public val maxRetries: Long,
    /** The units a worker has finished, merged across checkpoints and failures as a set. */
    public val completedUnits: kotlin.collections.List<String>? = null,
    /** The furthest each unit begun got, keyed by unit, with what it had counted there. A finished unit keeps its cursor: where it ended, and its final counts. */
    public val unitCursors: kotlin.collections.Map<String, UnitCursor>? = null,
) {
    /** How Java makes a `JobMetadata`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val id: JobId,
        private val type: JobType,
        private val userId: UserId,
        private val created: String,
        private val revision: Long,
        private val retryCount: Long,
        private val maxRetries: Long,
    ) {
        private var rule: JobRule? = null
        private var askedOf: UserId? = null
        private var completedUnits: kotlin.collections.List<String>? = null
        private var unitCursors: kotlin.collections.Map<String, UnitCursor>? = null

        public fun rule(rule: JobRule?): Builder = apply { this.rule = rule }

        @JvmExposeBoxed
        public fun askedOf(askedOf: UserId?): Builder = apply { this.askedOf = askedOf }

        public fun completedUnits(completedUnits: kotlin.collections.List<String>?): Builder = apply { this.completedUnits = completedUnits }
        public fun unitCursors(unitCursors: kotlin.collections.Map<String, UnitCursor>?): Builder = apply { this.unitCursors = unitCursors }

        public fun build(): JobMetadata = JobMetadata(id = id, type = type, userId = userId, rule = rule, askedOf = askedOf, created = created, revision = revision, retryCount = retryCount, maxRetries = maxRetries, completedUnits = completedUnits, unitCursors = unitCursors)
    }

    public companion object {
        /** A builder of a `JobMetadata` that states these, and what its setters add. */
        @JvmStatic
        @JvmExposeBoxed
        public fun builder(id: JobId, type: JobType, userId: UserId, created: String, revision: Long, retryCount: Long, maxRetries: Long): Builder = Builder(id, type, userId, created, revision, retryCount, maxRetries)
    }
}
