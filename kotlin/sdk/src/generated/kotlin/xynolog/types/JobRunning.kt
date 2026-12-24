// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)
@file:OptIn(kotlinx.serialization.ExperimentalSerializationApi::class, kotlin.ExperimentalStdlibApi::class)

package xynolog.types

import kotlinx.serialization.EncodeDefault
import kotlinx.serialization.Serializable
import xynolog.Generated
import xynolog.identifiers.UserId

/** A job a worker has claimed and not yet concluded. */
@Generated
@Serializable
public data class JobRunning(
    @EncodeDefault
    public val status: JobRunningStatus = JobRunningStatus.Running,
    public val metadata: JobMetadata,
    public val params: JobParams,
    /** When the claim that holds it was made, as an ISO 8601 timestamp. */
    public val startedAt: String,
    public val progress: JobStoredProgress,
    /** The DID of the principal whose `job:cancel-requested` the dispatcher accepted for this job, the first such: its worker is asked to stop. Absent while no cancellation has been asked for. */
    @get:JvmExposeBoxed
    public val cancelRequestedBy: UserId? = null,
) : Job {
    /** How Java makes a `JobRunning`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val metadata: JobMetadata,
        private val params: JobParams,
        private val startedAt: String,
        private val progress: JobStoredProgress,
    ) {
        private var cancelRequestedBy: UserId? = null

        @JvmExposeBoxed
        public fun cancelRequestedBy(cancelRequestedBy: UserId?): Builder = apply { this.cancelRequestedBy = cancelRequestedBy }

        public fun build(): JobRunning = JobRunning(metadata = metadata, params = params, startedAt = startedAt, progress = progress, cancelRequestedBy = cancelRequestedBy)
    }

    public companion object {
        /** A builder of a `JobRunning` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(metadata: JobMetadata, params: JobParams, startedAt: String, progress: JobStoredProgress): Builder = Builder(metadata, params, startedAt, progress)
    }
}
