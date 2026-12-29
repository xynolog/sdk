"""The client's surface against `protocol/specs/src/client/surface.json`.

Every method the table lists is called as each of its cases states, and what
the call did first is held to the row. The calls are surface_calls.py's,
generated from the table: a method this SDK lacks, or takes otherwise than the
table says, fails the type checkers.

What a method does first is one of: a request of a bus operation, a frame sent
over the wire, a frame published on the client's own bus, a call of the
content transport, a call of the gateway, or reading a channel of the client's
own bus. What a client makes for itself, an id or a key, a case states as
`{"$fresh": name}` (`Made`). A call that is awaited is driven on a task of its own, and what it
resolves with is not this test's to judge: a case holds what the call did, not
what it was answered.
"""

import asyncio
from collections.abc import Callable, Mapping
from typing import Final, final

import pytest
import xynolog_protocol_data
from aio import run, soon
from checkout import PROTOCOL
from json_values import JsonObject
from pydantic import JsonValue
from surface_arguments import Args, Client
from surface_calls import CALLS, EVENTS
from xynolog_protocol_data import (
    ClientSurfaceCasesItem,
    ClientSurfaceContent,
    ClientSurfaceEmit,
    ClientSurfaceGateway,
    ClientSurfaceItemVia,
    ClientSurfaceLocal,
    ClientSurfaceMethodsItem,
    ClientSurfaceObserves,
    ClientSurfaceRequest,
    ClientSurfaceThenItem,
    ClientSurfaceThenItemContent,
    ClientSurfaceThenItemRequest,
)

from xynolog.channels import BRIDGED_CHANNELS
from xynolog.claims import JOB_CLAIM_CHANNELS
from xynolog.client import XynologClient
from xynolog.identifiers import ResourceId
from xynolog.model import written
from xynolog.testing import (
    ContentCall,
    FaultyTransport,
    GetAnchoredText,
    GetAnnotations,
    GetBinary,
    GetBinaryStream,
    GetConversation,
    GetConversationRun,
    GetResourceGraph,
    InMemoryContent,
    PutAnchoredText,
    PutBinary,
    PutGivenText,
    PutMessage,
    PutRepresentation,
    StubGateway,
)
from xynolog.timing import ClientTiming
from xynolog.transport import Frame
from xynolog.types import PutAnchoredTextRequest, PutMessageRequest, PutRepresentationRequest

TABLE: Final = xynolog_protocol_data.client_surface(PROTOCOL)
FIXTURES: Final[Mapping[str, JsonValue]] = TABLE.fixtures.model_dump(mode="json", by_alias=True)
"""Each fixture of the table, by its name."""


def resolved(value: JsonValue) -> JsonValue:
    """`value` with each `{"$fixture": name}` replaced by the table's fixture."""
    if isinstance(value, list):
        return [resolved(item) for item in value]
    if not isinstance(value, dict):
        return value
    named = value.get("$fixture")
    if isinstance(named, str) and len(value) == 1:
        assert named in FIXTURES, f"the table has no fixture {named}"
        return FIXTURES[named]
    return {key: resolved(item) for key, item in value.items()}


