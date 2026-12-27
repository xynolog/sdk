"""The wire driver: this SDK's transport, as `protocol/conformance/sdk/wire` drives it.

It reaches the transport only as an application does, through what `xynolog`
exports, so what the suite observes is what a caller of the SDK gets.

Started with `OTEL_EXPORTER_OTLP_ENDPOINT` in its environment, it exports the
SDK's telemetry there over OTLP/HTTP, and has exported all of it by the time
it exits. The exporter is this program's: the SDK takes OpenTelemetry's API
and installs nothing.
"""

import asyncio
import base64
import binascii
import sys
import tempfile
from collections.abc import Callable
from contextlib import AsyncExitStack, ExitStack, aclosing
from dataclasses import replace
from pathlib import Path
from typing import Final, final

from protocol import (
    DRIVER_TRACER,
    TRANSPORT_ROWS,
    Arguments,
    Misuse,
    Operation,
    continued,
    count,
    exporting,
    failure,
    flag,
    identifier,
    instrument_of,
    object_of,
    optional_text,
    say,
    serve,
    text,
    texts,
    timing_of,
    transport_timing,
)
from pydantic import JsonValue, TypeAdapter, ValidationError

from xynolog.bus import request
from xynolog.errors import TransportError
from xynolog.events import Events
from xynolog.http import HttpTransport, TokenRefresher
from xynolog.identifiers import AnnotationId, ConversationId, JobId, ResourceId, RunId, TurnId
from xynolog.model import WireModel, stated
from xynolog.operations import OPERATIONS
from xynolog.transport import ConnectionState, Frame, ResourceHold, byte_source_of
from xynolog.types import (
    ByteSource,
    ConformanceDriverLineErrorStream,
    ConformanceDriverLineFrame,
    ConformanceDriverLineFrameFrame,
    ConformanceDriverLineProgress,
    ConformanceDriverLineProgressProgress,
    ConformanceDriverLineState,
    FrameRefusal,
    GivenTextKind,
    JobAttempt,
    ProducedBytes,
    PutAnchoredTextRequest,
    PutBinaryRequest,
    PutGivenTextRequest,
    PutMessageRequest,
    PutRepresentationRequest,
    RepresentationFields,
    ResourceOrigin,
    UploadProgressProgress,
)
from xynolog.watched import Variable

_GIVEN_TEXT_KIND: Final = TypeAdapter[GivenTextKind](GivenTextKind)


def _unsized(data: bytes) -> ProducedBytes:
    """`data` as a source that states no length, opened afresh each time the SDK asks."""
    return replace(byte_source_of(data), length=None)


def _bytes(args: Arguments) -> bytes:
    """The argument `bytes`, which is base64."""
    try:
        return base64.b64decode(text(args, "bytes"), validate=True)
    except binascii.Error as error:
        raise Misuse(f"bytes is not base64: {error}") from error


def _origin(args: Arguments, name: str) -> ResourceOrigin:
    try:
        return ResourceOrigin.model_validate(object_of(args, name), strict=True)
    except ValidationError as error:
        raise Misuse(f"{name}: {error}") from error


def _representation(stated: Arguments) -> PutRepresentationRequest:
    """A file beside a resource's display: its bytes a source that states its length, and what the upload states of it."""
    try:
        # A case states an instrument as its list, which the form's field holds the JSON text of.
        fields = RepresentationFields.model_validate({name: value for name, value in stated.items() if name != "instrument"}, strict=True)
    except ValidationError as error:
        raise Misuse(f"a representation: {error}") from error
    return PutRepresentationRequest(
        file=byte_source_of(_bytes(stated)),
        format=fields.format,
        rel=fields.rel,
        storage_uri=fields.storage_uri,
        language=fields.language,
        instrument=instrument_of(stated),
    )


def _representations(args: Arguments) -> list[PutRepresentationRequest]:
    """The argument `representations`, which is a list of an upload's further files."""
    stated = args["representations"]
    if not isinstance(stated, list):
        raise Misuse("representations must be a list of objects")
    found: list[PutRepresentationRequest] = []
    for each in stated:
        if not isinstance(each, dict):
            raise Misuse("representations must be a list of objects")
        found.append(_representation(each))
    return found


