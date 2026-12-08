// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import xynolog.Generated

/** definitions/tables/sign_in_store/names.ml: the names of the store's files in the state home, and where on its lock a Windows writer locks. */
@Generated
@Serializable
public data class SignInStoreNames(
    /** The rule the table states, in prose. */
    @SerialName("\$comment")
    public val comment: String,
    /** The store's name in the state home. */
    public val document: SignInStoreNamesDocument,
    /** The lock's name in the state home. */
    public val lock: SignInStoreNamesLock,
    /** The high 32 bits of the offset of the first byte a Windows writer locks (LockFileEx's OffsetHigh). */
    public val windowsLockOffsetHigh: SignInStoreNamesWindowsLockOffsetHigh,
    /** How many bytes a Windows writer locks, from that offset. */
    public val windowsLockLength: SignInStoreNamesWindowsLockLength,
) {
    /** How Java makes a `SignInStoreNames`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val comment: String,
        private val document: SignInStoreNamesDocument,
        private val lock: SignInStoreNamesLock,
        private val windowsLockOffsetHigh: SignInStoreNamesWindowsLockOffsetHigh,
        private val windowsLockLength: SignInStoreNamesWindowsLockLength,
    ) {
        public fun build(): SignInStoreNames = SignInStoreNames(comment = comment, document = document, lock = lock, windowsLockOffsetHigh = windowsLockOffsetHigh, windowsLockLength = windowsLockLength)
    }

    public companion object {
        /** A builder of a `SignInStoreNames` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(comment: String, document: SignInStoreNamesDocument, lock: SignInStoreNamesLock, windowsLockOffsetHigh: SignInStoreNamesWindowsLockOffsetHigh, windowsLockLength: SignInStoreNamesWindowsLockLength): Builder = Builder(comment, document, lock, windowsLockOffsetHigh, windowsLockLength)
    }
}
