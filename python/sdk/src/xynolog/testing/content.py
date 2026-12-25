"""A `ContentTransport` with no wire, for tests.

It keeps the bytes `put_binary` and `put_representation` are given and gives
them back to a read, a resource's display or, by its checksum, any file of it,
and records every call made of it. A read of what nobody stored fails as
`not-found`, as a gateway's would, so a test that forgot to seed its content
fails where it forgot rather than on bytes the double made up, and so does a
file added to a resource nobody stored. A read of an anchored text nobody
seeded fails the same way, though a gateway would answer `unknown`: an answer
is a test's to give. A resource holds the same bytes once, as it does in a
knowledge base, and no file replaces one: bytes a resource does not hold yet,
sent to a `storage_uri` where a file is already, of any resource or of the same
upload, fail as `conflict`, and nothing of that upload is stored. A message put
to a turn twice is one resource, and so is a text a model is given, whoever
gives it. What an upload says of a conversation the double keeps nowhere but in
its calls: a conversation and a run are read as a test seeded them.
"""

import asyncio
import hashlib
from collections.abc import AsyncGenerator, Callable, Sequence
from contextlib import closing, suppress
from dataclasses import dataclass
from typing import Final, final, override

from xynolog import service_texts
from xynolog._instrument import carried
from xynolog._produced import SourceFailed, opening, produced, read, unsent
from xynolog.errors import TransportError
from xynolog.http.gateway_http import GIVEN_TEXT_FORMATS
from xynolog.identifiers import ConversationId, ResourceId, RunId, TurnId
from xynolog.model import stated
from xynolog.transport import ContentTransport, Upload
from xynolog.types import (
    AddRepresentationResponse,
    AnchoredTextAnswer,
    ByteSource,
    Conversation,
    ConversationRunDetail,
    CreateResourceResponse,
    GetAnnotationsResponse,
    GetResourceResponse,
    Instrument,
    ProducedBytes,
    PutBinaryRequest,
    PutGivenTextRequest,
    PutMessageRequest,
    PutRepresentationRequest,
    Representation,
    RepresentationRel,
    ResourceRepresentation,
    ResourceRepresentationStream,
    UploadProgress,
    UploadProgressProgress,
    UploadProgressStarted,
)

__all__ = [
    "ContentCall",
    "GetAnchoredText",
    "GetAnnotations",
    "GetBinary",
    "GetBinaryStream",
    "GetConversation",
    "GetConversationRun",
    "GetResourceGraph",
    "InMemoryContent",
    "PutBinary",
    "PutGivenText",
    "PutMessage",
    "PutRepresentation",
]


@final
@dataclass(frozen=True, slots=True)
class PutBinary:
    """A call of `put_binary`, with what it was given and the bytes its source gave."""

    request: PutBinaryRequest
    data: bytes
    representations: tuple[bytes, ...]
    """The bytes the source of each of its further files gave, in order."""


@final
@dataclass(frozen=True, slots=True)
class PutRepresentation:
    """A call of `put_representation`, with what it was given and the bytes its source gave."""

    resource_id: ResourceId
    request: PutRepresentationRequest
    data: bytes


@final
@dataclass(frozen=True, slots=True)
class PutMessage:
    """A call of `put_message`, with what it was given and the bytes its source gave."""

    conversation_id: ConversationId
    turn_id: TurnId
    request: PutMessageRequest
    data: bytes


@final
@dataclass(frozen=True, slots=True)
class PutGivenText:
    """A call of `put_given_text`, with what it was given and the bytes its source gave."""

    request: PutGivenTextRequest
    data: bytes


@final
@dataclass(frozen=True, slots=True)
class GetBinary:
    """A call of `get_binary`."""

    resource_id: ResourceId
    checksum: str | None


@final
@dataclass(frozen=True, slots=True)
class GetBinaryStream:
    """A call of `get_binary_stream`."""

    resource_id: ResourceId
    checksum: str | None


@final
@dataclass(frozen=True, slots=True)
class GetResourceGraph:
    """A call of `get_resource_graph`."""

    resource_id: ResourceId


@final
@dataclass(frozen=True, slots=True)
class GetAnnotations:
    """A call of `get_annotations`."""

    resource_id: ResourceId


@final
@dataclass(frozen=True, slots=True)
class GetAnchoredText:
    """A call of `get_anchored_text`."""

    resource_id: ResourceId


@final
@dataclass(frozen=True, slots=True)
class GetConversation:
    """A call of `get_conversation`."""

    conversation_id: ConversationId