def _upload_of(args: Arguments, source: Callable[[bytes], ByteSource]) -> PutBinaryRequest:
    """The upload `put`, `upload`, `upload-unsized` and `upload-held` are asked for, its display's bytes given as `source` makes them."""
    return PutBinaryRequest(
        name=text(args, "name"),
        file=source(_bytes(args)),
        format=text(args, "format"),
        storage_uri=text(args, "storageUri"),
        entity_types=texts(args, "entityTypes") if "entityTypes" in args else None,
        language=optional_text(args, "language"),
        representations=_representations(args) if "representations" in args else None,
        source_resource_id=None if args.get("sourceResourceId") is None else identifier(args, "sourceResourceId", ResourceId),
        source_annotation_id=None if args.get("sourceAnnotationId") is None else identifier(args, "sourceAnnotationId", AnnotationId),
        generation_prompt=optional_text(args, "generationPrompt"),
        originated_from=_origin(args, "originatedFrom") if "originatedFrom" in args else None,
        instrument=instrument_of(args),
        job_id=None if args.get("jobId") is None else identifier(args, "jobId", JobId),
        attempt=JobAttempt(count(args, "attempt")) if "attempt" in args else None,
        is_draft=args.get("isDraft") is True if "isDraft" in args else None,
    )


def _given_text_kind(args: Arguments, name: str) -> GivenTextKind:
    try:
        return _GIVEN_TEXT_KIND.validate_python(text(args, name))
    except ValidationError as error:
        raise Misuse(f"{name}: {error}") from error


def _answered(answer: WireModel) -> JsonValue:
    """What the gateway answered, as the wire carried it."""
    return answer.model_dump(mode="json", exclude_unset=True)


