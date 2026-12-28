// Generated from protocol/specs/src/principals/roles.json; do not edit.
// Regenerate: make generate (codegen/lib/rust_types/rust_types.ml)
/// The claim that holds an account's roles.
pub const ROLES_CLAIM: &str = "roles";
/// Carried by the account of each of the knowledge base's own services, and by nobody's else: it marks a service's account.
pub const XYNOLOG_SERVICE_ROLE: &str = "xynolog-service";
/// The claim that marks an agent's account.
pub const KIND_CLAIM: &str = "kind";
/// What the kind claim holds on an agent's account.
pub const AGENT_KIND: &str = "agent";
