"""`xynolog.testing`: the doubles a consumer's tests are built on, and a client and a session over them, each held to its word.

A double answers what a test told it to and refuses the rest by name. It
never answers with a value of its own making.
"""

import asyncio
import hashlib
import os
from collections.abc import AsyncGenerator, Mapping
from contextlib import aclosing
from dataclasses import replace
from pathlib import Path
from typing import Final, final, override

import pytest
from aio import pass_time, run, soon, turns
from json_values import JsonObject
from kb import conversation, conversation_run
from pydantic import JsonValue
from tokens import token

from xynolog import service_texts
from xynolog._option_defaults import TESTING_CREATE_TEST_SESSION_KB
from xynolog.bus import request
from xynolog.channels import BECKON_FOCUS, BRIDGED_CHANNELS
from xynolog.client import CachePersistence, ClientTiming, XynologClient
from xynolog.errors import BusRequestError, TransportError, XynologError
from xynolog.identifiers import AnnotationId, ConversationId, ResourceId, RunId, TurnId
from xynolog.model import written
from xynolog.operations import BROWSE_RESOURCE_REQUESTED, GATHER_REQUESTED, GATHER_RESOURCE_REQUESTED, MARK_DELETE, MATCH_SEARCH_REQUESTED
from xynolog.session import MemorySignIn, XynologSession
from xynolog.storage import MemoryStorage
from xynolog.storage_keys import cache_key, person_key
from xynolog.testing import (
    Delay,
    Deliver,
    DropReply,
    DuplicateReply,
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
    RejectEmit,
    RequestLogEntry,
    StubGateway,
    TestClient,
    TestSession,
    create_test_client,
    create_test_session,
    retry_key_of,
)
from xynolog.timing import ERRORS_KEPT_FOR_FIRST_READER_COUNT, TransportTiming
from xynolog.transport import ContentTransport, Frame, FrameSink, GatewayOperations, Transport, byte_source_of
from xynolog.types import (
    AccessToken,
    AnchoredTextAbsent,
    ByteSource,
    CacheStatePending,
    CacheStateReady,
    Conversation,
    ConversationRunDetail,
    Delivered,
    FrameRefusal,
    GatheredContext,
    GetAnnotationsResponse,
    GetResourceResponse,
    HealthResponse,
    HttpEndpoint,
    Instrument,
    KbTarget,
    MediaUrl,
    ProducedBytes,
    PutAnchoredTextRequest,
    PutBinaryRequest,
    PutGivenTextRequest,
    PutMessageRequest,
    PutRepresentationRequest,
    ResourceRepresentation,
    StatusResponse,
    StoredSession,
    UploadProgress,
    UploadProgressFinished,
    UploadProgressProgress,
    UploadProgressStarted,
    UserResponse,
)

RESOURCE, OTHER = ResourceId("res-1"), ResourceId("res-2")
ASKED: JsonObject = {"resourceId": "res-1"}
WITHIN_MS = ClientTiming().bus_request_timeout_ms
"""How long a request by name has here: the table's, as a client keeps it."""
ASK = "browse:resource-requested"
DESCRIBED: JsonObject = {"@context": "https://schema.org", "@id": "res-1", "name": "A resource", "representations": []}
GATHERED: JsonObject = {"focus": {"kind": "resource", "resource": DESCRIBED}, "graph": {"nodes": [], "edges": []}, "metadata": {}}


@final
class Carried(FrameSink):
    """What a transport carried, as it carried it."""

    def __init__(self) -> None:
        self.channels: list[str] = []

    @override
    def deliver(self, frame: Frame | FrameRefusal) -> None:
        self.channels.append(frame.channel)


async def asked(transport: Transport, payload: JsonObject | None = None, timeout_ms: int = 5000) -> JsonValue:
    """What a request for a resource is answered with: its `response`."""
    answer = await soon(request(transport, BROWSE_RESOURCE_REQUESTED, ASKED if payload is None else payload, timeout_ms=timeout_ms))
    return answer.get("response")


# ── The transport ───────────────────────────────────────────────────────


def test_the_doubles_are_what_a_client_is_built_over() -> None:
    # Each is the protocol it stands in for: a checker refuses these lines for one that is not.
    transport: Transport = FaultyTransport(channels=BRIDGED_CHANNELS)
    content: ContentTransport = InMemoryContent()
    gateway: GatewayOperations = StubGateway()
    assert transport.base_url == "faulty://simulator"
    assert isinstance(content, InMemoryContent)
    assert isinstance(gateway, StubGateway)


def test_a_request_is_answered_with_what_was_queued_for_its_operation_one_each_in_order() -> None:
    async def scenario() -> None:
        transport = FaultyTransport(channels=BRIDGED_CHANNELS)
        transport.queue_reply(ASK, [{"n": 1}, None])
        transport.queue_reply(ASK, [{"n": 3}])
        transport.queue_reply("mark:delete", [{"annotationId": "ann-1"}])
        assert await asked(transport) == {"n": 1}
        # A reply that carries no response.
        assert await soon(request(transport, BROWSE_RESOURCE_REQUESTED, ASKED, timeout_ms=WITHIN_MS)) == {}
        assert await asked(transport) == {"n": 3}
        assert (await soon(request(transport, MARK_DELETE, {"annotationId": "ann-1"}, timeout_ms=WITHIN_MS))) == {
            "response": {"annotationId": "ann-1"}
        }
        assert transport.pending_replies == []
        await transport.close()

    run(scenario())


def test_a_request_nothing_was_scripted_for_is_refused_by_name_and_is_still_on_record() -> None:
    async def scenario() -> None:
        transport = FaultyTransport(channels=BRIDGED_CHANNELS)
        with pytest.raises(TransportError) as refused:
            await asked(transport)
        assert refused.value.code == "error"
        assert str(refused.value) == (
            'No response scripted for bus operation "browse:resource-requested". '
            'Script one with queue_reply("browse:resource-requested", ...) or build the transport with a make_response that answers it.'
        )
        # It was sent: what a caller sent is judged whether or not anything answered.
        assert [(frame.channel, frame.payload) for frame in transport.emitted] == [(ASK, ASKED)]
        assert [entry.channel for entry in transport.request_log] == [ASK]
        assert transport.pending_replies == []
        await transport.close()

    run(scenario())


def test_what_no_queued_response_answers_the_transports_own_gateway_does() -> None:
    async def scenario() -> None:
        said: list[tuple[str, Mapping[str, JsonValue]]] = []

        def gateway(operation: str, payload: Mapping[str, JsonValue]) -> JsonValue | None:
            said.append((operation, payload))
            return None if operation == "mark:delete" else {"for": operation}

        transport = FaultyTransport(channels=BRIDGED_CHANNELS, make_response=gateway)
        transport.queue_reply(ASK, [{"queued": True}])
        assert await asked(transport) == {"queued": True}
        assert await asked(transport) == {"for": ASK}
        assert await soon(request(transport, MARK_DELETE, {"annotationId": "ann-1"}, timeout_ms=WITHIN_MS)) == {}
        # Asked only for what nothing was queued for.
        assert said == [(ASK, ASKED), ("mark:delete", {"annotationId": "ann-1"})]
        await transport.close()

    run(scenario())