@final
class Wire:
    """One transport, and what the suite asked it to report."""

    def __init__(self, held: AsyncExitStack, reporters: asyncio.TaskGroup) -> None:
        self._held = held
        self._reporters = reporters
        self._token: Variable[str | None] = Variable(None)
        self._transport: HttpTransport | None = None
        self._holds: dict[ResourceId, list[ResourceHold]] = {}
        self._reported: ConnectionState | None = None
        self._files: Path | None = None
        """The directory the files of `upload-held` are written to, made when the first is."""
        self._written: set[str] = set()

    def _opened(self) -> HttpTransport:
        if self._transport is None:
            raise Misuse("no transport is open")
        return self._transport

    def _report(self, state: ConnectionState) -> None:
        if state != self._reported:
            self._reported = state
            say(ConformanceDriverLineState(state=state))

    async def _states(self, transport: HttpTransport) -> None:
        async for state in transport.state:
            self._report(state)

    async def _failures(self, failures: Events[TransportError]) -> None:
        async for error in failures:
            say(ConformanceDriverLineErrorStream(error=failure(error)))

    def _renewing(self, renewals: list[str]) -> TokenRefresher:
        """A refresher that gives `renewals`, one each time it is asked and nothing once they run out.

        What it gives it makes the client's token, as a session does.
        """
        remaining = iter(renewals)

        async def renew(_: str | None) -> str | None:
            renewed = next(remaining, None)
            if renewed is not None:
                self._token.set(renewed)
            return renewed

        return renew

    async def _frames(self, channel: str, frames: Events[Frame | FrameRefusal]) -> None:
        async for frame in frames:
            if isinstance(frame, FrameRefusal):
                # The suite has no line for a refusal: a stream that carries what BusFrame does not allow ends the driver.
                raise RuntimeError(f"the transport refused a frame on {channel}: {frame.reason}, at its `{frame.member}`")
            delivered = ConformanceDriverLineFrameFrame(
                channel=channel,
                payload=dict(frame.payload),
                correlation_id=frame.correlation_id,
                scope=frame.scope,
                trace=frame.trace,
            )
            say(ConformanceDriverLineFrame(frame=stated(delivered)))

    async def open(self, _: int, args: Arguments) -> JsonValue:
        if self._transport is not None:
            raise Misuse("a transport is already open")
        timed = timing_of(args, TRANSPORT_ROWS)
        timing = transport_timing(timed)
        self._token.set(text(args, "token"))
        refresher = self._renewing(texts(args, "renewals")) if "renewals" in args else None
        transport = HttpTransport(
            text(args, "baseUrl"), token=self._token, refresher=refresher, channels=texts(args, "channels"), timing=timing
        )
        self._transport = await self._held.enter_async_context(transport)
        self._reporters.create_task(self._states(transport))
        self._reporters.create_task(self._failures(transport.failures()))
        return None

    async def close(self, _: int, __: Arguments) -> JsonValue:
        await self._opened().close()
        return None

    async def set_token(self, _: int, args: Arguments) -> JsonValue:
        self._opened()
        self._token.set(text(args, "token"))
        return None

    async def listen(self, _: int, args: Arguments) -> JsonValue:
        channel = text(args, "channel")
        self._reporters.create_task(self._frames(channel, self._opened().frames(channel)))
        return None

    async def subscribe_resource(self, _: int, args: Arguments) -> JsonValue:
        resource = identifier(args, "resource", ResourceId)
        self._holds.setdefault(resource, []).append(self._opened().subscribe_to_resource(resource))
        return None

    async def release_resource(self, _: int, args: Arguments) -> JsonValue:
        resource = identifier(args, "resource", ResourceId)
        holds = self._holds.get(resource)
        if not holds:
            raise Misuse(f"nothing holds {resource}")
        holds.pop().release()
        return None

    async def emit(self, _: int, args: Arguments) -> JsonValue:
        """Given `continuing`, the emit is made in a span `caller` of that trace, and given `child` too, in caller's child `callee`."""
        child = flag(args, "child")
        if child and "continuing" not in args:
            raise Misuse("child is a child of the span continuing opens")
        with ExitStack() as made_in:
            if "continuing" in args:
                made_in.enter_context(continued(args, "caller"))
            if child:
                made_in.enter_context(DRIVER_TRACER.start_as_current_span("callee"))
            subscribers = await self._opened().emit(
                text(args, "channel"),
                object_of(args, "payload"),
                scope=None if args.get("scope") is None else identifier(args, "scope", ResourceId),
                correlation_id=optional_text(args, "correlationId"),
            )
        return {} if subscribers is None else {"subscribers": subscribers}

    async def request(self, _: int, args: Arguments) -> JsonValue:
        name = text(args, "operation")
        operation = OPERATIONS.get(name)
        if operation is None:
            raise Misuse(f"{name} is not an operation of the registry")
        result = await request(self._opened(), operation, object_of(args, "payload"), timeout_ms=count(args, "timeoutMs"))
        return {"response": result["response"]} if "response" in result else {}

    async def put(self, _: int, args: Arguments) -> JsonValue:
        created = await self._opened().content.put_binary(_upload_of(args, byte_source_of))
        return {"resourceId": created.resource_id}

    async def upload(self, asked: int, args: Arguments) -> JsonValue:
        return await self._uploaded(asked, _upload_of(args, byte_source_of))

    async def upload_unsized(self, asked: int, args: Arguments) -> JsonValue:
        return await self._uploaded(asked, _upload_of(args, _unsized))

    async def upload_held(self, asked: int, args: Arguments) -> JsonValue:
        name = text(args, "file")
        if not name or Path(name).name != name or name in {".", ".."}:
            raise Misuse(f"file is not a name: {name!r}")
        if self._files is None:
            self._files = Path(self._held.enter_context(tempfile.TemporaryDirectory()))
        held = self._files / name
        request = _upload_of(args, lambda _: held)
        await asyncio.to_thread(held.write_bytes, _bytes(args))
        self._written.add(name)
        return await self._uploaded(asked, request)

    async def resize_held(self, _: int, args: Arguments) -> JsonValue:
        name = text(args, "file")
        if self._files is None or name not in self._written:
            raise Misuse(f"no upload-held wrote a file {name!r}")
        await asyncio.to_thread((self._files / name).write_bytes, _bytes(args))
        return None

    async def _uploaded(self, asked: int, request: PutBinaryRequest) -> JsonValue:
        upload = self._opened().content.put_binary(request)
        async for progress in upload:
            # The driver protocol reports the bytes sent: the upload's start and its end are its answer's.
            if isinstance(progress, UploadProgressProgress):
                sent = (
                    ConformanceDriverLineProgressProgress(upload=asked, bytes_uploaded=progress.bytes_uploaded)
                    if progress.total_bytes is None
                    else ConformanceDriverLineProgressProgress(
                        upload=asked, bytes_uploaded=progress.bytes_uploaded, total_bytes=progress.total_bytes
                    )
                )
                say(ConformanceDriverLineProgress(progress=sent))
        created = await upload
        return {"resourceId": created.resource_id}

    async def put_representation(self, _: int, args: Arguments) -> JsonValue:
        return _answered(await self._opened().content.put_representation(identifier(args, "resource", ResourceId), _representation(args)))

    async def put_anchored_text(self, _: int, args: Arguments) -> JsonValue:
        anchored = PutAnchoredTextRequest(
            file=byte_source_of(_bytes(args)),
            content_checksum=text(args, "contentChecksum"),
            replaces=optional_text(args, "replaces"),
            job_id=None if args.get("jobId") is None else identifier(args, "jobId", JobId),
            attempt=JobAttempt(count(args, "attempt")) if "attempt" in args else None,
            language=optional_text(args, "language"),
            instrument=instrument_of(args),
        )
        return _answered(await self._opened().content.put_anchored_text(identifier(args, "resource", ResourceId), anchored))

    async def put_message(self, _: int, args: Arguments) -> JsonValue:
        message = PutMessageRequest(
            name=text(args, "name"),
            file=byte_source_of(_bytes(args)),
            format=text(args, "format"),
            prior_turn_id=None if args.get("priorTurnId") is None else identifier(args, "priorTurnId", TurnId),
            run_id=None if args.get("runId") is None else identifier(args, "runId", RunId),
            instrument=instrument_of(args),
        )
        conversation, turn = identifier(args, "conversation", ConversationId), identifier(args, "turn", TurnId)
        created = await self._opened().content.put_message(conversation, turn, message)
        return {"resourceId": created.resource_id}

    async def put_given_text(self, _: int, args: Arguments) -> JsonValue:
        given = PutGivenTextRequest(made_as=_given_text_kind(args, "madeAs"), file=byte_source_of(_bytes(args)))
        created = await self._opened().content.put_given_text(given)
        return {"resourceId": created.resource_id}

    async def get(self, _: int, args: Arguments) -> JsonValue:
        content = await self._opened().content.get_binary(identifier(args, "resource", ResourceId), optional_text(args, "checksum"))
        return {"contentType": content.content_type, "bytes": base64.b64encode(content.data).decode()}

    async def get_stream(self, _: int, args: Arguments) -> JsonValue:
        streamed = await self._opened().content.get_binary_stream(identifier(args, "resource", ResourceId), optional_text(args, "checksum"))
        async with aclosing(streamed.stream) as pieces:
            data = b"".join([piece async for piece in pieces])
        return {"contentType": streamed.content_type, "bytes": base64.b64encode(data).decode()}

    async def graph(self, _: int, args: Arguments) -> JsonValue:
        return _answered(await self._opened().content.get_resource_graph(identifier(args, "resource", ResourceId)))

    async def annotations(self, _: int, args: Arguments) -> JsonValue:
        return _answered(await self._opened().content.get_annotations(identifier(args, "resource", ResourceId)))

    async def conversation(self, _: int, args: Arguments) -> JsonValue:
        return _answered(await self._opened().content.get_conversation(identifier(args, "conversation", ConversationId)))

    async def conversation_run(self, _: int, args: Arguments) -> JsonValue:
        conversation, run = identifier(args, "conversation", ConversationId), identifier(args, "run", RunId)
        return _answered(await self._opened().content.get_conversation_run(conversation, run))

    async def health(self, _: int, __: Arguments) -> JsonValue:
        return _answered(await self._opened().health_check())

    async def status(self, _: int, __: Arguments) -> JsonValue:
        return _answered(await self._opened().get_status())

    async def current_user(self, _: int, __: Arguments) -> JsonValue:
        return _answered(await self._opened().get_current_user())

    async def media_url(self, _: int, args: Arguments) -> JsonValue:
        return _answered(await self._opened().get_media_url(identifier(args, "resource", ResourceId), text(args, "checksum")))

    async def protected_resource_metadata(self, _: int, __: Arguments) -> JsonValue:
        return _answered(await self._opened().get_protected_resource_metadata())

    async def sync(self, _: int, __: Arguments) -> JsonValue:
        # Answers after everything the transport reported before it: the
        # suite's way to know it has read the state the connection is in.
        if self._transport is not None:
            self._report(self._transport.state.value)
        return None

    async def dispose(self) -> None:
        if self._transport is not None:
            await self._transport.close()

    def operations(self) -> dict[str, Operation]:
        return {
            "open": Operation(self.open, in_turn=True),
            "close": Operation(self.close, in_turn=True),
            "set-token": Operation(self.set_token, in_turn=True),
            "listen": Operation(self.listen, in_turn=True),
            "subscribe-resource": Operation(self.subscribe_resource, in_turn=True),
            "release-resource": Operation(self.release_resource, in_turn=True),
            "emit": Operation(self.emit),
            "request": Operation(self.request, abandonable=True),
            "put": Operation(self.put),
            "upload": Operation(self.upload, abandonable=True),
            "upload-unsized": Operation(self.upload_unsized, abandonable=True),
            "upload-held": Operation(self.upload_held, abandonable=True),
            "resize-held": Operation(self.resize_held, in_turn=True),
            "put-representation": Operation(self.put_representation),
            "put-anchored-text": Operation(self.put_anchored_text),
            "put-message": Operation(self.put_message),
            "put-given-text": Operation(self.put_given_text),
            "get": Operation(self.get),
            "get-stream": Operation(self.get_stream),
            "graph": Operation(self.graph),
            "annotations": Operation(self.annotations),
            "conversation": Operation(self.conversation),
            "conversation-run": Operation(self.conversation_run),
            "health": Operation(self.health),
            "status": Operation(self.status),
            "current-user": Operation(self.current_user),
            "media-url": Operation(self.media_url),
            "protected-resource-metadata": Operation(self.protected_resource_metadata),
            "sync": Operation(self.sync, in_turn=True),
        }


async def main() -> int:
    flush = exporting()
    try:
        # The reporters end when the transport they read is closed, which `dispose` does.
        async with AsyncExitStack() as held, asyncio.TaskGroup() as reporters:
            wire = Wire(held, reporters)
            return await serve(wire.operations(), wire.dispose)
    finally:
        if flush is not None:
            flush()


if __name__ == "__main__":
    sys.exit(asyncio.run(main()))
