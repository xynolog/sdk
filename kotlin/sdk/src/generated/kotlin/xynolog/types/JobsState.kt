// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import xynolog.Generated

/** The jobs of a knowledge base, or of one of its resources, as a client that follows them all knows them: every job the queue has, the open ones and each that ended, for as long as the queue keeps it. */
@Generated
public data class JobsState(
    /** The jobs, whoever asked for them: oldest `metadata.created` first, and by id among equals. */
    public val jobs: kotlin.collections.List<Job>,
    /** Whether the jobs have been listed yet. Until they have, `jobs` holds only what the client has learned of so far, and says nothing of the rest. True once a first listing is whole, and from then on. */
    public val isListed: Boolean,
    /** Why the client last failed to list the jobs: the SDK's own error. `jobs` may be out of date meanwhile. Absent once a listing is whole. */
    public val failure: Exception? = null,
) {
    /** How Java makes a `JobsState`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val jobs: kotlin.collections.List<Job>,
        private val isListed: Boolean,
    ) {
        private var failure: Exception? = null

        public fun failure(failure: Exception?): Builder = apply { this.failure = failure }

        public fun build(): JobsState = JobsState(jobs = jobs, isListed = isListed, failure = failure)
    }

    public companion object {
        /** A builder of a `JobsState` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(jobs: kotlin.collections.List<Job>, isListed: Boolean): Builder = Builder(jobs, isListed)
    }
}
