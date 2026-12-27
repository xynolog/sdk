"""Following a job (`protocol/contract/JOBS.md` § Following a job).

Through the two methods that create one: `mark.delegate` and `yield_.delegate`.
"""

import asyncio
from collections.abc import Mapping
from typing import assert_never

import pytest
from aio import StillLoop, pass_time, run, run_still, soon, turns
from gateway_server import GatewayServer
from json_values import JsonObject
from kb import answer, job_held, refusing, silent
from pydantic import JsonValue
from shown import CARRIED, parts_of, printed

from xynolog.channels import BRIDGED_CHANNELS
from xynolog.client import ClientTiming, XynologClient
from xynolog.errors import BusRequestError, JobError, TransportError
from xynolog.http import HttpTransport, TransportTiming
from xynolog.identifiers import ResourceId
from xynolog.model import written
from xynolog.namespaces.follow import Delegation
from xynolog.namespaces.yield_ import generation_stall_deadline_ms
from xynolog.required import fault_of
from xynolog.running import Running
from xynolog.testing import FaultyTransport, InMemoryContent, Refuse, StubGateway
from xynolog.timing import GENERATION_STALL_FLOOR_MS
from xynolog.transport import Frame
from xynolog.types import (
    AnchoredTextJobParams,
    CommentingJobParams,
    FrameRefusal,
    GatheredContext,
    GenerationJobParams,
    HighlightingJobParams,
    JobCompleteCommand,
    JobDeclined,
    JobEvent,
    JobEventComplete,
    JobEventCreated,
    JobEventFailed,
    JobEventProgress,
    JobEventRefused,
    JobFailCommand,
    JobProgress,
    JobType,
    MarkJobCompleteCommand,
    MarkJobDone,
    MarkJobParams,
    YieldJobCompleteCommand,
    YieldJobDone,
)
from xynolog.watched import Variable

ASK_AGAIN = ClientTiming().job_ask_again_ms / 1000
RESOURCE = ResourceId("res-1")
CONTEXT: JsonObject = {
    "focus": {
        "kind": "resource",
        "resource": {"@context": "https://schema.org", "@id": "res-1", "name": "A resource", "representations": []},
    },
    "graph": {"nodes": [], "edges": []},
    "metadata": {},
}
GENERATED: JsonObject = {
    "resourceId": "res-summary",
    "resourceName": "A summary",
    "truncated": False,
    "citations": 2,
    "citationsDropped": 1,
}
"""What a `yield` job reports it made."""

type Client = XynologClient[FaultyTransport]


def world(*, answered: bool = True) -> tuple[Client, FaultyTransport]:
    """A client whose `job:create` is answered with `job-1`, or by the test when it is not `answered`."""
    transport = FaultyTransport(channels=BRIDGED_CHANNELS) if answered else silent()
    if answered:
        transport.queue_reply("job:create", [{"jobId": "job-1"}])
    return XynologClient(transport, InMemoryContent(), StubGateway(), timing=ClientTiming()), transport


def highlighting(client: Client) -> Delegation[MarkJobCompleteCommand]:
    return client.mark.delegate(RESOURCE, HighlightingJobParams(motivation="highlighting"))


def generation(client: Client, *, stall_deadline_ms: int | None, max_tokens: int | None = None) -> Delegation[YieldJobCompleteCommand]:
    stated: JsonObject = {"yields": "resource", "title": "A summary", "storageUri": "file://a-summary.md", "context": CONTEXT}
    if max_tokens is not None:
        stated["maxTokens"] = max_tokens
    return client.yield_.delegate(GenerationJobParams.model_validate(stated), stall_deadline_ms=stall_deadline_ms)


def say(client: Client, channel: str, job_id: str, of: JobType = "mark", /, **more: JsonValue) -> None:
    """A frame of the lifecycle of the job `job_id`, which is `of` that type."""
    client.bus.emit(channel, {"resourceId": "res-1", "jobId": job_id, "jobType": of, **more})


def announce(client: Client, job: JsonObject) -> None:
    """The dispatcher's word of how `job-1` stands, which is `job`."""
    client.bus.emit("job:announce", {"jobId": "job-1", "job": job})


def say_unreadably(client: Client) -> None:
    """A report of some job that does not say which: a follower refuses it, and asks for its job's status."""
    client.bus.emit("job:report-progress", {"resourceId": "res-1", "jobType": "mark", **progress(20)})


def progress(percentage: float) -> JsonObject:
    return {"percentage": percentage, "progress": {"percentage": percentage}}


def concluded(outcome: str, **more: JsonValue) -> JsonObject:
    """What the dispatcher's `job:conclude` of `outcome` says beside what every frame of a job does, and `more`."""
    return {"outcome": outcome, "requester": "did:web:example.org:users:alice", **more}


def asked(transport: FaultyTransport, channel: str) -> list[Frame]:
    return [frame for frame in transport.emitted if frame.channel == channel]


