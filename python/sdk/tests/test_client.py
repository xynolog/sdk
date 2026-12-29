"""A client: what it is built of, what its namespaces add to what they send, and how it ends.

What each method sends is `test_surface.py`'s. Here is what a case of the
table cannot state: what is made of an answer, and what a method does when
something else fails.
"""

import asyncio
import gc
import logging
from collections.abc import Collection, Mapping
from contextlib import aclosing
from typing import final, override

import pytest
from aio import run, soon, turns
from gateway_server import GatewayServer
from json_values import JsonObject
from kb import HOLDER, job_held, refusing, silent
from pydantic import JsonValue

from xynolog.bus import Bus
from xynolog.channels import BRIDGED_CHANNELS, CONVERSATION_CALL_TOOLS_OK, JOB_ANNOUNCE
from xynolog.client import ClientTiming, XynologClient
from xynolog.errors import BusRequestError, TransportError
from xynolog.event_bus import EventBus
from xynolog.events import Events
from xynolog.http import HttpTransport
from xynolog.identifiers import AnnotationId, ConversationId, JobId, ResourceId, RunId
from xynolog.model import json_value
from xynolog.running import Running
from xynolog.testing import FaultyTransport, InMemoryContent, StubGateway, create_test_client
from xynolog.timing import TransportTiming
from xynolog.transport import (
    ConnectionState,
    Frame,
    FrameSink,
    PendingReply,
    ResourceHold,
    Transport,
    byte_source_of,
)
from xynolog.types import (
    AnnotationReference,
    ConversationReference,
    Delivered,
    EngineWithLimits,
    FrameRefusal,
    GatheredContext,
    Instrument,
    JobComplete,
    JobListRequest,
    JobPending,
    JobPosition,
    JobRunning,
    MatchSearchResult,
    PutRepresentationRequest,
    ResourceRepresentation,
    ToolCall,
    UploadProgressFinished,
    UploadProgressProgress,
    UploadProgressStarted,
)
from xynolog.watched import Variable, Watched

RESOURCE = ResourceId("res-1")
CONTEXT: JsonObject = {
    "focus": {
        "kind": "resource",
        "resource": {"@context": "https://schema.org", "@id": "res-1", "name": "A resource", "representations": []},
    },
    "graph": {"nodes": [], "edges": []},
    "metadata": {},
}

type Client = XynologClient[FaultyTransport]


@final
class Down(Transport):
    """A transport whose wire is down: whatever is emitted through it is refused, and said to have been."""

    def __init__(self) -> None:
        self._beneath = FaultyTransport(channels=BRIDGED_CHANNELS)
        self.refused: list[str] = []
        """The channel of each emit it refused."""

    @property
    @override
    def base_url(self) -> str:
        return self._beneath.base_url

    @override
    async def emit(
        self, channel: str, payload: Mapping[str, JsonValue], *, scope: ResourceId | None = None, correlation_id: str | None = None
    ) -> int | None:
        self.refused.append(channel)
        raise TransportError.without_response("the wire is down")

    @override
    def frames(self, channel: str) -> Events[Frame | FrameRefusal]:
        return self._beneath.frames(channel)

    @override
    def is_subscribed(self, channel: str) -> bool:
        return self._beneath.is_subscribed(channel)

    @override
    def subscribe_to_resource(self, resource_id: ResourceId) -> ResourceHold:
        return self._beneath.subscribe_to_resource(resource_id)

    @property
    @override
    def state(self) -> Watched[ConnectionState]:
        return self._beneath.state

    @override
    def failures(self) -> Events[TransportError]:
        return self._beneath.failures()

    @override
    def track_reply(self, correlation_id: str, reply_channels: Collection[str]) -> PendingReply:
        return self._beneath.track_reply(correlation_id, reply_channels)

    @override
    def bridge_into(self, bus: FrameSink) -> None:
        self._beneath.bridge_into(bus)

    @override
    async def close(self) -> None:
        await self._beneath.close()