@final
class Made:
    """The values the client makes for itself in one case, each by the name the case states it by.

    A name stands for one value in a case. Two names, and two cases, are never
    given the same.
    """

    def __init__(self, ever: set[str]) -> None:
        self._ever: Final = ever
        """Every value any case was given."""
        self._named: Final[dict[str, str]] = {}

    def read_in(self, stated: JsonValue, sent: JsonValue, why: str) -> JsonValue:
        """`stated` with each fresh value of it replaced by the one `sent` has in its place, once that is held to be one."""
        if isinstance(stated, list):
            beside = sent if isinstance(sent, list) else []
            return [self.read_in(item, beside[at] if at < len(beside) else None, why) for at, item in enumerate(stated)]
        if not isinstance(stated, dict):
            return stated
        name = stated.get("$fresh")
        if isinstance(name, str) and len(stated) == 1:
            return self._fresh(name, sent, why)
        within = sent if isinstance(sent, dict) else {}
        return {key: self.read_in(item, within.get(key), why) for key, item in stated.items()}

    def _fresh(self, name: str, sent: JsonValue, why: str) -> str:
        assert isinstance(sent, str), f"{why}: no {name} was made: {sent!r}"
        assert sent, f"{why}: the {name} that was made is empty"
        if name not in self._named:
            assert sent not in self._ever, f"{why}: the {name} {sent} was made before"
            self._ever.add(sent)
            self._named[name] = sent
        return self._named[name]

    def same(self, sent: JsonValue, stated: JsonValue, why: str) -> None:
        """Hold `sent` to what the case states."""
        assert numbers(sent) == numbers(self.read_in(stated, sent, why)), why


@pytest.fixture(scope="module")
def ever_made() -> set[str]:
    """Every value a client made for itself in any case."""
    return set()


def numbers(value: JsonValue) -> JsonValue:
    """`value` with every number as the number it is, however it was written: `200` and `200.0` are one JSON number."""
    if isinstance(value, bool):
        return value
    if isinstance(value, int | float):
        return float(value)
    if isinstance(value, list):
        return [numbers(item) for item in value]
    if isinstance(value, dict):
        return {key: numbers(item) for key, item in value.items()}
    return value


def file_given(request: PutRepresentationRequest, data: bytes) -> JsonObject:
    """A file beside a resource's display, as the table states what an upload was given of it."""
    given: JsonObject = {"content": data.decode(), "format": request.format, "rel": request.rel, "storageUri": request.storage_uri}
    if request.language is not None:
        given["language"] = request.language
    if request.instrument is not None:
        given["instrument"] = [written(thing) for thing in request.instrument]
    return given


def text_given(request: PutAnchoredTextRequest, data: bytes) -> JsonObject:
    """A resource's anchored text, as the table states what an upload was given of it."""
    given: JsonObject = {"content": data.decode(), "contentChecksum": request.content_checksum}
    if request.replaces is not None:
        given["replaces"] = request.replaces
    if request.job_id is not None:
        given["jobId"] = request.job_id
    if request.attempt is not None:
        given["attempt"] = request.attempt
    if request.language is not None:
        given["language"] = request.language
    if request.instrument is not None:
        given["instrument"] = [written(thing) for thing in request.instrument]
    return given


def message_given(request: PutMessageRequest, data: bytes) -> JsonObject:
    """A turn's message, as the table states what an upload was given of it."""
    given: JsonObject = {"name": request.name, "content": data.decode(), "format": request.format}
    if request.prior_turn_id is not None:
        given["priorTurnId"] = request.prior_turn_id
    if request.run_id is not None:
        given["runId"] = request.run_id
    if request.instrument is not None:
        given["instrument"] = [written(thing) for thing in request.instrument]
    return given


def bytes_asked(resource_id: ResourceId, checksum: str | None) -> JsonObject:
    """What a read of a resource's bytes was given, as the table states it."""
    return {"resourceId": resource_id} if checksum is None else {"resourceId": resource_id, "checksum": checksum}


