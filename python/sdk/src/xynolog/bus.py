"""A client of a knowledge base's bus, over any `Transport`: emit, read, and request.

**By type** (`Bus`), a channel is one of `xynolog.channels`' constants and a
payload is that channel's own, so a type checker refuses a wrong payload for a
channel, gives a frame its payload's type, and gives a request its
operation's reply:

    bus = Bus(transport, timing)
    await bus.emit(BECKON_FOCUS, BeckonFocusEvent(resource_id=resource, annotation_id=annotation))
    async for heard in bus.frames(BECKON_FOCUS): ...        # a Delivered, its payload that channel's, or a FrameRefusal
    async with bus.frames(MARK_ADDED, resource) as added: ...  # a resource's channel, read for it
    created = await bus.request(MARK_CREATE_REQUEST, command)  # within timing's bus_request_timeout_ms

A frame the transport refused, and one whose payload is not its channel's, is
told its reader, in its place, as a `FrameRefusal`, and the frames after it
follow.

**By name** (`request`, and the transport's own `emit` and `frames`), a
channel is the registry's name and a payload a JSON object: for what relays
frames it does not read, or is told its channels at run time.

A request (`protocol/contract/TRANSPORT-CONTRACT.md` § Requests) is one emit that
carries a correlation id of this client's making
beside its payload, answered on its operation's result channel or its failure
channel. It is not sent before the stream that carries its reply is open. Its
id is tracked until it settles, so a reply published while the stream was down
is sent again. And it settles once: with its result, with a failure under this
vocabulary's code, or as a timeout.

A service answers a request it read with `Bus.answer`: on the operation's
result channel, or its failure channel, under the request's correlation id.

A caller abandons a request by cancelling the task that awaits it. What was
sent stays sent, the reply stops being tracked, and one that comes anyway
reaches nobody. Cancelled while it waits for the stream, it sends nothing.
"""

import asyncio
import uuid
from collections.abc import Awaitable, Callable, Mapping
from types import TracebackType
from typing import Final, Self, final, overload

from pydantic import JsonValue, TypeAdapter, ValidationError

from xynolog import telemetry
from xynolog.channel import AnyChannel, AnyOperation, Channel, Operation, ScopedChannel
from xynolog.channels import CHANNEL_FACTS, USER_FIELD
from xynolog.errors import BusRequestError, TransportError
from xynolog.events import Events
from xynolog.identifiers import ResourceId, UserId
from xynolog.model import WireModel, written
from xynolog.required import decoded_as, said, within
from xynolog.timing import ClientTiming
from xynolog.transport import ConnectionState, Frame, ResourceHold, Transport
from xynolog.types import CommandError, Delivered, Fault, FrameRefusal
from xynolog.watched import NeverReached, reached

__all__ = ["Bus", "Heard", "Typed", "decoded", "heard", "reply_channels_for", "request"]

_FAILURE: Final = TypeAdapter[dict[str, JsonValue]](dict[str, JsonValue])


def reply_channels_for(*operations: AnyOperation) -> tuple[str, ...]:
    """The result and failure channels of `operations`, each once.

    What a process that awaits only those operations names as its transport's
    channels: it hears its replies and nothing else.
    """
    replies: dict[str, None] = {}
    for operation in operations:
        replies[operation.result.name] = None
        replies[operation.failure.name] = None
    return tuple(replies)


def _settled(state: ConnectionState) -> bool:
    return state in ("open", "closed")


async def request(
    transport: Transport,
    operation: AnyOperation,
    payload: Mapping[str, JsonValue],
    *,
    timeout_ms: int,
) -> Mapping[str, JsonValue]:
    """Send `payload` as the request of `operation`, and wait for its reply, all within `timeout_ms` of the call.

    The deadline covers the wait for the stream to open, the emit with its
    retries and the waits between them, and the wait for the reply; when it
    falls due, what is still in flight is given up.

    Returns the payload of the reply on the operation's result channel.
    Raises `BusRequestError` when it is answered with a failure, when no
    reply comes in time, when the transport is closed, and when the
    transport's stream does not carry the operation's replies; and
    `TransportError` when the emit itself is refused, and when the failure
    it is answered with is not its channel's.
    """
    return (await _result_of(transport, operation, payload, timeout_ms)).payload


