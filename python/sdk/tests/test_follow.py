"""Following a job (`protocol/contract/JOBS.md` § Following a job).

Through the methods that delegate one: `mark.delegate`, `yield_.delegate` and
`yield_.delegate_anchored_text`.
"""

import asyncio
from collections.abc import Awaitable, Mapping
from dataclasses import replace

import pytest
from aio import StillLoop, pass_time, run, run_still, soon, turns
from gateway_server import GatewayServer
from json_values import JsonObject
from kb import HOLDER, answer, asked_for, job_held, refusing, silent
from pydantic import JsonValue

from xynolog.channels import BRIDGED_CHANNELS
from xynolog.client import ClientTiming, XynologClient
from xynolog.errors import BusRequestError, JobError, TransportError
from xynolog.http import HttpTransport, TransportTiming
from xynolog.identifiers import ResourceId, UserId
from xynolog.model import written
from xynolog.namespaces.follow import Delegation
from xynolog.required import fault_of
from xynolog.running import Running
from xynolog.testing import FaultyTransport, InMemoryContent, Refuse, StubGateway
from xynolog.types import (
    AnchoredTextJobParams,
    CommentingJobParams,
    GatheredContext,
    GenerationJobParams,
    HighlightingJobParams,
    Job,
    JobComplete,
    JobPending,
    MarkJobParams,
)
from xynolog.watched import Variable

ASK_AGAIN = ClientTiming().job_ask_again_ms / 1000
RESOURCE = ResourceId("res-1")
BOB = UserId(HOLDER)
CONTEXT: JsonObject = {
    "focus": {
        "kind": "resource",
        "resource": {"@context": "https://schema.org", "@id": "res-1", "name": "A resource", "representations": []},
    },
    "graph": {"nodes": [], "edges": []},
    "metadata": {},
}
GENERATION: JsonObject = {"yields": "resource", "title": "A summary", "storageUri": "file://a-summary.md", "context": CONTEXT}
"""The parameters of a generation from what is gathered of `res-1`, as the wire carries them."""

type Client = XynologClient[FaultyTransport]


def world(*, answered: bool = True) -> tuple[Client, FaultyTransport]:
    """A client whose `job:create` is answered with `job-1`, or by the test when it is not `answered`."""
    transport = FaultyTransport(channels=BRIDGED_CHANNELS) if answered else silent()
    if answered:
        transport.queue_reply("job:create", [job_held("pending", revision=1)])
    return XynologClient(transport, InMemoryContent(), StubGateway(), timing=ClientTiming()), transport


def highlighting(client: Client) -> Delegation:
    return client.mark.delegate(RESOURCE, HighlightingJobParams(motivation="highlighting"))


def announce(client: Client, job: JsonObject, job_id: str = "job-1") -> None:
    """The dispatcher's word of how the job `job_id` stands, which is `job`."""
    client.bus.emit("job:announce", {"jobId": job_id, "job": job})


def let_go_of(client: Client, job_id: str) -> None:
    """The dispatcher's word that the queue has let go of the job `job_id`."""
    client.bus.emit("job:announce", {"jobId": job_id})


def announce_unreadably(client: Client) -> None:
    """An announcement of some job that does not say which: it is refused where it is read."""
    client.bus.emit("job:announce", {"job": job_held("complete", revision=9)})


def reopen(transport: FaultyTransport) -> None:
    """A drop of the stream that is over at once: no turn of the loop passes between the drop and the opening."""
    transport.set_state("reconnecting")
    transport.set_state("open")


def asks(transport: FaultyTransport) -> list[JsonObject]:
    """The asks for a job's status, in the order they were made."""
    return [dict(frame.payload) for frame in asked_for(transport, "job:status-requested")]


async def collected(delegation: Delegation, seen: list[Job]) -> list[str]:
    """Everything a follower gives, as words: each copy's status and revision, and the code of the failure that ended it."""
    said: list[str] = []
    try:
        async for job in delegation:
            seen.append(job)
            said.append(f"{job.status} {job.metadata.revision}")
    except (JobError, BusRequestError, TransportError) as error:
        said.append(error.code)
    return said


def following(delegation: Delegation) -> tuple[asyncio.Task[list[str]], list[Job]]:
    seen: list[Job] = []
    return asyncio.ensure_future(collected(delegation, seen)), seen


async def _awaited(delegation: Awaitable[JobComplete]) -> JobComplete:
    return await delegation


