//! A resource's anchored text, unpacked, quoted from, and told by a
//! description: the three tables every SDK that has the rule keeps to.

mod protocol;

use serde_json::Value;
use xynolog::anchored_text::{anchored_text_checksum, text_under, unpack_anchored_text};
use xynolog::errors::{SpanRefusal, TransportErrorCode};
use xynolog::types::{AnchoredText, PdfCoordinate, ResourceDescriptor};
use xynolog_protocol_data::{
    AnnotationsTextUnderCasesCasesItem, TextAnchoredTextCasesCasesItem, TextUnpackCasesCasesItem,
};

// ── The bytes, unpacked ─────────────────────────────────────────────────

#[test]
fn unpack_cases() {
    let table = xynolog_protocol_data::text_unpack_cases(&protocol::root())
        .expect("the table reads as its type");
    let (mut unpacked, mut refused) = (0, 0);
    for case in &table.cases {
        match case {
            TextUnpackCasesCasesItem::Unpacked(case) => {
                let read = unpack_anchored_text(case.packed.as_bytes())
                    .unwrap_or_else(|refused| panic!("{}: {refused}", case.why));
                let stated = serde_json::from_value(case.unpacked.clone())
                    .unwrap_or_else(|wrong| panic!("{}: {wrong}", case.why));
                assert_eq!(read, stated, "{}", case.why);
                // What the file does not say is absent from what is written.
                let written = serde_json::to_value(&read).expect("it is written");
                assert_eq!(members(&written), members(&case.unpacked), "{}", case.why);
                unpacked += 1;
            }
            TextUnpackCasesCasesItem::Refused(case) => {
                let refusal = unpack_anchored_text(case.packed.as_bytes())
                    .expect_err(&format!("{} is unpacked", case.why));
                assert_eq!(refusal.code, TransportErrorCode::Error, "{}", case.why);
                refused += 1;
            }
        }
    }
    assert!(
        unpacked > 0 && refused > 0,
        "the table has cases of one answer"
    );
}

/// The names of what an object states.
fn members(of: &Value) -> Vec<&String> {
    let mut names: Vec<&String> = of.as_object().expect("an object").keys().collect();
    names.sort();
    names
}

// ── The text under a rectangle ──────────────────────────────────────────

#[test]
fn text_under_cases() {
    let table = xynolog_protocol_data::annotations_text_under_cases(&protocol::root())
        .expect("the table reads as its type");
    let (mut answered, mut refused) = (0, 0);
    for case in &table.cases {
        let (why, anchored, rect) = match case {
            AnnotationsTextUnderCasesCasesItem::Answered(case) => {
                (&case.why, &case.anchored, &case.rect)
            }
            AnnotationsTextUnderCasesCasesItem::Refused(case) => {
                (&case.why, &case.anchored, &case.rect)
            }
        };
        let anchored: AnchoredText = serde_json::from_value(anchored.clone())
            .unwrap_or_else(|wrong| panic!("{why}: {wrong}"));
        let rectangle = PdfCoordinate {
            page: rect.page.try_into().expect("a page"),
            x: rect.x,
            y: rect.y,
            width: rect.width,
            height: rect.height,
        };
        let under = text_under(&anchored, &rectangle);
        match case {
            AnnotationsTextUnderCasesCasesItem::Answered(case) => {
                assert_eq!(under.as_ref(), Ok(&case.under), "{why}");
                answered += 1;
            }
            AnnotationsTextUnderCasesCasesItem::Refused(case) => {
                let named = under.expect_err(&format!("{why}: it is answered"));
                assert_eq!(named, SpanRefusal::ItemOutOfRange, "{why}");
                assert_eq!(named.as_str(), case.refused, "{why}");
                refused += 1;
            }
        }
    }
    assert!(
        answered > 0 && refused > 0,
        "the table has cases of one answer"
    );
}

// ── Which of a resource's files it is ───────────────────────────────────

#[test]
fn anchored_text_cases() {
    let table = xynolog_protocol_data::text_anchored_text_cases(&protocol::root())
        .expect("the table reads as its type");
    let resource = |described: &Value| {
        serde_json::from_value::<ResourceDescriptor>(described.clone()).expect("a description")
    };
    let (mut taken, mut absent) = (0, 0);
    for case in table.cases {
        match case {
            TextAnchoredTextCasesCasesItem::Taken(case) => {
                assert_eq!(
                    anchored_text_checksum(&resource(&case.resource)),
                    Ok(case.taken.as_str()),
                    "{}",
                    case.why
                );
                taken += 1;
            }
            TextAnchoredTextCasesCasesItem::Absent(case) => {
                let none = anchored_text_checksum(&resource(&case.resource))
                    .expect_err(&format!("{}: one is taken", case.why));
                assert_eq!(none.as_str(), case.absent.as_str(), "{}", case.why);
                absent += 1;
            }
        }
    }
    assert!(taken > 0 && absent > 0, "the table has cases of one answer");
}