def kind[C: JobCompleteCommand](event: JobEvent[C]) -> str:
    match event:
        case JobEventCreated(data=data):
            return f"created {data.job_id}"
        case JobEventProgress(data=data):
            return f"progress {data.percentage:g}"
        case JobEventFailed():
            return "failed"
        case JobEventRefused(data=data):
            return f"refused {data.channel} {data.member}"
        case JobEventComplete():
            return "complete"
        case _:
            assert_never(event)


async def collected[C: JobCompleteCommand](delegation: Delegation[C], seen: list[JobEvent[C]]) -> list[str]:
    """Everything a follower gives, as words: each event's kind, and the code of the failure that ended it."""
    kinds: list[str] = []
    try:
        async for event in delegation:
            seen.append(event)
            kinds.append(kind(event))
    except (JobError, BusRequestError, TransportError) as error:
        kinds.append(f"error {error.code}")
    return kinds


def following[C: JobCompleteCommand](delegation: Delegation[C]) -> tuple[asyncio.Task[list[str]], list[JobEvent[C]]]:
    seen: list[JobEvent[C]] = []
    return asyncio.ensure_future(collected(delegation, seen)), seen


def test_a_job_reports_its_progress_and_ends_with_its_completion() -> None:
    async def scenario() -> None:
        client, transport = world()
        task, seen = following(highlighting(client))
        await turns()
        assert [(frame.channel, dict(frame.payload)) for frame in transport.emitted] == [
            ("job:create", {"jobType": "mark", "resourceId": "res-1", "params": {"motivation": "highlighting"}})
        ]
        say(client, "job:report-progress", "job-1", **progress(10))
        # Another job's frames are not this follower's.
        say(client, "job:report-progress", "job-2", **progress(99))
        say(client, "job:complete", "job-2")
        say(client, "job:report-progress", "job-1", **progress(60))
        # Progress that states nothing of how far the job is, reports nothing.
        say(client, "job:report-progress", "job-1", percentage=70)
        say(client, "job:complete", "job-1", result={"found": 3, "persisted": 2, "errors": 1})
        assert await soon(task) == ["created job-1", "progress 10", "progress 60", "complete"]
        # Its completion is the last of its events.
        last = seen[-1]
        assert isinstance(last, JobEventComplete)
        assert (last.kind, last.data.job_id, last.data.resource_id) == ("complete", "job-1", "res-1")
        assert last.data.result == MarkJobDone(found=3, persisted=2, errors=1)
        assert asked(transport, "job:status-requested") == []
        await client.close()

    run(scenario())


def test_a_job_is_named_before_anything_else_of_it_is_given() -> None:
    """The id is what `job.cancel` names: the queue's answer to the job's creation, a follower's first event."""

    async def scenario() -> None:
        client, _ = world()
        task, seen = following(highlighting(client))
        await turns()
        say(client, "job:complete", "job-1")
        assert (await soon(task))[0] == "created job-1"
        first = seen[0]
        assert isinstance(first, JobEventCreated)
        assert (first.kind, first.data.model_dump(mode="json", by_alias=True)) == ("created", {"jobId": "job-1"})
        await client.close()

    run(scenario())


def test_awaited_a_job_gives_its_completion() -> None:
    async def scenario() -> None:
        client, _ = world()
        awaiting = asyncio.ensure_future(_awaited(highlighting(client)))
        await turns()
        say(client, "job:report-progress", "job-1", **progress(10))
        say(client, "job:complete", "job-1", result={"found": 2, "persisted": 2})
        done = await soon(awaiting)
        # The completion itself, and no event to take it out of: a `mark` job's, whose result is what a `mark` job reports.
        assert type(done) is MarkJobCompleteCommand
        assert (done.job_id, done.job_type, done.resource_id) == ("job-1", "mark", "res-1")
        assert done.result == MarkJobDone(found=2, persisted=2)
        await client.close()

    run(scenario())


async def _awaited[C: JobCompleteCommand](delegation: Delegation[C]) -> C:
    return await delegation


def counted(done: MarkJobCompleteCommand) -> int | None:
    """What a `mark` job found. What it reports is its counts, a decline, or nothing: a type checker holds this to naming all three."""
    match done.result:
        case MarkJobDone(found=found):
            return found
        case JobDeclined() | None:
            return None
        case _ as other:
            assert_never(other)


def test_what_a_mark_job_reports_is_its_counts_or_a_decline() -> None:
    async def scenario(result: JsonObject) -> MarkJobCompleteCommand:
        client, _ = world()
        awaiting = asyncio.ensure_future(_awaited(highlighting(client)))
        await turns()
        say(client, "job:complete", "job-1", result=result)
        done = await soon(awaiting)
        await client.close()
        return done

    assert counted(run(scenario({"found": 4, "persisted": 3}))) == 4
    declined = run(scenario({"declined": True, "reason": "encrypted"}))
    assert isinstance(declined.result, JobDeclined)
    assert counted(declined) is None


