// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

@Generated
@Serializable
public data class InferenceProviderKeysProvidersValue(
    /** Whether it takes a key. `always`: it takes one, and a client of it is not made without one. `where-set`: it takes one where whoever runs its server set one, and a client of it is made with one or without. `never`: it takes none, and a client of it is made without one. */
    public val key: InferenceProviderKeysProvidersValueKey,
    /** What the provider is called where a service's words name it, as its makers write its name: no two providers are called one name. */
    public val called: String,
) {
    /** How Java makes a `InferenceProviderKeysProvidersValue`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val key: InferenceProviderKeysProvidersValueKey,
        private val called: String,
    ) {
        public fun build(): InferenceProviderKeysProvidersValue = InferenceProviderKeysProvidersValue(key = key, called = called)
    }

    public companion object {
        /** A builder of a `InferenceProviderKeysProvidersValue` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(key: InferenceProviderKeysProvidersValueKey, called: String): Builder = Builder(key, called)
    }
}
