// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)
@file:OptIn(kotlin.ExperimentalStdlibApi::class)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated
import xynolog.identifiers.UserId

/** The last time a job was taken that is over: why the job waits again, or is being done again. It was given back, or it failed and is to be tried once more, and then `error` says why. */
@Generated
@Serializable
public data class JobLastAttempt(
    /** Which it was. */
    @get:JvmExposeBoxed
    public val attempt: JobAttempt,
    /** The DID of whoever held the job in it. */
    @get:JvmExposeBoxed
    public val holder: UserId,
    /** When it ended, as an ISO 8601 timestamp. */
    public val endedAt: String,
    /** What went wrong. Absent when the job was given back. */
    @get:JvmExposeBoxed
    public val error: JobError? = null,
    public val failureClass: FailureClass? = null,
) {
    /** How Java makes a `JobLastAttempt`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val attempt: JobAttempt,
        private val holder: UserId,
        private val endedAt: String,
    ) {
        private var error: JobError? = null
        private var failureClass: FailureClass? = null

        @JvmExposeBoxed
        public fun error(error: JobError?): Builder = apply { this.error = error }

        public fun failureClass(failureClass: FailureClass?): Builder = apply { this.failureClass = failureClass }

        public fun build(): JobLastAttempt = JobLastAttempt(attempt = attempt, holder = holder, endedAt = endedAt, error = error, failureClass = failureClass)
    }

    public companion object {
        /** A builder of a `JobLastAttempt` that states these, and what its setters add. */
        @JvmStatic
        @JvmExposeBoxed
        public fun builder(attempt: JobAttempt, holder: UserId, endedAt: String): Builder = Builder(attempt, holder, endedAt)
    }
}
