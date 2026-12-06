// Generated from protocol/specs/src/sign-in-store/names.json; do not edit.
// Regenerate: make generate (codegen/lib/sign_in/store_names.ml)
/// The store's file in the launcher's state home, beside its lock.
pub const FILE_NAME: &str = "tokens.json";
/// The file every writer of the store locks, beside the store, from before its read until after its rename.
pub const LOCK_NAME: &str = "tokens.lock";
