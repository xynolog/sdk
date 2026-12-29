// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

/** What an attempt that failed states beside its error: what it had reached, and the failure's class when its holder knows it. */
@Generated
@Serializable
public data class JobFailure(
    /** The units whose annotations are all recorded. A later attempt skips them. The queue adds them to those it has. */
    public val completedUnits: kotlin.collections.List<String>? = null,
    /** The furthest each unit begun got, keyed by unit, with what it had counted there. A unit named in `completedUnits` is stated here too, by the cursor it ended at. A cursor never says a unit is finished; only `completedUnits` does. The queue keeps the furthest of each unit, so one that is said late moves none backward. */
    public val unitCursors: kotlin.collections.Map<String, UnitCursor>? = null,
    public val failureClass: FailureClass? = null,
) {
    /** How Java makes a `JobFailure`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor() {
        private var completedUnits: kotlin.collections.List<String>? = null
        private var unitCursors: kotlin.collections.Map<String, UnitCursor>? = null
        private var failureClass: FailureClass? = null

        public fun completedUnits(completedUnits: kotlin.collections.List<String>?): Builder = apply { this.completedUnits = completedUnits }
        public fun unitCursors(unitCursors: kotlin.collections.Map<String, UnitCursor>?): Builder = apply { this.unitCursors = unitCursors }
        public fun failureClass(failureClass: FailureClass?): Builder = apply { this.failureClass = failureClass }

        public fun build(): JobFailure = JobFailure(completedUnits = completedUnits, unitCursors = unitCursors, failureClass = failureClass)
    }

    public companion object {
        /** A builder of a `JobFailure` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(): Builder = Builder()
    }
}
