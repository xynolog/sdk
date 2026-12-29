// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)
@file:OptIn(kotlin.ExperimentalStdlibApi::class)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated
import xynolog.identifiers.JobId

/** That a worker of an account holds a job, which it claimed. */
@Generated
@Serializable
public data class JobHeld(
    @get:JvmExposeBoxed
    public val jobId: JobId,
    /** The worker that claimed it. One that its program does not know is of an earlier run of it. */
    @get:JvmExposeBoxed
    public val worker: JobWorkerId,
    /** The attempt in which it holds the job. */
    @get:JvmExposeBoxed
    public val attempt: JobAttempt,
) {
    /** How Java makes a `JobHeld`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val jobId: JobId,
        private val worker: JobWorkerId,
        private val attempt: JobAttempt,
    ) {
        public fun build(): JobHeld = JobHeld(jobId = jobId, worker = worker, attempt = attempt)
    }

    public companion object {
        /** A builder of a `JobHeld` that states these, and what its setters add. */
        @JvmStatic
        @JvmExposeBoxed
        public fun builder(jobId: JobId, worker: JobWorkerId, attempt: JobAttempt): Builder = Builder(jobId, worker, attempt)
    }
}
