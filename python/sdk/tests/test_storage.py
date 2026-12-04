"""Where a client keeps what must outlive it: text under a key, and one cache's values as one document there."""

from collections.abc import Hashable, Mapping

import pytest
from kb import RESOURCE, descriptor
from pydantic import JsonValue, TypeAdapter

from xynolog.identifiers import ResourceId
from xynolog.storage import MemoryStorage, StoragePersister
from xynolog.testing import SharedStorage
from xynolog.timing import MAX_STORED_BYTES_COUNT
from xynolog.types import AccessToken, HttpStatus, ResourceDescriptor

KEY = "xynolog.cache.kb.resource"
_JSON = TypeAdapter[JsonValue](JsonValue)


def persister(storage: MemoryStorage) -> StoragePersister[ResourceId, ResourceDescriptor]:
    return StoragePersister(storage, KEY, key=ResourceId, value=ResourceDescriptor)


def save[K: Hashable, V](kept: StoragePersister[K, V], entries: Mapping[K, V]) -> None:
    """Save `entries` as a cache saves them: each value as the persister writes it."""
    kept.save({key: kept.written(key, value) for key, value in entries.items()})


def at(monkeypatch: pytest.MonkeyPatch, milliseconds: int) -> None:
    """Make it `milliseconds` since the epoch."""
    monkeypatch.setattr("xynolog.storage.time.time", lambda: milliseconds / 1000)


def test_storage_in_memory_holds_text_by_key() -> None:
    storage = MemoryStorage()
    assert storage.get("a") is None
    storage.set("a", "one")
    storage.set("b", "two")
    storage.set("a", "three")
    assert (storage.get("a"), storage.get("b")) == ("three", "two")
    storage.delete("a")
    storage.delete("never there")
    assert (storage.get("a"), storage.get("b")) == (None, "two")


def test_a_caches_values_are_kept_as_one_document_as_the_wire_had_them_and_come_back_as_they_were(monkeypatch: pytest.MonkeyPatch) -> None:
    storage = MemoryStorage()
    assert persister(storage).load() is None

    # A description as the knowledge base gave it: with a member the schema does not name, and without those it left out.
    said = {**descriptor(RESOURCE), "addedByALaterRelease": {"kept": True}}
    resource = ResourceDescriptor.model_validate(said)
    at(monkeypatch, 1_000)
    save(persister(storage), {RESOURCE: resource})
    stored = storage.get(KEY)
    assert stored is not None
    assert _JSON.validate_json(stored) == {"version": 1, "entries": [[RESOURCE, said, 1_000]]}

    kept = persister(storage).load()
    assert kept is not None
    assert kept == {RESOURCE: resource}
    assert isinstance(next(iter(kept)), ResourceId)
    # What it left out is still left out, so it is written back as it came.
    assert kept[RESOURCE].model_fields_set == resource.model_fields_set
    assert kept[RESOURCE].model_dump(mode="json", exclude_unset=True) == said


def test_an_entry_keeps_the_time_its_value_was_received(monkeypatch: pytest.MonkeyPatch) -> None:
    storage = MemoryStorage()
    keeping = persister(storage)
    other = ResourceId("res-2")
    one, two = ResourceDescriptor.model_validate(descriptor(RESOURCE)), ResourceDescriptor.model_validate(descriptor(other))

    def entries() -> JsonValue:
        stored = storage.get(KEY)
        assert stored is not None
        document = _JSON.validate_json(stored)
        assert isinstance(document, dict)
        return document["entries"]

    at(monkeypatch, 1_000)
    save(keeping, {RESOURCE: one})
    at(monkeypatch, 2_000)
    save(keeping, {RESOURCE: one, other: two})
    assert entries() == [[RESOURCE, descriptor(RESOURCE), 1_000], [other, descriptor(other), 2_000]]
    # A value that changed is written now; one that is gone is gone.
    at(monkeypatch, 3_000)
    renamed = ResourceDescriptor.model_validate(descriptor(other, "Renamed"))
    save(keeping, {other: renamed})
    assert entries() == [[other, descriptor(other, "Renamed"), 3_000]]

    # The next life's persister knows when each was received from the document, not from having written it.
    at(monkeypatch, 4_000)
    later = persister(storage)
    assert later.load() == {other: renamed}
    save(later, {other: renamed, RESOURCE: one})
    assert entries() == [[other, descriptor(other, "Renamed"), 3_000], [RESOURCE, descriptor(RESOURCE), 4_000]]


