//! What the SDK says of each channel against
//! protocol/specs/src/bus/registry.json, in the order of the registry's event
//! map: `CHANNEL_FACTS` holds what the registry states of every channel, how
//! each is delivered and the stamps its payload's schema declares;
//! `BRIDGED_CHANNELS` is every operation's replies and the channels everyone
//! hears, `RESOURCE_SCOPED_CHANNELS` those a resource's scope carries, and
//! `PERSISTED_EVENT_TYPES` those that carry a stored event.

mod protocol;

use serde_json::{Value, json};
use std::collections::BTreeSet;
use xynolog::channels::{
    BRIDGED_CHANNELS, CHANNEL_FACTS, ChannelAudience, ChannelDelivery, ChannelEffect, ChannelFacts,
    ChannelKind, ChannelShape, PERSISTED_EVENT_TYPES, RESOURCE_SCOPED_CHANNELS, RecordStream,
    RecordStreamKind, facts,
};
use xynolog::schema_texts::SERVICE_SCHEMAS;
use xynolog_protocol_data::BusRegistryChannelsItem;

/// A channel's facts in the registry's words. Each pattern names every field
/// it is of, so this compiles only once a fact the record gains is held to
/// the registry here.
fn carried(facts: &ChannelFacts) -> Value {
    let ChannelFacts {
        shape,
        validate,
        kind,
        audience,
        effect,
        in_process,
        may_emit: _, // channel_may_emit.rs holds it to the registry.
        instrument,
        delivery,
        stamps,
    } = facts;
    json!({
        "shape": match shape {
            ChannelShape::Schema { component } => json!({ "schema": component }),
            ChannelShape::Envelope { component } => json!({ "envelope": component }),
            ChannelShape::StoredEvent {
                payload,
                enriched,
                stream: RecordStream { kind, named_by },
            } => json!({
                "storedEvent": payload,
                "enriched": enriched,
                "stream": match kind {
                    RecordStreamKind::Resource => "resource",
                    RecordStreamKind::Vocabulary => "vocabulary",
                    RecordStreamKind::Principal => "principal",
                    RecordStreamKind::Conversation => "conversation",
                },
                "namedBy": named_by,
            }),
            ChannelShape::Void => json!("void"),
            ChannelShape::Empty => json!("empty"),
        },
        "validate": validate,
        "kind": kind.map(|kind| match kind {
            ChannelKind::Command => "command",
            ChannelKind::Event => "event",
        }),
        "audience": audience.map(|audience| match audience {
            ChannelAudience::Everyone => "everyone",
            ChannelAudience::Scoped => "scoped",
            ChannelAudience::Declared => "declared",
        }),
        "effect": effect.map(|effect| match effect {
            ChannelEffect::Writes => "writes",
            ChannelEffect::Reads => "reads",
        }),
        "inProcess": in_process,
        "instrument": instrument,
        "delivery": delivery.map(|delivery| match delivery {
            ChannelDelivery::Positioned => "positioned",
            ChannelDelivery::Correlated => "correlated",
            ChannelDelivery::Passing => "passing",
        }),
        "stamps": stamps,
    })
}

/// The registry's list that names `channel`, of an axis's `lists`.
fn place<'a>(channel: &String, lists: &[(&'a str, &[String])]) -> Option<&'a str> {
    lists
        .iter()
        .find(|(_, channels)| channels.contains(channel))
        .map(|(place, _)| *place)
}

/// The stamps `schema` declares: its properties whose names begin with `_`,
/// and those of each schema it refers to or is composed of.
fn declared_stamps(definitions: &Value, schema: &Value) -> BTreeSet<String> {
    if let Some(reference) = schema["$ref"].as_str() {
        let name = reference
            .strip_prefix("#/definitions/")
            .unwrap_or_else(|| panic!("{reference} names no definition"));
        return declared_stamps(definitions, &definitions[name]);
    }
    let own = schema["properties"]
        .as_object()
        .into_iter()
        .flat_map(|properties| properties.keys())
        .filter(|name| name.starts_with('_'))
        .cloned();
    let composed = ["allOf", "anyOf", "oneOf"]
        .into_iter()
        .filter_map(|keyword| schema[keyword].as_array())
        .flatten()
        .flat_map(|member| declared_stamps(definitions, member));
    own.chain(composed).collect()
}

