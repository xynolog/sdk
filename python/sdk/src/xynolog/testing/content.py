"""A `ContentTransport` with no wire, for tests.

It keeps the bytes `put_binary` and `put_representation` are given and gives
them back to a read, a resource's display or, by its checksum, any file of it,
and records every call made of it. A read of what nobody stored fails as
`not-found`, as a gateway's would, so a test that forgot to seed its content
fails where it forgot rather than on bytes the double made up, and so does a
file added to a resource nobody stored. A resource holds the same bytes once,
as it does in a knowledge base, and no file replaces one: bytes a resource does
not hold yet, sent to a `storage_uri` where a file is already, of any resource
or of the same upload, fail as `conflict`, and nothing of that upload is
stored.

An anchored text is one of its resource's files, and the one that takes
another's place: it is of the display's bytes, which have at most one, and is
refused as a knowledge base refuses it, but for what only the record knows, a
job's holder and the bytes the display had before. Nobody names its place, so
nothing says where it is stored. What a resource's description names is a
test's to answer, from `representations`; and what a read of its anchored text
gives is what a test seeded, and not what was put.

A message put to a turn twice is one resource, and so is a text a model is
given, whoever gives it. What an upload says of a conversation the double keeps
nowhere but in its calls: a conversation and a run are read as a test seeded
them.
"""

import asyncio
from collections.abc import AsyncGenerator, Callable, Sequence
from contextlib import closing, suppress
from dataclasses import dataclass, field
from typing import Final, final, override

from xynolog import service_texts
from xynolog._digest import hex_sha256
from xynolog._instrument import carried
from xynolog._produced import SourceFailed, opening, produced, read, unsent
from xynolog.anchored_text import unpack_anchored_text
from xynolog.errors import TransportError
from xynolog.http.gateway_http import GIVEN_TEXT_FORMATS
from xynolog.identifiers import ConversationId, ResourceId, RunId, TurnId
from xynolog.media_types import derives_text_of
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
    PutAnchoredTextRequest,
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
    "PutAnchoredText",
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
class PutAnchoredText:
    """A call of `put_anchored_text`, with what it was given and the bytes its source gave."""

    resource_id: ResourceId
    request: PutAnchoredTextRequest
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
class GetAnchoredText:
    """A call of `get_anchored_text`."""

    resource_id: ResourceId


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
    | PutAnchoredText
    | PutMessage
    | PutGivenText
    | GetBinary
    | GetBinaryStream
    | GetAnchoredText
    | GetResourceGraph
    | GetAnnotations
    | GetConversation
    | GetConversationRun
)
"""One call made of the content transport."""


def _not_found(what: str, named: str) -> TransportError:
    return TransportError.of_status(f"InMemoryContent: no {what} stored for {named}", 404, None)


def _bad_request(message: str) -> TransportError:
    return TransportError.of_status(message, 400, None)


def _conflict(message: str) -> TransportError:
    return TransportError.of_status(message, 409, None)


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
    content_checksum: str | None = None,
) -> _Held:
    return _Held(
        stated(
            Representation(
                media_type=media_type,
                rel=rel,
                storage_uri=storage_uri,
                language=language or None,
                checksum=hex_sha256(data),
                byte_size=len(data),
                content_checksum=content_checksum,
                instrument=carried(instrument),
            )
        ),
        data,
    )


def _added(request: PutRepresentationRequest, data: bytes) -> _Held:
    """`data` as the file `request` adds to a resource."""
    return _held(data, request.format, request.rel, request.storage_uri, request.language, request.instrument)


