"""The bus log: with `XYNOLOG_BUS_LOG` set, a line on stderr for each frame a transport sends or receives, each read and each upload.

Every Xynolog SDK writes it, in one form, so that the lines of several
processes read as one timeline (`protocol/contract/EVENT-BUS.md` § Wire format).
The form is held here, and so is each place a transport writes one. A line
never holds a credential: what a line shows of a payload is the table every
bus log runs (`protocol/specs/src/bus/log-cases.json`), which lists the names a
credential is withheld under.
"""

import re
from collections.abc import AsyncGenerator, Generator, Iterator
from contextlib import aclosing
from itertools import combinations
from typing import Final, TypeAliasType, get_args

import pytest
import xynolog_protocol_data
from aio import run, settle, soon
from checkout import PACKAGE, PROTOCOL
from gateway_server import Answer, GatewayServer
from json_values import JsonObject
from pydantic import JsonValue, TypeAdapter
from shown import CARRIED, parts_of
from xynolog_protocol_data import BusLogCasesCasesItem

from xynolog import model, telemetry
from xynolog._bus_log import bus_lingered, bus_log, enabled
from xynolog._bus_log_line import BUS_PARTS, BusPart
from xynolog.channels import CHANNELS
from xynolog.errors import XynologError
from xynolog.http import HttpTransport, TransportTiming
from xynolog.identifiers import ConversationId, ResourceId, RunId, TurnId
from xynolog.model import WireModel
from xynolog.service_tables import SERVICE_TELEMETRY_LOG_LINES
from xynolog.transport import byte_source_of
from xynolog.types import (
    ProducedBytes,
    PutAnchoredTextRequest,
    PutBinaryRequest,
    PutGivenTextRequest,
    PutMessageRequest,
    PutRepresentationRequest,
    RetryBudget,
    TraceCarrier,
)
from xynolog.watched import Variable, reached

QUICK: Final = TransportTiming(
    reconnect_ms=10, lazy_remove_ms=10, linger_ms=10, emit_retry=RetryBudget(attempts=2, initial_delay_ms=1, max_delay_ms=1)
)
RESOURCE: Final = ResourceId("res-1")
CORRELATION: Final = "a89a670a-1b2c-4d3e-8f90-123456789abc"
TRACE: Final = TraceCarrier(traceparent="00-8f3ca4ed5a6b7c8d9e0f112233445566-b7ad6b7169203331-01")


@pytest.fixture
def logging_the_bus(monkeypatch: pytest.MonkeyPatch) -> Generator[None]:
    """The variable set, for a process that has not yet read it."""
    monkeypatch.setenv("XYNOLOG_BUS_LOG", "1")
    enabled.cache_clear()
    yield
    enabled.cache_clear()


@pytest.fixture
def not_logging_the_bus(monkeypatch: pytest.MonkeyPatch) -> Generator[None]:
    """The variable not set, for a process that has not yet read it."""
    monkeypatch.delenv("XYNOLOG_BUS_LOG", raising=False)
    enabled.cache_clear()
    yield
    enabled.cache_clear()


def written(capsys: pytest.CaptureFixture[str]) -> list[str]:
    """Every line written to stderr so far."""
    return capsys.readouterr().err.splitlines()


# ── a line ──────────────────────────────────────────────────────────────


@pytest.mark.usefixtures("logging_the_bus")
def test_a_line_is_the_operation_the_channel_and_the_payload_as_json_all_on_one_line_of_stderr(
    capsys: pytest.CaptureFixture[str],
) -> None:
    bus_log(
        "EMIT",
        "beckon:focus",
        {"resourceId": "res-1", "annotationId": "a-1", "said": "two\nlines", "naïve": [1, {"left": None, "right": True}]},
        scope=None,
        correlation_id=None,
        trace=None,
    )
    captured = capsys.readouterr()
    assert captured.err == (
        '[bus EMIT] beckon:focus {"resourceId":"res-1","annotationId":"a-1","said":"two\\nlines","naïve":[1,{"left":null,"right":true}]}\n'
    )
    assert captured.out == ""


