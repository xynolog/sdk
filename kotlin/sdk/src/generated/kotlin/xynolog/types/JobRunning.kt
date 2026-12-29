// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)
@file:OptIn(kotlinx.serialization.ExperimentalSerializationApi::class, kotlin.ExperimentalStdlibApi::class)

package xynolog.types

import kotlinx.serialization.EncodeDefault
import kotlinx.serialization.Serializable
import xynolog.Generated
import xynolog.identifiers.UserId

/** A job that somebody holds. It is theirs until they say how it ended or give it back, however long that is. */
@Generated
@Serializable
public data class JobRunning(
    @EncodeDefault
    public val status: JobRunningStatus = JobRunningStatus.Running,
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
    /** When the dispatcher last heard of the work from the holder: a report, a checkpoint, or their taking it. As an ISO 8601 timestamp. Nothing goes by it: it is for whoever looks at the job. */
    public val heardAt: String,
    /** Which of the holder's workers claimed it. Absent when the holder took it by its id. */
    @get:JvmExposeBoxed
    public val worker: JobWorkerId? = null,
    public val cancelRequested: JobStopRequested? = null,
    /** Absent while nobody has taken the job before. */
    public val lastAttempt: JobLastAttempt? = null,
) : Job {
    /** How Java makes a `JobRunning`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val metadata: JobMetadata,
        private val params: JobParams,
        private val attempt: JobAttempt,
        private val holder: UserId,
        private val startedAt: String,
        private val progress: JobStoredProgress,
        private val heardAt: String,
    ) {
        private var worker: JobWorkerId? = null
        private var cancelRequested: JobStopRequested? = null
        private var lastAttempt: JobLastAttempt? = null

        @JvmExposeBoxed
        public fun worker(worker: JobWorkerId?): Builder = apply { this.worker = worker }

        public fun cancelRequested(cancelRequested: JobStopRequested?): Builder = apply { this.cancelRequested = cancelRequested }
        public fun lastAttempt(lastAttempt: JobLastAttempt?): Builder = apply { this.lastAttempt = lastAttempt }

        public fun build(): JobRunning = JobRunning(metadata = metadata, params = params, attempt = attempt, holder = holder, startedAt = startedAt, progress = progress, heardAt = heardAt, worker = worker, cancelRequested = cancelRequested, lastAttempt = lastAttempt)
    }

    public companion object {
        /** A builder of a `JobRunning` that states these, and what its setters add. */
        @JvmStatic
        @JvmExposeBoxed
        public fun builder(metadata: JobMetadata, params: JobParams, attempt: JobAttempt, holder: UserId, startedAt: String, progress: JobStoredProgress, heardAt: String): Builder = Builder(metadata, params, attempt, holder, startedAt, progress, heardAt)
    }
}
