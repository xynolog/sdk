// Generated from protocol/specs/src/session/client-assertion-cases.json; do not edit.
// Regenerate: make generate (codegen/lib/client_assertion.ml)
/// The grant's client_assertion_type for an assertion that is a JWT.
pub const JWT_BEARER: &str = "urn:ietf:params:oauth:client-assertion-type:jwt-bearer";
/// How long after it is made an assertion is good for, in seconds.
pub const LIFETIME_SECONDS: u64 = 60;