async def _result_of(transport: Transport, operation: AnyOperation, payload: Mapping[str, JsonValue], timeout_ms: int) -> Frame:
    """A request, as far as its result: the frame that answers it on its operation's result channel. A failure is the request's error."""
    asked, result, failure = operation.request.name, operation.result.name, operation.failure.name
    for channel in (result, failure):
        if not transport.is_subscribed(channel):
            raise BusRequestError(
                "bus.unsubscribed",
                f"Transport is not subscribed to reply channel {channel}: a reply to {asked} can never arrive. "
                "Add this operation's reply channels to the transport's channels.",
            )

    # One deadline, taken at the call, over the whole request: the wait for
    # the stream, the emit with its retries and the waits between them, and
    # the wait for the reply. What is in flight when it falls due is given up.
    due = asyncio.timeout_at(asyncio.get_running_loop().time() + timeout_ms / 1000)
    try:
        async with due:
            # No request before its reply can arrive: wait for the stream to
            # be open. Only `open` delivers. A closed bus fails at once, and
            # does not spend the deadline.
            try:
                state = await reached(transport.state, _settled)
            except NeverReached:
                # A state that will change no more, and is not open, will not deliver.
                state = "closed"
            if state != "open":
                raise BusRequestError("bus.closed", f"Bus closed before emit on {asked}")

            # Tracked before the emit, so a stream opened while the emit is in
            # flight already names the reply.
            correlation_id = str(uuid.uuid4())
            with transport.track_reply(correlation_id, (result, failure)) as pending:
                await transport.emit(asked, payload, correlation_id=correlation_id)
                reply = await pending.frame()
    except TimeoutError:
        # Only this request's own deadline times it out.
        if not due.expired():
            raise
        raise BusRequestError("bus.timeout", f"Bus request timed out after {timeout_ms}ms on {result}") from None

    if reply is None:
        raise BusRequestError("bus.closed", f"Bus closed before a reply on {result}")
    if isinstance(reply, FrameRefusal):
        raise TransportError("error", _not_its_channels(reply))
    if reply.channel == result:
        return reply
    raise _answered(operation.failure, reply.payload)


def _not_its_channels(refusal: FrameRefusal) -> str:
    """What is said of a frame refused in place of its channel's: its first fault, in the words every SDK says one in."""
    return f"a frame on {refusal.channel} is not that channel's: {said(Fault(member=refusal.member, reason=refusal.reason))}"


def _answered(channel: AnyChannel, failure: Mapping[str, JsonValue]) -> BusRequestError | TransportError:
    """The failure a request was answered with on `channel`, its operation's failure channel.

    A failure is held to its channel's shape before it is read, as a result
    is: one with a fault is refused, naming the fault. A failure the shape
    passes is a `BusRequestError` in its own words, under the code its own
    code becomes, and carries the failure as read: a code the shape does
    not recognize is read as absent. Every failure is a `CommandError`, and
    is read as one for its words and its code.
    """
    answered = decoded_as(channel.payload, _unstamped(channel, failure), _answered_with)
    if isinstance(answered, Fault):
        return TransportError("error", f"a payload on {channel.name} is not that channel's: {said(answered)}")
    return answered


def _answered_with(failure: JsonValue) -> BusRequestError:
    """A peer's `failure`, as read, in its own words. Raises `ValidationError` for one that is no `CommandError`."""
    return BusRequestError.answered(CommandError.model_validate(failure), _FAILURE.validate_python(failure))


# ── By type ─────────────────────────────────────────────────────────────


def _unstamped(channel: AnyChannel, payload: Mapping[str, JsonValue]) -> dict[str, JsonValue]:
    """`payload` without what the gateway stamped on it that `channel`'s payload does not declare.

    What the gateway stamps on a payload (a member whose name begins `_`) is
    the bus's, not the payload's: one that is not of the channel's `stamps` is
    left out before the payload is held to its shape and read.
    """
    stamps = CHANNEL_FACTS[channel.name].stamps
    return {name: value for name, value in payload.items() if not name.startswith("_") or name in stamps}


@overload
def decoded[P: WireModel](channel: Channel[P] | ScopedChannel[P, WireModel], payload: Mapping[str, JsonValue]) -> P | Fault: ...


@overload
def decoded(channel: AnyChannel, payload: Mapping[str, JsonValue]) -> WireModel | Fault: ...


def decoded(channel: AnyChannel, payload: Mapping[str, JsonValue]) -> WireModel | Fault:
    """A payload as `channel` types it, without the stamps it does not declare, as a typed read of `channel` reads it.

    The payload is held to its channel's shape first, so a member that holds
    a text the shape does not recognize is read as absent. A channel by name
    (`xynolog.channels.CHANNELS`) types it as one of the protocol's shapes.
    One that is not that channel's is its first fault.
    """
    return decoded_as(channel.payload, _unstamped(channel, payload), channel.decode)


type Heard[P: WireModel] = Delivered[P] | FrameRefusal
"""What a typed read gives for each frame. A `match` over one names both."""


