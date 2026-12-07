//! The routes of the Archivist's HTTP surface, as the crate holds them.

use xynolog::archivist_http::{ArchivistMethod, PUT_RESOURCE_ANCHORED_TEXT};

#[test]
fn an_archivist_route_holds_its_method_and_path() {
    assert_eq!(PUT_RESOURCE_ANCHORED_TEXT.method, ArchivistMethod::Put);
    assert_eq!(
        PUT_RESOURCE_ANCHORED_TEXT.path,
        "/resources/{id}/anchored-text"
    );
}
