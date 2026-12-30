// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

/** One word that is no fact, and the ways for it to be so. It is made of facts, and of the words that are defined before it. */
@Generated
@Serializable
public data class StewardRulesDefinitionsItem(
    /** What it is called. No fact and no other word is called so. */
    public val word: String,
    /** Its variables, in order. */
    public val of: kotlin.collections.List<String>,
    /** It is so where all of `where` is so in one of these, of whatever its variables stand for, and nowhere else. */
    public val ways: kotlin.collections.List<StewardRulesDefinitionsItemWaysItem>,
) {
    /** How Java makes a `StewardRulesDefinitionsItem`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val word: String,
        private val of: kotlin.collections.List<String>,
        private val ways: kotlin.collections.List<StewardRulesDefinitionsItemWaysItem>,
    ) {
        public fun build(): StewardRulesDefinitionsItem = StewardRulesDefinitionsItem(word = word, of = of, ways = ways)
    }

    public companion object {
        /** A builder of a `StewardRulesDefinitionsItem` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(word: String, of: kotlin.collections.List<String>, ways: kotlin.collections.List<StewardRulesDefinitionsItemWaysItem>): Builder = Builder(word, of, ways)
    }
}
