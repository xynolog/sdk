//! The gateway's HTTP surface as the transport says it: each operation's
//! method, path and media types, the headers and the query parameter the
//! operations name, the members of each upload and the client secret form, a
//! route's path for a resource, and what a read of its bytes asks for.
//! Sending a form is the transport's own.

use crate::types::ResourceId;
use percent_encoding::{AsciiSet, NON_ALPHANUMERIC, utf8_percent_encode};

include!("generated/gateway_http.rs");

impl Route {
    /// The route's path for one resource: its `{id}` that resource's id, one
    /// segment as it is, since the rule a `ResourceId` is held to admits
    /// nothing a path reads as its own. Every parameter of the gateway's
    /// paths is a resource's `id`.
    pub fn path_for(&self, resource_id: &ResourceId) -> String {
        self.path.replace("{id}", resource_id.as_str())
    }
}

/// What a query's value holds as it is: the characters RFC 3986 reserves for
/// nothing.
const UNRESERVED: &AsciiSet = &NON_ALPHANUMERIC
    .remove(b'-')
    .remove(b'.')
    .remove(b'_')
    .remove(b'~');

/// What a read of a resource's bytes asks the gateway for
/// (`GET_RESOURCE_REPRESENTATION`), path and query: its display's, or, given
/// a `checksum`, those of the representation that has it.
pub fn representation_target(resource_id: &ResourceId, checksum: Option<&str>) -> String {
    let path = GET_RESOURCE_REPRESENTATION.path_for(resource_id);
    match checksum {
        None => path,
        Some(checksum) => format!(
            "{path}?{QUERY_CHECKSUM}={}",
            utf8_percent_encode(checksum, UNRESERVED)
        ),
    }
}

#[cfg(test)]
mod tests {
    /// What `Route::path_for` fills: the one parameter every path of
    /// openapi.json names. A path that names another fails here.
    #[test]
    fn every_parameter_of_the_gateways_paths_is_a_resources_id() {
        let document = crate::protocol_data::openapi(&crate::protocol::root())
            .expect("the gateway's OpenAPI document reads");
        let paths = document["paths"].as_object().expect("paths");
        for path in paths.keys() {
            let mut rest = path.as_str();
            while let Some(open) = rest.find('{') {
                let close = rest[open..].find('}').expect("a parameter closes") + open;
                assert_eq!(&rest[open..=close], "{id}", "{path}");
                rest = &rest[close + 1..];
            }
        }
    }

    #[test]
    fn a_read_asks_for_a_checksum_percent_encoded_and_for_none_without_one() {
        let resource_id: crate::types::ResourceId = "res-1".parse().expect("an id");
        assert_eq!(
            super::representation_target(&resource_id, None),
            "/resources/res-1"
        );
        assert_eq!(
            super::representation_target(&resource_id, Some("9f86")),
            "/resources/res-1?checksum=9f86"
        );
        assert_eq!(
            super::representation_target(&resource_id, Some("a b&c=d/é")),
            "/resources/res-1?checksum=a%20b%26c%3Dd%2F%C3%A9"
        );
    }
}
