// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

/** The high 32 bits of the offset of the first byte a Windows writer locks (LockFileEx's OffsetHigh). */
@Generated
@Serializable
public data class SignInStoreNamesWindowsLockOffsetHigh(
    public val value: Long,
    public val docs: String,
) {
    /** How Java makes a `SignInStoreNamesWindowsLockOffsetHigh`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val value: Long,
        private val docs: String,
    ) {
        public fun build(): SignInStoreNamesWindowsLockOffsetHigh = SignInStoreNamesWindowsLockOffsetHigh(value = value, docs = docs)
    }

    public companion object {
        /** A builder of a `SignInStoreNamesWindowsLockOffsetHigh` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(value: Long, docs: String): Builder = Builder(value, docs)
    }
}
