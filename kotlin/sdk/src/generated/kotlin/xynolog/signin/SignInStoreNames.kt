// Generated from protocol/specs/src/sign-in-store/names.json; do not edit.
// Regenerate: make generate (codegen/lib/sign_in/store_names.ml)

package xynolog.signin

/**
 * The store's file in the launcher's state home, beside its lock.
 */
public const val FILE_NAME: String = "tokens.json"

/**
 * The file every writer of the store locks, beside the store, from before its read until after its rename.
 */
internal const val LOCK_NAME: String = "tokens.lock"

/**
 * The high 32 bits of the offset of the first byte of the lock a Windows writer locks, whose low 32 bits are 0: far past anything a lock file holds, so a writer that locks the whole file holds it too.
 */
internal const val LOCK_OFFSET_HIGH: Long = 0x40000000