@final
@dataclass(frozen=True, slots=True)
class GetConversationRun:
    """A call of `get_conversation_run`."""

    conversation_id: ConversationId
    run_id: RunId


type ContentCall = (
    PutBinary
    | PutRepresentation
    | PutMessage
    | PutGivenText
    | GetBinary
    | GetBinaryStream
    | GetResourceGraph
    | GetAnnotations
    | GetAnchoredText
    | GetConversation
    | GetConversationRun
)
"""One call made of the content transport."""


def _not_found(what: str, named: str) -> TransportError:
    return TransportError.of_status(f"InMemoryContent: no {what} stored for {named}", 404, None)


async def _whole(data: bytes) -> AsyncGenerator[bytes]:
    yield data


async def _given_by(source: ProducedBytes) -> bytes:
    """Every byte of `source`, its opening closed."""
    opened = opening(source)
    try:
        return b"".join([piece async for piece in read(source, opened)])
    finally:
        # A close that fails changes nothing of the upload, and this double has no error stream to report it on.
        with suppress(Exception):
            await opened.aclose()


async def _uploaded(what: str, files: Sequence[ByteSource], report: Callable[[UploadProgress], None]) -> list[bytes]:
    """The bytes of each of an upload's `files`, in order, reported as the HTTP transport reports them: as one.

    Each is read as that transport reads it: a source that cannot be opened or
    read, or that gives other than the length it states, fails the upload as
    `error`, caused by the source's own error. What was opened is closed; a
    close that fails changes nothing of the upload.
    """
    try:
        try:
            given = await produced(files)
        except SourceFailed:
            # A held file that cannot be opened has no size: the upload begins stating none, and ends with its failure.
            report(UploadProgressStarted(phase="started"))
            raise
        with closing(given):
            total = given.length
            report(UploadProgressStarted(phase="started") if total is None else UploadProgressStarted(phase="started", total_bytes=total))
            data = [await _given_by(source) for source in given.bytes]
    except SourceFailed as failed:
        raise unsent(f"InMemoryContent: the upload of {what}", failed) from failed.error
    sent = sum(len(each) for each in data)
    report(
        UploadProgressProgress(phase="progress", bytes_uploaded=sent)
        if total is None
        else UploadProgressProgress(phase="progress", bytes_uploaded=sent, total_bytes=total)
    )
    return data


def _checksum_of(data: bytes) -> str:
    """The SHA-256 of `data`, as a `Representation` states it."""
    return hashlib.sha256(data).hexdigest()


@final
@dataclass(frozen=True, slots=True)
class _Held:
    """A file a resource holds: what the resource says of it, and its bytes."""

    representation: Representation
    data: bytes


def _held(
    data: bytes,
    media_type: str,
    rel: RepresentationRel,
    storage_uri: str | None,
    language: str | None,
    instrument: Sequence[Instrument] | None,
) -> _Held:
    return _Held(
        stated(
            Representation(
                media_type=media_type,
                rel=rel,
                storage_uri=storage_uri,
                language=language or None,
                checksum=_checksum_of(data),
                byte_size=len(data),
                instrument=carried(instrument),
            )
        ),
        data,
    )


def _added(request: PutRepresentationRequest, data: bytes) -> _Held:
    """`data` as the file `request` adds to a resource."""
    return _held(data, request.format, request.rel, request.storage_uri, request.language, request.instrument)


