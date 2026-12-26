//! What each annotation reader answers is one table,
//! protocol/specs/src/annotations/reader-cases.json, which every SDK runs: this
//! crate's `xynolog::annotations` gives, for each case's annotation, what
//! TypeScript's and Python's readers give.

mod protocol;

use serde_json::json;
use std::fmt::Debug;
use xynolog::annotations::{
    annotation_exact_text, body_source, comment_text, entity_types, exact_text, is_assessment,
    is_body_resolved, is_comment, is_highlight, is_reference, is_resolved_reference,
    is_stub_reference, is_tag, tag_category, tag_schema_id, target_selector, target_source,
    text_quote_selector,
};
use xynolog::types::Annotation;
use xynolog_protocol_data::{AnnotationsReaderCases, AnnotationsReaderCasesReads};

fn table() -> AnnotationsReaderCases {
    xynolog_protocol_data::annotations_reader_cases(&protocol::root())
        .expect("the table reads as its type")
}

/// `Err` saying both where what a reader gave is not what the table states.
fn same<T: PartialEq + Debug>(given: T, stated: T) -> Result<(), String> {
    if given == stated {
        Ok(())
    } else {
        Err(format!("gave {given:?}, and the table says {stated:?}"))
    }
}

/// Whether the reader the table calls `reader` gives for `annotation` what
/// `reads` says it gives, as the table writes an answer: nothing is `null`.
/// `None` for a name that is no reader here.
fn held(
    reader: &str,
    annotation: &Annotation,
    reads: &AnnotationsReaderCasesReads,
) -> Option<Result<(), String>> {
    let body = annotation.body.as_ref();
    let selector = target_selector(&annotation.target);
    Some(match reader {
        "bodySource" => same(
            body_source(body).map(|source| source.as_str()),
            reads.body_source.as_deref(),
        ),
        "isBodyResolved" => same(is_body_resolved(body), reads.is_body_resolved),
        "targetSource" => same(
            target_source(&annotation.target).as_str(),
            reads.target_source.as_str(),
        ),
        "targetSelector" => same(
            selector.map(|selector| json!(selector)),
            reads.target_selector.clone(),
        ),
        "isHighlight" => same(is_highlight(annotation), reads.is_highlight),
        "isReference" => same(is_reference(annotation), reads.is_reference),
        "isAssessment" => same(is_assessment(annotation), reads.is_assessment),
        "isComment" => same(is_comment(annotation), reads.is_comment),
        "isTag" => same(is_tag(annotation), reads.is_tag),
        "commentText" => same(comment_text(annotation), reads.comment_text.as_deref()),
        "isStubReference" => same(is_stub_reference(annotation), reads.is_stub_reference),
        "isResolvedReference" => same(
            is_resolved_reference(annotation),
            reads.is_resolved_reference,
        ),
        "exactText" => same(exact_text(selector), reads.exact_text.as_str()),
        "annotationExactText" => same(
            annotation_exact_text(annotation),
            reads.annotation_exact_text.as_str(),
        ),
        "textQuoteSelector" => same(
            selector
                .and_then(text_quote_selector)
                .map(|quote| json!(quote)),
            reads.text_quote_selector.clone(),
        ),
        "entityTypes" => same(
            entity_types(annotation),
            reads.entity_types.iter().map(String::as_str).collect(),
        ),
        "tagCategory" => same(tag_category(annotation), reads.tag_category.as_deref()),
        "tagSchemaId" => same(tag_schema_id(annotation), reads.tag_schema_id.as_deref()),
        _ => return None,
    })
}

#[test]
fn there_is_a_reader_here_for_each_the_table_names() {
    let table = table();
    let case = &table.cases[0];
    let annotation: Annotation =
        serde_json::from_value(case.annotation.clone()).expect("an annotation");
    for reader in &table.readers {
        assert!(
            held(reader, &annotation, &case.reads).is_some(),
            "the table names {reader}, which is no reader here"
        );
    }
    assert_eq!(table.readers.len(), 18);
}

#[test]
fn every_reader_gives_what_the_table_says_for_every_annotation() {
    let table = table();
    for case in &table.cases {
        let why = &case.why;
        let annotation: Annotation = serde_json::from_value(case.annotation.clone())
            .unwrap_or_else(|refused| panic!("{why}: its annotation does not decode: {refused}"));
        // Every case states every reader: its reads are the table's type,
        // which requires each, `null` where the answer may be none.
        for reader in &table.readers {
            if let Err(differs) =
                held(reader, &annotation, &case.reads).expect("a reader the table names")
            {
                panic!("{why}: {reader} {differs}");
            }
        }
    }
}