@pytest.mark.usefixtures("logging_the_bus")
def test_a_line_says_the_scope_the_first_eight_of_the_correlation_id_and_of_the_trace_each_where_there_is_one(
    capsys: pytest.CaptureFixture[str],
) -> None:
    bus_log("RECV", "mark:added", {}, scope=RESOURCE, correlation_id=None, trace=None)
    bus_log("EMIT", "job:claim", {}, scope=None, correlation_id=CORRELATION, trace=None)
    # A correlation id that is nothing is none.
    bus_log("EMIT", "job:claim", {}, scope=None, correlation_id="", trace=None)
    bus_log("EMIT", "job:report-progress", {}, scope=None, correlation_id=None, trace=TRACE)
    bus_log("RECV", "mark:added", {"n": 1}, scope=RESOURCE, correlation_id=CORRELATION, trace=TRACE)
    assert written(capsys) == [
        "[bus RECV] mark:added scope=res-1 {}",
        "[bus EMIT] job:claim cid=a89a670a {}",
        "[bus EMIT] job:claim {}",
        "[bus EMIT] job:report-progress trace=8f3ca4ed {}",
        '[bus RECV] mark:added scope=res-1 cid=a89a670a trace=8f3ca4ed {"n":1}',
    ]


@pytest.mark.usefixtures("logging_the_bus")
def test_a_lingering_frame_is_a_line_of_its_channel_and_the_tables_note_and_nothing_else(capsys: pytest.CaptureFixture[str]) -> None:
    bus_lingered("beckon:focus")
    assert written(capsys) == ["[bus LINGER] beckon:focus delivered on superseded connection"]


BUS: Final = SERVICE_TELEMETRY_LOG_LINES.bus
GIVEN: Final[dict[BusPart, str]] = {"scope": RESOURCE, "correlationId": CORRELATION, "traceId": TRACE.traceparent.split("-")[1]}
"""What each part is given, in full, when a line has one."""


@pytest.mark.parametrize("parts", [given for count in range(len(BUS_PARTS) + 1) for given in combinations(BUS_PARTS, count)], ids=repr)
@pytest.mark.usefixtures("logging_the_bus")
def test_a_line_is_the_tables_head_then_each_part_there_is_in_the_tables_order_and_characters_then_the_payload(
    parts: tuple[BusPart, ...], capsys: pytest.CaptureFixture[str]
) -> None:
    assert set(GIVEN) == set(BUS_PARTS)
    bus_log(
        "RECV",
        "mark:added",
        {},
        scope=RESOURCE if "scope" in parts else None,
        correlation_id=CORRELATION if "correlationId" in parts else None,
        trace=TRACE if "traceId" in parts else None,
    )
    shown = [
        row.text.replace(f"{{{part}}}", GIVEN[part][: row.characters]) for row in BUS.parts for part in parts if f"{{{part}}}" in row.text
    ]
    assert len(shown) == len(parts)
    assert written(capsys) == [f"{BUS.line.replace('{op}', 'RECV').replace('{channel}', 'mark:added')}{''.join(shown)} {{}}"]


@pytest.mark.usefixtures("not_logging_the_bus")
def test_unset_nothing_is_written(capsys: pytest.CaptureFixture[str]) -> None:
    bus_log("EMIT", "beckon:focus", {"resourceId": "res-1", "annotationId": "a-1"}, scope=None, correlation_id=None, trace=None)
    bus_lingered("beckon:focus")
    assert capsys.readouterr().err == ""


@pytest.mark.parametrize(("value", "lines"), [("", 0), ("1", 1), ("0", 1), ("false", 1), (" ", 1)])
def test_set_is_any_value_that_is_not_empty(
    monkeypatch: pytest.MonkeyPatch, capsys: pytest.CaptureFixture[str], value: str, lines: int
) -> None:
    monkeypatch.setenv("XYNOLOG_BUS_LOG", value)
    enabled.cache_clear()
    try:
        bus_log("EMIT", "beckon:focus", {"resourceId": "res-1"}, scope=None, correlation_id=None, trace=None)
        assert len(written(capsys)) == lines
    finally:
        enabled.cache_clear()