def world(transport: FaultyTransport | None = None) -> tuple[Client, FaultyTransport]:
    """A client over a gateway that answers each operation what the test queues for it, and refuses what it queued nothing for."""
    made = create_test_client(timing=ClientTiming(), transport=transport)
    return made.client, made.transport


def test_a_client_is_its_namespaces_over_one_transport_and_a_bus_of_its_own() -> None:
    async def scenario() -> None:
        client, transport = world(FaultyTransport(channels=BRIDGED_CHANNELS))
        assert client.transport is transport
        assert isinstance(client.bus, EventBus)
        assert isinstance(client.wire, Bus)
        assert client.timing == ClientTiming()
        # Every frame the transport delivers is on the client's own bus.
        announcements = client.job.announce()
        heard = client.bus.frames(JOB_ANNOUNCE)
        transport.deliver(Frame(channel="job:announce", payload={"jobId": "job-1", "job": job_held("running", "yield")}))
        announced, read = await soon(anext(announcements)), await soon(anext(heard))
        assert isinstance(announced, Delivered)
        assert isinstance(read, Delivered)
        assert announced.payload.job_id == "job-1"
        assert isinstance(read.payload.job, JobRunning)
        assert read.payload.job.metadata.type == "yield"

        async with client:
            pass
        # Closed, its own bus has ended, and it is not held again.
        assert client.bus.destroyed
        assert await anext(announcements, None) is None
        with pytest.raises(RuntimeError, match="held once"):
            await client.__aenter__()
        await client.close()
        # It did not close the transport: whoever opened that closes it.
        assert transport.state.value == "open"

    run(scenario())


def test_a_signal_never_reaches_the_wire_and_a_report_does_without_being_awaited(caplog: pytest.LogCaptureFixture) -> None:
    async def scenario() -> None:
        client, transport = world()
        clicked = client.bus.frames_on("browse:click")
        client.browse.click(AnnotationId("ann-1"))
        click = await soon(anext(clicked))
        assert isinstance(click, Frame), click
        assert dict(click.payload) == {"annotationId": "ann-1"}
        assert transport.emitted == []

        client.browse.resource_viewed(RESOURCE)
        assert transport.emitted == []
        await turns()
        assert [(frame.channel, dict(frame.payload), frame.correlation_id) for frame in transport.emitted] == [
            ("browse:resource-viewed", {"resourceId": "res-1"}, None)
        ]
        await client.close()

        # A report the transport could not send is the transport's to tell of: nothing is raised to nobody.
        down = Down()
        unheard: XynologClient[Down] = XynologClient(down, InMemoryContent(), StubGateway(), timing=ClientTiming())
        unheard.browse.resource_viewed(RESOURCE)
        await turns()
        assert down.refused == ["browse:resource-viewed"]
        await unheard.close()

    with caplog.at_level(logging.ERROR, logger="asyncio"):
        run(scenario())
        # A task that ended with a failure nobody took is said so when it is let go.
        gc.collect()
    assert [record.getMessage() for record in caplog.records] == []


def test_a_write_says_what_it_was_done_with_as_it_was_given() -> None:
    async def scenario() -> None:
        client, transport = world()
        transport.queue_reply("mark:archive", [None] * 2)
        await soon(client.mark.archive(RESOURCE, []))
        await soon(client.mark.archive(RESOURCE, [Instrument(name="notes-app", provider=None, version="3.1")]))
        assert [dict(frame.payload) for frame in transport.emitted] == [
            # An empty list is no absence: the knowledge base is given it to refuse.
            {"resourceId": "res-1", "instrument": []},
            # An option given as `None` is.
            {"resourceId": "res-1", "instrument": [{"name": "notes-app", "version": "3.1"}]},
        ]
        await client.close()

    run(scenario())


ARGUMENTS = '{"query":"the river","limit":5,"exact":false,"near":null,"types":["Place"],"within":{"shelf":null}}'
"""A tool call's arguments, as a model wrote them."""


