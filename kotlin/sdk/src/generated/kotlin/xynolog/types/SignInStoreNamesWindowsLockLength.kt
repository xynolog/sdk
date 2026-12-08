// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

/** How many bytes a Windows writer locks, from that offset. */
@Generated
@Serializable
public data class SignInStoreNamesWindowsLockLength(
    public val value: Long,
    public val docs: String,
) {
    /** How Java makes a `SignInStoreNamesWindowsLockLength`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val value: Long,
        private val docs: String,
    ) {
        public fun build(): SignInStoreNamesWindowsLockLength = SignInStoreNamesWindowsLockLength(value = value, docs = docs)
    }

    public companion object {
        /** A builder of a `SignInStoreNamesWindowsLockLength` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(value: Long, docs: String): Builder = Builder(value, docs)
    }
}