def test_a_reply_that_names_what_it_answers_for_names_what_its_request_named() -> None:
    """Three replies carry an id beside their response: the one their request stated, as a gateway's do."""

    async def scenario() -> None:
        transport = FaultyTransport(channels=BRIDGED_CHANNELS, make_response=lambda operation, _: {"for": operation})
        transport.queue_reply("gather:resource-requested", [{"queued": True}])
        gathered = await soon(
            request(
                transport,
                GATHER_RESOURCE_REQUESTED,
                {"resourceId": "res-1", "options": {}},
                timeout_ms=WITHIN_MS,
            )
        )
        assert gathered == {"resourceId": "res-1", "response": {"queued": True}}
        # So does a reply the transport's own gateway makes, and each of the other two that names what it answers for.
        around = await soon(
            request(
                transport,
                GATHER_REQUESTED,
                {"annotationId": "ann-1", "resourceId": "res-1"},
                timeout_ms=WITHIN_MS,
            )
        )
        assert around == {"annotationId": "ann-1", "response": {"for": "gather:requested"}}
        found = await soon(
            request(
                transport,
                MATCH_SEARCH_REQUESTED,
                {"resourceId": "res-1", "referenceId": "ann-1", "context": {}},
                timeout_ms=WITHIN_MS,
            )
        )
        assert found == {"referenceId": "ann-1", "response": {"for": "match:search-requested"}}
        # A reply that names nothing is its response and no more.
        assert await soon(request(transport, BROWSE_RESOURCE_REQUESTED, ASKED, timeout_ms=WITHIN_MS)) == {"response": {"for": ASK}}
        # A request that does not state what its reply names cannot be answered, and that is said.
        with pytest.raises(TransportError, match='the reply to gather:resource-requested names "resourceId"'):
            await soon(request(transport, GATHER_RESOURCE_REQUESTED, {"options": {}}, timeout_ms=WITHIN_MS))
        await transport.close()

        # So a client's own call is answered by what a test queued, with nothing delivered by hand.
        made = create_test_client(timing=ClientTiming())
        made.transport.queue_reply("gather:resource-requested", [GATHERED])
        async with made.client as client:
            assert await soon(client.gather.resource(RESOURCE)) == GatheredContext.model_validate(GATHERED)
        await made.transport.close()

    run(scenario())


def test_each_request_in_turn_meets_the_next_action_of_the_schedule_and_the_schedule_comes_round_again() -> None:
    async def scenario() -> None:
        transport = FaultyTransport([Deliver(), DropReply(), Delay(200), DuplicateReply(), RejectEmit()], channels=BRIDGED_CHANNELS)
        transport.queue_reply(ASK, [{"n": n} for n in range(1, 6)])

        # Its reply is delivered.
        assert await asked(transport) == {"n": 1}

        # Its reply is lost: the gateway answered, and the wire ate it.
        with pytest.raises(BusRequestError) as lost:
            await asked(transport, timeout_ms=30)
        assert lost.value.code == "bus.timeout"

        # Its reply is delivered after that long, and not before.
        waiting = asyncio.ensure_future(request(transport, BROWSE_RESOURCE_REQUESTED, ASKED, timeout_ms=WITHIN_MS))
        await pass_time(0.15, step=0.05)
        assert not waiting.done()
        await pass_time(0.1, step=0.05)
        assert (await soon(waiting)).get("response") == {"n": 3}

        # Its reply is delivered twice: the request resolves once, and the second reaches nobody.
        heard = transport.frames("browse:resource-result")
        assert await asked(transport) == {"n": 4}
        await turns()
        assert [(await soon(anext(heard))).payload, (await soon(anext(heard))).payload] == [{"response": {"n": 4}}] * 2
        assert transport.pending_replies == []

        # The emit itself is refused: the request never reaches the gateway, so nothing queued is spent.
        with pytest.raises(TransportError) as rejected:
            await asked(transport)
        assert (rejected.value.code, str(rejected.value)) == ("error", f"FaultyTransport: emit rejected by schedule on {ASK}")

        # And the schedule comes round again: delivered, with what the rejected request left queued.
        assert await asked(transport) == {"n": 5}
        assert [entry.action for entry in transport.request_log] == [
            Deliver(),
            DropReply(),
            Delay(200),
            DuplicateReply(),
            RejectEmit(),
            Deliver(),
        ]
        assert len(transport.emitted) == 6
        await transport.close()

    run(scenario())


def test_a_request_the_gateway_refuses_is_answered_on_its_failure_channel_before_anything_queued() -> None:
    async def scenario() -> None:
        transport = FaultyTransport(channels=BRIDGED_CHANNELS)
        transport.queue_reply(ASK, [{"n": 1}])
        transport.refuse_when(
            lambda operation, payload: (
                {"code": "not-found", "message": "no such resource"} if payload.get("resourceId") == "res-2" else None
            )
        )
        with pytest.raises(BusRequestError) as refused:
            await asked(transport, {"resourceId": "res-2"})
        assert (refused.value.code, str(refused.value)) == ("bus.not-found", "no such resource")
        assert refused.value.failure == {"code": "not-found", "message": "no such resource"}
        # What was queued is still there for the request the gateway does not refuse.
        assert await asked(transport) == {"n": 1}
        # The schedule applies to a refusal as to any reply.
        dropping = FaultyTransport([DropReply()], channels=BRIDGED_CHANNELS)
        dropping.refuse_when(lambda operation, payload: {"code": "not-found", "message": "gone"})
        with pytest.raises(BusRequestError) as lost:
            await asked(dropping, timeout_ms=30)
        assert lost.value.code == "bus.timeout"
        await transport.close()
        await dropping.close()

    run(scenario())


def test_what_is_only_sent_is_delivered_to_whoever_listens_and_into_a_clients_bus() -> None:
    async def scenario() -> None:
        transport = FaultyTransport(channels=(*BRIDGED_CHANNELS, ASK))
        client = XynologClient(transport, InMemoryContent(), StubGateway(), timing=ClientTiming())
        heard = transport.frames("beckon:focus")
        on_the_bus = client.bus.frames(BECKON_FOCUS)
        # One subscriber reached: this transport delivers what is emitted through it on a channel its stream names.
        assert await transport.emit("beckon:focus", {"resourceId": "res-1", "annotationId": "ann-1"}, scope=RESOURCE) == 1
        # In the trace its arrival began when the process's tracer records it, as test_telemetry holds, and in none otherwise.
        focus = await soon(anext(heard))
        assert isinstance(focus, Frame), focus
        assert replace(focus, trace=None) == Frame(
            channel="beckon:focus", payload={"resourceId": "res-1", "annotationId": "ann-1"}, scope=RESOURCE
        )
        bussed = await soon(anext(on_the_bus))
        assert isinstance(bussed, Delivered)
        assert bussed.payload.annotation_id == "ann-1"
        # It is no request: the log does not hold it.
        assert transport.request_log == []
        assert [frame.channel for frame in transport.emitted] == ["beckon:focus"]

        # And the schedule does not count it: the first request meets the schedule's first action, whatever was sent before it.
        scheduled = FaultyTransport(
            [Deliver(), RejectEmit()], channels=(*BRIDGED_CHANNELS, ASK), make_response=lambda operation, payload: None
        )
        carried = Carried()
        scheduled.bridge_into(carried)
        await scheduled.emit("beckon:focus", {"resourceId": "res-1", "annotationId": "ann-1"})
        assert await scheduled.emit(ASK, ASKED, correlation_id="cid-1") == 1
        # Its reply comes after the emit has been accepted, as a wire's does.
        assert carried.channels == ["beckon:focus", ASK]
        await turns()
        assert carried.channels == ["beckon:focus", ASK, "browse:resource-result"]
        await scheduled.close()

        # A request is delivered too, as the gateway gives a request to whoever answers it.
        transport.queue_reply(ASK, [None])
        requests = transport.frames(ASK)
        await asked(transport)
        assert (await soon(anext(requests))).payload == ASKED
        await client.close()
        await transport.close()

    run(scenario())


