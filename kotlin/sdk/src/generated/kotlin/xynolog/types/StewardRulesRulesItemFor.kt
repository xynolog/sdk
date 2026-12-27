// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)
@file:OptIn(kotlinx.serialization.ExperimentalSerializationApi::class)

package xynolog.types

import kotlinx.serialization.EncodeDefault
import kotlinx.serialization.Serializable
import xynolog.Generated

/** Whom the job is for. */
@Generated
@Serializable
public data class StewardRulesRulesItemFor(
    @EncodeDefault
    public val word: StewardRulesRulesItemForWord = StewardRulesRulesItemForWord.Creator,
    /** Its variables, in order. */
    public val of: kotlin.collections.List<String>,
) {
    /** How Java makes a `StewardRulesRulesItemFor`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val of: kotlin.collections.List<String>,
    ) {
        public fun build(): StewardRulesRulesItemFor = StewardRulesRulesItemFor(of = of)
    }

    public companion object {
        /** A builder of a `StewardRulesRulesItemFor` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(of: kotlin.collections.List<String>): Builder = Builder(of)
    }
}
