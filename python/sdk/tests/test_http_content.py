"""Content and the gateway's own operations over HTTP, for what the conformance corpus cannot script.

The corpus holds them to the protocol against a real gateway. Here are the
parts it has no way to cause on cue: a body that stops coming, an answer that
is not the one declared, a request tried a second time, a deadline, and what
an upload does when it is read twice or abandoned.
"""

import asyncio
import hashlib
import json
import os
import re
import socket
from collections.abc import AsyncGenerator, Callable
from contextlib import aclosing
from dataclasses import fields, replace
from io import BufferedReader, FileIO
from pathlib import Path
from types import TracebackType
from typing import Final, Literal, Self, final, override

import httpx
import pytest
from aio import run, soon
from gateway_server import NOT_FOUND, Answer, Asked, GatewayServer, Recording
from kb import conversation, conversation_run
from pydantic import JsonValue, TypeAdapter

from xynolog.errors import TransportError, XynologError
from xynolog.http import HttpTransport, TransportTiming, gateway_http
from xynolog.http.content import form_of
from xynolog.identifiers import AnnotationId, ConversationId, JobId, ResourceId, RunId, TurnId
from xynolog.model import written
from xynolog.transport import ContentTransport, Upload, UploadProgress, byte_source_of
from xynolog.types import (
    AddRepresentationResponse,
    AnchoredTextUpload,
    ByteSource,
    CreateResourceResponse,
    GivenTextKind,
    GivenTextUpload,
    Instrument,
    JobAttempt,
    MessageUpload,
    ProducedBytes,
    PutAnchoredTextRequest,
    PutBinaryRequest,
    PutGivenTextRequest,
    PutMessageRequest,
    PutRepresentationRequest,
    RepresentationFields,
    RepresentationUpload,
    ResourceOrigin,
    ResourceRepresentation,
    ResourceUpload,
    UploadProgressFinished,
    UploadProgressProgress,
    UploadProgressStarted,
)
from xynolog.watched import Variable

EVERY_BYTE = bytes(range(256)) * 600
STROKES = bytes(reversed(range(256))) * 300
WORDS = b"Las palabras"
QUICK = TransportTiming(reconnect_ms=10, http_request_timeout_ms=150)
RESOURCE = ResourceId("res-1")
REPRESENTATIONS = "/resources/res-1/representations"
"""Where a file is added to `RESOURCE`."""
CONVERSATION, TURN, RUN = ConversationId("c-1"), TurnId("t-2"), RunId("run-1")
TURNS = "/conversations/c-1/turns/t-2"
"""Where the message of `TURN` is put."""
GIVEN_TEXTS = "/given-texts"
"""Where a text a model is given is sent."""
_JSON = TypeAdapter[JsonValue](JsonValue)


def transport_to(gateway: GatewayServer, token: str | None = "t") -> HttpTransport:
    return HttpTransport(gateway.origin, token=Variable[str | None](token), channels=("beckon:focus",), timing=QUICK)


def test_an_upload_names_every_field_its_form_has_and_no_other() -> None:
    # The upload a caller writes and the form the spec states are two shapes of one thing. A resource's further files
    # are one member of its upload and two of its form: their bytes, and what describes them.
    upload = {field.name for field in fields(PutBinaryRequest)}
    assert upload - {"representations"} == set(ResourceUpload.model_fields) - {"representation", "representation_fields"}
    assert {field.name for field in fields(PutRepresentationRequest)} == set(RepresentationUpload.model_fields)
    # The transport states what is the same for every anchored text.
    assert {field.name for field in fields(PutAnchoredTextRequest)} == set(AnchoredTextUpload.model_fields) - {"format", "rel"}
    assert {field.name for field in fields(PutMessageRequest)} == set(MessageUpload.model_fields)
    assert {field.name for field in fields(PutGivenTextRequest)} == set(GivenTextUpload.model_fields)


def a_representation_of_every_member() -> PutRepresentationRequest:
    return PutRepresentationRequest(
        file=byte_source_of(WORDS),
        format="text/plain",
        rel="other",
        storage_uri='file://uploads/a "quoted"\r\nplace.txt',
        language="es",
        instrument=[Instrument(name="Apple Pencil")],
    )


def an_anchored_text_of_every_member() -> PutAnchoredTextRequest:
    return PutAnchoredTextRequest(
        file=byte_source_of(b'{"declined":"no-text-layer"}'),
        content_checksum="9f86",
        replaces="ef0e",
        job_id=JobId("job-1"),
        attempt=JobAttempt(2),
        language="es",
        instrument=[Instrument(name="a reader", version="5.5")],
    )


def a_message_of_every_member() -> PutMessageRequest:
    return PutMessageRequest(
        name='In the "hills"\r\nabove',
        file=byte_source_of(WORDS),
        format="text/markdown",
        prior_turn_id=TurnId("t-1"),
        run_id=RUN,
        instrument=[Instrument(name="gemma3:27b", provider="ollama", settings={"temperature": 0.7, "maxTokens": 500})],
    )


def a_given_text(made_as: GivenTextKind = "instructions") -> PutGivenTextRequest:
    return PutGivenTextRequest(made_as=made_as, file=byte_source_of(WORDS))


def an_upload_of_every_member() -> PutBinaryRequest:
    return PutBinaryRequest(
        name='A "quoted"\r\nname',
        file=byte_source_of(EVERY_BYTE),
        format="image/png",
        storage_uri="file://uploads/every-byte.png",
        entity_types=["Person", "Place"],
        language="en",
        representations=[a_representation_of_every_member()],
        source_resource_id=ResourceId("res-source"),
        source_annotation_id=AnnotationId("ann-source"),
        generation_prompt="a prompt",
        originated_from=ResourceOrigin(address="https://example.org/pictures?name=every", learned="given"),
        instrument=[
            Instrument(name="gemma3:27b", provider="ollama", settings={"temperature": 0.7, "maxTokens": 500, "stream": False}),
            Instrument(name="notes-app", version="3.1"),
        ],
        job_id=JobId("job-1"),
        attempt=JobAttempt(2),
        is_draft=True,
        clone_token="a clone token",
        archive_original=False,
    )


def test_each_form_carries_every_member_its_upload_can_state() -> None:
    # What fills each form is written by hand. A member a request gains is to be stated here, and one a form gains is
    # missing from what is sent until the upload fills it.
    for request in (
        an_upload_of_every_member(),
        a_representation_of_every_member(),
        an_anchored_text_of_every_member(),
        a_message_of_every_member(),
        a_given_text(),
    ):
        assert [field.name for field in fields(request) if getattr(request, field.name) is None] == []

    async def scenario() -> list[dict[str, tuple[bytes, dict[str, str]]]]:
        async with GatewayServer() as gateway, transport_to(gateway) as transport:
            await transport.content.put_binary(an_upload_of_every_member())
            await transport.content.put_representation(RESOURCE, a_representation_of_every_member())
            await transport.content.put_anchored_text(RESOURCE, an_anchored_text_of_every_member())
            await transport.content.put_message(CONVERSATION, TURN, a_message_of_every_member())
            await transport.content.put_given_text(a_given_text())
            sent = (("POST", "/resources"), ("POST", REPRESENTATIONS), ("PUT", TURNS), ("POST", GIVEN_TEXTS))
            return [asked.form() for method, path in sent for asked in gateway.of(method, path)]

    of_a_resource, of_a_representation, of_an_anchored_text, of_a_message, of_a_given_text = run(scenario())
    assert set(of_an_anchored_text) == {field.alias or name for name, field in AnchoredTextUpload.model_fields.items()}
    assert set(of_a_message) == {field.alias or name for name, field in MessageUpload.model_fields.items()}
    assert set(of_a_given_text) == {field.alias or name for name, field in GivenTextUpload.model_fields.items()}
    assert set(of_a_resource) == {field.alias or name for name, field in ResourceUpload.model_fields.items()}
    assert set(of_a_representation) == {field.alias or name for name, field in RepresentationUpload.model_fields.items()}
    [described] = json.loads(of_a_resource["representationFields"][0])
    assert set(described) == {field.alias or name for name, field in RepresentationFields.model_fields.items()}
    # A file added to a resource says in its own form what an entry says of a further one.
    assert {name: value.decode() for name, (value, _) in of_a_representation.items() if name != "file"} == described


def test_an_upload_carries_its_bytes_unchanged_and_each_field_under_its_own_name() -> None:
    async def scenario() -> tuple[ResourceId, dict[str, tuple[bytes, dict[str, str]]], str, list[UploadProgress]]:
        async with GatewayServer() as gateway, transport_to(gateway) as transport:
            upload = transport.content.put_binary(an_upload_of_every_member())
            reports = [progress async for progress in upload]
            created = await upload
            sent = gateway.of("POST", "/resources")[0]
            return created.resource_id, sent.form(), sent.headers["content-length"], reports

    created, form, stated_length, reports = run(scenario())
    assert created == "res-uploaded-1"
    data, file_headers = form.pop("file")
    assert data == EVERY_BYTE
    assert file_headers["content-type"] == "image/png"
    assert 'filename="A %22quoted%22%0D%0Aname"' in file_headers["content-disposition"]
    further, further_headers = form.pop("representation")
    assert further == WORDS
    assert further_headers["content-type"] == "text/plain"
    # It has no name of its own: it is named by its place.
    assert 'filename="a %22quoted%22%0D%0Aplace.txt"' in further_headers["content-disposition"]
    assert {name: value.decode() for name, (value, _) in form.items()} == {
        "name": 'A "quoted"\r\nname',
        "format": "image/png",
        "storageUri": "file://uploads/every-byte.png",
        "language": "en",
        "representationFields": (
            r'[{"format":"text/plain","rel":"other","storageUri":"file://uploads/a \"quoted\"\r\nplace.txt","language":"es",'
            r'"instrument":"[{\"name\":\"Apple Pencil\"}]"}]'
        ),
        "entityTypes": '["Person","Place"]',
        "sourceAnnotationId": "ann-source",
        "sourceResourceId": "res-source",
        "generationPrompt": "a prompt",
        "originatedFrom": '{"address":"https://example.org/pictures?name=every","learned":"given"}',
        "instrument": (
            '[{"name":"gemma3:27b","provider":"ollama","settings":{"temperature":0.7,"maxTokens":500,"stream":false}},'
            '{"name":"notes-app","version":"3.1"}]'
        ),
        "jobId": "job-1",
        "attempt": "2",
        "isDraft": "true",
        "cloneToken": "a clone token",
        "archiveOriginal": "false",
    }
    # The request states its length, the whole of it, since each of its sources states its own.
    total = len(EVERY_BYTE) + len(WORDS)
    assert int(stated_length) > total
    assert len(one_count(reports, total=total, sent=total, of=created)) > 2


def test_an_anchored_text_is_sent_to_its_resource_with_what_was_stated_of_it() -> None:
    packed = b'{"declined":"no-text-layer"}'
    # An empty language is none.
    least = PutAnchoredTextRequest(file=byte_source_of(packed), content_checksum="9f86", language="")

    async def scenario() -> tuple[list[AddRepresentationResponse], list[dict[str, tuple[bytes, dict[str, str]]]], list[bool]]:
        async with GatewayServer() as gateway, transport_to(gateway) as transport:
            added = [await transport.content.put_anchored_text(RESOURCE, text) for text in (least, an_anchored_text_of_every_member())]
            sent = gateway.of("POST", REPRESENTATIONS)
            return added, [asked.form() for asked in sent], ["idempotency-key" in asked.headers for asked in sent]

    added, forms, keyed = run(scenario())
    assert keyed == [True, True]
    for form in forms:
        data, headers = form.pop("file")
        assert (data, headers["content-type"]) == (packed, "application/vnd.xynolog.anchored-text+json")
        assert 'filename="anchored-text"' in headers["content-disposition"]
    told = [{name: value.decode() for name, (value, _) in form.items()} for form in forms]
    # The format and the role every one has, what its caller stated, and nothing else.
    every = {"format": "application/vnd.xynolog.anchored-text+json", "rel": "anchored-text", "contentChecksum": "9f86"}
    assert told == [
        every,
        {
            **every,
            "replaces": "ef0e",
            "jobId": "job-1",
            "attempt": "2",
            "language": "es",
            "instrument": '[{"name":"a reader","version":"5.5"}]',
        },
    ]
    assert [one.representation.content_checksum for one in added] == ["9f86", "9f86"]