def test_awaited_a_generation_gives_the_resource_it_made() -> None:
    async def scenario() -> None:
        client, _ = world()
        awaiting = asyncio.ensure_future(_awaited(generation(client, stall_deadline_ms=None)))
        await turns()
        say(client, "job:complete", "job-1", "yield", result=GENERATED)
        done = await soon(awaiting)
        assert type(done) is YieldJobCompleteCommand
        assert done.job_type == "yield"
        assert done.result == YieldJobDone(
            resource_id=ResourceId("res-summary"), resource_name="A summary", truncated=False, citations=2, citations_dropped=1
        )
        await client.close()

    run(scenario())


def test_a_delegation_is_awaited_or_read_and_once() -> None:
    async def scenario() -> None:
        client, transport = world()
        read = highlighting(client)
        task, _ = following(read)
        await turns()
        say(client, "job:complete", "job-1")
        assert await soon(task) == ["created job-1", "complete"]
        with pytest.raises(RuntimeError):
            await read
        with pytest.raises(RuntimeError):
            aiter(read)

        transport.queue_reply("job:create", [{"jobId": "job-1"}])
        awaited = highlighting(client)
        awaiting = asyncio.ensure_future(_awaited(awaited))
        await turns()
        with pytest.raises(RuntimeError):
            aiter(awaited)
        say(client, "job:complete", "job-1")
        await soon(awaiting)
        # Each was one job, created once.
        assert len(asked(transport, "job:create")) == 2
        await client.close()

    run(scenario())


def test_a_follower_that_ends_on_anything_but_a_completion_is_no_completion() -> None:
    async def scenario() -> None:
        async def ended_early() -> JobEvent[MarkJobCompleteCommand]:
            return JobEventProgress(kind="progress", data=JobProgress(percentage=50))

        with pytest.raises(RuntimeError, match="ended on a progress event, not on its completion"):
            await Delegation(Running(lambda _: asyncio.ensure_future(ended_early())))

    run(scenario())


def test_nothing_is_sent_until_a_delegation_is_awaited_or_read() -> None:
    async def scenario() -> None:
        client, transport = world()
        highlighting(client)
        await turns()
        assert transport.emitted == []
        await client.close()

    run(scenario())


def test_frames_that_arrive_before_the_jobs_id_is_known_are_kept_and_handled_in_the_order_they_came() -> None:
    async def scenario() -> None:
        client, transport = world(answered=False)
        task, _ = following(highlighting(client))
        await turns()
        created = asked(transport, "job:create")[0]
        say(client, "job:report-progress", "job-1", **progress(10))
        say(client, "job:report-progress", "job-2", **progress(99))
        say(client, "job:complete", "job-1")
        await turns()
        assert not task.done()
        transport.deliver(Frame(channel="job:created", payload={"response": {"jobId": "job-1"}}, correlation_id=created.correlation_id))
        assert await soon(task) == ["created job-1", "progress 10", "complete"]
        await client.close()

    run(scenario())


def test_a_refused_frame_of_the_lifecycle_is_reported_once_the_job_has_its_id_in_the_order_it_came_and_the_follower_goes_on() -> None:
    async def scenario() -> None:
        client, transport = world(answered=False)
        task, seen = following(highlighting(client))
        await turns()
        created = asked(transport, "job:create")[0]
        # Before the job has its id: a frame its transport refused, held with the job's frames.
        transport.deliver(
            FrameRefusal(
                channel="job:fail", member="payload.error", reason="lacks", payload={"jobId": "job-1"}, scope=None, correlation_id=None
            )
        )
        say(client, "job:report-progress", "job-1", **progress(10))
        await turns()
        assert not task.done()
        transport.deliver(Frame(channel="job:created", payload={"response": {"jobId": "job-1"}}, correlation_id=created.correlation_id))
        await turns()
        # After it: a frame whose payload is not its channel's, which names no job.
        say_unreadably(client)
        await turns()
        assert not task.done()
        say(client, "job:complete", "job-1")
        assert await soon(task) == [
            "created job-1",
            "refused job:fail payload.error",
            "progress 10",
            "refused job:report-progress payload.jobId",
            "complete",
        ]
        refused = seen[1]
        assert isinstance(refused, JobEventRefused)
        # The frame's channel, and the member and reason of its fault: nothing else, as in every SDK.
        assert refused.kind == "refused"
        assert refused.data.model_dump() == {"channel": "job:fail", "member": "payload.error", "reason": "lacks"}
        await client.close()

    run(scenario())


def test_a_completion_that_is_refused_is_not_taken_for_the_end_which_is_learned_from_the_job_s_status() -> None:
    async def scenario() -> None:
        client, transport = world()
        transport.queue_reply("job:status-requested", [job_held("complete")])
        task, _ = following(highlighting(client))
        await turns()
        client.bus.emit("job:complete", {"resourceId": "res-1", "jobType": "mark"})
        assert await soon(task) == ["created job-1", "refused job:complete payload.jobId", "complete"]
        assert [dict(frame.payload) for frame in asked(transport, "job:status-requested")] == [{"jobId": "job-1"}]
        await client.close()

    run(scenario())


