// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

/** One part of the left side of a rule of the Steward's, or of a way for a word of the rules to be so: that a word is so of some variables, or that it is not. */
@Generated
@Serializable
public data class StewardRulePart(
    /** Stated where the word must not be so. */
    public val not: StewardRulePartNot? = null,
    /** A fact of definitions/tables/steward/words.ml, or a word that is defined. */
    public val word: String,
    /** Its variables, in order. */
    public val of: kotlin.collections.List<String>,
) {
    /** How Java makes a `StewardRulePart`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val word: String,
        private val of: kotlin.collections.List<String>,
    ) {
        private var not: StewardRulePartNot? = null

        public fun not(not: StewardRulePartNot?): Builder = apply { this.not = not }

        public fun build(): StewardRulePart = StewardRulePart(not = not, word = word, of = of)
    }

    public companion object {
        /** A builder of a `StewardRulePart` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(word: String, of: kotlin.collections.List<String>): Builder = Builder(word, of)
    }
}
