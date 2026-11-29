// Generated from protocol/specs/src/retry/rules.json; do not edit.
// Regenerate: make generate (codegen/lib/retry_rules/rust.ml)
/// The boot rule of retry/rules.json.
pub const BOOT: RetryRule = RetryRule {
    name: "boot",
    statuses: &[429, 503, 504],
    status_from: None,
    idempotent_methods: None,
    no_response: false,
};
/// The job rule of retry/rules.json.
pub const JOB: RetryRule = RetryRule {
    name: "job",
    statuses: &[408, 429],
    status_from: Some(500),
    idempotent_methods: None,
    no_response: false,
};
/// The transport rule of retry/rules.json.
pub const TRANSPORT: RetryRule = RetryRule {
    name: "transport",
    statuses: &[408, 413, 429, 500, 502, 503, 504],
    status_from: None,
    idempotent_methods: Some(&["GET", "HEAD", "PUT", "DELETE", "OPTIONS", "TRACE"]),
    no_response: false,
};
/// The refresh rule of retry/rules.json.
pub const REFRESH: RetryRule = RetryRule {
    name: "refresh",
    statuses: &[408, 429],
    status_from: Some(500),
    idempotent_methods: None,
    no_response: true,
};
/// Every rule of retry/rules.json.
pub const RETRY_RULES: [&RetryRule; 4] = [&BOOT, &JOB, &TRANSPORT, &REFRESH];
