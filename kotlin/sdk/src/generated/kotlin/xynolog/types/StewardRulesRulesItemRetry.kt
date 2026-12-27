// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

/** When the same thing is asked for again, after a job for it failed for a passing reason. */
@Generated
@Serializable
public data class StewardRulesRulesItemRetry(
    /** How many of its jobs may fail so. After the last, the thing is not asked for again. */
    public val count: Long,
    /** How long after each such failure. */
    public val everyMs: Long,
) {
    /** How Java makes a `StewardRulesRulesItemRetry`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val count: Long,
        private val everyMs: Long,
    ) {
        public fun build(): StewardRulesRulesItemRetry = StewardRulesRulesItemRetry(count = count, everyMs = everyMs)
    }

    public companion object {
        /** A builder of a `StewardRulesRulesItemRetry` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(count: Long, everyMs: Long): Builder = Builder(count, everyMs)
    }
}
