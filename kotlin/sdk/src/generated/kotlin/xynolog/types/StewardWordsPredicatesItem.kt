// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

@Generated
@Serializable
public data class StewardWordsPredicatesItem(
    public val word: StewardWordsPredicatesItemWord,
    /** What each of its variables stands for, in order. */
    public val of: kotlin.collections.List<StewardWordsPredicatesItemOfItem>,
    /** What it says, of the variables `r`, a resource, and `c`, a content. */
    public val means: String,
    /** The kind of job that makes it so, of the same variables. Absent where no job does: a rule cannot ask for it. */
    public val madeBy: StewardWordsPredicatesItemMadeBy? = null,
) {
    /** How Java makes a `StewardWordsPredicatesItem`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val word: StewardWordsPredicatesItemWord,
        private val of: kotlin.collections.List<StewardWordsPredicatesItemOfItem>,
        private val means: String,
    ) {
        private var madeBy: StewardWordsPredicatesItemMadeBy? = null

        public fun madeBy(madeBy: StewardWordsPredicatesItemMadeBy?): Builder = apply { this.madeBy = madeBy }

        public fun build(): StewardWordsPredicatesItem = StewardWordsPredicatesItem(word = word, of = of, means = means, madeBy = madeBy)
    }

    public companion object {
        /** A builder of a `StewardWordsPredicatesItem` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(word: StewardWordsPredicatesItemWord, of: kotlin.collections.List<StewardWordsPredicatesItemOfItem>, means: String): Builder = Builder(word, of, means)
    }
}