def test_the_variable_is_read_once_when_the_first_line_would_be_written(
    monkeypatch: pytest.MonkeyPatch, capsys: pytest.CaptureFixture[str]
) -> None:
    monkeypatch.setenv("XYNOLOG_BUS_LOG", "1")
    enabled.cache_clear()
    try:
        bus_log("EMIT", "beckon:focus", {"resourceId": "res-1"}, scope=None, correlation_id=None, trace=None)
        # What the process is started with decides: the variable changed afterwards changes nothing.
        monkeypatch.delenv("XYNOLOG_BUS_LOG")
        bus_log("EMIT", "beckon:focus", {"resourceId": "res-1"}, scope=None, correlation_id=None, trace=None)
        assert len(written(capsys)) == 2
    finally:
        enabled.cache_clear()


@pytest.mark.usefixtures("logging_the_bus")
def test_the_lines_the_readme_shows_are_lines_the_log_writes(capsys: pytest.CaptureFixture[str]) -> None:
    bus_log("EMIT", "job:claim", {"worker": "9b2f6c1e-5d3a-4f0b-8a57-2c1e7d94b6f3"}, correlation_id=CORRELATION, scope=None, trace=None)
    bus_log(
        "RECV",
        "job:claim-failed",
        {"code": "none-pending", "message": "No pending job matches"},
        correlation_id=CORRELATION,
        scope=None,
        trace=None,
    )
    shown = (PACKAGE / "README.md").read_text(encoding="utf-8")
    lines = written(capsys)
    assert len(lines) == 2
    for line in lines:
        assert f"\n{line}\n" in shown


# ── a credential ────────────────────────────────────────────────────────

TABLE: Final = xynolog_protocol_data.bus_log_cases(PROTOCOL)
NAMES: Final = TABLE.names
CASES: Final = TABLE.cases
JSON: Final = TypeAdapter[JsonValue](JsonValue)


def shown_of(payload: JsonObject, capsys: pytest.CaptureFixture[str]) -> JsonValue:
    """What the line this log writes of `payload` shows of it."""
    # The rule reads a name and no channel: every line here is written on this one.
    bus_log("EMIT", "yield:clone-create", payload, scope=None, correlation_id=None, trace=None)
    line = capsys.readouterr().err
    said = "[bus EMIT] yield:clone-create "
    assert line.startswith(said)
    assert line.endswith("\n")
    return JSON.validate_json(line.removeprefix(said))


@pytest.mark.usefixtures("logging_the_bus")
@pytest.mark.parametrize("case", CASES, ids=lambda case: case.why)
def test_a_line_shows_of_a_payload_what_the_table_says(case: BusLogCasesCasesItem, capsys: pytest.CaptureFixture[str]) -> None:
    assert shown_of(case.payload, capsys) == case.shown


@pytest.mark.usefixtures("logging_the_bus")
@pytest.mark.parametrize("name", NAMES)
def test_the_value_of_a_member_under_each_name_of_the_table_is_withheld(name: str, capsys: pytest.CaptureFixture[str]) -> None:
    assert shown_of({name: "a-credential", "beside": "shown"}, capsys) == {name: "[withheld]", "beside": "shown"}


def test_the_table_has_cases_that_carry_a_credential_and_cases_that_carry_none() -> None:
    carrying = [case for case in CASES if case.payload != case.shown]
    assert 0 < len(carrying) < len(CASES)


def withheld_under(payload: JsonValue, shown: JsonValue) -> Iterator[str]:
    """The names a case withholds under: that of each member it shows as withheld, wherever in the payload the member is."""
    if isinstance(payload, dict) and isinstance(shown, dict):
        for name, member in payload.items():
            if shown[name] == "[withheld]" and member != "[withheld]":
                yield name
            else:
                yield from withheld_under(member, shown[name])
    elif isinstance(payload, list) and isinstance(shown, list):
        for member, as_shown in zip(payload, shown, strict=True):
            yield from withheld_under(member, as_shown)


def test_the_tables_cases_withhold_under_each_of_its_names_and_under_no_other() -> None:
    assert len(set(NAMES)) == len(NAMES)
    assert {name for case in CASES for name in withheld_under(case.payload, case.shown)} == set(NAMES)
    # And what the table says of its names, in words, names each of them.
    said = TABLE.comment
    assert [name for name in NAMES if f"`{name}`" not in said] == []


