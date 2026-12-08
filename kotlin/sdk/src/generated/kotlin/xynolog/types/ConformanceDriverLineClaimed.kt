// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

/** A worker driver: its worker claimed a job. */
@Generated
@Serializable
public data class ConformanceDriverLineClaimed(
    /** The job the worker holds. */
    public val claimed: ConformanceHeldJob,
) : ConformanceDriverLine {
    /** How Java makes a `ConformanceDriverLineClaimed`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val claimed: ConformanceHeldJob,
    ) {
        public fun build(): ConformanceDriverLineClaimed = ConformanceDriverLineClaimed(claimed = claimed)
    }

    public companion object {
        /** A builder of a `ConformanceDriverLineClaimed` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(claimed: ConformanceHeldJob): Builder = Builder(claimed)
    }
}