@final
@dataclass(slots=True)
class _Files:
    """A resource's files: its display, and those beside it."""

    display: _Held
    further: list[_Held] = field(default_factory=list[_Held])

    @property
    def every(self) -> list[_Held]:
        """Each of them, the display first."""
        return [self.display, *self.further]

    def named(self, checksum: str | None) -> _Held | None:
        """The display, or the file whose bytes have `checksum`."""
        if checksum is None:
            return self.display
        return next((held for held in self.every if held.representation.checksum == checksum), None)

    def hold_text(self, request: PutAnchoredTextRequest, data: bytes) -> Representation:
        """Hold `data` as the anchored text of the display's bytes, in place of the one they have: what the resource then says of it.

        Refused, and nothing is stored, in the order and the words of the
        Archivist's refusals: bytes that are none, a display whose text is not
        derived, a text of other bytes, and one in place of another than they
        have.
        """
        try:
            unpack_anchored_text(data)
        except TransportError as refused:
            raise _bad_request(refused.message) from None
        display = self.display.representation
        if not derives_text_of(display.media_type):
            raise _bad_request(service_texts.archivist_messages_http_representation_text_not_derived(type=display.media_type))
        if request.content_checksum != display.checksum:
            raise _bad_request(service_texts.archivist_messages_http_representation_text_of_other_content())
        text = _held(
            data,
            "application/vnd.xynolog.anchored-text+json",
            "anchored-text",
            None,
            request.language,
            request.instrument,
            request.content_checksum,
        )
        had = next((held for held in self.further if held.representation.rel == "anchored-text"), None)
        # Sent again, it is the one they have, whatever it is in place of.
        if had is None or had.representation != text.representation:
            named = None if had is None else had.representation.checksum
            if named != request.replaces:
                raise _conflict(service_texts.archivist_messages_http_representation_text_replaced(checksum=named or "none"))
            self.further = [*(held for held in self.further if held is not had), text]
        return text.representation


