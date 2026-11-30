"""The tables a client keeps to, as generated: each says what its table says.

The stored table's keys are held by the examples it gives, each worked out
here from a knowledge base's id, a person's did and a query's name.
"""

from pathlib import PurePosixPath
from typing import get_args

from pydantic import BaseModel, JsonValue
from spec import SPEC, JsonObject, objects, read, text

from xynolog import error_codes, refresh, storage_keys, stored, timing
from xynolog import types as wire
from xynolog.channels import CHANNELS
from xynolog.namespaces import live
from xynolog.timing import ClientTiming, TransportTiming

CODES = read(SPEC / "errors/codes.json")


def stated(vocabulary: str) -> list[str]:
    """The codes a vocabulary of the error table lists."""
    table = CODES[vocabulary]
    assert isinstance(table, dict)
    return [text(entry["code"], "a code") for entry in objects(table["codes"], f"{vocabulary}'s codes")]


def test_each_vocabulary_is_its_table_s_codes_as_a_type_and_as_a_tuple() -> None:
    vocabularies = {
        "busRequest": (error_codes.BusRequestErrorCode, error_codes.BUS_REQUEST_ERROR_CODES),
        "transport": (error_codes.TransportErrorCode, error_codes.TRANSPORT_ERROR_CODES),
        "job": (error_codes.JobErrorCode, error_codes.JOB_ERROR_CODES),
        "session": (error_codes.XynologSessionErrorCode, error_codes.XYNOLOG_SESSION_ERROR_CODES),
        "signIn": (error_codes.SignInErrorCode, error_codes.SIGN_IN_ERROR_CODES),
        "kbIdentity": (error_codes.IdentityUnverifiableReason, error_codes.IDENTITY_UNVERIFIABLE_REASONS),
        "spanRefusal": (error_codes.SpanRefusal, error_codes.SPAN_REFUSALS),
        "control": (error_codes.ControlErrorCode, error_codes.CONTROL_ERROR_CODES),
    }
    assert set(vocabularies) == {name for name in CODES if name != "$comment"}
    for name, (union, listed) in vocabularies.items():
        assert list(get_args(union.__value__)) == stated(name)
        assert list(listed) == stated(name)


def test_a_wire_code_becomes_the_bus_code_that_restates_it_and_none_the_unrecognized_failure() -> None:
    bus = CODES["busRequest"]
    assert isinstance(bus, dict)
    restated = {
        text(entry["wire"], "a wire code"): text(entry["code"], "a code") for entry in objects(bus["codes"], "codes") if "wire" in entry
    }
    read: dict[str, wire.CommandErrorCode | None] = {
        code: wire.CommandError.model_validate({"message": "said", "code": code}).code for code in restated
    }
    assert {code: error_codes.bus_request_code_for_wire_code(as_read) for code, as_read in read.items()} == restated
    assert error_codes.bus_request_code_for_wire_code(None) == bus["unrecognizedFailure"]


def test_a_status_becomes_the_transport_code_the_table_gives_it() -> None:
    transport = CODES["transport"]
    assert isinstance(transport, dict)
    for entry in objects(transport["codes"], "codes"):
        code = text(entry["code"], "a code")
        status = entry.get("status")
        if isinstance(status, int):
            assert error_codes.transport_error_code_for_status(status) == code
        opens = entry.get("statusFrom")
        if isinstance(opens, int):
            assert error_codes.transport_error_code_for_status(opens) == code
            assert error_codes.transport_error_code_for_status(opens + 99) == code
    assert error_codes.transport_error_code_for_status(418) == transport["unclassified"]


def constant(name: str) -> str:
    """`refreshRetry` → `REFRESH_RETRY`."""
    return "".join(f"_{letter}" if letter.isupper() else letter for letter in name).upper()


def test_each_timing_entry_a_caller_sets_is_its_homes_default_and_every_other_a_constant_of_its_value() -> None:
    entries = objects(read(SPEC / "client/timing.json")["timing"], "timing")
    assert [text(entry["name"], "a name") for entry in entries] == list(timing.TIMING_NAMES)
    homes = {"client": ClientTiming(), "transport": TransportTiming()}
    for entry in entries:
        value = entry["value"]
        name = constant(text(entry["name"], "a name"))
        home = homes.get(text(entry.get("override", ""), "an override"))
        if home is None:
            held = getattr(timing, name)
        else:
            assert not hasattr(timing, name), f"{name} is set by its caller, and no constant of the table's"
            held = getattr(home, name.lower())
        if isinstance(value, dict):
            assert held == wire.RetryBudget(
                attempts=whole(value["attempts"]), initial_delay_ms=whole(value["initialDelayMs"]), max_delay_ms=whole(value["maxDelayMs"])
            )
        else:
            assert held == value


