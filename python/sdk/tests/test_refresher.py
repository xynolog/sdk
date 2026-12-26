"""What keeps a client's queries true: each row of `protocol/specs/src/client/refresh.json`, and the rules every row is applied under.

The conformance corpus holds each row against a real gateway. Here each is
held against a scripted one, where a test also says what no gateway can be
made to do on cue: a burst inside a window, an event nobody can read.
"""

import asyncio
from collections import Counter
from collections.abc import AsyncIterator, Sequence
from contextlib import AsyncExitStack

import pytest
from aio import pass_time, run, run_still, soon, turns
from kb import (
    ANNOTATION,
    ANOTHER,
    ASKS,
    CONVERSATION,
    ELSEWHERE,
    OTHER,
    RESOURCE,
    RUN,
    SilentContent,
    annotation,
    asked_for,
    conversation_run,
    event,
    knowing,
    knowing_content,
    recorded,
    refusing,
    silent,
)
from pydantic import JsonValue

from xynolog.cached import Cached
from xynolog.channels import BRIDGED_CHANNELS, CHANNELS, RESOURCE_SCOPED_CHANNELS
from xynolog.client import ClientTiming, XynologClient
from xynolog.errors import BusRequestError
from xynolog.identifiers import AnnotationId, RunId
from xynolog.refresh import (
    CACHE_QUERIES,
    CACHE_REFRESH,
    CACHE_REFRESH_CHANNELS,
    CacheQuery,
    CacheRefresh,
    CacheRefreshReach,
    CacheRefreshTrigger,
    CacheRefreshWhen,
)
from xynolog.testing import (
    ContentCall,
    FaultyTransport,
    GetAnnotations,
    GetConversation,
    GetConversationRun,
    InMemoryContent,
    StubGateway,
)
from xynolog.transport import Frame
from xynolog.types import (
    Annotation,
    CacheState,
    CacheStateFailed,
    CacheStatePending,
    CacheStateReady,
    ConversationRunDetail,
    FrameRefusal,
)

type Client = XynologClient[FaultyTransport]

WINDOW_MS = 1000


def world(window_ms: int = WINDOW_MS, *, answered: bool = True) -> tuple[Client, FaultyTransport, InMemoryContent | SilentContent]:
    """A client over doubles that answer every read a live query makes, or, when it is not `answered`, that answer none: the test does."""
    transport = FaultyTransport(channels=BRIDGED_CHANNELS, make_response=knowing) if answered else silent()
    content = knowing_content() if answered else SilentContent()
    timing = ClientTiming(invalidation_window_ms=window_ms)
    client: Client = XynologClient(transport, content, StubGateway(), timing=timing)
    return client, transport, content


async def watched[T](held: AsyncExitStack, query: Cached[T]) -> AsyncIterator[CacheState[T]]:
    """A watcher of `query`, which has its value."""
    live = await held.enter_async_context(query)
    while not isinstance(await soon(anext(live)), CacheStateReady):
        pass
    return live


def everything(client: Client) -> Sequence[Cached[object]]:
    """Every live query: of both resources, both conversations, an annotation or a run of each, and of the knowledge base."""
    browse = client.browse
    return [
        *(query for resource in (RESOURCE, OTHER) for query in (browse.resource(resource), browse.annotations(resource))),
        *(query for resource in (RESOURCE, OTHER) for query in (browse.events(resource), client.gather.referenced_by(resource))),
        browse.annotation(RESOURCE, ANNOTATION),
        browse.annotation(OTHER, ELSEWHERE),
        browse.conversations(),
        *(query for held in (CONVERSATION, ANOTHER) for query in (browse.conversation(held), browse.conversation_run(held, RUN))),
        browse.resources(),
        client.match.resources("a search"),
        browse.entity_types(),
        browse.tag_schemas(),
        browse.engines(),
    ]


def read_named(call: ContentCall) -> str:
    """A read of the content transport, as `ASKS` names it."""
    match call:
        case GetAnnotations():
            return "getAnnotations"
        case GetConversation():
            return "getConversation"
        case GetConversationRun():
            return "getConversationRun"
        case _:
            raise AssertionError(f"a live query made {call}")


