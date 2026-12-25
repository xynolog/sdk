// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)
@file:OptIn(kotlinx.serialization.ExperimentalSerializationApi::class, kotlin.ExperimentalStdlibApi::class)

package xynolog.types

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import kotlinx.serialization.json.JsonIgnoreUnknownKeys
import xynolog.Generated
import xynolog.identifiers.JobId
import xynolog.identifiers.UserId

/** How a job stands, which the dispatcher tells every client each time it has written a change of one: created, claimed, its progress recorded, asked to stop, put back to `pending`, or ended; and when the queue lets go of one. It says what a status would. One may be said more than once, and two that carry a job may arrive in either order: the one whose job has the higher `metadata.revision` is the later. That the queue has let go of a job is the last said of it. */
@Generated
@Serializable
@JsonIgnoreUnknownKeys
public data class JobAnnouncement(
    /** The dispatcher's service DID, injected by the /bus/emit gateway. Clients do not set this. */
    @SerialName("_userId")
    @get:JvmExposeBoxed
    public val userId: UserId? = null,
    /** The job's id, its `metadata.id`. */
    @get:JvmExposeBoxed
    public val jobId: JobId,
    /** The job as `job:status-result` gives it: a `yield` job's params are without their `context`. Absent: the queue has let go of the job, and has it no longer. */
    public val job: Job? = null,
) {
    /** How Java makes a `JobAnnouncement`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val jobId: JobId,
    ) {
        private var userId: UserId? = null
        private var job: Job? = null

        @JvmExposeBoxed
        public fun userId(userId: UserId?): Builder = apply { this.userId = userId }

        public fun job(job: Job?): Builder = apply { this.job = job }

        public fun build(): JobAnnouncement = JobAnnouncement(userId = userId, jobId = jobId, job = job)
    }

    public companion object {
        /** A builder of a `JobAnnouncement` that states these, and what its setters add. */
        @JvmStatic
        @JvmExposeBoxed
        public fun builder(jobId: JobId): Builder = Builder(jobId)
    }
}