def test_a_drop_that_is_over_at_once_is_noticed_and_the_job_s_status_asked_for_once() -> None:
    async def scenario() -> None:
        client, transport = world(answered=False)
        task, _ = following(highlighting(client))
        await turns()
        # Before the job has its id: no turn of the loop passes between the drop and the opening.
        transport.set_state("reconnecting")
        transport.set_state("open")
        await turns()
        assert asked(transport, "job:status-requested") == []
        answer(transport, asked(transport, "job:create")[0], {"jobId": "job-1"})
        await turns()
        assert len(asked(transport, "job:status-requested")) == 1
        answer(transport, asked(transport, "job:status-requested")[0], job_held("running"))
        await turns()
        # And after it.
        transport.set_state("reconnecting")
        transport.set_state("open")
        await turns()
        assert len(asked(transport, "job:status-requested")) == 2
        assert not task.done()
        await client.close()
        assert await soon(task) == ["created job-1", "error bus.closed"]

    run(scenario())


def test_a_follower_that_begins_while_its_stream_is_down_asks_at_no_first_opening_and_at_the_next() -> None:
    async def scenario() -> None:
        client, transport = world()
        transport.set_state("connecting")
        task, _ = following(highlighting(client))
        await turns()
        # The job's creation waits for the opening, so nothing was said of the job before it.
        assert transport.emitted == []
        transport.set_state("open")
        await turns()
        assert [frame.channel for frame in transport.emitted] == ["job:create"]
        transport.queue_reply("job:status-requested", [job_held("complete")])
        transport.set_state("reconnecting")
        await turns()
        assert len(transport.emitted) == 1
        transport.set_state("open")
        assert await soon(task) == ["created job-1", "complete"]
        await client.close()

    run(scenario())


def test_a_follower_whose_stream_is_handed_to_another_and_never_drops_asks_nothing() -> None:
    async def scenario() -> None:
        async with (
            GatewayServer() as gateway,
            HttpTransport(
                gateway.origin, token=Variable[str | None]("t"), channels=BRIDGED_CHANNELS, timing=TransportTiming(linger_ms=10)
            ) as transport,
            XynologClient(transport, transport.content, transport, timing=ClientTiming()) as client,
        ):
            gateway.on_emit = lambda emitted: gateway.send(
                "e-1", {"channel": "job:created", "payload": {"response": {"jobId": "job-1"}}, "correlationId": emitted["correlationId"]}
            )
            events = aiter(client.mark.delegate(RESOURCE, HighlightingJobParams(motivation="highlighting")))
            assert (await soon(anext(events))).kind == "created"
            # A scope taken opens a stream in place of the first, which is read until it is closed.
            with transport.subscribe_to_resource(RESOURCE):
                await soon(gateway.streams(2))
                await soon(gateway.streams_left_open(1))
                report: JsonObject = {"resourceId": "res-1", "jobId": "job-1", "jobType": "mark", **progress(10)}
                gateway.send("e-2", {"channel": "job:report-progress", "payload": report})
                assert (await soon(anext(events))).kind == "progress"
            assert [emitted["channel"] for emitted in gateway.emits] == ["job:create"]

    run(scenario())


@pytest.mark.parametrize("read", [True, False], ids=["read", "awaited"])
@pytest.mark.parametrize("waiting", [True, False], ids=["while it waits to ask again", "while an ask is out"])
def test_a_follower_that_is_abandoned_asks_nothing_more_and_leaves_no_timer_and_no_task(read: bool, waiting: bool) -> None:
    async def scenario() -> None:
        client, transport = world(answered=False)
        loop = asyncio.get_running_loop()
        assert isinstance(loop, StillLoop)
        # A generation, so that its stall deadline is running too.
        delegation = generation(client, stall_deadline_ms=60_000)
        task: asyncio.Task[object] = following(delegation)[0] if read else asyncio.ensure_future(_awaited(delegation))
        await turns()
        answer(transport, asked(transport, "job:create")[0], {"jobId": "job-1"})
        announce(client, job_held("running", "yield"))
        say_unreadably(client)
        await turns()
        ask = asked(transport, "job:status-requested")[0].correlation_id
        if waiting:
            unanswered = {"message": "nothing answers", "code": "peer-unavailable"}
            transport.deliver(Frame(channel="job:status-failed", payload=unanswered, correlation_id=ask))
            await turns()
        assert transport.pending_replies == ([] if waiting else [ask])
        assert loop.next_due() is not None

        task.cancel()
        await asyncio.gather(task, return_exceptions=True)
        await turns()
        assert transport.pending_replies == []
        assert loop.next_due() is None
        transport.set_state("reconnecting")
        transport.set_state("open")
        await turns()
        assert [frame.channel for frame in transport.emitted] == ["job:create", "job:status-requested"]
        # `run_still` fails if a task is left, and nothing here has closed the client.

    run_still(scenario())


