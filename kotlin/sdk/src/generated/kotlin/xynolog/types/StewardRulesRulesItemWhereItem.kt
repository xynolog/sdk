// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

@Generated
@Serializable
public data class StewardRulesRulesItemWhereItem(
    /** Stated where the word must not be so. */
    public val not: StewardRulesRulesItemWhereItemNot? = null,
    public val word: StewardRulesRulesItemWhereItemWord,
    /** Its variables, in order. */
    public val of: kotlin.collections.List<String>,
) {
    /** How Java makes a `StewardRulesRulesItemWhereItem`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val word: StewardRulesRulesItemWhereItemWord,
        private val of: kotlin.collections.List<String>,
    ) {
        private var not: StewardRulesRulesItemWhereItemNot? = null

        public fun not(not: StewardRulesRulesItemWhereItemNot?): Builder = apply { this.not = not }

        public fun build(): StewardRulesRulesItemWhereItem = StewardRulesRulesItemWhereItem(not = not, word = word, of = of)
    }

    public companion object {
        /** A builder of a `StewardRulesRulesItemWhereItem` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(word: StewardRulesRulesItemWhereItemWord, of: kotlin.collections.List<String>): Builder = Builder(word, of)
    }
}
