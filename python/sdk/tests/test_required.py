"""What the table of what each schema requires holds a value to, besides its kinds and its members: read as every SDK reads it."""

import pytest
from fault_said_rows import FAULT_SAID_ROWS
from pydantic import JsonValue, TypeAdapter

from xynolog.identifiers import ResourceId
from xynolog.model import json_value
from xynolog.required import UNDECODED, Bounds, bounds_of, fault_of, read_as, reader_of, said
from xynolog.types import (
    BrowseProfilesRequest,
    BusPingMessage,
    ConformanceStep,
    Engine,
    Fault,
    GatherAnnotationOptions,
    GatheredContext,
    GenerationJobParams,
    GenerationJobRequest,
    Inference,
    JobProgress,
    Metadata,
    RunInstance,
    Target,
    WorkerConfig,
    WorkerKnowledgeBaseConfig,
)


def malformed(member: str) -> Fault:
    return Fault(member=member, reason="malformed")


def lacks(member: str) -> Fault:
    return Fault(member=member, reason="lacks")


_NOTHING_DECODES: TypeAdapter[int] = TypeAdapter(int)
"""A decoder that refuses every value it is given that is no whole number."""


@pytest.mark.parametrize(("fault", "words"), FAULT_SAID_ROWS)
def test_each_fault_is_said_in_the_words_of_protocols_table(fault: Fault, words: str) -> None:
    assert said(fault) == words


def test_a_text_that_is_no_json_and_a_value_its_decoder_refuses_are_malformed_and_a_fault_the_table_states_comes_first() -> None:
    ping = BusPingMessage.model_validate
    assert read_as(BusPingMessage, b"{not json", ping) == UNDECODED
    assert read_as(BusPingMessage, b'{"event":"ping","data":""}', _NOTHING_DECODES.validate_python) == UNDECODED
    # The table's fault, where it states one, is the one said, whatever the decoder would have made of it.
    assert read_as(BusPingMessage, b'{"event":"pong","data":""}', _NOTHING_DECODES.validate_python) == malformed("event")
    assert read_as(BusPingMessage, b'{"event":"ping","data":""}', ping) == BusPingMessage(event="ping", data="")


@pytest.mark.parametrize("word", ["NaN", "Infinity", "-Infinity"])
def test_a_text_that_holds_a_bare_nan_or_infinity_is_no_json(word: str) -> None:
    text = f'{{"percentage":{word}}}'
    with pytest.raises(ValueError, match="at line 1 column"):
        json_value(text)
    assert read_as(JobProgress, text, JobProgress.model_validate) == UNDECODED
    assert read_as(JobProgress, '{"percentage":0.5}', JobProgress.model_validate) == JobProgress(percentage=0.5)


@pytest.mark.parametrize("number", ["1e400", "-1e400", "1" + "0" * 400, "1e9223372036854775808"])
def test_a_text_that_holds_a_number_past_the_greatest_double_is_no_json(number: str) -> None:
    text = f'{{"title":"A summary","storageUri":"file://a-summary.md","temperature":{number}}}'
    with pytest.raises(ValueError, match="past the greatest finite double is no JSON"):
        json_value(text)
    # Wherever it is held, and whether or not a schema names its member.
    with pytest.raises(ValueError, match="past the greatest finite double is no JSON"):
        json_value(f'{{"unnamed":[1,{{"deeper":{number}}}]}}')
    assert read_as(GenerationJobRequest, text, GenerationJobRequest.model_validate) == UNDECODED


def test_the_greatest_double_is_a_number() -> None:
    assert json_value('{"temperature":1.7976931348623157e308}') == {"temperature": 1.7976931348623157e308}


@pytest.mark.parametrize(("name", "string"), [("a\x01b", "a"), ("a", "a\x1fb")])
def test_a_text_that_holds_a_raw_control_character_in_a_string_is_no_json(name: str, string: str) -> None:
    with pytest.raises(ValueError, match="control character"):
        json_value(f'{{"{name}":"{string}"}}')


def test_a_raw_delete_and_an_escaped_control_character_are_held() -> None:
    assert json_value('{"a\x7fb":"a\\u0001b"}') == {"a\x7fb": "a\x01b"}


def test_a_value_is_one_of_its_values_of_its_form_and_of_its_size() -> None:
    cases: list[tuple[object, JsonValue, Fault | None]] = [
        (BusPingMessage, {"event": "ping", "data": ""}, None),
        (BusPingMessage, {"event": "pong", "data": ""}, malformed("event")),
        (BusPingMessage, {"event": "ping", "data": "x"}, malformed("data")),
        (BrowseProfilesRequest, {"dids": ["did:web:example.org"]}, None),
        (BrowseProfilesRequest, {"dids": ["did:\U0001f600"]}, None),
        (BrowseProfilesRequest, {"dids": []}, malformed("dids")),
        (BrowseProfilesRequest, {"dids": ["web:example.org"]}, malformed("dids")),
        (BrowseProfilesRequest, {"dids": ["did:web:a b"]}, malformed("dids")),
        (GatherAnnotationOptions, {"contextWindow": 100.0}, None),
        (GatherAnnotationOptions, {"contextWindow": 5000}, None),
        (GatherAnnotationOptions, {"contextWindow": 99}, malformed("contextWindow")),
        (GatherAnnotationOptions, {"contextWindow": 5001}, malformed("contextWindow")),
    ]
    for declared, value, fault in cases:
        assert fault_of(declared, value) == fault, value


type _Ids = list[ResourceId]
"""An alias that names no schema: what it stands for."""


