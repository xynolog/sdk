"""The live driver: this SDK's client, its live queries and their cache, as `protocol/conformance/sdk/live` drives it.

It reaches the SDK only as an application does, through what `xynolog`
exports, so what the suite observes is what a caller of the SDK gets.
"""

import asyncio
import sys
from collections.abc import AsyncIterator, Sequence
from contextlib import AsyncExitStack
from typing import Final, assert_never, final

from protocol import (
    CLIENT_ROWS,
    TRANSPORT_ROWS,
    Arguments,
    Misuse,
    Operation,
    client_timing,
    count,
    failure,
    identifier,
    object_of,
    say,
    serve,
    text,
    texts,
    timing_of,
    transport_timing,
)
from pydantic import JsonValue, TypeAdapter, ValidationError

from xynolog.cached import Cached
from xynolog.channels import BRIDGED_CHANNELS
from xynolog.client import CachePersistence, XynologClient
from xynolog.errors import TransportError, XynologError
from xynolog.events import Events
from xynolog.http import HttpTransport
from xynolog.identifiers import AnnotationId, ConversationId, ResourceId, RunId
from xynolog.model import WireModel, written
from xynolog.namespaces.follow import Delegation
from xynolog.refresh import CACHE_QUERIES, CacheQuery
from xynolog.storage import MemoryStorage
from xynolog.storage_keys import person_key
from xynolog.transport import ConnectionState
from xynolog.types import (
    BrowseConversationsRequest,
    BrowseResourcesRequest,
    CacheState,
    CacheStateFailed,
    CacheStatePending,
    CacheStateReady,
    ConformanceDriverLineCompleted,
    ConformanceDriverLineEmission,
    ConformanceDriverLineEmissionEmission,
    ConformanceDriverLineEmissionEmissionStateFailed,
    ConformanceDriverLineEmissionEmissionStatePending,
    ConformanceDriverLineEmissionEmissionStateReady,
    ConformanceDriverLineErrorStream,
    ConformanceDriverLineState,
    GenerationJobParams,
    JobCompleteCommand,
    JobEventRefused,
    MarkJobParams,
    ReferencedByFilters,
    ResourceSearchFilters,
    TagSchema,
)
from xynolog.watched import Variable

type _Shown = WireModel | str | Sequence[_Shown]
"""What a live query's value is made of."""

_MARK_PARAMS: Final = TypeAdapter[MarkJobParams](MarkJobParams)

_KB_ID: Final = "conformance"
_PERSON: Final = person_key("did:web:conformance.example:users:driver")
"""Whom a client that persists keeps its caches for: the one person every SDK's driver keeps them for."""


def _as_the_wire_had_it(value: _Shown) -> JsonValue:
    """A query's value as JSON: by the wire's names, and without what the knowledge base never said."""
    if isinstance(value, str):
        return value
    if isinstance(value, WireModel):
        return value.model_dump(mode="json", exclude_unset=True)
    return [_as_the_wire_had_it(item) for item in value]


type _Emitted = (
    ConformanceDriverLineEmissionEmissionStatePending
    | ConformanceDriverLineEmissionEmissionStateReady
    | ConformanceDriverLineEmissionEmissionStateFailed
)


def _state(state: CacheState[_Shown]) -> _Emitted:
    match state:
        case CacheStatePending():
            return ConformanceDriverLineEmissionEmissionStatePending(status="pending")
        case CacheStateReady(value=value):
            return ConformanceDriverLineEmissionEmissionStateReady(status="ready", value=_as_the_wire_had_it(value))
        case CacheStateFailed(error=error):
            return ConformanceDriverLineEmissionEmissionStateFailed(status="failed", error=failure(error))


def _emission(observer: str, state: _Emitted) -> ConformanceDriverLineEmission:
    return ConformanceDriverLineEmission(emission=ConformanceDriverLineEmissionEmission(observer=observer, state=state))


def _named(query: Arguments) -> CacheQuery:
    """The live query of `protocol/specs/src/client/refresh.json` a case names."""
    name = text(query, "query")
    for known in CACHE_QUERIES:
        if known == name:
            return known
    raise Misuse(f"no live query {name}")


def _filters[Filters: WireModel](query: Arguments, as_type: type[Filters]) -> Filters:
    """The filters a case states for a list, for a search, or for what refers to a resource."""
    try:
        return as_type.model_validate(object_of(query, "filters") if "filters" in query else {}, strict=True, extra="forbid")
    except ValidationError as error:
        first = error.errors()[0]
        raise Misuse(f"filters the query does not take: {'.'.join(map(str, first['loc']))}: {first['msg']}") from error


