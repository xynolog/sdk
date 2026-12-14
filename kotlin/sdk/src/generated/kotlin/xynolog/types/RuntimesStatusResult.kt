// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

/** The container runtimes the launcher drives, whether each answers, and which one a start that names none would use. */
@Generated
@Serializable
public data class RuntimesStatusResult(
    /** Each container runtime it drives, in the order it prefers them: whether this machine has it, and whether it answers. */
    public val runtimes: kotlin.collections.List<RuntimeState>,
    /** The machine's saved choice: xynolog settings runtime. Absent when none is saved. */
    public val preference: Runtime? = null,
    /** The runtime a start that names none uses for a knowledge base whose record names none, and for a service several knowledge bases share when no knowledge base's start starts it: the preference, else the first of runtimes this machine has. Absent when there is none. */
    public val chosen: Runtime? = null,
) {
    /** How Java makes a `RuntimesStatusResult`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val runtimes: kotlin.collections.List<RuntimeState>,
    ) {
        private var preference: Runtime? = null
        private var chosen: Runtime? = null

        public fun preference(preference: Runtime?): Builder = apply { this.preference = preference }
        public fun chosen(chosen: Runtime?): Builder = apply { this.chosen = chosen }

        public fun build(): RuntimesStatusResult = RuntimesStatusResult(runtimes = runtimes, preference = preference, chosen = chosen)
    }

    public companion object {
        /** A builder of a `RuntimesStatusResult` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(runtimes: kotlin.collections.List<RuntimeState>): Builder = Builder(runtimes)
    }
}