@pytest.mark.parametrize("case", [case for case in CASES if case.channel is not None], ids=lambda case: str(case.channel))
def test_a_case_that_names_a_channel_is_a_payload_that_channel_carries(case: BusLogCasesCasesItem) -> None:
    # What the spec states of the three payloads that carry the token is the spec's: a case that restates one is
    # held to it here, so a payload that comes to name its token otherwise fails until the table and the rule follow.
    assert case.channel is not None, "only a case that names a channel is run"
    channel = CHANNELS[case.channel]
    assert model.written(channel.decode(case.payload)) == case.payload


def shapes_within(named: object) -> Iterator[type[WireModel]]:
    """The shapes a member's type names, however it names them."""
    if isinstance(named, type):
        if issubclass(named, WireModel):
            yield named
        return
    if isinstance(named, TypeAliasType):
        yield from shapes_within(named.__value__)
        return
    for part in get_args(named):
        yield from shapes_within(part)


def members_of(shape: type[WireModel], seen: set[type[WireModel]]) -> Iterator[tuple[str, str]]:
    """Every member `shape` declares, and every member of the shapes its members name: each with the shape that declares it."""
    if shape in seen:
        return
    seen.add(shape)
    for name, field in shape.model_fields.items():
        yield shape.__name__, field.alias or name
        for inner in shapes_within(field.annotation):
            yield from members_of(inner, seen)


def test_every_member_a_bus_payload_declares_whose_name_reads_as_a_credential_s_is_one_the_log_withholds_or_is_known_to_be_none() -> None:
    # The log withholds the value of a member whose name is one of the table's. Nothing in the spec marks a member as
    # a credential, so the rule is held to the names the spec uses: a payload that comes to declare a member whose name
    # reads as one fails here until it is decided which it is, a name of the table or one named below as none.
    reads_as_one = re.compile(r"token|secret|password|credential|key|auth", re.IGNORECASE)
    # Every name of the table reads as one: a member declared under any of them is one this walk finds.
    assert [name for name in NAMES if not reads_as_one.search(name)] == []
    declared: dict[tuple[str, str], set[str]] = {}
    walked = 0
    for name, channel in CHANNELS.items():
        seen: set[type[WireModel]] = set()
        for shape in channel.members:
            for owner, member in members_of(shape, seen):
                walked += 1
                if reads_as_one.search(member):
                    declared.setdefault((owner, member), set()).add(name)
    assert walked > 500, "the walk read next to nothing: this gate holds nothing"
    credentials = {place: channels for place, channels in declared.items() if place[1] in NAMES}
    # The payloads declare one credential, the token a resource is cloned by, in three places.
    assert credentials == {
        ("YieldCloneResourceRequest", "token"): {"yield:clone-resource-requested"},
        ("YieldCloneCreateCommand", "token"): {"yield:clone-create"},
        ("CloneResourceWithTokenResponse", "token"): {"yield:clone-token-generated"},
    }
    # And each channel that carries one is a case of the table, as the channel carries it.
    assert {case.channel for case in CASES if case.channel is not None} == set[str]().union(*credentials.values())
    # The rest are no credential: three count a model's tokens, and one tells an ask for a job from every other ask.
    counts = {"maxTokens", "contextTokens", "maxOutputTokens"}
    others = {place for place in declared.keys() - credentials.keys() if place[1] not in counts}
    assert others == {("JobCreateCommand", "key")}


# ── where a transport writes one ────────────────────────────────────────

CHANNELS_NAMED: Final = ("beckon:focus",)


def transport_to(gateway: GatewayServer, timing: TransportTiming = QUICK) -> HttpTransport:
    return HttpTransport(gateway.origin, token=Variable[str | None]("t"), channels=CHANNELS_NAMED, timing=timing)


async def opened(transport: HttpTransport) -> None:
    await soon(reached(transport.state, lambda state: state == "open"))


