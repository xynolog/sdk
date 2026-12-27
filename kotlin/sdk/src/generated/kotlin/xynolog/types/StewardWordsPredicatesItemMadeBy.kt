// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

/** The kind of job that makes it so, of the same variables. Absent where no job does: a rule cannot ask for it. */
@Generated
@Serializable
public data class StewardWordsPredicatesItemMadeBy(
    public val jobType: JobType,
    /** What the job yields. On a `yield` job, and on no other. */
    public val yields: JobYield? = null,
) {
    /** How Java makes a `StewardWordsPredicatesItemMadeBy`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val jobType: JobType,
    ) {
        private var yields: JobYield? = null

        public fun yields(yields: JobYield?): Builder = apply { this.yields = yields }

        public fun build(): StewardWordsPredicatesItemMadeBy = StewardWordsPredicatesItemMadeBy(jobType = jobType, yields = yields)
    }

    public companion object {
        /** A builder of a `StewardWordsPredicatesItemMadeBy` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(jobType: JobType): Builder = Builder(jobType)
    }
}
