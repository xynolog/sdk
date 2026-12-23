"""Bytes over the gateway's HTTP transport, as a `xynolog.transport.ContentTransport`.

An upload (`POST /resources`), a resource's bytes whole or as a stream
(`GET /resources/{id}`), its description as linked data
(`GET /resources/{id}/jsonld`), its annotations
(`GET /resources/{id}/annotations`), and its anchored text
(`GET /resources/{id}/anchored-text`). Bytes never ride the bus.

It makes its requests as the bus transport makes its own, so one here is
refused, tried again and reported as any other; and each is made in a span of
the telemetry table (`content.put`, `content.get`, `content.get_graph`,
`content.get_annotations`, `content.get_anchored_text`).
"""

import asyncio
import os
import uuid
from collections.abc import AsyncGenerator, AsyncIterator, Callable
from typing import Final, final, override

import httpx
from pydantic import TypeAdapter

from xynolog import telemetry
from xynolog._bus_log import bus_log
from xynolog._produced import SourceFailed, opening, produced, read, unsent
from xynolog.errors import TransportError
from xynolog.http._withheld import why_unanswered
from xynolog.http.exchange import Exchange
from xynolog.http.gateway_http import (
    GET_RESOURCE_ANCHORED_TEXT,
    GET_RESOURCE_ANNOTATIONS,
    GET_RESOURCE_JSON_LD,
    GET_RESOURCE_REPRESENTATION,
    REQUEST_HEADER_IDEMPOTENCY_KEY,
    UPLOAD_RESOURCE,
    UPLOAD_RESOURCE_SENDS,
    GatewayRoute,
)
from xynolog.identifiers import ResourceId
from xynolog.model import json_text, written
from xynolog.transport import ContentTransport, Upload
from xynolog.types import (
    Agent,
    AnchoredTextAnswer,
    ByteStream,
    CreateResourceResponse,
    GetAnnotationsResponse,
    GetResourceResponse,
    OneOrMoreAgents,
    ProducedBytes,
    PutBinaryRequest,
    ResourceRepresentation,
    ResourceRepresentationStream,
    ResourceUpload,
    UploadProgress,
    UploadProgressProgress,
    UploadProgressStarted,
)

__all__ = ["HttpContentTransport", "form_of"]

# How much of an upload's body is handed to the connection at a time: the grain its progress is reported in.
_UPLOAD_PIECE_BYTES: Final = 64 * 1024

_UPLOADING: Final = f"{UPLOAD_RESOURCE.method} {UPLOAD_RESOURCE.path}"


_AGENT: Final = TypeAdapter[Agent](Agent)
_AGENTS: Final = TypeAdapter[list[Agent]](list[Agent])
_NAMES: Final = TypeAdapter[list[str]](list[str])
_ANCHORED_TEXT: Final = TypeAdapter[AnchoredTextAnswer](AnchoredTextAnswer)


def _flag(value: bool | None) -> str | None:
    return None if value is None else "true" if value else "false"


def _generated_by(generator: OneOrMoreAgents | None) -> str | None:
    if generator is None:
        return None
    if isinstance(generator, list):
        return json_text(_AGENTS.dump_python(generator, mode="json", by_alias=True, exclude_unset=True))
    return json_text(_AGENT.dump_python(generator, mode="json", by_alias=True, exclude_unset=True))


def form_of(request: PutBinaryRequest) -> dict[str, str]:
    """An upload's fields as its form carries them beside its bytes: each as text, by its name in `ResourceUpload`.

    A field with nothing to say is left out.
    """
    said = {
        "name": request.name,
        "format": request.format,
        "storage_uri": request.storage_uri,
        "language": request.language or None,
        "entity_types": json_text(_NAMES.dump_python(request.entity_types, mode="json")) if request.entity_types else None,
        "source_annotation_id": request.source_annotation_id,
        "source_resource_id": request.source_resource_id,
        "generation_prompt": request.generation_prompt or None,
        "originated_from": None if request.originated_from is None else json_text(written(request.originated_from)),
        "generator": _generated_by(request.generator),
        "job_id": request.job_id,
        "is_draft": _flag(request.is_draft),
        "clone_token": request.clone_token or None,
        "archive_original": _flag(request.archive_original),
    }
    return {name: value for name, value in said.items() if value is not None}


def _quoted(text: str) -> str:
    """`text` as a part's header states it: what would end the value, or the line, written as `%XX`."""
    return text.replace('"', "%22").replace("\r", "%0D").replace("\n", "%0A")


