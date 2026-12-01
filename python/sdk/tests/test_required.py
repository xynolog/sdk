"""What the table of what each schema requires holds a value to, besides its kinds and its members: read as every SDK reads it."""

import pytest
from pydantic import JsonValue, TypeAdapter

from xynolog.identifiers import ResourceId
from xynolog.model import WireModel
from xynolog.required import UNDECODED, Bounds, bounds_of, fault_of, read_as, reader_of, said
from xynolog.types import (
    BrowseProfilesRequest,
    BrowseResourcesResult,
    BusPingMessage,
    ConformanceStep,
    Fault,
    GatherAnnotationOptions,
    GenerationJobParams,
    Inference,
    JobStartCommand,
    JobStatusResult,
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


def test_a_text_that_is_no_json_and_a_value_its_decoder_refuses_are_malformed_and_a_fault_the_table_states_comes_first() -> None:
    ping = BusPingMessage.model_validate
    assert read_as(BusPingMessage, b"{not json", ping) == UNDECODED
    assert read_as(BusPingMessage, b'{"event":"ping","data":""}', _NOTHING_DECODES.validate_python) == UNDECODED
    assert said(UNDECODED) == "it is malformed"
    # The table's fault, where it states one, is the one said, whatever the decoder would have made of it.
    assert read_as(BusPingMessage, b'{"event":"pong","data":""}', _NOTHING_DECODES.validate_python) == malformed("event")
    assert read_as(BusPingMessage, b'{"event":"ping","data":""}', ping) == BusPingMessage(event="ping", data="")


@pytest.mark.parametrize(
    ("declared", "text"),
    [
        # An integer is a number with no fractional part, as the table reads one: pydantic takes a float as an int only within 64 bits.
        (JobStartCommand, b'{"resourceId":"r1","jobId":"job-1","jobType":"mark","attempt":1e300}'),
        (JobStartCommand, b'{"resourceId":"r1","jobId":"job-1","jobType":"mark","attempt":9223372036854775808.0}'),
        # A number is any number: pydantic takes no int as a float that a float cannot hold.
        (BrowseResourcesResult, b'{"response":{"resources":[],"offset":0,"limit":10,"total":1' + b"0" * 400 + b"}}"),
        # A user id's pattern is `^did:\S+$`, whose `\s` the table reads as ECMA-262 does and the id's own rule as Python's
        # `re` does, which takes U+001C to U+001F and U+0085 for white space too.
        *(
            (
                JobStatusResult,
                b'{"response":{"jobId":"job-1","type":"mark","status":"complete","userId":"did:web:a'
                + space
                + b'b","created":"2026-01-01T00:00:00.000Z","result":{}}}',
            )
            for space in (b"\\u001c", b"\\u001f", b"\\u0085")
        ),
    ],
)
def test_a_value_the_table_passes_that_its_generated_decoder_refuses_is_malformed(declared: type[WireModel], text: bytes) -> None:
    # Each is a disagreement between the table and the generated decoder, which `decoded_as` says as malformed:
    # the table finds no fault in the value, and pydantic refuses it.
    assert fault_of(declared, TypeAdapter(JsonValue).validate_json(text)) is None
    assert read_as(declared, text, declared.model_validate) == UNDECODED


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
    assert fault_of(BrowseProfilesRequest, {"more": 1}) == Fault(member="dids", reason="lacks")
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
