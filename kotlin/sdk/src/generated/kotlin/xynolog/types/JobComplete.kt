// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)
@file:OptIn(kotlinx.serialization.ExperimentalSerializationApi::class, kotlin.ExperimentalStdlibApi::class)

package xynolog.types

import kotlinx.serialization.EncodeDefault
import kotlinx.serialization.Serializable
import xynolog.Generated
import xynolog.identifiers.UserId

/** A job that is done, by its holder's word. */
@Generated
@Serializable
public data class JobComplete(
    @EncodeDefault
    public val status: JobCompleteStatus = JobCompleteStatus.Complete,
    public val metadata: JobMetadata,
    public val params: JobParams,
    /** Which it is. */
    @get:JvmExposeBoxed
    public val attempt: JobAttempt,
    /** The DID of whoever took the job. */
    @get:JvmExposeBoxed
    public val holder: UserId,
    /** When they took it, as an ISO 8601 timestamp. */
    public val startedAt: String,
    public val progress: JobStoredProgress,
    /** When it ended, as an ISO 8601 timestamp. */
    public val completedAt: String,
    public val cancelRequested: JobStopRequested? = null,
    /** What was made for the job, by the record. Absent when a job that makes a resource or a text made none. */
    public val made: JobMade? = null,
    /** The holder's own account of the work. Absent when they gave none. */
    public val result: JobResult? = null,
) : Job {
    /** How Java makes a `JobComplete`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val metadata: JobMetadata,
        private val params: JobParams,
        private val attempt: JobAttempt,
        private val holder: UserId,
        private val startedAt: String,
        private val progress: JobStoredProgress,
        private val completedAt: String,
    ) {
        private var cancelRequested: JobStopRequested? = null
        private var made: JobMade? = null
        private var result: JobResult? = null

        public fun cancelRequested(cancelRequested: JobStopRequested?): Builder = apply { this.cancelRequested = cancelRequested }
        public fun made(made: JobMade?): Builder = apply { this.made = made }
        public fun result(result: JobResult?): Builder = apply { this.result = result }

        public fun build(): JobComplete = JobComplete(metadata = metadata, params = params, attempt = attempt, holder = holder, startedAt = startedAt, progress = progress, completedAt = completedAt, cancelRequested = cancelRequested, made = made, result = result)
    }

    public companion object {
        /** A builder of a `JobComplete` that states these, and what its setters add. */
        @JvmStatic
        @JvmExposeBoxed
        public fun builder(metadata: JobMetadata, params: JobParams, attempt: JobAttempt, holder: UserId, startedAt: String, progress: JobStoredProgress, completedAt: String): Builder = Builder(metadata, params, attempt, holder, startedAt, progress, completedAt)
    }
}
