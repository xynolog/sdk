//! Every item of Protocol's printed tree reads through `xynolog::protocol_data`
//! as its type: each table, each schema by its `$id`, each OpenAPI document,
//! and each case of each suite of the conformance corpus.

mod protocol;

use xynolog::protocol_data::{self, Error};

#[test]
fn every_table_reads_as_its_type() {
    let root = protocol::root();
    for table in protocol_data::TABLES {
        match protocol_data::table(&root, table) {
            Some(read) => read.unwrap_or_else(|error| panic!("{table}: {error}")),
            None => panic!("{table} is listed, and no loader reads it"),
        }
    }
}

#[test]
fn a_table_of_no_loader_is_none() {
    assert!(protocol_data::table(&protocol::root(), "no_such_table").is_none());
}

#[test]
fn every_schema_reads_as_the_one_of_its_id() {
    let root = protocol::root();
    for id in protocol_data::schema_ids() {
        let schema =
            protocol_data::schema(&root, id).unwrap_or_else(|error| panic!("{id}: {error}"));
        assert_eq!(schema["$id"], id);
    }
}

#[test]
fn a_schema_of_no_id_is_refused() {
    let id = "https://xynolog.org/protocol/NoSuchSchema.json";
    assert!(matches!(
        protocol_data::schema(&protocol::root(), id),
        Err(Error::NoSchema(refused)) if refused == id
    ));
}

#[test]
fn each_openapi_document_reads() {
    let root = protocol::root();
    for document in [
        protocol_data::openapi(&root),
        protocol_data::archivist_openapi(&root),
    ] {
        let document = document.unwrap_or_else(|error| panic!("{error}"));
        assert!(document["openapi"].is_string());
    }
}

#[test]
fn every_case_of_each_suite_reads() {
    let root = protocol::root();
    for (suite, cases) in [
        ("sdk", protocol_data::sdk_suite(&root)),
        ("worker", protocol_data::worker_suite(&root)),
    ] {
        let cases = cases.unwrap_or_else(|error| panic!("{suite}: {error}"));
        assert!(!cases.is_empty(), "the {suite} suite has no case");
    }
}
