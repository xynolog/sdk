// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import xynolog.Generated

/** Whether it takes a key. `always`: it takes one, and a client of it is not made without one. `where-set`: it takes one where whoever runs its server set one, and a client of it is made with one or without. `never`: it takes none, and a client of it is made without one. */
@Generated
@Serializable
public enum class InferenceProviderKeysProvidersValueKey(
    /** The value as the wire spells it. */
    public val value: String,
) {
    @SerialName("always")
    Always("always"),

    @SerialName("where-set")
    WhereSet("where-set"),

    @SerialName("never")
    Never("never"),
}
