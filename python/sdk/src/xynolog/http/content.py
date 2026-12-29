"""Bytes over the gateway's HTTP transport, as a `xynolog.transport.ContentTransport`.

An upload of a resource with its files (`POST /resources`), of one more file of
one or of its anchored text (`POST /resources/{id}/representations`), of a message
(`PUT /conversations/{conversationId}/turns/{turnId}`) or of a text a model is
given (`POST /given-texts`), a resource's bytes whole or as a stream
(`GET /resources/{id}`), its anchored text or its description as linked data
(the same, asked for by its media type), its annotations
(`GET /resources/{id}/annotations`), and a conversation
(`GET /conversations/{conversationId}`) and a run over it
(`GET /conversations/{conversationId}/runs/{runId}`). Bytes never ride the bus.

It makes its requests as the bus transport makes its own, so one here is
refused, tried again and reported as any other; and each but the reads of a
conversation and of a run is made in a span of the telemetry table
(`content.put`, `content.get`, `content.get_graph`,
`content.get_annotations`).
"""

import uuid
from collections.abc import AsyncGenerator, AsyncIterator, Callable, Mapping, Sequence
from contextlib import AsyncExitStack, closing
from dataclasses import dataclass
from http import HTTPStatus
from typing import Final, final, override

import httpx
from pydantic import JsonValue, TypeAdapter

from xynolog import telemetry
from xynolog._bus_log import bus_log
from xynolog._identifier import Identifier
from xynolog._produced import SourceFailed, Sources, opening, produced, read, unsent
from xynolog.anchored_text import unpack_anchored_text
from xynolog.errors import TransportError
from xynolog.http._withheld import why_unanswered
from xynolog.http.exchange import Exchange, Refused
from xynolog.http.gateway_http import (
    GET_CONVERSATION,
    GET_CONVERSATION_RUN,
    GET_RESOURCE_ANNOTATIONS,
    GET_RESOURCE_REPRESENTATION,
    GET_RESOURCE_REPRESENTATION_ANSWERS,
    GET_RESOURCE_REPRESENTATION_AS_LD_JSON,
    GET_RESOURCE_REPRESENTATION_AS_LD_JSON_ANSWERS,
    GIVEN_TEXT_FORMATS,
    QUERY_CHECKSUM,
    REQUEST_HEADER_IDEMPOTENCY_KEY,
    UPLOAD_GIVEN_TEXT,
    UPLOAD_GIVEN_TEXT_SENDS,
    UPLOAD_MESSAGE,
    UPLOAD_MESSAGE_SENDS,
    UPLOAD_REPRESENTATION,
    UPLOAD_REPRESENTATION_SENDS,
    UPLOAD_RESOURCE,
    UPLOAD_RESOURCE_SENDS,
    GatewayRoute,
)
from xynolog.identifiers import ConversationId, ResourceId, RunId, TurnId
from xynolog.identity import encode_uri_component
from xynolog.model import WireModel, json_text, written
from xynolog.required import read_as
from xynolog.transport import ContentTransport, Upload
from xynolog.types import (
    AddRepresentationResponse,
    AnchoredTextAbsent,
    AnchoredTextAnswer,
    AnchoredTextFieldsFormat,
    AnchoredTextFieldsRel,
    AnchoredTextUpload,
    ByteSource,
    ByteStream,
    Conversation,
    ConversationRunDetail,
    CreateResourceResponse,
    Fault,
    GetAnnotationsResponse,
    GetResourceResponse,
    GivenTextUpload,
    Instrument,
    MessageUpload,
    ProducedBytes,
    PutAnchoredTextRequest,
    PutBinaryRequest,
    PutGivenTextRequest,
    PutMessageRequest,
    PutRepresentationRequest,
    RepresentationFields,
    RepresentationNotAcceptable,
    RepresentationNotFound,
    RepresentationUpload,
    ResourceRepresentation,
    ResourceRepresentationStream,
    ResourceUpload,
    UploadProgress,
    UploadProgressProgress,
    UploadProgressStarted,
)

__all__ = ["HttpContentTransport", "form_of", "path_of"]

# How much of an upload's body is handed to the connection at a time: the grain its progress is reported in.
_UPLOAD_PIECE_BYTES: Final = 64 * 1024