def one_count(reports: list[UploadProgress], *, total: int | None, sent: int, of: ResourceId) -> list[UploadProgressProgress]:
    """What an upload reported between its start and its end, having held all of it to the rule of one count.

    Its size comes first, `total`, or none; then how much is sent, of that one
    total, never less than it last said, and `sent`, all of it, at the end;
    then the resource it is `of`.
    """
    started, *sending, finished = reports
    assert started == UploadProgressStarted(phase="started", total_bytes=total)
    assert finished == UploadProgressFinished(phase="finished", resource_id=of)
    progress = [report for report in sending if isinstance(report, UploadProgressProgress)]
    assert progress == sending
    assert {report.total_bytes for report in progress} == {total}
    assert [report.bytes_uploaded for report in progress] == sorted(report.bytes_uploaded for report in progress)
    assert progress[-1].bytes_uploaded == sent
    return progress


@pytest.mark.parametrize("further", [None, list[PutRepresentationRequest]()], ids=["none stated", "an empty list"])
def test_a_field_with_nothing_to_say_is_left_out_of_the_form(further: list[PutRepresentationRequest] | None) -> None:
    said = form_of(
        PutBinaryRequest(
            name="n",
            file=byte_source_of(b""),
            format="text/plain",
            storage_uri="file://n",
            language="",
            generation_prompt="",
            representations=further,
        )
    )
    assert said == {"name": "n", "format": "text/plain", "storage_uri": "file://n"}


@pytest.mark.parametrize(
    ("instrument", "text"),
    [([], "[]"), ([Instrument(name="Apple Pencil", provider=None, version="2")], '[{"name":"Apple Pencil","version":"2"}]')],
    ids=["an empty list", "an option given as None"],
)
def test_each_file_says_what_it_was_made_with_as_it_was_given(instrument: list[Instrument], text: str) -> None:
    strokes = replace(the_strokes(byte_source_of(STROKES)), instrument=instrument)
    entry = (
        '{"format":"application/vnd.apple.drawing","rel":"source","storageUri":"file://uploads/sketch.drawing",'
        f'"instrument":{json.dumps(text)}}}'
    )
    display = {"name": "n", "format": "image/png", "storage_uri": "file://n"}
    assert form_of(replace(an_upload(), instrument=instrument)) == {**display, "instrument": text}
    # A further file's own is in its entry, and the display says none of its own for it.
    assert form_of(replace(an_upload(), representations=[strokes])) == {**display, "representation_fields": f"[{entry}]"}


# Half of a UTF-16 pair: a `str` can hold one alone, and UTF-8 has no bytes for it.
LONE_SURROGATE = chr(0xD800)

type Sent = Upload[CreateResourceResponse] | Upload[AddRepresentationResponse]

UNWRITABLE: dict[str, Callable[[ContentTransport], Sent]] = {
    "a name": lambda content: content.put_binary(replace(an_upload(), name=LONE_SURROGATE)),
    "a place": lambda content: content.put_binary(replace(an_upload(), storage_uri=f"file://{LONE_SURROGATE}.png")),
    "a language": lambda content: content.put_binary(replace(an_upload(), language=LONE_SURROGATE)),
    "an entity type": lambda content: content.put_binary(replace(an_upload(), entity_types=[LONE_SURROGATE])),
    "a prompt": lambda content: content.put_binary(replace(an_upload(), generation_prompt=LONE_SURROGATE)),
    "a further file's place": lambda content: content.put_binary(
        replace(an_upload(), representations=[replace(a_representation_of_every_member(), storage_uri=f"file://{LONE_SURROGATE}.png")])
    ),
    "a further file's language": lambda content: content.put_binary(
        replace(an_upload(), representations=[replace(a_representation_of_every_member(), language=LONE_SURROGATE)])
    ),
    "an added file's place": lambda content: content.put_representation(
        RESOURCE, replace(a_representation_of_every_member(), storage_uri=f"file://{LONE_SURROGATE}.png")
    ),
    "an added file's language": lambda content: content.put_representation(
        RESOURCE, replace(a_representation_of_every_member(), language=LONE_SURROGATE)
    ),
    "an anchored text's language": lambda content: content.put_anchored_text(
        RESOURCE, replace(an_anchored_text_of_every_member(), language=LONE_SURROGATE)
    ),
    "a message's name": lambda content: content.put_message(CONVERSATION, TURN, replace(a_message_of_every_member(), name=LONE_SURROGATE)),
}


@pytest.mark.parametrize("send", UNWRITABLE.values(), ids=UNWRITABLE)
def test_an_upload_with_a_text_utf_8_cannot_write_fails_as_an_error_caused_by_that_is_reported_and_is_not_sent(
    send: Callable[[ContentTransport], Sent],
) -> None:
    async def scenario() -> tuple[TransportError, list[UploadProgress], list[XynologError], list[Asked]]:
        async with GatewayServer() as gateway:
            async with transport_to(gateway) as transport:
                failures = transport.failures()
                upload = send(transport.content)
                reports = [progress async for progress in upload]
                with pytest.raises(TransportError) as failed:
                    await soon(upload)
            sent = [*gateway.of("POST", "/resources"), *gateway.of("POST", REPRESENTATIONS), *gateway.of("PUT", TURNS)]
            return failed.value, reports, [error async for error in failures], sent

    failed, reports, reported, sent = run(scenario())
    assert failed.code == "error"
    assert re.match(r"(POST /resources(/res-1/representations)?|PUT /conversations/c-1/turns/t-2) was not sent: its form: ", failed.message)
    assert isinstance(failed.__cause__, UnicodeEncodeError)
    assert reported == [failed]
    assert [report.phase for report in reports] == ["started"]
    assert sent == []


OF_A_FORMAT: dict[str, Callable[[ContentTransport, str], Sent]] = {
    "the display's": lambda content, format: content.put_binary(replace(an_upload(), format=format)),
    "a further file's": lambda content, format: content.put_binary(
        replace(an_upload(), representations=[replace(a_representation_of_every_member(), format=format)])
    ),
    "an added file's": lambda content, format: content.put_representation(
        RESOURCE, replace(a_representation_of_every_member(), format=format)
    ),
    "a message's": lambda content, format: content.put_message(CONVERSATION, TURN, replace(a_message_of_every_member(), format=format)),
}


@pytest.mark.parametrize("broken", ["text/plain\r\nX-Part: 1", "text/plain\nX-Part: 1", "\r"])
@pytest.mark.parametrize("send", OF_A_FORMAT.values(), ids=OF_A_FORMAT)
def test_an_upload_of_a_file_whose_format_holds_a_line_break_fails_before_it_begins(
    send: Callable[[ContentTransport, str], Sent], broken: str
) -> None:
    async def scenario() -> tuple[TransportError, list[UploadProgress], list[XynologError], list[Asked]]:
        async with GatewayServer() as gateway:
            async with transport_to(gateway) as transport:
                failures = transport.failures()
                upload = send(transport.content, broken)
                reports = [progress async for progress in upload]
                with pytest.raises(TransportError) as failed:
                    await soon(upload)
            sent = [*gateway.of("POST", "/resources"), *gateway.of("POST", REPRESENTATIONS), *gateway.of("PUT", TURNS)]
            return failed.value, reports, [error async for error in failures], sent

    failed, reports, reported, sent = run(scenario())
    assert failed.code == "error"
    assert failed.message.endswith(f" was not sent: the format {broken!r} holds a line break")
    assert reported == [failed]
    assert reports == []
    assert sent == []


def test_an_upload_is_awaited_once_and_its_progress_read_once() -> None:
    async def scenario() -> None:
        async with GatewayServer() as gateway, transport_to(gateway) as transport:
            upload = transport.content.put_binary(
                PutBinaryRequest(name="n", file=byte_source_of(b"abc"), format="text/plain", storage_uri="file://n")
            )
            await upload
            with pytest.raises(RuntimeError, match="awaited once"):
                await upload
            assert [progress async for progress in upload] != []
            with pytest.raises(RuntimeError, match="read once"):
                aiter(upload)
            assert len(gateway.of("POST", "/resources")) == 1

    run(scenario())


def test_an_upload_its_caller_abandons_closes_its_connection_reports_nothing_and_is_not_sent_again() -> None:
    async def scenario() -> tuple[int, list[XynologError]]:
        async with GatewayServer() as gateway:
            gateway.scripted[("POST", "/resources")] = [Answer(hold=True)]
            async with transport_to(gateway) as transport:
                failures = transport.failures()
                upload = transport.content.put_binary(
                    PutBinaryRequest(name="n", file=byte_source_of(EVERY_BYTE), format="image/png", storage_uri="file://n")
                )

                async def follow() -> None:
                    async for _ in upload:
                        pass

                following = asyncio.ensure_future(follow())
                await soon(gateway.arrived("POST", "/resources"))
                following.cancel()
                with pytest.raises(asyncio.CancelledError):
                    await following
                await soon(gateway.closed_by_client.wait())
                await asyncio.sleep(0.05)
            return len(gateway.of("POST", "/resources")), [error async for error in failures]

    assert run(scenario()) == (1, [])


def an_upload() -> PutBinaryRequest:
    return PutBinaryRequest(name="n", file=byte_source_of(EVERY_BYTE), format="image/png", storage_uri="file://n")


@final
class Counted:
    """`EVERY_BYTE` as a source of its own: it counts how often it is opened, and how often an opening is closed."""

    def __init__(self, length: int | None) -> None:
        self.opened = 0
        self.closed = 0
        self.source: ByteSource = ProducedBytes(open=self._open, length=length)

    def upload(self) -> PutBinaryRequest:
        return PutBinaryRequest(name="n", file=self.source, format="image/png", storage_uri="file://n")

    async def _open(self) -> AsyncGenerator[bytes]:
        self.opened += 1
        try:
            for start in range(0, len(EVERY_BYTE), 10_000):
                yield EVERY_BYTE[start : start + 10_000]
        finally:
            self.closed += 1


@final
class ReadsPart(httpx.AsyncBaseTransport):
    """Sends each request on, but the first upload, which it reads three pieces into and then breaks off as a dropped connection
    does, or, `holding`, holds there until it is cancelled."""

    def __init__(self, *, holding: bool) -> None:
        self._holding = holding
        self._read = False
        self.held: Final = asyncio.Event()
        """Set once it holds an upload."""
        self._sending = httpx.AsyncHTTPTransport()

    @override
    async def handle_async_request(self, request: httpx.Request) -> httpx.Response:
        if (request.method, request.url.path) == ("POST", "/resources") and not self._read:
            self._read = True
            assert isinstance(request.stream, httpx.AsyncByteStream)
            pieces = aiter(request.stream)
            for _ in range(3):
                await anext(pieces)
            if self._holding:
                self.held.set()
                await asyncio.Event().wait()
            raise httpx.WriteError("the connection dropped")
        return await self._sending.handle_async_request(request)

    @override
    async def aclose(self) -> None:
        await self._sending.aclose()


def test_an_upload_whose_source_states_no_length_is_sent_in_chunks_whole_and_reports_how_much_is_sent_of_no_total() -> None:
    counted = Counted(None)

    async def scenario() -> tuple[ResourceId, dict[str, str], bytes, list[UploadProgress]]:
        async with GatewayServer() as gateway, transport_to(gateway) as transport:
            upload = transport.content.put_binary(counted.upload())
            reports = [progress async for progress in upload]
            created = await upload
            [sent] = gateway.of("POST", "/resources")
            return created.resource_id, sent.headers, sent.form()["file"][0], reports

    created, headers, data, reports = run(scenario())
    assert "content-length" not in headers
    assert headers["transfer-encoding"] == "chunked"
    assert data == EVERY_BYTE
    one_count(reports, total=None, sent=len(EVERY_BYTE), of=created)
    assert (counted.opened, counted.closed) == (1, 1)


@pytest.mark.parametrize("length", [None, len(EVERY_BYTE)], ids=["no length stated", "its length stated"])
def test_an_upload_that_got_no_answer_opens_its_source_again_and_sends_every_byte_under_the_same_key(length: int | None) -> None:
    counted = Counted(length)

    async def scenario() -> tuple[ResourceId, bool, bytes]:
        async with GatewayServer() as gateway, transport_to(gateway) as transport:
            gateway.scripted[("POST", "/resources")] = [Answer(hang_up=True)]
            created = await soon(transport.content.put_binary(counted.upload()))
            first, again = gateway.of("POST", "/resources")
            return created.resource_id, first.headers["idempotency-key"] == again.headers["idempotency-key"], again.form()["file"][0]

    assert run(scenario()) == ("res-uploaded-2", True, EVERY_BYTE)
    assert (counted.opened, counted.closed) == (2, 2)