def refusing_with(code: str | None) -> Refuse:
    """A gateway that answers each ask for a job's status with a failure stating `code`, or none, and refuses nothing else."""

    def refuse(operation: str, payload: Mapping[str, JsonValue]) -> Mapping[str, JsonValue] | None:
        if operation != "job:status-requested":
            return None
        said: JsonObject = {"message": "the scripted gateway refuses the ask"}
        if code is not None:
            said["code"] = code
        return said

    return refuse


def test_an_ask_for_the_status_that_fails_with_any_other_code_ends_the_follower_with_it_and_the_job_is_not_cancelled() -> None:
    async def scenario() -> None:
        client, transport = world()
        # A refusal that states no code.
        transport.refuse_when(refusing_with(None))
        awaiting = asyncio.ensure_future(_awaited(highlighting(client)))
        await turns()
        say_unreadably(client)
        with pytest.raises(BusRequestError, match="the scripted gateway refuses the ask") as ended:
            await soon(awaiting)
        assert ended.value.code == "bus.rejected"
        await pass_time(ASK_AGAIN * 2, step=0.5)
        assert [frame.channel for frame in transport.emitted] == ["job:create", "job:status-requested"]
        await client.close()

    run(scenario())


def test_an_announced_completion_is_the_job_s_with_the_result_it_was_stored_with_and_an_empty_one_is_none() -> None:
    async def scenario(result: JsonValue) -> MarkJobCompleteCommand:
        client, _ = world()
        awaiting = asyncio.ensure_future(_awaited(highlighting(client)))
        await turns()
        announce(client, job_held("complete", result=result))
        done = await soon(awaiting)
        await client.close()
        return done

    # What the frame that did not come would have said: what the job was, what it was about, and what it made.
    stored = run(scenario({"found": 3, "persisted": 2}))
    assert (stored.job_id, stored.resource_id, stored.job_type) == ("job-1", "res-1", "mark")
    assert stored.result == MarkJobDone(found=3, persisted=2)
    assert run(scenario({})).result is None


def test_a_completion_heard_that_is_another_verb_s_ends_the_follower_and_is_no_failure_of_the_job() -> None:
    async def scenario() -> None:
        client, transport = world()
        awaiting = asyncio.ensure_future(_awaited(highlighting(client)))
        await turns()
        # The job that was delegated is a `mark` job, and this says a `yield` job completed.
        say(client, "job:complete", "job-1", "yield", result=GENERATED)
        with pytest.raises(TransportError, match="is a yield job's, and the job delegated is a mark job") as ended:
            await soon(awaiting)
        assert ended.value.code == "error"
        assert asked(transport, "job:cancel-requested") == []
        await client.close()

    run(scenario())


@pytest.mark.parametrize(
    ("delegated", "announced", "said"),
    [
        ("mark", "yield", {}),
        ("mark", "yield", {"result": GENERATED}),
        ("mark", "mark", {"result": GENERATED}),
        ("yield", "mark", {}),
        ("yield", "yield", {"result": {"found": 3, "persisted": 2}}),
    ],
    ids=[
        "a mark job, and the job announced is a yield job",
        "a mark job, and the job announced is a yield job with its result",
        "a mark job, and the result is a generation's",
        "a yield job, and the job announced is a mark job",
        "a yield job, and the result is a mark job's counts",
    ],
)
def test_an_announced_completion_that_is_not_the_verb_s_ends_the_follower_and_is_no_failure_of_the_job(
    delegated: JobType, announced: JobType, said: JsonObject
) -> None:
    async def scenario() -> None:
        client, _ = world()
        task = following(highlighting(client))[0] if delegated == "mark" else following(generation(client, stall_deadline_ms=None))[0]
        await turns()
        announce(client, job_held("complete", announced, **said))
        # What the knowledge base said is not the protocol's: no completion is made of it, and the job is not said to have failed.
        assert await soon(task) == ["created job-1", "error error"]
        await client.close()

    run(scenario())


def test_an_announced_completion_that_is_not_the_verb_s_is_told_as_what_it_is() -> None:
    async def scenario() -> None:
        client, _ = world()
        awaiting = asyncio.ensure_future(_awaited(highlighting(client)))
        await turns()
        announce(client, job_held("complete", result={**GENERATED, "resourceName": CARRIED}))
        with pytest.raises(TransportError) as ended:
            await soon(awaiting)
        # It is said by its first fault, and in none of the words of what the job made.
        assert ended.value.message == "Job job-1, as the queue has it, is not a completed mark job's: it has no `result.found`"
        assert parts_of(CARRIED, printed(ended.value)) == []
        assert ended.value.code == "error"
        await client.close()

    run(scenario())


