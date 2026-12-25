//! Who may emit each channel through the gateway's `POST /bus/emit`, against
//! protocol/specs/src/bus/registry.json's `mayEmit`: each channel's attributes
//! say the member of `mayEmit` that names it; for an operation's result and
//! failure that no role lists, the role `mayEmit.replies` names; and for an
//! in-process channel, nobody (protocol/contract/RBAC.md § Who may emit a
//! channel).

mod protocol;

use std::collections::BTreeSet;
use xynolog::channels::{CHANNEL_ATTRIBUTES, MayEmit};
use xynolog::protocol_data;

fn may_emit(channel: &str) -> MayEmit {
    CHANNEL_ATTRIBUTES
        .iter()
        .find(|(name, _)| *name == channel)
        .map(|(_, attributes)| attributes.may_emit)
        .unwrap_or_else(|| panic!("{channel} has no attributes"))
}

#[test]
fn each_channels_attributes_say_who_may_emit_it_as_the_registry_does() {
    let registry = protocol_data::bus_registry(&protocol::root()).expect("the bus registry");
    let stated = &registry.may_emit;
    let mut decided: BTreeSet<&str> = BTreeSet::new();
    for channel in &stated.anyone {
        assert_eq!(may_emit(channel), MayEmit::Anyone, "{channel}");
        decided.insert(channel);
    }
    for listed in &stated.roles {
        for channel in &listed.channels {
            assert!(
                matches!(may_emit(channel), MayEmit::Role(role) if role == listed.role),
                "{channel}: only a principal holding {} may emit it",
                listed.role
            );
            decided.insert(channel);
        }
    }
    for channel in &stated.nobody {
        assert_eq!(may_emit(channel), MayEmit::Nobody, "{channel}");
        decided.insert(channel);
    }
    for operation in &registry.operations {
        for reply in [&operation.result, &operation.failure] {
            if stated
                .roles
                .iter()
                .any(|listed| listed.channels.contains(reply))
            {
                continue;
            }
            assert!(
                matches!(may_emit(reply), MayEmit::Role(role) if role == stated.replies),
                "{reply}: only a principal holding {} may answer a request",
                stated.replies
            );
            decided.insert(reply);
        }
    }
    for channel in &registry.in_process.channels {
        assert_eq!(may_emit(channel), MayEmit::Nobody, "{channel}");
        decided.insert(channel);
    }
    let attributed: BTreeSet<&str> = CHANNEL_ATTRIBUTES.iter().map(|(name, _)| *name).collect();
    assert_eq!(
        decided, attributed,
        "the channels the registry decides who may emit are the channels with attributes"
    );
}