def test_an_upload_whose_sending_broke_off_closes_that_opening_and_sends_every_byte_from_a_fresh_one() -> None:
    counted = Counted(None)

    async def scenario() -> tuple[ResourceId, bytes, int]:
        async with GatewayServer() as gateway, httpx.AsyncClient(transport=ReadsPart(holding=False)) as http:
            transport = HttpTransport(gateway.origin, token=Variable[str | None]("t"), channels=("beckon:focus",), timing=QUICK, http=http)
            async with transport:
                created = await soon(transport.content.put_binary(counted.upload()))
                [sent] = gateway.of("POST", "/resources")
                return created.resource_id, sent.form()["file"][0], len(gateway.of("POST", "/resources"))

    assert run(scenario()) == ("res-uploaded-1", EVERY_BYTE, 1)
    assert (counted.opened, counted.closed) == (2, 2)


def test_an_upload_its_caller_cancels_while_its_source_is_being_sent_closes_the_opening() -> None:
    counted = Counted(len(EVERY_BYTE))

    async def scenario() -> None:
        reads = ReadsPart(holding=True)
        async with GatewayServer() as gateway, httpx.AsyncClient(transport=reads) as http:
            transport = HttpTransport(gateway.origin, token=Variable[str | None]("t"), channels=("beckon:focus",), timing=QUICK, http=http)
            async with transport:
                upload = transport.content.put_binary(counted.upload())

                async def created() -> ResourceId:
                    return (await upload).resource_id

                uploading = asyncio.ensure_future(created())
                await soon(reads.held.wait())
                uploading.cancel()
                with pytest.raises(asyncio.CancelledError):
                    await soon(uploading)

    run(scenario())
    assert (counted.opened, counted.closed) == (1, 1)


# Larger than a connection's socket buffers can take in: its sending cannot end while the gateway stalls.
STALLED_FILE: Final = 32 * 1024 * 1024
_STALLED_PIECE: Final = bytes(64 * 1024)


