// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import xynolog.Generated

/** definitions/tables/inference/provider_keys.ml: which inference providers take a key, and what each is called. */
@Generated
@Serializable
public data class InferenceProviderKeys(
    /** The rule the table states, in prose. */
    @SerialName("\$comment")
    public val comment: String,
    /** Each provider, by its name (InferenceProvider): every provider, and no other. */
    public val providers: kotlin.collections.Map<InferenceProvider, InferenceProviderKeysProvidersValue>,
) {
    /** How Java makes a `InferenceProviderKeys`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val comment: String,
        private val providers: kotlin.collections.Map<InferenceProvider, InferenceProviderKeysProvidersValue>,
    ) {
        public fun build(): InferenceProviderKeys = InferenceProviderKeys(comment = comment, providers = providers)
    }

    public companion object {
        /** A builder of a `InferenceProviderKeys` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(comment: String, providers: kotlin.collections.Map<InferenceProvider, InferenceProviderKeysProvidersValue>): Builder = Builder(comment, providers)
    }
}