def test_an_id_an_alias_a_list_and_a_primitive_are_each_held_as_go_holds_them() -> None:
    cases: list[tuple[object, JsonValue, Fault | None]] = [
        (ResourceId, "res-1", None),
        (ResourceId, "res 1", malformed("")),
        (_Ids, ["res-1", "res-2"], None),
        (_Ids, ["res-1", "res 2"], malformed("")),
        (_Ids, "res-1", malformed("")),
        (list[str], ["a", "b"], None),
        (list[str], ["a", 1], malformed("")),
        (bool, True, None),
        (int, 1.5, malformed("")),
        (float, 1.5, None),
    ]
    for declared, value, fault in cases:
        assert fault_of(declared, value) == fault, (declared, value)


def test_what_is_no_shape_of_the_protocol_is_refused() -> None:
    for declared in (dict[str, int], bytes, object):
        with pytest.raises(TypeError):
            reader_of(declared)


def test_a_closed_object_carries_no_member_it_does_not_name() -> None:
    assert fault_of(BrowseProfilesRequest, {"dids": ["did:web:example.org"], "more": 1}) == malformed("more")
    assert fault_of(BrowseProfilesRequest, {"dids": [], "more": 1}) == malformed("dids")
    assert fault_of(Engine, {"provider": "ollama", "more": 1}) == Fault(member="model", reason="lacks")
    assert fault_of(BrowseProfilesRequest, {"dids": ["did:web:example.org"], "\U0001f600": 1, "｡": 1}) == malformed("｡")


def test_a_patterns_group_is_one_of_its_alternatives_repeated_as_often_as_it_says() -> None:
    cases: list[tuple[object, JsonValue, Fault | None]] = [
        (ConformanceStep, {"wire": "GET /"}, None),
        (ConformanceStep, {"wire": "PATCH /kb/x"}, None),
        (ConformanceStep, {"wire": "GET /kb\nx"}, None),
        # A union none of whose variants a value is has its first variant's fault.
        (ConformanceStep, {"wire": "HEAD /"}, lacks("let")),
        (ConformanceStep, {"wire": "GET"}, lacks("let")),
        (ConformanceStep, {"wire": " GET /"}, lacks("let")),
        (RunInstance, "a", None),
        (RunInstance, "one-two-3", None),
        (RunInstance, "one--two", malformed("")),
        (RunInstance, "one-", malformed("")),
        (RunInstance, "-one", malformed("")),
        # Longer than a reader that calls itself for each repetition reads.
        (RunInstance, "a" + "-b" * 100_000, None),
        (RunInstance, "a" + "-b" * 100_000 + "-", malformed("")),
        (Metadata, {"name": "a"}, None),
        (Metadata, {"name": "a-b-c"}, None),
        (Metadata, {"name": "a-"}, malformed("name")),
    ]
    for declared, value, fault in cases:
        assert fault_of(declared, value) == fault, value


def test_an_object_carries_no_set_of_members_it_may_not_carry_all_of() -> None:
    assert fault_of(Target, {"kind": "local", "root": "/x"}) is None
    assert fault_of(Target, {"kind": "codespace", "repo": "a/b"}) is None
    assert fault_of(Target, {"kind": "local", "root": "/x", "repo": "a/b"}) == malformed("")
    assert fault_of(Target, {"kind": "local", "root": "/x", "repo": None}) == malformed("repo")


def test_an_objects_members_are_as_many_and_named_as_it_says() -> None:
    def inference(providers: JsonValue) -> JsonValue:
        return {
            "apiVersion": "xynolog.org/v1alpha1",
            "kind": "Inference",
            "metadata": {"name": "local"},
            "spec": {"providers": providers, "engines": {"jobs": {}, "actors": {}}},
        }

    assert fault_of(Inference, inference({"anthropic": {}})) is None
    assert fault_of(Inference, inference({})) == malformed("spec.providers")
    assert fault_of(Inference, inference({"anthropic": {}, "acme": {}})) == malformed("spec.providers.acme")
    assert fault_of(Inference, inference({"anthropic": 5})) == malformed("spec.providers")
    assert fault_of(Inference, inference({"acme": 5})) == malformed("spec.providers.acme")


def test_a_map_holds_no_more_members_than_it_says() -> None:
    def context(types: int) -> JsonValue:
        return {
            "focus": {
                "kind": "resource",
                "resource": {"@context": "https://schema.org/", "@id": "res-1", "name": "A page", "representations": []},
            },
            "graph": {"nodes": [], "edges": []},
            "metadata": {"entityTypeFrequencies": {f"Type{n}": 1 for n in range(types)}},
        }

    assert fault_of(GatheredContext, context(100)) is None
    assert fault_of(GatheredContext, context(101)) == malformed("metadata.entityTypeFrequencies")


def test_a_members_bounds_are_the_tables() -> None:
    unbounded = Bounds(min_length=None, max_length=None, minimum=None, maximum=None, min_items=None, max_items=None)
    assert bounds_of(BrowseProfilesRequest, "dids") == Bounds(
        min_length=None, max_length=None, minimum=None, maximum=None, min_items=1, max_items=500
    )
    assert bounds_of(GatherAnnotationOptions, "contextWindow") == Bounds(
        min_length=None, max_length=None, minimum=100, maximum=5000, min_items=None, max_items=None
    )
    assert bounds_of(BusPingMessage, "event") == unbounded
    assert bounds_of(BusPingMessage, "data").max_length == 0
    assert bounds_of(WorkerKnowledgeBaseConfig, "identity.issuer").min_length == 1
    assert bounds_of(WorkerConfig, "knowledgeBases").min_items == 1
    assert bounds_of(WorkerConfig, "knowledgeBases.engines").min_items == 1
    assert bounds_of(WorkerConfig, "knowledgeBases.identity.clientId").min_length == 1
    assert bounds_of(GenerationJobParams, "storageUri").min_length == 1
    with pytest.raises(KeyError):
        bounds_of(BrowseProfilesRequest, "more")
