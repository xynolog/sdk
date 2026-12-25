//! A text of the services' tables, filled by its function: each placeholder
//! is the argument of its name, and a number is written in the digits its
//! table states. Every function, each placeholder given its own name, answers
//! the text of its table as the SDK reads it.

#[path = "generated/service_text_rows.rs"]
mod rows;

use serde_json::Value;
use xynolog::service_tables::service_table;
use xynolog::service_texts::{
    archivist_layout_event_file_name, archivist_layout_streams_resource_path,
    archivist_messages_refusals_unassigned_job, gateway_messages_messages_not_found,
};

#[test]
fn a_refusal_is_its_text_with_each_placeholder_filled() {
    assert_eq!(
        archivist_messages_refusals_unassigned_job("mark:commit", "job-1", "res-1"),
        "mark:commit refused: cites job job-1, but the log of res-1 holds no \
         assignment of it, and the job did not make it"
    );
}

#[test]
fn a_text_with_no_placeholder_is_its_text() {
    assert_eq!(gateway_messages_messages_not_found(), "Not found");
}

#[test]
fn a_path_is_filled_and_an_event_files_number_is_written_in_its_digits() {
    assert_eq!(
        archivist_layout_streams_resource_path("2b/bb", "res-1"),
        ".xynolog/events/2b/bb/res-1"
    );
    assert_eq!(archivist_layout_event_file_name(7), "events-000007.jsonl");
    assert_eq!(
        archivist_layout_event_file_name(1_234_567),
        "events-1234567.jsonl"
    );
}

/// The text at `place` in `table`, as the SDK reads the table.
fn text(table: &str, place: &[&str]) -> String {
    let read = service_table(table)
        .unwrap_or_else(|| panic!("{table} is a service table"))
        .unwrap_or_else(|fault| panic!("{table}: {fault}"));
    let mut value = &read;
    for step in place {
        value = match (value, step.parse::<usize>()) {
            (Value::Array(rows), Ok(index)) => &rows[index],
            _ => &value[*step],
        };
    }
    value
        .as_str()
        .unwrap_or_else(|| panic!("{table} holds no text at {place:?}"))
        .to_owned()
}

#[test]
fn every_text_given_its_placeholders_names_is_its_tables_text() {
    for row in rows::rows() {
        assert_eq!(row.filled, text(row.table, row.place), "{}", row.function);
    }
    for row in rows::numbered() {
        assert_eq!(
            row.filled,
            text(row.table, row.place).replace("{number}", row.number),
            "{}",
            row.function
        );
    }
}