def test_the_log_holds_each_request_as_it_was_sent_and_a_request_made_again_under_one_key() -> None:
    async def scenario() -> None:
        transport = FaultyTransport(channels=BRIDGED_CHANNELS, make_response=lambda operation, payload: None)
        payload: JsonObject = {"resourceId": "res-1", "_trace": "t-1", "_userId": "did:web:example.org:users:alice"}
        await soon(request(transport, BROWSE_RESOURCE_REQUESTED, payload, timeout_ms=WITHIN_MS))
        # Changed by its caller afterwards, what was sent is still what was sent.
        payload["resourceId"] = "res-9"
        await soon(
            request(
                transport,
                BROWSE_RESOURCE_REQUESTED,
                {"_trace": "t-2", "resourceId": "res-1"},
                timeout_ms=WITHIN_MS,
            )
        )
        await soon(request(transport, BROWSE_RESOURCE_REQUESTED, {"resourceId": "res-2"}, timeout_ms=WITHIN_MS))
        first, again, other = transport.request_log
        assert isinstance(first, RequestLogEntry)
        assert (first.channel, first.action, first.payload["resourceId"]) == (ASK, Deliver(), "res-1")
        assert first.correlation_id is not None
        assert first.correlation_id != again.correlation_id
        # One logical request, sent again: what the gateway stamps on a payload is no part of what was asked.
        assert first.retry_key == again.retry_key == retry_key_of(ASK, {"resourceId": "res-1"})
        assert other.retry_key != first.retry_key
        assert retry_key_of("mark:delete", {"resourceId": "res-1"}) != first.retry_key
        assert retry_key_of(ASK, {"b": 1, "a": 2}) == retry_key_of(ASK, {"a": 2, "b": 1})
        await transport.close()

    run(scenario())


def test_a_test_says_what_the_wire_does_its_state_its_failures_and_what_it_carries() -> None:
    async def scenario() -> None:
        transport = FaultyTransport(channels=BRIDGED_CHANNELS)
        assert transport.state.value == "open"
        states = aiter(transport.state)
        assert await soon(anext(states)) == "open"
        transport.set_state("reconnecting")
        assert await soon(anext(states)) == "reconnecting"

        failures = transport.failures()
        failure = TransportError.of_status("refused", 403, None)
        transport.fail(failure)
        assert await soon(anext(failures)) is failure

        # A frame delivered as if the bus had carried it reaches the request that awaits it.
        dropping = FaultyTransport([DropReply()], channels=BRIDGED_CHANNELS, make_response=lambda operation, payload: None)
        asking = asyncio.ensure_future(request(dropping, BROWSE_RESOURCE_REQUESTED, ASKED, timeout_ms=WITHIN_MS))
        await turns()
        (correlation_id,) = dropping.pending_replies
        assert correlation_id == dropping.request_log[0].correlation_id
        dropping.deliver(Frame(channel="browse:resource-result", payload={"response": DESCRIBED}, correlation_id=correlation_id))
        assert (await soon(asking)).get("response") == DESCRIBED
        assert dropping.pending_replies == []
        await transport.close()
        await dropping.close()

    run(scenario())


def test_the_holds_on_each_resources_scope_are_counted() -> None:
    transport = FaultyTransport(channels=BRIDGED_CHANNELS)
    assert (transport.holds(RESOURCE), transport.scopes) == (0, [])
    # In name order, whatever order they were taken in.
    other, one, two = (
        transport.subscribe_to_resource(OTHER),
        transport.subscribe_to_resource(RESOURCE),
        transport.subscribe_to_resource(RESOURCE),
    )
    assert (transport.holds(RESOURCE), transport.holds(OTHER), transport.scopes) == (2, 1, [RESOURCE, OTHER])
    one.release()
    one.release()
    assert (transport.holds(RESOURCE), transport.scopes) == (1, [RESOURCE, OTHER])
    two.release()
    other.release()
    assert (transport.holds(RESOURCE), transport.holds(OTHER), transport.scopes) == (0, 0, [])


def test_a_transport_carries_the_channels_it_is_told_and_a_resources_channels_on_the_scopes_it_holds_and_nothing_else() -> None:
    async def scenario() -> None:
        some = FaultyTransport(channels=["mark:delete-ok", "mark:delete-failed"])
        assert some.is_subscribed("mark:delete-ok")
        assert not some.is_subscribed("browse:resource-result")
        assert not some.is_subscribed("mark:added")
        with pytest.raises(BusRequestError) as unheard:
            some.frames("browse:resource-result")
        assert unheard.value.code == "bus.unsubscribed"
        # A request whose reply could never arrive is refused before it is sent.
        with pytest.raises(BusRequestError) as unsubscribed:
            await asked(some)
        assert unsubscribed.value.code == "bus.unsubscribed"
        assert some.emitted == []

        # What it carries reaches its readers, and the bus it was bridged into; what it does not carry reaches neither.
        carried = Carried()
        some.bridge_into(carried)
        deleted, added = some.frames("mark:delete-ok"), some.frames("mark:added")
        some.deliver(Frame(channel="mark:delete-ok", payload={"n": 1}))
        some.deliver(Frame(channel="browse:resource-result", payload={"n": 2}))
        # A resource's channel is carried on the scope of a resource it holds, and on no other scope, nor on none.
        with some.subscribe_to_resource(RESOURCE):
            some.deliver(Frame(channel="mark:added", payload={"n": 3}, scope=RESOURCE))
            some.deliver(Frame(channel="mark:added", payload={"n": 4}, scope=OTHER))
            some.deliver(Frame(channel="mark:added", payload={"n": 5}))
        some.deliver(Frame(channel="mark:added", payload={"n": 6}, scope=RESOURCE))
        # What it sends comes back to it as what it is delivered does.
        await some.emit("mark:delete-ok", {"n": 7})
        await some.emit("beckon:focus", {"n": 8})
        await some.close()
        assert [frame.payload async for frame in deleted] == [{"n": 1}, {"n": 7}]
        assert [frame.payload async for frame in added] == [{"n": 3}]
        assert carried.channels == ["mark:delete-ok", "mark:added", "mark:delete-ok"]

    run(scenario())


