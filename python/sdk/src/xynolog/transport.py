"""The transport contract (`protocol/contract/TRANSPORT-CONTRACT.md`): what a client needs of whatever carries the bus.

A `Transport` is the bus over some carrier: an emit out, frames in, the
connection's state, the failures it met, the resource scopes it holds and the
replies it awaits. It carries names and JSON objects. What a channel's payload
is, as a type, is `xynolog.channels`' to say, above this.

Beside the contract are the parts every transport builds it from: the frames
of each channel as their readers are given them (`FrameHub`), and the replies
its requests still await (`ReplyRouter`).

A frame a transport refuses, whose channel and scope it can read, is given to
that channel's readers in its place, as a `FrameRefusal`; what names no reader
is told to its failures.
"""

import asyncio
from collections.abc import AsyncGenerator, AsyncIterator, Callable, Collection, Generator, Mapping
from dataclasses import dataclass, replace
from types import TracebackType
from typing import Protocol, Self, final

from pydantic import JsonValue

from xynolog._connection_states import CONNECTION_STATE_MAY_BECOME
from xynolog.errors import BusRequestError, TransportError
from xynolog.events import Broadcast, Events
from xynolog.identifiers import ConversationId, ResourceId, RunId, TurnId
from xynolog.types import (
    AddRepresentationResponse,
    AnchoredTextAnswer,
    ConnectionState,
    Conversation,
    ConversationRunDetail,
    CreateResourceResponse,
    FrameRefusal,
    GetAnnotationsResponse,
    GetResourceResponse,
    HealthResponse,
    MediaUrl,
    ProducedBytes,
    ProtectedResourceMetadata,
    PutAnchoredTextRequest,
    PutBinaryRequest,
    PutGivenTextRequest,
    PutMessageRequest,
    PutRepresentationRequest,
    ResourceRepresentation,
    ResourceRepresentationStream,
    StatusResponse,
    TraceCarrier,
    UploadProgress,
    UploadProgressFinished,
    UserResponse,
)
from xynolog.watched import Watched

__all__ = [
    "CONNECTION_STATE_MAY_BECOME",
    "ConnectionState",
    "ContentTransport",
    "Frame",
    "FrameHub",
    "FrameSink",
    "GatewayOperations",
    "PendingReply",
    "ReplyRouter",
    "ResourceHold",
    "Transport",
    "Upload",
    "UploadProgress",
    "byte_source_of",
    "unsubscribed",
]


@final
@dataclass(frozen=True, slots=True, kw_only=True)
class Frame:
    """A frame as a transport delivers it: a payload, and what is beside it, never inside it."""

    channel: str
    payload: Mapping[str, JsonValue]
    correlation_id: str | None = None
    """What pairs a reply with its request."""
    scope: ResourceId | None = None
    """The resource whose scope the frame was delivered on."""
    trace: TraceCarrier | None = None
    """The trace the work done for this frame continues: the one it was sent under, or, for one sent under none, the one its arrival began.

    A frame sent under none is in a trace only when the installed tracer
    recorded its arrival's span (`bus.recv:{channel}`): with no tracer
    installed, or a sampler that drops the span, it is in none.
    """


def _unscoped(carried: Frame | FrameRefusal) -> Frame | FrameRefusal:
    """`carried` on no scope, as a bridged bus is given it."""
    match carried:
        case Frame():
            return replace(carried, scope=None)
        case FrameRefusal():
            return carried.model_copy(update={"scope": None})


def unsubscribed(channel: str) -> BusRequestError:
    """The refusal a transport gives for a channel it can never deliver."""
    return BusRequestError(
        "bus.unsubscribed",
        f"Transport is not subscribed to {channel}: a frame on it can never arrive on this connection. "
        "Add the channel to this client's channels.",
    )


class FrameSink(Protocol):
    """Where a transport delivers every frame it receives, or its refusal: its client's own bus."""

    def deliver(self, frame: Frame | FrameRefusal) -> None:
        """Take one frame, or its refusal, as the transport delivered it."""
        ...