def whole(value: object) -> int:
    """`value`, which is a whole number."""
    assert isinstance(value, int)
    return value


def test_the_refresh_table_names_every_query_and_every_trigger() -> None:
    table = read(SPEC / "client/refresh.json")
    queries = [text(query["name"], "a query's name") for query in objects(table["queries"], "queries")]
    assert list(refresh.CACHE_QUERIES) == queries
    assert list(get_args(refresh.CacheQuery.__value__)) == queries

    rows = objects(table["refresh"], "refresh")
    triggers = list(dict.fromkeys(trigger_of(row) for row in rows))
    assert list(refresh.CACHE_REFRESH) == triggers
    assert list(get_args(refresh.CacheRefreshTrigger.__value__)) == triggers
    channels = list(dict.fromkeys(text(row["on"], "a channel") for row in rows if "on" in row))
    assert all(channel in CHANNELS for channel in channels)
    assert list(refresh.CACHE_REFRESH_CHANNELS) == channels
    assert list(get_args(refresh.CacheRefreshChannel.__value__)) == channels
    assert sum(len(held) for held in refresh.CACHE_REFRESH.values()) == len(rows)
    by_trigger = {str(trigger): held for trigger, held in refresh.CACHE_REFRESH.items()}
    for row in rows:
        names: JsonValue = row.get("names", {})
        assert isinstance(names, dict)
        assert any(
            held.reach == row.get("reach", "subject")
            and held.when == row.get("when")
            and way(held.names_resource) == names.get("resource")
            and way(held.names_annotation) == names.get("annotation")
            and way(held.carries) == row.get("carries")
            and list(held.refetches) == row.get("refetches", [])
            and list(held.writes) == row.get("writes", [])
            and list(held.removes) == row.get("removes", [])
            for held in by_trigger[trigger_of(row)]
        )


def trigger_of(row: JsonObject) -> str:
    """A row's trigger: the channel it is `on`, or what befalls the `stream`; one, and not both."""
    assert ("on" in row) != ("stream" in row), f"a row is on a channel or of the stream, and not both: {row}"
    return text(row["on"] if "on" in row else row["stream"], "a trigger")


def way(names: refresh.CacheRefreshWay | None) -> str | None:
    """A way as the table writes it: the names of the members on it, joined by dots."""
    return None if names is None else ".".join(names)


def test_the_kept_queries_are_one_list_and_it_is_those_the_refresh_table_marks_persisted_in_its_order() -> None:
    queries = objects(read(SPEC / "client/refresh.json")["queries"], "queries")
    persisted = [text(query["name"], "a query's name") for query in queries if query.get("persisted") is True]
    assert persisted
    assert list(stored.KEPT_QUERIES) == persisted
    assert list(get_args(stored.KeptQuery.__value__)) == persisted
    # One list: the refresh table's module keeps no second one.
    assert not hasattr(refresh, "PERSISTED_QUERIES")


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
    rows = {text(row["name"], "a query's name"): row for row in objects(read(SPEC / "client/refresh.json")["queries"], "queries")}
    # Every query has a value type, each the type alias its cache and its persister are typed with,
    # and a query the table gains has none until one is given it.
    assert list(live.CACHE_VALUES) == list(rows)
    for name, held in live.CACHE_VALUES.items():
        value = rows[name]["value"]
        assert isinstance(value, dict), name
        assert held.__value__ == held_type(text(value["$ref"], f"{name}'s value")), name


def test_each_key_prefix_s_example_in_the_stored_table_is_the_key_made_of_it() -> None:
    table = read(SPEC / "session/stored.json")

    def example(member: str) -> dict[str, str]:
        prefixed = table[member]
        assert isinstance(prefixed, dict)
        stated = prefixed["example"]
        assert isinstance(stated, dict)
        return {name: text(value, f"{member}'s example's {name}") for name, value in stated.items()}

    stream = example("lastEventIdKeyPrefix")
    assert storage_keys.last_event_id_key(stream["kbId"], storage_keys.person_key(stream["did"])) == stream["key"]
    query = example("cacheKeyPrefix")
    named: list[stored.KeptQuery] = [name for name in stored.KEPT_QUERIES if name == query["query"]]
    (kept,) = named
    assert storage_keys.cache_key(query["kbId"], storage_keys.person_key(query["did"]), kept) == query["key"]