@final
class Openings:
    """`STALLED_FILE` bytes, its length stated: it counts how often it is opened, and how often an opening is released."""

    def __init__(self) -> None:
        self.opened = 0
        self.released = 0
        self.all_released = asyncio.Event()
        """Set whenever every opening has been released."""
        self.source: ByteSource = ProducedBytes(open=self._open, length=STALLED_FILE)

    def upload(self) -> PutBinaryRequest:
        return PutBinaryRequest(name="n", file=self.source, format="image/png", storage_uri="file://n")

    async def _open(self) -> AsyncGenerator[bytes]:
        self.opened += 1
        try:
            for _ in range(STALLED_FILE // len(_STALLED_PIECE)):
                yield _STALLED_PIECE
        finally:
            self.released += 1
            if self.released == self.opened:
                self.all_released.set()


@final
class Stalling:
    """Held with `async with`: a gateway that reads an upload's head and the first 64 KiB of its body, and then reads nothing more
    and never answers, for as long as it is held."""

    def __init__(self) -> None:
        self.stalled = asyncio.Event()
        """Set once it has stopped reading an upload."""
        self.port = 0
        self._leaving = asyncio.Event()
        self._connections: set[asyncio.StreamWriter] = set()
        self._server: asyncio.Server | None = None

    async def __aenter__(self) -> Self:
        self._server = await asyncio.start_server(self._connection, "127.0.0.1", 0)
        self.port = self._server.sockets[0].getsockname()[1]
        return self

    async def __aexit__(self, kind: type[BaseException] | None, error: BaseException | None, trace: TracebackType | None) -> None:
        self._leaving.set()
        if self._server is not None:
            self._server.close()
            for connection in list(self._connections):
                connection.close()
            await self._server.wait_closed()

    async def _connection(self, reader: asyncio.StreamReader, writer: asyncio.StreamWriter) -> None:
        self._connections.add(writer)
        # Pinned small: a buffer the kernel tunes for itself can grow to take in the whole upload.
        writer.get_extra_info("socket").setsockopt(socket.SOL_SOCKET, socket.SO_RCVBUF, 64 * 1024)
        try:
            await reader.readuntil(b"\r\n\r\n")
            await reader.readexactly(64 * 1024)
            self.stalled.set()
            await self._leaving.wait()
        finally:
            self._connections.discard(writer)


@final
class ToStalling(httpx.AsyncBaseTransport):
    """Sends each request on as it is, but an upload, which it sends to the `Stalling` gateway on `port`."""

    def __init__(self, port: int) -> None:
        self._port = port
        self._sending = httpx.AsyncHTTPTransport()

    @override
    async def handle_async_request(self, request: httpx.Request) -> httpx.Response:
        if (request.method, request.url.path) == ("POST", "/resources"):
            request.url = request.url.copy_with(port=self._port)
        return await self._sending.handle_async_request(request)

    @override
    async def aclose(self) -> None:
        await self._sending.aclose()


def test_an_upload_cancelled_while_its_connection_is_stalled_releases_its_opening() -> None:
    openings = Openings()

    async def scenario() -> tuple[int, int]:
        async with GatewayServer() as gateway, Stalling() as stalling, httpx.AsyncClient(transport=ToStalling(stalling.port)) as http:
            transport = HttpTransport(gateway.origin, token=Variable[str | None]("t"), channels=("beckon:focus",), timing=QUICK, http=http)
            async with transport:
                upload = transport.content.put_binary(openings.upload())

                async def created() -> ResourceId:
                    return (await upload).resource_id

                uploading = asyncio.ensure_future(created())
                await soon(stalling.stalled.wait())
                # How much of the source the HTTP stack has taken by now is the host's: that its opening is held is not.
                assert not uploading.done()
                assert (openings.opened, openings.released) == (1, 0)
                uploading.cancel()
                with pytest.raises(asyncio.CancelledError):
                    await soon(uploading)
                # Released by the upload, while the gateway still holds its connection.
                await soon(openings.all_released.wait())
                return openings.opened, openings.released

    assert run(scenario()) == (1, 1)


@final
class Failing:
    """A source of `EVERY_BYTE` that fails as `how` says. It counts how often it is opened, and how often an opening is closed."""

    def __init__(self, how: str) -> None:
        self._how = how
        self.opened = 0
        self.closed = 0
        self.error: Final[Exception | None] = {
            "cannot be opened": OSError("the disk is gone"),
            "a read fails": OSError("the disk is gone"),
            "a read fails as the network would": httpx.ReadError("the share is gone"),
            "a read is late": TimeoutError(),
        }.get(how)
        """What it raises, where it raises anything."""
        stated = {"gives more than it states": len(EVERY_BYTE) - 1, "gives fewer than it states": len(EVERY_BYTE) + 1}
        self.source: ByteSource = ProducedBytes(open=self._open, length=stated.get(how, len(EVERY_BYTE)))

    def upload(self) -> PutBinaryRequest:
        return PutBinaryRequest(name="n", file=self.source, format="image/png", storage_uri="file://n")

    def _open(self) -> AsyncGenerator[bytes]:
        self.opened += 1
        if self._how == "cannot be opened" and self.error is not None:
            raise self.error
        return self._read()

    async def _read(self) -> AsyncGenerator[bytes]:
        try:
            yield EVERY_BYTE[:10_000]
            if self.error is not None:
                raise self.error
            yield EVERY_BYTE[10_000:]
        finally:
            self.closed += 1


@pytest.mark.parametrize(
    "how",
    [
        "cannot be opened",
        "a read fails",
        "a read fails as the network would",
        "a read is late",
        "gives more than it states",
        "gives fewer than it states",
    ],
)
def test_an_upload_whose_source_fails_ends_as_an_error_caused_by_it_is_reported_and_is_not_sent_again(how: str) -> None:
    failing = Failing(how)

    async def scenario() -> tuple[TransportError, list[XynologError]]:
        async with GatewayServer() as gateway:
            async with transport_to(gateway) as transport:
                failures = transport.failures()
                with pytest.raises(TransportError) as failed:
                    await soon(transport.content.put_binary(failing.upload()))
            return failed.value, [error async for error in failures]

    failed, reported = run(scenario())
    assert failed.code == "error"
    assert failed.message.startswith("POST /resources was not sent: its source ")
    assert failed.__cause__ is failing.error
    assert reported == [failed]
    assert failing.opened == 1
    assert failing.closed == (0 if how == "cannot be opened" else 1)


def test_an_upload_that_got_no_answer_twice_fails_as_unavailable_and_closes_each_opening() -> None:
    counted = Counted(len(EVERY_BYTE))

    async def scenario() -> str:
        async with GatewayServer() as gateway, transport_to(gateway) as transport:
            gateway.scripted[("POST", "/resources")] = [Answer(hang_up=True), Answer(hang_up=True)]
            with pytest.raises(TransportError) as unanswered:
                await soon(transport.content.put_binary(counted.upload()))
            return unanswered.value.code

    assert run(scenario()) == "unavailable"
    assert (counted.opened, counted.closed) == (2, 2)


@pytest.mark.parametrize("length", [None, 0], ids=["no length stated", "its length stated"])
def test_an_upload_of_no_bytes_reports_its_start_and_then_that_none_are_sent(length: int | None) -> None:
    async def scenario() -> tuple[ResourceId, list[UploadProgress]]:
        async with GatewayServer() as gateway, transport_to(gateway) as transport:
            upload = transport.content.put_binary(
                PutBinaryRequest(name="n", file=replace(byte_source_of(b""), length=length), format="text/plain", storage_uri="file://n")
            )
            reports = [progress async for progress in upload]
            return (await upload).resource_id, reports

    created, reports = run(scenario())
    assert reports == [
        UploadProgressStarted(phase="started", total_bytes=length),
        UploadProgressProgress(phase="progress", bytes_uploaded=0, total_bytes=length),
        UploadProgressFinished(phase="finished", resource_id=created),
    ]


@final
class ReadWholeClosesBadly(AsyncGenerator[bytes]):
    """`EVERY_BYTE` in one piece, an opening whose closing fails even once it is read to its end."""

    def __init__(self) -> None:
        self.error: Final = OSError("the handle is gone")
        self._given = False

    @override
    async def asend(self, value: None, /) -> bytes:
        if self._given:
            raise StopAsyncIteration
        self._given = True
        return EVERY_BYTE

    @override
    async def athrow(self, typ: type[BaseException] | BaseException, val: object = None, tb: TracebackType | None = None, /) -> bytes:
        raise typ

    @override
    async def aclose(self) -> None:
        raise self.error


@final
class ClosesBadly:
    """`EVERY_BYTE`, in pieces, from openings each of which fails to close when it is closed before its end."""

    def __init__(self, length: int) -> None:
        self.errors: Final[list[OSError]] = []
        self.source: ByteSource = ProducedBytes(open=self._open, length=length)

    def upload(self) -> PutBinaryRequest:
        return PutBinaryRequest(name="n", file=self.source, format="image/png", storage_uri="file://n")

    async def _open(self) -> AsyncGenerator[bytes]:
        try:
            for start in range(0, len(EVERY_BYTE), 10_000):
                yield EVERY_BYTE[start : start + 10_000]
        except GeneratorExit:
            error = OSError("the handle is gone")
            self.errors.append(error)
            raise error from None


def unclosed(error: XynologError, cause: BaseException) -> bool:
    """Whether `error` is the report of an opening that failed to close as `cause`."""
    return (
        isinstance(error, TransportError)
        and error.code == "error"
        and error.message.startswith("POST /resources: an opening of its source failed to close: ")
        and error.__cause__ is cause
    )


def test_an_upload_the_gateway_made_resolves_with_its_resource_though_its_opening_fails_to_close_and_that_is_reported() -> None:
    opening = ReadWholeClosesBadly()

    async def scenario() -> tuple[ResourceId, list[XynologError]]:
        async with GatewayServer() as gateway:
            async with transport_to(gateway) as transport:
                failures = transport.failures()
                upload = PutBinaryRequest(
                    name="n", file=ProducedBytes(open=lambda: opening, length=len(EVERY_BYTE)), format="image/png", storage_uri="file://n"
                )
                created = await soon(transport.content.put_binary(upload))
            return created.resource_id, [error async for error in failures]

    created, reported = run(scenario())
    assert created == "res-uploaded-1"
    [failure] = reported
    assert unclosed(failure, opening.error)


def test_an_upload_sent_again_whose_first_opening_fails_to_close_reports_that_and_resolves_with_its_resource() -> None:
    closes_badly = ClosesBadly(len(EVERY_BYTE))

    async def scenario() -> tuple[ResourceId, bytes, list[XynologError]]:
        async with GatewayServer() as gateway, httpx.AsyncClient(transport=ReadsPart(holding=False)) as http:
            transport = HttpTransport(gateway.origin, token=Variable[str | None]("t"), channels=("beckon:focus",), timing=QUICK, http=http)
            async with transport:
                failures = transport.failures()
                created = await soon(transport.content.put_binary(closes_badly.upload()))
                [sent] = gateway.of("POST", "/resources")
            return created.resource_id, sent.form()["file"][0], [error async for error in failures]

    created, data, reported = run(scenario())
    assert (created, data) == ("res-uploaded-1", EVERY_BYTE)
    [error] = closes_badly.errors
    [failure] = reported
    assert unclosed(failure, error)


def test_an_upload_whose_source_failed_fails_as_that_though_its_opening_fails_to_close_and_that_is_reported() -> None:
    closes_badly = ClosesBadly(len(EVERY_BYTE) - 1)

    async def scenario() -> tuple[TransportError, list[XynologError]]:
        async with GatewayServer() as gateway:
            async with transport_to(gateway) as transport:
                failures = transport.failures()
                with pytest.raises(TransportError) as failed:
                    await soon(transport.content.put_binary(closes_badly.upload()))
            return failed.value, [error async for error in failures]

    failed, reported = run(scenario())
    assert failed.message == f"POST /resources was not sent: its source gave more bytes than the {len(EVERY_BYTE) - 1} it states"
    [error] = closes_badly.errors
    first, then = reported
    assert first is failed
    assert unclosed(then, error)


@final
class Opened:
    """Stands in for `open` where the SDK measures or reads a held file: it counts how often it is asked, and keeps each file it opens."""

    def __init__(self) -> None:
        self.asked = 0
        self.files: Final[list[BufferedReader[FileIO]]] = []

    def __call__(self, path: os.PathLike[str], mode: Literal["rb"]) -> "BufferedReader[FileIO]":
        # What `open` makes of a file read as bytes.
        assert mode == "rb"
        self.asked += 1
        file = BufferedReader(FileIO(path))
        self.files.append(file)
        return file

    def all_closed(self) -> bool:
        return all(file.closed for file in self.files)


@pytest.fixture
def opened(monkeypatch: pytest.MonkeyPatch) -> Opened:
    recorded = Opened()
    monkeypatch.setattr("xynolog._produced.open", recorded, raising=False)
    return recorded


def held_upload(path: Path) -> PutBinaryRequest:
    return PutBinaryRequest(name="n", file=path, format="image/png", storage_uri="file://n")


def test_a_held_file_is_sent_whole_its_size_the_total_and_read_again_from_its_first_byte_when_sent_again(
    tmp_path: Path, opened: Opened
) -> None:
    held = tmp_path / "every-byte.png"
    held.write_bytes(EVERY_BYTE)

    async def scenario() -> tuple[bytes, bytes, list[UploadProgress]]:
        async with GatewayServer() as gateway, transport_to(gateway) as transport:
            gateway.scripted[("POST", "/resources")] = [Answer(hang_up=True)]
            upload = transport.content.put_binary(held_upload(held))
            reports = [progress async for progress in upload]
            await upload
            first, again = gateway.of("POST", "/resources")
            assert int(again.headers["content-length"]) > len(EVERY_BYTE)
            return first.form()["file"][0], again.form()["file"][0], reports

    first, again, reports = run(scenario())
    assert (first, again) == (EVERY_BYTE, EVERY_BYTE)
    started, *sending, _ = reports
    assert started == UploadProgressStarted(phase="started", total_bytes=len(EVERY_BYTE))
    progress = [report for report in sending if isinstance(report, UploadProgressProgress)]
    assert {report.total_bytes for report in progress} == {len(EVERY_BYTE)}
    assert progress[-1].bytes_uploaded == len(EVERY_BYTE)
    # The opening that measures it as the upload begins is the one its first sending reads; the second makes one of its own.
    assert len(opened.files) == 2
    assert opened.all_closed()


@final
class Unreachable(httpx.AsyncBaseTransport):
    """A gateway that cannot be reached: each request fails as it is begun, its body never read."""

    def __init__(self) -> None:
        self.asked = 0

    @override
    async def handle_async_request(self, request: httpx.Request) -> httpx.Response:
        self.asked += 1
        raise httpx.ConnectError("the gateway cannot be reached", request=request)


def test_a_held_file_is_opened_before_each_sending_is_made_and_closed_as_its_upload_ends(tmp_path: Path, opened: Opened) -> None:
    held = tmp_path / "every-byte.png"
    held.write_bytes(EVERY_BYTE)
    unreachable = Unreachable()

    async def scenario() -> TransportError:
        async with httpx.AsyncClient(transport=unreachable) as http:
            origin = "http://unreachable.test"
            transport = HttpTransport(origin, token=Variable[str | None]("t"), channels=("beckon:focus",), timing=QUICK, http=http)
            async with transport:
                with pytest.raises(TransportError) as unanswered:
                    await soon(transport.content.put_binary(held_upload(held)))
                return unanswered.value

    unanswered = run(scenario())
    assert (unanswered.code, unanswered.status) == ("unavailable", None)
    # Each attempt to reach the gateway, a connection's own retries among them, failed before its body was read.
    assert unreachable.asked > 1
    # A request that got no answer is sent once more. Each of its two sendings opens it before its request is made, the first
    # with the opening that measured it as the upload began, and every opening is closed once the upload is over, though
    # no sending was read.
    assert opened.asked == 2
    assert opened.all_closed()


@pytest.mark.parametrize("held", ["missing", "a directory", "a device"])
def test_a_held_file_that_cannot_be_opened_fails_as_an_error_caused_by_it_is_reported_and_is_not_sent_again(
    tmp_path: Path, opened: Opened, held: str
) -> None:
    path = {"missing": tmp_path / "missing.png", "a directory": tmp_path, "a device": Path(os.devnull)}[held]

    async def scenario() -> tuple[TransportError, list[UploadProgress], list[XynologError]]:
        async with GatewayServer() as gateway:
            async with transport_to(gateway) as transport:
                failures = transport.failures()
                upload = transport.content.put_binary(held_upload(path))
                reports = [progress async for progress in upload]
                with pytest.raises(TransportError) as failed:
                    await soon(upload)
            return failed.value, reports, [error async for error in failures]

    failed, reports, reported = run(scenario())
    # A file that cannot be opened has no size: its upload begins stating none.
    assert reports == [UploadProgressStarted(phase="started")]
    assert failed.code == "error"
    assert failed.message.startswith("POST /resources was not sent: its source could not be opened: ")
    if held == "a device":
        # It opens, and is no regular file: what was opened is closed again.
        assert failed.message == "POST /resources was not sent: its source could not be opened: it is not a regular file"
        assert failed.__cause__ is None
    else:
        assert isinstance(failed.__cause__, FileNotFoundError if held == "missing" else IsADirectoryError)
    assert reported == [failed]
    # It is asked for once, to measure it as the upload begins, and is not sent at all.
    assert opened.asked == 1
    assert opened.all_closed()


@final
class ChangesHeld(httpx.AsyncBaseTransport):
    """Sends each request on, but reads each upload's body to its first piece of bytes, then changes the held file as `change` does,
    and reads on."""

    def __init__(self, held: Path, change: Callable[[Path], None]) -> None:
        self._held = held
        self._change = change
        self.sent = 0
        self._sending = httpx.AsyncHTTPTransport()

    @override
    async def handle_async_request(self, request: httpx.Request) -> httpx.Response:
        if (request.method, request.url.path) != ("POST", "/resources"):
            return await self._sending.handle_async_request(request)
        assert isinstance(request.stream, httpx.AsyncByteStream)
        self.sent += 1
        pieces = aiter(request.stream)
        for _ in range(2):
            await anext(pieces)
        self._change(self._held)
        async for _ in pieces:
            pass
        raise AssertionError("a held file whose size changed was sent whole")

    @override
    async def aclose(self) -> None:
        await self._sending.aclose()


def grown(path: Path) -> None:
    with path.open("ab") as file:
        file.write(b"more")


def shrunk(path: Path) -> None:
    os.truncate(path, 70_000)


@pytest.mark.parametrize(
    ("change", "said"),
    [(grown, f"gave more bytes than the {len(EVERY_BYTE)} it states"), (shrunk, f"gave 70000 bytes of the {len(EVERY_BYTE)} it states")],
    ids=["grown", "shrunk"],
)
def test_a_held_file_whose_size_changes_as_it_is_sent_fails_as_a_length_it_does_not_give_and_is_closed(
    tmp_path: Path, opened: Opened, change: Callable[[Path], None], said: str
) -> None:
    held = tmp_path / "every-byte.png"
    held.write_bytes(EVERY_BYTE)
    changes = ChangesHeld(held, change)

    async def scenario() -> TransportError:
        async with GatewayServer() as gateway, httpx.AsyncClient(transport=changes) as http:
            transport = HttpTransport(gateway.origin, token=Variable[str | None]("t"), channels=("beckon:focus",), timing=QUICK, http=http)
            async with transport:
                with pytest.raises(TransportError) as failed:
                    await soon(transport.content.put_binary(held_upload(held)))
                return failed.value

    failed = run(scenario())
    assert (failed.code, failed.message, failed.__cause__) == ("error", f"POST /resources was not sent: its source {said}", None)
    assert changes.sent == 1
    # The opening that measures it as the upload begins is the one its sending reads.
    assert len(opened.files) == 1
    assert opened.all_closed()


@final
class GrowsHeldAfterFirstSending(httpx.AsyncBaseTransport):
    """Sends each request on, and grows the held file once the upload's first sending is over, however it ended."""

    def __init__(self, held: Path) -> None:
        self._held = held
        self.sendings = 0
        self._sending = httpx.AsyncHTTPTransport()

    @override
    async def handle_async_request(self, request: httpx.Request) -> httpx.Response:
        if (request.method, request.url.path) != ("POST", "/resources"):
            return await self._sending.handle_async_request(request)
        self.sendings += 1
        try:
            return await self._sending.handle_async_request(request)
        finally:
            if self.sendings == 1:
                grown(self._held)

    @override
    async def aclose(self) -> None:
        await self._sending.aclose()


def test_a_held_file_that_grew_after_a_sending_that_got_no_answer_fails_as_an_error_is_reported_and_is_not_sent_again(
    tmp_path: Path, opened: Opened
) -> None:
    held = tmp_path / "every-byte.png"
    held.write_bytes(EVERY_BYTE)
    grows = GrowsHeldAfterFirstSending(held)

    async def scenario() -> tuple[TransportError, list[XynologError], list[UploadProgress], int]:
        async with GatewayServer() as gateway, httpx.AsyncClient(transport=grows) as http:
            gateway.scripted[("POST", "/resources")] = [Answer(hang_up=True)]
            transport = HttpTransport(gateway.origin, token=Variable[str | None]("t"), channels=("beckon:focus",), timing=QUICK, http=http)
            async with transport:
                failures = transport.failures()
                upload = transport.content.put_binary(held_upload(held))
                reports = [progress async for progress in upload]
                with pytest.raises(TransportError) as failed:
                    await soon(upload)
            return failed.value, [error async for error in failures], reports, len(gateway.of("POST", "/resources"))

    failed, reported, reports, arrived = run(scenario())
    # One upload, one length: the size the file had when it began, which the opening of the grown file finds it is not.
    said = f"the file is {len(EVERY_BYTE) + len(b'more')} bytes, not the {len(EVERY_BYTE)} it states"
    assert failed.code == "error"
    assert failed.message == f"POST /resources was not sent: its source failed after 0 bytes: {ValueError(said)!r}"
    assert isinstance(failed.__cause__, ValueError)
    assert str(failed.__cause__) == said
    assert reported == [failed]
    started, *sending = reports
    assert started == UploadProgressStarted(phase="started", total_bytes=len(EVERY_BYTE))
    progress = [report for report in sending if isinstance(report, UploadProgressProgress)]
    assert progress == sending
    assert {report.total_bytes for report in progress} == {len(EVERY_BYTE)}
    # The first sending arrived whole. The second failed as it opened the file, before its request was made: nothing more was sent.
    assert (grows.sendings, arrived) == (1, 1)
    # The opening that measures it as the upload begins is the one its first sending reads; the second makes one of its own.
    assert len(opened.files) == 2
    assert opened.all_closed()


def test_a_held_file_its_caller_cancels_while_it_is_being_sent_is_closed(tmp_path: Path, opened: Opened) -> None:
    held = tmp_path / "every-byte.png"
    held.write_bytes(EVERY_BYTE)

    async def scenario() -> None:
        reads = ReadsPart(holding=True)
        async with GatewayServer() as gateway, httpx.AsyncClient(transport=reads) as http:
            transport = HttpTransport(gateway.origin, token=Variable[str | None]("t"), channels=("beckon:focus",), timing=QUICK, http=http)
            async with transport:
                upload = transport.content.put_binary(held_upload(held))

                async def created() -> ResourceId:
                    return (await upload).resource_id

                uploading = asyncio.ensure_future(created())
                await soon(reads.held.wait())
                uploading.cancel()
                with pytest.raises(asyncio.CancelledError):
                    await soon(uploading)

    run(scenario())
    # The opening that measures it as the upload begins is the one its sending reads.
    assert len(opened.files) == 1
    assert opened.all_closed()


def test_an_upload_answered_with_a_status_that_promises_recovery_is_sent_again_with_its_key_its_bytes_and_its_fields() -> None:
    async def scenario() -> tuple[str, bool, bool]:
        async with GatewayServer() as gateway, transport_to(gateway) as transport:
            gateway.scripted[("POST", "/resources")] = [Answer(status=503, body=b'{"error":"The Archivist cannot be reached"}')]
            created = await soon(transport.content.put_binary(an_upload()))
            first, again = gateway.of("POST", "/resources")
            return created.resource_id, first.headers["idempotency-key"] == again.headers["idempotency-key"], first.body == again.body

    assert run(scenario()) == ("res-uploaded-2", True, True)


def test_an_upload_that_got_no_answer_is_sent_again_once() -> None:
    async def scenario() -> tuple[str, bool, str, int]:
        async with GatewayServer() as gateway, transport_to(gateway) as transport:
            gateway.scripted[("POST", "/resources")] = [Answer(hang_up=True)]
            created = await soon(transport.content.put_binary(an_upload()))
            first, again = gateway.of("POST", "/resources")
            # Unanswered twice: the second is the answer.
            gateway.scripted[("POST", "/resources")] = [Answer(hang_up=True), Answer(hang_up=True)]
            with pytest.raises(TransportError) as unanswered:
                await soon(transport.content.put_binary(an_upload()))
            sent = len(gateway.of("POST", "/resources"))
            return created.resource_id, first.headers["idempotency-key"] == again.headers["idempotency-key"], unanswered.value.code, sent

    assert run(scenario()) == ("res-uploaded-2", True, "unavailable", 4)


def test_an_upload_refused_as_it_stands_is_not_sent_again() -> None:
    async def scenario() -> list[tuple[str, int | None, int]]:
        async with GatewayServer() as gateway, transport_to(gateway) as transport:
            refusals: list[tuple[str, int | None, int]] = []
            for status in (400, 422):
                gateway.scripted[("POST", "/resources")] = [Answer(status=status, body=b'{"error":"Refused"}')]
                before = len(gateway.of("POST", "/resources"))
                with pytest.raises(TransportError) as refused:
                    await soon(transport.content.put_binary(an_upload()))
                refusals.append((refused.value.code, refused.value.status, len(gateway.of("POST", "/resources")) - before))
            return refusals

    assert run(scenario()) == [("bad-request", 400, 1), ("unprocessable", 422, 1)]


def test_an_upload_its_caller_cancels_while_it_waits_to_be_sent_again_is_not_sent_again() -> None:
    async def scenario() -> tuple[int, list[XynologError]]:
        async with GatewayServer() as gateway:
            gateway.scripted[("POST", "/resources")] = [Answer(status=503, headers={"Retry-After": "60"}, body=b'{"error":"Not now"}')]
            async with transport_to(gateway) as transport:
                failures = transport.failures()
                upload = transport.content.put_binary(an_upload())

                async def created() -> str:
                    return (await upload).resource_id

                uploading = asyncio.ensure_future(created())
                await soon(gateway.arrived("POST", "/resources"))
                # Answered by now, and waiting out the minute its answer stated.
                await asyncio.sleep(0.1)
                uploading.cancel()
                with pytest.raises(asyncio.CancelledError):
                    await soon(uploading)
                await asyncio.sleep(0.05)
            return len(gateway.of("POST", "/resources")), [error async for error in failures]

    assert run(scenario()) == (1, [])


def test_a_transport_closed_under_an_upload_and_a_read_ends_each_as_a_request_that_got_no_answer() -> None:
    async def scenario() -> tuple[str, str, str]:
        async with GatewayServer() as gateway:
            gateway.scripted[("POST", "/resources")] = [Answer(hold=True)]
            gateway.scripted[("GET", "/api/health")] = [Answer(hold=True)]
            transport = HttpTransport(gateway.origin, token=Variable[str | None]("t"), channels=("beckon:focus",), timing=TransportTiming())
            async with transport:
                upload = transport.content.put_binary(
                    PutBinaryRequest(name="n", file=byte_source_of(b"abc"), format="text/plain", storage_uri="file://n")
                )

                async def created() -> str:
                    return (await upload).resource_id

                uploading = asyncio.ensure_future(created())
                asking = asyncio.ensure_future(transport.health_check())
                await soon(gateway.arrived("POST", "/resources"))
                await soon(gateway.arrived("GET", "/api/health"))
            # Closed: nothing of the transport's is left running, and each caller has its answer.
            with pytest.raises(TransportError) as uploaded:
                await soon(uploading)
            with pytest.raises(TransportError) as asked:
                await soon(asking)
            # And nothing is sent of a closed one.
            with pytest.raises(TransportError) as after:
                await soon(transport.health_check())
            assert len(gateway.of("GET", "/api/health")) == 1
            return uploaded.value.code, asked.value.code, after.value.code

    assert run(scenario()) == ("unavailable", "unavailable", "error")


def test_a_transport_over_its_caller_s_client_closed_under_an_upload_a_read_and_a_stream_ends_each_and_leaves_the_client_open() -> None:
    async def scenario() -> tuple[str, str, str, bool, bool]:
        recording = Recording()
        async with GatewayServer() as gateway, httpx.AsyncClient(transport=recording) as http:
            gateway.scripted[("POST", "/resources")] = [Answer(hold=True)]
            gateway.scripted[("GET", "/api/health")] = [Answer(hold=True)]
            gateway.stored[RESOURCE] = ("application/octet-stream", EVERY_BYTE)
            transport = HttpTransport(
                gateway.origin, token=Variable[str | None]("t"), channels=("beckon:focus",), http=http, timing=TransportTiming()
            )
            async with transport:
                upload = transport.content.put_binary(
                    PutBinaryRequest(name="n", file=byte_source_of(b"abc"), format="text/plain", storage_uri="file://n")
                )

                async def created() -> str:
                    return (await upload).resource_id

                uploading = asyncio.ensure_future(created())
                asking = asyncio.ensure_future(transport.health_check())
                # Begun, and not yet read.
                streamed = await soon(transport.content.get_binary_stream(RESOURCE))
                await soon(gateway.arrived("POST", "/resources"))
                await soon(gateway.arrived("GET", "/api/health"))
            # Closed: nothing of the transport's is left on the wire, and each caller has its answer.
            with pytest.raises(TransportError) as uploaded:
                await soon(uploading)
            with pytest.raises(TransportError) as asked:
                await soon(asking)
            async with aclosing(streamed.stream) as pieces:
                with pytest.raises(TransportError) as read:
                    _ = [piece async for piece in pieces]
            return uploaded.value.code, asked.value.code, read.value.code, gateway.came_through(recording), http.is_closed

    # The client is its caller's: the transport ends what it began on it, and does not close it.
    assert run(scenario()) == ("unavailable", "unavailable", "unavailable", True, False)


# ── Several files ───────────────────────────────────────────────────────


def a_sketch(picture: ByteSource, strokes: ByteSource) -> PutBinaryRequest:
    """A picture, with the strokes it was drawn as and the words written on it."""
    return PutBinaryRequest(
        name="A sketch",
        file=picture,
        format="image/png",
        storage_uri="file://uploads/sketch.png",
        entity_types=["Sketch"],
        representations=[
            the_strokes(strokes),
            PutRepresentationRequest(
                file=byte_source_of(WORDS), format="text/plain", rel="other", storage_uri="file://uploads/sketch.txt", language="es"
            ),
        ],
    )


def the_strokes(file: ByteSource) -> PutRepresentationRequest:
    return PutRepresentationRequest(
        file=file, format="application/vnd.apple.drawing", rel="source", storage_uri="file://uploads/sketch.drawing"
    )


def test_an_upload_brings_a_resource_s_further_files_in_order_each_unchanged_and_says_what_each_is() -> None:
    async def scenario() -> tuple[ResourceId, list[tuple[str, bytes, dict[str, str]]], int, int, list[UploadProgress]]:
        async with GatewayServer() as gateway, transport_to(gateway) as transport:
            upload = transport.content.put_binary(a_sketch(byte_source_of(EVERY_BYTE), byte_source_of(STROKES)))
            reports = [progress async for progress in upload]
            created = await upload
            [sent] = gateway.of("POST", "/resources")
            return created.resource_id, sent.parts(), int(sent.headers["content-length"]), len(sent.body), reports

    created, parts, stated_length, length, reports = run(scenario())
    # What every upload states, then the display; then the rest it states, the further files' description among it, then those files.
    names = ["name", "format", "storageUri", "file", "representationFields", "entityTypes", "representation", "representation"]
    assert [name for name, _, _ in parts] == names
    assert [data for name, data, _ in parts if name in {"file", "representation"}] == [EVERY_BYTE, STROKES, WORDS]
    assert [headers for name, _, headers in parts if name == "representation"] == [
        {
            "content-disposition": 'form-data; name="representation"; filename="sketch.drawing"',
            "content-type": "application/vnd.apple.drawing",
        },
        {"content-disposition": 'form-data; name="representation"; filename="sketch.txt"', "content-type": "text/plain"},
    ]
    [described] = [data.decode() for name, data, _ in parts if name == "representationFields"]
    assert described == (
        '[{"format":"application/vnd.apple.drawing","rel":"source","storageUri":"file://uploads/sketch.drawing"},'
        '{"format":"text/plain","rel":"other","storageUri":"file://uploads/sketch.txt","language":"es"}]'
    )
    assert stated_length == length
    total = len(EVERY_BYTE) + len(STROKES) + len(WORDS)
    progress = one_count(reports, total=total, sent=total, of=created)
    # One count over them all: it goes on from one file to the next.
    assert any(len(EVERY_BYTE) < report.bytes_uploaded < len(EVERY_BYTE) + len(STROKES) for report in progress)


@pytest.mark.parametrize("further", [None, list[PutRepresentationRequest]()], ids=["none stated", "an empty list"])
def test_an_upload_with_no_further_files_sends_no_part_of_them(further: list[PutRepresentationRequest] | None) -> None:
    async def scenario() -> list[str]:
        async with GatewayServer() as gateway, transport_to(gateway) as transport:
            await transport.content.put_binary(replace(an_upload(), representations=further))
            [sent] = gateway.of("POST", "/resources")
            return [name for name, _, _ in sent.parts()]

    assert run(scenario()) == ["name", "format", "storageUri", "file"]


def test_an_upload_one_of_whose_files_states_no_length_states_none_and_counts_them_all() -> None:
    counted = Counted(None)

    async def scenario() -> tuple[ResourceId, dict[str, str], list[bytes], list[UploadProgress]]:
        async with GatewayServer() as gateway, transport_to(gateway) as transport:
            upload = transport.content.put_binary(a_sketch(byte_source_of(STROKES), counted.source))
            reports = [progress async for progress in upload]
            created = await upload
            [sent] = gateway.of("POST", "/resources")
            files = [data for name, data, _ in sent.parts() if name in {"file", "representation"}]
            return created.resource_id, sent.headers, files, reports

    created, headers, files, reports = run(scenario())
    assert "content-length" not in headers
    assert files == [STROKES, EVERY_BYTE, WORDS]
    one_count(reports, total=None, sent=len(STROKES) + len(EVERY_BYTE) + len(WORDS), of=created)
    assert (counted.opened, counted.closed) == (1, 1)


def test_an_upload_of_several_files_sent_again_opens_each_of_them_again_under_the_same_key() -> None:
    picture, strokes = Counted(len(EVERY_BYTE)), Counted(len(EVERY_BYTE))

    async def scenario() -> tuple[list[str], list[bytes], int]:
        async with GatewayServer() as gateway, transport_to(gateway) as transport:
            gateway.scripted[("POST", "/resources")] = [Answer(status=503, body=b'{"error":"The Archivist cannot be reached"}')]
            upload = transport.content.put_binary(a_sketch(picture.source, strokes.source))
            reports = [progress async for progress in upload]
            total = 2 * len(EVERY_BYTE) + len(WORDS)
            one_count(reports, total=total, sent=total, of=(await upload).resource_id)
            sent = gateway.of("POST", "/resources")
            return [asked.headers["idempotency-key"] for asked in sent], [asked.body for asked in sent], len(sent)

    keys, bodies, sent = run(scenario())
    assert sent == 2
    assert keys[0] == keys[1]
    assert bodies[0] == bodies[1]
    assert (picture.opened, picture.closed, strokes.opened, strokes.closed) == (2, 2, 2, 2)


@pytest.mark.parametrize(
    "how",
    ["cannot be opened", "a read fails", "a read fails as the network would", "gives more than it states", "gives fewer than it states"],
)
def test_an_upload_one_of_whose_further_files_fails_ends_as_an_error_caused_by_it_and_releases_every_file(how: str) -> None:
    picture, failing = Counted(len(EVERY_BYTE)), Failing(how)

    async def scenario() -> tuple[TransportError, list[XynologError]]:
        async with GatewayServer() as gateway:
            async with transport_to(gateway) as transport:
                failures = transport.failures()
                with pytest.raises(TransportError) as failed:
                    await soon(transport.content.put_binary(a_sketch(picture.source, failing.source)))
            return failed.value, [error async for error in failures]

    failed, reported = run(scenario())
    assert failed.code == "error"
    assert failed.message.startswith("POST /resources was not sent: its source ")
    assert failed.__cause__ is failing.error
    assert reported == [failed]
    # Not sent again: each was opened once, and each opening was released.
    assert (picture.opened, picture.closed) == (1, 1)
    assert failing.opened == 1
    assert failing.closed == (0 if how == "cannot be opened" else 1)


def test_each_file_of_an_upload_is_released_though_another_fails_to_close() -> None:
    closes_badly, strokes = ClosesBadly(len(EVERY_BYTE) - 1), Counted(len(EVERY_BYTE))

    async def scenario() -> list[XynologError]:
        async with GatewayServer() as gateway:
            async with transport_to(gateway) as transport:
                failures = transport.failures()
                with pytest.raises(TransportError):
                    await soon(transport.content.put_binary(a_sketch(closes_badly.source, strokes.source)))
            return [error async for error in failures]

    reported = run(scenario())
    [error] = closes_badly.errors
    assert unclosed(reported[-1], error)
    assert (strokes.opened, strokes.closed) == (1, 1)


def test_a_held_file_of_an_upload_that_cannot_be_opened_ends_it_and_the_others_are_closed(tmp_path: Path, opened: Opened) -> None:
    held, missing = tmp_path / "sketch.png", tmp_path / "missing.drawing"
    held.write_bytes(EVERY_BYTE)

    async def scenario() -> tuple[TransportError, list[UploadProgress], int]:
        async with GatewayServer() as gateway, transport_to(gateway) as transport:
            upload = transport.content.put_binary(a_sketch(held, missing))
            reports = [progress async for progress in upload]
            with pytest.raises(TransportError) as failed:
                await soon(upload)
            return failed.value, reports, len(gateway.of("POST", "/resources"))

    failed, reports, sent = run(scenario())
    # One file with no size leaves the upload none to state.
    assert reports == [UploadProgressStarted(phase="started")]
    assert isinstance(failed.__cause__, FileNotFoundError)
    assert sent == 0
    assert opened.asked == 2
    assert len(opened.files) == 1
    assert opened.all_closed()


def test_an_upload_of_held_files_is_their_sizes_together(tmp_path: Path, opened: Opened) -> None:
    held, drawn = tmp_path / "sketch.png", tmp_path / "sketch.drawing"
    held.write_bytes(EVERY_BYTE)
    drawn.write_bytes(STROKES)

    async def scenario() -> tuple[ResourceId, list[bytes], list[UploadProgress]]:
        async with GatewayServer() as gateway, transport_to(gateway) as transport:
            upload = transport.content.put_binary(a_sketch(held, drawn))
            reports = [progress async for progress in upload]
            created = await upload
            [sent] = gateway.of("POST", "/resources")
            return created.resource_id, [data for name, data, _ in sent.parts() if name in {"file", "representation"}], reports

    created, files, reports = run(scenario())
    assert files == [EVERY_BYTE, STROKES, WORDS]
    total = len(EVERY_BYTE) + len(STROKES) + len(WORDS)
    one_count(reports, total=total, sent=total, of=created)
    assert len(opened.files) == 2
    assert opened.all_closed()


def test_an_upload_its_caller_cancels_releases_every_one_of_its_files() -> None:
    picture, strokes = Counted(len(EVERY_BYTE)), Counted(len(EVERY_BYTE))

    async def scenario() -> None:
        reads = ReadsPart(holding=True)
        async with GatewayServer() as gateway, httpx.AsyncClient(transport=reads) as http:
            transport = HttpTransport(gateway.origin, token=Variable[str | None]("t"), channels=("beckon:focus",), timing=QUICK, http=http)
            async with transport:
                upload = transport.content.put_binary(a_sketch(picture.source, strokes.source))

                async def created() -> ResourceId:
                    return (await upload).resource_id

                uploading = asyncio.ensure_future(created())
                await soon(reads.held.wait())
                uploading.cancel()
                with pytest.raises(asyncio.CancelledError):
                    await soon(uploading)

    run(scenario())
    assert (picture.opened, picture.closed, strokes.opened, strokes.closed) == (1, 1, 1, 1)


# ── One more file of a resource ─────────────────────────────────────────


def test_a_file_added_to_a_resource_is_sent_to_it_with_what_it_is_and_gives_what_the_gateway_answers() -> None:
    async def scenario() -> tuple[JsonValue, list[tuple[str, bytes, dict[str, str]]], dict[str, str], int, list[UploadProgress]]:
        async with GatewayServer() as gateway, transport_to(gateway) as transport:
            upload = transport.content.put_representation(RESOURCE, the_strokes(byte_source_of(STROKES)))
            reports = [progress async for progress in upload]
            answered = await upload
            [sent] = gateway.of("POST", REPRESENTATIONS)
            return answered.model_dump(mode="json", exclude_unset=True), sent.parts(), sent.headers, len(sent.body), reports

    answered, parts, headers, length, reports = run(scenario())
    assert answered == {
        "representation": {
            "mediaType": "application/vnd.apple.drawing",
            "rel": "source",
            "storageUri": "file://uploads/sketch.drawing",
            "checksum": hashlib.sha256(STROKES).hexdigest(),
            "byteSize": len(STROKES),
        }
    }
    assert [(name, data) for name, data, _ in parts] == [
        ("format", b"application/vnd.apple.drawing"),
        ("rel", b"source"),
        ("storageUri", b"file://uploads/sketch.drawing"),
        ("file", STROKES),
    ]
    assert parts[-1][2] == {
        "content-disposition": 'form-data; name="file"; filename="sketch.drawing"',
        "content-type": "application/vnd.apple.drawing",
    }
    assert int(headers["content-length"]) == length
    assert headers["idempotency-key"]
    # It ends with the resource the file was added to, which its answer does not name.
    one_count(reports, total=len(STROKES), sent=len(STROKES), of=RESOURCE)


def test_a_resource_s_id_is_one_segment_of_the_path_a_file_is_added_at() -> None:
    # An id admits nothing a path reads as its own, so there is nothing of one to encode.
    for text in ("res/1", "res 1", "res?1", "res%2F1", "..", "é"):
        assert ResourceId.parse(text) is None
    every_kind = ResourceId("Az09_-")

    async def scenario() -> list[str]:
        async with GatewayServer() as gateway, transport_to(gateway) as transport:
            await transport.content.put_representation(every_kind, the_strokes(byte_source_of(STROKES)))
            return [asked.path for asked in gateway.asked if asked.method == "POST" and asked.path.startswith("/resources")]

    assert run(scenario()) == ["/resources/Az09_-/representations"]


@pytest.mark.parametrize(
    "first",
    [Answer(hang_up=True), Answer(status=503, body=b'{"error":"The Archivist cannot be reached"}')],
    ids=["no answer", "a status that promises recovery"],
)
def test_a_file_added_to_a_resource_is_sent_once_more_under_the_same_key(first: Answer) -> None:
    counted = Counted(len(EVERY_BYTE))

    async def scenario() -> tuple[int | None, list[str], list[bytes], list[XynologError]]:
        async with GatewayServer() as gateway:
            gateway.scripted[("POST", REPRESENTATIONS)] = [first]
            async with transport_to(gateway) as transport:
                failures = transport.failures()
                answered = await soon(transport.content.put_representation(RESOURCE, the_strokes(counted.source)))
            sent = gateway.of("POST", REPRESENTATIONS)
            return (
                answered.representation.byte_size,
                [asked.headers["idempotency-key"] for asked in sent],
                [asked.body for asked in sent],
                [error async for error in failures],
            )

    size, keys, bodies, reported = run(scenario())
    assert size == len(EVERY_BYTE)
    assert len(keys) == 2
    assert keys[0] == keys[1]
    assert bodies[0] == bodies[1]
    # The first failure was no outcome: nothing is reported.
    assert reported == []
    assert (counted.opened, counted.closed) == (2, 2)


def test_a_file_added_to_a_resource_that_is_refused_or_cannot_be_read_fails_naming_where_it_was_sent() -> None:
    failing = Failing("a read fails")

    async def scenario() -> tuple[TransportError, TransportError, list[XynologError]]:
        async with GatewayServer() as gateway:
            gateway.scripted[("POST", REPRESENTATIONS)] = [Answer(status=409, body=b'{"error":"Another file is there"}')]
            async with transport_to(gateway) as transport:
                failures = transport.failures()
                with pytest.raises(TransportError) as refused:
                    await soon(transport.content.put_representation(RESOURCE, the_strokes(byte_source_of(STROKES))))
                with pytest.raises(TransportError) as unread:
                    await soon(transport.content.put_representation(RESOURCE, the_strokes(failing.source)))
            return refused.value, unread.value, [error async for error in failures]

    refused, unread, reported = run(scenario())
    assert (refused.status, refused.message) == (409, "Another file is there")
    assert unread.code == "error"
    assert unread.message.startswith(f"POST {REPRESENTATIONS} was not sent: its source ")
    assert unread.__cause__ is failing.error
    assert reported == [refused, unread]
    assert (failing.opened, failing.closed) == (1, 1)


# ── A turn's message, and a text a model is given ───────────────────────


def test_a_message_is_put_to_its_turn_with_what_it_says_of_it_and_gives_the_resource_made() -> None:
    async def scenario() -> tuple[ResourceId, Asked, list[UploadProgress]]:
        async with GatewayServer() as gateway, transport_to(gateway) as transport:
            upload = transport.content.put_message(CONVERSATION, TURN, a_message_of_every_member())
            reports = [progress async for progress in upload]
            created = await upload
            [sent] = gateway.of("PUT", TURNS)
            return created.resource_id, sent, reports

    created, sent, reports = run(scenario())
    assert created == "res-of-t-2"
    assert [(name, data) for name, data, _ in sent.parts()] == [
        ("name", b'In the "hills"\r\nabove'),
        ("format", b"text/markdown"),
        ("file", WORDS),
        ("priorTurnId", b"t-1"),
        ("runId", b"run-1"),
        ("instrument", b'[{"name":"gemma3:27b","provider":"ollama","settings":{"temperature":0.7,"maxTokens":500}}]'),
    ]
    assert sent.form()["file"][1] == {
        "content-disposition": 'form-data; name="file"; filename="In the %22hills%22%0D%0Aabove"',
        "content-type": "text/markdown",
    }
    assert int(sent.headers["content-length"]) == len(sent.body)
    # Its path names it, so it has no need of a key.
    assert "idempotency-key" not in sent.headers
    one_count(reports, total=len(WORDS), sent=len(WORDS), of=created)


def test_a_message_that_begins_a_conversation_says_of_no_turn_before_it_and_no_run() -> None:
    first = PutMessageRequest(name="Asked", file=byte_source_of(b"Where?"), format="text/plain")

    async def scenario() -> list[str]:
        async with GatewayServer() as gateway, transport_to(gateway) as transport:
            await transport.content.put_message(CONVERSATION, TURN, first)
            return [name for name, _, _ in gateway.of("PUT", TURNS)[0].parts()]

    assert run(scenario()) == ["name", "format", "file"]


@pytest.mark.parametrize(
    ("made_as", "media_type"), list(gateway_http.GIVEN_TEXT_FORMATS.items()), ids=list(gateway_http.GIVEN_TEXT_FORMATS)
)
def test_a_given_text_is_sent_as_which_text_it_is_and_its_bytes_and_gives_the_resource_that_holds_it(
    made_as: GivenTextKind, media_type: str
) -> None:
    async def scenario() -> tuple[ResourceId, Asked, list[UploadProgress]]:
        async with GatewayServer() as gateway, transport_to(gateway) as transport:
            upload = transport.content.put_given_text(a_given_text(made_as))
            reports = [progress async for progress in upload]
            created = await upload
            [sent] = gateway.of("POST", GIVEN_TEXTS)
            return created.resource_id, sent, reports

    created, sent, reports = run(scenario())
    assert created == "res-given-1"
    # Its caller names no file and states no format: the file is named by which text it is, and is of that text's media type.
    assert [(name, data) for name, data, _ in sent.parts()] == [("madeAs", made_as.encode()), ("file", WORDS)]
    assert sent.form()["file"][1] == {
        "content-disposition": f'form-data; name="file"; filename="{made_as}"',
        "content-type": media_type,
    }
    assert "idempotency-key" not in sent.headers
    one_count(reports, total=len(WORDS), sent=len(WORDS), of=created)


ONCE = [Answer(hang_up=True), Answer(status=503, body=b'{"error":"The Archivist cannot be reached"}')]
"""What an upload is answered that does not say whether the gateway acted on it, or promises that it will."""


@pytest.mark.parametrize("first", ONCE, ids=["no answer", "a status that promises recovery"])
def test_a_message_is_sent_once_more_to_its_turn_whole_and_under_no_key(first: Answer) -> None:
    counted = Counted(len(EVERY_BYTE))

    async def scenario() -> tuple[ResourceId, list[Asked], list[XynologError]]:
        async with GatewayServer() as gateway:
            gateway.scripted[("PUT", TURNS)] = [first]
            async with transport_to(gateway) as transport:
                failures = transport.failures()
                message = replace(a_message_of_every_member(), file=counted.source)
                created = await soon(transport.content.put_message(CONVERSATION, TURN, message))
            return created.resource_id, gateway.of("PUT", TURNS), [error async for error in failures]

    created, sent, reported = run(scenario())
    assert created == "res-of-t-2"
    assert len(sent) == 2
    assert sent[0].body == sent[1].body
    assert sent[1].form()["file"][0] == EVERY_BYTE
    assert [asked.headers.get("idempotency-key") for asked in sent] == [None, None]
    # The first failure was no outcome: nothing is reported.
    assert reported == []
    assert (counted.opened, counted.closed) == (2, 2)


@pytest.mark.parametrize(
    ("first", "status"), list(zip(ONCE, (None, 503), strict=True)), ids=["no answer", "a status that promises recovery"]
)
def test_a_given_text_is_not_sent_again_for_nothing_says_whether_it_arrived(first: Answer, status: int | None) -> None:
    async def scenario() -> tuple[TransportError, int, list[XynologError]]:
        async with GatewayServer() as gateway:
            gateway.scripted[("POST", GIVEN_TEXTS)] = [first]
            async with transport_to(gateway) as transport:
                failures = transport.failures()
                with pytest.raises(TransportError) as failed:
                    await soon(transport.content.put_given_text(a_given_text()))
            return failed.value, len(gateway.of("POST", GIVEN_TEXTS)), [error async for error in failures]

    failed, sent, reported = run(scenario())
    assert (failed.code, failed.status, sent) == ("unavailable", status, 1)
    assert reported == [failed]


def test_a_conversation_and_a_run_are_what_the_gateway_answers_and_one_that_is_not_there_fails_as_not_found() -> None:
    held, made = conversation("c-1"), conversation_run("c-1", "run-1")

    async def scenario() -> tuple[JsonValue, JsonValue, list[TransportError], list[XynologError], list[str]]:
        async with GatewayServer() as gateway:
            gateway.conversations = {"c-1": held, "c-1/runs/run-1": made}
            async with transport_to(gateway) as transport:
                failures = transport.failures()
                read = await transport.content.get_conversation(CONVERSATION)
                of_a_run = await transport.content.get_conversation_run(CONVERSATION, RUN)
                with pytest.raises(TransportError) as no_conversation:
                    await transport.content.get_conversation(ConversationId("c-2"))
                with pytest.raises(TransportError) as no_run:
                    await transport.content.get_conversation_run(CONVERSATION, RunId("run-2"))
            return (
                read.model_dump(mode="json", exclude_unset=True),
                of_a_run.model_dump(mode="json", exclude_unset=True),
                [no_conversation.value, no_run.value],
                [error async for error in failures],
                [asked.path for asked in gateway.asked if asked.method == "GET"],
            )

    read, of_a_run, missing, reported, paths = run(scenario())
    assert (read, of_a_run) == (held, made)
    assert [(error.code, error.status) for error in missing] == [("not-found", 404)] * 2
    assert reported == missing
    assert paths == ["/conversations/c-1", "/conversations/c-1/runs/run-1", "/conversations/c-2", "/conversations/c-1/runs/run-2"]


def test_every_path_that_names_something_is_filled_with_the_ids_of_what_is_asked() -> None:
    ids = {"id": RESOURCE, "conversationId": CONVERSATION, "turnId": TURN, "runId": RUN}
    routes = [route for route in vars(gateway_http).values() if isinstance(route, gateway_http.GatewayRoute) and "{" in route.path]
    # A browser's own read of an image, which carries a media token in place of the transport's.
    routes.remove(gateway_http.GET_RESOURCE_REPRESENTATION_WITH_MEDIA_TOKEN)
    routes.remove(gateway_http.GET_RESOURCE_REPRESENTATION_WITH_MEDIA_TOKEN_AS_LD_JSON)

    async def scenario() -> set[tuple[str, str]]:
        async with GatewayServer() as gateway, transport_to(gateway) as transport:
            content = transport.content
            await content.put_representation(RESOURCE, a_representation_of_every_member())
            await content.put_message(CONVERSATION, TURN, a_message_of_every_member())
            reads = [
                content.get_binary(RESOURCE),
                content.get_resource_graph(RESOURCE),
                content.get_annotations(RESOURCE),
                content.get_conversation(CONVERSATION),
                content.get_conversation_run(CONVERSATION, RUN),
            ]
            # The gateway holds none of them: where each was asked for is what is held here.
            await asyncio.gather(*reads, return_exceptions=True)
            return {(asked.method, asked.path) for asked in gateway.asked}

    assert {(route.method, route.path.format_map(ids)) for route in routes} <= run(scenario())


# ── Reads ───────────────────────────────────────────────────────────────


def test_a_read_gives_the_bytes_unchanged_whole_or_as_they_arrive_and_one_that_is_not_there_fails_as_not_found() -> None:
    async def scenario() -> tuple[bytes, str, bytes, str, TransportError, list[XynologError]]:
        async with GatewayServer() as gateway, transport_to(gateway) as transport:
            gateway.stored[RESOURCE] = ("image/png", EVERY_BYTE)
            failures = transport.failures()
            whole = await transport.content.get_binary(RESOURCE)
            streamed = await transport.content.get_binary_stream(RESOURCE)
            async with aclosing(streamed.stream) as pieces:
                arrived = b"".join([piece async for piece in pieces])
            with pytest.raises(TransportError) as missing:
                await transport.content.get_binary(ResourceId("res-2"))
            await transport.close()
            return whole.data, whole.content_type, arrived, streamed.content_type, missing.value, [error async for error in failures]

    whole, whole_type, arrived, arrived_type, missing, reported = run(scenario())
    assert whole == arrived == EVERY_BYTE
    assert whole_type == arrived_type == "image/png"
    assert (missing.code, missing.status, missing.message) == ("not-found", 404, "The gateway has no such thing")
    assert reported == [missing]


def test_a_read_by_checksum_asks_for_it_encoded_and_a_read_without_one_asks_for_none() -> None:
    checksum = hashlib.sha256(STROKES).hexdigest()

    async def scenario() -> tuple[list[ResourceRepresentation], list[bytes], list[str]]:
        async with GatewayServer() as gateway, transport_to(gateway) as transport:
            gateway.stored[RESOURCE] = ("image/png", EVERY_BYTE)
            gateway.stored[f"{RESOURCE}?checksum={checksum}"] = ("application/vnd.apple.drawing", STROKES)
            gateway.stored[f"{RESOURCE}?checksum=a%20%26%2F%25b"] = ("text/plain", WORDS)
            whole: list[ResourceRepresentation] = []
            streamed: list[bytes] = []
            for asked in (None, checksum, "a &/%b"):
                whole.append(await transport.content.get_binary(RESOURCE, asked))
                async with aclosing((await transport.content.get_binary_stream(RESOURCE, asked)).stream) as pieces:
                    streamed.append(b"".join([piece async for piece in pieces]))
            return whole, streamed, [asked.path for asked in gateway.asked if asked.method == "GET"]

    whole, streamed, paths = run(scenario())
    assert whole == [
        ResourceRepresentation(data=EVERY_BYTE, content_type="image/png"),
        ResourceRepresentation(data=STROKES, content_type="application/vnd.apple.drawing"),
        ResourceRepresentation(data=WORDS, content_type="text/plain"),
    ]
    assert streamed == [EVERY_BYTE, STROKES, WORDS]
    # Each asked whole, and then as a stream.
    asked_for = ["/resources/res-1", f"/resources/res-1?checksum={checksum}", "/resources/res-1?checksum=a%20%26%2F%25b"]
    assert paths == [path for path in asked_for for _ in range(2)]


def test_a_read_of_bytes_does_not_ask_for_the_media_type_its_caller_s_client_asks_for() -> None:
    async def scenario() -> list[str]:
        async with GatewayServer() as gateway, httpx.AsyncClient(headers={"Accept": "application/json"}, trust_env=False) as http:
            gateway.stored[RESOURCE] = ("image/png", EVERY_BYTE)
            transport = HttpTransport(gateway.origin, token=Variable[str | None]("t"), channels=("beckon:focus",), timing=QUICK, http=http)
            async with transport:
                await soon(transport.content.get_binary(RESOURCE))
                async with aclosing((await soon(transport.content.get_binary_stream(RESOURCE))).stream) as pieces:
                    _ = [piece async for piece in pieces]
            return [asked.headers["accept"] for asked in gateway.asked if asked.path == f"/resources/{RESOURCE}"]

    # Which of a resource's files a read of its bytes gives is never the client's to choose.
    assert run(scenario()) == ["*/*", "*/*"]


def test_a_read_whose_bytes_stop_coming_fails_as_unavailable_and_one_left_early_ends() -> None:
    async def scenario() -> tuple[list[str], int]:
        async with GatewayServer() as gateway, transport_to(gateway) as transport:
            gateway.scripted[("GET", "/resources/res-1")] = [Answer(body=b"only this much", promise=10_000) for _ in range(2)]
            gateway.stored[RESOURCE] = ("text/plain", EVERY_BYTE)
            with pytest.raises(TransportError) as whole:
                await transport.content.get_binary(RESOURCE)
            streamed = await transport.content.get_binary_stream(RESOURCE)
            async with aclosing(streamed.stream) as pieces:
                with pytest.raises(TransportError) as arriving:
                    _ = [piece async for piece in pieces]
            left = await transport.content.get_binary_stream(RESOURCE)
            async with aclosing(left.stream) as pieces:
                first = await anext(pieces)
            return [whole.value.code, arriving.value.code], len(first)

    codes, first = run(scenario())
    assert codes == ["unavailable", "unavailable"]
    assert first > 0


READING = "application/vnd.xynolog.anchored-text+json"


def test_an_anchored_text_is_one_request_for_its_media_type_and_why_there_is_none_is_an_answer_and_no_failure() -> None:
    answers = [
        Answer(headers={"Content-Type": READING}, body=b'{"declined":"no-text-layer"}'),
        Answer(status=406, body=b'{"error":"None was made of what it holds now","code":"not-yet"}'),
        Answer(status=406, body=b'{"error":"It is an image","code":"no-such-type"}'),
        Answer(status=404, body=b'{"error":"It shows nothing","code":"representation"}'),
    ]

    async def scenario() -> tuple[list[JsonValue], list[tuple[str, str | None]], list[XynologError]]:
        async with GatewayServer() as gateway:
            gateway.scripted[("GET", "/resources/res-1")] = list(answers)
            async with transport_to(gateway) as transport:
                failures = transport.failures()
                read: list[JsonValue] = [written(await transport.content.get_anchored_text(RESOURCE)) for _ in answers]
            asked = [(asked.path, asked.headers.get("accept")) for asked in gateway.asked if asked.method == "GET"]
            return read, asked, [error async for error in failures]

    read, asked, reported = run(scenario())
    assert read == [{"kind": "declined", "declined": "no-text-layer"}, {"kind": "not-yet"}, {"kind": "no-map"}, {"kind": "no-map"}]
    assert asked == [("/resources/res-1", READING)] * 4
    assert reported == []


@pytest.mark.parametrize(
    ("answer", "code"),
    [
        (Answer(status=404, body=b'{"error":"Nobody has it","code":"resource"}'), "not-found"),
        (Answer(status=404, body=b"no such page"), "not-found"),
        (Answer(status=404, body=b'{"error":"No such page"}'), "not-found"),
        (Answer(status=404, body=b'{"error":"No such page","code":"not-yet"}'), "not-found"),
        (Answer(status=406, body=b'{"error":"Not acceptable"}'), "error"),
        (Answer(status=403, body=b'{"error":"Not yours","code":"representation"}'), "forbidden"),
        (Answer(body=b"no text at all"), "error"),
    ],
    ids=["no resource", "no words", "no code", "another code", "a 406 with no code", "another status", "no anchored text"],
)
def test_an_answer_that_does_not_say_there_is_no_text_is_a_failure_and_is_reported(answer: Answer, code: str) -> None:
    async def scenario() -> tuple[TransportError, list[XynologError]]:
        async with GatewayServer() as gateway:
            gateway.scripted[("GET", "/resources/res-1")] = [answer]
            async with transport_to(gateway) as transport:
                failures = transport.failures()
                with pytest.raises(TransportError) as failed:
                    await transport.content.get_anchored_text(RESOURCE)
            return failed.value, [error async for error in failures]

    failed, reported = run(scenario())
    assert failed.code == code
    assert reported == [failed]


def test_a_description_is_what_the_gateway_answers_and_an_answer_that_is_not_the_one_declared_is_a_failure() -> None:
    described: dict[str, JsonValue] = {
        "resource": {"@context": "https://schema.org/", "@id": "res-1", "name": "Described", "representations": []},
        "annotations": [],
    }

    async def scenario() -> tuple[JsonValue, TransportError]:
        async with GatewayServer() as gateway, transport_to(gateway) as transport:
            gateway.described[RESOURCE] = described
            graph = await transport.content.get_resource_graph(RESOURCE)
            gateway.scripted[("GET", "/resources/res-1")] = [Answer(body=b'{"resource": "not a description"}')]
            with pytest.raises(TransportError) as undeclared:
                await transport.content.get_resource_graph(RESOURCE)
            return graph.model_dump(mode="json", exclude_unset=True), undeclared.value

    graph, undeclared = run(scenario())
    assert graph == described
    assert (undeclared.code, undeclared.status) == ("error", 200)


def test_each_read_of_the_gateway_itself_is_one_request_to_its_own_path_and_carries_the_token_where_it_needs_one() -> None:
    answers: dict[str, dict[str, JsonValue]] = {
        "/api/health": {"status": "ok", "message": "serving", "version": "0.0.0", "timestamp": "2026-10-06T05:04:06.111Z"},
        "/api/status": {
            "status": "ok",
            "version": "0.0.0",
            "features": {"semanticContent": "on", "collaboration": "on"},
            "message": "serving",
            "authenticatedAs": "did:web:example.org:users:a",
        },
        "/api/users/me": {
            "did": "did:web:example.org:users:a",
            "email": "a@example.org",
            "name": None,
            "image": None,
            "domain": "example.org",
        },
        "/.well-known/oauth-protected-resource": {
            "resource": "https://kb.example.org",
            "authorization_servers": ["https://issuer.example.org"],
            "bearer_methods_supported": ["header"],
        },
    }

    async def scenario() -> tuple[list[JsonValue], list[tuple[str, str, str | None]]]:
        async with GatewayServer() as gateway, transport_to(gateway, token="the-token") as transport:
            gateway.answers = answers
            answered: list[JsonValue] = [
                (await transport.health_check()).model_dump(mode="json", exclude_unset=True),
                (await transport.get_status()).model_dump(mode="json", exclude_unset=True),
                (await transport.get_current_user()).model_dump(mode="json", exclude_unset=True),
                (await transport.get_protected_resource_metadata()).model_dump(mode="json", exclude_unset=True),
            ]
            return answered, [(a.method, a.path, a.headers.get("authorization")) for a in gateway.asked if a.path != "/bus/subscribe"]

    answered, asked = run(scenario())
    # What the gateway answered is what the caller is given: a null stays a null, and a time is the text it came as.
    assert answered == list(answers.values())
    assert asked == [
        ("GET", "/api/health", "Bearer the-token"),
        ("GET", "/api/status", "Bearer the-token"),
        ("GET", "/api/users/me", "Bearer the-token"),
        ("GET", "/.well-known/oauth-protected-resource", None),
    ]


def test_an_address_opens_one_file_with_the_token_minted_for_it_for_as_long_as_the_gateway_says() -> None:
    checksum = "a &/%b"
    file = "/api/resources/res-1?checksum=a%20%26%2F%25b&token="

    async def scenario() -> tuple[list[tuple[str, int]], bytes, list[tuple[str, str, str | None]], list[JsonValue]]:
        async with GatewayServer() as gateway, transport_to(gateway, token="the-token") as transport:
            gateway.scripted[("POST", "/api/tokens/media")] = [
                Answer(body=b'{"token":"a&b=c+d","expiresInSeconds":90}'),
                Answer(body=b'{"token":"another","expiresInSeconds":90}'),
            ]
            gateway.scripted[("GET", f"{file}a%26b%3Dc%2Bd")] = [Answer(headers={"Content-Type": "image/png"}, body=STROKES)]
            given = [await transport.get_media_url(RESOURCE, checksum) for _ in range(2)]
            async with httpx.AsyncClient(trust_env=False) as player:
                opened = await player.get(given[0].url)
            return (
                [(address.url.removeprefix(gateway.origin), address.expires_in_seconds) for address in given],
                opened.content,
                [(a.method, a.path, a.headers.get("authorization")) for a in gateway.asked if a.path != "/bus/subscribe"],
                [_JSON.validate_json(a.body) for a in gateway.of("POST", "/api/tokens/media")],
            )

    given, opened, asked, minted_for = run(scenario())
    # One asked for again is made of a new token.
    assert given == [(f"{file}a%26b%3Dc%2Bd", 90), (f"{file}another", 90)]
    assert opened == STROKES
    # The address is all its reader has: it sends no bearer.
    assert asked == [("POST", "/api/tokens/media", "Bearer the-token")] * 2 + [("GET", f"{file}a%26b%3Dc%2Bd", None)]
    assert minted_for == [{"resourceId": "res-1", "checksum": checksum}] * 2


def test_a_request_safe_to_repeat_is_made_a_second_time_and_one_that_is_not_is_not() -> None:
    not_now = Answer(status=503, body=b'{"error":"The gateway is starting"}')

    async def scenario() -> tuple[str, int, list[object], int, list[object], int, list[object], int]:
        async with GatewayServer() as gateway, transport_to(gateway) as transport:
            gateway.answers = {
                "/api/health": {"status": "ok", "message": "m", "version": "v", "timestamp": "t"},
                "/api/tokens/media": {"token": "m", "expiresInSeconds": 90},
            }
            # A status that promises recovery, on a read: asked again, and answered.
            gateway.scripted[("GET", "/api/health")] = [not_now]
            recovered = (await transport.health_check()).status
            asked_health = len(gateway.of("GET", "/api/health"))
            # The same status twice: the second is the answer.
            gateway.scripted[("GET", "/api/health")] = [not_now, not_now]
            with pytest.raises(TransportError) as twice:
                await transport.health_check()
            # On a request that may already have had its effect: not asked again.
            gateway.scripted[("POST", "/api/tokens/media")] = [not_now]
            with pytest.raises(TransportError) as posted:
                await transport.get_media_url(RESOURCE, "c-1")
            # A refusal that will be made again: not asked again.
            gateway.scripted[("GET", "/api/users/me")] = [NOT_FOUND]
            with pytest.raises(TransportError) as refused:
                await transport.get_current_user()
            return (
                recovered,
                asked_health,
                [twice.value.code, twice.value.status, twice.value.message],
                len(gateway.of("GET", "/api/health")),
                [posted.value.code, posted.value.status],
                len(gateway.of("POST", "/api/tokens/media")),
                [refused.value.code, refused.value.status],
                len(gateway.of("GET", "/api/users/me")),
            )

    assert run(scenario()) == (
        "ok",
        2,
        ["unavailable", 503, "The gateway is starting"],
        4,
        ["unavailable", 503],
        1,
        ["not-found", 404],
        1,
    )


def test_a_request_never_answered_fails_as_unavailable_at_its_deadline_and_is_not_made_again() -> None:
    async def scenario() -> tuple[str, int | None, int, str, int, list[TransportError]]:
        async with GatewayServer() as gateway, transport_to(gateway) as transport:
            failures = transport.failures()
            gateway.scripted[("GET", "/api/health")] = [Answer(hold=True)]
            with pytest.raises(TransportError) as late:
                await soon(transport.health_check())
            # One the gateway hangs up on is made a second time, since asking a read again changes nothing.
            gateway.scripted[("GET", "/api/status")] = [Answer(hang_up=True), Answer(hang_up=True)]
            with pytest.raises(TransportError) as unanswered:
                await soon(transport.get_status())
            asked = len(gateway.of("GET", "/api/health")), len(gateway.of("GET", "/api/status"))
            await transport.close()
            return late.value.code, late.value.status, asked[0], unanswered.value.code, asked[1], [error async for error in failures]

    code, status, asked_once, unanswered, asked_twice, reported = run(scenario())
    assert (code, status, asked_once) == ("unavailable", None, 1)
    assert (unanswered, asked_twice) == ("unavailable", 2)
    assert [error.code for error in reported] == ["unavailable", "unavailable"]


def test_a_refusal_whose_body_never_ends_is_the_refusal_with_no_words_at_its_deadline() -> None:
    async def scenario() -> tuple[str, int | None, str]:
        async with GatewayServer() as gateway, transport_to(gateway) as transport:
            gateway.scripted[("GET", "/api/users/me")] = [Answer(status=404, body=b'{"error":"ne', promise=100, stall=True)]
            with pytest.raises(TransportError) as refused:
                await soon(transport.get_current_user())
            return refused.value.code, refused.value.status, refused.value.message

    assert run(scenario()) == ("not-found", 404, "HTTP 404: Answered")
