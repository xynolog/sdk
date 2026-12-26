//! How a client holds a session is one table, protocol/specs/src/session/cases.json,
//! which every SDK that holds a session runs: here through this crate's
//! refresh schedule and its reading of a token's expiry.

mod protocol;

use base64::Engine;
use base64::engine::general_purpose::URL_SAFE_NO_PAD;
use std::time::{Duration, UNIX_EPOCH};
use xynolog::session::{refresh_delay, token_expiry};
use xynolog_protocol_data::{SessionCases, SessionCasesClaims};

fn table() -> SessionCases {
    xynolog_protocol_data::session_cases(&protocol::root()).expect("the table reads as its type")
}

/// A JWT carrying `claims`. Unsigned: nothing here verifies one.
fn token_of(claims: &SessionCasesClaims) -> String {
    format!(
        "{}.{}.signature",
        URL_SAFE_NO_PAD.encode(r#"{"alg":"none"}"#),
        URL_SAFE_NO_PAD.encode(serde_json::to_string(claims).expect("claims are JSON"))
    )
}

#[test]
fn refresh_schedule() {
    let rows = table().refresh_schedule;
    assert!(!rows.is_empty(), "the table has no schedule rows");
    for row in &rows {
        let token = match (&row.token, &row.claims) {
            (Some(token), _) => token.clone(),
            (None, Some(claims)) => token_of(claims),
            (None, None) => panic!("{}: the row states no token and no claims", row.why),
        };
        let now = UNIX_EPOCH + Duration::from_secs(u64::try_from(row.now).expect("now"));
        assert_eq!(
            refresh_delay(&token, now).map(|delay| delay.as_millis() as u64),
            row.delay
                .map(|seconds| u64::try_from(seconds).expect("a delay") * 1000),
            "{}",
            row.why
        );
    }
}

#[test]
fn expiry() {
    let rows = table().token_expiry;
    assert!(!rows.is_empty(), "the table has no expiry rows");
    for row in &rows {
        let read = token_expiry(&row.token).map(|at| {
            at.duration_since(UNIX_EPOCH)
                .expect("after the epoch")
                .as_secs()
        });
        assert_eq!(
            read,
            row.exp.map(|exp| u64::try_from(exp).expect("an expiry")),
            "{}",
            row.why
        );
    }
}