@final
class InMemoryContent(ContentTransport):
    """See the module's documentation."""

    def __init__(self) -> None:
        self._stored: Final[dict[ResourceId, _Files]] = {}
        self._anchored_texts: Final[dict[ResourceId, AnchoredTextAnswer]] = {}
        self._graphs: Final[dict[ResourceId, GetResourceResponse]] = {}
        self._annotations: Final[dict[ResourceId, GetAnnotationsResponse]] = {}
        self._messages: Final[dict[tuple[ConversationId, TurnId], ResourceId]] = {}
        """The resource each turn's message is."""
        self._given_texts: Final[dict[bytes, ResourceId]] = {}
        """The resource each text a model is given is, by its bytes."""
        self._conversations: Final[dict[ConversationId, Conversation]] = {}
        self._runs: Final[dict[tuple[ConversationId, RunId], ConversationRunDetail]] = {}
        self._calls: Final[list[ContentCall]] = []

    def seed(self, resource_id: ResourceId, content: ResourceRepresentation) -> None:
        """Store `content` as the display of `resource_id`, and its only file."""
        self._stored[resource_id] = _Files(_held(content.data, content.content_type, "display", None, None, None))

    def seed_anchored_text(self, resource_id: ResourceId, answer: AnchoredTextAnswer) -> None:
        """Store `answer` as what a read of `resource_id`'s anchored text gives."""
        self._anchored_texts[resource_id] = answer

    def seed_graph(self, resource_id: ResourceId, graph: GetResourceResponse) -> None:
        """Store `graph` as the description of `resource_id`."""
        self._graphs[resource_id] = graph

    def seed_annotations(self, resource_id: ResourceId, annotations: GetAnnotationsResponse) -> None:
        """Store `annotations` as the annotations of `resource_id`."""
        self._annotations[resource_id] = annotations

    def seed_conversation(self, conversation: Conversation) -> None:
        """Store `conversation` as what a read of it is answered."""
        self._conversations[conversation.conversation_id] = conversation

    def seed_conversation_run(self, run: ConversationRunDetail) -> None:
        """Store `run` as what a read of it, over its conversation, is answered."""
        self._runs[run.conversation_id, run.run.run_id] = run

    def representations(self, resource_id: ResourceId) -> list[Representation]:
        """What `resource_id` holds, its display first: what a test answers a request for its description with.

        A resource nobody stored holds nothing.
        """
        files = self._stored.get(resource_id)
        return [] if files is None else [held.representation for held in files.every]

    @property
    def calls(self) -> Sequence[ContentCall]:
        """Every call made, in order."""
        return self._calls

    def _files_of(self, resource_id: ResourceId) -> _Files:
        """What `resource_id` holds, for an upload to add to: one nobody stored fails as `not-found`."""
        files = self._stored.get(resource_id)
        if files is None:
            raise _not_found("content", resource_id)
        return files

    def _read(self, resource_id: ResourceId, checksum: str | None) -> ResourceRepresentation:
        files = self._stored.get(resource_id)
        held = None if files is None else files.named(checksum)
        if held is None:
            raise _not_found("content" if checksum is None else f"content with the checksum {checksum}", resource_id)
        return ResourceRepresentation(data=held.data, content_type=held.representation.media_type)

    def _refuse_taken(self, storage_uri: str, refusal: str, *beside: _Held) -> None:
        """Fail as `conflict`, saying `refusal`, where a file of any resource or one of `beside` is at `storage_uri`."""
        stored = (held for files in self._stored.values() for held in files.every)
        if any(held.representation.storage_uri == storage_uri for held in (*stored, *beside)):
            raise _conflict(refusal)

    def _made(self, files: _Files) -> ResourceId:
        """Store `files` as a new resource's, under an id of this double's making: `test-content-<n>`."""
        resource_id = ResourceId(f"test-content-{len(self._stored) + 1}")
        self._stored[resource_id] = files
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
            files = _Files(_held(data, request.format, "display", request.storage_uri, request.language, request.instrument))
            for each, its in zip(further, others, strict=True):
                if files.named(hex_sha256(its)) is None:
                    self._refuse_taken(each.storage_uri, place_taken(uri=each.storage_uri), *files.every)
                    files.further.append(_added(each, its))
            return CreateResourceResponse(resource_id=self._made(files))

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
            files = self._files_of(resource_id)
            held = files.named(hex_sha256(data))
            if held is None:
                place_taken = service_texts.archivist_messages_http_representation_place_taken
                self._refuse_taken(request.storage_uri, place_taken(uri=request.storage_uri))
                held = _added(request, data)
                files.further.append(held)
            return AddRepresentationResponse(representation=held.representation)

        return Upload(lambda report: asyncio.ensure_future(put(report)), lambda _: resource_id)

    @override
    def put_anchored_text(self, resource_id: ResourceId, request: PutAnchoredTextRequest) -> Upload[AddRepresentationResponse]:
        """Stored beside the display of `resource_id`, in place of the anchored text it `replaces`.

        Nothing is stored when its source fails, no display is stored there, or
        a knowledge base would refuse it.
        """

        async def put(report: Callable[[UploadProgress], None]) -> AddRepresentationResponse:
            [data] = await _uploaded(f"the anchored text of {resource_id}", [request.file], report)
            self._calls.append(PutAnchoredText(resource_id, request, data))
            return AddRepresentationResponse(representation=self._files_of(resource_id).hold_text(request, data))

        return Upload(lambda report: asyncio.ensure_future(put(report)), lambda _: resource_id)

    @override
    def put_message(self, conversation_id: ConversationId, turn_id: TurnId, request: PutMessageRequest) -> Upload[CreateResourceResponse]:
        """Stored as a new resource the first time its turn is put, or not at all when its source fails."""

        async def put(report: Callable[[UploadProgress], None]) -> CreateResourceResponse:
            [data] = await _uploaded(request.name, [request.file], report)
            self._calls.append(PutMessage(conversation_id, turn_id, request, data))
            resource_id = self._messages.get((conversation_id, turn_id))
            if resource_id is None:
                resource_id = self._made(_Files(_held(data, request.format, "display", None, None, request.instrument)))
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
                resource_id = self._made(_Files(_held(data, GIVEN_TEXT_FORMATS[request.made_as], "display", None, None, None)))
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
    async def get_anchored_text(self, resource_id: ResourceId) -> AnchoredTextAnswer:
        self._calls.append(GetAnchoredText(resource_id))
        answer = self._anchored_texts.get(resource_id)
        if answer is None:
            raise _not_found("anchored text", resource_id)
        return answer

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