_ANCHORED_TEXT: Final[AnchoredTextFieldsFormat] = "application/vnd.xynolog.anchored-text+json"
"""The media type of a packed anchored text: what one is uploaded as, and asked for by."""

_NAMES: Final = TypeAdapter[list[str]](list[str])


def _flag(value: bool | None) -> str | None:
    return None if value is None else "true" if value else "false"


def _made_with(instrument: Sequence[Instrument] | None) -> str | None:
    """What a file was made with, as its field holds it: the JSON text of what was given, an empty list's too."""
    return None if instrument is None else json_text([written(thing) for thing in instrument])


def _texts_of(request: PutRepresentationRequest) -> dict[str, str]:
    """What an upload states of a file beside its resource's display: each as text, by its name in `RepresentationFields`.

    One with nothing to say is left out.
    """
    said = {
        "format": request.format,
        "rel": request.rel,
        "storage_uri": request.storage_uri,
        "language": request.language or None,
        "instrument": _made_with(request.instrument),
    }
    return {name: value for name, value in said.items() if value is not None}


def form_of(request: PutBinaryRequest) -> dict[str, str]:
    """An upload's fields as its form carries them beside its files' bytes: each as text, by its name in `ResourceUpload`.

    A field with nothing to say is left out.
    """
    fields = RepresentationFields.model_fields
    further: list[JsonValue] = [
        {fields[name].alias or name: text for name, text in _texts_of(representation).items()}
        for representation in request.representations or ()
    ]
    said = {
        "name": request.name,
        "format": request.format,
        "storage_uri": request.storage_uri,
        "representation_fields": json_text(further) if further else None,
        "language": request.language or None,
        "entity_types": json_text(_NAMES.dump_python(request.entity_types, mode="json")) if request.entity_types else None,
        "source_annotation_id": request.source_annotation_id,
        "source_resource_id": request.source_resource_id,
        "generation_prompt": request.generation_prompt or None,
        "originated_from": None if request.originated_from is None else json_text(written(request.originated_from)),
        "instrument": _made_with(request.instrument),
        "job_id": request.job_id,
        "attempt": None if request.attempt is None else str(request.attempt),
        "is_draft": _flag(request.is_draft),
        "clone_token": request.clone_token or None,
        "archive_original": _flag(request.archive_original),
    }
    return {name: value for name, value in said.items() if value is not None}


@final
@dataclass(frozen=True, slots=True)
class _File:
    """One file of an upload: the member of its form it is a part of, the file's name and media type there, and its bytes."""

    member: str
    filename: str
    format: str
    source: ByteSource


def _file_of(request: PutRepresentationRequest, member: str) -> _File:
    """A file beside its resource's display: it is named by its place, the last segment of its storage URI."""
    return _File(member, request.storage_uri.rpartition("/")[2], request.format, request.file)


@final
@dataclass(frozen=True, slots=True, kw_only=True)
class _Uploading:
    """What an upload sends, and where."""

    route: GatewayRoute
    path: str
    sends: str
    form: type[ResourceUpload | RepresentationUpload | AnchoredTextUpload | MessageUpload | GivenTextUpload]
    texts: Mapping[str, str]
    """The fields of its form beside its files, each by its name in `form`. One with nothing to say is not here."""
    files: Sequence[_File]
    format: str
    line: Mapping[str, JsonValue]
    """What its line of the bus log says, beside its size."""

    @property
    def named(self) -> str:
        """What its failures call it."""
        return f"{self.route.method} {self.path}"


def _of_a_resource(request: PutBinaryRequest) -> _Uploading:
    return _Uploading(
        route=UPLOAD_RESOURCE,
        path=UPLOAD_RESOURCE.path,
        sends=UPLOAD_RESOURCE_SENDS,
        form=ResourceUpload,
        texts=form_of(request),
        files=[
            _File("file", request.name, request.format, request.file),
            *(_file_of(representation, "representation") for representation in request.representations or ()),
        ],
        format=request.format,
        line={"name": request.name, "format": request.format, "storageUri": request.storage_uri},
    )