def _query(client: XynologClient[HttpTransport], query: Arguments) -> Cached[_Shown]:
    """The live query a case names. A query of the table with no arm does not pass a type checker."""
    named = _named(query)
    match named:
        case "resource":
            return client.browse.resource(identifier(query, "resource", ResourceId))
        case "annotations":
            return client.browse.annotations(identifier(query, "resource", ResourceId))
        case "annotation":
            return client.browse.annotation(identifier(query, "resource", ResourceId), identifier(query, "annotation", AnnotationId))
        case "events":
            return client.browse.events(identifier(query, "resource", ResourceId))
        case "referencedBy":
            page = _filters(query, ReferencedByFilters)
            return client.gather.referenced_by(
                identifier(query, "resource", ResourceId), motivation=page.motivation, offset=page.offset, limit=page.limit
            )
        case "conversations":
            asked = _filters(query, BrowseConversationsRequest)
            return client.browse.conversations(conversation_ids=asked.conversation_ids, offset=asked.offset, limit=asked.limit)
        case "conversation":
            return client.browse.conversation(identifier(query, "conversation", ConversationId))
        case "conversationRun":
            return client.browse.conversation_run(identifier(query, "conversation", ConversationId), identifier(query, "run", RunId))
        case "resources":
            listed = _filters(query, BrowseResourcesRequest)
            return client.browse.resources(
                archived=listed.archived,
                entity_type=listed.entity_type,
                made_for_conversation=listed.made_for_conversation,
                offset=listed.offset,
                limit=listed.limit,
            )
        case "matchedResources":
            filters = _filters(query, ResourceSearchFilters)
            return client.match.resources(
                text(query, "search"),
                archived=filters.archived,
                entity_type=filters.entity_type,
                offset=filters.offset,
                limit=filters.limit,
            )
        case "entityTypes":
            return client.browse.entity_types()
        case "tagSchemas":
            return client.browse.tag_schemas()
        case "engines":
            return client.browse.engines()
        case _:
            assert_never(named)