@final
class FrameHub:
    """The frames of every channel anybody listens to, a broadcast per channel, and the buses every frame is bridged into.

    A frame's refusal goes where the frame would have.
    """

    def __init__(self) -> None:
        self._channels: dict[str, Broadcast[Frame | FrameRefusal]] = {}
        self._bridged: list[FrameSink] = []
        self._closed = False

    def bridge(self, bus: FrameSink) -> None:
        """Deliver into `bus` every frame delivered here from now on, whatever its channel.

        Each is published to everyone there, whichever scope it came on: a
        client's bus keeps its scopes for what the client's own parts say to
        each other.
        """
        if not self._closed:
            self._bridged.append(bus)

    def frames(self, channel: str) -> Events[Frame | FrameRefusal]:
        """The frames delivered on `channel` from now on, and the refusals of those refused. Of a closed hub, events that have ended."""
        broadcast = self._channels.get(channel)
        if broadcast is None:
            broadcast = Broadcast[Frame | FrameRefusal]()
            if self._closed:
                broadcast.close()
            else:
                self._channels[channel] = broadcast
        return broadcast.listen()

    def deliver(self, frame: Frame | FrameRefusal) -> int:
        """Give `frame`, or its refusal, to its channel's readers, and to every bus bridged into. Returns how many readers there were."""
        for bus in self._bridged:
            bus.deliver(frame if frame.scope is None else _unscoped(frame))
        broadcast = self._channels.get(frame.channel)
        return 0 if broadcast is None else broadcast.deliver(frame)

    def close(self) -> None:
        """End the frames of every reader, and of every later one."""
        self._closed = True
        for broadcast in self._channels.values():
            broadcast.close()
        self._channels.clear()
        self._bridged.clear()


@final
class PendingReply:
    """A reply a request awaits. Held with `with`: leaving stops the wait.

    The transport then names the reply no more, and one that comes anyway
    reaches nobody. A task cancelled while it waits leaves the same way.
    """

    def __init__(self, reply: asyncio.Future[Frame | FrameRefusal | None], forget: Callable[[], None]) -> None:
        self._reply = reply
        self._forget = forget

    async def frame(self) -> Frame | FrameRefusal | None:
        """The reply, or its refusal. Nothing when the transport closed before one came."""
        return await self._reply

    def __enter__(self) -> Self:
        return self

    def __exit__(self, kind: type[BaseException] | None, error: BaseException | None, trace: TracebackType | None) -> None:
        self._forget()


@final
@dataclass(frozen=True, slots=True)
class _Awaited:
    channels: frozenset[str]
    reply: asyncio.Future[Frame | FrameRefusal | None]


@final
class ReplyRouter:
    """The replies a transport's requests still await.

    A reply is handed, by its correlation id, to the one request that awaits
    it, so no amount of other traffic can cost a request its reply; so is the
    refusal of a reply that carries one. And the ids here are what a wire
    transport names when it opens a stream, so a reply published while the
    stream was down is sent again.
    """

    def __init__(self) -> None:
        self._awaited: dict[str, _Awaited] = {}
        self._closed = False

    def track(self, correlation_id: str, reply_channels: Collection[str]) -> PendingReply:
        """Await the reply to `correlation_id` on one of `reply_channels`."""
        reply: asyncio.Future[Frame | FrameRefusal | None] = asyncio.get_running_loop().create_future()
        if self._closed:
            reply.set_result(None)
        else:
            self._awaited[correlation_id] = _Awaited(frozenset(reply_channels), reply)

        def forget() -> None:
            awaited = self._awaited.get(correlation_id)
            if awaited is not None and awaited.reply is reply:
                del self._awaited[correlation_id]

        return PendingReply(reply, forget)

    def route(self, frame: Frame | FrameRefusal) -> None:
        """Hand `frame`, or its refusal, to the request that awaits it, if one does."""
        if frame.correlation_id is None:
            return
        awaited = self._awaited.get(frame.correlation_id)
        if awaited is None or frame.channel not in awaited.channels:
            return
        del self._awaited[frame.correlation_id]
        if not awaited.reply.done():
            awaited.reply.set_result(frame)

    def awaited(self) -> list[str]:
        """The correlation ids still awaited, in name order."""
        return sorted(self._awaited)

    def close(self) -> None:
        """End every wait: each request still pending learns that no reply will come."""
        self._closed = True
        for awaited in self._awaited.values():
            if not awaited.reply.done():
                awaited.reply.set_result(None)
        self._awaited.clear()


@final
class ResourceHold:
    """One hold on a resource's scope. Let go by `release`, or by leaving a `with`. Letting go twice is letting go once."""

    def __init__(self, release: Callable[[], None]) -> None:
        self._release: Callable[[], None] | None = release

    def release(self) -> None:
        """Let go of the hold."""
        release, self._release = self._release, None
        if release is not None:
            release()

    def __enter__(self) -> Self:
        return self

    def __exit__(self, kind: type[BaseException] | None, error: BaseException | None, trace: TracebackType | None) -> None:
        self.release()


