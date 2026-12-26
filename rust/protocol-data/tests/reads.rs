//! Every item of Protocol's printed tree reads through this crate
//! as its type: each table, each schema by its `$id`, each OpenAPI document,
//! and each case of each suite of the conformance corpus.

#[path = "../../sdk/tests/protocol/mod.rs"]
mod protocol;

use xynolog_protocol_data::Error;

#[test]
fn every_table_reads_as_its_type() {
    let root = protocol::root();
    for table in xynolog_protocol_data::TABLES {
        match xynolog_protocol_data::table(&root, table) {
            Some(read) => read.unwrap_or_else(|error| panic!("{table}: {error}")),
            None => panic!("{table} is listed, and no loader reads it"),
        }
    }
}

#[test]
fn a_table_of_no_loader_is_none() {
    assert!(xynolog_protocol_data::table(&protocol::root(), "no_such_table").is_none());
}

#[test]
fn every_schema_reads_as_the_one_of_its_id() {
    let root = protocol::root();
    for id in xynolog_protocol_data::schema_ids() {
        let schema = xynolog_protocol_data::schema(&root, id)
            .unwrap_or_else(|error| panic!("{id}: {error}"));
        assert_eq!(schema["$id"], id);
    }
}

#[test]
fn a_schema_of_no_id_is_refused() {
    let id = "https://xynolog.org/protocol/NoSuchSchema.json";
    let refused =
        xynolog_protocol_data::schema(&protocol::root(), id).expect_err("no schema has the id");
    assert!(matches!(&refused, Error::NoSchema(refused) if refused == id));
    assert_eq!(
        refused.to_string(),
        format!("the printed tree has no schema {id}")
    );
    assert!(std::error::Error::source(&refused).is_none());
}

/// A table is refused at the file its loader reads: where the tree is not laid
/// at the root, as unread, and where that file is not JSON, as not its type.
#[test]
fn a_table_whose_file_is_absent_or_not_json_is_refused_at_that_file() {
    let root = std::env::temp_dir().join(format!("xynolog-protocol_data-{}", std::process::id()));
    let table = xynolog_protocol_data::TABLES[0];
    let read =
        || xynolog_protocol_data::table(&root, table).expect("each listed table has a loader");

    let unread = read().expect_err("no tree is laid at the root");
    let Error::Read { file, error } = &unread else {
        panic!("{table}: {unread}")
    };
    let file = file.clone();
    assert!(file.starts_with(&root));
    assert_eq!(error.kind(), std::io::ErrorKind::NotFound);
    assert!(unread.to_string().starts_with(&file.display().to_string()));
    assert!(std::error::Error::source(&unread).is_some());

    std::fs::create_dir_all(file.parent().expect("the file is under the root"))
        .unwrap_or_else(|error| panic!("{}: {error}", root.display()));
    std::fs::write(&file, "not JSON").unwrap_or_else(|error| panic!("{}: {error}", file.display()));
    let undecoded = read().expect_err("the file is not JSON");
    std::fs::remove_dir_all(&root).unwrap_or_else(|error| panic!("{}: {error}", root.display()));
    assert!(matches!(&undecoded, Error::Decode { file: refused, .. } if *refused == file));
    assert!(
        undecoded
            .to_string()
            .starts_with(&file.display().to_string())
    );
    assert!(std::error::Error::source(&undecoded).is_some());
}

#[test]
fn each_openapi_document_reads() {
    let root = protocol::root();
    for document in [
        xynolog_protocol_data::openapi(&root),
        xynolog_protocol_data::archivist_openapi(&root),
    ] {
        let document = document.unwrap_or_else(|error| panic!("{error}"));
        assert!(document["openapi"].is_string());
    }
}

#[test]
fn every_case_of_each_suite_reads() {
    let root = protocol::root();
    for (suite, cases) in [
        ("sdk", xynolog_protocol_data::sdk_suite(&root)),
        ("worker", xynolog_protocol_data::worker_suite(&root)),
    ] {
        let cases = cases.unwrap_or_else(|error| panic!("{suite}: {error}"));
        assert!(!cases.is_empty(), "the {suite} suite has no case");
    }
}