def _read[P: WireModel](channel: Channel[P] | ScopedChannel[P, WireModel], frame: Frame) -> Delivered[P] | Fault:
    """`frame`, its payload as `decoded` reads it; or the first fault of a payload that is not that channel's."""
    payload = decoded(channel, frame.payload)
    if isinstance(payload, Fault):
        return payload
    stamped = frame.payload.get(USER_FIELD)
    return Delivered(
        payload=payload,
        correlation_id=frame.correlation_id,
        scope=frame.scope,
        user_id=UserId.parse(stamped) if isinstance(stamped, str) else None,
        trace=frame.trace,
    )


def heard[P: WireModel](channel: Channel[P] | ScopedChannel[P, WireModel], carried: Frame | FrameRefusal) -> Heard[P]:
    """What a typed read of `channel` gives for what its transport carried.

    A frame, its payload as `channel` types it; the refusal of one whose
    payload is not that channel's, its fault named within `payload`; and
    the transport's refusal of a frame, as it is. A program that reads
    several channels as one stream, in the order they were delivered (a
    transport's `bridge_into`), reads each frame as its channel's with it.

    Raises `TransportError`, coded `error`, for what was carried on another
    channel: a typed read of `channel` is never given it.
    """
    if carried.channel != channel.name:
        raise TransportError("error", f"a frame on {carried.channel} read as one on {channel.name}")
    if isinstance(carried, FrameRefusal):
        return carried
    read = _read(channel, carried)
    if isinstance(read, Fault):
        fault = within(read, "payload")
        return FrameRefusal(
            channel=channel.name,
            member=fault.member,
            reason=fault.reason,
            payload=dict(carried.payload),
            scope=carried.scope,
            correlation_id=carried.correlation_id,
        )
    return read


@final
class Typed[P: WireModel]:
    """One channel's frames from now on, each with its payload decoded.

    Iterated (`async for`), and can be held with `async with`, which stops
    listening on the way out. A frame its transport refused, and one whose
    payload is not the channel's, is told the reader in its place, as a
    `FrameRefusal`, and the frames after it follow.

    Read for a `resource`, it gives that resource's frames and no other's,
    and `hold`, its hold on that resource's scope, is let go when it stops
    listening.
    """

    def __init__(
        self,
        channel: Channel[P] | ScopedChannel[P, WireModel],
        frames: Events[Frame | FrameRefusal],
        *,
        resource: ResourceId | None = None,
        hold: ResourceHold | None = None,
    ) -> None:
        self._channel: Final = channel
        self._frames: Final = frames
        self._resource: Final = resource
        self._hold: Final = hold

    def __aiter__(self) -> Self:
        return self

    async def __anext__(self) -> Heard[P]:
        while True:
            carried = await anext(self._frames)
            if self._resource is not None and carried.scope != self._resource:
                # A stream carries every scope it holds on the one channel, and another reader may hold another resource's.
                continue
            return heard(self._channel, carried)

    async def aclose(self) -> None:
        """Stop listening, and let go of the scope it held."""
        await self._frames.aclose()
        if self._hold is not None:
            self._hold.release()

    async def __aenter__(self) -> Self:
        return self

    async def __aexit__(self, kind: type[BaseException] | None, error: BaseException | None, trace: TracebackType | None) -> None:
        await self.aclose()


