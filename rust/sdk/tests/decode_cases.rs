//! What text a resource's bytes are is two tables, which every reader of a
//! resource's text runs. protocol/specs/src/text/decode-cases.json is written by hand:
//! what is said of a content type, of a label, of a byte-order mark, of
//! malformed UTF-8 and UTF-16, and of a media type whose text is not its
//! bytes. protocol/specs/src/text/encoding-cases.json is generated: every label of
//! the Encoding Standard, and every byte of each of its single-byte
//! encodings.
//!
//! A worker reads a resource's text with `browse.resource_content` and
//! counts its offsets in what that gives, so each case is read through a
//! client, from bytes its content transport serves with the case's content
//! type. The client reads with `resources::decode_representation`, which
//! refuses a media type whose text is not its bytes as it refuses a charset
//! it does not decode: a case of either is a refusal that names what the
//! case says it names. This crate's tests have the `charsets` feature, with
//! which the reader is `encoding_rs`: the Encoding Standard as Firefox has
//! it. So this run is also the check of the generated table, which is made
//! from another implementation, against that one.

mod protocol;

use xynolog::client::ClientTiming;
use xynolog::errors::{TransportErrorCode, XynologError};
use xynolog::media_types::{TextSource, text_source_of};
use xynolog::prelude::*;
use xynolog::testing::{InMemoryContent, TestClientOptions, as_id, create_test_client};
use xynolog::types::{Binary, ResourceRepresentation};
use xynolog_protocol_data::{TextDecodeCasesCasesItem, TextEncodingCasesCasesItem};

/// Bytes written in hexadecimal, two digits to a byte.
fn bytes_of(hexadecimal: &str) -> Vec<u8> {
    hexadecimal
        .split_whitespace()
        .map(|byte| {
            assert_eq!(byte.len(), 2, "{byte} is not two digits");
            u8::from_str_radix(byte, 16).unwrap_or_else(|_| panic!("{byte} is not a byte"))
        })
        .collect()
}

/// What a client reads of some bytes, served with a content type.
async fn read(content_type: &str, bytes: Vec<u8>) -> Result<String, XynologError> {
    let resource_id = as_id("res-1");
    let content = InMemoryContent::new();
    content.seed(
        &resource_id,
        ResourceRepresentation {
            data: Binary(bytes.into()),
            content_type: content_type.to_owned(),
        },
    );
    let test = create_test_client(TestClientOptions {
        content: Some(content),
        ..TestClientOptions::new(ClientTiming::default())
    });
    test.client.browse.resource_content(&resource_id).await
}

/// What is wrong with an answer that should be this text, if anything is.
fn is_text(answer: Result<String, XynologError>, text: &str) -> Option<String> {
    match answer {
        Ok(read) if read == text => None,
        Ok(read) => Some(format!("read as {read:?}, which should be {text:?}")),
        Err(refusal) => Some(format!("refused, which should be {text:?}: {refusal}")),
    }
}

/// What is wrong with an answer that should be a refusal, if anything is: a
/// transport's failure, which names what the case says is refused, a
/// charset's label or a media type.
fn is_refused(answer: Result<String, XynologError>, label: &str) -> Option<String> {
    match answer {
        Err(XynologError::Transport(refusal)) if refusal.code != TransportErrorCode::Error => {
            Some(format!("refused as {:?}", refusal.code))
        }
        Err(XynologError::Transport(refusal)) if !refusal.message.contains(label) => Some(format!(
            "the refusal does not name {label}: {}",
            refusal.message
        )),
        Err(XynologError::Transport(_)) => None,
        Err(other) => Some(format!("failed as something else: {other}")),
        Ok(read) => Some(format!("read as {read:?}, which should be refused")),
    }
}

/// Every fault a run found, said together: a table is run whole.
fn none(faults: &[String]) {
    assert!(
        faults.is_empty(),
        "{} of the table's cases are not kept:\n{}",
        faults.len(),
        faults.join("\n")
    );
}

#[tokio::test(start_paused = true)]
async fn a_resources_bytes_are_the_text_each_case_states() {
    let table = xynolog_protocol_data::text_decode_cases(&protocol::root())
        .expect("the table reads as its type");
    let cases = table.cases;
    assert!(cases.len() >= 90, "the table has {} cases", cases.len());
    let (mut texts, mut charsets, mut media_types) = (0, 0, 0);
    let mut faults = Vec::new();
    for case in cases {
        let (why, fault) = match case {
            TextDecodeCasesCasesItem::Text(case) => {
                texts += 1;
                let answer = read(&case.content_type, bytes_of(&case.bytes)).await;
                (case.why, is_text(answer, &case.text))
            }
            // A refusal is of a charset where the media type is one whose
            // bytes are its text, and of the media type where it is not.
            TextDecodeCasesCasesItem::Refused(case) => {
                if text_source_of(&case.content_type) == TextSource::Decode {
                    charsets += 1;
                } else {
                    media_types += 1;
                }
                let answer = read(&case.content_type, bytes_of(&case.bytes)).await;
                (case.why, is_refused(answer, &case.refused))
            }
        };
        faults.extend(fault.map(|fault| format!("{why}: {fault}")));
    }
    assert!(
        texts > 0 && charsets > 0 && media_types > 0,
        "the table has no case of a text, of a refused charset, or of a refused media type"
    );
    none(&faults);
}

#[tokio::test(start_paused = true)]
async fn every_label_of_the_standard_names_its_encoding_and_every_byte_is_its_character() {
    let table = xynolog_protocol_data::text_encoding_cases(&protocol::root())
        .expect("the table reads as its type");
    let every_byte: Vec<u8> = (0..=255).collect();
    let (mut single_byte, mut probed, mut refusals) = (0, 0, 0);
    let mut faults = Vec::new();
    for case in table.cases {
        let (encoding, labels) = match &case {
            TextEncodingCasesCasesItem::EveryByte(case) => (&case.encoding, &case.labels),
            TextEncodingCasesCasesItem::Bytes(case) => (&case.encoding, &case.labels),
            TextEncodingCasesCasesItem::Refused(case) => (&case.encoding, &case.labels),
        };
        assert!(
            labels.contains(encoding),
            "{encoding} is not among its own labels"
        );
        for label in labels {
            let content_type = format!("text/plain; charset={label}");
            let fault = match &case {
                TextEncodingCasesCasesItem::EveryByte(case) => {
                    single_byte += 1;
                    is_text(
                        read(&content_type, every_byte.clone()).await,
                        &case.every_byte,
                    )
                }
                TextEncodingCasesCasesItem::Bytes(case) => {
                    probed += 1;
                    is_text(read(&content_type, bytes_of(&case.bytes)).await, &case.text)
                }
                TextEncodingCasesCasesItem::Refused(_) => {
                    refusals += 1;
                    is_refused(read(&content_type, every_byte.clone()).await, label)
                }
            };
            faults.extend(fault.map(|fault| format!("{encoding}, as {label}: {fault}")));
        }
    }
    assert!(
        single_byte > 0 && probed > 0 && refusals > 0,
        "the table lacks a kind of case"
    );
    none(&faults);
}