def test_a_closed_transport_has_ended_everything_and_does_nothing_more() -> None:
    async def scenario() -> None:
        transport = FaultyTransport([Delay(100), DropReply()], channels=BRIDGED_CHANNELS)
        transport.queue_reply(ASK, [{"n": 1}, {"n": 2}])
        heard = transport.frames("browse:resource-result")
        failures = transport.failures()
        states = aiter(transport.state)
        assert await soon(anext(states)) == "open"
        delayed = asyncio.ensure_future(request(transport, BROWSE_RESOURCE_REQUESTED, ASKED, timeout_ms=WITHIN_MS))
        unanswered = asyncio.ensure_future(request(transport, BROWSE_RESOURCE_REQUESTED, ASKED, timeout_ms=WITHIN_MS))
        await turns()
        assert len(transport.emitted) == 2

        await transport.close()
        await transport.close()
        assert transport.state.value == "closed"
        # Its state is closed and will be nothing else; every reader's events end; every request still pending fails as closed.
        assert await soon(anext(states)) == "closed"
        assert await soon(anext(states, None)) is None
        assert await soon(anext(heard, None)) is None
        assert await soon(anext(failures, None)) is None
        for pending in (delayed, unanswered):
            with pytest.raises(BusRequestError) as closed:
                await soon(pending)
            assert closed.value.code == "bus.closed"

        # Nothing is sent, delivered, failed or changed after: the reply that was on its way never comes.
        assert await transport.emit("beckon:focus", {"resourceId": "res-1", "annotationId": "ann-1"}) is None
        assert len(transport.emitted) == 2
        transport.deliver(Frame(channel="beckon:focus", payload={"resourceId": "res-1"}))
        transport.fail(TransportError("error", "after the end"))
        transport.set_state("open")
        await pass_time(0.2, step=0.05)
        assert transport.state.value == "closed"
        assert await soon(anext(transport.frames("beckon:focus"), None)) is None
        assert await soon(anext(transport.failures(), None)) is None

    run(scenario())


def test_the_first_listener_to_its_failures_is_given_the_latest_met_before_it_came_and_what_nobody_read_is_dropped_as_it_closes() -> None:
    beyond = 3
    met = [
        TransportError("unavailable", f"request {serial} unanswered") for serial in range(ERRORS_KEPT_FOR_FIRST_READER_COUNT + beyond + 1)
    ]

    async def scenario() -> None:
        transport = FaultyTransport(channels=BRIDGED_CHANNELS)
        for each in met[:-1]:
            transport.fail(each)
        first, later = transport.failures(), transport.failures()
        transport.fail(met[-1])
        await transport.close()
        assert [error async for error in first] == met[beyond:]
        assert [error async for error in later] == met[-1:]

        unread = FaultyTransport(channels=BRIDGED_CHANNELS)
        unread.fail(met[0])
        await unread.close()
        assert [error async for error in unread.failures()] == []

    run(scenario())


# ── Content ─────────────────────────────────────────────────────────────


def test_content_in_memory_keeps_what_it_is_given_gives_it_back_and_refuses_what_nobody_stored() -> None:
    async def scenario() -> None:
        content = InMemoryContent()
        # Nothing stored: refused as a gateway refuses, naming the resource, with no bytes of the double's making.
        for read, what in (
            (content.get_binary(RESOURCE), "content"),
            (content.get_binary_stream(RESOURCE), "content"),
            (content.get_anchored_text(RESOURCE), "anchored text"),
            (content.get_resource_graph(RESOURCE), "description"),
            (content.get_annotations(RESOURCE), "annotations"),
        ):
            with pytest.raises(TransportError) as missing:
                await read
            assert (missing.value.code, missing.value.status) == ("not-found", 404)
            assert str(missing.value) == f"InMemoryContent: no {what} stored for res-1"

        page = ResourceRepresentation(data=b"# A page", content_type="text/markdown")
        content.seed(RESOURCE, page)
        graph = GetResourceResponse.model_validate({"resource": DESCRIBED, "annotations": []})
        content.seed_graph(RESOURCE, graph)
        text = AnchoredTextAbsent(kind="not-yet")
        content.seed_anchored_text(RESOURCE, text)
        annotations = GetAnnotationsResponse.model_validate({"annotations": [], "total": 0})
        content.seed_annotations(RESOURCE, annotations)
        assert await content.get_binary(RESOURCE) == page
        streamed = await content.get_binary_stream(RESOURCE)
        assert streamed.content_type == "text/markdown"
        async with aclosing(streamed.stream) as pieces:
            assert [piece async for piece in pieces] == [b"# A page"]
        assert await content.get_anchored_text(RESOURCE) is text
        assert await content.get_resource_graph(RESOURCE) is graph
        assert await content.get_annotations(RESOURCE) is annotations
        with pytest.raises(TransportError):
            await content.get_binary(OTHER)

        # An upload is kept under an id of the double's making, and reports its size, that all of it was sent, and the resource made.
        put = PutBinaryRequest(name="Notes", file=byte_source_of(b"some notes"), format="text/plain", storage_uri="file://notes.txt")
        upload = content.put_binary(put)
        reports = [progress async for progress in upload]
        created = await upload
        assert created.resource_id == "test-content-2"
        assert reports == [
            UploadProgressStarted(phase="started", total_bytes=10),
            UploadProgressProgress(phase="progress", bytes_uploaded=10, total_bytes=10),
            UploadProgressFinished(phase="finished", resource_id=created.resource_id),
        ]
        assert await content.get_binary(created.resource_id) == ResourceRepresentation(data=b"some notes", content_type="text/plain")
        elsewhere = replace(put, storage_uri="file://notes-2.txt")
        assert (await content.put_binary(elsewhere)).resource_id == "test-content-3"

        # Every call, in order, answered or not.
        assert content.calls == [
            GetBinary(RESOURCE, None),
            GetBinaryStream(RESOURCE, None),
            GetAnchoredText(RESOURCE),
            GetResourceGraph(RESOURCE),
            GetAnnotations(RESOURCE),
            GetBinary(RESOURCE, None),
            GetBinaryStream(RESOURCE, None),
            GetAnchoredText(RESOURCE),
            GetResourceGraph(RESOURCE),
            GetAnnotations(RESOURCE),
            GetBinary(OTHER, None),
            PutBinary(put, b"some notes", ()),
            GetBinary(ResourceId("test-content-2"), None),
            PutBinary(elsewhere, b"some notes", ()),
        ]

    run(scenario())


