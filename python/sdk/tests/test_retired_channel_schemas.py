"""That what the channels' facts take the place of said what a fact says, of every channel."""

from xynolog.channels import CHANNEL_FACTS, CHANNEL_SCHEMAS, CHANNELS


def test_channel_schemas_gave_each_channel_s_validate() -> None:
    assert {name: facts.validate for name, facts in CHANNEL_FACTS.items()} == CHANNEL_SCHEMAS


def test_a_channel_s_stamps_are_its_facts() -> None:
    assert {name: frozenset(facts.stamps) for name, facts in CHANNEL_FACTS.items()} == {
        name: channel.stamps for name, channel in CHANNELS.items()
    }