@final
class InMemoryContent(ContentTransport):
    """See the module's documentation."""

    def __init__(self) -> None:
        self._displays: Final[dict[ResourceId, _Held]] = {}
        self._further: Final[dict[tuple[ResourceId, str], _Held]] = {}
        """Each file beside its resource's display, by its resource and its checksum."""
        self._graphs: Final[dict[ResourceId, GetResourceResponse]] = {}
        self._annotations: Final[dict[ResourceId, GetAnnotationsResponse]] = {}
        self._anchored_texts: Final[dict[ResourceId, AnchoredTextAnswer]] = {}
        self._messages: Final[dict[tuple[ConversationId, TurnId], ResourceId]] = {}
        """The resource each turn's message is."""
        self._given_texts: Final[dict[bytes, ResourceId]] = {}
        """The resource each text a model is given is, by its bytes."""
        self._conversations: Final[dict[ConversationId, Conversation]] = {}
        self._runs: Final[dict[tuple[ConversationId, RunId], ConversationRunDetail]] = {}
        self._calls: Final[list[ContentCall]] = []

    def seed(self, resource_id: ResourceId, content: ResourceRepresentation) -> None:
        """Store `content` as the display of `resource_id`."""
        self._displays[resource_id] = _held(content.data, content.content_type, "display", None, None, None)

    def seed_graph(self, resource_id: ResourceId, graph: GetResourceResponse) -> None:
        """Store `graph` as the description of `resource_id`."""
        self._graphs[resource_id] = graph

    def seed_annotations(self, resource_id: ResourceId, annotations: GetAnnotationsResponse) -> None:
        """Store `annotations` as the annotations of `resource_id`."""
        self._annotations[resource_id] = annotations

    def seed_anchored_text(self, resource_id: ResourceId, answer: AnchoredTextAnswer) -> None:
        """Store `answer` as what a read of `resource_id`'s anchored text is answered."""
        self._anchored_texts[resource_id] = answer

    def seed_conversation(self, conversation: Conversation) -> None:
        """Store `conversation` as what a read of it is answered."""
        self._conversations[conversation.conversation_id] = conversation

    def seed_conversation_run(self, run: ConversationRunDetail) -> None:
        """Store `run` as what a read of it, over its conversation, is answered."""
        self._runs[run.conversation_id, run.run.run_id] = run

    @property
    def calls(self) -> Sequence[ContentCall]:
        """Every call made, in order."""
        return self._calls

    def _file(self, resource_id: ResourceId, checksum: str | None) -> _Held | None:
        """The display of a resource, or its file whose bytes have `checksum`."""
        display = self._displays.get(resource_id)
        if checksum is None or (display is not None and display.representation.checksum == checksum):
            return display
        return self._further.get((resource_id, checksum))

    def _read(self, resource_id: ResourceId, checksum: str | None) -> ResourceRepresentation:
        held = self._file(resource_id, checksum)
        if held is None:
            raise _not_found("content" if checksum is None else f"content with the checksum {checksum}", resource_id)
        return ResourceRepresentation(data=held.data, content_type=held.representation.media_type)

    def _refuse_taken(self, storage_uri: str, refusal: str, *beside: _Held) -> None:
        """Fail as `conflict`, saying `refusal`, where a file of any resource or one of `beside` is at `storage_uri`."""
        if any(held.representation.storage_uri == storage_uri for held in (*self._displays.values(), *self._further.values(), *beside)):
            raise TransportError.of_status(refusal, 409, None)

    def _made(self, display: _Held) -> ResourceId:
        """Store `display` as a new resource's, under an id of this double's making: `test-content-<n>`."""
        resource_id = ResourceId(f"test-content-{len(self._displays) + 1}")
        self._displays[resource_id] = display
        return resource_id

    @override
    def put_binary(self, request: PutBinaryRequest) -> Upload[CreateResourceResponse]:
        """Stored, with its further files, as a new resource.

        Nothing is stored when a source fails, or a file is already where one
        of them would go.
        """

        async def put(report: Callable[[UploadProgress], None]) -> CreateResourceResponse:
            further = request.representations or []
            data, *others = await _uploaded(request.name, [request.file, *(each.file for each in further)], report)
            self._calls.append(PutBinary(request, data, tuple(others)))
            place_taken = service_texts.archivist_messages_http_upload_place_taken
            self._refuse_taken(request.storage_uri, place_taken(uri=request.storage_uri))
            display = _held(data, request.format, "display", request.storage_uri, request.language, request.instrument)
            beside: dict[str, _Held] = {}
            for each, its in zip(further, others, strict=True):
                checksum = _checksum_of(its)
                if checksum != display.representation.checksum and checksum not in beside:
                    self._refuse_taken(each.storage_uri, place_taken(uri=each.storage_uri), display, *beside.values())
                    beside[checksum] = _added(each, its)
            resource_id = self._made(display)
            self._further.update({(resource_id, checksum): held for checksum, held in beside.items()})
            return CreateResourceResponse(resource_id=resource_id)

        return Upload(lambda report: asyncio.ensure_future(put(report)), lambda created: created.resource_id)

    @override
    def put_representation(self, resource_id: ResourceId, request: PutRepresentationRequest) -> Upload[AddRepresentationResponse]:
        """Stored beside the display of `resource_id`.

        Nothing is stored when its source fails, no display is stored there, or
        a file is already at its `storage_uri`.

        Of bytes the resource holds already nothing is stored, and the answer
        is the representation that holds them.
        """

        async def put(report: Callable[[UploadProgress], None]) -> AddRepresentationResponse:
            [data] = await _uploaded(request.storage_uri, [request.file], report)
            self._calls.append(PutRepresentation(resource_id, request, data))
            if resource_id not in self._displays:
                raise _not_found("content", resource_id)
            checksum = _checksum_of(data)
            held = self._file(resource_id, checksum)
            if held is None:
                place_taken = service_texts.archivist_messages_http_representation_place_taken
                self._refuse_taken(request.storage_uri, place_taken(uri=request.storage_uri))
                held = self._further[resource_id, checksum] = _added(request, data)
            return AddRepresentationResponse(representation=held.representation)

        return Upload(lambda report: asyncio.ensure_future(put(report)), lambda _: resource_id)

    @override
    def put_message(self, conversation_id: ConversationId, turn_id: TurnId, request: PutMessageRequest) -> Upload[CreateResourceResponse]:
        """Stored as a new resource the first time its turn is put, or not at all when its source fails."""

        async def put(report: Callable[[UploadProgress], None]) -> CreateResourceResponse:
            [data] = await _uploaded(request.name, [request.file], report)
            self._calls.append(PutMessage(conversation_id, turn_id, request, data))
            resource_id = self._messages.get((conversation_id, turn_id))
            if resource_id is None:
                resource_id = self._made(_held(data, request.format, "display", None, None, request.instrument))
                self._messages[conversation_id, turn_id] = resource_id
            return CreateResourceResponse(resource_id=resource_id)

        return Upload(lambda report: asyncio.ensure_future(put(report)), lambda created: created.resource_id)

    @override
    def put_given_text(self, request: PutGivenTextRequest) -> Upload[CreateResourceResponse]:
        """Stored as a new resource the first time its text is put, or not at all when its source fails."""

        async def put(report: Callable[[UploadProgress], None]) -> CreateResourceResponse:
            [data] = await _uploaded(request.made_as, [request.file], report)
            self._calls.append(PutGivenText(request, data))
            resource_id = self._given_texts.get(data)
            if resource_id is None:
                resource_id = self._made(_held(data, GIVEN_TEXT_FORMATS[request.made_as], "display", None, None, None))
                self._given_texts[data] = resource_id
            return CreateResourceResponse(resource_id=resource_id)

        return Upload(lambda report: asyncio.ensure_future(put(report)), lambda created: created.resource_id)

    @override
    async def get_binary(self, resource_id: ResourceId, checksum: str | None = None) -> ResourceRepresentation:
        self._calls.append(GetBinary(resource_id, checksum))
        return self._read(resource_id, checksum)

    @override
    async def get_binary_stream(self, resource_id: ResourceId, checksum: str | None = None) -> ResourceRepresentationStream:
        self._calls.append(GetBinaryStream(resource_id, checksum))
        content = self._read(resource_id, checksum)
        return ResourceRepresentationStream(stream=_whole(content.data), content_type=content.content_type)

    @override
    async def get_resource_graph(self, resource_id: ResourceId) -> GetResourceResponse:
        self._calls.append(GetResourceGraph(resource_id))
        graph = self._graphs.get(resource_id)
        if graph is None:
            raise _not_found("description", resource_id)
        return graph

    @override
    async def get_annotations(self, resource_id: ResourceId) -> GetAnnotationsResponse:
        self._calls.append(GetAnnotations(resource_id))
        annotations = self._annotations.get(resource_id)
        if annotations is None:
            raise _not_found("annotations", resource_id)
        return annotations

    @override
    async def get_anchored_text(self, resource_id: ResourceId) -> AnchoredTextAnswer:
        self._calls.append(GetAnchoredText(resource_id))
        answer = self._anchored_texts.get(resource_id)
        if answer is None:
            raise _not_found("anchored text", resource_id)
        return answer

    @override
    async def get_conversation(self, conversation_id: ConversationId) -> Conversation:
        self._calls.append(GetConversation(conversation_id))
        conversation = self._conversations.get(conversation_id)
        if conversation is None:
            raise _not_found("conversation", conversation_id)
        return conversation

    @override
    async def get_conversation_run(self, conversation_id: ConversationId, run_id: RunId) -> ConversationRunDetail:
        self._calls.append(GetConversationRun(conversation_id, run_id))
        run = self._runs.get((conversation_id, run_id))
        if run is None:
            raise _not_found("run", f"{conversation_id}/{run_id}")
        return run
