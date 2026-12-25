// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

/** One page of the jobs the queue has. */
@Generated
@Serializable
public data class JobListResponse(
    /** The page: each job as `job:status-result` gives it, oldest `metadata.created` first, and by id among equals. */
    public val jobs: kotlin.collections.List<Job>,
    /** How many jobs the queue had, of the resource the request names where it names one, when the page was read. */
    public val total: Long,
    /** The request's. */
    public val limit: Long,
    /** Where the next page begins, for its request's `after`: the place of the last job this page gives or passes over. Absent: no job comes after it. A page with a `next` may have fewer jobs than its `limit`, or none. */
    public val next: JobPosition? = null,
) {
    /** How Java makes a `JobListResponse`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val jobs: kotlin.collections.List<Job>,
        private val total: Long,
        private val limit: Long,
    ) {
        private var next: JobPosition? = null

        public fun next(next: JobPosition?): Builder = apply { this.next = next }

        public fun build(): JobListResponse = JobListResponse(jobs = jobs, total = total, limit = limit, next = next)
    }

    public companion object {
        /** A builder of a `JobListResponse` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(jobs: kotlin.collections.List<Job>, total: Long, limit: Long): Builder = Builder(jobs, total, limit)
    }
}