@pytest.mark.usefixtures("logging_the_bus")
def test_a_transport_writes_a_line_for_each_frame_it_sends(capsys: pytest.CaptureFixture[str]) -> None:
    async def scenario() -> None:
        async with GatewayServer() as gateway, transport_to(gateway) as transport:
            await opened(transport)
            await transport.emit("beckon:focus", {"resourceId": "res-1", "annotationId": "a-1"}, correlation_id=CORRELATION)
            await transport.emit("beckon:focus", {"resourceId": "res-1", "annotationId": "a-2"}, scope=RESOURCE)
            with telemetry.continuing(TRACE):
                await transport.emit("beckon:focus", {"resourceId": "res-1"})
            assert len(gateway.emits) == 3

    run(scenario())
    assert written(capsys) == [
        '[bus EMIT] beckon:focus cid=a89a670a {"resourceId":"res-1","annotationId":"a-1"}',
        '[bus EMIT] beckon:focus scope=res-1 {"resourceId":"res-1","annotationId":"a-2"}',
        '[bus EMIT] beckon:focus trace=8f3ca4ed {"resourceId":"res-1"}',
    ]


@pytest.mark.usefixtures("logging_the_bus")
def test_an_emit_the_gateway_refuses_is_a_line_all_the_same_and_one_however_many_times_it_is_made(
    capsys: pytest.CaptureFixture[str],
) -> None:
    async def scenario() -> None:
        async with GatewayServer() as gateway, transport_to(gateway) as transport:
            await opened(transport)
            gateway.scripted["POST", "/bus/emit"] = [Answer(status=503, body=b"{}"), Answer(status=503, body=b"{}")]
            with pytest.raises(XynologError):
                await transport.emit("beckon:focus", {"resourceId": "res-1", "annotationId": "a-1"})
            assert len(gateway.emits) == 2

    run(scenario())
    assert written(capsys) == ['[bus EMIT] beckon:focus {"resourceId":"res-1","annotationId":"a-1"}']


@pytest.mark.usefixtures("logging_the_bus")
def test_a_transport_writes_a_line_for_each_frame_it_receives_as_the_frame_carried_it_and_none_for_what_it_does_not_deliver(
    capsys: pytest.CaptureFixture[str],
) -> None:
    carried: dict[str, JsonValue] = {
        "resourceId": "res-1",
        "annotationId": "a-1",
        "_userId": "did:web:example.org:users:a",
        "_trace": {"traceparent": TRACE.traceparent},
    }

    async def scenario() -> None:
        async with GatewayServer() as gateway, transport_to(gateway) as transport:
            await opened(transport)
            frames = transport.frames("beckon:focus")
            gateway.send("e-1", {"channel": "beckon:focus", "payload": carried, "correlationId": CORRELATION, "scope": "res-1"})
            # The same frame again, what is no frame, and an event that is no frame's: none is delivered, and none is a line.
            gateway.send("e-1", {"channel": "beckon:focus", "payload": carried, "correlationId": CORRELATION, "scope": "res-1"})
            gateway.send("e-2", {"payload": {"annotationId": "a-2"}})
            gateway.write("event: ping\ndata:\n\n")
            # A channel nobody here reads is received all the same.
            gateway.send("e-3", {"channel": "mark:added", "payload": {}})
            gateway.send("e-4", {"channel": "beckon:focus", "payload": {"resourceId": "res-1"}})
            assert [(await soon(anext(frames))).payload for _ in range(2)] == [
                {"resourceId": "res-1", "annotationId": "a-1", "_userId": "did:web:example.org:users:a"},
                {"resourceId": "res-1"},
            ]

    run(scenario())
    # A frame is written in the trace it is delivered in: the one it carried, which is no member of what it delivers.
    assert written(capsys) == [
        '[bus RECV] beckon:focus scope=res-1 cid=a89a670a trace=8f3ca4ed {"resourceId":"res-1","annotationId":"a-1",'
        '"_userId":"did:web:example.org:users:a"}',
        "[bus RECV] mark:added {}",
        '[bus RECV] beckon:focus {"resourceId":"res-1"}',
    ]


