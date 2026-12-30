//! A number a payload holds is written as every Xynolog SDK writes it,
//! whatever text it was read as: protocol/specs/src/json/number-cases.json.
//! Each case is run three times: its `read` as a `JobProgress`'s
//! `percentage`, a `number` member; as a setting of an `Instrument`, a
//! number that is one member of a union; and as a member a `Representation`
//! carries in its open extension (`rest`) without naming it. Each time the
//! frame's text is read as the transport reads a frame (JSON text, then the
//! type through `read_as`), made a payload as an emit makes one
//! (`bus::payload_of`) and written as the HTTP transport writes an emit's
//! body (`json_number::to_string`). What is written is held to the case's
//! `written`, byte for byte. A NaN or an infinity has no JSON text, so
//! writing one is refused (RFC 8785 § 3.2.2.3), whoever holds it, and a
//! signal that holds one returns the refusal and publishes nothing.

mod protocol;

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
use xynolog::types::{
    AnchorRect, BrowseClickEvent, Instrument, InstrumentSettingsValue, JobProgress, Representation,
};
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

/// Every case of the table whose `read`, in a payload between `before` and
/// `after`, is not written back as a `T` as its `written` in that place. A
/// payload's members are written in the order of their names.
fn every_case_written_back_as<T: Held + DeserializeOwned + serde::Serialize>(
    before: &str,
    after: &str,
) -> Vec<String> {
    let holding = |number: &str| format!("{before}{number}{after}");
    let cases = xynolog_protocol_data::json_number_cases(&protocol::root())
        .expect("the table reads as its type")
        .cases;
    assert!(!cases.is_empty(), "the table states no case");
    let mut failed = Vec::new();
    for case in &cases {
        let (why, read) = (&case.why, &case.read);
        let expected = holding(&case.written);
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
    let failed = every_case_written_back_as::<JobProgress>(r#"{"percentage":"#, "}");
    assert!(failed.is_empty(), "{}", failed.join("\n"));
}

#[test]
fn every_number_a_union_holds_is_written_as_the_table_says() {
    let failed = every_case_written_back_as::<Instrument>(
        r#"{"name":"a model","settings":{"temperature":"#,
        "}}",
    );
    assert!(failed.is_empty(), "{}", failed.join("\n"));
}

#[test]
fn every_number_an_open_member_carries_is_written_as_the_table_says() {
    let failed = every_case_written_back_as::<Representation>(
        r#"{"checksum":"9f86d081884c7d659a2feaa0c55ad015a3bf4f1b2b0b822cd15d6c15b0f00a08","mediaType":"text/plain","seen":"#,
        "}",
    );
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
        let set = Instrument {
            settings: Some(BTreeMap::from([(
                "temperature".to_owned(),
                InstrumentSettingsValue::Number(number),
            )])),
            ..Instrument::new("a model")
        };
        refused(&set, &format!("a setting of {number}"));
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
