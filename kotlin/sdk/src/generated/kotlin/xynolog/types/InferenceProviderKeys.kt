// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import xynolog.Generated

/** definitions/tables/inference/provider_keys.ml: which inference providers take a key. */
@Generated
@Serializable
public data class InferenceProviderKeys(
    /** The rule the table states, in prose. */
    @SerialName("\$comment")
    public val comment: String,
    /** Whether each provider takes a key, by its name (InferenceProvider): every provider, and no other. `always`: it takes one, and a client of it is not made without one. `where-set`: it takes one where whoever runs its server set one, and a client of it is made with one or without. `never`: it takes none, and a client of it is made without one. */
    public val providers: kotlin.collections.Map<String, InferenceProviderKeysProvidersValue>,
) {
    /** How Java makes a `InferenceProviderKeys`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val comment: String,
        private val providers: kotlin.collections.Map<String, InferenceProviderKeysProvidersValue>,
    ) {
        public fun build(): InferenceProviderKeys = InferenceProviderKeys(comment = comment, providers = providers)
    }

    public companion object {
        /** A builder of a `InferenceProviderKeys` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(comment: String, providers: kotlin.collections.Map<String, InferenceProviderKeysProvidersValue>): Builder = Builder(comment, providers)
    }
}