class Transport(Protocol):
    """The bus, over whatever carries it."""

    @property
    def base_url(self) -> str:
        """What the transport speaks to: an origin over HTTP, a name for one with no wire."""
        ...

    async def emit(
        self,
        channel: str,
        payload: Mapping[str, JsonValue],
        *,
        scope: ResourceId | None = None,
        correlation_id: str | None = None,
    ) -> int | None:
        """Send one frame.

        Returns when it has been accepted, with the number of subscribers it
        reached, or with nothing when there is no count: an absent count is
        never a zero. `scope` makes it a broadcast on that resource's scope.
        Raises `TransportError` when it is refused, or never answered.
        """
        ...

    def frames(self, channel: str) -> Events[Frame | FrameRefusal]:
        """The frames delivered on `channel` from now on, each a frame or, in place of one it refused, its refusal.

        Raises `BusRequestError`, as `bus.unsubscribed`, for a channel this
        transport can never deliver.
        """
        ...

    def is_subscribed(self, channel: str) -> bool:
        """Whether the transport's stream delivers `channel` with no scope held: whether a reply published there can reach this client."""
        ...

    def subscribe_to_resource(self, resource_id: ResourceId) -> ResourceHold:
        """Take one hold on a resource's scope. The scope is on the stream from its first hold to its last release."""
        ...

    @property
    def state(self) -> Watched[ConnectionState]:
        """The connection's state: what it is, and what it becomes."""
        ...

    def failures(self) -> Events[TransportError]:
        """The failures the transport meets.

        Everything a server refused, every request never answered, and every
        line its stream carried that names no reader: one whose channel or
        scope cannot be read. Its first reader is given first the latest
        `ERRORS_KEPT_FOR_FIRST_READER_COUNT` met before it came, in the order
        they were met, the oldest beyond them dropped; every later one, what
        is met from then on. They end when the transport closes, and what is
        still kept then is dropped: a reader that comes after is given
        nothing.
        """
        ...

    def bridge_into(self, bus: FrameSink) -> None:
        """Publish into `bus` every frame this transport delivers, and every refusal. The bus is its client's; a transport makes none."""
        ...

    def track_reply(self, correlation_id: str, reply_channels: Collection[str]) -> PendingReply:
        """Await the reply to `correlation_id` on one of `reply_channels`.

        A request calls this before it emits, so its reply cannot arrive
        unawaited.
        """
        ...

    async def close(self) -> None:
        """Stop: the state becomes `closed`, every reader's events end, and every request still pending fails as closed.

        Closing twice is closing once.
        """
        ...


# ── Content ─────────────────────────────────────────────────────────────


def byte_source_of(data: bytes) -> ProducedBytes:
    """Bytes held whole, as an upload takes them: each opening gives all of them, and their length is stated."""

    async def opened() -> AsyncGenerator[bytes]:
        yield data

    return ProducedBytes(open=opened, length=len(data))


@final
class Upload[T]:
    """An upload. Awaited, it gives what the knowledge base answered it; iterated, what it reports as it goes, ending when it has ended.

    It begins when it is first awaited or iterated, and each is done once.
    Iterated, it reports `started` with its size before any bytes are sent,
    `progress` as they are sent, and `finished` with the resource they are of,
    once the knowledge base has answered. Its size is the length of all its
    files together, and it states none when the source of one states none;
    `progress` counts the bytes of them all. An upload that fails raises to
    its awaiter, and its reports end without `finished`. Its caller abandons
    it by cancelling the task that awaits it or reads its reports: nothing
    more is sent, and nothing is reported.
    """

    def __init__(
        self, start: Callable[[Callable[[UploadProgress], None]], "asyncio.Task[T]"], resource_of: Callable[[T], ResourceId]
    ) -> None:
        """`start` begins the upload, given where it reports. `resource_of` says which resource an answer to it is of."""
        self._start = start
        self._resource_of = resource_of
        self._sending: asyncio.Task[T] | None = None
        self._reports: asyncio.Queue[UploadProgress | None] = asyncio.Queue()
        self._awaited = False
        self._iterated = False

    def _begun(self) -> "asyncio.Task[T]":
        if self._sending is None:
            self._sending = self._start(self._reports.put_nowait)
            self._sending.add_done_callback(self._ended)
        return self._sending

    def _ended(self, sending: "asyncio.Task[T]") -> None:
        # What it reported before it ended has been queued, and it reports no more but that it finished.
        # Its failure is its awaiter's to hear. Read here, it is not also said to be unheard.
        if not sending.cancelled() and sending.exception() is None:
            self._reports.put_nowait(UploadProgressFinished(phase="finished", resource_id=self._resource_of(sending.result())))
        self._reports.put_nowait(None)

    async def _outcome(self) -> T:
        return await self._begun()

    def __await__(self) -> Generator[object, None, T]:
        if self._awaited:
            raise RuntimeError("an upload is awaited once")
        self._awaited = True
        return self._outcome().__await__()

    def __aiter__(self) -> AsyncIterator[UploadProgress]:
        if self._iterated:
            raise RuntimeError("an upload's progress is read once")
        self._iterated = True
        return self

    async def __anext__(self) -> UploadProgress:
        sending = self._begun()
        try:
            progress = await self._reports.get()
        except asyncio.CancelledError:
            sending.cancel()
            raise
        if progress is None:
            # Left for a later read, which ends the same way.
            self._reports.put_nowait(None)
            raise StopAsyncIteration
        return progress