def test_a_follower_gives_the_job_at_each_change_and_ends_with_it() -> None:
    async def scenario() -> None:
        client, transport = world()
        task, seen = following(highlighting(client))
        await turns()
        held = job_held("running", revision=3, progress={"percentage": 40})
        complete = job_held("complete", revision=4, result={"found": 3}, made={"annotations": 2})
        announce(client, job_held("running"))
        announce(client, held)
        announce(client, complete)
        # Once it has ended, nothing more is given.
        announce(client, job_held("running", revision=5))
        assert await soon(task) == ["pending 1", "running 2", "running 3", "complete 4"]
        # Each is given as the queue announced it.
        assert [written(job) for job in seen[2:]] == [held, complete]
        assert asks(transport) == []
        await client.close()

    run(scenario())


def test_awaited_a_delegation_gives_the_job_once_it_is_complete() -> None:
    async def scenario() -> None:
        client, _ = world()
        awaiting = asyncio.ensure_future(_awaited(highlighting(client)))
        await turns()
        announce(client, job_held("running"))
        await turns()
        assert not awaiting.done()
        complete = job_held("complete", revision=3, result={"found": 3}, made={"annotations": 2})
        announce(client, complete)
        done = await soon(awaiting)
        assert type(done) is JobComplete
        assert written(done) == complete
        await client.close()

    run(scenario())


def test_each_delegation_asks_for_a_job_of_its_own_and_of_whom_it_is_told() -> None:
    async def scenario() -> None:
        client, transport = world(answered=False)
        reading = AnchoredTextJobParams(yields="anchored-text", media_type="application/pdf")
        params = HighlightingJobParams(motivation="highlighting")
        followed = [
            following(delegation)[0]
            for delegation in (
                client.mark.delegate(RESOURCE, params),
                client.mark.delegate(RESOURCE, params),
                client.mark.delegate(RESOURCE, params, BOB),
                client.yield_.delegate_anchored_text(ResourceId("res-2"), reading, BOB),
                client.yield_.delegate(GenerationJobParams.model_validate(GENERATION)),
                client.yield_.delegate(GenerationJobParams.model_validate(GENERATION), BOB),
            )
        ]
        await turns()
        created = [dict(frame.payload) for frame in asked_for(transport, "job:create")]
        keys = [asked.pop("key") for asked in created]
        assert all(isinstance(key, str) and key for key in keys)
        assert len({str(key) for key in keys}) == len(keys), "a key is another job's"
        mark: JsonObject = {"jobType": "mark", "resourceId": "res-1", "params": {"motivation": "highlighting"}}
        # A job for a text names its resource: it has no context that would.
        text: JsonObject = {
            "jobType": "yield",
            "resourceId": "res-2",
            "params": {"yields": "anchored-text", "mediaType": "application/pdf"},
        }
        made: JsonObject = {"jobType": "yield", "params": GENERATION}
        assert created == [
            {"job": mark},
            {"job": mark},
            {"job": mark, "askedOf": HOLDER},
            {"job": text, "askedOf": HOLDER},
            {"job": made},
            {"job": made, "askedOf": HOLDER},
        ]
        await client.close()
        assert await soon(asyncio.gather(*followed)) == [["bus.closed"]] * 6

    run(scenario())


def test_a_delegation_is_awaited_or_read_and_once() -> None:
    async def scenario() -> None:
        client, transport = world()
        read = highlighting(client)
        task, _ = following(read)
        await turns()
        announce(client, job_held("complete"))
        assert await soon(task) == ["pending 1", "complete 2"]
        with pytest.raises(RuntimeError):
            await read
        with pytest.raises(RuntimeError):
            aiter(read)

        transport.queue_reply("job:create", [job_held("pending", revision=1)])
        awaited = highlighting(client)
        awaiting = asyncio.ensure_future(_awaited(awaited))
        await turns()
        with pytest.raises(RuntimeError):
            aiter(awaited)
        announce(client, job_held("complete"))
        await soon(awaiting)
        # Each was one job, asked for once.
        assert len(asked_for(transport, "job:create")) == 2
        await client.close()

    run(scenario())


def test_a_follower_that_ends_with_a_job_that_is_not_complete_is_no_completion() -> None:
    async def scenario() -> None:
        async def ended_early() -> Job:
            return JobPending.model_validate(job_held("pending"))

        with pytest.raises(RuntimeError, match="was followed until it was pending, and not until it was complete"):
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