async def asked_after(
    transport: FaultyTransport, content: InMemoryContent | SilentContent, cause: Frame | FrameRefusal | None
) -> Counter[str]:
    """How often each operation is asked, and each read of `content` made, once `cause` is delivered: or, with none, once the stream
    has dropped and reopened."""
    before, read_before = len(transport.emitted), len(content.calls)
    if cause is None:
        transport.set_state("reconnecting")
        await turns()
        transport.set_state("open")
    else:
        transport.deliver(cause)
    await turns(20)
    asked = Counter(frame.channel for frame in transport.emitted[before:])
    asked.update(read_named(call) for call in content.calls[read_before:])
    return asked


HELD_TWICE = ("resource", "annotations", "events", "referencedBy", "annotation", "conversation", "conversationRun")
"""The queries `everything` holds two of: one of each resource or of an annotation of each, or of each conversation or a run of each."""


def expected(queries: Sequence[CacheQuery], reach: CacheRefreshReach) -> Counter[str]:
    """What asking again for `queries` asks and reads, of all `everything` holds, when the event is about `RESOURCE` or `CONVERSATION`.

    A row that reaches its subject asks for what is of that resource, and of
    its annotation: the one the event names, or each one held of the resource
    when it names none, which here is the same one. So it is of a
    conversation and its run.
    """
    asked: Counter[str] = Counter()
    for query in queries:
        for operation in ASKS[query]:
            asked[operation] += 2 if query in HELD_TWICE and reach == "held" else 1
    return asked


ROWS = [(trigger, row) for trigger, rows in CACHE_REFRESH.items() for row in rows]

UNREADABLE = Frame(channel="mark:added", payload={"not": "a recorded event"}, scope=RESOURCE)
"""An event on a channel of the table that its reading refuses."""


def cause_of(trigger: CacheRefreshTrigger, when: CacheRefreshWhen | None) -> Frame | None:
    """What makes `trigger` happen: an event, or, for the stream's reopening, none, since `asked_after` drops and reopens it."""
    match trigger:
        case "reopened":
            return None
        case "unreadable":
            return UNREADABLE
        case _:
            return event(trigger, when)


@pytest.mark.parametrize(("trigger", "row"), ROWS, ids=[f"{trigger}{'' if row.when is None else ' ' + row.when}" for trigger, row in ROWS])
def test_each_row_of_the_refresh_table_does_what_it_states_to_what_is_held(trigger: CacheRefreshTrigger, row: CacheRefresh) -> None:
    async def scenario() -> None:
        client, transport, content = world()
        async with client, AsyncExitStack() as held:
            for query in everything(client):
                await watched(held, query)
            one = await watched(held, client.browse.annotation(RESOURCE, ANNOTATION))
            listed = await watched(held, client.browse.annotations(RESOURCE))

            assert await asked_after(transport, content, cause_of(trigger, row.when)) == expected(row.refetches, row.reach)

            written = Annotation.model_validate(annotation(ANNOTATION, RESOURCE, modified="2026-10-06T01:00:00.000Z"))
            if "annotation" in row.writes:
                # The event carried the annotation: it is the value, and nobody was asked.
                assert await soon(anext(one)) == CacheStateReady(status="ready", value=written)
            if "annotations" in row.writes:
                assert await soon(anext(listed)) == CacheStateReady(status="ready", value=[written])
            if "annotation" in row.removes:
                state = await soon(anext(one))
                assert isinstance(state, CacheStateFailed)
                assert isinstance(state.error, BusRequestError)
                assert state.error.code == "bus.not-found"
            assert set(row.writes) <= {"annotation", "annotations"}
            assert set(row.removes) <= {"annotation"}

    run(scenario())


def test_the_triggers_that_are_channels_are_channels_a_client_hears() -> None:
    assert CACHE_REFRESH_CHANNELS
    assert list(CACHE_REFRESH_CHANNELS) == [trigger for trigger in CACHE_REFRESH if trigger in CHANNELS]
    for trigger in CACHE_REFRESH_CHANNELS:
        assert trigger in BRIDGED_CHANNELS or trigger in RESOURCE_SCOPED_CHANNELS, trigger
    assert set(ASKS) == set(CACHE_QUERIES)


