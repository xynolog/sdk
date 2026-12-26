"""What a client keeps, held to its tables: each query's cache holds the type `client/refresh.json` names.

The stored table's keys are held by the examples it gives, each worked out
here from a knowledge base's id, a person's did and a query's name.
"""

from pathlib import PurePosixPath
from typing import Final

import xynolog_protocol_data
from checkout import PROTOCOL
from pydantic import BaseModel

from xynolog import storage_keys, stored
from xynolog import types as wire
from xynolog.namespaces import live

REFRESH: Final = xynolog_protocol_data.client_refresh(PROTOCOL)
STORED: Final = xynolog_protocol_data.session_stored(PROTOCOL)


def held_type(reference: str) -> object:
    """The type a query's `value` names in `xynolog.types`: a component's model, or a member of one (`#/properties/…`) by its wire name."""
    component, _, pointer = reference.partition("#")
    named: object = getattr(wire, PurePosixPath(component).stem)
    steps = pointer.split("/")[1:]
    assert len(steps) % 2 == 0, reference
    for keyword, member in zip(steps[::2], steps[1::2], strict=True):
        assert keyword == "properties", reference
        assert isinstance(named, type), reference
        assert issubclass(named, BaseModel), reference
        (field,) = [field for name, field in named.model_fields.items() if (name if field.alias is None else field.alias) == member]
        named = field.annotation
    return named


def test_each_query_s_cache_holds_the_type_the_refresh_table_s_value_names() -> None:
    rows = {row.name: row for row in REFRESH.queries}
    # Every query has a value type, each the type alias its cache and its persister are typed with,
    # and a query the table gains has none until one is given it.
    assert list(live.CACHE_VALUES) == list(rows)
    for name, held in live.CACHE_VALUES.items():
        assert held.__value__ == held_type(rows[name].value.ref), name


def test_each_key_prefix_s_example_in_the_stored_table_is_the_key_made_of_it() -> None:
    stream = STORED.last_event_id_key_prefix.example
    assert storage_keys.last_event_id_key(stream.kb_id, storage_keys.person_key(stream.did)) == stream.key
    query = STORED.cache_key_prefix.example
    named: list[stored.KeptQuery] = [name for name in stored.KEPT_QUERIES if name == query.query]
    (kept,) = named
    assert storage_keys.cache_key(query.kb_id, storage_keys.person_key(query.did), kept) == query.key