def test_what_is_announced_before_the_reply_that_names_the_job_is_given_after_it() -> None:
    async def scenario() -> None:
        client, transport = world(answered=False)
        task, _ = following(highlighting(client))
        await turns()
        announce(client, job_held("complete", job_id="job-2", revision=9), "job-2")
        announce(client, job_held("running"))
        announce(client, job_held("complete", revision=3))
        await turns()
        assert not task.done()
        answer(transport, asked_for(transport, "job:create")[0], job_held("pending", revision=1))
        assert await soon(task) == ["pending 1", "running 2", "complete 3"]
        await client.close()

    run(scenario())


def test_a_copy_no_later_than_the_last_and_one_of_another_job_are_not_given() -> None:
    async def scenario() -> None:
        client, _ = world()
        task, _ = following(highlighting(client))
        await turns()
        announce(client, job_held("running", revision=3))
        announce(client, job_held("running", revision=2))
        announce(client, job_held("cancelled", revision=3))
        announce(client, job_held("failed", job_id="job-2", revision=9), "job-2")
        announce(client, job_held("complete", revision=4))
        assert await soon(task) == ["pending 1", "running 3", "complete 4"]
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
def test_a_job_that_ends_without_completing_is_given_and_then_its_follower_fails(
    reached: str, more: JsonObject, code: str, message: str, failure_class: str | None
) -> None:
    async def scenario() -> None:
        client, transport = world()
        transport.queue_reply("job:create", [job_held("pending", revision=1)])
        task, _ = following(highlighting(client))
        failed = asyncio.ensure_future(_awaited(highlighting(client)))
        await turns()
        announce(client, {**job_held(reached, revision=3), **more})
        assert await soon(task) == ["pending 1", f"{reached} 3", code]
        with pytest.raises(JobError) as ended:
            await soon(failed)
        assert (ended.value.code, ended.value.message, ended.value.job_id) == (code, message, "job-1")
        assert ended.value.failure_class == failure_class
        await client.close()

    run(scenario())


def test_an_attempt_that_failed_and_is_tried_again_is_no_end() -> None:
    async def scenario() -> None:
        client, transport = world()
        task, seen = following(highlighting(client))
        await turns()
        over: JsonObject = {
            "attempt": 1,
            "holder": HOLDER,
            "endedAt": "2026-10-01T00:00:20.000Z",
            "error": "busy",
            "failureClass": "transient",
        }
        announce(client, job_held("running"))
        announce(client, job_held("pending", revision=3, lastAttempt=over))
        announce(client, job_held("running", revision=4, attempt=2, lastAttempt=over))
        announce(client, job_held("complete", revision=5, attempt=2))
        assert await soon(task) == ["pending 1", "running 2", "pending 3", "running 4", "complete 5"]
        # What went wrong with it is in the job that waits again.
        waits = seen[2]
        assert isinstance(waits, JobPending)
        assert waits.last_attempt is not None
        assert waits.last_attempt.error == "busy"
        assert asks(transport) == []
        await client.close()

    run(scenario())


def test_a_follower_waits_for_as_long_as_its_job_does_and_asks_for_nothing() -> None:
    """Whoever has a job may need days for it, and one that waits may wait as long for somebody to take it."""

    async def scenario() -> None:
        client, transport = world()
        delegations = [highlighting(client)]
        transport.queue_reply("job:create", [job_held("pending", revision=1)])
        delegations.append(client.yield_.delegate(GenerationJobParams.model_validate(GENERATION)))
        tasks = [following(delegation)[0] for delegation in delegations]
        month, day = 30 * 24 * 3600.0, 24 * 3600.0
        await turns()
        await pass_time(month, step=day)
        announce(client, job_held("running"))
        await pass_time(month, step=day)
        assert [frame.channel for frame in transport.emitted] == ["job:create", "job:create"]
        announce(client, job_held("complete", revision=3))
        assert await soon(asyncio.gather(*tasks)) == [["pending 1", "running 2", "complete 3"]] * 2
        await client.close()

    run_still(scenario())


# ── What may have been missed ───────────────────────────────────────────


def test_a_refused_announcement_has_the_status_asked_for_once_the_job_is_named_and_one_ask_at_a_time() -> None:
    async def scenario() -> None:
        client, transport = world(answered=False)
        task, _ = following(highlighting(client))
        await turns()
        announce_unreadably(client)
        announce_unreadably(client)
        await turns()
        assert asks(transport) == []
        answer(transport, asked_for(transport, "job:create")[0], job_held("pending", revision=1))
        await turns()
        assert asks(transport) == [{"jobId": "job-1"}]

        # What comes up while an ask is out is one more ask, once it is answered.
        announce_unreadably(client)
        announce_unreadably(client)
        await turns()
        assert len(asks(transport)) == 1
        answer(transport, asked_for(transport, "job:status-requested")[0], job_held("running"))
        await turns()
        assert len(asks(transport)) == 2
        answer(transport, asked_for(transport, "job:status-requested")[1], job_held("complete", revision=3))
        assert await soon(task) == ["pending 1", "running 2", "complete 3"]
        await client.close()

    run(scenario())


