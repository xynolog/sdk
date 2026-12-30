// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import xynolog.Generated

/** definitions/tables/steward/rules.ml: the rules by which the Steward asks for jobs, and what the words of them say. */
@Generated
@Serializable
public data class StewardRules(
    /** The rule the table states, in prose. */
    @SerialName("\$comment")
    public val comment: String,
    /** The words that the rules use and that are no facts, each after those it is made of. */
    public val definitions: kotlin.collections.List<StewardRulesDefinitionsItem>,
    public val rules: kotlin.collections.List<StewardRulesRulesItem>,
    /** After how many of a rule's jobs in a row have failed for a passing reason, of whatever things, the rule pauses. */
    public val pauseAfterCount: Long,
) {
    /** How Java makes a `StewardRules`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val comment: String,
        private val definitions: kotlin.collections.List<StewardRulesDefinitionsItem>,
        private val rules: kotlin.collections.List<StewardRulesRulesItem>,
        private val pauseAfterCount: Long,
    ) {
        public fun build(): StewardRules = StewardRules(comment = comment, definitions = definitions, rules = rules, pauseAfterCount = pauseAfterCount)
    }

    public companion object {
        /** A builder of a `StewardRules` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(comment: String, definitions: kotlin.collections.List<StewardRulesDefinitionsItem>, rules: kotlin.collections.List<StewardRulesRulesItem>, pauseAfterCount: Long): Builder = Builder(comment, definitions, rules, pauseAfterCount)
    }
}
