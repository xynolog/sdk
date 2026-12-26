//! What every SDK's reading of a value finds of it is one table,
//! protocol/specs/src/client/shape-cases.json: each case's value is held to
//! the schema it names, and its first fault is the one the case states, or
//! none. A case naming a schema the table lacks fails, and so does a table
//! with no case.

mod protocol;

use serde_json::Value;
use xynolog::errors::CODE_VOCABULARIES;
use xynolog::testing::schema_fault;
use xynolog::types::{Fault, FrameRefusalReason};
use xynolog_protocol_data::{
    ClientShapeCases, ClientShapeCasesCasesItem, ClientShapeCasesFrameRefusalReason,
    ClientShapeCasesShapeAccepted, ClientShapeCasesShapeRefused,
};

fn table() -> ClientShapeCases {
    xynolog_protocol_data::client_shape_cases(&protocol::root())
        .expect("the table reads as its type")
}

/// A reason a value is refused, as the table names it.
fn reason(named: ClientShapeCasesFrameRefusalReason) -> FrameRefusalReason {
    match named {
        ClientShapeCasesFrameRefusalReason::Lacks => FrameRefusalReason::Lacks,
        ClientShapeCasesFrameRefusalReason::Malformed => FrameRefusalReason::Malformed,
    }
}

/// What a case states: its reason, the schema it names, its value, and the
/// fault the value has, if it has one.
fn stated(case: &ClientShapeCasesCasesItem) -> (&str, &str, &Value, Option<Fault>) {
    match case {
        ClientShapeCasesCasesItem::ShapeAccepted(ClientShapeCasesShapeAccepted {
            why,
            schema,
            value,
        }) => (why, schema, value, None),
        ClientShapeCasesCasesItem::ShapeRefused(ClientShapeCasesShapeRefused {
            why,
            schema,
            value,
            refused: _,
            member,
            reason: named,
        }) => (
            why,
            schema,
            value,
            Some(Fault {
                member: member.clone(),
                reason: reason(*named),
            }),
        ),
    }
}

#[test]
fn shape_cases() {
    let cases = table().cases;
    assert!(!cases.is_empty(), "the table states no case");
    for case in &cases {
        let (why, schema, value, fault) = stated(case);
        let mut held = value.clone();
        assert_eq!(
            schema_fault(schema, &mut held),
            fault,
            "{why}: {value} as {schema}"
        );
    }
}

/// What the schema `schema` states is a code (`x-xynolog-codes`): each
/// vocabulary it names, by its member, empty for the value itself.
fn coded_members(schema: &str) -> Vec<(String, Vec<String>)> {
    let stated = xynolog_protocol_data::schema(
        &protocol::root(),
        &format!("https://xynolog.org/protocol/{schema}.json"),
    )
    .unwrap_or_else(|refused| panic!("the schema {schema} is not one of Protocol's: {refused}"));
    let names = |held: &Value| {
        held["x-xynolog-codes"].as_array().map(|names| {
            names
                .iter()
                .map(|name| {
                    name.as_str()
                        .expect("a vocabulary's name is text")
                        .to_owned()
                })
                .collect()
        })
    };
    let properties = stated["properties"].as_object().into_iter().flatten();
    names(&stated)
        .map(|names| (String::new(), names))
        .into_iter()
        .chain(
            properties
                .filter_map(|(member, held)| names(held).map(|names| (member.clone(), names))),
        )
        .collect()
}

/// Each case's text that its schema states is a code (`x-xynolog-codes`) is
/// one of the codes `CODE_VOCABULARIES` gives the vocabularies the keyword
/// names, unless the case refuses it there.
#[test]
fn shape_cases_of_codes() {
    let mut held = 0;
    for case in &table().cases {
        let (why, schema, value, fault) = stated(case);
        for (member, names) in coded_members(schema) {
            let at = if member.is_empty() {
                value
            } else {
                &value[&member]
            };
            let Some(text) = at.as_str() else { continue };
            held += 1;
            let is_code = names.iter().any(|name| {
                let (_, codes) = CODE_VOCABULARIES
                    .iter()
                    .find(|(named, _)| *named == name.as_str())
                    .unwrap_or_else(|| {
                        panic!("{schema} names {name}, which CODE_VOCABULARIES lacks")
                    });
                codes.contains(&text)
            });
            let refused = fault.as_ref().is_some_and(|fault| fault.member == member);
            assert_ne!(is_code, refused, "{why}: {text:?} is a code of {names:?}");
        }
    }
    assert!(held > 0, "no case's schema states x-xynolog-codes");
}