@pytest.mark.parametrize("began", ["open", "connecting"])
def test_a_drop_that_is_over_at_once_has_the_status_asked_for_and_the_first_opening_does_not(began: str) -> None:
    async def scenario() -> None:
        client, transport = world()
        transport.queue_reply("job:status-requested", [job_held("running"), job_held("complete", revision=3)])
        if began == "connecting":
            transport.set_state("connecting")
        task, _ = following(highlighting(client))
        await turns()
        if began == "connecting":
            # The job's creation waits for the opening, so nothing was said of the job before it.
            assert transport.emitted == []
            transport.set_state("open")
            await turns()
        assert [frame.channel for frame in transport.emitted] == ["job:create"]

        reopen(transport)
        await turns()
        assert asks(transport) == [{"jobId": "job-1"}]
        reopen(transport)
        assert await soon(task) == ["pending 1", "running 2", "complete 3"]
        assert len(asks(transport)) == 2
        await client.close()

    run(scenario())


def test_a_drop_before_the_job_is_named_has_the_status_asked_for_once_it_is() -> None:
    async def scenario() -> None:
        client, transport = world(answered=False)
        task, _ = following(highlighting(client))
        await turns()
        reopen(transport)
        await turns()
        assert asks(transport) == []
        answer(transport, asked_for(transport, "job:create")[0], job_held("pending", revision=1))
        await turns()
        assert asks(transport) == [{"jobId": "job-1"}]
        await client.close()
        assert await soon(task) == ["pending 1", "bus.closed"]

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
            named: JsonObject = {"channel": "job:created", "payload": {"response": job_held("pending", revision=1)}}
            gateway.on_emit = lambda emitted: gateway.send("e-1", {**named, "correlationId": emitted["correlationId"]})
            jobs = aiter(client.mark.delegate(RESOURCE, HighlightingJobParams(motivation="highlighting")))
            assert (await soon(anext(jobs))).status == "pending"
            # A scope taken opens a stream in place of the first, which is read until it is closed.
            with transport.subscribe_to_resource(RESOURCE):
                await soon(gateway.streams(2))
                await soon(gateway.streams_left_open(1))
                gateway.send("e-2", {"channel": "job:announce", "payload": {"jobId": "job-1", "job": job_held("running")}})
                assert (await soon(anext(jobs))).status == "running"
            assert [emitted["channel"] for emitted in gateway.emits] == ["job:create"]

    run(scenario())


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


def test_an_ask_that_fails_with_a_code_the_follow_rule_names_is_made_again_after_the_client_s_wait_and_not_before() -> None:
    async def scenario() -> None:
        transport = FaultyTransport(channels=BRIDGED_CHANNELS)
        transport.queue_reply("job:create", [job_held("pending", revision=1)])
        client = XynologClient(transport, InMemoryContent(), StubGateway(), timing=ClientTiming(job_ask_again_ms=17_000))
        assert (client.timing.job_ask_again_ms, client.timing.bus_request_timeout_ms) == (17_000, 30_000)
        transport.refuse_when(refusing_with("peer-unavailable"))
        task, _ = following(highlighting(client))
        await turns()
        reopen(transport)
        await turns()
        await pass_time(16.999)
        assert len(asks(transport)) == 1
        transport.refuse_when(refusing())
        transport.queue_reply("job:status-requested", [job_held("complete", revision=3)])
        await pass_time(0.001)
        assert await soon(task) == ["pending 1", "complete 3"]
        assert len(asks(transport)) == 2
        await client.close()

    run_still(scenario())


def test_an_ask_that_is_to_be_made_again_is_made_at_once_when_something_else_has_the_follower_ask() -> None:
    async def scenario() -> None:
        client, transport = world()
        transport.refuse_when(refusing_with("peer-unavailable"))
        task, _ = following(highlighting(client))
        await turns()
        reopen(transport)
        await turns()
        assert len(asks(transport)) == 1
        await pass_time(ASK_AGAIN / 2)
        reopen(transport)
        await turns()
        assert len(asks(transport)) == 2
        # And the wait begins again with it.
        await pass_time(ASK_AGAIN - 0.001)
        assert len(asks(transport)) == 2
        await pass_time(0.001)
        assert len(asks(transport)) == 3
        await client.close()
        assert await soon(task) == ["pending 1", "bus.closed"]

    run_still(scenario())