@pytest.mark.parametrize(
    ("reached", "more", "code", "message", "failure_class"),
    [
        ("failed", {}, "job.failed", "the worker gave up", None),
        ("failed", {"failureClass": "withheld"}, "job.failed", "the worker gave up", "withheld"),
        ("cancelled", {}, "job.cancelled", "The job was cancelled", None),
    ],
    ids=["failed", "failed, with a class", "cancelled"],
)
def test_an_announced_end_that_is_no_completion_ends_the_follower_with_it(
    reached: str, more: JsonObject, code: str, message: str, failure_class: str | None
) -> None:
    async def scenario() -> None:
        client, _ = world()
        failed = asyncio.ensure_future(_awaited(highlighting(client)))
        await turns()
        announce(client, job_held(reached, **more))
        with pytest.raises(JobError) as ended:
            await soon(failed)
        assert (ended.value.code, ended.value.message, ended.value.job_id) == (code, message, "job-1")
        assert ended.value.failure_class == failure_class
        await client.close()

    run(scenario())


def test_a_failure_the_queue_will_retry_is_reported_and_followed_past() -> None:
    async def scenario() -> None:
        client, transport = world()
        task, seen = following(highlighting(client))
        await turns()
        say(client, "job:fail", "job-1", error="a blip", willRetry=True)
        say(client, "job:report-progress", "job-1", **progress(60))
        say(client, "job:complete", "job-1")
        assert await soon(task) == ["created job-1", "failed", "progress 60", "complete"]
        assert asked(transport, "job:status-requested") == []
        setback = seen[1]
        assert isinstance(setback, JobEventFailed)
        assert (setback.kind, setback.data.error) == ("failed", "a blip")
        await client.close()

    run(scenario())


def test_a_cancellation_the_dispatcher_announces_ends_the_follower_of_its_job_alone() -> None:
    async def scenario() -> None:
        client, transport = world()
        task, _ = following(highlighting(client))
        await turns()
        cancelled = concluded("cancelled", cancelledBy="did:web:example.org:users:alice")
        say(client, "job:conclude", "job-2", **cancelled)
        say(client, "job:report-progress", "job-1", **progress(10))
        say(client, "job:conclude", "job-1", **cancelled)
        assert await soon(task) == ["created job-1", "progress 10", "error job.cancelled"]
        assert asked(transport, "job:status-requested") == []
        await client.close()

    run(scenario())


def test_the_conclusion_of_a_silent_workers_job_is_read_as_the_failure_it_stands_for() -> None:
    async def scenario() -> None:
        client, transport = world()
        seen: list[JobEvent[MarkJobCompleteCommand]] = []

        async def read() -> None:
            async for event in highlighting(client):
                seen.append(event)

        reading = asyncio.ensure_future(read())
        await turns()
        failed: JsonObject = {
            "_userId": "did:web:example.org:services:dispatcher",
            "attempt": 1,
            "error": "worker presumed dead",
            "failureClass": "transient",
            "willRetry": True,
        }
        say(client, "job:conclude", "job-1", **concluded("failed", **failed))
        say(client, "job:conclude", "job-1", **concluded("failed", **{**failed, "attempt": 2, "willRetry": False}))
        with pytest.raises(JobError, match="worker presumed dead") as ended:
            await soon(reading)
        assert (ended.value.code, ended.value.job_id, ended.value.failure_class) == ("job.failed", "job-1", "transient")
        assert asked(transport, "job:status-requested") == []

        assert [kind(event) for event in seen] == ["created job-1", "failed"]
        setback = seen[1]
        assert isinstance(setback, JobEventFailed)
        # What a `job:fail` names, and nothing else a conclusion says.
        assert type(setback.data) is JobFailCommand
        assert written(setback) == {"kind": "failed", "data": {"resourceId": "res-1", "jobId": "job-1", "jobType": "mark", **failed}}
        await client.close()

    run(scenario())


def test_a_conclusion_is_held_until_the_jobs_id_is_known_and_a_refused_one_is_reported_in_its_place() -> None:
    async def scenario() -> None:
        client, transport = world(answered=False)
        task, _ = following(highlighting(client))
        await turns()
        created = asked(transport, "job:create")[0]
        say(client, "job:conclude", "job-1", outcome="cancelled")
        say(client, "job:conclude", "job-1", **concluded("cancelled"))
        await turns()
        assert not task.done()
        transport.deliver(Frame(channel="job:created", payload={"response": {"jobId": "job-1"}}, correlation_id=created.correlation_id))
        assert await soon(task) == ["created job-1", "refused job:conclude payload.requester", "error job.cancelled"]
        await client.close()

    run(scenario())


@pytest.mark.parametrize("said", [{"willRetry": False}, {}], ids=["it says it will not be tried again", "it does not say"])
def test_a_failure_that_is_final_ends_the_follower_and_one_that_does_not_say_is_final(said: JsonObject) -> None:
    async def scenario() -> None:
        client, _ = world()
        failed = asyncio.ensure_future(_awaited(highlighting(client)))
        await turns()
        say(client, "job:fail", "job-1", error="the budget is spent", **said)
        with pytest.raises(JobError, match="the budget is spent") as ended:
            await soon(failed)
        assert (ended.value.code, ended.value.job_id) == ("job.failed", "job-1")
        await client.close()

    run(scenario())


