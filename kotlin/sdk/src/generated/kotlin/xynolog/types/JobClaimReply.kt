// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

/** The answer to a claim: a job, which the worker holds from now on. */
@Generated
@Serializable
public data class JobClaimReply(
    public val job: JobRunning,
    /** What a job that yields a resource is to make it from. On such a job, and on no other. */
    public val context: GatheredContext? = null,
) {
    /** How Java makes a `JobClaimReply`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val job: JobRunning,
    ) {
        private var context: GatheredContext? = null

        public fun context(context: GatheredContext?): Builder = apply { this.context = context }

        public fun build(): JobClaimReply = JobClaimReply(job = job, context = context)
    }

    public companion object {
        /** A builder of a `JobClaimReply` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(job: JobRunning): Builder = Builder(job)
    }
}
