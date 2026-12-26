//! Each table of channels that `CHANNEL_FACTS` takes the place of is a
//! projection of it, over every channel; and so is each set of channels.

use std::collections::{BTreeMap, BTreeSet};
use xynolog::channels::{
    BRIDGED_CHANNELS, CHANNEL_ATTRIBUTES, CHANNEL_FACTS, CHANNEL_SCHEMAS, ChannelAudience,
    ChannelDelivery, ChannelEffect, ChannelFacts, ChannelShape, PERSISTED_EVENT_TYPES,
    RESOURCE_SCOPED_CHANNELS,
};

/// `project` of every channel's facts, by the channel's name.
fn projected<T>(project: impl Fn(&ChannelFacts) -> T) -> BTreeMap<&'static str, T> {
    CHANNEL_FACTS
        .iter()
        .map(|(name, facts)| (*name, project(facts)))
        .collect()
}

/// The names of the channels whose facts `holds`.
fn named(holds: impl Fn(&ChannelFacts) -> bool) -> BTreeSet<&'static str> {
    CHANNEL_FACTS
        .iter()
        .filter(|(_, facts)| holds(facts))
        .map(|(name, _)| *name)
        .collect()
}

#[test]
fn channel_schemas_is_validate() {
    let schemas: BTreeMap<&str, Option<&str>> = CHANNEL_SCHEMAS.iter().copied().collect();
    assert_eq!(schemas.len(), CHANNEL_SCHEMAS.len());
    assert_eq!(schemas, projected(|facts| facts.validate));
}

#[test]
fn channel_schemas_is_not_the_payloads_component() {
    let schemas: BTreeMap<&str, Option<&str>> = CHANNEL_SCHEMAS.iter().copied().collect();
    let components = projected(|facts| match facts.shape {
        ChannelShape::Schema { component } => Some(component),
        ChannelShape::Envelope { .. }
        | ChannelShape::StoredEvent { .. }
        | ChannelShape::Void
        | ChannelShape::Empty => None,
    });
    let differ: Vec<&str> = schemas
        .iter()
        .filter(|(name, schema)| components[*name] != **schema)
        .map(|(name, _)| *name)
        .collect();
    assert!(!differ.is_empty());
    for name in differ {
        assert_eq!(schemas[name], None, "{name} is validated as another schema");
    }
}

#[test]
fn channel_attributes_is_each_attributes_own_projection_in_the_same_order() {
    assert_eq!(CHANNEL_ATTRIBUTES.len(), CHANNEL_FACTS.len());
    for ((name, attributes), (of, facts)) in CHANNEL_ATTRIBUTES.iter().zip(CHANNEL_FACTS) {
        assert_eq!(name, of);
        assert_eq!(
            attributes.recorded,
            matches!(facts.shape, ChannelShape::StoredEvent { .. }),
            "{name}: recorded"
        );
        // Each of the three it can be: a write, a read, and absent.
        assert_eq!(
            attributes.writes,
            match facts.effect {
                Some(ChannelEffect::Writes) => Some(true),
                Some(ChannelEffect::Reads) => Some(false),
                None => None,
            },
            "{name}: writes"
        );
        assert_eq!(attributes.delivery, facts.delivery, "{name}: delivery");
        assert_eq!(attributes.may_emit, facts.may_emit, "{name}: may_emit");
        assert_eq!(
            format!("{:?}", attributes.direction),
            match (facts.effect, facts.in_process) {
                (Some(_), _) => "Outbound",
                (None, true) => "InProcess",
                (None, false) => "Inbound",
            },
            "{name}: direction"
        );
    }
}

#[test]
fn each_set_of_channels_is_the_channels_of_one_place() {
    let sets = [
        (
            BRIDGED_CHANNELS,
            named(|facts| {
                facts.delivery == Some(ChannelDelivery::Correlated)
                    || facts.audience == Some(ChannelAudience::Everyone)
            }),
        ),
        (
            RESOURCE_SCOPED_CHANNELS,
            named(|facts| facts.audience == Some(ChannelAudience::Scoped)),
        ),
        (
            PERSISTED_EVENT_TYPES,
            named(|facts| matches!(facts.shape, ChannelShape::StoredEvent { .. })),
        ),
    ];
    for (set, projection) in sets {
        assert_eq!(set.len(), projection.len());
        assert_eq!(set.iter().copied().collect::<BTreeSet<_>>(), projection);
    }
}
