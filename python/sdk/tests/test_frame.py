"""Adding to the vocabulary, against a gateway that says what each request changed.

What each method sends is held by `test_surface.py`.
"""

from collections.abc import Mapping

import pytest
from aio import run, soon
from pydantic import JsonValue

from xynolog.errors import BusRequestError
from xynolog.testing import FaultyTransport, create_test_client
from xynolog.timing import ClientTiming
from xynolog.types import TagSchema

ADD_TYPE = "frame:add-entity-type"
ADD_SCHEMA = "frame:add-tag-schema"
SCHEMA = TagSchema(id="toulmin", name="Toulmin", description="The parts of an argument", domain="general", tags=[])


def said(*changed: bool) -> list[JsonValue | None]:
    """What the knowledge base says of as many requests: whether each changed the vocabulary."""
    return [{"changed": each} for each in changed]


def tags(transport: FaultyTransport) -> list[JsonValue]:
    """The entity types asked for, in order."""
    return [entry.payload["tag"] for entry in transport.request_log if entry.channel == ADD_TYPE]


def test_adding_gives_whether_the_vocabulary_changed() -> None:
    async def scenario() -> None:
        made = create_test_client(timing=ClientTiming())
        made.transport.queue_reply(ADD_TYPE, said(True, False))
        made.transport.queue_reply(ADD_SCHEMA, said(True, False))
        async with made.client as client:
            assert [await soon(client.frame.add_entity_type("Person")) for _ in range(2)] == [True, False]
            assert [await soon(client.frame.add_tag_schema(SCHEMA)) for _ in range(2)] == [True, False]

    run(scenario())


def test_adding_several_gives_those_that_were_new_in_the_order_given() -> None:
    async def scenario() -> None:
        made = create_test_client(timing=ClientTiming())
        made.transport.queue_reply(ADD_TYPE, said(True, False, True, False))
        async with made.client as client:
            assert await soon(client.frame.add_entity_types(["Place", "Person", "Event", "Place"])) == ["Place", "Event"]
            assert await soon(client.frame.add_entity_types([])) == []
        assert tags(made.transport) == ["Place", "Person", "Event", "Place"]

    run(scenario())


def test_adding_several_ends_at_the_first_that_fails() -> None:
    def refuse(operation: str, payload: Mapping[str, JsonValue]) -> Mapping[str, JsonValue] | None:
        return {"message": "the vocabulary is closed"} if payload.get("tag") == "Person" else None

    async def scenario() -> None:
        made = create_test_client(timing=ClientTiming())
        made.transport.queue_reply(ADD_TYPE, said(True, True))
        made.transport.refuse_when(refuse)
        async with made.client as client:
            with pytest.raises(BusRequestError, match="the vocabulary is closed"):
                await soon(client.frame.add_entity_types(["Place", "Person", "Event"]))
        assert tags(made.transport) == ["Place", "Person"]

    run(scenario())