/// What the registry states of `item`, by its channel's name.
fn stated<'a>(
    registry: &xynolog_protocol_data::BusRegistry,
    definitions: &Value,
    item: &'a BusRegistryChannelsItem,
) -> (&'a str, Value) {
    // The component a frame's payload is read as, where it is one.
    let (channel, shape, validate, read_as) = match item {
        BusRegistryChannelsItem::Schema(of) => (
            &of.channel,
            json!({ "schema": of.schema }),
            &of.validate,
            Some(of.schema.as_str()),
        ),
        BusRegistryChannelsItem::Envelope(of) => (
            &of.channel,
            json!({ "envelope": of.schema }),
            &of.validate,
            None,
        ),
        BusRegistryChannelsItem::StoredEvent(of) => (
            &of.channel,
            json!({
                "storedEvent": of.payload,
                "enriched": of.enriched.is_some(),
                "stream": of.stream.kind.as_str(),
                "namedBy": of.stream.named_by,
            }),
            &of.validate,
            Some(if of.enriched.is_some() {
                "EnrichedResourceEvent"
            } else {
                "StoredEventResponse"
            }),
        ),
        BusRegistryChannelsItem::Void(of) => (&of.channel, json!("void"), &of.validate, None),
        BusRegistryChannelsItem::Empty(of) => (&of.channel, json!("empty"), &of.validate, None),
    };
    let audience = place(
        channel,
        &[
            ("everyone", &registry.audience.everyone),
            ("scoped", &registry.audience.scoped),
            ("declared", &registry.audience.declared),
        ],
    );
    let recorded = matches!(item, BusRegistryChannelsItem::StoredEvent(_));
    let in_process = registry.in_process.channels.contains(channel);
    let replies = registry
        .operations
        .iter()
        .any(|operation| [&operation.result, &operation.failure].contains(&channel));
    let facts = json!({
        "shape": shape,
        "validate": validate,
        "kind": place(
            channel,
            &[
                ("command", &registry.kind.command),
                ("event", &registry.kind.event),
            ],
        ),
        "audience": audience,
        "effect": place(
            channel,
            &[
                ("writes", &registry.effect.writes),
                ("reads", &registry.effect.reads),
            ],
        ),
        "inProcess": in_process,
        "instrument": registry.instrument.takes.contains(channel),
        "delivery": if in_process {
            None
        } else if replies {
            Some("correlated")
        } else if audience == Some("scoped") && recorded {
            Some("positioned")
        } else {
            Some("passing")
        },
        "stamps": read_as.map_or_else(BTreeSet::new, |component| {
            let schema = &definitions[component];
            assert!(schema.is_object(), "{channel}: no schema is named {component}");
            declared_stamps(definitions, schema)
        }),
    });
    (channel, facts)
}

#[test]
fn each_channels_facts_are_the_registrys_in_the_order_of_its_event_map() {
    let registry =
        xynolog_protocol_data::bus_registry(&protocol::root()).expect("the bus registry");
    let schemas: Value = serde_json::from_str(SERVICE_SCHEMAS).expect("the component schemas");
    let names: Vec<&str> = CHANNEL_FACTS.iter().map(|(name, _)| *name).collect();
    assert_eq!(names, registry.channel_order.event_map);
    assert_eq!(names.len(), registry.channels.len());
    for item in &registry.channels {
        let (channel, expected) = stated(&registry, &schemas["definitions"], item);
        let of_the_sdk = facts(channel).unwrap_or_else(|| panic!("{channel} has no facts"));
        assert_eq!(carried(of_the_sdk), expected, "{channel}");
    }
    assert_eq!(facts("no:channel"), None);
    assert!(
        CHANNEL_FACTS
            .iter()
            .any(|(_, facts)| facts.stamps.contains(&registry.stamps.emitter.as_str())),
        "no channel's payload declares who emitted it: no schema was read"
    );
}

#[test]
fn each_set_of_channels_is_the_registrys_in_the_order_of_its_event_map() {
    let registry =
        xynolog_protocol_data::bus_registry(&protocol::root()).expect("the bus registry");
    let replies = registry
        .operations
        .iter()
        .flat_map(|operation| [&operation.result, &operation.failure]);
    let bridged: Vec<&String> = replies.chain(&registry.audience.everyone).collect();
    let scoped: Vec<&String> = registry.audience.scoped.iter().collect();
    let of_the_record: Vec<&String> = registry
        .channels
        .iter()
        .filter_map(|channel| match channel {
            BusRegistryChannelsItem::StoredEvent(stored) => Some(&stored.channel),
            BusRegistryChannelsItem::Schema(_)
            | BusRegistryChannelsItem::Envelope(_)
            | BusRegistryChannelsItem::Void(_)
            | BusRegistryChannelsItem::Empty(_) => None,
        })
        .collect();
    for (what, set, stated) in [
        ("BRIDGED_CHANNELS", BRIDGED_CHANNELS, bridged),
        ("RESOURCE_SCOPED_CHANNELS", RESOURCE_SCOPED_CHANNELS, scoped),
        (
            "PERSISTED_EVENT_TYPES",
            PERSISTED_EVENT_TYPES,
            of_the_record,
        ),
    ] {
        assert!(!stated.is_empty(), "{what}: the registry names no channel");
        let in_order: Vec<&str> = registry
            .channel_order
            .event_map
            .iter()
            .filter(|channel| stated.contains(channel))
            .map(String::as_str)
            .collect();
        assert_eq!(in_order.len(), stated.len(), "{what}: a channel twice");
        assert_eq!(set, in_order.as_slice(), "{what}");
    }
}