def content_call(call: ContentCall) -> tuple[str, JsonObject]:
    """A call of the content transport, as the table names it and states what it was given."""
    match call:
        case PutBinary(request=request, data=data, representations=further):
            given: JsonObject = {
                "name": request.name,
                "content": data.decode(),
                "format": request.format,
                "storageUri": request.storage_uri,
            }
            if request.instrument is not None:
                given["instrument"] = [written(thing) for thing in request.instrument]
            if request.clone_token is not None:
                given["cloneToken"] = request.clone_token
            if request.representations is not None:
                given["representations"] = [file_given(file, its) for file, its in zip(request.representations, further, strict=True)]
            return "putBinary", given
        case PutRepresentation(resource_id=resource_id, request=file, data=data):
            return "putRepresentation", {"resourceId": resource_id, **file_given(file, data)}
        case PutAnchoredText(resource_id=resource_id, request=anchored, data=data):
            return "putAnchoredText", {"resourceId": resource_id, **text_given(anchored, data)}
        case PutMessage(conversation_id=conversation_id, turn_id=turn_id, request=message, data=data):
            return "putMessage", {"conversationId": conversation_id, "turnId": turn_id, **message_given(message, data)}
        case PutGivenText(request=text, data=data):
            return "putGivenText", {"madeAs": text.made_as, "content": data.decode()}
        case GetBinary(resource_id=resource_id, checksum=checksum):
            return "getBinary", bytes_asked(resource_id, checksum)
        case GetBinaryStream(resource_id=resource_id, checksum=checksum):
            return "getBinaryStream", bytes_asked(resource_id, checksum)
        case GetAnchoredText(resource_id=resource_id):
            return "getAnchoredText", {"resourceId": resource_id}
        case GetResourceGraph(resource_id=resource_id):
            return "getResourceGraph", {"resourceId": resource_id}
        case GetAnnotations(resource_id=resource_id):
            return "getAnnotations", {"resourceId": resource_id}
        case GetConversation(conversation_id=conversation_id):
            return "getConversation", {"conversationId": conversation_id}
        case GetConversationRun(conversation_id=conversation_id, run_id=run_id):
            return "getConversationRun", {"conversationId": conversation_id, "runId": run_id}


GATEWAY: Final = {
    "get_current_user": "getCurrentUser",
    "get_media_url": "getMediaUrl",
    "get_protected_resource_metadata": "getProtectedResourceMetadata",
    "health_check": "healthCheck",
    "get_status": "getStatus",
}
"""The gateway's own operations, as the table names each."""


def gateway_call(call: str) -> tuple[str, JsonObject]:
    """A call of the gateway, as the table names it and states what it was given."""
    match call.split(" "):
        case [operation]:
            return GATEWAY[operation], {}
        case [operation, resource_id, checksum]:
            return GATEWAY[operation], {"resourceId": resource_id, "checksum": checksum}
        case _:
            raise AssertionError(f"{call} is no call of the gateway this runner holds")


@final
class World:
    """A client over doubles nothing is scripted to answer, which record what it asked of each.

    Its stream names a full client's channels and what a worker's claims read: the surface claims jobs too.
    """

    def __init__(self) -> None:
        self.transport = FaultyTransport(channels=(*BRIDGED_CHANNELS, *JOB_CLAIM_CHANNELS))
        self.content = InMemoryContent()
        self.gateway = StubGateway()
        self.client: Client = XynologClient(self.transport, self.content, self.gateway, timing=ClientTiming())
        self.calls: list[asyncio.Task[object]] = []

    def call(self, namespace: str, method: str, args: Args) -> None:
        """Start `namespace.method` as the case states it."""
        started = CALLS[namespace, method](self.client, args)
        if started is not None:
            self.calls.append(asyncio.ensure_future(started))

    async def over(self) -> None:
        """End the client, and every call still waiting. What each resolved with is nobody's to judge here."""
        await self.client.close()
        for call in self.calls:
            call.cancel()
        await asyncio.gather(*self.calls, return_exceptions=True)


async def eventually[T](what: str, seen: Callable[[], T | None]) -> T:
    """Wait, a second at most, for `seen` to give something."""
    for _ in range(200):
        found_now = seen()
        if found_now is not None:
            return found_now
        await asyncio.sleep(0.005)
    raise AssertionError(f"{what} did not happen")


type Step = ClientSurfaceItemVia | ClientSurfaceThenItem