@final
class Live:
    """One client, and what the suite asked it to report."""

    def __init__(self, held: AsyncExitStack, reporters: asyncio.TaskGroup) -> None:
        self._held: Final = held
        self._reporters: Final = reporters
        self._storage: Final = MemoryStorage()
        """What a cache is kept in, across `close` and the next `open`: a reload, to the client."""
        self._transport: HttpTransport | None = None
        self._client: XynologClient[HttpTransport] | None = None
        """The client, kept once closed: what a closed client does is part of what the suite asks."""
        self._closed = False
        self._observers: Final[dict[str, asyncio.Task[None]]] = {}
        """Each observer's task, by the name the suite gave it."""
        self._reported: ConnectionState | None = None

    def _opened(self) -> XynologClient[HttpTransport]:
        if self._client is None:
            raise Misuse("no client is open")
        return self._client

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

    async def open(self, _: int, args: Arguments) -> JsonValue:
        if self._client is not None and not self._closed:
            raise Misuse("a client is already open")
        timed = timing_of(args, TRANSPORT_ROWS, CLIENT_ROWS)
        wire, timing = transport_timing(timed), client_timing(timed)
        transport = HttpTransport(
            text(args, "baseUrl"), token=Variable[str | None](text(args, "token")), channels=BRIDGED_CHANNELS, timing=wire
        )
        persistence = CachePersistence(storage=self._storage, kb_id=_KB_ID, person_key=_PERSON) if args.get("persist") is True else None
        self._transport = await self._held.enter_async_context(transport)
        self._client = await self._held.enter_async_context(
            XynologClient(transport, transport.content, transport, timing=timing, persistence=persistence)
        )
        self._closed = False
        self._observers.clear()
        self._reported = None
        self._reporters.create_task(self._states(transport))
        self._reporters.create_task(self._failures(transport.failures()))
        return None

    async def close(self, _: int, __: Arguments) -> JsonValue:
        await self._opened().close()
        if self._transport is not None:
            await self._transport.close()
        self._closed = True
        return None

    def _free(self, args: Arguments) -> str:
        """The observer a case names, which is nobody's yet."""
        observer = text(args, "observer")
        if observer in self._observers:
            raise Misuse(f"{observer} is already observing")
        return observer

    async def _watching(self, name: str, live: AsyncIterator[CacheState[_Shown]], held: AsyncExitStack, observing: bool) -> None:
        """Report each state the query comes to be in, as the observer `name`, and its end."""
        async with held:
            if observing:
                async for state in live:
                    say(_emission(name, _state(state)))
        say(ConformanceDriverLineCompleted(completed=name))

    async def observe(self, _: int, args: Arguments) -> JsonValue:
        client = self._opened()
        observer = self._free(args)
        # Held before this is answered: what the suite does next finds the query observed.
        held = AsyncExitStack()
        live = await held.enter_async_context(_query(client, object_of(args, "query")))
        # The state an observer is given at once, the query's state now, is said
        # here, before this is answered, and only the states after it from a task
        # of their own: a case that reads what the observer holds straight after
        # `observe` finds it there. None means the query completed before it gave one.
        now = await anext(live, None)
        if now is not None:
            say(_emission(observer, _state(now)))
        self._observers[observer] = self._reporters.create_task(self._watching(observer, live, held, now is not None))
        return None

    async def unobserve(self, _: int, args: Arguments) -> JsonValue:
        observer = text(args, "observer")
        watching = self._observers.pop(observer, None)
        if watching is None:
            raise Misuse(f"{observer} is not observing")
        watching.cancel()
        await asyncio.gather(watching, return_exceptions=True)
        return None

    async def fresh(self, _: int, args: Arguments) -> JsonValue:
        """A one-shot read of the live query a case names."""
        value = await _query(self._opened(), object_of(args, "query")).fresh()
        return {"value": _as_the_wire_had_it(value)}

    async def anchored_text(self, _: int, args: Arguments) -> JsonValue:
        return {"value": written(await self._opened().browse.resource_anchored_text(identifier(args, "resource", ResourceId)))}

    async def invalidate(self, _: int, args: Arguments) -> JsonValue:
        _query(self._opened(), object_of(args, "query")).invalidate()
        return None

    async def _following[C: JobCompleteCommand](self, name: str, job: Delegation[C]) -> None:
        """A delegated job followed to its end, observed as a live query is.

        Each event it reports is a `ready` state, its failure a `failed` one,
        its end a completion.
        """
        try:
            async for event in job:
                data: JsonValue
                match event:
                    case JobEventRefused(data=refused):
                        data = {"channel": refused.channel, "member": refused.member, "reason": refused.reason}
                    case _:
                        data = event.data.model_dump(mode="json", exclude_unset=True)
                value: dict[str, JsonValue] = {"kind": event.kind, "data": data}
                say(_emission(name, ConformanceDriverLineEmissionEmissionStateReady(status="ready", value=value)))
        except XynologError as error:
            say(_emission(name, ConformanceDriverLineEmissionEmissionStateFailed(status="failed", error=failure(error))))
        say(ConformanceDriverLineCompleted(completed=name))

    async def mark_delegate(self, _: int, args: Arguments) -> JsonValue:
        """A `mark` job on `resource`, of the `params` it is created with."""
        client = self._opened()
        observer = self._free(args)
        try:
            params = _MARK_PARAMS.validate_python(object_of(args, "params"))
        except ValidationError as error:
            raise Misuse(f"params: {error}") from error
        job = client.mark.delegate(identifier(args, "resource", ResourceId), params)
        self._observers[observer] = self._reporters.create_task(self._following(observer, job))
        return None

    async def yield_delegate(self, _: int, args: Arguments) -> JsonValue:
        """A `yield` job of the `params` it is created with, whose follower gives up on it once it has run in silence for
        `stallDeadlineMs`."""
        client = self._opened()
        observer = self._free(args)
        try:
            params = GenerationJobParams.model_validate(object_of(args, "params"))
        except ValidationError as error:
            raise Misuse(f"params: {error}") from error
        job = client.yield_.delegate(params, stall_deadline_ms=count(args, "stallDeadlineMs"))
        self._observers[observer] = self._reporters.create_task(self._following(observer, job))
        return None

    async def delete(self, _: int, args: Arguments) -> JsonValue:
        await self._opened().mark.delete(identifier(args, "resource", ResourceId), identifier(args, "annotation", AnnotationId))
        return None

    async def add_entity_type(self, _: int, args: Arguments) -> JsonValue:
        return {"value": await self._opened().frame.add_entity_type(text(args, "type"))}

    async def add_entity_types(self, _: int, args: Arguments) -> JsonValue:
        return {"value": [*await self._opened().frame.add_entity_types(texts(args, "types"))]}

    async def add_tag_schema(self, _: int, args: Arguments) -> JsonValue:
        try:
            schema = TagSchema.model_validate(object_of(args, "schema"))
        except ValidationError as error:
            raise Misuse(f"schema: {error}") from error
        return {"value": await self._opened().frame.add_tag_schema(schema)}

    async def sync(self, _: int, __: Arguments) -> JsonValue:
        # Answers after everything the client reported before it: the suite's
        # way to know it has read every state an observer was in.
        return None

    async def dispose(self) -> None:
        if self._client is not None:
            await self._client.close()
        if self._transport is not None:
            await self._transport.close()

    def operations(self) -> dict[str, Operation]:
        return {
            "open": Operation(self.open, in_turn=True),
            "close": Operation(self.close, in_turn=True),
            "observe": Operation(self.observe, in_turn=True),
            "unobserve": Operation(self.unobserve, in_turn=True),
            "fresh": Operation(self.fresh),
            "anchoredText": Operation(self.anchored_text),
            "invalidate": Operation(self.invalidate, in_turn=True),
            "markDelegate": Operation(self.mark_delegate, in_turn=True),
            "yieldDelegate": Operation(self.yield_delegate, in_turn=True),
            "delete": Operation(self.delete),
            "addEntityType": Operation(self.add_entity_type),
            "addEntityTypes": Operation(self.add_entity_types),
            "addTagSchema": Operation(self.add_tag_schema),
            "sync": Operation(self.sync, in_turn=True),
        }


async def main() -> int:
    # The reporters end when what they read is closed, which `dispose` does.
    async with AsyncExitStack() as held, asyncio.TaskGroup() as reporters:
        live = Live(held, reporters)
        return await serve(live.operations(), live.dispose)


if __name__ == "__main__":
    sys.exit(asyncio.run(main()))
