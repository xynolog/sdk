// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)
@file:OptIn(kotlin.ExperimentalStdlibApi::class)

package xynolog.types

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import xynolog.Generated
import xynolog.identifiers.JobId
import xynolog.identifiers.UserId

/** The holder of a job says what of it is done for good, so that a later attempt goes on from there. It is taken from the holder alone, for the attempt that is open, and is not answered. */
@Generated
@Serializable
public data class JobCheckpointCommand(
    /** The emitter's verified DID, injected by the gateway. Clients do not set this. */
    @SerialName("_userId")
    @get:JvmExposeBoxed
    public val userId: UserId? = null,
    @get:JvmExposeBoxed
    public val jobId: JobId,
    /** The sender's attempt. */
    @get:JvmExposeBoxed
    public val attempt: JobAttempt,
    /** The units whose annotations are all recorded. A later attempt skips them. The queue adds them to those it has. */
    public val completedUnits: kotlin.collections.List<String>,
    /** The furthest each unit begun got, keyed by unit, with what it had counted there. A unit named in `completedUnits` is stated here too, by the cursor it ended at. A cursor never says a unit is finished; only `completedUnits` does. The queue keeps the furthest of each unit, so one that is said late moves none backward. */
    public val unitCursors: kotlin.collections.Map<String, UnitCursor>? = null,
) {
    /** How Java makes a `JobCheckpointCommand`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val jobId: JobId,
        private val attempt: JobAttempt,
        private val completedUnits: kotlin.collections.List<String>,
    ) {
        private var userId: UserId? = null
        private var unitCursors: kotlin.collections.Map<String, UnitCursor>? = null

        @JvmExposeBoxed
        public fun userId(userId: UserId?): Builder = apply { this.userId = userId }

        public fun unitCursors(unitCursors: kotlin.collections.Map<String, UnitCursor>?): Builder = apply { this.unitCursors = unitCursors }

        public fun build(): JobCheckpointCommand = JobCheckpointCommand(userId = userId, jobId = jobId, attempt = attempt, completedUnits = completedUnits, unitCursors = unitCursors)
    }

    public companion object {
        /** A builder of a `JobCheckpointCommand` that states these, and what its setters add. */
        @JvmStatic
        @JvmExposeBoxed
        public fun builder(jobId: JobId, attempt: JobAttempt, completedUnits: kotlin.collections.List<String>): Builder = Builder(jobId, attempt, completedUnits)
    }
}