@final
class Bus:
    """The bus over `transport`, typed by channel. See the module's documentation.

    A request waits `timing`'s `bus_request_timeout_ms` unless it states a deadline of its own.
    """

    def __init__(self, transport: Transport, timing: ClientTiming) -> None:
        self._transport: Final = transport
        self._timeout_ms: Final = timing.bus_request_timeout_ms

    async def emit[P: WireModel](
        self, channel: Channel[P], payload: P, *, scope: ResourceId | None = None, correlation_id: str | None = None
    ) -> int | None:
        """Send one frame on `channel`. How many subscribers the gateway reached, or nothing when it kept no count."""
        return await self._transport.emit(channel.name, channel.encode(payload), scope=scope, correlation_id=correlation_id)

    @overload
    def frames[P: WireModel](self, channel: Channel[P]) -> Typed[P]: ...

    @overload
    def frames[P: WireModel](self, channel: ScopedChannel[P, WireModel], resource: ResourceId) -> Typed[P]: ...

    def frames[P: WireModel](self, channel: Channel[P] | ScopedChannel[P, WireModel], resource: ResourceId | None = None) -> Typed[P]:
        """The frames delivered on `channel` from now on. Refused, as `bus.unsubscribed`, for a channel this transport can never deliver.

        A channel a resource's scope carries is read for a `resource`: the
        read holds that resource's scope until it stops listening, and is
        given that resource's frames and no other's. Named with no resource,
        it does not type-check, and raises: nothing would be delivered to it.
        """
        if isinstance(channel, ScopedChannel):
            if resource is None:
                raise TypeError(
                    f"{channel.name} is delivered on a resource's scope, so a read of it names the resource: frames(channel, resource)"
                )
            frames = self._transport.frames(channel.name)
            return Typed(channel, frames, resource=resource, hold=self._transport.subscribe_to_resource(resource))
        if resource is not None:
            raise TypeError(f"{channel.name} is no resource's channel: frames(channel)")
        return Typed(channel, self._transport.frames(channel.name))

    async def request[Q: WireModel, R: WireModel, F: WireModel](
        self, operation: Operation[Q, R, F], payload: Q, *, timeout_ms: int | None = None
    ) -> R:
        """Send `payload` as the request of `operation`, and wait for its result, all within `timeout_ms` of the call.

        Left out, `timeout_ms` is the bus's: its timing's `bus_request_timeout_ms`.

        Raises as `request` does, and `TransportError` when the result that
        came is not the operation's.
        """
        return (await answer_of(self._transport, operation, payload, self._timeout_ms if timeout_ms is None else timeout_ms)).payload

    async def answer[Q: WireModel, R: WireModel, F: WireModel](
        self, operation: Operation[Q, R, F], asked: Heard[Q], handle: Callable[[Delivered[Q]], Awaitable[R | CommandError]]
    ) -> None:
        """Answer one request of `operation`, as `frames(operation.request)` or `heard` read it, under its correlation id.

        A request delivered as its channel's is handed to `handle`, in the
        trace it was sent under. What `handle` answers with is sent on the
        operation's result channel. A `CommandError` it answers with is sent
        on the failure channel as it is, and an exception it raises as a
        `CommandError` whose `message` is the exception's, and nothing else of
        it. A failure states again, beside the error, the operation's
        `failure_names` as the request states them.

        A refusal in place of a request is never handed to `handle`. It is
        answered on the failure channel, `a frame on <channel> is not that
        channel's: ` and its first fault, beside the failure's names as the
        refused payload states them, when it carries a correlation id and
        that payload states each as the failure allows it. Otherwise nobody
        can be told, and it is not answered.

        What is sent carries the request's correlation id, and none when it
        carried none. Raises what the emit raises, a refusal's answer
        included.
        """
        match asked:
            case FrameRefusal():
                stated: Mapping[str, JsonValue] = asked.payload if isinstance(asked.payload, dict) else {}
                if asked.correlation_id is None or any(name not in stated for name in operation.failure_names):
                    return
                try:
                    failure = _failure_of(operation, stated, CommandError(message=_not_its_channels(asked)))
                except ValidationError:
                    return
                await self.emit(operation.failure, failure, correlation_id=asked.correlation_id)
            case Delivered():
                with telemetry.continuing(asked.trace):
                    try:
                        answered = await handle(asked)
                    except Exception as raised:
                        answered = CommandError(message=str(raised))
                    if isinstance(answered, CommandError):
                        failure = _failure_of(operation, operation.request.encode(asked.payload), answered)
                        await self.emit(operation.failure, failure, correlation_id=asked.correlation_id)
                    else:
                        await self.emit(operation.result, answered, correlation_id=asked.correlation_id)


def _failure_of[Q: WireModel, R: WireModel, F: WireModel](
    operation: Operation[Q, R, F], request: Mapping[str, JsonValue], error: CommandError
) -> F:
    """`error` as a payload of `operation`'s failure, with its `failure_names` as `request` states them.

    Raises `ValidationError` when `request` does not state one as the failure allows it.
    """
    return operation.failure.decode({**{name: request[name] for name in operation.failure_names}, **written(error)})


async def answer_of[Q: WireModel, R: WireModel, F: WireModel](
    transport: Transport, operation: Operation[Q, R, F], payload: Q, timeout_ms: int
) -> Delivered[R]:
    """A request by type, as far as the frame that answers it on its result channel: its payload, and what came beside it.

    The package's own, and no part of what this module offers: it is not in
    `__all__`. A worker's claim reads the trace its reply arrived in. Raises
    as `request` does, and `TransportError` when the result that came is not
    the operation's.
    """
    reply = await _result_of(transport, operation, operation.request.encode(payload), timeout_ms)
    read = _read(operation.result, reply)
    if isinstance(read, Fault):
        raise TransportError("error", f"a payload on {operation.result.name} is not that channel's: {said(read)}")
    return read