def test_content_in_memory_makes_one_resource_of_a_turn_s_message_and_one_of_a_text_however_often_each_is_put() -> None:
    async def scenario() -> None:
        content = InMemoryContent()
        content.seed(RESOURCE, ResourceRepresentation(data=b"# A page", content_type="text/markdown"))
        here, there = ConversationId("c-1"), ConversationId("c-2")
        asked = PutMessageRequest(
            name="Asked", file=byte_source_of(b"Where?"), format="text/plain", instrument=[Instrument(name="notes-app")]
        )
        upload = content.put_message(here, TurnId("t-1"), asked)
        reports = [progress async for progress in upload]
        made = (await upload).resource_id
        assert made == "test-content-2"
        assert reports == [
            UploadProgressStarted(phase="started", total_bytes=6),
            UploadProgressProgress(phase="progress", bytes_uploaded=6, total_bytes=6),
            UploadProgressFinished(phase="finished", resource_id=made),
        ]
        # A turn is named by its conversation and its own id: sent again it is the same one, and another turn is another.
        assert [
            (await content.put_message(of, TurnId(turn), asked)).resource_id for of, turn in ((here, "t-1"), (here, "t-2"), (there, "t-1"))
        ] == ["test-content-2", "test-content-3", "test-content-4"]

        briefly = PutGivenTextRequest(made_as="instructions", file=byte_source_of(b"Answer briefly."))
        tools = PutGivenTextRequest(made_as="tool-definitions", file=byte_source_of(b"[]"))
        given = [(await content.put_given_text(text)).resource_id for text in (briefly, briefly, tools)]
        assert given == ["test-content-5", "test-content-5", "test-content-6"]

        # Each is read as any resource is, and a resource uploaded after them is another.
        for resource, data, content_type in (
            (made, b"Where?", "text/plain"),
            (given[0], b"Answer briefly.", "text/plain"),
            (given[2], b"[]", "application/json"),
        ):
            assert await content.get_binary(resource) == ResourceRepresentation(data=data, content_type=content_type)
        put = PutBinaryRequest(name="Notes", file=byte_source_of(b"some notes"), format="text/plain", storage_uri="file://notes.txt")
        assert (await content.put_binary(put)).resource_id == "test-content-7"

        # Every sending is a call, whether or not it made anything.
        assert content.calls[:4] == [
            PutMessage(here, TurnId("t-1"), asked, b"Where?"),
            PutMessage(here, TurnId("t-1"), asked, b"Where?"),
            PutMessage(here, TurnId("t-2"), asked, b"Where?"),
            PutMessage(there, TurnId("t-1"), asked, b"Where?"),
        ]
        assert content.calls[4:7] == [
            PutGivenText(briefly, b"Answer briefly."),
            PutGivenText(briefly, b"Answer briefly."),
            PutGivenText(tools, b"[]"),
        ]

    run(scenario())


def test_content_in_memory_gives_a_conversation_and_a_run_as_each_was_seeded_and_refuses_one_nobody_seeded() -> None:
    async def scenario() -> None:
        content = InMemoryContent()
        held = Conversation.model_validate(conversation("c-1"))
        made = ConversationRunDetail.model_validate(conversation_run("c-1", "run-1"))
        for read, what in (
            (content.get_conversation(ConversationId("c-1")), "conversation stored for c-1"),
            (content.get_conversation_run(ConversationId("c-1"), RunId("run-1")), "run stored for c-1/run-1"),
        ):
            with pytest.raises(TransportError) as missing:
                await read
            assert (missing.value.code, missing.value.status) == ("not-found", 404)
            assert str(missing.value) == f"InMemoryContent: no {what}"

        content.seed_conversation(held)
        content.seed_conversation_run(made)
        assert await content.get_conversation(ConversationId("c-1")) is held
        assert await content.get_conversation_run(ConversationId("c-1"), RunId("run-1")) is made
        # A run's id is its own within its conversation: another conversation's is another.
        with pytest.raises(TransportError):
            await content.get_conversation_run(ConversationId("c-2"), RunId("run-1"))
        # A message put to a turn is no part of a conversation a test seeded.
        asked = PutMessageRequest(name="Asked", file=byte_source_of(b"Where?"), format="text/plain")
        await content.put_message(ConversationId("c-1"), TurnId("t-1"), asked)
        assert await content.get_conversation(ConversationId("c-1")) is held
        assert content.calls == [
            GetConversation(ConversationId("c-1")),
            GetConversationRun(ConversationId("c-1"), RunId("run-1")),
            GetConversation(ConversationId("c-1")),
            GetConversationRun(ConversationId("c-1"), RunId("run-1")),
            GetConversationRun(ConversationId("c-2"), RunId("run-1")),
            PutMessage(ConversationId("c-1"), TurnId("t-1"), asked, b"Where?"),
            GetConversation(ConversationId("c-1")),
        ]

    run(scenario())


def the_outline(file: ByteSource) -> PutRepresentationRequest:
    return PutRepresentationRequest(
        file=file,
        format="text/markdown",
        rel="source",
        storage_uri="file://outline.md",
        language="en",
        instrument=[Instrument(name="notes-app", version="3.1")],
    )


def test_content_in_memory_keeps_every_file_of_a_resource_and_gives_each_by_its_checksum() -> None:
    thumbnail = PutRepresentationRequest(
        file=byte_source_of(b"small"), format="image/png", rel="thumbnail", storage_uri="file://thumbnail.png"
    )
    put = PutBinaryRequest(
        name="Notes",
        file=byte_source_of(b"some notes"),
        format="text/plain",
        storage_uri="file://notes.txt",
        representations=[thumbnail],
    )
    outline = the_outline(byte_source_of(b"# Notes"))

    async def scenario() -> None:
        content = InMemoryContent()
        upload = content.put_binary(put)
        reports = [progress async for progress in upload]
        resource = (await upload).resource_id
        # One upload, one count: its size is that of its files together.
        assert reports == [
            UploadProgressStarted(phase="started", total_bytes=15),
            UploadProgressProgress(phase="progress", bytes_uploaded=15, total_bytes=15),
            UploadProgressFinished(phase="finished", resource_id=resource),
        ]

        adding = content.put_representation(resource, outline)
        reports = [progress async for progress in adding]
        assert reports == [
            UploadProgressStarted(phase="started", total_bytes=7),
            UploadProgressProgress(phase="progress", bytes_uploaded=7, total_bytes=7),
            UploadProgressFinished(phase="finished", resource_id=resource),
        ]
        checksum = hashlib.sha256(b"# Notes").hexdigest()
        assert written((await adding).representation) == {
            "mediaType": "text/markdown",
            "rel": "source",
            "storageUri": "file://outline.md",
            "language": "en",
            "checksum": checksum,
            "byteSize": 7,
            "instrument": [{"name": "notes-app", "version": "3.1"}],
        }

        display = ResourceRepresentation(data=b"some notes", content_type="text/plain")
        kept = {b"some notes": "text/plain", b"small": "image/png", b"# Notes": "text/markdown"}
        for data, content_type in kept.items():
            by_checksum = hashlib.sha256(data).hexdigest()
            assert await content.get_binary(resource, by_checksum) == ResourceRepresentation(data=data, content_type=content_type)
            streamed = await content.get_binary_stream(resource, by_checksum)
            async with aclosing(streamed.stream) as pieces:
                assert [piece async for piece in pieces] == [data]
        # A read that names none is of the display, whatever was added since.
        assert await content.get_binary(resource) == display
        # What another resource holds is not this one's.
        with pytest.raises(TransportError) as missing:
            await content.get_binary(OTHER, checksum)
        assert str(missing.value) == f"InMemoryContent: no content with the checksum {checksum} stored for res-2"
        assert content.calls[:2] == [PutBinary(put, b"some notes", (b"small",)), PutRepresentation(resource, outline, b"# Notes")]
        assert content.calls[-1] == GetBinary(OTHER, checksum)

    run(scenario())


