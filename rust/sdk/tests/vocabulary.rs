//! Adding to the vocabulary, against a gateway that says what each request
//! changed. What each method sends is held by `surface.rs`.

use serde_json::{Value, json};
use std::sync::Arc;
use xynolog::channels::BRIDGED_CHANNELS;
use xynolog::client::{ClientTiming, XynologClient};
use xynolog::errors::XynologError;
use xynolog::prelude::*;
use xynolog::testing::{FaultyTransport, TestClientOptions, create_test_client};
use xynolog::types::TagSchema;

const ADD_TYPE: &str = "frame:add-entity-type";
const ADD_SCHEMA: &str = "frame:add-tag-schema";

/// A client whose gateway says, of as many requests of `operation`, whether
/// each changed the vocabulary.
fn saying(operation: &str, changed: &[bool]) -> (Arc<XynologClient>, FaultyTransport) {
    let transport = FaultyTransport::new(BRIDGED_CHANNELS, vec![]);
    transport.queue_reply(
        operation,
        changed
            .iter()
            .map(|changed| Some(json!({ "changed": changed }))),
    );
    let client = create_test_client(TestClientOptions {
        transport: Some(transport.clone()),
        ..TestClientOptions::new(ClientTiming::default())
    })
    .client;
    (client, transport)
}

/// The entity types asked for, in order.
fn asked(transport: &FaultyTransport) -> Vec<Value> {
    transport
        .request_log()
        .into_iter()
        .map(|entry| entry.payload["tag"].clone())
        .collect()
}

fn given(types: &[&str]) -> Vec<String> {
    types
        .iter()
        .map(|&entity_type| entity_type.to_owned())
        .collect()
}

#[tokio::test]
async fn adding_an_entity_type_gives_whether_the_vocabulary_changed() {
    let (client, _) = saying(ADD_TYPE, &[true, false]);
    for changed in [true, false] {
        let said = client.frame.add_entity_type("Person", None).await;
        assert_eq!(said.expect("an answer"), changed);
    }
}

#[tokio::test]
async fn adding_a_tag_schema_gives_whether_the_vocabulary_changed() {
    let (client, _) = saying(ADD_SCHEMA, &[true, false]);
    for changed in [true, false] {
        let schema = TagSchema {
            id: "toulmin".to_owned(),
            name: "Toulmin".to_owned(),
            description: "The parts of an argument".to_owned(),
            domain: "general".to_owned(),
            tags: vec![],
        };
        let said = client.frame.add_tag_schema(schema, None).await;
        assert_eq!(said.expect("an answer"), changed);
    }
}

#[tokio::test]
async fn adding_several_gives_those_that_were_new_in_the_order_given() {
    let (client, transport) = saying(ADD_TYPE, &[true, false, true, false]);
    let types = given(&["Place", "Person", "Event", "Place"]);
    let added = client.frame.add_entity_types(types.clone(), None).await;
    assert_eq!(added.expect("answers"), given(&["Place", "Event"]));
    assert_eq!(asked(&transport), types);
}

#[tokio::test]
async fn adding_several_ends_at_the_first_that_fails() {
    let (client, transport) = saying(ADD_TYPE, &[true, true]);
    transport.refuse_when(|_, payload| {
        (payload["tag"] == "Person").then(|| json!({ "message": "the vocabulary is closed" }))
    });
    let added = client
        .frame
        .add_entity_types(given(&["Place", "Person", "Event"]), None)
        .await;
    match added {
        Err(XynologError::Bus(refused)) => assert_eq!(refused.message, "the vocabulary is closed"),
        other => panic!("not the gateway's refusal: {other:?}"),
    }
    assert_eq!(asked(&transport), given(&["Place", "Person"]));
}
