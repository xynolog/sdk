// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)
@file:OptIn(kotlin.ExperimentalStdlibApi::class)

package xynolog.types

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import xynolog.Generated
import xynolog.identifiers.JobId
import xynolog.identifiers.UserId

/** Take one job, by its id. It is the sender's from then on, for as long as they like. Taking a job that one holds gives it again. */
@Generated
@Serializable
public data class JobTakeCommand(
    /** The emitter's verified DID, injected by the gateway. Clients do not set this. */
    @SerialName("_userId")
    @get:JvmExposeBoxed
    public val userId: UserId? = null,
    /** What the emitter does this with, each thing by its name, when they say: a model, an application, a pen. The knowledge base records it on each event this command appends, beside the emitter's DID, as their own word. Unlike `_userId`, which the gateway sets, nothing checks it. */
    public val instrument: kotlin.collections.List<Instrument>? = null,
    @get:JvmExposeBoxed
    public val jobId: JobId,
    /** The last attempt at the job that is over, as the sender knows the job: its `lastAttempt.attempt`, and 0 where it has none. A job that waits is given only while that is so, so that a copy of this that comes late takes nothing. */
    public val lastAttempt: Long,
) {
    /** How Java makes a `JobTakeCommand`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val jobId: JobId,
        private val lastAttempt: Long,
    ) {
        private var userId: UserId? = null
        private var instrument: kotlin.collections.List<Instrument>? = null

        @JvmExposeBoxed
        public fun userId(userId: UserId?): Builder = apply { this.userId = userId }

        public fun instrument(instrument: kotlin.collections.List<Instrument>?): Builder = apply { this.instrument = instrument }

        public fun build(): JobTakeCommand = JobTakeCommand(userId = userId, instrument = instrument, jobId = jobId, lastAttempt = lastAttempt)
    }

    public companion object {
        /** A builder of a `JobTakeCommand` that states these, and what its setters add. */
        @JvmStatic
        @JvmExposeBoxed
        public fun builder(jobId: JobId, lastAttempt: Long): Builder = Builder(jobId, lastAttempt)
    }
}
