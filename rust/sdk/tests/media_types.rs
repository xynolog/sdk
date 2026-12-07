//! The media-type registry (protocol/specs/src/media-types/registry.json) as this SDK
//! holds it, and the rules read from it, run as protocol/specs/src/media-types/cases.json
//! states them: the cases every SDK runs.

mod protocol;

use serde_json::json;
use xynolog::media_types::{
    MEDIA_TYPES, PLAIN_TEXT, base_media_type, capabilities_of, clone_format, derive_storage_uri,
    derives_text_of, storage_file_name, text_source_of, yields_geometry_of,
};
use xynolog::protocol_data::{self, MediaTypesCases};
use xynolog::types::SupportedMediaType;

fn cases() -> MediaTypesCases {
    protocol_data::media_types_cases(&protocol::root()).expect("the cases read as their type")
}

#[test]
fn a_clone_takes_the_format_each_case_states() {
    let cases = cases().clone_format;
    assert!(!cases.is_empty(), "cloneFormat has no case");
    for case in &cases {
        assert_eq!(
            clone_format(case.source.as_deref()).media_type,
            case.format,
            "{}",
            case.why
        );
    }
}

#[test]
fn content_is_stored_under_the_name_each_case_states() {
    let cases = cases().storage_file_name;
    assert!(!cases.is_empty(), "storageFileName has no case");
    for case in &cases {
        let format = capabilities_of(&case.format).expect("a case's format has a row");
        let file_name = storage_file_name(&case.name, format);
        assert_eq!(file_name, case.file_name, "{}", case.why);
        assert_eq!(
            derive_storage_uri(&case.name, format),
            format!("file://{file_name}")
        );
    }
}

#[test]
fn a_formats_text_comes_from_where_each_case_states() {
    let cases = cases().text_source;
    assert!(!cases.is_empty(), "textSource has no case");
    for case in &cases {
        let (why, format) = (&case.why, case.format.as_str());
        let held = (
            text_source_of(format).as_str(),
            yields_geometry_of(format),
            derives_text_of(format),
        );
        let stated = (
            case.text_source.as_str(),
            case.yields_geometry,
            case.derives_text,
        );
        assert_eq!(held, stated, "{why}: {format}");
    }
}

#[test]
fn every_row_is_a_type_the_api_admits_and_every_such_type_has_a_row() {
    for row in MEDIA_TYPES {
        serde_json::from_value::<SupportedMediaType>(json!(row.media_type)).unwrap_or_else(|_| {
            panic!("{} has a row and the API does not admit it", row.media_type)
        });
    }
    let admitted = protocol_data::schema(
        &protocol::root(),
        "https://xynolog.org/protocol/SupportedMediaType.json",
    )
    .expect("the schema reads");
    for media_type in admitted["enum"].as_array().expect("an enum") {
        let media_type = media_type.as_str().expect("a media type");
        assert!(
            capabilities_of(media_type).is_some(),
            "the API admits {media_type} and it has no row"
        );
    }
}

#[test]
fn a_format_is_read_without_its_parameters_and_in_lower_case() {
    assert_eq!(base_media_type("Text/HTML; charset=utf-8"), "text/html");
    assert_eq!(
        capabilities_of(" text/markdown ;charset=utf-8").map(|row| row.extension),
        Some(".md")
    );
    assert_eq!(capabilities_of("application/x-unheard-of"), None);
    assert_eq!(capabilities_of("text/plain"), Some(&PLAIN_TEXT));
}
