//! A service account's assertion of itself, held to
//! protocol/specs/src/session/client-assertion-cases.json.
//!
//! The table states the shape: the thumbprint a key is named by, and the
//! header and claims an assertion carries. The signature over them, and the
//! form a grant posts, are held in sign_in.rs, where a grant's assertion is
//! checked with the key's public half as an issuer checks it.

#[path = "../../sdk/tests/protocol/mod.rs"]
mod protocol;

use base64::Engine;
use base64::engine::general_purpose::URL_SAFE_NO_PAD;
use xynolog_http_transport::client_assertion::{claims, header, thumbprint};
use xynolog_protocol_data::{
    SessionClientAssertionCases, SessionClientAssertionCasesClaims,
    SessionClientAssertionCasesHeader, SessionClientAssertionCasesJwk,
};

fn table() -> SessionClientAssertionCases {
    let table = xynolog_protocol_data::session_client_assertion_cases(&protocol::root())
        .expect("the table reads as its type");
    assert!(
        !table.thumbprints.is_empty(),
        "the table's thumbprints are none"
    );
    assert!(!table.cases.is_empty(), "the table's cases are none");
    table
}

/// A case's public key: its modulus and its exponent, big-endian.
fn key_of(jwk: &SessionClientAssertionCasesJwk, why: &str) -> (Vec<u8>, Vec<u8>) {
    assert_eq!(jwk.kty, "RSA", "{why}: its key is not RSA");
    let number = |member: &str, encoded: &str| {
        URL_SAFE_NO_PAD
            .decode(encoded)
            .unwrap_or_else(|e| panic!("{why}: its {member} is not base64url: {e}"))
    };
    (number("n", &jwk.n), number("e", &jwk.e))
}

#[test]
fn a_key_is_named_by_its_thumbprint() {
    for case in table().thumbprints {
        let (n, e) = key_of(&case.jwk, &case.why);
        assert_eq!(thumbprint(&n, &e), case.thumbprint, "{}", case.why);
    }
}

#[test]
fn an_assertion_carries_the_header_and_claims_the_table_states() {
    for case in table().cases {
        let why = &case.why;
        let (n, e) = key_of(&case.jwk, why);
        let stated: SessionClientAssertionCasesHeader = serde_json::from_value(header(&n, &e))
            .unwrap_or_else(|error| panic!("{why}: its header is not the table's: {error}"));
        assert_eq!(stated, case.header, "{why}");
        let issued_at = u64::try_from(case.issued_at)
            .unwrap_or_else(|_| panic!("{why}: its issuedAt is not whole seconds"));
        let stated: SessionClientAssertionCasesClaims = serde_json::from_value(claims(
            &case.client_id,
            &case.token_endpoint,
            issued_at,
            &case.jti,
        ))
        .unwrap_or_else(|error| panic!("{why}: its claims are not the table's: {error}"));
        assert_eq!(stated, case.claims, "{why}");
    }
}
