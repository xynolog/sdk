// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

@Generated
@Serializable
public data class ConformanceStepBackendTurnedAwayObject(
    /** The members a client reads the payload without, each named by the names of the members it is within and its own joined by dots: what it holds there is no value it recognizes, which a reader leaves out. */
    public val readWithout: kotlin.collections.List<String>,
) : ConformanceStepBackendTurnedAway {
    /** How Java makes a `ConformanceStepBackendTurnedAwayObject`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val readWithout: kotlin.collections.List<String>,
    ) {
        public fun build(): ConformanceStepBackendTurnedAwayObject = ConformanceStepBackendTurnedAwayObject(readWithout = readWithout)
    }

    public companion object {
        /** A builder of a `ConformanceStepBackendTurnedAwayObject` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(readWithout: kotlin.collections.List<String>): Builder = Builder(readWithout)
    }
}