@pytest.mark.parametrize(("stated", "code"), [("not-found", "bus.not-found"), (None, "bus.rejected")])
def test_an_ask_that_fails_with_any_other_code_ends_the_follower_with_it_and_not_the_job(stated: str | None, code: str) -> None:
    async def scenario() -> None:
        client, transport = world()
        transport.refuse_when(refusing_with(stated))
        awaiting = asyncio.ensure_future(_awaited(highlighting(client)))
        await turns()
        reopen(transport)
        with pytest.raises(BusRequestError, match="the scripted gateway refuses the ask") as ended:
            await soon(awaiting)
        assert ended.value.code == code
        await pass_time(ASK_AGAIN * 2, step=0.5)
        assert [frame.channel for frame in transport.emitted] == ["job:create", "job:status-requested"]
        await client.close()

    run(scenario())


def test_the_queue_letting_go_of_the_job_has_its_status_asked_for_which_ends_the_follower() -> None:
    async def scenario() -> None:
        client, transport = world()
        transport.refuse_when(refusing_with("not-found"))
        task, _ = following(highlighting(client))
        await turns()
        let_go_of(client, "job-2")
        await turns()
        assert asks(transport) == []
        let_go_of(client, "job-1")
        assert await soon(task) == ["pending 1", "bus.not-found"]
        await client.close()

    run(scenario())


@pytest.mark.parametrize("read", [True, False], ids=["read", "awaited"])
@pytest.mark.parametrize("waiting", [True, False], ids=["while it waits to ask again", "while an ask is out"])
def test_a_follower_that_is_abandoned_asks_nothing_more_and_leaves_no_timer_and_no_task(read: bool, waiting: bool) -> None:
    async def scenario() -> None:
        client, transport = world(answered=False)
        loop = asyncio.get_running_loop()
        assert isinstance(loop, StillLoop)
        delegation = highlighting(client)
        task: asyncio.Task[object] = following(delegation)[0] if read else asyncio.ensure_future(_awaited(delegation))
        await turns()
        answer(transport, asked_for(transport, "job:create")[0], job_held("pending", revision=1))
        await turns()
        reopen(transport)
        await turns()
        ask = asked_for(transport, "job:status-requested")[0]
        if waiting:
            unanswered: JsonObject = {"message": "nothing answers", "code": "peer-unavailable"}
            transport.deliver(replace(ask, channel="job:status-failed", payload=unanswered))
            await turns()
        assert transport.pending_replies == ([] if waiting else [ask.correlation_id])
        assert loop.next_due() is not None

        task.cancel()
        await asyncio.gather(task, return_exceptions=True)
        await turns()
        assert transport.pending_replies == []
        assert loop.next_due() is None
        reopen(transport)
        await turns()
        # Nothing asks for the job to be stopped: it is only followed no more.
        assert [frame.channel for frame in transport.emitted] == ["job:create", "job:status-requested"]
        # `run_still` fails if a task is left, and nothing here has closed the client.

    run_still(scenario())


# ── What is asked for ───────────────────────────────────────────────────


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
        transport.queue_reply("job:create", [job_held("pending", "yield", revision=1)])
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
        assert [frame.payload["job"] for frame in asked_for(transport, "job:create")] == [
            {"jobType": "mark", "resourceId": "res-1", "params": {"motivation": "commenting", "density": 1.5}},
            {
                "jobType": "yield",
                "params": {"yields": "resource", "title": "A summary", "storageUri": "file://a-summary.md", "context": came},
            },
        ]
        announce(client, job_held("complete"))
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


def test_a_client_that_closes_ends_the_followers_of_its_jobs() -> None:
    async def scenario() -> None:
        client, transport = world()
        transport.queue_reply("job:create", [job_held("pending", revision=1)])
        task, _ = following(highlighting(client))
        awaited = asyncio.ensure_future(_awaited(highlighting(client)))
        await turns()
        await client.close()
        assert await soon(task) == ["pending 1", "bus.closed"]
        with pytest.raises(BusRequestError) as closed:
            await soon(awaited)
        assert closed.value.code == "bus.closed"

    run(scenario())