def via(step: Step) -> tuple[str, str]:
    """What a row, or one further step of a case, goes through: the kind, and what it names."""
    match step:
        case ClientSurfaceRequest(request=named) | ClientSurfaceThenItemRequest(request=named):
            return "request", named
        case ClientSurfaceEmit(emit=named):
            return "emit", named
        case ClientSurfaceLocal(local=named):
            return "local", named
        case ClientSurfaceContent(content=named) | ClientSurfaceThenItemContent(content=named):
            return "content", named
        case ClientSurfaceGateway(gateway=named):
            return "gateway", named
        case ClientSurfaceObserves(observes=named):
            return "observes", named


async def held_to(world: World, made: Made, at: int, step: Step, sends: JsonValue, why: str) -> None:
    """One step of a case: what was done, and what it was given."""
    kind, named = via(step)
    if kind in ("request", "emit"):
        frame: Frame = await eventually(
            f"{why}: a frame on {named}", lambda: world.transport.emitted[at] if len(world.transport.emitted) > at else None
        )
        assert frame.channel == named, why
        made.same(dict(frame.payload), sends, f"{why}: what was sent")
        assert frame.scope is None, f"{why}: it is sent globally"
        assert (frame.correlation_id is not None) == (kind == "request"), (
            f"{why}: a request carries a key of the client's making, and a frame nobody answers carries none"
        )
    elif kind == "content":
        operation, given = content_call(
            await eventually(f"{why}: a call of the content transport", lambda: world.content.calls[0] if world.content.calls else None)
        )
        assert operation == named, why
        made.same(given, sends, f"{why}: what it was given")
    elif kind == "gateway":
        operation, given = gateway_call(
            await eventually(f"{why}: a call of the gateway", lambda: world.gateway.calls[0] if world.gateway.calls else None)
        )
        assert operation == named, why
        made.same(given, sends, f"{why}: what it was given")
    else:
        raise AssertionError(f"{why}: a step through {kind} is not one this runner holds")


type Case = tuple[str, str, ClientSurfaceMethodsItem, ClientSurfaceCasesItem]

CASES: Final[list[Case]] = [
    (namespace.namespace, row.method, row, case) for namespace in TABLE.namespaces for row in namespace.methods for case in row.cases
]
"""Every case of every row: the namespace, the method, the row and the case."""


def named(case: Case) -> str:
    namespace, method, _, stated = case
    return f"{namespace}.{method} ({'as stated' if stated.why is None else stated.why})"


@pytest.mark.parametrize("case", CASES, ids=named)
def test_a_method_does_what_its_row_says(case: Case, ever_made: set[str]) -> None:
    namespace, method, row, stated = case
    why = named(case)
    made = Made(ever_made)
    step = row.via
    kind, channel = via(step)
    args = resolved(stated.args)
    assert isinstance(args, dict)
    sends = resolved(stated.sends)

    async def scenario() -> None:
        world = World()
        try:
            # A case that states its answer, `null` among them, is answered so.
            if "answers" in stated.model_fields_set:
                world.transport.queue_reply(channel, [resolved(stated.answers)])
            if kind == "local":
                published = world.client.bus.frames_on(channel)
                world.call(namespace, method, args)
                frame = await soon(anext(published), within=1.0)
                assert isinstance(frame, Frame), f"{why}: what was published was refused: {frame!r}"
                made.same(dict(frame.payload), sends, f"{why}: what was published")
                assert frame.correlation_id == stated.correlation_id, f"{why}: the key on its envelope"
                await asyncio.sleep(0.02)
                assert world.transport.emitted == [], f"{why}: a signal never reaches the wire"
            elif kind == "observes":
                assert isinstance(sends, dict)
                hearing = asyncio.ensure_future(EVENTS[namespace, method](world.client))
                await asyncio.sleep(0)
                world.client.bus.emit(channel, sends)
                made.same(await soon(hearing, within=1.0), sends, f"{why}: what was heard")
            else:
                world.call(namespace, method, args)
                await held_to(world, made, 0, step, sends, why)
                if stated.then is not None:
                    for index, further in enumerate(stated.then):
                        await held_to(world, made, index + 1, further, resolved(further.sends), why)
        finally:
            await world.over()

    run(scenario())