def test_content_in_memory_stores_bytes_a_resource_holds_once_and_gives_the_representation_that_holds_them() -> None:
    def again(data: bytes) -> PutRepresentationRequest:
        return PutRepresentationRequest(file=byte_source_of(data), format="application/json", rel="other", storage_uri="file://again.json")

    def as_uploaded(data: bytes, **said: JsonValue) -> JsonObject:
        return {**said, "checksum": hashlib.sha256(data).hexdigest(), "byteSize": len(data)}

    put = PutBinaryRequest(
        name="Notes",
        file=byte_source_of(b"some notes"),
        format="text/plain",
        storage_uri="file://notes.txt",
        language="en",
        instrument=[Instrument(name="Apple Pencil")],
        # The second of these is the first again, and the third the display.
        representations=[the_outline(byte_source_of(b"# Notes")), again(b"# Notes"), again(b"some notes")],
    )

    async def scenario() -> None:
        content = InMemoryContent()
        resource = (await content.put_binary(put)).resource_id
        display = as_uploaded(
            b"some notes",
            mediaType="text/plain",
            rel="display",
            storageUri="file://notes.txt",
            language="en",
            instrument=[{"name": "Apple Pencil"}],
        )
        outline = as_uploaded(
            b"# Notes",
            mediaType="text/markdown",
            rel="source",
            storageUri="file://outline.md",
            language="en",
            instrument=[{"name": "notes-app", "version": "3.1"}],
        )
        added = as_uploaded(b"{}", mediaType="application/json", rel="other", storageUri="file://again.json")
        for data, held in ((b"some notes", display), (b"# Notes", outline), (b"{}", added)):
            for _ in range(2):
                answered = await content.put_representation(resource, again(data))
                assert written(answered.representation) == held
                read = await content.get_binary(resource, hashlib.sha256(data).hexdigest())
                assert read == ResourceRepresentation(data=data, content_type=str(held["mediaType"]))

        # What a test seeded says nothing of where it is stored.
        content.seed(RESOURCE, ResourceRepresentation(data=b"seeded", content_type="text/plain"))
        seeded = as_uploaded(b"seeded", mediaType="text/plain", rel="display")
        assert written((await content.put_representation(RESOURCE, again(b"seeded"))).representation) == seeded

    run(scenario())


NO_TEXT: Final = b'{"declined":"no-text-layer"}'
"""An anchored text, the smallest there is."""
LOCKED: Final = b'{"declined":"encrypted"}'
"""Another."""


def seeded_paper(content: InMemoryContent) -> str:
    """The checksum of the bytes of the PDF that `RESOURCE` now is."""
    content.seed(RESOURCE, ResourceRepresentation(data=b"paper", content_type="application/pdf"))
    checksum = content.representations(RESOURCE)[0].checksum
    assert checksum is not None
    return checksum


def a_text(data: bytes, of: str, replaces: str | None = None) -> PutAnchoredTextRequest:
    return PutAnchoredTextRequest(file=byte_source_of(data), content_checksum=of, replaces=replaces)


def test_an_anchored_text_put_to_content_in_memory_is_one_of_its_resource_s_files() -> None:
    async def scenario() -> None:
        made = create_test_client(timing=ClientTiming())
        display = seeded_paper(made.content)
        text = replace(a_text(NO_TEXT, display), language="en", instrument=[Instrument(name="a reader")])
        async with made.client as client:
            uploading = client.yield_.anchored_text(RESOURCE, text)
            reports = [progress async for progress in uploading]
            added = (await uploading).representation
            assert reports[-1] == UploadProgressFinished(phase="finished", resource_id=RESOURCE)
            # Nobody names where it is kept, so nothing says so.
            assert written(added) == {
                "mediaType": "application/vnd.xynolog.anchored-text+json",
                "rel": "anchored-text",
                "language": "en",
                "checksum": hashlib.sha256(NO_TEXT).hexdigest(),
                "byteSize": len(NO_TEXT),
                "contentChecksum": display,
                "instrument": [{"name": "a reader"}],
            }
            assert made.content.representations(RESOURCE)[1:] == [added]
            assert (await made.content.get_binary(RESOURCE, added.checksum)).data == NO_TEXT
            # What is read as the resource's text is what a test seeded: the double unpacks nothing it was given.
            with pytest.raises(TransportError) as unseeded:
                await soon(client.browse.resource_anchored_text(RESOURCE))
            assert unseeded.value.code == "not-found"
        assert made.content.calls == [
            PutAnchoredText(RESOURCE, text, NO_TEXT),
            GetBinary(RESOURCE, added.checksum),
            GetAnchoredText(RESOURCE),
        ]

    run(scenario())


def test_an_anchored_text_put_to_content_in_memory_takes_the_place_of_the_one_it_names_alone() -> None:
    async def scenario() -> None:
        content = InMemoryContent()
        display = seeded_paper(content)
        outline = (await content.put_representation(RESOURCE, the_outline(byte_source_of(LOCKED)))).representation
        first = (await content.put_anchored_text(RESOURCE, a_text(NO_TEXT, display))).representation
        for names in (None, "a text that was never there"):
            with pytest.raises(TransportError) as refused:
                await content.put_anchored_text(RESOURCE, a_text(LOCKED, display, names))
            assert (refused.value.code, refused.value.status) == ("conflict", 409)
            assert refused.value.message == service_texts.archivist_messages_http_representation_text_replaced(checksum=str(first.checksum))
            # One sent again is there already, whatever it names.
            again = await content.put_anchored_text(RESOURCE, a_text(NO_TEXT, display, names))
            assert again.representation == first
        second = (await content.put_anchored_text(RESOURCE, a_text(LOCKED, display, first.checksum))).representation
        # The bytes of another of its files are no reason to write over that file.
        assert content.representations(RESOURCE)[1:] == [outline, second]
        with pytest.raises(TransportError) as gone:
            await content.get_binary(RESOURCE, first.checksum)
        assert gone.value.code == "not-found"

    run(scenario())


def test_an_anchored_text_that_is_none_or_is_of_another_content_is_refused_as_a_knowledge_base_refuses_it() -> None:
    async def scenario() -> None:
        content = InMemoryContent()
        display = seeded_paper(content)
        content.seed(OTHER, ResourceRepresentation(data=b"picture", content_type="image/png"))
        never = hashlib.sha256(b"never").hexdigest()
        for resource, text, status, says in (
            (RESOURCE, a_text(b"no text", display), 400, "The file is not an anchored text: it is no JSON"),
            (OTHER, a_text(NO_TEXT, never), 400, service_texts.archivist_messages_http_representation_text_not_derived(type="image/png")),
            (RESOURCE, a_text(NO_TEXT, never), 400, service_texts.archivist_messages_http_representation_text_of_other_content()),
            (
                RESOURCE,
                a_text(NO_TEXT, display, never),
                409,
                service_texts.archivist_messages_http_representation_text_replaced(checksum="none"),
            ),
            (ResourceId("res-3"), a_text(NO_TEXT, display), 404, "InMemoryContent: no content stored for res-3"),
        ):
            with pytest.raises(TransportError) as refused:
                await content.put_anchored_text(resource, text)
            assert (refused.value.status, refused.value.message) == (status, says)
            assert len(content.representations(resource)) <= 1

    run(scenario())


