"""What a client keeps of its queries and of its stream, held to `protocol/specs/src/session/cache-cases.json`.

Every SDK's persister runs that table. Each case runs through the persister
a client keeps the case's query with (`KeptPersisters`), over a storage in
memory, under the key `xynolog.stored` gives it. What a load keeps is read
back by that persister's own save, so each value is compared as the document
writes it. A refused write runs through the cache that saves with that
persister, over a storage that refuses its first write.
"""

from collections.abc import Hashable, Iterable, Sequence
from typing import Final, Protocol, assert_never

import pytest
import xynolog_protocol_data
from aio import pass_time, run
from checkout import PROTOCOL
from kb import NothingRuns, nothing_fetched
from pydantic import JsonValue, TypeAdapter
from storages import Refusing
from xynolog_protocol_data import (
    SessionCacheCasesCasesItem,
    SessionCacheCasesPlacesItem,
    SessionCacheCasesRefusedWritesItem,
    SessionCacheCasesWritesItem,
)

from xynolog.cache import Cache
from xynolog.client import CachePersistence
from xynolog.identifiers import AnnotationId, ResourceId
from xynolog.model import WireModel, written
from xynolog.namespaces.live import KeptPersisters
from xynolog.resume import CoupledBookmarks
from xynolog.storage import MemoryStorage, SessionStorage, StoragePersister
from xynolog.storage_keys import cache_key, last_event_id_key, person_key
from xynolog.stored import KeptQuery, WholeKey
from xynolog.timing import SAVE_DEBOUNCE_MS
from xynolog.types import Annotation, GetAnnotationsResponse, ResourceDescriptor, TagSchema

TABLE: Final = xynolog_protocol_data.session_cache_cases(PROTOCOL)

type Entry = tuple[JsonValue, JsonValue]
"""An entry: its key as the document writes it, and its value."""

KB: Final = "kb"
"""The knowledge base whose queries and places are kept."""
PERSON: Final = person_key("did:web:example.org:users:alice")
"""The person they are kept for."""

_JSON: Final = TypeAdapter[JsonValue](JsonValue)
_RESOURCE_ID: Final = TypeAdapter(ResourceId)
_ANNOTATION_ID: Final = TypeAdapter(AnnotationId)
_WHOLE_KEY: Final = TypeAdapter[WholeKey](WholeKey)


def stated(entries: Sequence[WireModel]) -> list[Entry]:
    """The entries a case states."""
    return [(entry["key"], entry["value"]) for entry in map(written, entries)]


def by_key(entries: Iterable[Entry]) -> dict[str, JsonValue]:
    """Entries by their key's JSON: the table's are compared as a map, as their order is no part of the rule."""
    return {_JSON.dump_json(key).decode(): value for key, value in entries}


def stored_as(case: SessionCacheCasesCasesItem | SessionCacheCasesPlacesItem) -> str:
    """What a case states is stored: its text as it is, or its document as JSON."""
    if case.stored_text is not None:
        return case.stored_text
    assert "stored" in case.model_fields_set, f"{case.name} states nothing stored"
    return _JSON.dump_json(case.stored).decode()


def persisters(storage: SessionStorage) -> KeptPersisters:
    return KeptPersisters(CachePersistence(storage=storage, kb_id=KB, person_key=PERSON))


def written_under(storage: SessionStorage, query: KeptQuery) -> dict[str, JsonValue]:
    """The document kept under `query`'s key, each of its stamps held to be one."""
    stored = storage.get(cache_key(KB, PERSON, query))
    assert stored is not None, f"nothing is kept under {query}'s key"
    document = _JSON.validate_json(stored)
    assert isinstance(document, dict)
    entries = document["entries"]
    assert isinstance(entries, list)
    for entry in entries:
        assert isinstance(entry, list)
        assert len(entry) == 3
        stamp = entry[2]
        assert isinstance(stamp, int)
        assert not isinstance(stamp, bool)
        assert stamp >= 0
    return document


def entries_of(document: dict[str, JsonValue]) -> dict[str, JsonValue]:
    entries = document["entries"]
    assert isinstance(entries, list)
    return by_key((entry[0], entry[1]) for entry in entries if isinstance(entry, list))


def read_back[K: Hashable, V](persister: StoragePersister[K, V], storage: MemoryStorage, query: KeptQuery) -> dict[str, JsonValue]:
    """What `persister` keeps of what is kept under `query`'s key, as its own save writes it back."""
    kept = persister.load()
    if kept is None:
        return {}
    persister.save({key: persister.written(key, value) for key, value in kept.items()})
    return entries_of(written_under(storage, query))


