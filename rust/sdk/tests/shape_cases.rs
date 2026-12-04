//! What every SDK's reading of a value finds of it is one table,
//! protocol/specs/src/client/shape-cases.json: each case's value is held to
//! the schema it names, and its first fault is the one the case states, or
//! none. A case naming a schema the table lacks fails, and so does a table
//! with no case.

use serde_json::Value;
use std::path::{Path, PathBuf};
use xynolog::errors::CODE_VOCABULARIES;
use xynolog::testing::schema_fault;
use xynolog::types::{Fault, FrameRefusalReason};

#[test]
fn shape_cases() {
    let table: Value = serde_json::from_str(include_str!("../specs/client/shape-cases.json"))
        .expect("the table is JSON");
    let cases = table["cases"].as_array().expect("the table has cases");
    assert!(!cases.is_empty(), "shape-cases.json states no case");
    for case in cases {
        let schema = case["schema"].as_str().expect("a case names a schema");
        let fault = (case["refused"].as_bool() == Some(true)).then(|| {
            let member = case["member"]
                .as_str()
                .expect("a refused case states its member");
            let reason: FrameRefusalReason = serde_json::from_value(case["reason"].clone())
                .expect("a refused case states its reason");
            Fault {
                member: member.to_owned(),
                reason,
            }
        });
        let mut value = case["value"].clone();
        assert_eq!(
            schema_fault(schema, &mut value),
            fault,
            "{}: {} as {schema}",
            case["why"],
            case["value"]
        );
    }
}

/// The files named `name` under `directory`, and under each directory in it.
fn files_named(directory: &Path, name: &str, found: &mut Vec<PathBuf>) {
    for entry in std::fs::read_dir(directory).expect("specs/src is a directory") {
        let path = entry.expect("specs/src is readable").path();
        if path.is_dir() {
            files_named(&path, name, found);
        } else if path.file_name().is_some_and(|file| file == name) {
            found.push(path);
        }
    }
}

/// What the schema `schema` states is a code (`x-xynolog-codes`): each
/// vocabulary it names, by its member, empty for the value itself.
fn coded_members(schema: &str) -> Vec<(String, Vec<String>)> {
    let mut found = Vec::new();
    files_named(
        &Path::new(env!("CARGO_MANIFEST_DIR")).join("specs"),
        &format!("{schema}.json"),
        &mut found,
    );
    let [file] = found.as_slice() else {
        panic!(
            "the schema {schema} is the file of {} files of specs/src, not one",
            found.len()
        );
    };
    let stated: Value =
        serde_json::from_str(&std::fs::read_to_string(file).expect("the schema is readable"))
            .expect("the schema is JSON");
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
    let table: Value = serde_json::from_str(include_str!("../specs/client/shape-cases.json"))
        .expect("the table is JSON");
    let mut held = 0;
    for case in table["cases"].as_array().expect("the table has cases") {
        let schema = case["schema"].as_str().expect("a case names a schema");
        for (member, names) in coded_members(schema) {
            let at = if member.is_empty() {
                &case["value"]
            } else {
                &case["value"][&member]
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
            let refused =
                case["refused"].as_bool() == Some(true) && case["member"] == member.as_str();
            assert_ne!(
                is_code, refused,
                "{}: {text:?} is a code of {names:?}",
                case["why"]
            );
        }
    }
    assert!(held > 0, "no case's schema states x-xynolog-codes");
}
