// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

/** What must be so in each case. */
@Generated
@Serializable
public data class StewardRulesRulesItemHolds(
    /** A fact of definitions/tables/steward/words.ml, or a word that is defined. */
    public val word: String,
    /** Its variables, in order. */
    public val of: kotlin.collections.List<String>,
) {
    /** How Java makes a `StewardRulesRulesItemHolds`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val word: String,
        private val of: kotlin.collections.List<String>,
    ) {
        public fun build(): StewardRulesRulesItemHolds = StewardRulesRulesItemHolds(word = word, of = of)
    }

    public companion object {
        /** A builder of a `StewardRulesRulesItemHolds` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(word: String, of: kotlin.collections.List<String>): Builder = Builder(word, of)
    }
}