def test_the_arguments_of_a_tool_call_reach_the_gateway_as_the_model_gave_them() -> None:
    call = ToolCall.model_validate(json_value(f'{{"callId":"call-1","tool":"match_search","arguments":{ARGUMENTS}}}'))

    async def scenario() -> None:
        async with (
            GatewayServer() as gateway,
            HttpTransport(
                gateway.origin, token=Variable[str | None]("t"), channels=BRIDGED_CHANNELS, timing=TransportTiming()
            ) as transport,
            XynologClient(transport, transport.content, transport, timing=ClientTiming()) as client,
        ):
            gateway.on_emit = lambda emitted: gateway.send(
                "e-1", {"channel": CONVERSATION_CALL_TOOLS_OK.name, "payload": {}, "correlationId": emitted["correlationId"]}
            )
            await soon(client.conversation.call_tools(ConversationId("c-1"), RunId("run-1"), [call]))
            (emitted,) = gateway.of("POST", "/bus/emit")
            # A null is a null and no absence, at any depth, and a whole number has no fraction.
            assert f'"calls":[{{"callId":"call-1","tool":"match_search","arguments":{ARGUMENTS}}}]' in emitted.body.decode()

    run(scenario())


# ── What is made of an answer ───────────────────────────────────────────


def test_a_query_asks_when_its_fresh_is_called_and_gives_the_part_of_the_answer_it_is_of() -> None:
    async def scenario() -> None:
        client, transport = world()
        descriptor: JsonObject = {"@context": "https://schema.org", "@id": "res-1", "name": "A resource", "representations": []}
        described: JsonObject = {"resource": descriptor, "lastSequence": 1}
        transport.queue_reply("browse:resource-requested", [described] * 2)
        transport.queue_reply("browse:entity-types-requested", [{"entityTypes": ["Person", "Place"]}])
        transport.queue_reply("gather:referenced-by-requested", [{"referencedBy": [], "total": 0, "offset": 0, "limit": 50}])

        query = client.browse.resource(RESOURCE)
        # Building it touches nothing.
        await turns()
        assert transport.emitted == []
        assert (await soon(query.fresh())).name == "A resource"
        # Each fresh read asks again.
        assert (await soon(query.fresh())).id == "res-1"
        assert [frame.channel for frame in transport.emitted] == ["browse:resource-requested"] * 2
        assert await soon(client.browse.entity_types().fresh()) == ["Person", "Place"]
        assert (await soon(client.gather.referenced_by(RESOURCE).fresh())).total == 0
        # A failure is raised.
        transport.refuse_when(refusing("browse:tag-schemas-requested"))
        with pytest.raises(BusRequestError):
            await soon(client.browse.tag_schemas().fresh())
        await client.close()

    run(scenario())


def test_what_refers_to_a_resource_is_an_annotation_or_a_conversation_as_its_kind_says_and_is_refused_when_it_says_none() -> None:
    page: JsonObject = {"total": 2, "offset": 0, "limit": 50}
    annotation: JsonObject = {"kind": "annotation", "id": "ann-1", "target": {"source": "res-2", "selector": {"exact": "the river"}}}
    talk: JsonObject = {"kind": "conversation", "conversationId": "c-1", "title": "Where the river begins"}
    of_no_kind: JsonObject = {name: value for name, value in annotation.items() if name != "kind"}

    async def scenario() -> None:
        client, transport = world()
        transport.queue_reply(
            "gather:referenced-by-requested", [{**page, "referencedBy": [annotation, talk]}, {**page, "referencedBy": [of_no_kind]}]
        )
        named: list[str | None] = []
        for reference in (await soon(client.gather.referenced_by(RESOURCE).fresh())).referenced_by:
            match reference:
                case AnnotationReference(id=annotation_id):
                    named.append(annotation_id)
                case ConversationReference(title=title):
                    named.append(title)
        assert named == ["ann-1", "Where the river begins"]
        with pytest.raises(TransportError, match="gather:referenced-by-result"):
            await soon(client.gather.referenced_by(RESOURCE).fresh())
        await client.close()

    run(scenario())


