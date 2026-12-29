// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)
@file:OptIn(kotlinx.serialization.ExperimentalSerializationApi::class, kotlin.ExperimentalStdlibApi::class)

package xynolog.types

import kotlinx.serialization.EncodeDefault
import kotlinx.serialization.Serializable
import xynolog.Generated
import xynolog.identifiers.UserId

/** A job that failed and is not tried again. One that nobody took is one whose resource the knowledge base does not have. */
@Generated
@Serializable
public data class JobFailed(
    @EncodeDefault
    public val status: JobFailedStatus = JobFailedStatus.Failed,
    public val metadata: JobMetadata,
    public val params: JobParams,
    /** Which it is. */
    @get:JvmExposeBoxed
    public val attempt: JobAttempt? = null,
    /** The DID of whoever took the job. */
    @get:JvmExposeBoxed
    public val holder: UserId? = null,
    /** When they took it, as an ISO 8601 timestamp. */
    public val startedAt: String? = null,
    public val progress: JobStoredProgress? = null,
    /** When it failed, as an ISO 8601 timestamp. */
    public val completedAt: String,
    public val cancelRequested: JobStopRequested? = null,
    /** What was made for the job, by the record. Absent when a job that makes a resource or a text made none. */
    public val made: JobMade? = null,
    @get:JvmExposeBoxed
    public val error: JobError,
    public val failureClass: FailureClass? = null,
) : Job {
    /** How Java makes a `JobFailed`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val metadata: JobMetadata,
        private val params: JobParams,
        private val completedAt: String,
        private val error: JobError,
    ) {
        private var attempt: JobAttempt? = null
        private var holder: UserId? = null
        private var startedAt: String? = null
        private var progress: JobStoredProgress? = null
        private var cancelRequested: JobStopRequested? = null
        private var made: JobMade? = null
        private var failureClass: FailureClass? = null

        @JvmExposeBoxed
        public fun attempt(attempt: JobAttempt?): Builder = apply { this.attempt = attempt }

        @JvmExposeBoxed
        public fun holder(holder: UserId?): Builder = apply { this.holder = holder }

        public fun startedAt(startedAt: String?): Builder = apply { this.startedAt = startedAt }
        public fun progress(progress: JobStoredProgress?): Builder = apply { this.progress = progress }
        public fun cancelRequested(cancelRequested: JobStopRequested?): Builder = apply { this.cancelRequested = cancelRequested }
        public fun made(made: JobMade?): Builder = apply { this.made = made }
        public fun failureClass(failureClass: FailureClass?): Builder = apply { this.failureClass = failureClass }

        public fun build(): JobFailed = JobFailed(metadata = metadata, params = params, attempt = attempt, holder = holder, startedAt = startedAt, progress = progress, completedAt = completedAt, cancelRequested = cancelRequested, made = made, error = error, failureClass = failureClass)
    }

    public companion object {
        /** A builder of a `JobFailed` that states these, and what its setters add. */
        @JvmStatic
        @JvmExposeBoxed
        public fun builder(metadata: JobMetadata, params: JobParams, completedAt: String, error: JobError): Builder = Builder(metadata, params, completedAt, error)
    }
}
