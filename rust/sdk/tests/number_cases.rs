//! A number a payload holds is written as every Xynolog SDK writes it,
//! whatever text it was read as: protocol/specs/src/json/number-cases.json.
//! Each case is run twice: its `read` as a `JobProgress`'s `percentage`, a
//! `number` member, and as a member an `AgentSoftware` carries in its open
//! extension (`rest`) without naming it. Each time the frame's text is read
//! as the transport reads a frame (JSON text, then the type through
//! `read_as`), made a payload as an emit makes one (`bus::payload_of`) and
//! written as the HTTP transport writes an emit's body
//! (`json_number::to_string`). What is written is held to the case's
//! `written`, byte for byte. A NaN or an infinity has no JSON text, so
//! writing one is refused (RFC 8785 § 3.2.2.3), whoever holds it, and a
//! signal that holds one returns the refusal and publishes nothing.

use serde::de::DeserializeOwned;
use serde_json::Value;
use std::collections::BTreeMap;
use xynolog::bus::payload_of;
use xynolog::channels::BrowseClick;
use xynolog::client::ClientTiming;
use xynolog::errors::{TransportErrorCode, XynologError};
use xynolog::json_number::to_string;
use xynolog::prelude::*;
use xynolog::testing::{TestClientOptions, as_id, create_test_client};
use xynolog::types::{AgentSoftware, AnchorRect, BrowseClickEvent, JobProgress};
use xynolog::{Held, read_as};

/// `text`, a frame's payload, read as a `T` and written back.
fn written_back<T: Held + DeserializeOwned + serde::Serialize>(
    text: &str,
) -> Result<String, String> {
    let value: Value = serde_json::from_str(text).map_err(|error| error.to_string())?;
    let read: T = read_as(value)?;
    let payload = payload_of(&read).map_err(|error| error.to_string())?;
    to_string(&payload).map_err(|error| error.to_string())
}

/// Every case of the table whose `read`, the last member of a payload that
/// opens with `opening`, is not written back as a `T` as its `written` in
/// that place.
fn every_case_written_back_as<T: Held + DeserializeOwned + serde::Serialize>(
    opening: &str,
) -> Vec<String> {
    let holding = |number: &str| format!("{opening}{number}}}");
    let table: Value = serde_json::from_str(include_str!("../specs/json/number-cases.json"))
        .expect("the table is JSON");
    let cases = table["cases"].as_array().expect("the table has cases");
    assert!(!cases.is_empty(), "number-cases.json states no case");
    let mut failed = Vec::new();
    for case in cases {
        let why = case["why"].as_str().expect("a case says why");
        let read = case["read"].as_str().expect("a case states what is read");
        let written = case["written"]
            .as_str()
            .expect("a case states what is written");
        let expected = holding(written);
        match written_back::<T>(&holding(read)) {
            Ok(back) if back == expected => {}
            Ok(back) => failed.push(format!("{why}: {read} was written {back}, not {expected}")),
            Err(error) => failed.push(format!("{why}: {read} was refused: {error}")),
        }
    }
    failed
}

#[test]
fn every_number_is_written_as_the_table_says() {
    let failed = every_case_written_back_as::<JobProgress>(r#"{"percentage":"#);
    assert!(failed.is_empty(), "{}", failed.join("\n"));
}

#[test]
fn every_number_an_open_member_carries_is_written_as_the_table_says() {
    let failed = every_case_written_back_as::<AgentSoftware>(r#"{"@type":"Software","carried":"#);
    assert!(failed.is_empty(), "{}", failed.join("\n"));
}

const NO_JSON_TEXT: [f64; 3] = [f64::NAN, f64::INFINITY, f64::NEG_INFINITY];

/// `payload` is refused as an emit refuses a payload that does not
/// serialize, and as the HTTP transport refuses to write it.
fn refused(payload: &impl serde::Serialize, why: &str) {
    let emitted = payload_of(payload).expect_err(why);
    assert_eq!(emitted.code, TransportErrorCode::Error, "{why}");
    assert!(
        emitted.message.contains("is no JSON number"),
        "{why}: {}",
        emitted.message
    );
    to_string(payload).expect_err(why);
}

#[test]
fn a_number_member_with_no_json_text_is_refused() {
    for number in NO_JSON_TEXT {
        refused(&JobProgress::new(number), &format!("percentage {number}"));
    }
}

#[test]
fn a_callers_own_number_with_no_json_text_is_refused_at_any_depth() {
    for number in NO_JSON_TEXT {
        refused(&BTreeMap::from([("ratio", number)]), &format!("{number}"));
        refused(
            &BTreeMap::from([("ratio", number as f32)]),
            &format!("{number} as f32"),
        );
        refused(
            &BTreeMap::from([("ratios", vec![Some(0.5), Some(number)])]),
            &format!("{number} in a list"),
        );
    }
}

#[tokio::test]
async fn a_signal_holding_a_number_with_no_json_text_returns_the_refusal_and_publishes_nothing() {
    let client = create_test_client(TestClientOptions::new(ClientTiming::default())).client;
    let mut clicks = client.bus().stream::<BrowseClick>();
    for number in NO_JSON_TEXT {
        let anchor_rect = AnchorRect {
            x: number,
            y: 0.0,
            width: 1.0,
            height: 1.0,
            top: 0.0,
            right: 1.0,
            bottom: 1.0,
            left: 0.0,
        };
        let refusal = client
            .browse
            .click(&as_id("ann-1"), Some(anchor_rect))
            .expect_err(&format!("a click at {number}"));
        match refusal {
            XynologError::Transport(refusal) => {
                assert_eq!(refusal.code, TransportErrorCode::Error, "{number}");
                assert!(
                    refusal.message.contains("is no JSON number"),
                    "{number}: {}",
                    refusal.message
                );
            }
            other => panic!("a click at {number} was refused with {other}"),
        }
    }
    client
        .browse
        .click(&as_id("ann-2"), None)
        .expect("a click with no rectangle is written");
    let first = clicks
        .next()
        .await
        .expect("a click is published")
        .expect("a click is read");
    assert_eq!(
        first.payload,
        BrowseClickEvent {
            anchor_rect: None,
            annotation_id: as_id("ann-2"),
        },
        "a refused click was published"
    );
}