def test_the_engines_are_the_knowledge_bases_with_each_engines_limits_as_its_key_holders_report_them() -> None:
    async def scenario() -> None:
        client, transport = world()
        gemma: JsonObject = {"provider": "ollama", "model": "gemma2:27b"}
        claude: JsonObject = {"provider": "anthropic", "model": "claude"}
        llama: JsonObject = {"provider": "ollama", "model": "llama3"}
        same_model_elsewhere: JsonObject = {
            "engine": {"provider": "openai", "model": "claude"},
            "limits": {"contextTokens": 7, "maxOutputTokens": 7},
        }
        said_again: JsonObject = {"engine": gemma, "limits": {"contextTokens": 9, "maxOutputTokens": 9}}
        transport.queue_reply("browse:engines-requested", [{"engines": [{"engine": gemma}, {"engine": claude}, {"engine": llama}]}])
        # One key holder answers, with an engine of the knowledge base's and one that is not. The others are down.
        # An engine is a provider and a model: a model of the same name under another provider is another engine.
        # And what is reported first stands.
        reported: JsonObject = {
            "limits": [
                same_model_elsewhere,
                {"engine": gemma, "limits": {"contextTokens": 8192, "maxOutputTokens": 2048}},
                said_again,
                {"engine": {"provider": "ollama", "model": "unlisted"}, "limits": {"contextTokens": 1, "maxOutputTokens": 1}},
            ]
        }
        transport.queue_reply("gather:limits-requested", [reported])

        engines = await soon(client.browse.engines().fresh())
        assert [type(engine) for engine in engines] == [EngineWithLimits] * 3
        assert [(each.engine.provider, each.engine.model) for each in engines] == [
            ("ollama", "gemma2:27b"),
            ("anthropic", "claude"),
            ("ollama", "llama3"),
        ]
        limits = engines[0].limits
        assert limits is not None
        assert (limits.context_tokens, limits.max_output_tokens) == (8192, 2048)
        # A holder that is down reports none: its engines show no limits, and the engines are not held up by it.
        assert (engines[1].limits, engines[2].limits) == (None, None)
        # The engines are asked for first, and each key holder after them.
        assert [frame.channel for frame in transport.emitted] == [
            "browse:engines-requested",
            "gather:limits-requested",
            "match:limits-requested",
        ]

        # Engines that cannot be had are the query's failure, whatever the key holders say.
        transport.refuse_when(refusing("browse:engines-requested"))
        with pytest.raises(BusRequestError):
            await soon(client.browse.engines().fresh())
        await client.close()

    run(scenario())


def test_a_searchs_failure_says_what_went_wrong_in_the_words_it_was_given() -> None:
    async def scenario() -> None:
        # The test answers this one itself.
        client, transport = world(silent())
        searching = client.match.search(RESOURCE, AnnotationId("ann-1"), GatheredContext.model_validate(CONTEXT))
        # Nothing is sent until the operation is awaited or read.
        await turns()
        assert transport.emitted == []

        task = asyncio.ensure_future(awaited(searching))
        await turns()
        asked = transport.emitted[0]
        transport.deliver(
            Frame(
                channel="match:search-failed",
                payload={"referenceId": "ann-1", "message": "the index is rebuilding"},
                correlation_id=asked.correlation_id,
            )
        )
        with pytest.raises(BusRequestError, match="the index is rebuilding") as failed:
            await soon(task)
        assert failed.value.failure is not None
        assert failed.value.failure["referenceId"] == "ann-1"
        await client.close()

    run(scenario())


async def awaited(searching: Running[MatchSearchResult]) -> MatchSearchResult:
    return await searching


