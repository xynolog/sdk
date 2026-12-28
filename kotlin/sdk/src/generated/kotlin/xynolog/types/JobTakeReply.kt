// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

/** The answer to whoever takes a job by its id. `accepted` says that they hold it. If they do not, the job says who does, whom it was asked of, or how it ended, and nothing stands beside it. */
@Generated
@Serializable
public data class JobTakeReply(
    /** Whether what was asked is so now, by this request or already. If it is not, the job beside it says why. */
    public val accepted: Boolean,
    /** The job as it stands. */
    public val job: Job,
    /** What a job that yields a resource is to make it from. On such a job, and on no other. */
    public val context: GatheredContext? = null,
    /** What was made for the job so far, for a holder who takes it again. Absent when that is nothing. */
    public val made: JobMade? = null,
) {
    /** How Java makes a `JobTakeReply`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val accepted: Boolean,
        private val job: Job,
    ) {
        private var context: GatheredContext? = null
        private var made: JobMade? = null

        public fun context(context: GatheredContext?): Builder = apply { this.context = context }
        public fun made(made: JobMade?): Builder = apply { this.made = made }

        public fun build(): JobTakeReply = JobTakeReply(accepted = accepted, job = job, context = context, made = made)
    }

    public companion object {
        /** A builder of a `JobTakeReply` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(accepted: Boolean, job: Job): Builder = Builder(accepted, job)
    }
}