def test_b19_the_refetches_events_ask_of_one_key_inside_a_window_are_one_refetch() -> None:
    async def scenario() -> None:
        client, transport, _ = world()

        def asked() -> int:
            return len(asked_for(transport, "browse:resource-requested"))

        async with client, AsyncExitStack() as held:
            await watched(held, client.browse.resource(RESOURCE))
            await watched(held, client.browse.resource(OTHER))
            await watched(held, client.browse.resources())
            await watched(held, client.match.resources("text"))
            assert asked() == 2

            def lists_and_searches() -> tuple[int, int]:
                return len(asked_for(transport, "browse:resources-requested")), len(asked_for(transport, "match:resources-requested"))

            assert lists_and_searches() == (1, 1)

            # The first runs at once, and opens the key's window.
            transport.deliver(event("yield:updated"))
            await turns()
            assert asked() == 3
            # Any more inside it are owed, and are one.
            for _ in range(5):
                transport.deliver(event("yield:updated"))
            await turns()
            assert asked() == 3
            # The lists are one key and the searches another, whichever resource an event names: each was asked for
            # again by the first, and owes one more whatever came after.
            assert lists_and_searches() == (2, 2)
            # A window is one key's: another key's first runs at once.
            transport.deliver(event("yield:updated", resource=OTHER))
            await turns()
            assert asked() == 4
            assert lists_and_searches() == (2, 2)

            await pass_time((WINDOW_MS - 1) / 1000, step=0.1)
            assert asked() == 4
            await pass_time(0.001)
            # The window closed: what it owed ran, once, and that opened the next.
            assert asked() == 5
            assert lists_and_searches() == (3, 3)
            assert asked_for(transport, "browse:resource-requested")[-1].payload == {"resourceId": RESOURCE}
            transport.deliver(event("yield:updated"))
            await turns()
            assert asked() == 5
            await pass_time(WINDOW_MS / 1000 + 0.1, step=0.1)
            assert asked() == 6

            # A window that owed nothing closes, and the next event runs at once.
            await pass_time(WINDOW_MS / 1000 + 0.1, step=0.1)
            assert asked() == 6
            transport.deliver(event("yield:updated"))
            await turns()
            assert asked() == 7

            # What a window owes when the client closes is dropped.
            transport.deliver(event("yield:updated"))
            await turns()
        await pass_time(WINDOW_MS / 1000 + 0.1, step=0.1)
        assert asked() == 7

    run_still(scenario())


def test_b20_an_event_asks_again_only_for_what_the_cache_holds() -> None:
    async def scenario() -> None:
        client, transport, _ = world(window_ms=0)
        async with client, AsyncExitStack() as held:
            # Nothing is held: no event of any kind asks for anything, though the stream carries each.
            with transport.subscribe_to_resource(RESOURCE):
                for trigger in CACHE_REFRESH_CHANNELS:
                    transport.deliver(event(trigger))
            transport.set_state("reconnecting")
            await turns()
            transport.set_state("open")
            await turns(20)
            assert transport.emitted == []

            await watched(held, client.browse.events(RESOURCE))
            before = len(transport.emitted)
            # Of what `mark:added` names, the events are held and the annotations are not; and no other resource's are,
            # though the stream carries the other's.
            held.enter_context(transport.subscribe_to_resource(OTHER))
            transport.deliver(event("mark:added"))
            transport.deliver(event("mark:added", resource=OTHER))
            await turns(20)
            assert [(frame.channel, frame.payload) for frame in transport.emitted[before:]] == [
                ("browse:events-requested", {"resourceId": RESOURCE})
            ]

    run(scenario())