@final
class _Form:
    """An upload's body, as `UPLOAD_RESOURCE` sends it: each field under its own name, the bytes as the part that holds them.

    The fields every upload sends come before the bytes, so whatever reads the
    form knows what the bytes are before it meets them; the others follow.
    """

    def __init__(self, request: PutBinaryRequest, source: ProducedBytes) -> None:
        self.boundary: Final = f"xynolog-{uuid.uuid4().hex}"
        texts = form_of(request)
        before: list[str] = []
        after: list[str] = []
        named: str | None = None
        for name, field in ResourceUpload.model_fields.items():
            member = _quoted(field.alias or name)
            if isinstance(getattr(request, name), ProducedBytes | os.PathLike):
                named = f'name="{member}"; filename="{_quoted(request.name)}"'
                continue
            value = texts.get(name)
            if value is None:
                continue
            part = f'--{self.boundary}\r\nContent-Disposition: form-data; name="{member}"\r\n\r\n{value}\r\n'
            (before if field.is_required() else after).append(part)
        if named is None:
            raise TypeError("the upload form has no member that holds its bytes")
        before.append(f"--{self.boundary}\r\nContent-Disposition: form-data; {named}\r\nContent-Type: {request.format}\r\n\r\n")
        self.source: Final = source
        self.before: Final = "".join(before).encode()
        self.after: Final = ("\r\n" + "".join(after) + f"--{self.boundary}--\r\n").encode()
        self.size: Final = None if self.source.length is None else len(self.before) + self.source.length + len(self.after)
        """How many bytes the body is, when its source states how many it gives."""


def _pieces(data: bytes) -> list[memoryview]:
    """`data`, a piece at a time."""
    return [memoryview(data)[start : start + _UPLOAD_PIECE_BYTES] for start in range(0, len(data), _UPLOAD_PIECE_BYTES)]