class ContentTransport(Protocol):
    """Bytes, which never ride the bus, and what is read beside them.

    That is a resource's description as linked data and its annotations, and a
    conversation and its runs.
    """

    def put_binary(self, request: PutBinaryRequest) -> Upload[CreateResourceResponse]:
        """Upload `request`'s bytes, and those of its further files, as a new resource."""
        ...

    def put_representation(self, resource_id: ResourceId, request: PutRepresentationRequest) -> Upload[AddRepresentationResponse]:
        """Upload `request`'s bytes as one more file of a resource."""
        ...

    def put_anchored_text(self, resource_id: ResourceId, request: PutAnchoredTextRequest) -> Upload[AddRepresentationResponse]:
        """Upload `request`'s bytes as a resource's anchored text, in place of the one it `replaces`."""
        ...

    def put_message(self, conversation_id: ConversationId, turn_id: TurnId, request: PutMessageRequest) -> Upload[CreateResourceResponse]:
        """Upload a message as a turn of a conversation: the two ids name the upload, so one sent again is the same turn."""
        ...

    def put_given_text(self, request: PutGivenTextRequest) -> Upload[CreateResourceResponse]:
        """Upload a text a model is given beside a conversation. The same text is one resource, whoever sends it."""
        ...

    async def get_binary(self, resource_id: ResourceId, checksum: str | None = None) -> ResourceRepresentation:
        """A resource's bytes, unchanged, with their media type: its display's, or those of its representation that has `checksum`."""
        ...

    async def get_binary_stream(self, resource_id: ResourceId, checksum: str | None = None) -> ResourceRepresentationStream:
        """The same, as a stream, read once: its holder closes it, as `async with aclosing(rep.stream)` does."""
        ...

    async def get_anchored_text(self, resource_id: ResourceId) -> AnchoredTextAnswer:
        """A resource's anchored text, unpacked: the one read from its display's present bytes, or why there is none."""
        ...

    async def get_resource_graph(self, resource_id: ResourceId) -> GetResourceResponse:
        """A resource's description: itself, its annotations and the references to it."""
        ...

    async def get_annotations(self, resource_id: ResourceId) -> GetAnnotationsResponse:
        """A resource's annotations, with the principals they mention named, and how many there are."""
        ...

    async def get_conversation(self, conversation_id: ConversationId) -> Conversation:
        """A conversation: its turns, and the runs of models over it."""
        ...

    async def get_conversation_run(self, conversation_id: ConversationId, run_id: RunId) -> ConversationRunDetail:
        """One run over a conversation, with each tool it called and what came of the call."""
        ...


# ── The gateway's own operations ────────────────────────────────────────


class GatewayOperations(Protocol):
    """What a gateway answers for itself. A transport with no gateway behind it does not offer it."""

    async def get_current_user(self) -> UserResponse:
        """Who the gateway says this token is."""
        ...

    async def get_media_url(self, resource_id: ResourceId, checksum: str) -> MediaUrl:
        """An address that opens one file of a resource by itself, the one that has `checksum`, and how long it is good for."""
        ...

    async def get_protected_resource_metadata(self) -> ProtectedResourceMetadata:
        """Which issuer the knowledge base trusts (RFC 9728). Public: read before any token exists."""
        ...

    async def health_check(self) -> HealthResponse:
        """Whether the gateway is serving."""
        ...

    async def get_status(self) -> StatusResponse:
        """What the gateway is, and who it takes its caller to be."""
        ...
