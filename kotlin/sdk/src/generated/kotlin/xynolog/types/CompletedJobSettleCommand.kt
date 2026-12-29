// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)
@file:OptIn(kotlinx.serialization.ExperimentalSerializationApi::class, kotlin.ExperimentalStdlibApi::class)

package xynolog.types

import kotlinx.serialization.EncodeDefault
import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import xynolog.Generated
import xynolog.identifiers.JobId
import xynolog.identifiers.UserId

/** Its holder says that a job is done. */
@Generated
@Serializable
public data class CompletedJobSettleCommand(
    /** The emitter's verified DID, injected by the gateway. Clients do not set this. */
    @SerialName("_userId")
    @get:JvmExposeBoxed
    public val userId: UserId? = null,
    /** What the emitter does this with, each thing by its name, when they say: a model, an application, a pen. The knowledge base records it on each event this command appends, beside the emitter's DID, as their own word. Unlike `_userId`, which the gateway sets, nothing checks it. */
    public val instrument: kotlin.collections.List<Instrument>? = null,
    @get:JvmExposeBoxed
    public val jobId: JobId,
    /** The sender's attempt, which this ends. */
    @get:JvmExposeBoxed
    public val attempt: JobAttempt,
    @EncodeDefault
    public val outcome: CompletedJobSettleCommandOutcome = CompletedJobSettleCommandOutcome.Completed,
    /** What the holder has to say of the work. A program states it, and a person need not. One of another kind of job than this one is refused. What was made is no part of it: the record says that. */
    public val result: JobResult? = null,
) : JobSettleCommand {
    /** How Java makes a `CompletedJobSettleCommand`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val jobId: JobId,
        private val attempt: JobAttempt,
    ) {
        private var userId: UserId? = null
        private var instrument: kotlin.collections.List<Instrument>? = null
        private var result: JobResult? = null

        @JvmExposeBoxed
        public fun userId(userId: UserId?): Builder = apply { this.userId = userId }

        public fun instrument(instrument: kotlin.collections.List<Instrument>?): Builder = apply { this.instrument = instrument }
        public fun result(result: JobResult?): Builder = apply { this.result = result }

        public fun build(): CompletedJobSettleCommand = CompletedJobSettleCommand(userId = userId, instrument = instrument, jobId = jobId, attempt = attempt, result = result)
    }

    public companion object {
        /** A builder of a `CompletedJobSettleCommand` that states these, and what its setters add. */
        @JvmStatic
        @JvmExposeBoxed
        public fun builder(jobId: JobId, attempt: JobAttempt): Builder = Builder(jobId, attempt)
    }
}
