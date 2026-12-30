// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

@Generated
@Serializable
public data class StewardRulesDefinitionsItemWaysItem(
    /** What this way is called. */
    public val name: String,
    /** All of these are so. Each is of variables that the word is of. */
    public val where: kotlin.collections.List<StewardRulePart>,
) {
    /** How Java makes a `StewardRulesDefinitionsItemWaysItem`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val name: String,
        private val where: kotlin.collections.List<StewardRulePart>,
    ) {
        public fun build(): StewardRulesDefinitionsItemWaysItem = StewardRulesDefinitionsItemWaysItem(name = name, where = where)
    }

    public companion object {
        /** A builder of a `StewardRulesDefinitionsItemWaysItem` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(name: String, where: kotlin.collections.List<StewardRulePart>): Builder = Builder(name, where)
    }
}