@pytest.mark.usefixtures("logging_the_bus")
def test_a_frame_a_retired_connection_delivers_is_noted_as_one(capsys: pytest.CaptureFixture[str]) -> None:
    # A stream that takes over from another leaves the other read for a while. What that one still delivers is what
    # closing it at once would have lost.
    lingering = TransportTiming(reconnect_ms=10, lazy_remove_ms=10, linger_ms=60_000)

    async def scenario() -> None:
        async with GatewayServer() as gateway, transport_to(gateway, lingering) as transport:
            await opened(transport)
            frames = transport.frames("beckon:focus")
            with transport.subscribe_to_resource(RESOURCE):
                await soon(gateway.streams(2))
                # The second stream has taken over once its opening has been read.
                await settle()
                # With no id nothing tells the two copies apart, so each stream delivers its own.
                gateway.send(None, {"channel": "beckon:focus", "payload": {"resourceId": "res-1", "annotationId": "a-1"}})
                for _ in range(2):
                    await soon(anext(frames))

    run(scenario())
    lines = written(capsys)
    received = '[bus RECV] beckon:focus {"resourceId":"res-1","annotationId":"a-1"}'
    lingered = "[bus LINGER] beckon:focus delivered on superseded connection"
    assert sorted(lines) == [lingered, received, received]
    # The retired connection's frame is a RECV line as any received frame is, and then the note.
    assert lines[lines.index(lingered) - 1] == received


@pytest.mark.usefixtures("logging_the_bus")
def test_a_read_of_content_and_an_upload_are_each_a_line_that_says_what_was_asked_and_none_of_the_bytes(
    capsys: pytest.CaptureFixture[str],
) -> None:
    async def scenario() -> None:
        async with GatewayServer() as gateway, transport_to(gateway) as transport:
            gateway.stored["res-1"] = ("text/plain", b"what the resource says")
            gateway.stored["res-1?checksum=9f86"] = ("text/plain", b"what its source says")
            notes = PutRepresentationRequest(
                file=byte_source_of(b"what is added"), format="text/plain", rel="source", storage_uri="file://uploads/notes.txt"
            )
            created = await transport.content.put_binary(
                PutBinaryRequest(
                    name="A name",
                    file=byte_source_of(b"what is uploaded"),
                    format="text/plain",
                    storage_uri="file://uploads/a-name.txt",
                    clone_token=CARRIED,
                    representations=[notes],
                )
            )
            assert created.resource_id == "res-uploaded-1"
            assert (await transport.content.put_representation(RESOURCE, notes)).representation.byte_size == 13
            text = PutAnchoredTextRequest(file=byte_source_of(b"the text"), content_checksum="9f86", replaces="ef0e")
            assert (await transport.content.put_anchored_text(RESOURCE, text)).representation.byte_size == 8
            asked = PutMessageRequest(name="Asked", file=byte_source_of(b"what is asked"), format="text/plain", prior_turn_id=TurnId("t-1"))
            await transport.content.put_message(ConversationId("c-1"), TurnId("t-2"), asked)
            await transport.content.put_given_text(PutGivenTextRequest(made_as="tool-definitions", file=byte_source_of(b"[]")))
            assert (await transport.content.get_binary(RESOURCE)).data == b"what the resource says"
            streamed = await transport.content.get_binary_stream(RESOURCE)
            async with aclosing(streamed.stream) as pieces:
                assert b"".join([piece async for piece in pieces]) == b"what the resource says"
            assert (await transport.content.get_binary(RESOURCE, "9f86")).data == b"what its source says"
            streamed = await transport.content.get_binary_stream(RESOURCE, "9f86")
            async with aclosing(streamed.stream) as pieces:
                assert b"".join([piece async for piece in pieces]) == b"what its source says"
            # A read that is refused was asked for all the same.
            with pytest.raises(XynologError):
                await transport.content.get_anchored_text(ResourceId("res-absent"))
            with pytest.raises(XynologError):
                await transport.content.get_resource_graph(ResourceId("res-absent"))
            with pytest.raises(XynologError):
                await transport.content.get_conversation(ConversationId("c-1"))
            with pytest.raises(XynologError):
                await transport.content.get_conversation_run(ConversationId("c-1"), RunId("run-1"))

    run(scenario())
    captured = capsys.readouterr().err
    assert captured.splitlines() == [
        '[bus PUT] content {"name":"A name","format":"text/plain","storageUri":"file://uploads/a-name.txt","sizeBytes":29}',
        '[bus PUT] content {"resourceId":"res-1","format":"text/plain","rel":"source","storageUri":"file://uploads/notes.txt","sizeBytes":13}',
        '[bus PUT] content {"resourceId":"res-1","format":"application/vnd.xynolog.anchored-text+json","rel":"anchored-text",'
        '"contentChecksum":"9f86","sizeBytes":8}',
        '[bus PUT] content {"conversationId":"c-1","turnId":"t-2","name":"Asked","format":"text/plain","sizeBytes":13}',
        '[bus PUT] content {"madeAs":"tool-definitions","format":"application/json","sizeBytes":2}',
        '[bus GET] content {"resourceId":"res-1"}',
        '[bus GET] content {"resourceId":"res-1","stream":true}',
        '[bus GET] content {"resourceId":"res-1","checksum":"9f86"}',
        '[bus GET] content {"resourceId":"res-1","checksum":"9f86","stream":true}',
        '[bus GET] content {"resourceId":"res-absent","accept":"application/vnd.xynolog.anchored-text+json"}',
        '[bus GET] content {"resourceId":"res-absent","graph":true}',
        '[bus GET] content {"conversationId":"c-1"}',
        '[bus GET] content {"conversationId":"c-1","runId":"run-1"}',
    ]
    # The token a clone is made with goes in the upload, and in no line.
    assert parts_of(CARRIED, captured) == []
    assert "what is uploaded" not in captured
    assert "what is added" not in captured
    assert "what is asked" not in captured