def test_content_in_memory_refuses_a_file_at_a_place_another_has_and_keeps_nothing_of_its_upload() -> None:
    def beside(data: bytes, storage_uri: str) -> PutRepresentationRequest:
        return replace(the_outline(byte_source_of(data)), storage_uri=storage_uri)

    def put(data: bytes, storage_uri: str, *further: PutRepresentationRequest) -> PutBinaryRequest:
        return PutBinaryRequest(
            name="Notes", file=byte_source_of(data), format="text/plain", storage_uri=storage_uri, representations=list(further) or None
        )

    async def scenario() -> None:
        content = InMemoryContent()
        resource = (await content.put_binary(put(b"notes", "file://a.txt", beside(b"outline", "file://a.md")))).resource_id
        for refused, place in (
            # The bytes the other resource has there are no reason to share its file.
            (put(b"notes", "file://a.txt"), "file://a.txt"),
            (put(b"other", "file://a.md"), "file://a.md"),
            (put(b"other", "file://b.txt", beside(b"more", "file://a.md")), "file://a.md"),
            (put(b"other", "file://b.txt", beside(b"more", "file://b.txt")), "file://b.txt"),
            (put(b"other", "file://b.txt", beside(b"more", "file://b.md"), beside(b"last", "file://b.md")), "file://b.md"),
            (beside(b"more", "file://a.txt"), "file://a.txt"),
        ):
            with pytest.raises(TransportError) as taken:
                await (
                    content.put_binary(refused) if isinstance(refused, PutBinaryRequest) else content.put_representation(resource, refused)
                )
            assert (taken.value.code, taken.value.status) == ("conflict", 409)
            assert str(taken.value) == f"Another file is at this storage URI: {place}"
        # Each was made, as a call that is answered is.
        assert len(content.calls) == 7

        # Nothing of a refused upload was stored: its own place is free, and its id.
        # Its further file has the display's bytes, which the resource holds already.
        following = await content.put_binary(put(b"other", "file://b.txt", beside(b"other", "file://a.txt")))
        assert following.resource_id == "test-content-2"
        with pytest.raises(TransportError) as taken:
            await content.put_representation(resource, beside(b"more", "file://b.txt"))
        assert (taken.value.code, str(taken.value)) == ("conflict", "Another file is at this storage URI: file://b.txt")
        held = await content.put_representation(resource, beside(b"outline", "file://b.txt"))
        assert held.representation.storage_uri == "file://a.md"

    run(scenario())


def test_content_in_memory_refuses_a_file_added_to_a_resource_nobody_stored_and_keeps_nothing_of_it() -> None:
    outline = the_outline(byte_source_of(b"# Notes"))

    async def scenario() -> None:
        content = InMemoryContent()
        with pytest.raises(TransportError) as missing:
            await content.put_representation(OTHER, outline)
        assert (missing.value.code, missing.value.status) == ("not-found", 404)
        assert str(missing.value) == "InMemoryContent: no content stored for res-2"
        assert content.calls == [PutRepresentation(OTHER, outline, b"# Notes")]
        with pytest.raises(TransportError):
            await content.get_binary(OTHER, hashlib.sha256(b"# Notes").hexdigest())

    run(scenario())


def test_content_in_memory_keeps_a_held_file_s_bytes_and_reports_its_size(tmp_path: Path) -> None:
    held = tmp_path / "notes.txt"
    held.write_bytes(b"some notes")

    async def scenario() -> None:
        content = InMemoryContent()
        upload = content.put_binary(PutBinaryRequest(name="Notes", file=held, format="text/plain", storage_uri="file://notes.txt"))
        reports = [progress async for progress in upload]
        created = await upload
        assert reports[:2] == [
            UploadProgressStarted(phase="started", total_bytes=10),
            UploadProgressProgress(phase="progress", bytes_uploaded=10, total_bytes=10),
        ]
        assert await content.get_binary(created.resource_id) == ResourceRepresentation(data=b"some notes", content_type="text/plain")

    run(scenario())


@final
class FailingNotes:
    """A source of `some notes` that fails as `how` says. It counts how often it is opened, and how often an opening is released."""

    def __init__(self, how: str) -> None:
        self._how = how
        self.opened = 0
        self.released = 0
        self.error: Final[Exception | None] = {
            "cannot be opened": OSError("the disk is gone"),
            "a read fails": OSError("the disk is gone"),
        }.get(how)
        """What it raises, where it raises anything."""
        stated = {"gives more than it states": 9, "gives fewer than it states": 11}
        self.source: ByteSource = ProducedBytes(open=self._open, length=stated.get(how, 10))

    def _open(self) -> AsyncGenerator[bytes]:
        self.opened += 1
        if self._how == "cannot be opened" and self.error is not None:
            raise self.error
        return self._read()

    async def _read(self) -> AsyncGenerator[bytes]:
        try:
            yield b"some "
            if self.error is not None:
                raise self.error
            yield b"notes"
        finally:
            self.released += 1


@pytest.mark.parametrize("how", ["cannot be opened", "a read fails", "gives more than it states", "gives fewer than it states"])
def test_content_in_memory_fails_an_upload_whose_source_fails_as_an_error_caused_by_it_releases_its_opening_and_stores_nothing(
    how: str,
) -> None:
    failing = FailingNotes(how)

    async def scenario() -> TransportError:
        content = InMemoryContent()
        with pytest.raises(TransportError) as failed:
            await content.put_binary(
                PutBinaryRequest(name="Notes", file=failing.source, format="text/plain", storage_uri="file://notes.txt")
            )
        assert content.calls == []
        return failed.value

    failed = run(scenario())
    assert failed.code == "error"
    assert failed.message.startswith("InMemoryContent: the upload of Notes was not sent: its source ")
    assert failed.__cause__ is failing.error
    assert failing.opened == 1
    assert failing.released == (0 if how == "cannot be opened" else 1)


def test_content_in_memory_stores_nothing_of_an_upload_one_of_whose_further_files_fails() -> None:
    further, added = FailingNotes("a read fails"), FailingNotes("a read fails")

    async def scenario() -> None:
        content = InMemoryContent()
        upload = PutBinaryRequest(
            name="Notes",
            file=byte_source_of(b"some notes"),
            format="text/plain",
            storage_uri="file://notes.txt",
            representations=[the_outline(further.source)],
        )
        with pytest.raises(TransportError) as failed:
            await content.put_binary(upload)
        assert failed.value.__cause__ is further.error
        with pytest.raises(TransportError) as unread:
            await content.put_representation(RESOURCE, the_outline(added.source))
        assert unread.value.message.startswith("InMemoryContent: the upload of file://outline.md was not sent: its source ")
        assert unread.value.__cause__ is added.error
        assert content.calls == []

    run(scenario())
    assert (further.opened, further.released, added.opened, added.released) == (1, 1, 1, 1)


@pytest.mark.parametrize("held", ["missing", "a directory", "a device"])
def test_content_in_memory_fails_an_upload_of_a_held_file_that_cannot_be_opened_as_an_error_caused_by_it(tmp_path: Path, held: str) -> None:
    path = {"missing": tmp_path / "gone.txt", "a directory": tmp_path, "a device": Path(os.devnull)}[held]

    async def scenario() -> tuple[TransportError, list[UploadProgress]]:
        content = InMemoryContent()
        upload = content.put_binary(PutBinaryRequest(name="Notes", file=path, format="text/plain", storage_uri="file://notes.txt"))
        reports = [progress async for progress in upload]
        with pytest.raises(TransportError) as failed:
            await upload
        return failed.value, reports

    failed, reports = run(scenario())
    # A file that cannot be opened has no size: its upload begins stating none.
    assert reports == [UploadProgressStarted(phase="started")]
    assert failed.code == "error"
    assert failed.message.startswith("InMemoryContent: the upload of Notes was not sent: its source could not be opened: ")
    if held == "a device":
        assert (failed.message, failed.__cause__) == (
            "InMemoryContent: the upload of Notes was not sent: its source could not be opened: it is not a regular file",
            None,
        )
    else:
        assert isinstance(failed.__cause__, FileNotFoundError if held == "missing" else IsADirectoryError)