def _of_a_representation(resource_id: ResourceId, request: PutRepresentationRequest) -> _Uploading:
    return _Uploading(
        route=UPLOAD_REPRESENTATION,
        path=path_of(UPLOAD_REPRESENTATION, {"id": resource_id}),
        sends=UPLOAD_REPRESENTATION_SENDS,
        form=RepresentationUpload,
        texts=_texts_of(request),
        files=[_file_of(request, "file")],
        format=request.format,
        line={"resourceId": resource_id, "format": request.format, "rel": request.rel, "storageUri": request.storage_uri},
    )


def _of_an_anchored_text(resource_id: ResourceId, request: PutAnchoredTextRequest) -> _Uploading:
    """Its caller names no file: the file is named by what it is of its resource."""
    format_: AnchoredTextFieldsFormat = _ANCHORED_TEXT
    rel: AnchoredTextFieldsRel = "anchored-text"
    said = {
        "format": format_,
        "rel": rel,
        "content_checksum": request.content_checksum,
        "replaces": request.replaces,
        "job_id": request.job_id,
        "attempt": None if request.attempt is None else str(request.attempt),
        "language": request.language or None,
        "instrument": _made_with(request.instrument),
    }
    return _Uploading(
        route=UPLOAD_REPRESENTATION,
        path=path_of(UPLOAD_REPRESENTATION, {"id": resource_id}),
        sends=UPLOAD_REPRESENTATION_SENDS,
        form=AnchoredTextUpload,
        texts={name: value for name, value in said.items() if value is not None},
        files=[_File("file", rel, format_, request.file)],
        format=format_,
        line={"resourceId": resource_id, "format": format_, "rel": rel, "contentChecksum": request.content_checksum},
    )


def _of_a_message(conversation_id: ConversationId, turn_id: TurnId, request: PutMessageRequest) -> _Uploading:
    said = {
        "name": request.name,
        "format": request.format,
        "prior_turn_id": request.prior_turn_id,
        "run_id": request.run_id,
        "instrument": _made_with(request.instrument),
    }
    return _Uploading(
        route=UPLOAD_MESSAGE,
        path=path_of(UPLOAD_MESSAGE, {"conversationId": conversation_id, "turnId": turn_id}),
        sends=UPLOAD_MESSAGE_SENDS,
        form=MessageUpload,
        texts={name: value for name, value in said.items() if value is not None},
        files=[_File("file", request.name, request.format, request.file)],
        format=request.format,
        line={"conversationId": conversation_id, "turnId": turn_id, "name": request.name, "format": request.format},
    )


def _of_a_given_text(request: PutGivenTextRequest) -> _Uploading:
    """Its caller names no file: the file is named by which text it is."""
    format_ = GIVEN_TEXT_FORMATS[request.made_as]
    return _Uploading(
        route=UPLOAD_GIVEN_TEXT,
        path=UPLOAD_GIVEN_TEXT.path,
        sends=UPLOAD_GIVEN_TEXT_SENDS,
        form=GivenTextUpload,
        texts={"made_as": request.made_as},
        files=[_File("file", request.made_as, format_, request.file)],
        format=format_,
        line={"madeAs": request.made_as, "format": format_},
    )


def _quoted(text: str) -> str:
    """`text` as a part's header states it: what would end the value, or the line, written as `%XX`."""
    return text.replace('"', "%22").replace("\r", "%0D").replace("\n", "%0A")


@final
class _Form:
    """An upload's body: each field under its own name, and each file's bytes as a part of its own.

    The fields every upload sends come before the first file, so whatever
    reads the form knows what the bytes are before it meets them; the others
    follow it, before any further file.
    """

    def __init__(self, upload: _Uploading, sources: Sources) -> None:
        self.boundary: Final = f"xynolog-{uuid.uuid4().hex}"
        given = list(zip(upload.files, sources.bytes, strict=True))
        of_files = {file.member for file in upload.files}
        members = sorted(upload.form.model_fields.items(), key=lambda member: (not member[1].is_required(), member[0] in of_files))
        self.files: Final[list[tuple[bytes, ProducedBytes]]] = []
        """Each file's source, in order, with what the body says between the file before it and its bytes."""
        so_far = ""
        for name, field in members:
            disposition = f'--{self.boundary}\r\nContent-Disposition: form-data; name="{_quoted(field.alias or name)}"'
            if name in upload.texts:
                so_far += f"{disposition}\r\n\r\n{upload.texts[name]}\r\n"
            for file, source in given:
                if file.member == name:
                    so_far += f'{disposition}; filename="{_quoted(file.filename)}"\r\nContent-Type: {file.format}\r\n\r\n'
                    self.files.append((so_far.encode(), source))
                    so_far = "\r\n"
        self.end: Final = f"{so_far}--{self.boundary}--\r\n".encode()
        self.size: Final = None if sources.length is None else sum(len(before) for before, _ in self.files) + sources.length + len(self.end)
        """How many bytes the body is, when each of its sources states how many it gives."""


