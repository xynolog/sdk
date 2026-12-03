//! The text a Binary is held as in JSON is one table,
//! protocol/specs/src/json/binary-cases.json. Each case's text is the data of
//! a ResourceRepresentation read as the SDK reads one: a case with bytes is
//! read as them, and one without is refused, its data malformed. Each case's
//! bytes are written as its text.

use serde_json::{Value, json};
use xynolog::json_number::to_string;
use xynolog::read_as;
use xynolog::types::{Binary, Fault, FrameRefusalReason, ResourceRepresentation};

/// The bytes a case states in hexadecimal, two digits to a byte.
fn bytes_of(hexadecimal: &str) -> Vec<u8> {
    hexadecimal
        .split_whitespace()
        .map(|digits| u8::from_str_radix(digits, 16).expect("a case's byte is hexadecimal"))
        .collect()
}

#[test]
fn binary_cases() {
    let table: Value = serde_json::from_str(include_str!("../specs/json/binary-cases.json"))
        .expect("the table is JSON");
    let cases = table["cases"].as_array().expect("the table has cases");
    assert!(!cases.is_empty(), "binary-cases.json states no case");
    for case in cases {
        let why = case["why"].as_str().expect("a case says why");
        let text = case["text"].as_str().expect("a case states its text");
        let read = read_as::<ResourceRepresentation>(
            json!({"data": text, "contentType": "application/octet-stream"}),
        );
        let Some(stated) = case["bytes"].as_str() else {
            let malformed = Fault {
                member: "data".to_owned(),
                reason: FrameRefusalReason::Malformed,
            };
            assert_eq!(read.err(), Some(malformed.to_string()), "{why}: {text:?}");
            continue;
        };
        let bytes = bytes_of(stated);
        let representation =
            read.unwrap_or_else(|refused| panic!("{why}: {text:?} is refused: {refused}"));
        assert_eq!(
            representation.data.0.as_ref(),
            bytes.as_slice(),
            "{why}: {text:?}"
        );
        let written: Value = serde_json::from_str(
            &to_string(&ResourceRepresentation {
                data: Binary(bytes.clone().into()),
                content_type: "application/octet-stream".to_owned(),
            })
            .expect("the representation is written"),
        )
        .expect("what is written is JSON");
        assert_eq!(written["data"], json!(text), "{why}: {bytes:02x?}");
    }
}