@pytest.mark.usefixtures("logging_the_bus")
def test_an_upload_one_of_whose_files_states_no_length_is_a_line_that_says_no_size(capsys: pytest.CaptureFixture[str]) -> None:
    async def what_is_added() -> AsyncGenerator[bytes]:
        yield b"what is added"

    notes = PutRepresentationRequest(
        file=ProducedBytes(open=what_is_added, length=None), format="text/plain", rel="source", storage_uri="file://uploads/notes.txt"
    )

    async def scenario() -> None:
        async with GatewayServer() as gateway, transport_to(gateway) as transport:
            await transport.content.put_binary(
                PutBinaryRequest(
                    name="A name",
                    file=byte_source_of(b"what is uploaded"),
                    format="text/plain",
                    storage_uri="file://uploads/a-name.txt",
                    representations=[notes],
                )
            )
            await transport.content.put_representation(RESOURCE, notes)
            asked = PutMessageRequest(name="Asked", file=notes.file, format="text/plain")
            await transport.content.put_message(ConversationId("c-1"), TurnId("t-1"), asked)
            await transport.content.put_given_text(PutGivenTextRequest(made_as="instructions", file=notes.file))

    run(scenario())
    assert written(capsys) == [
        '[bus PUT] content {"name":"A name","format":"text/plain","storageUri":"file://uploads/a-name.txt"}',
        '[bus PUT] content {"resourceId":"res-1","format":"text/plain","rel":"source","storageUri":"file://uploads/notes.txt"}',
        '[bus PUT] content {"conversationId":"c-1","turnId":"t-1","name":"Asked","format":"text/plain"}',
        '[bus PUT] content {"madeAs":"instructions","format":"text/plain"}',
    ]


@pytest.mark.usefixtures("not_logging_the_bus")
def test_unset_a_transport_writes_nothing(capsys: pytest.CaptureFixture[str]) -> None:
    async def scenario() -> None:
        async with GatewayServer() as gateway, transport_to(gateway) as transport:
            await opened(transport)
            frames = transport.frames("beckon:focus")
            gateway.stored["res-1"] = ("text/plain", b"what the resource says")
            await transport.emit("beckon:focus", {"resourceId": "res-1", "annotationId": "a-1"})
            gateway.send("e-1", {"channel": "beckon:focus", "payload": {"resourceId": "res-1"}})
            await soon(anext(frames))
            await transport.content.get_binary(RESOURCE)
            await transport.content.put_binary(
                PutBinaryRequest(name="n", file=byte_source_of(b"b"), format="text/plain", storage_uri="file://n.txt")
            )

    run(scenario())
    assert capsys.readouterr().err == ""