@pytest.mark.parametrize(
    "params",
    [
        {"motivation": "tagging", "categories": ["claim"]},
        {"motivation": "tagging", "schemaId": "", "categories": ["claim"]},
        {"motivation": "tagging", "schemaId": "s1"},
        {"motivation": "tagging", "schemaId": "s1", "categories": []},
        {"motivation": "linking"},
        {"motivation": "linking", "entityTypes": []},
        {"motivation": "highlighting", "tone": "scholarly"},
        {"motivation": "commenting", "tone": "critical"},
        {"motivation": "applauding"},
        {},
    ],
    ids=[
        "tagging, no schema",
        "tagging, an empty schema",
        "tagging, no categories",
        "tagging, empty categories",
        "linking, no types",
        "linking, empty types",
        "a parameter its motivation does not take",
        "a tone that is another motivation's",
        "a motivation the vocabulary lacks",
        "no motivation",
    ],
)
def test_a_job_its_worker_could_not_run_cannot_be_described(params: JsonObject) -> None:
    # Nothing here refuses it by hand: the parameters of each motivation are the spec's own shapes, and the table says what each needs.
    assert fault_of(MarkJobParams, params) is not None


def test_an_option_of_a_job_given_as_nothing_is_not_sent() -> None:
    async def scenario() -> None:
        client, transport = world()
        transport.queue_reply("job:create", [{"jobId": "job-2"}])
        commenting = asyncio.ensure_future(
            _awaited(client.mark.delegate(RESOURCE, CommentingJobParams(motivation="commenting", tone=None, density=1.5, language=None)))
        )
        # What the context holds deeper is sent as it came: a null that came is a null that goes.
        described: JsonObject = {
            "@context": "https://schema.org",
            "@id": "res-1",
            "name": "A resource",
            "description": None,
            "representations": [],
        }
        came: JsonObject = {**CONTEXT, "focus": {"kind": "resource", "resource": described}}
        params = GenerationJobParams(
            yields="resource",
            title="A summary",
            storage_uri="file://a-summary.md",
            context=GatheredContext.model_validate(came),
            prompt=None,
            max_tokens=None,
        )
        generating = asyncio.ensure_future(_awaited(client.yield_.delegate(params)))
        await turns()
        assert [dict(frame.payload) for frame in asked(transport, "job:create")] == [
            {"jobType": "mark", "resourceId": "res-1", "params": {"motivation": "commenting", "density": 1.5}},
            {
                "jobType": "yield",
                "params": {"yields": "resource", "title": "A summary", "storageUri": "file://a-summary.md", "context": came},
            },
        ]
        say(client, "job:complete", "job-1")
        say(client, "job:complete", "job-2", "yield")
        await soon(asyncio.gather(commenting, generating))
        await client.close()

    run(scenario())


def test_a_job_whose_creation_is_refused_is_its_followers_failure() -> None:
    async def scenario() -> None:
        client, transport = world()
        transport.refuse_when(refusing("job:create"))
        with pytest.raises(BusRequestError) as refused:
            await soon(highlighting(client))
        assert refused.value.code == "bus.rejected"
        await client.close()

    run(scenario())


# ── A generation, which may stall ───────────────────────────────────────


def test_a_generation_that_runs_and_says_nothing_is_cancelled_and_given_up_on() -> None:
    async def scenario() -> None:
        client, transport = world()
        stalled = asyncio.ensure_future(_awaited(generation(client, stall_deadline_ms=30_000)))
        await turns()
        assert [(frame.channel, sorted(frame.payload)) for frame in transport.emitted] == [("job:create", ["jobType", "params"])]

        announce(client, job_held("running", "yield"))
        await turns()
        await pass_time(29.5, step=0.5)
        assert not stalled.done()
        assert asked(transport, "job:cancel-requested") == []
        await pass_time(1, step=0.5)
        with pytest.raises(JobError) as ended:
            await soon(stalled)
        assert (ended.value.code, ended.value.job_id) == ("job.stalled", "job-1")
        assert ended.value.message == "The job stalled: nothing was heard of it within 30000ms"
        await turns()
        assert [dict(frame.payload) for frame in asked(transport, "job:cancel-requested")] == [{"jobId": "job-1"}]
        await client.close()

    run(scenario())


def test_a_generation_that_completes_within_its_deadline_is_not_cancelled_when_that_would_have_passed() -> None:
    async def scenario() -> None:
        client, transport = world()
        task, _ = following(generation(client, stall_deadline_ms=30_000))
        await turns()
        announce(client, job_held("running", "yield"))
        await pass_time(25, step=1)
        say(client, "job:complete", "job-1", "yield")
        assert await soon(task) == ["created job-1", "complete"]
        await pass_time(60, step=5)
        assert asked(transport, "job:cancel-requested") == []
        await client.close()

    run(scenario())


