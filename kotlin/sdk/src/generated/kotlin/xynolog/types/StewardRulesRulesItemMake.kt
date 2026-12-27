// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

/** The job that makes it so, of the values the variables have. */
@Generated
@Serializable
public data class StewardRulesRulesItemMake(
    public val jobType: JobType,
    /** What the job yields. On a `yield` job, and on no other. */
    public val yields: JobYield? = null,
    /** Its variables, in order. */
    public val of: kotlin.collections.List<String>,
) {
    /** How Java makes a `StewardRulesRulesItemMake`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val jobType: JobType,
        private val of: kotlin.collections.List<String>,
    ) {
        private var yields: JobYield? = null

        public fun yields(yields: JobYield?): Builder = apply { this.yields = yields }

        public fun build(): StewardRulesRulesItemMake = StewardRulesRulesItemMake(jobType = jobType, yields = yields, of = of)
    }

    public companion object {
        /** A builder of a `StewardRulesRulesItemMake` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(jobType: JobType, of: kotlin.collections.List<String>): Builder = Builder(jobType, of)
    }
}
