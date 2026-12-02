"""A `ContentTransport` with no wire, for tests.

It keeps the bytes `put_binary` is given and gives them back to a read, and records
every call made of it. A read of a resource nobody stored fails as
`not-found`, as a gateway's would, so a test that forgot to seed its content
fails where it forgot rather than on bytes the double made up. A read of an
anchored text nobody seeded fails the same way, though a gateway would answer
`unknown`: an answer is a test's to give.
"""

import asyncio
from collections.abc import AsyncGenerator, Callable, Sequence
from contextlib import suppress
from dataclasses import dataclass
from typing import Final, final, override

from xynolog._produced import SourceFailed, opening, produced, read, unsent
from xynolog.errors import TransportError
from xynolog.identifiers import ResourceId
from xynolog.transport import ContentTransport, Upload
from xynolog.types import (
    AnchoredTextAnswer,
    Binary,
    CreateResourceResponse,
    GetAnnotationsResponse,
    GetResourceResponse,
    PutBinaryRequest,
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
    "GetResourceGraph",
    "InMemoryContent",
    "PutBinary",
]


@final
@dataclass(frozen=True, slots=True)
class PutBinary:
    """A call of `put_binary`, with what it was given and the bytes its source gave."""

    request: PutBinaryRequest
    data: bytes


@final
@dataclass(frozen=True, slots=True)
class GetBinary:
    """A call of `get_binary`."""

    resource_id: ResourceId


@final
@dataclass(frozen=True, slots=True)
class GetBinaryStream:
    """A call of `get_binary_stream`."""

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
class GetAnchoredText:
    """A call of `get_anchored_text`."""

    resource_id: ResourceId


type ContentCall = PutBinary | GetBinary | GetBinaryStream | GetResourceGraph | GetAnnotations | GetAnchoredText
"""One call made of the content transport."""


def _not_found(what: str, resource_id: ResourceId) -> TransportError:
    return TransportError.of_status(f"InMemoryContent: no {what} stored for {resource_id}", 404, None)


async def _whole(data: bytes) -> AsyncGenerator[bytes]:
    yield data


@final
class InMemoryContent(ContentTransport):
    """See the module's documentation."""

    def __init__(self) -> None:
        self._stored: Final[dict[ResourceId, ResourceRepresentation]] = {}
        self._graphs: Final[dict[ResourceId, GetResourceResponse]] = {}
        self._annotations: Final[dict[ResourceId, GetAnnotationsResponse]] = {}
        self._anchored_texts: Final[dict[ResourceId, AnchoredTextAnswer]] = {}
        self._calls: Final[list[ContentCall]] = []

    def seed(self, resource_id: ResourceId, content: ResourceRepresentation) -> None:
        """Store `content` as the bytes of `resource_id`."""
        self._stored[resource_id] = content

    def seed_graph(self, resource_id: ResourceId, graph: GetResourceResponse) -> None:
        """Store `graph` as the description of `resource_id`."""
        self._graphs[resource_id] = graph

    def seed_annotations(self, resource_id: ResourceId, annotations: GetAnnotationsResponse) -> None:
        """Store `annotations` as the annotations of `resource_id`."""
        self._annotations[resource_id] = annotations

    def seed_anchored_text(self, resource_id: ResourceId, answer: AnchoredTextAnswer) -> None:
        """Store `answer` as what a read of `resource_id`'s anchored text is answered."""
        self._anchored_texts[resource_id] = answer

    @property
    def calls(self) -> Sequence[ContentCall]:
        """Every call made, in order."""
        return self._calls

    def _read(self, resource_id: ResourceId) -> ResourceRepresentation:
        content = self._stored.get(resource_id)
        if content is None:
            raise _not_found("content", resource_id)
        return content

    @override
    def put_binary(self, request: PutBinaryRequest) -> Upload:
        """Stored under an id of this double's making, `test-content-<n>`.

        Its source is read as the HTTP transport reads one: a source that cannot
        be opened or read, or that gives other than the length it states, fails
        it as `error`, caused by the source's own error, and nothing is stored.
        What it opened is closed; a close that fails changes nothing of the
        upload.
        """

        async def stored(report: Callable[[UploadProgress], None]) -> CreateResourceResponse:
            try:
                try:
                    given = await produced(request.file)
                except SourceFailed:
                    # A held file that cannot be opened has no size: the upload begins stating none, and ends with its failure.
                    report(UploadProgressStarted(phase="started"))
                    raise
                source = given.bytes
                length = source.length
                report(
                    UploadProgressStarted(phase="started") if length is None else UploadProgressStarted(phase="started", total_bytes=length)
                )
                try:
                    opened = opening(source)
                    try:
                        data = b"".join([piece async for piece in read(source, opened)])
                    finally:
                        # A close that fails changes nothing of the upload, and this double has no error stream to report it on.
                        with suppress(Exception):
                            await opened.aclose()
                finally:
                    given.close()
            except SourceFailed as failed:
                raise unsent(f"InMemoryContent: the upload of {request.name}", failed) from failed.error
            resource_id = ResourceId(f"test-content-{len(self._stored) + 1}")
            self._stored[resource_id] = ResourceRepresentation(data=Binary(data), content_type=request.format)
            self._calls.append(PutBinary(request, data))
            report(
                UploadProgressProgress(phase="progress", bytes_uploaded=len(data))
                if length is None
                else UploadProgressProgress(phase="progress", bytes_uploaded=len(data), total_bytes=length)
            )
            return CreateResourceResponse(resource_id=resource_id)

        return Upload(lambda report: asyncio.ensure_future(stored(report)))

    @override
    async def get_binary(self, resource_id: ResourceId) -> ResourceRepresentation:
        self._calls.append(GetBinary(resource_id))
        return self._read(resource_id)

    @override
    async def get_binary_stream(self, resource_id: ResourceId) -> ResourceRepresentationStream:
        self._calls.append(GetBinaryStream(resource_id))
        content = self._read(resource_id)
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
