//! A `number` member is written as every Xynolog SDK writes it, whatever text
//! it was read as: protocol/specs/src/json/number-cases.json. Each case's
//! `read` is a `JobProgress`'s `percentage` as a frame's text carries it,
//! read as the transport reads a frame (JSON text, then the type through
//! `read_as`), made a payload as an emit makes one (`bus::payload_of`) and
//! written as the HTTP transport writes an emit's body
//! (`json_number::to_string`). What is written is held to the case's
//! `written`, byte for byte. A NaN or an infinity has no JSON text, so
//! writing one is refused (RFC 8785 § 3.2.2.3), whoever holds it.

use serde_json::Value;
use std::collections::BTreeMap;
use xynolog::bus::payload_of;
use xynolog::errors::TransportErrorCode;
use xynolog::json_number::to_string;
use xynolog::read_as;
use xynolog::types::JobProgress;

/// `read`, a JSON number's text, as the `percentage` of a payload read and
/// written back.
fn written_back(read: &str) -> Result<String, String> {
    let text = format!(r#"{{"percentage":{read}}}"#);
    let value: Value = serde_json::from_str(&text).map_err(|error| error.to_string())?;
    let progress: JobProgress = read_as(value)?;
    let payload = payload_of(&progress).map_err(|error| error.to_string())?;
    to_string(&payload).map_err(|error| error.to_string())
}

#[test]
fn every_number_is_written_as_the_table_says() {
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
        let expected = format!(r#"{{"percentage":{written}}}"#);
        match written_back(read) {
            Ok(back) if back == expected => {}
            Ok(back) => failed.push(format!("{why}: {read} was written {back}, not {expected}")),
            Err(error) => failed.push(format!("{why}: {read} was refused: {error}")),
        }
    }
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
