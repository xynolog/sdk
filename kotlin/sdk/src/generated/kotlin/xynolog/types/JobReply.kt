// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

/** The answer to whoever ended their attempt at a job, or asked for a job to be stopped. Of an end, `accepted` says that the attempt is over as its holder said: done, failed or let go. Of a stop, that it is asked for, or that the job is cancelled. */
@Generated
@Serializable
public data class JobReply(
    /** Whether what was asked is so now, by this request or already. If it is not, the job beside it says why. */
    public val accepted: Boolean,
    /** The job as it stands. */
    public val job: Job,
) {
    /** How Java makes a `JobReply`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val accepted: Boolean,
        private val job: Job,
    ) {
        public fun build(): JobReply = JobReply(accepted = accepted, job = job)
    }

    public companion object {
        /** A builder of a `JobReply` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(accepted: Boolean, job: Job): Builder = Builder(accepted, job)
    }
}