@final
class _Progress:
    """How much of an upload's bytes has been reported sent, over every sending of it.

    Made, it reports the length its source states, or none, before any
    sending. Its first report of bytes is made whatever their number, so a
    source of none reports that none are sent. A sending that repeats an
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
    """An upload's body, sent as often as it is sent: each sending opens its source afresh.

    A sending's source is opened, and its first piece read, before its request
    is made: one that fails before it gives a byte, as a held file found
    another size does, sends nothing. Each piece of the bytes is reported as
    it is handed to the connection. An opening a sending left unread is closed
    when the next sending begins, and the last when the upload is over
    (`close`), however it ended. A source that fails is `SourceFailed`,
    whatever it raised: only what the connection raises is the network's. An
    opening that fails to close is reported to `failed`, never raised: what the
    gateway answered, or what ended the sending, is the upload's outcome.
    """

    def __init__(self, form: _Form, progress: _Progress, failed: Callable[[TransportError], TransportError]) -> None:
        self._form = form
        self._progress = progress
        self._failed = failed
        self._opened: ByteStream | None = None

    async def body(self) -> AsyncIterator[bytes]:
        """The body, from its start, its source opened and its first piece read."""
        await self.close()
        source = self._form.source
        opened = self._opened = opening(source)
        given = read(source, opened)
        first = await anext(given, None)
        return self._sent(first, given)

    async def _sent(self, first: bytes | None, given: AsyncGenerator[bytes]) -> AsyncGenerator[bytes]:
        for piece in _pieces(self._form.before):
            yield bytes(piece)
        sent = 0
        if first is not None:
            for piece in _pieces(first):
                sent += len(piece)
                self._progress.sent(sent)
                yield bytes(piece)
            async for data in given:
                for piece in _pieces(data):
                    sent += len(piece)
                    self._progress.sent(sent)
                    yield bytes(piece)
        self._progress.sent(sent)
        for piece in _pieces(self._form.after):
            yield bytes(piece)

    async def close(self) -> None:
        """Close the opening of the source a sending holds, when one does."""
        opened, self._opened = self._opened, None
        if opened is None:
            return
        try:
            await opened.aclose()
        except Exception as error:
            unclosed = TransportError("error", f"{_UPLOADING}: an opening of its source failed to close: {error!r}")
            unclosed.__cause__ = error
            self._failed(unclosed)


def _path_of(route: GatewayRoute, resource_id: ResourceId) -> str:
    """Where `route` reads a resource.

    Its id is one segment of the path as it is: the rule an id is held to
    admits nothing a path reads as its own.
    """
    return route.path.replace("{id}", str(resource_id), 1)


def _content_type(response: httpx.Response) -> str:
    stated: str | None = response.headers.get("content-type")
    return stated or "application/octet-stream"


def _interrupted(resource_id: ResourceId, error: httpx.HTTPError) -> TransportError:
    """A read whose bytes stopped coming."""
    read = f"{GET_RESOURCE_REPRESENTATION.method} {_path_of(GET_RESOURCE_REPRESENTATION, resource_id)}"
    return TransportError.without_response(f"{read} ended before its bytes did: {why_unanswered(error)}")


@final
class HttpContentTransport(ContentTransport):
    """Content over the gateway an `HttpTransport` speaks to. It is that transport's `content`."""

    def __init__(self, exchange: Exchange) -> None:
        self._exchange = exchange

    @override
    def put_binary(self, request: PutBinaryRequest) -> Upload:
        def start(report: Callable[[UploadProgress], None]) -> asyncio.Task[CreateResourceResponse]:
            return self._exchange.run(self._put(request, report))

        return Upload(start)

    async def _put(self, request: PutBinaryRequest, report: Callable[[UploadProgress], None]) -> CreateResourceResponse:
        try:
            given = await produced(request.file)
        except SourceFailed as failed:
            # A held file that cannot be opened has no size: the upload begins stating none, and ends with its failure.
            with telemetry.putting(request.format, None):
                report(UploadProgressStarted(phase="started"))
                raise self._exchange.failed(unsent(_UPLOADING, failed)) from failed.error
        try:
            return await self._send(request, given.bytes, report)
        finally:
            given.close()

    async def _send(
        self, request: PutBinaryRequest, source: ProducedBytes, report: Callable[[UploadProgress], None]
    ) -> CreateResourceResponse:
        form = _Form(request, source)
        sendings = _Sendings(form, _Progress(source.length, report), self._exchange.failed)
        stated = {"name": request.name, "format": request.format, "storageUri": request.storage_uri}
        # A body whose length is stated says so; one whose length is not is sent in chunks, as it comes.
        length = {} if form.size is None else {"Content-Length": str(form.size)}
        with telemetry.putting(request.format, source.length):
            # Written in the trace its request is sent with.
            bus_log(
                "PUT",
                "content",
                stated if source.length is None else {**stated, "sizeBytes": source.length},
                scope=None,
                correlation_id=None,
                trace=telemetry.active(),
            )
            # No deadline: how long an upload takes is how large the resource is.
            # Its key is made once: every attempt carries it, so the gateway knows each as the same upload,
            # and one that got no answer, or a status that promises recovery, is sent again as a read is.
            try:
                return await self._exchange.answer(
                    CreateResourceResponse,
                    UPLOAD_RESOURCE.method,
                    UPLOAD_RESOURCE.path,
                    headers={
                        "Content-Type": f"{UPLOAD_RESOURCE_SENDS}; boundary={form.boundary}",
                        **length,
                        REQUEST_HEADER_IDEMPOTENCY_KEY: str(uuid.uuid4()),
                    },
                    content=sendings.body,
                    at_length=True,
                    resend="by-the-rule",
                )
            except SourceFailed as failed:
                raise self._exchange.failed(unsent(_UPLOADING, failed)) from failed.error
            finally:
                await sendings.close()

    @override
    async def get_binary(self, resource_id: ResourceId) -> ResourceRepresentation:
        with telemetry.getting(resource_id, stream=False):
            bus_log("GET", "content", {"resourceId": resource_id}, scope=None, correlation_id=None, trace=telemetry.active())
            # The deadline is on the bytes beginning to arrive: how long they take after that is how many there are.
            response = await self._exchange.begin(
                GET_RESOURCE_REPRESENTATION.method, _path_of(GET_RESOURCE_REPRESENTATION, resource_id), resend="by-the-rule"
            )
            try:
                data = await response.aread()
            except httpx.HTTPError as error:
                raise self._exchange.failed(_interrupted(resource_id, error)) from None
            finally:
                await response.aclose()
            return ResourceRepresentation(data=data, content_type=_content_type(response))

    @override
    async def get_binary_stream(self, resource_id: ResourceId) -> ResourceRepresentationStream:
        with telemetry.getting(resource_id, stream=True):
            bus_log(
                "GET", "content", {"resourceId": resource_id, "stream": True}, scope=None, correlation_id=None, trace=telemetry.active()
            )
            response = await self._exchange.begin(
                GET_RESOURCE_REPRESENTATION.method, _path_of(GET_RESOURCE_REPRESENTATION, resource_id), resend="by-the-rule"
            )
        return ResourceRepresentationStream(stream=self._arriving(resource_id, response), content_type=_content_type(response))

    async def _arriving(self, resource_id: ResourceId, response: httpx.Response) -> AsyncGenerator[bytes]:
        pieces: AsyncIterator[bytes] = response.aiter_bytes()
        try:
            async for piece in pieces:
                yield piece
        except httpx.HTTPError as error:
            raise self._exchange.failed(_interrupted(resource_id, error)) from None
        finally:
            # A read left early is ended here, by the one who left it.
            if isinstance(pieces, AsyncGenerator):
                await pieces.aclose()
            await response.aclose()

    @override
    async def get_resource_graph(self, resource_id: ResourceId) -> GetResourceResponse:
        with telemetry.getting_graph(resource_id):
            bus_log("GET", "content", {"resourceId": resource_id, "graph": True}, scope=None, correlation_id=None, trace=telemetry.active())
            return await self._exchange.answer(
                GetResourceResponse, GET_RESOURCE_JSON_LD.method, _path_of(GET_RESOURCE_JSON_LD, resource_id), resend="by-the-rule"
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
                _path_of(GET_RESOURCE_ANNOTATIONS, resource_id),
                resend="by-the-rule",
            )

    @override
    async def get_anchored_text(self, resource_id: ResourceId) -> AnchoredTextAnswer:
        with telemetry.getting_anchored_text(resource_id):
            bus_log(
                "GET",
                "content",
                {"resourceId": resource_id, "anchoredText": True},
                scope=None,
                correlation_id=None,
                trace=telemetry.active(),
            )
            return await self._exchange.answer_one_of(
                _ANCHORED_TEXT,
                AnchoredTextAnswer,
                GET_RESOURCE_ANCHORED_TEXT.method,
                _path_of(GET_RESOURCE_ANCHORED_TEXT, resource_id),
            )