def _pieces(data: bytes) -> list[memoryview]:
    """`data`, a piece at a time."""
    return [memoryview(data)[start : start + _UPLOAD_PIECE_BYTES] for start in range(0, len(data), _UPLOAD_PIECE_BYTES)]


@final
class _Progress:
    """How much of an upload's bytes, those of all its files, has been reported sent, over every sending of it.

    Made, it reports the length its sources state together, or none, before
    any sending. Its first report of bytes is made whatever their number, so
    an upload of none reports that none are sent. A sending that repeats an
    earlier one, as the second attempt of a refused upload does, reports only
    what goes past it: progress never goes back.
    """

    def __init__(self, total: int | None, report: Callable[[UploadProgress], None]) -> None:
        self._total = total
        self._report = report
        self._reported: int | None = None
        report(UploadProgressStarted(phase="started") if total is None else UploadProgressStarted(phase="started", total_bytes=total))

    def sent(self, so_far: int) -> None:
        if self._reported is None or so_far > self._reported:
            self._reported = so_far
            self._report(
                UploadProgressProgress(phase="progress", bytes_uploaded=so_far)
                if self._total is None
                else UploadProgressProgress(phase="progress", bytes_uploaded=so_far, total_bytes=self._total)
            )


@final
class _Sendings:
    """An upload's body, sent as often as it is sent: each sending opens its sources afresh.

    A sending's sources are opened, and the first piece of each read, before
    its request is made: one that fails before it gives a byte, as a held file
    found another size does, sends nothing. Each piece of the bytes is reported
    as it is handed to the connection. The openings of a sending are closed
    when the next sending begins, and the last ones when the upload is over
    (`close`), however it ended. A source that fails is `SourceFailed`,
    whatever it raised: only what the connection raises is the network's. An
    opening that fails to close is reported to `failed`, never raised: what the
    gateway answered, or what ended the sending, is the upload's outcome.
    """

    def __init__(self, named: str, form: _Form, progress: _Progress, failed: Callable[[TransportError], TransportError]) -> None:
        self._named = named
        self._form = form
        self._progress = progress
        self._failed = failed
        self._openings = AsyncExitStack()

    async def body(self) -> AsyncIterator[bytes]:
        """The body, from its start, its sources opened and the first piece of each read."""
        await self.close()
        begun: list[tuple[bytes, bytes | None, AsyncGenerator[bytes]]] = []
        for before, source in self._form.files:
            opened = opening(source)
            self._openings.push_async_callback(self._closed, opened)
            given = read(source, opened)
            begun.append((before, await anext(given, None), given))
        return self._sent(begun)

    async def _sent(self, begun: list[tuple[bytes, bytes | None, AsyncGenerator[bytes]]]) -> AsyncGenerator[bytes]:
        sent = 0
        for before, first, given in begun:
            for piece in _pieces(before):
                yield bytes(piece)
            data = first
            while data is not None:
                for piece in _pieces(data):
                    sent += len(piece)
                    self._progress.sent(sent)
                    yield bytes(piece)
                data = await anext(given, None)
        self._progress.sent(sent)
        for piece in _pieces(self._form.end):
            yield bytes(piece)

    async def _closed(self, opened: ByteStream) -> None:
        try:
            await opened.aclose()
        except Exception as error:
            unclosed = TransportError("error", f"{self._named}: an opening of its source failed to close: {error!r}")
            unclosed.__cause__ = error
            self._failed(unclosed)

    async def close(self) -> None:
        """Close every opening of a source a sending holds."""
        await self._openings.aclose()


