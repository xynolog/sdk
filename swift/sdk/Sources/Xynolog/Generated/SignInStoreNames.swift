// Generated from protocol/specs/src/sign-in-store/names.json; do not edit.
// Regenerate: make generate (codegen/lib/sign_in/store_names.ml)
import Foundation

/// The file every writer of the store locks, beside the store, from before its read until after its
/// rename.
public let signInLockName = "tokens.lock"
