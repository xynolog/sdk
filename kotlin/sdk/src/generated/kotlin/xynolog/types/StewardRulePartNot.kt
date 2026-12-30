// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.Serializable
import kotlinx.serialization.json.JsonPrimitive
import xynolog.Generated

/** Stated where the word must not be so. */
@Generated
@Serializable(with = StewardRulePartNot.Serializer::class)
public data object StewardRulePartNot {
    internal object Serializer : ConstantSerializer<StewardRulePartNot>(StewardRulePartNot, JsonPrimitive(true))
}
