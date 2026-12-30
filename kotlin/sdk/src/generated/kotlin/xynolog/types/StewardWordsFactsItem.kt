// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

@Generated
@Serializable
public data class StewardWordsFactsItem(
    public val word: StewardWordsFactsItemWord,
    /** What each of its variables stands for, in order. */
    public val of: kotlin.collections.List<StewardWordsFactsItemOfItem>,
    /** What it says, of the variables `r`, a resource, and `c`, a content. */
    public val means: String,
    /** The kind of job that makes it so, of the same variables. Absent where no job does. */
    public val madeBy: StewardWordsFactsItemMadeBy? = null,
) {
    /** How Java makes a `StewardWordsFactsItem`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val word: StewardWordsFactsItemWord,
        private val of: kotlin.collections.List<StewardWordsFactsItemOfItem>,
        private val means: String,
    ) {
        private var madeBy: StewardWordsFactsItemMadeBy? = null

        public fun madeBy(madeBy: StewardWordsFactsItemMadeBy?): Builder = apply { this.madeBy = madeBy }

        public fun build(): StewardWordsFactsItem = StewardWordsFactsItem(word = word, of = of, means = means, madeBy = madeBy)
    }

    public companion object {
        /** A builder of a `StewardWordsFactsItem` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(word: StewardWordsFactsItemWord, of: kotlin.collections.List<StewardWordsFactsItemOfItem>, means: String): Builder = Builder(word, of, means)
    }
}
