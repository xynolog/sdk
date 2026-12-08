// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

/** The lock's name in the state home. */
@Generated
@Serializable
public data class SignInStoreNamesLock(
    /** The name: lowercase letters and hyphens, then `.lock`. */
    public val value: String,
    public val docs: String,
) {
    /** How Java makes a `SignInStoreNamesLock`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val value: String,
        private val docs: String,
    ) {
        public fun build(): SignInStoreNamesLock = SignInStoreNamesLock(value = value, docs = docs)
    }

    public companion object {
        /** A builder of a `SignInStoreNamesLock` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(value: String, docs: String): Builder = Builder(value, docs)
    }
}
