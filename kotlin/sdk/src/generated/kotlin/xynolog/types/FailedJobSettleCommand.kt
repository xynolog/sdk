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

/** Its holder says that they could not do a job. The dispatcher decides whether it is tried again. */
@Generated
@Serializable
public data class FailedJobSettleCommand(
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
    public val outcome: FailedJobSettleCommandOutcome = FailedJobSettleCommandOutcome.Failed,
    @get:JvmExposeBoxed
    public val error: JobError,
    public val failureClass: FailureClass? = null,
    /** The units whose annotations are all recorded. A later attempt skips them. The queue adds them to those it has. */
    public val completedUnits: kotlin.collections.List<String>? = null,
    /** The furthest each unit begun got, keyed by unit, with what it had counted there. A unit named in `completedUnits` is stated here too, by the cursor it ended at. A cursor never says a unit is finished; only `completedUnits` does. The queue keeps the furthest of each unit, so one that is said late moves none backward. */
    public val unitCursors: kotlin.collections.Map<String, UnitCursor>? = null,
) : JobSettleCommand {
    /** How Java makes a `FailedJobSettleCommand`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val jobId: JobId,
        private val attempt: JobAttempt,
        private val error: JobError,
    ) {
        private var userId: UserId? = null
        private var instrument: kotlin.collections.List<Instrument>? = null
        private var failureClass: FailureClass? = null
        private var completedUnits: kotlin.collections.List<String>? = null
        private var unitCursors: kotlin.collections.Map<String, UnitCursor>? = null

        @JvmExposeBoxed
        public fun userId(userId: UserId?): Builder = apply { this.userId = userId }

        public fun instrument(instrument: kotlin.collections.List<Instrument>?): Builder = apply { this.instrument = instrument }
        public fun failureClass(failureClass: FailureClass?): Builder = apply { this.failureClass = failureClass }
        public fun completedUnits(completedUnits: kotlin.collections.List<String>?): Builder = apply { this.completedUnits = completedUnits }
        public fun unitCursors(unitCursors: kotlin.collections.Map<String, UnitCursor>?): Builder = apply { this.unitCursors = unitCursors }

        public fun build(): FailedJobSettleCommand = FailedJobSettleCommand(userId = userId, instrument = instrument, jobId = jobId, attempt = attempt, error = error, failureClass = failureClass, completedUnits = completedUnits, unitCursors = unitCursors)
    }

    public companion object {
        /** A builder of a `FailedJobSettleCommand` that states these, and what its setters add. */
        @JvmStatic
        @JvmExposeBoxed
        public fun builder(jobId: JobId, attempt: JobAttempt, error: JobError): Builder = Builder(jobId, attempt, error)
    }
}