def test_b20_a_key_that_is_failed_or_being_fetched_is_held() -> None:
    async def scenario() -> None:
        client, transport, _ = world(window_ms=0)
        transport.refuse_when(refusing("browse:events-requested"))
        async with client, AsyncExitStack() as held:
            failing = await held.enter_async_context(client.browse.events(RESOURCE))
            assert await soon(anext(failing)) == CacheStatePending(status="pending")
            assert isinstance(await soon(anext(failing)), CacheStateFailed)
            assert len(asked_for(transport, "browse:events-requested")) == 2
            transport.deliver(event("mark:added"))
            assert await soon(anext(failing)) == CacheStatePending(status="pending")
            await turns(20)
            # Asked again, and once more when that failed.
            assert len(asked_for(transport, "browse:events-requested")) == 4

        # One whose first request nobody has answered.
        waiting, unanswered, _ = world(window_ms=0, answered=False)
        async with waiting, waiting.browse.events(RESOURCE):
            await turns()
            assert len(asked_for(unanswered, "browse:events-requested")) == 1
            unanswered.deliver(event("mark:added"))
            await turns()
            assert len(asked_for(unanswered, "browse:events-requested")) == 2

    run(scenario())


UNREADABLES: dict[str, Frame | FrameRefusal] = {
    "its channel's reading refuses it": UNREADABLE,
    "its transport refused it": FrameRefusal(
        channel="mark:added", member="payload", reason="malformed", payload="not an event", scope=RESOURCE, correlation_id=None
    ),
    "the annotation it names is no id": Frame(
        channel="mark:removed", payload=recorded("mark:removed", RESOURCE, {"annotationId": "not an id"}), scope=RESOURCE
    ),
    "the annotation it names is no text": Frame(
        channel="mark:body-updated", payload=recorded("mark:body-updated", RESOURCE, {"annotationId": 7}), scope=RESOURCE
    ),
    "the conversation it names is no id": Frame(
        channel="mark:conversation-named", payload=recorded("mark:conversation-named", None, {"conversationId": "Not An Id"})
    ),
    "the run it names is no text": Frame(
        channel="conversation:run-ended",
        payload=recorded("conversation:run-ended", None, {"conversationId": CONVERSATION, "runId": 7}),
    ),
}


@pytest.mark.parametrize("unreadable", list(UNREADABLES.values()), ids=list(UNREADABLES))
def test_an_event_that_cannot_be_read_asks_again_for_everything_held(unreadable: Frame | FrameRefusal) -> None:
    async def scenario() -> None:
        client, transport, content = world()
        async with client, AsyncExitStack() as held:
            for query in everything(client):
                await watched(held, query)
            # Something changed and nothing says what.
            (row,) = CACHE_REFRESH["unreadable"]
            assert await asked_after(transport, content, unreadable) == expected(row.refetches, row.reach)
            # And a frame on a channel that is no trigger asks for nothing.
            focused = Frame(channel="beckon:focus", payload={"resourceId": RESOURCE, "annotationId": ANNOTATION})
            assert await asked_after(transport, content, focused) == Counter()

    run(scenario())


def test_an_event_that_leaves_out_a_member_its_row_names_names_none_there() -> None:
    async def scenario() -> None:
        client, transport, content = world()
        async with client, AsyncExitStack() as held:
            for query in everything(client):
                await watched(held, query)
            one = await watched(held, client.browse.annotation(RESOURCE, ANNOTATION))
            # A removal that does not say which annotation: what it names of its resource is asked for again, and no annotation ends.
            unnamed = Frame(channel="mark:removed", payload=recorded("mark:removed", RESOURCE), scope=RESOURCE)
            (row,) = CACHE_REFRESH["mark:removed"]
            assert await asked_after(transport, content, unnamed) == expected(row.refetches, row.reach)
            # The next it is told is the annotation an event carries, and not that it is gone.
            transport.deliver(event("mark:body-updated", "enriched"))
            assert await soon(anext(one)) == CacheStateReady(
                status="ready", value=Annotation.model_validate(annotation(ANNOTATION, RESOURCE, modified="2026-10-06T01:00:00.000Z"))
            )

    run(scenario())