def test_neither_a_refused_frame_nor_a_status_no_later_than_what_was_announced_starts_a_generation_s_stall_deadline_again() -> None:
    async def scenario() -> None:
        client, transport = world()
        task, _ = following(generation(client, stall_deadline_ms=30_000))
        await turns()
        announce(client, job_held("running", "yield"))
        await pass_time(25, step=1)
        # The status asked for is the copy that was announced.
        transport.queue_reply("job:status-requested", [job_held("running", "yield")])
        say_unreadably(client)
        await turns()
        assert len(asked(transport, "job:status-requested")) == 1
        await pass_time(5.5, step=0.5)
        assert await soon(task) == ["created job-1", "refused job:report-progress payload.jobId", "error job.stalled"]
        await client.close()

    run(scenario())


def test_how_long_a_generation_may_be_silent_grows_with_what_was_asked_of_it() -> None:
    assert generation_stall_deadline_ms(None) == GENERATION_STALL_FLOOR_MS
    assert generation_stall_deadline_ms(100) == GENERATION_STALL_FLOOR_MS
    assert generation_stall_deadline_ms(4000) == 300_000
    assert generation_stall_deadline_ms(4001) == 300_075
    assert generation_stall_deadline_ms(-5) == GENERATION_STALL_FLOOR_MS


def test_a_generation_waits_as_long_as_its_length_allows_when_no_deadline_is_stated() -> None:
    async def scenario() -> None:
        client, _ = world()
        stalled = asyncio.ensure_future(_awaited(generation(client, stall_deadline_ms=None, max_tokens=4000)))
        await turns()
        announce(client, job_held("running", "yield"))
        await turns()
        await pass_time(299, step=1)
        assert not stalled.done()
        await pass_time(2, step=1)
        with pytest.raises(JobError) as ended:
            await soon(stalled)
        assert ended.value.code == "job.stalled"
        await client.close()

    run(scenario())


# ── A job for a resource's anchored text, which has no deadline ─────────


def test_a_job_for_a_text_that_runs_and_says_nothing_is_waited_for() -> None:
    async def scenario() -> None:
        client, transport = world()
        params = AnchoredTextJobParams(yields="anchored-text", media_type="application/pdf")
        reading = asyncio.ensure_future(_awaited(client.yield_.delegate_anchored_text(RESOURCE, params)))
        await turns()
        # The job names its resource: it has no context that would.
        assert [dict(frame.payload) for frame in asked(transport, "job:create")] == [
            {"jobType": "yield", "resourceId": "res-1", "params": {"yields": "anchored-text", "mediaType": "application/pdf"}}
        ]
        announce(client, job_held("running", "yield"))
        # Longer than any generation may be silent: a worker reads a long scan so.
        await pass_time(4 * 3600, step=600)
        assert not reading.done()
        assert asked(transport, "job:cancel-requested") == []
        said: JsonObject = {"anchoredText": "added", "contentChecksum": "9f" * 32}
        say(client, "job:complete", "job-1", "yield", result=said)
        assert written(await soon(reading))["result"] == said
        await client.close()

    run(scenario())


# ── A client's waits, and its end ───────────────────────────────────────


def test_a_client_told_another_wait_to_ask_again_keeps_it() -> None:
    async def scenario() -> None:
        transport = FaultyTransport(channels=BRIDGED_CHANNELS)
        transport.queue_reply("job:create", [{"jobId": "job-1"}])
        client = XynologClient(transport, InMemoryContent(), StubGateway(), timing=ClientTiming(job_ask_again_ms=17_000))
        assert (client.timing.job_ask_again_ms, client.timing.bus_request_timeout_ms) == (17_000, 30_000)
        transport.refuse_when(refusing_with("peer-unavailable"))
        task, _ = following(highlighting(client))
        await turns()
        say_unreadably(client)
        await turns()
        await pass_time(16.999)
        assert len(asked(transport, "job:status-requested")) == 1
        await pass_time(0.001)
        assert len(asked(transport, "job:status-requested")) == 2
        await client.close()
        assert await soon(task) == ["created job-1", "refused job:report-progress payload.jobId", "error bus.closed"]

    run_still(scenario())


def test_a_client_that_closes_ends_the_jobs_it_was_following() -> None:
    async def scenario() -> None:
        client, transport = world()
        transport.queue_reply("job:create", [{"jobId": "job-2"}])
        task, _ = following(highlighting(client))
        awaited = asyncio.ensure_future(_awaited(highlighting(client)))
        await turns()
        await client.close()
        assert await soon(task) == ["created job-1", "error bus.closed"]
        with pytest.raises(BusRequestError) as closed:
            await soon(awaited)
        assert closed.value.code == "bus.closed"

    run(scenario())
