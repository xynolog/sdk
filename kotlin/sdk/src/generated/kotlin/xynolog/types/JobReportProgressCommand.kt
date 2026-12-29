// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)
@file:OptIn(kotlin.ExperimentalStdlibApi::class)

package xynolog.types

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import xynolog.Generated
import xynolog.identifiers.JobId
import xynolog.identifiers.UserId

/** The holder of a job says how far they are. It is taken from the holder alone, for the attempt that is open, and is not answered. */
@Generated
@Serializable
public data class JobReportProgressCommand(
    /** The emitter's verified DID, injected by the gateway. Clients do not set this. */
    @SerialName("_userId")
    @get:JvmExposeBoxed
    public val userId: UserId? = null,
    @get:JvmExposeBoxed
    public val jobId: JobId,
    /** The sender's attempt. */
    @get:JvmExposeBoxed
    public val attempt: JobAttempt,
    public val progress: JobProgress,
) {
    /** How Java makes a `JobReportProgressCommand`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val jobId: JobId,
        private val attempt: JobAttempt,
        private val progress: JobProgress,
    ) {
        private var userId: UserId? = null

        @JvmExposeBoxed
        public fun userId(userId: UserId?): Builder = apply { this.userId = userId }

        public fun build(): JobReportProgressCommand = JobReportProgressCommand(userId = userId, jobId = jobId, attempt = attempt, progress = progress)
    }

    public companion object {
        /** A builder of a `JobReportProgressCommand` that states these, and what its setters add. */
        @JvmStatic
        @JvmExposeBoxed
        public fun builder(jobId: JobId, attempt: JobAttempt, progress: JobProgress): Builder = Builder(jobId, attempt, progress)
    }
}