@pytest.mark.parametrize(
    "stored",
    [
        "not json",
        "[1, 2]",
        '{"version": 2, "entries": []}',
        '{"version": "1", "entries": []}',
        '{"entries": []}',
        '{"version": 1}',
        '{"version": 1, "entries": {"res-1": {}}}',
        # Python finds the integer 1 equal to `True`, and holds a bool to be an int: a bool is no number here.
        '{"version": true, "entries": []}',
        '{"version": 1, "entries": [["res-1", {}, true]]}',
        # A bare NaN or infinity is no JSON (RFC 8259 § 6), wherever the document holds it.
        '{"version": 1, "entries": [["res-1", {"percentage": NaN}, 1]]}',
        '{"version": 1, "entries": [["res-1", {"percentage": Infinity}, 1]]}',
        '{"version": 1, "entries": [["res-1", {"percentage": -Infinity}, 1]]}',
    ],
)
def test_a_document_whose_structure_is_not_a_cache_documents_reads_as_nothing_kept(stored: str) -> None:
    storage = MemoryStorage()
    storage.set(KEY, stored)
    assert persister(storage).load() is None


def test_an_entry_that_is_not_this_caches_shape_is_one_it_never_kept() -> None:
    storage = MemoryStorage()
    good = _JSON.dump_json([RESOURCE, descriptor(RESOURCE), 5]).decode()
    entries = [
        '["not an id", {"@context": "https://schema.org", "@id": "res-9", "name": "n", "representations": []}, 5]',
        '["res-3", {"name": "a description with no id"}, 5]',
        # The model reads the null as absent; the table allows a description only a text.
        '["res-4", {"@context": "https://schema.org", "@id": "res-4", "name": "n", "description": null, "representations": []}, 5]',
        good,
    ]
    storage.set(KEY, '{"version": 1, "entries": [' + ", ".join(entries) + "]}")
    assert persister(storage).load() == {RESOURCE: ResourceDescriptor.model_validate(descriptor(RESOURCE))}


def test_a_kept_value_of_a_schema_that_holds_a_text_or_a_number_is_held_to_its_own_schema() -> None:
    # What the types decode alone takes an empty token and a status below 100.
    assert TypeAdapter(AccessToken).validate_python("") == ""
    assert TypeAdapter(HttpStatus).validate_python(99) == 99
    storage = MemoryStorage()
    storage.set("held-token", '{"version": 1, "entries": [["good", "token", 5], ["empty", "", 5]]}')
    storage.set("held-status", '{"version": 1, "entries": [["good", 404, 5], ["low", 99, 5]]}')
    tokens = StoragePersister(storage, "held-token", key=str, value=AccessToken)
    assert tokens.load() == {"good": "token"}, "an access token is at least one character"
    statuses = StoragePersister(storage, "held-status", key=str, value=HttpStatus)
    assert statuses.load() == {"good": 404}, "an HTTP status is at least 100"


def test_a_value_that_is_no_shape_of_the_protocol_is_refused_as_the_persister_is_made() -> None:
    with pytest.raises(TypeError):
        StoragePersister(MemoryStorage(), KEY, key=ResourceId, value=dict[str, int])


