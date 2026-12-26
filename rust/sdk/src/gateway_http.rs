//! The gateway's HTTP surface as the transport says it: each operation's
//! method, path and media types, the headers and the query parameter the
//! operations name, the one a media token goes in, the members of each upload
//! and the client secret form, a route's path for what it names, and what a
//! read of a resource's bytes asks for, by a client or by an address alone.
//! Sending a form is the transport's own.

use crate::types::{ConversationId, ResourceId, RunId, TurnId};
use percent_encoding::{AsciiSet, NON_ALPHANUMERIC, utf8_percent_encode};

include!("generated/gateway_http.rs");

impl Route {
    /// The route's path for one resource: its `{id}` that resource's id, one
    /// segment as it is, since the rule a `ResourceId` is held to admits
    /// nothing a path reads as its own. So do the rules of the ids of a
    /// conversation, a turn and a run.
    pub fn path_for(&self, resource_id: &ResourceId) -> String {
        self.path.replace("{id}", resource_id.as_str())
    }

    /// The route's path for one conversation.
    pub fn path_for_conversation(&self, conversation_id: &ConversationId) -> String {
        self.path
            .replace("{conversationId}", conversation_id.as_str())
    }

    /// The route's path for one turn of a conversation.
    pub fn path_for_turn(&self, conversation_id: &ConversationId, turn_id: &TurnId) -> String {
        self.path_for_conversation(conversation_id)
            .replace("{turnId}", turn_id.as_str())
    }

    /// The route's path for one run over a conversation.
    pub fn path_for_run(&self, conversation_id: &ConversationId, run_id: &RunId) -> String {
        self.path_for_conversation(conversation_id)
            .replace("{runId}", run_id.as_str())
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
    match checksum {
        None => GET_RESOURCE_REPRESENTATION.path_for(resource_id),
        Some(checksum) => checksum_target(GET_RESOURCE_REPRESENTATION, resource_id, checksum),
    }
}

/// What an address that opens one file of a resource asks the gateway for
/// (`GET_RESOURCE_REPRESENTATION_WITH_MEDIA_TOKEN`), path and query: the
/// representation that has `checksum`, and `token`, a media token for it.
pub fn representation_target_with_media_token(
    resource_id: &ResourceId,
    checksum: &str,
    token: &str,
) -> String {
    format!(
        "{}&{QUERY_MEDIA_TOKEN}={}",
        checksum_target(
            GET_RESOURCE_REPRESENTATION_WITH_MEDIA_TOKEN,
            resource_id,
            checksum
        ),
        utf8_percent_encode(token, UNRESERVED)
    )
}

/// The path and query by which `route` reads the representation that has
/// `checksum`.
fn checksum_target(route: Route, resource_id: &ResourceId, checksum: &str) -> String {
    format!(
        "{}?{QUERY_CHECKSUM}={}",
        route.path_for(resource_id),
        utf8_percent_encode(checksum, UNRESERVED)
    )
}

#[cfg(test)]
mod tests {
    /// Every parameter openapi.json's paths name is one a `Route`'s functions
    /// fill. A path that names another fails here.
    #[test]
    fn every_parameter_of_the_gateways_paths_is_one_a_route_fills() {
        let document = crate::protocol_data::openapi(&crate::protocol::root())
            .expect("the gateway's OpenAPI document reads");
        let paths = document["paths"].as_object().expect("paths");
        let id = "a-1".parse().expect("a resource's id");
        let conversation = "a-1".parse().expect("a conversation's id");
        for path in paths.keys() {
            let route = super::Route {
                path: path.clone().leak(),
                ..super::GET_HEALTH
            };
            let filled = super::Route {
                path: route.path_for(&id).leak(),
                ..route
            };
            let filled = super::Route {
                path: filled
                    .path_for_turn(&conversation, &"a-1".parse().expect("a turn's id"))
                    .leak(),
                ..route
            };
            let filled = filled.path_for_run(&conversation, &"a-1".parse().expect("a run's id"));
            assert!(!filled.contains('{'), "{path} is filled as {filled}");
        }
    }

    #[test]
    fn a_route_names_the_turn_and_the_run_it_is_asked_for() {
        let conversation = "c-1".parse().expect("a conversation's id");
        assert_eq!(
            super::GET_CONVERSATION.path_for_conversation(&conversation),
            "/conversations/c-1"
        );
        assert_eq!(
            super::UPLOAD_MESSAGE
                .path_for_turn(&conversation, &"T_1".parse().expect("a turn's id")),
            "/conversations/c-1/turns/T_1"
        );
        assert_eq!(
            super::GET_CONVERSATION_RUN
                .path_for_run(&conversation, &"R_1".parse().expect("a run's id")),
            "/conversations/c-1/runs/R_1"
        );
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

    #[test]
    fn an_address_asks_for_a_checksum_and_then_its_token_each_percent_encoded() {
        let resource_id = "res-1".parse().expect("an id");
        assert_eq!(
            super::representation_target_with_media_token(&resource_id, "a b&c=d/é", "a&b=c+d"),
            "/api/resources/res-1?checksum=a%20b%26c%3Dd%2F%C3%A9&token=a%26b%3Dc%2Bd"
        );
    }
}