def kept_of(query: KeptQuery, storage: MemoryStorage) -> dict[str, JsonValue]:
    """What the client's persister for `query` keeps of what `storage` holds."""
    kept = persisters(storage)
    match query:
        case "resource":
            return read_back(kept.resource, storage, query)
        case "annotations":
            return read_back(kept.annotations, storage, query)
        case "annotation":
            return read_back(kept.annotation, storage, query)
        case "entityTypes":
            return read_back(kept.entity_types, storage, query)
        case "tagSchemas":
            return read_back(kept.tag_schemas, storage, query)
        case _:
            assert_never(query)


class Owing(Protocol):
    """A cache that keeps its values, as a case reads it: whether it still owes what it holds, and its end."""

    @property
    def persistence_pending(self) -> bool: ...

    def dispose(self) -> None: ...


def holding[K: Hashable, V](
    persister: StoragePersister[K, V], key: TypeAdapter[K], value: TypeAdapter[V], held: list[Entry]
) -> Cache[K, V]:
    """A cache that keeps its values with `persister`, holding `held`: it owes their save."""
    cache = Cache[K, V](nothing_fetched, tasks=NothingRuns(), persister=persister)
    for held_key, held_value in held:
        cache.set(key.validate_python(held_key), value.validate_python(held_value))
    return cache


def held_by(query: KeptQuery, storage: SessionStorage, held: list[Entry]) -> Owing:
    """The client's cache of `query`, kept in `storage`, holding `held`."""
    kept = persisters(storage)
    match query:
        case "resource":
            return holding(kept.resource, _RESOURCE_ID, TypeAdapter(ResourceDescriptor), held)
        case "annotations":
            return holding(kept.annotations, _RESOURCE_ID, TypeAdapter(GetAnnotationsResponse), held)
        case "annotation":
            return holding(kept.annotation, _ANNOTATION_ID, TypeAdapter(Annotation), held)
        case "entityTypes":
            return holding(kept.entity_types, _WHOLE_KEY, TypeAdapter[list[str]](list[str]), held)
        case "tagSchemas":
            return holding(kept.tag_schemas, _WHOLE_KEY, TypeAdapter[list[TagSchema]](list[TagSchema]), held)
        case _:
            assert_never(query)


@pytest.mark.parametrize("case", TABLE.cases, ids=lambda case: case.name)
def test_a_load_keeps_what_the_shared_table_states(case: SessionCacheCasesCasesItem) -> None:
    storage = MemoryStorage()
    storage.set(cache_key(KB, PERSON, case.query), stored_as(case))
    assert kept_of(case.query, storage) == by_key(stated(case.kept))


@pytest.mark.parametrize("case", TABLE.writes, ids=lambda case: case.name)
def test_a_save_writes_what_the_shared_table_states(case: SessionCacheCasesWritesItem) -> None:
    storage = MemoryStorage()

    async def scenario() -> None:
        # It ends: what it owed is saved.
        held_by(case.query, storage, stated(case.held)).dispose()

    run(scenario())
    document = written_under(storage, case.query)
    assert set(document) == set(case.written.model_dump())
    assert document["version"] == case.written.version
    assert entries_of(document) == by_key(stated(case.written.entries))


@pytest.mark.parametrize("case", TABLE.refused_writes, ids=lambda case: case.name)
def test_a_save_the_storage_refuses_stays_owed_and_disposal_writes_what_the_shared_table_states(
    case: SessionCacheCasesRefusedWritesItem,
) -> None:
    storage = Refusing(cache_key(KB, PERSON, case.query), times=1)

    async def scenario() -> None:
        cache = held_by(case.query, storage, stated(case.held))
        # Its values stop changing, and it saves them: the storage refuses the write.
        await pass_time(SAVE_DEBOUNCE_MS / 1000 + 0.01, step=0.01)
        assert storage.refusals == 1
        assert storage.get(cache_key(KB, PERSON, case.query)) is None
        # Nothing it holds was kept, so it still owes their save.
        assert cache.persistence_pending
        # Disposal's flush is that save, and the storage takes it.
        cache.dispose()

    run(scenario())
    document = written_under(storage, case.query)
    assert set(document) == set(case.written.model_dump())
    assert document["version"] == case.written.version
    assert entries_of(document) == by_key(stated(case.written.entries))


@pytest.mark.parametrize("case", TABLE.places, ids=lambda case: case.name)
def test_a_load_of_the_streams_places_keeps_what_the_shared_table_states(case: SessionCacheCasesPlacesItem) -> None:
    storage = MemoryStorage()
    key = last_event_id_key(KB, PERSON)
    storage.set(key, stored_as(case))
    assert CoupledBookmarks(storage, key).load() == case.kept
