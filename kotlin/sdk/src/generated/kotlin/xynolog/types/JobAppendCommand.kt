// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)
@file:OptIn(kotlinx.serialization.ExperimentalSerializationApi::class, kotlin.ExperimentalStdlibApi::class)

package xynolog.types

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import kotlinx.serialization.json.JsonIgnoreUnknownKeys
import xynolog.Generated
import xynolog.identifiers.JobId
import xynolog.identifiers.ResourceId
import xynolog.identifiers.UserId

/** The dispatcher has the Archivist append one event of a job to the log of the job's resource, and is told how the job stands by that log. The event is appended only if the log has as many of the job's events as the dispatcher knew when it decided. Without an event it asks alone. */
@Generated
@Serializable
@JsonIgnoreUnknownKeys
public data class JobAppendCommand(
    /** The dispatcher's service DID, injected by the /bus/emit gateway. Clients do not set this. */
    @SerialName("_userId")
    @get:JvmExposeBoxed
    public val userId: UserId? = null,
    /** The job's resource, whose log has the job's events: for a job that makes a resource, the one it is made from. */
    @get:JvmExposeBoxed
    public val resourceId: ResourceId,
    @get:JvmExposeBoxed
    public val jobId: JobId,
    /** How many of the job's events the dispatcher knows of: those that this command appends, and the making of the job's resource, which counts as one. */
    public val after: Long,
    public val event: JobAppendEvent? = null,
) {
    /** How Java makes a `JobAppendCommand`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val resourceId: ResourceId,
        private val jobId: JobId,
        private val after: Long,
    ) {
        private var userId: UserId? = null
        private var event: JobAppendEvent? = null

        @JvmExposeBoxed
        public fun userId(userId: UserId?): Builder = apply { this.userId = userId }

        public fun event(event: JobAppendEvent?): Builder = apply { this.event = event }

        public fun build(): JobAppendCommand = JobAppendCommand(userId = userId, resourceId = resourceId, jobId = jobId, after = after, event = event)
    }

    public companion object {
        /** A builder of a `JobAppendCommand` that states these, and what its setters add. */
        @JvmStatic
        @JvmExposeBoxed
        public fun builder(resourceId: ResourceId, jobId: JobId, after: Long): Builder = Builder(resourceId, jobId, after)
    }
}
