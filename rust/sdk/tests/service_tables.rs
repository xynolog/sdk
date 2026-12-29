//! The routes of the Archivist's HTTP surface, as the crate holds them.

use xynolog::archivist_http::{ArchivistMethod, STORE_REPRESENTATION};

#[test]
fn an_archivist_route_holds_its_method_and_path() {
    assert_eq!(STORE_REPRESENTATION.method, ArchivistMethod::Post);
    assert_eq!(STORE_REPRESENTATION.path, "/resources/{id}/representations");
}