def test_a_document_too_large_loses_the_entries_received_longest_ago_until_it_fits(
    monkeypatch: pytest.MonkeyPatch,
) -> None:
    ids = [ResourceId(f"res-{n}") for n in range(1, 5)]

    def named(each: ResourceId, length: int) -> ResourceDescriptor:
        return ResourceDescriptor.model_validate(descriptor(each, "x" * length))

    def kept(storage: MemoryStorage) -> list[JsonValue]:
        stored = storage.get(KEY)
        assert stored is not None
        document = _JSON.validate_json(stored)
        assert isinstance(document, dict)
        entries = document["entries"]
        assert isinstance(entries, list)
        return [entry[0] for entry in entries if isinstance(entry, list)]

    # Named at such length that a document of the first three is as large as one may be, and four do not fit.
    measuring = MemoryStorage()
    at(monkeypatch, 1_000)
    save(persister(measuring), {each: named(each, 1) for each in ids[:3]})
    stored = measuring.get(KEY)
    assert stored is not None
    spare = MAX_STORED_BYTES_COUNT - len(stored.encode())
    lengths = {each: 1 + spare // 3 + (spare % 3 if each == ids[0] else 0) for each in ids}
    values = {each: named(each, lengths[each]) for each in ids}

    storage = MemoryStorage()
    keeping = persister(storage)
    # Written at different times, the second-written first in the mapping.
    at(monkeypatch, 1_000)
    save(keeping, {ids[0]: values[ids[0]]})
    at(monkeypatch, 2_000)
    save(keeping, {ids[1]: values[ids[1]], ids[0]: values[ids[0]]})
    at(monkeypatch, 3_000)
    save(keeping, {ids[2]: values[ids[2]], ids[1]: values[ids[1]], ids[0]: values[ids[0]]})
    assert sorted(kept(storage), key=str) == ids[:3]
    assert len((storage.get(KEY) or "").encode()) == MAX_STORED_BYTES_COUNT

    # A fourth does not fit: the one written longest ago goes, wherever the mapping has it.
    at(monkeypatch, 4_000)
    save(keeping, {ids[3]: values[ids[3]], ids[2]: values[ids[2]], ids[1]: values[ids[1]], ids[0]: values[ids[0]]})
    assert kept(storage) == [ids[1], ids[2], ids[3]]
    # What went is forgotten: kept again, it is as new as when it came back.
    at(monkeypatch, 5_000)
    save(keeping, {ids[0]: values[ids[0]], ids[3]: values[ids[3]]})
    stored = storage.get(KEY)
    assert stored is not None
    document = _JSON.validate_json(stored)
    assert isinstance(document, dict)
    assert document["entries"] == [
        [each, descriptor(each, "x" * lengths[each]), written] for each, written in ((ids[0], 5_000), (ids[3], 4_000))
    ]

    # A document no entry fits in keeps none, and is still a document.
    alone = MemoryStorage()
    save(persister(alone), {ids[0]: named(ids[0], MAX_STORED_BYTES_COUNT)})
    assert kept(alone) == []
    assert persister(alone).load() == {}


def test_an_update_is_given_what_is_stored_and_stores_what_it_says() -> None:
    storage = MemoryStorage()
    given: list[str | None] = []

    def appended(stored: str | None) -> str:
        given.append(stored)
        return f"{stored or ''}+"

    storage.update("a", appended)
    storage.update("a", appended)
    assert given == [None, "+"]
    assert storage.get("a") == "++"

    # Saying nothing removes the key.
    storage.update("a", lambda stored: None)
    assert storage.get("a") is None


def test_storage_in_memory_has_no_other_context_to_hear() -> None:
    assert MemoryStorage().subscribe(lambda key, value: None) is None


def test_each_context_of_a_shared_storage_hears_what_the_others_write_and_never_what_it_writes() -> None:
    here = SharedStorage()
    there = here.context()
    elsewhere = here.context()
    heard_here: list[tuple[str, str | None]] = []
    heard_there: list[tuple[str, str | None]] = []
    here.subscribe(lambda key, value: heard_here.append((key, value)))
    stop_there = there.subscribe(lambda key, value: heard_there.append((key, value)))
    assert stop_there is not None

    here.set("a", "one")
    there.update("a", lambda stored: f"{stored}, two")
    elsewhere.delete("a")

    # Every context reads the same values.
    assert (here.get("a"), there.get("a"), elsewhere.get("a")) == (None, None, None)
    assert heard_here == [("a", "one, two"), ("a", None)]
    assert heard_there == [("a", "one"), ("a", None)]

    # A subscription that has ended hears nothing.
    stop_there()
    elsewhere.set("b", "three")
    assert heard_there == [("a", "one"), ("a", None)]
    assert heard_here[-1] == ("b", "three")
    assert there.get("b") == "three"