def test_b13_only_a_stream_that_left_open_and_returned_has_reopened() -> None:
    async def scenario() -> None:
        client, transport, _ = world(window_ms=0)
        transport.set_state("initial")

        def asked() -> int:
            return len(asked_for(transport, "browse:entity-types-requested"))

        async with client, AsyncExitStack() as held:
            # Its first opening is no reopening: nothing was missed. What was watched before it waits for it, and asks once.
            live = await held.enter_async_context(client.browse.entity_types())
            assert await soon(anext(live)) == CacheStatePending(status="pending")
            transport.set_state("connecting")
            await turns()
            assert asked() == 0
            transport.set_state("open")
            assert await soon(anext(live)) == CacheStateReady(status="ready", value=["Person"])
            await turns()
            assert asked() == 1

            # Down, and a failed attempt to return, and then back: one reopening.
            for state in ("reconnecting", "connecting", "reconnecting", "connecting"):
                transport.set_state(state)
                await turns()
            assert asked() == 1
            transport.set_state("open")
            await turns()
            assert asked() == 2

            # And each drop after it is another.
            transport.set_state("reconnecting")
            await turns()
            transport.set_state("open")
            await turns()
            assert asked() == 3

    run(scenario())


def test_b13b_an_event_that_carries_an_annotation_writes_it_where_it_was_or_at_the_end_and_asks_nothing() -> None:
    async def scenario() -> None:
        client, transport, _ = world(window_ms=0)
        async with client, AsyncExitStack() as held:
            listed = await watched(held, client.browse.annotations(RESOURCE))
            before = len(transport.emitted)
            # One the list does not hold is added at its end, and is then an annotation the client holds.
            added = recorded("mark:body-updated", RESOURCE, {"annotationId": "ann-new"})
            added["annotation"] = annotation("ann-new", RESOURCE, modified="2026-10-06T02:00:00.000Z")
            transport.deliver(Frame(channel="mark:body-updated", payload=added, scope=RESOURCE))
            state = await soon(anext(listed))
            assert isinstance(state, CacheStateReady)
            assert [(each.id, each.modified) for each in state.value] == [(ANNOTATION, None), ("ann-new", "2026-10-06T02:00:00.000Z")]
            # One it holds is replaced where it was.
            transport.deliver(event("mark:body-updated", "enriched"))
            state = await soon(anext(listed))
            assert isinstance(state, CacheStateReady)
            assert [(each.id, each.modified) for each in state.value] == [
                (ANNOTATION, "2026-10-06T01:00:00.000Z"),
                ("ann-new", "2026-10-06T02:00:00.000Z"),
            ]
            await turns(20)
            assert len(transport.emitted) == before

            # The annotation it carried is the value of that annotation's own query, though nobody had asked for it.
            one = await held.enter_async_context(client.browse.annotation(RESOURCE, ANNOTATION))
            state_of_one = await soon(anext(one))
            assert isinstance(state_of_one, CacheStateReady)
            assert state_of_one.value.modified == "2026-10-06T01:00:00.000Z"
            await turns(20)
            assert len(transport.emitted) == before

            # And the annotation the first event carried is one of its resource's, though no query of it was ever named:
            # what is asked again of the resource's annotations is asked of it too, by a request that names the resource.
            transport.deliver(event("bus:resume-gap"))
            await turns(20)
            again = [frame.payload for frame in asked_for(transport, "browse:annotation-requested")]
            assert {"resourceId": RESOURCE, "annotationId": "ann-new"} in again
            before = len(transport.emitted)

            # An event about a resource whose list is not held writes no list, though its scope is held.
            held.enter_context(transport.subscribe_to_resource(OTHER))
            elsewhere = recorded("mark:body-updated", OTHER, {"annotationId": ELSEWHERE})
            elsewhere["annotation"] = annotation(ELSEWHERE, OTHER)
            transport.deliver(Frame(channel="mark:body-updated", payload=elsewhere, scope=OTHER))
            await turns(20)
            assert len(transport.emitted) == before
            unheld = await held.enter_async_context(client.browse.annotations(OTHER))
            assert await soon(anext(unheld)) == CacheStatePending(status="pending")

    run(scenario())


