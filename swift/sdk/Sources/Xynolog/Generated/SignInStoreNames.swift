// Generated from protocol/specs/src/sign-in-store/names.json; do not edit.
// Regenerate: make generate (codegen/lib/sign_in/store_names.ml)
import Foundation

/// The store's file in the launcher's state home, beside its lock.
public let signInFileName = "tokens.json"

/// The file every writer of the store locks, beside the store, from before its read until after its
/// rename.
public let signInLockName = "tokens.lock"