# ── The gateway's own operations ────────────────────────────────────────


def test_a_stub_gateway_answers_only_what_it_was_told_to_and_records_every_call() -> None:
    async def scenario() -> None:
        gateway = StubGateway()
        for unscripted, name in (
            (gateway.get_current_user(), "get_current_user"),
            (gateway.get_media_url(RESOURCE, "c-1"), "get_media_url"),
            (gateway.get_protected_resource_metadata(), "get_protected_resource_metadata"),
            (gateway.health_check(), "health_check"),
            (gateway.get_status(), "get_status"),
        ):
            with pytest.raises(TransportError) as refused:
                await unscripted
            assert (refused.value.code, str(refused.value)) == ("error", f"StubGateway: not scripted: {name}")

        alice = UserResponse.model_validate(
            {
                "did": "did:web:example.org:users:alice",
                "email": "alice@example.org",
                "name": "Alice",
                "image": None,
                "domain": "example.org",
            }
        )
        status = StatusResponse.model_validate(
            {"status": "ok", "version": "0.0.0", "features": {"semanticContent": "on", "collaboration": "on"}, "message": "serving"}
        )
        health = HealthResponse.model_validate(
            {"status": "ok", "message": "serving", "version": "0.0.0", "timestamp": "2026-10-06T00:00:00.000Z"}
        )
        gateway.current_user(alice)
        gateway.status(status)
        gateway.health(health)
        assert await gateway.get_current_user() is alice
        assert await gateway.get_status() is status
        assert await gateway.health_check() is health
        # One answer does not answer another operation.
        with pytest.raises(TransportError):
            await gateway.get_media_url(OTHER, "c-2")
        assert gateway.calls == [
            "get_current_user",
            "get_media_url res-1 c-1",
            "get_protected_resource_metadata",
            "health_check",
            "get_status",
            "get_current_user",
            "get_status",
            "health_check",
            "get_media_url res-2 c-2",
        ]

    run(scenario())


def test_a_stub_gateway_gives_each_scripted_answer_to_its_own_operation() -> None:
    async def scenario() -> None:
        gateway = StubGateway()
        address = MediaUrl.model_validate({"url": "https://kb.example/a-file", "expiresInSeconds": 90})
        gateway.media_url(address)
        assert await gateway.get_media_url(RESOURCE, "c-1") is address
        with pytest.raises(TransportError):
            await gateway.get_protected_resource_metadata()

    run(scenario())


# ── A client over them ──────────────────────────────────────────────────


def test_a_test_client_is_a_real_client_over_the_doubles_it_is_given_or_makes() -> None:
    async def scenario() -> None:
        made = create_test_client(timing=ClientTiming())
        assert isinstance(made.client, XynologClient)
        assert made.client.transport is made.transport
        assert made.client.timing == ClientTiming()
        # What a test runner reads to know this is no class of tests, whatever its name begins with.
        assert TestClient.__test__ is False

        # What nobody scripted is refused by name, whichever double it reaches.
        for unscripted, message in (
            (made.client.browse.resource(RESOURCE).fresh(), 'No response scripted for bus operation "browse:resource-requested"'),
            (made.client.browse.resource_content(RESOURCE), "InMemoryContent: no content stored for res-1"),
            (made.client.system.status(), "StubGateway: not scripted: get_status"),
        ):
            with pytest.raises(XynologError, match=message):
                await soon(unscripted)

        # Scripted, the client's own namespaces, cache and deadlines do the rest.
        made.transport.queue_reply(ASK, [{"resource": DESCRIBED, "lastSequence": 1}])
        made.content.seed(RESOURCE, ResourceRepresentation(data=b"text", content_type="text/plain"))
        async with made.client as client, client.browse.resource(RESOURCE) as live:
            assert await soon(anext(live)) == CacheStatePending(status="pending")
            shown = await soon(anext(live))
            assert isinstance(shown, CacheStateReady)
            assert shown.value.name == "A resource"
            assert await client.browse.resource_content(RESOURCE) == "text"
            assert made.transport.holds(RESOURCE) == 1
        await made.transport.close()

        # Given its doubles and its timing, it is built over those.
        transport, content, gateway = (
            FaultyTransport([DropReply()], channels=BRIDGED_CHANNELS, make_response=lambda operation, payload: None),
            InMemoryContent(),
            StubGateway(),
        )
        given = create_test_client(transport=transport, content=content, gateway=gateway, timing=ClientTiming(bus_request_timeout_ms=30))
        assert (given.transport, given.content, given.gateway) == (transport, content, gateway)
        with pytest.raises(BusRequestError) as late:
            await soon(given.client.mark.delete(RESOURCE, AnnotationId("ann-1")))
        assert late.value.code == "bus.timeout"
        await given.client.close()
        await transport.close()

        # And its persistence: what the client's small queries hold is kept where the test says.
        storage = MemoryStorage()
        alice = person_key("did:web:example.org:users:alice")
        keeping = create_test_client(timing=ClientTiming(), persistence=CachePersistence(storage=storage, kb_id="kb", person_key=alice))
        keeping.transport.queue_reply(ASK, [{"resource": DESCRIBED, "lastSequence": 1}])
        async with keeping.client as client:
            await soon(client.browse.resource(RESOURCE).fresh())
        assert storage.get(cache_key("kb", alice, "resource")) is not None
        await keeping.transport.close()

    run(scenario())


# ── A session over it ───────────────────────────────────────────────────


def test_a_test_session_is_a_real_session_over_a_test_client_ready_at_once_and_holding_a_token_only_if_one_was_kept() -> None:
    async def scenario() -> None:
        made = create_test_session(client=create_test_client(timing=ClientTiming()), transport_timing=TransportTiming())
        # What a test runner reads to know this is no class of tests, whatever its name begins with.
        assert TestSession.__test__ is False
        assert isinstance(made.session, XynologSession)
        assert (made.session.client, made.client.transport) == (made.client, made.transport)
        assert made.session.kb == TESTING_CREATE_TEST_SESSION_KB
        # Left client first, then the session.
        async with made.session as session, made.client:
            await soon(session.ready())
            assert (session.token.value, session.user.value) == (None, None)
            # The token is the test's to set, and what the session holds.
            made.token.set("a-token")
            assert session.token.value == "a-token"
        await made.transport.close()

        # Given its client, its knowledge base and where its sign-in is kept, it is built over those.
        client = create_test_client(timing=ClientTiming())
        kb = KbTarget(id="kb-2", label="Another", endpoint=HttpEndpoint(kind="http", host="example.org", port=443, protocol="https"))
        access = token(3600, 1)
        kept = MemorySignIn(
            StoredSession(
                access=AccessToken(access), refresh="a-refresh-token", client_id="xynolog-cli", token_endpoint="https://issuer.test/token"
            )
        )
        given = create_test_session(transport_timing=TransportTiming(), client=client, kb=kb, kept=kept)
        assert (given.client, given.transport, given.content, given.gateway, given.kept) == (
            client.client,
            client.transport,
            client.content,
            client.gateway,
            kept,
        )
        async with given.session as session, given.client:
            await soon(session.ready())
            # A sign-in kept there is the session's at its start.
            assert (session.kb, session.token.value, given.token.value) == (kb, access, access)
        await given.transport.close()

    run(scenario())