def test_b13a_an_annotation_that_is_gone_ends_as_not_found_and_its_next_watcher_asks_naming_its_resource() -> None:
    async def scenario() -> None:
        client, transport, _ = world(window_ms=0)
        async with client, AsyncExitStack() as held:
            one = await watched(held, client.browse.annotation(RESOURCE, ANNOTATION))
            asked = len(asked_for(transport, "browse:annotation-requested"))
            # One nobody holds is nobody's to end.
            transport.deliver(event("mark:delete-ok", of=ELSEWHERE))
            transport.deliver(event("mark:delete-ok"))
            state = await soon(anext(one))
            assert isinstance(state, CacheStateFailed)
            assert isinstance(state.error, BusRequestError)
            assert (state.error.code, str(state.error)) == ("bus.not-found", f"Annotation {ANNOTATION} was removed")
            await turns(20)
            assert len(asked_for(transport, "browse:annotation-requested")) == asked

            # Which resource it was of is kept, so the request an arriving watcher makes can name it.
            await held.enter_async_context(client.browse.annotation(RESOURCE, ANNOTATION))
            assert await soon(anext(one)) == CacheStatePending(status="pending")
            await turns()
            assert asked_for(transport, "browse:annotation-requested")[-1].payload == {"resourceId": RESOURCE, "annotationId": ANNOTATION}

    run(scenario())


def test_a_client_listens_while_it_is_held_and_not_before_or_after() -> None:
    async def scenario() -> None:
        client, transport, _ = world(window_ms=0)
        # Before: a read works, a watcher is refused, and no event is heard.
        assert (await soon(client.browse.resource(RESOURCE).fresh())).name == "A resource"
        with pytest.raises(RuntimeError, match="inside its client's `async with`"):
            async with client.browse.resource(RESOURCE):
                pass
        assert transport.scopes == []
        transport.deliver(event("yield:updated"))
        await turns(20)
        assert len(asked_for(transport, "browse:resource-requested")) == 1

        async with client:
            transport.deliver(event("yield:updated"))
            await turns(20)
            assert len(asked_for(transport, "browse:resource-requested")) == 2

        # After: no event is heard, a watcher is given nothing, and a read is refused as closed.
        transport.deliver(event("yield:updated"))
        await turns(20)
        assert len(asked_for(transport, "browse:resource-requested")) == 2
        async with client.browse.resource(RESOURCE) as live:
            assert await soon(anext(live, None)) is None
        with pytest.raises(BusRequestError) as refused:
            await client.browse.resource(RESOURCE).fresh()
        assert refused.value.code == "bus.closed"
        assert asyncio.all_tasks() == {asyncio.current_task()}
        # And it is held once: not again, closed or not.
        with pytest.raises(RuntimeError, match="held once"):
            await client.__aenter__()

        again, _, _ = world()
        async with again:
            with pytest.raises(RuntimeError, match="held once"):
                await again.__aenter__()

        # A client closed without ever being held has nothing to watch, which is no fault.
        never, _, _ = world()
        await never.close()
        async with never.browse.resource(RESOURCE) as live:
            assert await soon(anext(live, None)) is None

    run(scenario())


def test_an_event_that_names_an_annotation_asks_for_that_one_and_one_that_names_none_for_each_held_of_its_resource() -> None:
    async def scenario() -> None:
        client, transport, _ = world(window_ms=0)
        third = AnnotationId("ann-3")

        def annotations_asked_for(since: int) -> list[JsonValue]:
            return sorted((frame.payload["annotationId"] for frame in asked_for(transport, "browse:annotation-requested")[since:]), key=str)

        async with client, AsyncExitStack() as held:
            # Two annotations of one resource, and one of another.
            for resource, annotation_id in ((RESOURCE, ANNOTATION), (RESOURCE, third), (OTHER, ELSEWHERE)):
                await watched(held, client.browse.annotation(resource, annotation_id))
            since = len(asked_for(transport, "browse:annotation-requested"))

            # Its body was updated, and the event does not carry it: that annotation is asked for, and no other.
            transport.deliver(event("mark:body-updated", "unenriched"))
            await turns(20)
            assert annotations_asked_for(since) == [ANNOTATION]

            # The stream missed what was recorded of the resource: each annotation held of it is asked for, and no other resource's.
            since = len(asked_for(transport, "browse:annotation-requested"))
            transport.deliver(event("bus:resume-gap"))
            await turns(20)
            assert annotations_asked_for(since) == [ANNOTATION, third]

    run(scenario())


