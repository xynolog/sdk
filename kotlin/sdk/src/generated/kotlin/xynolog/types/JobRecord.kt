// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

/** One job as the queue stores it: the job, and beside it what its holder alone is told and what the dispatcher knows of the record. Where the queue keeps these records is the job storage layout, definitions/tables/jobs/storage.ml. */
@Generated
@Serializable
public data class JobRecord(
    public val job: Job,
    /** What a job that yields a resource makes it from: the `context` of its `job:create`. On such a job, and on no other. */
    public val context: GatheredContext? = null,
    /** How many of the job's events the log of its resource had when the dispatcher was last told, the making of the job's resource counted as one. */
    public val events: Long,
    /** What was made for the job, as the dispatcher was last told. */
    public val made: JobMade? = null,
) {
    /** How Java makes a `JobRecord`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val job: Job,
        private val events: Long,
    ) {
        private var context: GatheredContext? = null
        private var made: JobMade? = null

        public fun context(context: GatheredContext?): Builder = apply { this.context = context }
        public fun made(made: JobMade?): Builder = apply { this.made = made }

        public fun build(): JobRecord = JobRecord(job = job, context = context, events = events, made = made)
    }

    public companion object {
        /** A builder of a `JobRecord` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(job: Job, events: Long): Builder = Builder(job, events)
    }
}