def test_a_request_waits_as_long_as_its_client_was_told_and_a_closed_client_ends_what_it_was_doing() -> None:
    async def scenario() -> None:
        transport = silent()
        client: Client = XynologClient(transport, InMemoryContent(), StubGateway(), timing=ClientTiming(bus_request_timeout_ms=40))
        # Nobody answers: the request is over when the client's own wait is.
        with pytest.raises(BusRequestError) as late:
            await soon(client.browse.kb(), within=2.0)
        assert late.value.code == "bus.timeout"

        patient: Client = XynologClient(transport, InMemoryContent(), StubGateway(), timing=ClientTiming())
        searching = asyncio.ensure_future(
            awaited(patient.match.search(RESOURCE, AnnotationId("ann-1"), GatheredContext.model_validate(CONTEXT)))
        )
        patient.browse.resource_viewed(RESOURCE)
        await turns()
        # Closing ends what it had started, and whoever awaited it is told the client closed.
        await patient.close()
        with pytest.raises(BusRequestError) as closed:
            await soon(searching, within=2.0)
        assert (closed.value.code, closed.value.message) == ("bus.closed", "The client closed before the operation ended")
        await client.close()

    run(scenario())


def test_a_jobs_status_is_the_job_as_the_queue_holds_it_and_a_stop_asked_for_is_answered_with_the_job() -> None:
    async def scenario() -> None:
        client, transport = world()
        transport.queue_reply("job:status-requested", [job_held("running"), job_held("complete")])
        assert isinstance(await soon(client.job.status(JobId("job-1"))), JobRunning)
        ended = await soon(client.job.status(JobId("job-1")))
        assert isinstance(ended, JobComplete)
        assert (ended.metadata.id, ended.params.resource_id) == ("job-1", RESOURCE)

        # One that somebody holds goes on, and says who asked: `accepted` is that the stop was asked for.
        asked: JsonObject = {"by": "did:web:example.org:users:alice", "at": "2026-10-01T00:00:03.000Z"}
        transport.queue_reply("job:cancel-requested", [{"accepted": True, "job": job_held("running", revision=3, cancelRequested=asked)}])
        stopping = await soon(client.job.cancel(JobId("job-1")))
        assert stopping.accepted
        assert isinstance(stopping.job, JobRunning)
        assert stopping.job.cancel_requested is not None
        await client.close()

    run(scenario())


def test_a_person_takes_a_job_that_waits_and_ends_the_attempt_they_took() -> None:
    async def scenario() -> None:
        client, transport = world()
        over: JsonObject = {"attempt": 3, "holder": HOLDER, "endedAt": "2026-10-01T00:00:20.000Z"}
        transport.queue_reply("job:status-requested", [job_held("pending", "yield", lastAttempt=over)])
        waiting = await soon(client.job.status(JobId("job-1")))
        taken = job_held("running", "yield", revision=3, attempt=4)
        transport.queue_reply("job:take", [{"accepted": True, "job": taken, "context": CONTEXT}, {"accepted": False, "job": taken}])
        took = await soon(client.job.take(waiting))
        # What it is to be made from comes with the taking, and with nothing else said of the job.
        assert took.accepted
        assert took.context is not None
        assert isinstance(took.job, JobRunning)
        # One that asks as late as this is answered, and told how the job stands.
        assert not (await soon(client.job.take(waiting))).accepted

        done = job_held("complete", "yield", revision=4, attempt=4)
        transport.queue_reply("job:settle", [{"accepted": True, "job": done}, {"accepted": False, "job": done}])
        ended = await soon(client.job.complete(took.job))
        assert (ended.accepted, ended.job.status) == (True, "complete")
        assert not (await soon(client.job.release(took.job, completed_units=["1"]))).accepted
        # The attempt that is ended is the one that was taken, and a taking names the one before it.
        assert [(entry.channel, dict(entry.payload)) for entry in transport.request_log[1:]] == [
            ("job:take", {"jobId": "job-1", "lastAttempt": 3}),
            ("job:take", {"jobId": "job-1", "lastAttempt": 3}),
            ("job:settle", {"jobId": "job-1", "attempt": 4, "outcome": "completed"}),
            ("job:settle", {"jobId": "job-1", "attempt": 4, "outcome": "released", "completedUnits": ["1"]}),
        ]
        await client.close()

    run(scenario())


