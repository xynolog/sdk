//! The channels of the record against protocol/specs/src/bus/registry.json:
//! `PERSISTED_EVENT_TYPES` is every channel the registry states carries a
//! stored event, in the registry's order, and each is a channel whose
//! attributes say it is recorded.

mod protocol;

use xynolog::channels::{CHANNEL_ATTRIBUTES, PERSISTED_EVENT_TYPES};
use xynolog::protocol_data::{self, BusRegistryChannelsItem};

#[test]
fn the_events_of_the_record_are_the_registrys_in_its_order_each_a_recorded_channel() {
    let registry = protocol_data::bus_registry(&protocol::root()).expect("the bus registry");
    let of_the_record: Vec<&str> = registry
        .channels
        .iter()
        .filter_map(|channel| match channel {
            BusRegistryChannelsItem::StoredEvent(stored) => Some(stored.channel.as_str()),
            BusRegistryChannelsItem::Schema(_)
            | BusRegistryChannelsItem::Envelope(_)
            | BusRegistryChannelsItem::Void(_)
            | BusRegistryChannelsItem::Empty(_) => None,
        })
        .collect();
    assert!(
        !of_the_record.is_empty(),
        "the registry names no event of the record: this reads nothing"
    );
    assert_eq!(PERSISTED_EVENT_TYPES, of_the_record.as_slice());
    for name in PERSISTED_EVENT_TYPES {
        let (_, attributes) = CHANNEL_ATTRIBUTES
            .iter()
            .find(|(channel, _)| channel == name)
            .unwrap_or_else(|| panic!("{name} has no attributes"));
        assert!(attributes.recorded, "{name} is not a recorded channel");
    }
}
