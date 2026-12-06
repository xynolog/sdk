// Code generated from protocol/specs/src/sign-in-store/names.json — DO NOT EDIT.
//
// Regenerate: make generate (codegen/lib/sign_in/store_names.ml)

package xynolog

// SignInFile: The store's file in the launcher's state home, beside its lock.
const SignInFile = "tokens.json"

// signInLock: The file every writer of the store locks, beside the store,
// from before its read until after its rename.
const signInLock = "tokens.lock"

// signInLockOffsetHigh: The high 32 bits of the offset of the first byte of
// the lock a Windows writer locks, whose low 32 bits are 0: far past anything
// a lock file holds, so a writer that locks the whole file holds it too.
const signInLockOffsetHigh = 0x40000000