def path_of(route: GatewayRoute, ids: Mapping[str, Identifier]) -> str:
    """Where `route` is of what `ids` name, each by its name in the path: one the path names and `ids` do not is a `KeyError`.

    Each id is one segment of the path as it is: the rule an id is held to
    admits nothing a path reads as its own.
    """
    return route.path.format_map(ids)


def _bytes_of(resource_id: ResourceId, checksum: str | None) -> str:
    """Where a resource's bytes are read: its display's, or those of its representation that has `checksum`."""
    path = path_of(GET_RESOURCE_REPRESENTATION, {"id": resource_id})
    return path if checksum is None else f"{path}?{QUERY_CHECKSUM}={encode_uri_component(checksum)}"


def _asked(resource_id: ResourceId, checksum: str | None) -> dict[str, JsonValue]:
    """What a read of a resource's bytes says of itself in the bus log: the `checksum` it names, when it names one."""
    return {"resourceId": resource_id} if checksum is None else {"resourceId": resource_id, "checksum": checksum}


def _content_type(response: httpx.Response) -> str:
    stated: str | None = response.headers.get("content-type")
    return stated or "application/octet-stream"


def _interrupted(path: str, error: httpx.HTTPError) -> TransportError:
    """A read of bytes at `path` that stopped coming."""
    return TransportError.without_response(
        f"{GET_RESOURCE_REPRESENTATION.method} {path} ended before its bytes did: {why_unanswered(error)}"
    )


def _why_absent(refused: Refused) -> AnchoredTextAbsent | None:
    """Why a resource has no anchored text to give, where a refusal says so; nothing where it says something else."""
    if refused.body is None:
        return None
    if refused.failure.status == HTTPStatus.NOT_ACCEPTABLE:
        unacceptable = read_as(RepresentationNotAcceptable, refused.body, RepresentationNotAcceptable.model_validate)
        if not isinstance(unacceptable, Fault):
            return AnchoredTextAbsent(kind="not-yet" if unacceptable.code == "not-yet" else "no-map")
    if refused.failure.status == HTTPStatus.NOT_FOUND:
        missing = read_as(RepresentationNotFound, refused.body, RepresentationNotFound.model_validate)
        if not isinstance(missing, Fault) and missing.code == "representation":
            return AnchoredTextAbsent(kind="no-map")
    return None