def test_an_event_that_names_a_run_asks_for_that_run_and_one_that_names_none_for_each_held_of_its_conversation() -> None:
    async def scenario() -> None:
        client, transport, content = world(window_ms=0)
        assert isinstance(content, InMemoryContent)
        second = RunId("run-2")
        content.seed_conversation_run(ConversationRunDetail.model_validate(conversation_run(CONVERSATION, second)))

        async def asked_again(cause: Frame) -> list[ContentCall]:
            since = len(content.calls)
            transport.deliver(cause)
            await turns(20)
            return list(content.calls[since:])

        async with client, AsyncExitStack() as held:
            # Two runs over one conversation, and one over another under the same id as the first.
            for of, run_id in ((CONVERSATION, RUN), (CONVERSATION, second), (ANOTHER, RUN)):
                await watched(held, client.browse.conversation_run(of, run_id))
            # A model's answer: its turn ends its run, which is asked for, and no other.
            answered = recorded("yield:turn-added", None, {"conversationId": CONVERSATION, "turnId": "t-2", "runId": second})
            assert await asked_again(Frame(channel="yield:turn-added", payload=answered)) == [GetConversationRun(CONVERSATION, second)]
            # A person's turn names no run: each held of its conversation is asked for, and none of another.
            asked = recorded("yield:turn-added", None, {"conversationId": CONVERSATION, "turnId": "t-3"})
            assert await asked_again(Frame(channel="yield:turn-added", payload=asked)) == [
                GetConversationRun(CONVERSATION, RUN),
                GetConversationRun(CONVERSATION, second),
            ]
            # A run nobody holds asks for nothing.
            started = recorded("conversation:run-started", None, {"conversationId": CONVERSATION, "runId": "run-3"})
            assert await asked_again(Frame(channel="conversation:run-started", payload=started)) == []

    run(scenario())


def test_an_event_about_a_resource_asks_again_for_each_page_held_of_what_refers_to_it() -> None:
    async def scenario() -> None:
        client, transport, _ = world(window_ms=0)

        async with client, AsyncExitStack() as held:
            # Two pages of one resource, and one of another.
            for resource, offset in ((RESOURCE, None), (RESOURCE, 50), (OTHER, None)):
                await watched(held, client.gather.referenced_by(resource, offset=offset))
            since = len(asked_for(transport, "gather:referenced-by-requested"))

            # The stream missed what was recorded of the resource: each page held of it is asked for, and no other resource's.
            transport.deliver(event("bus:resume-gap"))
            await turns(20)
            again = asked_for(transport, "gather:referenced-by-requested")[since:]
            assert sorted((frame.payload for frame in again), key=len) == [{"resourceId": RESOURCE}, {"resourceId": RESOURCE, "offset": 50}]

    run(scenario())


def test_closing_a_client_ends_every_querys_watcher_and_fails_every_read_still_waiting_as_closed() -> None:
    async def scenario() -> None:
        # The knowledge base has answered nothing when the client closes: every watcher is pending, and every read waiting.
        client, transport, _ = world(answered=False)
        async with AsyncExitStack() as held:
            async with client:
                watching = [await held.enter_async_context(query) for query in everything(client)]
                for live in watching:
                    assert await soon(anext(live)) == CacheStatePending(status="pending")
                reads = [asyncio.ensure_future(query.fresh()) for query in everything(client)]
                await turns()
            for live in watching:
                assert await soon(anext(live, None)) is None
            for read in reads:
                with pytest.raises(BusRequestError) as closed:
                    await soon(read)
                assert closed.value.code == "bus.closed"
            assert transport.scopes != []
        # Each watcher's hold on its resource's scope is let go when the watcher leaves, whatever became of the client.
        assert transport.scopes == []

        # Closed, it gives a watcher of any query nothing, refuses a read of any as closed, and asks the knowledge base nothing.
        asked = len(transport.emitted)
        for query in everything(client):
            async with query as live:
                assert await soon(anext(live, None)) is None
            with pytest.raises(BusRequestError) as closed:
                await soon(query.fresh())
            assert closed.value.code == "bus.closed"
        await turns(20)
        assert len(transport.emitted) == asked

    run(scenario())