def test_the_queue_s_jobs_are_listed_a_page_at_a_time_each_from_where_the_page_before_says_it_begins() -> None:
    async def scenario() -> None:
        client, transport = world()
        place: JsonValue = {"created": "2026-10-01T00:00:00.000Z", "id": "job-1"}
        transport.queue_reply(
            "job:list-requested",
            [
                {"jobs": [job_held("complete"), job_held("running")], "total": 3, "limit": 2, "next": place},
                {"jobs": [job_held("pending")], "total": 3, "limit": 2},
            ],
        )
        first = await soon(client.job.list(JobListRequest(limit=2)))
        assert [type(job) for job in first.jobs] == [JobComplete, JobRunning]
        assert first.next == JobPosition(created="2026-10-01T00:00:00.000Z", id=JobId("job-1"))
        last = await soon(client.job.list(JobListRequest(after=first.next, limit=2)))
        assert [type(job) for job in last.jobs] == [JobPending]
        assert (last.total, last.limit, last.next) == (3, 2, None)
        assert [entry.payload for entry in transport.request_log] == [{"limit": 2}, {"after": place, "limit": 2}]
        await client.close()

    run(scenario())


# ── Text ────────────────────────────────────────────────────────────────
#
# What text a resource's bytes are is test_decode_cases.py's, by the two tables every reader of one runs.


def test_a_resources_representation_is_its_bytes_as_stored_whatever_text_they_are() -> None:
    # UTF-16LE behind its mark, stored as UTF-8: the representation is the bytes and what they were stored as,
    # and the content is the text the bytes are.
    data, content_type = b"\xff\xfeh\x00i\x00", "text/plain; charset=utf-8"

    async def scenario() -> None:
        made = create_test_client(timing=ClientTiming())
        made.content.seed(RESOURCE, ResourceRepresentation(data=data, content_type=content_type))
        client = made.client
        try:
            representation = await client.browse.resource_representation(RESOURCE)
            assert (representation.data, representation.content_type) == (data, content_type)
            assert await client.browse.resource_content(RESOURCE) == "hi"
        finally:
            await client.close()

    run(scenario())


def test_a_file_added_to_a_resource_reports_its_progress_gives_its_representation_and_is_read_by_its_checksum() -> None:
    drawing = PutRepresentationRequest(
        file=byte_source_of(b"strokes"), format="application/vnd.apple.drawing", rel="source", storage_uri="file://sketch.drawing"
    )

    async def scenario() -> None:
        made = create_test_client(timing=ClientTiming())
        made.content.seed(RESOURCE, ResourceRepresentation(data=b"picture", content_type="image/png"))
        async with made.client as client:
            upload = client.yield_.representation(RESOURCE, drawing)
            assert [progress async for progress in upload] == [
                UploadProgressStarted(phase="started", total_bytes=7),
                UploadProgressProgress(phase="progress", bytes_uploaded=7, total_bytes=7),
                UploadProgressFinished(phase="finished", resource_id=RESOURCE),
            ]
            added = (await upload).representation
            assert (added.rel, added.media_type, added.storage_uri) == (drawing.rel, drawing.format, drawing.storage_uri)

            strokes = await client.browse.resource_representation(RESOURCE, added.checksum)
            assert (strokes.data, strokes.content_type) == (b"strokes", "application/vnd.apple.drawing")
            streamed = await client.browse.resource_representation_stream(RESOURCE, added.checksum)
            async with aclosing(streamed.stream) as pieces:
                assert [piece async for piece in pieces] == [b"strokes"]
            assert (await client.browse.resource_representation(RESOURCE)).data == b"picture"

    run(scenario())