@final
class HttpContentTransport(ContentTransport):
    """Content over the gateway an `HttpTransport` speaks to. It is that transport's `content`."""

    def __init__(self, exchange: Exchange) -> None:
        self._exchange = exchange

    @override
    def put_binary(self, request: PutBinaryRequest) -> Upload[CreateResourceResponse]:
        async def put(report: Callable[[UploadProgress], None]) -> CreateResourceResponse:
            return await self._put(CreateResourceResponse, _of_a_resource(request), report)

        return Upload(lambda report: self._exchange.run(put(report)), lambda created: created.resource_id)

    @override
    def put_representation(self, resource_id: ResourceId, request: PutRepresentationRequest) -> Upload[AddRepresentationResponse]:
        async def put(report: Callable[[UploadProgress], None]) -> AddRepresentationResponse:
            return await self._put(AddRepresentationResponse, _of_a_representation(resource_id, request), report)

        return Upload(lambda report: self._exchange.run(put(report)), lambda _: resource_id)

    @override
    def put_anchored_text(self, resource_id: ResourceId, request: PutAnchoredTextRequest) -> Upload[AddRepresentationResponse]:
        async def put(report: Callable[[UploadProgress], None]) -> AddRepresentationResponse:
            return await self._put(AddRepresentationResponse, _of_an_anchored_text(resource_id, request), report)

        return Upload(lambda report: self._exchange.run(put(report)), lambda _: resource_id)

    @override
    def put_message(self, conversation_id: ConversationId, turn_id: TurnId, request: PutMessageRequest) -> Upload[CreateResourceResponse]:
        async def put(report: Callable[[UploadProgress], None]) -> CreateResourceResponse:
            return await self._put(CreateResourceResponse, _of_a_message(conversation_id, turn_id, request), report)

        return Upload(lambda report: self._exchange.run(put(report)), lambda created: created.resource_id)

    @override
    def put_given_text(self, request: PutGivenTextRequest) -> Upload[CreateResourceResponse]:
        async def put(report: Callable[[UploadProgress], None]) -> CreateResourceResponse:
            return await self._put(CreateResourceResponse, _of_a_given_text(request), report)

        return Upload(lambda report: self._exchange.run(put(report)), lambda created: created.resource_id)

    async def _put[M: WireModel](self, answers: type[M], upload: _Uploading, report: Callable[[UploadProgress], None]) -> M:
        for file in upload.files:
            # The rest of its format would head its part as a line of its own.
            if "\r" in file.format or "\n" in file.format:
                raise self._exchange.failed(
                    TransportError("error", f"{upload.named} was not sent: the format {file.format!r} holds a line break")
                )
        try:
            given = await produced([file.source for file in upload.files])
        except SourceFailed as failed:
            # A held file that cannot be opened has no size: the upload begins stating none, and ends with its failure.
            with telemetry.putting(upload.format, None):
                report(UploadProgressStarted(phase="started"))
                raise self._exchange.failed(unsent(upload.named, failed)) from failed.error
        with closing(given):
            return await self._send(answers, upload, given, report)

    async def _send[M: WireModel](
        self, answers: type[M], upload: _Uploading, sources: Sources, report: Callable[[UploadProgress], None]
    ) -> M:
        with telemetry.putting(upload.format, sources.length):
            progress = _Progress(sources.length, report)
            try:
                form = _Form(upload, sources)
            except UnicodeEncodeError as error:
                raise self._exchange.failed(TransportError("error", f"{upload.named} was not sent: its form: {error}")) from error
            sendings = _Sendings(upload.named, form, progress, self._exchange.failed)
            # A body whose length is stated says so; one whose length is not is sent in chunks, as it comes.
            length = {} if form.size is None else {"Content-Length": str(form.size)}
            # Its key is made once: every attempt carries it, so the gateway knows each as the same upload.
            key = {REQUEST_HEADER_IDEMPOTENCY_KEY: str(uuid.uuid4())} if upload.route.keyed else {}
            # Written in the trace its request is sent with.
            bus_log(
                "PUT",
                "content",
                upload.line if sources.length is None else {**upload.line, "sizeBytes": sources.length},
                scope=None,
                correlation_id=None,
                trace=telemetry.active(),
            )
            # No deadline: how long an upload takes is how large its files are.
            try:
                return await self._exchange.answer(
                    answers,
                    upload.route.method,
                    upload.path,
                    headers={
                        "Content-Type": f"{upload.sends}; boundary={form.boundary}",
                        **length,
                        **key,
                    },
                    content=sendings.body,
                    at_length=True,
                    resend="by-the-rule",
                )
            except SourceFailed as failed:
                raise self._exchange.failed(unsent(upload.named, failed)) from failed.error
            finally:
                await sendings.close()

    @override
    async def get_binary(self, resource_id: ResourceId, checksum: str | None = None) -> ResourceRepresentation:
        path = _bytes_of(resource_id, checksum)
        with telemetry.getting(resource_id, stream=False):
            bus_log("GET", "content", _asked(resource_id, checksum), scope=None, correlation_id=None, trace=telemetry.active())
            # The deadline is on the bytes beginning to arrive: how long they take after that is how many there are.
            response = await self._bytes(path)
            return ResourceRepresentation(data=await self._whole(path, response), content_type=_content_type(response))

    async def _bytes(self, path: str) -> httpx.Response:
        # Any media type will do, said so that one the application's client asks for brings no other file.
        return await self._exchange.begin(
            GET_RESOURCE_REPRESENTATION.method, path, headers={"Accept": GET_RESOURCE_REPRESENTATION_ANSWERS}, resend="by-the-rule"
        )

    async def _whole(self, path: str, response: httpx.Response) -> bytes:
        try:
            return await response.aread()
        except httpx.HTTPError as error:
            raise self._exchange.failed(_interrupted(path, error)) from None
        finally:
            await response.aclose()

    @override
    async def get_binary_stream(self, resource_id: ResourceId, checksum: str | None = None) -> ResourceRepresentationStream:
        path = _bytes_of(resource_id, checksum)
        with telemetry.getting(resource_id, stream=True):
            bus_log(
                "GET",
                "content",
                {**_asked(resource_id, checksum), "stream": True},
                scope=None,
                correlation_id=None,
                trace=telemetry.active(),
            )
            response = await self._bytes(path)
        return ResourceRepresentationStream(stream=self._arriving(path, response), content_type=_content_type(response))

    async def _arriving(self, path: str, response: httpx.Response) -> AsyncGenerator[bytes]:
        pieces: AsyncIterator[bytes] = response.aiter_bytes()
        try:
            async for piece in pieces:
                yield piece
        except httpx.HTTPError as error:
            raise self._exchange.failed(_interrupted(path, error)) from None
        finally:
            # A read left early is ended here, by the one who left it.
            if isinstance(pieces, AsyncGenerator):
                await pieces.aclose()
            await response.aclose()

    @override
    async def get_anchored_text(self, resource_id: ResourceId) -> AnchoredTextAnswer:
        # Which of the resource's files the text is, the knowledge base says.
        path = path_of(GET_RESOURCE_REPRESENTATION, {"id": resource_id})
        with telemetry.getting(resource_id, stream=False):
            bus_log(
                "GET",
                "content",
                {"resourceId": resource_id, "accept": _ANCHORED_TEXT},
                scope=None,
                correlation_id=None,
                trace=telemetry.active(),
            )
            answered = await self._exchange.begun(
                GET_RESOURCE_REPRESENTATION.method, path, headers={"Accept": _ANCHORED_TEXT}, resend="by-the-rule"
            )
            if isinstance(answered, Refused):
                absent = _why_absent(answered)
                if absent is None:
                    raise self._exchange.failed(answered.failure)
                return absent
            packed = await self._whole(path, answered)
            try:
                return unpack_anchored_text(packed)
            except TransportError as broken:
                raise self._exchange.failed(broken) from None

    @override
    async def get_resource_graph(self, resource_id: ResourceId) -> GetResourceResponse:
        with telemetry.getting_graph(resource_id):
            bus_log("GET", "content", {"resourceId": resource_id, "graph": True}, scope=None, correlation_id=None, trace=telemetry.active())
            return await self._exchange.answer(
                GetResourceResponse,
                GET_RESOURCE_REPRESENTATION_AS_LD_JSON.method,
                path_of(GET_RESOURCE_REPRESENTATION_AS_LD_JSON, {"id": resource_id}),
                headers={"Accept": GET_RESOURCE_REPRESENTATION_AS_LD_JSON_ANSWERS},
                resend="by-the-rule",
            )

    @override
    async def get_annotations(self, resource_id: ResourceId) -> GetAnnotationsResponse:
        with telemetry.getting_annotations(resource_id):
            bus_log(
                "GET",
                "content",
                {"resourceId": resource_id, "annotations": True},
                scope=None,
                correlation_id=None,
                trace=telemetry.active(),
            )
            return await self._exchange.answer(
                GetAnnotationsResponse,
                GET_RESOURCE_ANNOTATIONS.method,
                path_of(GET_RESOURCE_ANNOTATIONS, {"id": resource_id}),
                resend="by-the-rule",
            )

    @override
    async def get_conversation(self, conversation_id: ConversationId) -> Conversation:
        bus_log("GET", "content", {"conversationId": conversation_id}, scope=None, correlation_id=None, trace=telemetry.active())
        return await self._exchange.answer(
            Conversation,
            GET_CONVERSATION.method,
            path_of(GET_CONVERSATION, {"conversationId": conversation_id}),
            resend="by-the-rule",
        )

    @override
    async def get_conversation_run(self, conversation_id: ConversationId, run_id: RunId) -> ConversationRunDetail:
        bus_log(
            "GET",
            "content",
            {"conversationId": conversation_id, "runId": run_id},
            scope=None,
            correlation_id=None,
            trace=telemetry.active(),
        )
        return await self._exchange.answer(
            ConversationRunDetail,
            GET_CONVERSATION_RUN.method,
            path_of(GET_CONVERSATION_RUN, {"conversationId": conversation_id, "runId": run_id}),
            resend="by-the-rule",
        )
