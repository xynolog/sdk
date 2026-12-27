"""`job.claim`: a worker's claims and the jobs it comes to hold.

The rules are protocol/contract/WORKER-CONTRACT.md's, and the worker conformance
suite (protocol/conformance/worker) holds them on the wire. These are the same
rules over a transport the test answers by hand: the stand-in dispatcher
below answers each `job:claim` with what a test offered, refused, or with
nothing pending, and the stand-in record answers each commit. Two tables are
run here too: whether a job matches a filter, and whether a failed job is
retried.
"""

import asyncio
from collections import deque
from collections.abc import AsyncGenerator, Awaitable, Callable, Collection, Coroutine, Generator, Mapping, Sequence
from contextlib import asynccontextmanager, contextmanager
from functools import partial
from typing import Final

import pytest
import xynolog_protocol_data
from aio import Heard, StillLoop, pass_time, run, run_still, soon, turns, until
from checkout import PROTOCOL
from json_values import JsonObject, objects, text
from opentelemetry import context as otel_context
from opentelemetry import trace as otel_trace
from opentelemetry.trace import NonRecordingSpan, SpanContext, TraceFlags
from pydantic import JsonValue, TypeAdapter
from test_corpus_payloads import BOUND, resolved

from xynolog import telemetry
from xynolog.bus import reply_channels_for
from xynolog.claims import (
    JOB_CLAIM_CHANNELS,
    JOB_COMMIT_CHANNELS,
    Claims,
    HeldJob,
    HeldMarkJob,
    HeldYieldJob,
    will_retry_after,
)
from xynolog.client import XynologClient
from xynolog.error_codes import BUS_REQUEST_ERROR_CODES, TRANSPORT_ERROR_CODES
from xynolog.errors import BusRequestError, TransportError, XynologError
from xynolog.events import Events
from xynolog.identifiers import ResourceId
from xynolog.job_filter import job_matches_filter
from xynolog.model import written
from xynolog.operations import MARK_COMMIT
from xynolog.retry import FOLLOW, RetryFacts
from xynolog.testing import (
    Delay,
    Deliver,
    DropReply,
    FaultAction,
    FaultyTransport,
    InMemoryContent,
    RequestLogEntry,
    StubGateway,
)
from xynolog.timing import ERRORS_KEPT_FOR_FIRST_READER_COUNT, MARK_COMMIT_AGAIN_MS, MARK_COMMIT_TIMEOUT_MS, ClientTiming
from xynolog.transport import ConnectionState, Frame, FrameSink, PendingReply, ResourceHold, Transport
from xynolog.types import (
    AnchoredTextJobDone,
    Annotation,
    ClaimOptions,
    ClaimRefusal,
    FrameRefusal,
    Instrument,
    JobCheckpoint,
    JobFailure,
    JobFilter,
    JobParams,
    JobProgress,
    JobReached,
    JobType,
    MarkJobDone,
    RequestFailureCode,
    TraceCarrier,
    UnitCursor,
    YieldJobDone,
)
from xynolog.watched import Watched

_FILTERS: Final = TypeAdapter[list[JobFilter]](list[JobFilter])
EVERYTHING: Final = _FILTERS.validate_python(
    [
        *(
            {"jobType": "mark", "params": {"motivation": motivation}}
            for motivation in ("highlighting", "commenting", "assessing", "linking", "tagging")
        ),
        {"jobType": "yield", "params": {"yields": "resource"}},
    ]
)
TAGGING: Final = _FILTERS.validate_python([{"jobType": "mark", "params": {"motivation": "tagging"}}])

RESOURCE: Final = ResourceId("res-1")
WORKER_SUITE: Final = xynolog_protocol_data.worker_suite(PROTOCOL)


def steps(case: str) -> list[JsonObject]:
    """The steps of the `worker` suite's case `case`."""
    stated = WORKER_SUITE[case]
    assert isinstance(stated, dict), f"{case} is no object"
    return objects(stated["steps"], f"{case}'s steps")


REQUESTS: Final = ("job:claim", "mark:commit")
"""What a worker asks and waits to be answered: its claims, and its commits."""
WORKER: Final = (*JOB_CLAIM_CHANNELS, *JOB_COMMIT_CHANNELS)
"""What a worker's stream names: what its claims read, and what its commits await."""
NOBODY_RECORDS: Final[JsonObject] = {"message": "nobody answers mark:commit", "code": "peer-unavailable"}
"""What the gateway answers a commit with while no service that records annotations is connected."""
COMMIT_WAIT: Final = MARK_COMMIT_TIMEOUT_MS / 1000
"""How long one sending of a commit waits for its answer, in seconds. The commit has twice this."""
COMMIT_AGAIN: Final = MARK_COMMIT_AGAIN_MS / 1000
"""How long after a sending failed the next is sent, in seconds, where it did not fail for want of time."""


def running(job_id: str, job_type: str = "mark", *, params: JsonObject, metadata: JsonObject | None = None) -> JsonObject:
    """A running job as the dispatcher returns one from a claim: `params` as its caller sent them, and the resource the dispatcher adds."""
    return {
        "status": "running",
        "metadata": {
            "id": job_id,
            "type": job_type,
            "userId": "did:web:kb.example:users:u",
            "created": "2026-01-01T00:00:00.000Z",
            "revision": 2,
            "retryCount": 0,
            "maxRetries": 1,
            **(metadata or {}),
        },
        "params": {"resourceId": "res-1", **params},
        "startedAt": "2026-01-01T00:00:01.000Z",
        "progress": {},
    }


def highlighting() -> JsonObject:
    """A highlighting job's params."""
    return {"motivation": "highlighting"}


def tagging() -> JsonObject:
    """A tagging job's params, as the caller sent them."""
    return {"motivation": "tagging", "schemaId": "legal-irac", "categories": ["Issue"]}


def described(resource_id: str) -> JsonObject:
    """A resource as a gathered context describes it."""
    return {"@context": "https://schema.org", "@id": resource_id, "name": "A resource", "representations": []}


def gathered(focus: JsonObject) -> JsonObject:
    """A gathered context focused on `focus`, with nothing around it."""
    return {"focus": focus, "graph": {"nodes": [], "edges": []}, "metadata": {}}


def generation(context: JsonObject) -> JsonObject:
    """A yield job's params: the resource it makes, and from `context`."""
    return {"yields": "resource", "title": "A summary", "storageUri": "file://summary.md", "context": context}


def queued(motivation: str) -> JsonObject:
    """An announcement of a `mark` job of `motivation`.

    It states less than the spec has a tagging job state, on purpose: an
    announcement is compared with a claim as it came, so one this SDK could
    not type still wakes a worker whose claim it matches.
    """
    return {
        "jobId": "job-announced",
        "jobType": "mark",
        "resourceId": "res-9",
        "userId": "did:web:kb.example:users:u",
        "params": {"motivation": motivation},
    }


def annotation(annotation_id: str) -> JsonObject:
    """An annotation as the wire carries one: already made, with its id."""
    return {
        "@context": "http://www.w3.org/ns/anno.jsonld",
        "type": "Annotation",
        "id": annotation_id,
        "motivation": "highlighting",
        "target": {"source": "res-1", "selector": {"type": "TextQuoteSelector", "exact": f"the words of {annotation_id}"}},
        "created": "2026-01-01T00:00:00.000Z",
    }


def made(annotation_id: str) -> Annotation:
    """That annotation, as a worker hands one to a commit."""
    return Annotation.model_validate(annotation(annotation_id))


class NotTaking:
    """`transport`, but for what is said on a channel of `refused`: it is sent, and its emit raises that channel's failure."""

    def __init__(self, transport: FaultyTransport, refused: Mapping[str, Callable[[str], XynologError]]) -> None:
        self._transport: Final = transport
        self._refused: Final = refused

    @property
    def base_url(self) -> str:
        return self._transport.base_url

    async def emit(
        self, channel: str, payload: Mapping[str, JsonValue], *, scope: ResourceId | None = None, correlation_id: str | None = None
    ) -> int | None:
        sent = await self._transport.emit(channel, payload, scope=scope, correlation_id=correlation_id)
        if channel in self._refused:
            raise self._refused[channel](f"the gateway did not take {channel}")
        return sent

    def frames(self, channel: str) -> Events[Frame | FrameRefusal]:
        return self._transport.frames(channel)

    def is_subscribed(self, channel: str) -> bool:
        return self._transport.is_subscribed(channel)

    def subscribe_to_resource(self, resource_id: ResourceId) -> ResourceHold:
        return self._transport.subscribe_to_resource(resource_id)

    @property
    def state(self) -> Watched[ConnectionState]:
        return self._transport.state

    def failures(self) -> Events[TransportError]:
        return self._transport.failures()

    def bridge_into(self, bus: FrameSink) -> None:
        self._transport.bridge_into(bus)

    def track_reply(self, correlation_id: str, reply_channels: Collection[str]) -> PendingReply:
        return self._transport.track_reply(correlation_id, reply_channels)

    async def close(self) -> None:
        await self._transport.close()


class World:
    """A client, a stand-in dispatcher that answers its claims, and a stand-in record that answers its commits.

    The record acknowledges every commit, unless a test has it do otherwise.
    Its stream names `channels`: a worker's, `WORKER`, or what a test names.
    What the `wire` does to each request in turn is the transport's schedule,
    begun again at its end: a reply it drops is an answer nobody receives.
    What is said on a channel of `not_taken` is sent, and the gateway does not
    take it: its emit raises that channel's failure, made of its message.
    """

    def __init__(
        self,
        *,
        channels: tuple[str, ...],
        wire: Sequence[FaultAction] = (),
        not_taken: Mapping[str, Callable[[str], XynologError]] | None = None,
    ) -> None:
        self.offered: Final[deque[JsonObject]] = deque()
        self.refusals: Final[deque[JsonObject]] = deque()
        self.commit_refusals: Final[deque[JsonObject]] = deque()
        """The failure each next sending of a commit is answered with, in order, where the record would acknowledge it."""
        self.claimed_in: Final[list[str | None]] = []
        """The trace each claim was made in, in order: its id, or nothing for a claim made in none."""
        self.transport: Final = FaultyTransport(wire, make_response=self._answer, channels=channels)
        self.transport.refuse_when(self._refusal)
        over: Transport = self.transport if not_taken is None else NotTaking(self.transport, not_taken)
        self.client: Final = XynologClient(over, InMemoryContent(), StubGateway(), timing=ClientTiming())

    def _refusal(self, operation: str, payload: Mapping[str, JsonValue]) -> JsonObject | None:
        match operation:
            case "job:claim":
                # Asked as the claim is sent, so where the claim is made is where this runs.
                made_in = otel_trace.get_current_span().get_span_context()
                self.claimed_in.append(f"{made_in.trace_id:032x}" if made_in.is_valid else None)
                if self.refusals:
                    return self.refusals.popleft()
                return None if self.offered else {"message": "No pending job matches", "code": "none-pending"}
            case "mark:commit":
                return self.commit_refusals.popleft() if self.commit_refusals else None
            case _:
                return None

    def _answer(self, operation: str, payload: Mapping[str, JsonValue]) -> JsonValue:
        match operation:
            case "job:claim":
                return self.offered.popleft()
            case "mark:commit":
                ids = [committed["id"] for committed in objects(payload["annotations"], "annotations")]
                return {"persisted": len(ids), "annotationIds": ids}
            case _:
                raise AssertionError(f"nothing is scripted to answer {operation}")

    def relay(self, channel: str, payload: JsonObject) -> None:
        """A broadcast the gateway relays to this worker."""
        self.transport.deliver(Frame(channel=channel, payload=payload))

    def relay_refused(self, channel: str) -> None:
        """A broadcast the gateway relays to this worker that its transport refuses: its payload is no object."""
        self.transport.deliver(
            FrameRefusal(channel=channel, member="payload", reason="malformed", payload="job-8", scope=None, correlation_id=None)
        )

    def sent(self, channel: str) -> list[JsonObject]:
        return [dict(frame.payload) for frame in self.transport.emitted if frame.channel == channel]

    def requested(self, operation: str) -> list[RequestLogEntry]:
        """Every request of `operation` sent so far, in order."""
        return [entry for entry in self.transport.request_log if entry.channel == operation]

    def said(self) -> list[tuple[str, JsonObject]]:
        """Everything said that is not a request: the lifecycle, in order. Each is global, and nobody's reply."""
        said: list[tuple[str, JsonObject]] = []
        for frame in self.transport.emitted:
            if frame.channel not in REQUESTS:
                assert (frame.scope, frame.correlation_id) == (None, None), frame.channel
                said.append((frame.channel, dict(frame.payload)))
        return said

    async def over(self) -> None:
        await self.client.close()
        await self.transport.close()


@contextmanager
def in_span(digit: int) -> Generator[None]:
    """Be inside a span of the trace `digit` names, as a worker's code is inside the span it opened for a job."""
    with in_span_of(str(digit) * 32, str(digit) * 16):
        yield


@contextmanager
def in_span_of(trace_id: str, span_id: str) -> Generator[None]:
    """Be inside the sampled span `span_id` of the trace `trace_id`, each as W3C Trace Context writes it."""
    span = NonRecordingSpan(
        SpanContext(trace_id=int(trace_id, 16), span_id=int(span_id, 16), is_remote=False, trace_flags=TraceFlags(TraceFlags.SAMPLED))
    )
    token = otel_context.attach(otel_trace.set_span_in_context(span))
    try:
        yield
    finally:
        otel_context.detach(token)


async def held(claims: Claims) -> HeldJob:
    """The job the claims hand out next."""
    handed = await soon(anext(claims), within=2.0)
    assert not isinstance(handed, ClaimRefusal), handed
    return handed


async def finish(job: HeldJob) -> None:
    """Complete a held `mark` job that found nothing. A completion is its verb's, so the verb is read first."""
    assert isinstance(job, HeldMarkJob)
    await job.complete(MarkJobDone(found=0, persisted=0))


def now[T](watched: Watched[T]) -> T:
    """What `watched` holds at this moment: read again each time, since it changes under the test."""
    return watched.value


@asynccontextmanager
async def holding(
    w: World, *, timeout_ms: int = MARK_COMMIT_TIMEOUT_MS, again_ms: int = MARK_COMMIT_AGAIN_MS
) -> AsyncGenerator[tuple[Claims, HeldJob]]:
    """The claims of a worker of `w`, and `job-1`, which it holds. Leaving the block stops the worker and ends the world."""
    w.offered.append(running("job-1", params=highlighting()))
    options = ClaimOptions(accepts=EVERYTHING, mark_commit_timeout_ms=timeout_ms, mark_commit_again_ms=again_ms)
    async with w.client.job.claim(options) as claims:
        yield claims, await held(claims)
    await w.over()


async def begun(commit: Coroutine[object, object, None]) -> asyncio.Task[None]:
    """`commit`, begun: its first sending is out, and an answer the wire neither delays nor drops has come."""
    committing = asyncio.create_task(commit)
    await turns()
    return committing


async def ended(committing: asyncio.Task[None]) -> RequestFailureCode | None:
    """What a commit that is over by now ended with: the code it failed with, or nothing when it was established."""
    await turns()
    assert committing.done(), "the commit still waits"
    failed = committing.exception()
    if failed is None:
        return None
    assert isinstance(failed, BusRequestError | TransportError), failed
    return failed.code


# ── The two tables ──────────────────────────────────────────────


def test_whether_a_job_matches_a_filter_is_the_tables_answer() -> None:
    cases = xynolog_protocol_data.jobs_filter_cases(PROTOCOL).cases
    for case in cases:
        assert isinstance(case.filter, dict), f"{case.why}: its filter is no object"
        assert job_matches_filter(case.filter, written(case.job)) is case.matches, case.why
    assert {case.matches for case in cases} == {True, False}, "the table asks both ways"


def test_whether_a_failed_job_is_retried_is_the_tables_answer() -> None:
    cases = xynolog_protocol_data.jobs_retry_cases(PROTOCOL).cases
    assert cases
    for case in cases:
        assert will_retry_after(case.retry_count, case.max_retries, case.failure_class) is case.retries, case.why


# ── A worker claims when it becomes idle, and at no other time ──


def test_claims_nothing_until_read_then_claims_and_holds_the_job_as_the_record_states_it() -> None:
    async def scenario() -> None:
        w = World(channels=WORKER)
        cursor: JsonObject = {"next": 1200, "size": 800, "found": 4, "emitted": 3, "errors": 0}
        w.offered.append(
            running(
                "job-1",
                metadata={"retryCount": 1, "maxRetries": 3, "completedUnits": ["Person"], "unitCursors": {"Place": cursor}},
                params={"motivation": "highlighting", "density": 3},
            )
        )
        async with w.client.job.claim(ClaimOptions(accepts=EVERYTHING[:1])) as claims:
            await turns()
            assert w.sent("job:claim") == []

            job = await held(claims)
            assert w.sent("job:claim") == [{"accepts": [{"jobType": "mark", "params": {"motivation": "highlighting"}}]}]
            assert (job.job_id, job.job_type, job.resource_id) == ("job-1", "mark", "res-1")
            assert (job.retry_count, job.max_retries, job.attempt) == (1, 3, 2)
            assert list(job.completed_units) == ["Person"]
            assert {unit: cursor.next for unit, cursor in job.unit_cursors.items()} == {"Place": 1200}
            assert (job.annotation_id, job.cancelled.value, job.settled) == (None, False, False)
            await finish(job)
        await w.over()

    run(scenario())


def test_claims_again_when_a_job_is_settled_and_an_announcement_while_one_is_held_is_ignored() -> None:
    async def scenario() -> None:
        w = World(channels=WORKER)
        w.offered.extend(running(job_id, params=highlighting()) for job_id in ("job-1", "job-2", "job-3"))
        async with w.client.job.claim(ClaimOptions(accepts=EVERYTHING)) as claims:
            first = await held(claims)
            w.relay("job:queued", queued("highlighting"))
            await turns()
            assert len(w.sent("job:claim")) == 1, "no claim while holding a job"

            await finish(first)
            second = await held(claims)
            assert (len(w.sent("job:claim")), second.job_id) == (2, "job-2")
            await second.fail("kaboom")
            third = await held(claims)
            await third.cancel()
            await turns()
            assert len(w.sent("job:claim")) == 4, "the settle asks, and is told nothing is pending"
        await w.over()

    run(scenario())


def test_a_matching_announcement_claims_and_one_that_matches_no_filter_does_not() -> None:
    async def scenario() -> None:
        w = World(channels=WORKER)
        async with w.client.job.claim(ClaimOptions(accepts=TAGGING)) as claims:
            reading = asyncio.ensure_future(held(claims))
            await turns()
            assert len(w.sent("job:claim")) == 1, "the first claim, answered with nothing pending"

            w.relay("job:queued", queued("highlighting"))
            await turns()
            assert len(w.sent("job:claim")) == 1, "no round trip for a job this worker does not take"

            w.offered.append(running("job-1", params=tagging()))
            w.relay("job:queued", queued("tagging"))
            await finish(await reading)
            await turns()
            assert len(w.sent("job:claim")) == 3, "and the settle asks"
        await w.over()

    run(scenario())


def test_an_announcement_its_transport_refused_wakes_the_worker_as_a_matching_one_would_since_no_filter_can_be_compared_with_it() -> None:
    async def scenario() -> None:
        # Each claim is answered a tenth of a second after it is sent, so that one is in flight when an announcement comes.
        w = World(channels=WORKER, wire=[Delay(100)])
        async with w.client.job.claim(ClaimOptions(accepts=TAGGING)) as claims:
            reading = asyncio.ensure_future(held(claims))
            await turns()
            assert len(w.sent("job:claim")) == 1, "the first claim, in flight"

            w.relay_refused("job:queued")
            await turns()
            assert len(w.sent("job:claim")) == 1, "a claim is in flight: one more is owed"
            await pass_time(0.15, step=0.05)
            assert len(w.sent("job:claim")) == 2, "exactly one more"
            await pass_time(0.15, step=0.05)
            assert len(w.sent("job:claim")) == 2

            w.offered.append(running("job-1", params=tagging()))
            w.relay_refused("job:queued")
            await turns()
            assert len(w.sent("job:claim")) == 3, "holding nothing: a claim"
            await pass_time(0.15, step=0.05)
            job = await soon(reading)

            w.relay_refused("job:queued")
            await turns()
            assert len(w.sent("job:claim")) == 3, "holding a job: nothing"
            await finish(job)
            await pass_time(0.15, step=0.05)
        await w.over()

    run(scenario())


def test_claims_when_the_stream_opens_and_when_it_opens_again() -> None:
    async def scenario() -> None:
        w = World(channels=WORKER)
        w.transport.set_state("connecting")
        async with w.client.job.claim(ClaimOptions(accepts=EVERYTHING)) as claims:
            reading = asyncio.ensure_future(anext(claims))
            await turns()
            assert w.sent("job:claim") == [], "a claim on a closed stream would only be refused here"

            w.transport.set_state("open")
            await turns()
            assert len(w.sent("job:claim")) == 1
            w.transport.set_state("reconnecting")
            await turns()
            assert len(w.sent("job:claim")) == 1, "losing the stream claims nothing"
            w.transport.set_state("open")
            await turns()
            assert len(w.sent("job:claim")) == 2, "regaining it asks"
            reading.cancel()
        await w.over()

    run(scenario())


def test_a_refusal_is_handed_out_with_its_code_and_a_reply_that_names_no_job_is_refused_here() -> None:
    async def scenario() -> None:
        w = World(channels=WORKER)
        w.refusals.append({"message": "the caller is not a worker for this knowledge base", "code": "unauthorized"})
        async with w.client.job.claim(ClaimOptions(accepts=EVERYTHING)) as claims:
            assert await soon(anext(claims)) == ClaimRefusal(
                code="bus.unauthorized", message="the caller is not a worker for this knowledge base"
            )
            assert len(w.sent("job:claim")) == 1, "it does not ask again by itself"

            # WORKER-CONTRACT C9: a worker must not run what it cannot read, and goes on claiming.
            w.offered.append({"status": "running"})
            w.relay("job:queued", queued("highlighting"))
            refused = await soon(anext(claims))
            assert isinstance(refused, ClaimRefusal), refused
            assert refused.code is None, "a failure of this worker's own, under no bus code"

            w.offered.append(running("job-1", params=highlighting()))
            w.relay("job:queued", queued("highlighting"))
            await finish(await held(claims))
        await w.over()

    run(scenario())


def test_of_the_refusals_nobody_has_read_the_latest_are_kept_in_order_and_the_job_claimed_after_them_is_handed_out_after_them() -> None:
    beyond = 3
    refused = ERRORS_KEPT_FOR_FIRST_READER_COUNT + beyond

    async def scenario() -> None:
        w = World(channels=WORKER)
        w.refusals.extend({"message": f"refusal {serial}", "code": "peer-unavailable"} for serial in range(refused + 1))
        async with w.client.job.claim(ClaimOptions(accepts=EVERYTHING)) as claims:
            # The first read begins claiming, and is handed the first refusal.
            assert await soon(anext(claims)) == ClaimRefusal(code="bus.peer-unavailable", message="refusal 0")
            # Then nobody reads while each wake-up is refused.
            for _ in range(refused):
                w.relay("job:queued", queued("highlighting"))
                await turns()
            assert len(w.sent("job:claim")) == refused + 1
            w.offered.append(running("job-1", params=highlighting()))
            w.relay("job:queued", queued("highlighting"))
            await turns()

            handed = [await soon(anext(claims)) for _ in range(ERRORS_KEPT_FOR_FIRST_READER_COUNT)]
            assert handed == [
                ClaimRefusal(code="bus.peer-unavailable", message=f"refusal {serial}") for serial in range(1 + beyond, refused + 1)
            ]
            job = await held(claims)
            assert job.job_id == "job-1"
            await finish(job)
        await w.over()

    run(scenario())


def test_a_stream_that_does_not_name_what_claiming_reads_cannot_carry_a_workers_claims() -> None:
    async def scenario() -> None:
        # A worker on such a stream would claim once and never be woken, with nothing to show for it.
        w = World(channels=("job:claimed", "job:claim-failed"))
        claims = w.client.job.claim(ClaimOptions(accepts=EVERYTHING))
        with pytest.raises(BusRequestError) as refused:
            await anext(claims)
        assert refused.value.code == "bus.unsubscribed"
        assert "job:queued, job:cancel-requested" in refused.value.message
        assert w.sent("job:claim") == []
        await claims.aclose()
        await w.over()

    run(scenario())


# ── The held job ────────────────────────────────────────────────


def test_a_held_job_says_its_whole_lifecycle_itself() -> None:
    async def scenario() -> None:
        w = World(channels=WORKER)
        w.offered.append(running("job-1", metadata={"retryCount": 1}, params=highlighting()))
        cursor: JsonObject = {"next": 1200, "size": 800, "found": 4, "emitted": 3, "errors": 0}
        async with w.client.job.claim(ClaimOptions(accepts=EVERYTHING)) as claims:
            job = await held(claims)
            assert isinstance(job, HeldMarkJob)
            await job.start()
            await job.progress(JobProgress(percentage=40))
            await job.checkpoint(JobCheckpoint(completed_units=["Person"], unit_cursors={"Place": UnitCursor.model_validate(cursor)}))
            await soon(job.commit(RESOURCE, [made("ann-1")]))
            await job.complete(MarkJobDone(found=9, persisted=7))
            with pytest.raises(RuntimeError, match="already settled"):
                await job.fail("too late")

        identity: JsonObject = {"resourceId": "res-1", "jobId": "job-1", "jobType": "mark", "attempt": 2}
        assert w.said() == [
            ("job:start", identity),
            ("job:report-progress", {**identity, "percentage": 40, "progress": {"percentage": 40}}),
            ("job:checkpoint", {"jobId": "job-1", "completedUnits": ["Person"], "unitCursors": {"Place": cursor}}),
            ("job:complete", {**identity, "result": {"found": 9, "persisted": 7}}),
        ]
        await w.over()

    run(scenario())


# WORKER-CONTRACT R3: params that are wrong are wrong at every attempt.
def test_a_job_whose_params_are_not_its_job_types_is_failed_at_once_and_never_handed_out() -> None:
    async def scenario() -> None:
        w = World(channels=WORKER)
        untitled = generation(gathered({"kind": "resource", "resource": described("res-1")}))
        del untitled["title"]
        # A null where the context allows none is a fault, not an absence.
        unsimilar = gathered({"kind": "annotation", "annotation": annotation("ann-7"), "sourceResource": described("res-1")})
        unsimilar["semanticContext"] = None
        w.offered.extend(
            [
                running("job-1", "yield", metadata={"maxRetries": 3}, params=untitled),
                running("job-2", metadata={"retryCount": 1, "maxRetries": 3}, params={"motivation": "highlighting", "density": "many"}),
                running("job-3", "yield", params=generation(unsimilar)),
                running("job-4", params=highlighting()),
            ]
        )
        async with w.client.job.claim(ClaimOptions(accepts=EVERYTHING)) as claims:
            job = await held(claims)
            assert job.job_id == "job-4"
            assert len(w.sent("job:claim")) == 4, "it goes on claiming after each"

            def failed(job_id: str, job_type: str, attempt: int, error: str) -> tuple[str, JsonObject]:
                return (
                    "job:fail",
                    {
                        "resourceId": "res-1",
                        "jobId": job_id,
                        "jobType": job_type,
                        "attempt": attempt,
                        "error": error,
                        "failureClass": "deterministic",
                        "willRetry": False,
                    },
                )

            assert w.said() == [
                failed("job-1", "yield", 1, "the params of a `yield` job are not `YieldJobParams`'s: it has no `title`"),
                failed("job-2", "mark", 2, "the params of a `mark` job are not `MarkJobParams`'s: its `density` is malformed"),
                failed(
                    "job-3",
                    "yield",
                    1,
                    "the params of a `yield` job are not `YieldJobParams`'s: its `context.semanticContext` is malformed",
                ),
            ], "no job:start for any"
            await finish(job)
        await w.over()

    run(scenario())


def test_a_job_whose_params_are_not_its_job_types_is_failed_in_the_trace_its_reply_arrived_in() -> None:
    async def scenario() -> None:
        # The first claim's own answer is lost on the wire, and the test answers it by hand.
        w = World(channels=WORKER, wire=[DropReply(), Deliver()])
        arrived_in = TraceCarrier(traceparent="00-0af7651916cd43dd8448eb211c80319c-b7ad6b7169203331-01")
        async with w.client.job.claim(ClaimOptions(accepts=EVERYTHING)) as claims:
            reading = asyncio.ensure_future(held(claims))
            await turns()
            (claim,) = w.requested("job:claim")
            # What the claim its failure makes is answered with.
            w.offered.append(running("job-2", params=highlighting()))
            w.transport.deliver(
                Frame(
                    channel="job:claimed",
                    payload={"response": running("job-1", params={"motivation": "highlighting", "density": "many"})},
                    correlation_id=claim.correlation_id,
                    trace=arrived_in,
                )
            )
            job = await reading
            assert job.job_id == "job-2"
            (failed,) = [frame for frame in w.transport.emitted if frame.channel == "job:fail"]
            assert failed.payload["jobId"] == "job-1"
            assert failed.trace is not None, "its failure was sent in no trace"
            assert failed.trace.traceparent.split("-")[1] == "0af7651916cd43dd8448eb211c80319c"
            await finish(job)
        await w.over()

    run(scenario())


def test_a_job_whose_params_are_not_its_job_types_is_settled_here_even_when_the_gateway_does_not_take_its_failure() -> None:
    async def scenario() -> None:
        w = World(channels=WORKER, not_taken={"job:fail": partial(TransportError, "error")})
        w.offered.extend(
            [
                running("job-1", metadata={"retryCount": 1, "maxRetries": 3}, params={"motivation": "highlighting", "density": "many"}),
                running("job-2", params=highlighting()),
            ]
        )
        async with w.client.job.claim(ClaimOptions(accepts=EVERYTHING)) as claims:
            job = await held(claims)
            assert job.job_id == "job-2", "the job whose failure was not taken is never handed out"
            assert [channel for channel, _ in w.said()] == ["job:fail"]
            assert len(w.sent("job:claim")) == 2, "the worker goes on claiming"
            await finish(job)
        await w.over()

    run(scenario())


def test_a_stop_whose_failure_the_gateway_does_not_take_still_stops() -> None:
    async def scenario() -> None:
        w = World(channels=WORKER, not_taken={"job:fail": partial(TransportError, "error")})
        w.offered.append(running("job-1", params=highlighting()))
        async with w.client.job.claim(ClaimOptions(accepts=EVERYTHING)) as claims:
            held_when_stopped = await held(claims)
        assert held_when_stopped.settled
        assert [said["error"] for said in w.sent("job:fail")] == ["The worker stopped while it held the job"]
        with pytest.raises(StopAsyncIteration):
            await anext(claims)
        await w.over()

    run(scenario())


def test_a_yield_job_focused_on_an_annotation_is_anchored_to_it_and_says_so() -> None:
    async def scenario() -> None:
        w = World(channels=WORKER)
        w.offered.append(
            running(
                "job-1",
                "yield",
                metadata={"maxRetries": 0},
                params=generation(
                    gathered({"kind": "annotation", "annotation": annotation("ann-7"), "sourceResource": described("res-1")})
                ),
            )
        )
        async with w.client.job.claim(ClaimOptions(accepts=EVERYTHING)) as claims:
            job = await held(claims)
            assert isinstance(job, HeldYieldJob)
            assert job.annotation_id == "ann-7"
            await job.start()
            with pytest.raises(RuntimeError, match="first message"):
                await job.start()
            await job.progress(JobProgress(percentage=5))
            await job.complete(
                YieldJobDone(resource_id=job.resource_id, resource_name="Ouranos", truncated=False, citations=2, citations_dropped=1)
            )

        identity: JsonObject = {"resourceId": "res-1", "jobId": "job-1", "jobType": "yield", "attempt": 1, "annotationId": "ann-7"}
        said = w.said()
        # What it yields is said as it starts, and in no message after.
        assert said[0] == ("job:start", {**identity, "yields": "resource"})
        assert all("yields" not in payload for _, payload in said[1:])
        assert said[1][1]["progress"] == {"percentage": 5, "annotationId": "ann-7"}
        made: JsonObject = {
            "resourceId": "res-1",
            "resourceName": "Ouranos",
            "truncated": False,
            "citations": 2,
            "citationsDropped": 1,
        }
        assert said[2] == ("job:complete", {**identity, "result": made})
        await w.over()

    run(scenario())


SAID_OF_A_JOB: Final = ("job:start", "job:report-progress", "job:complete", "job:fail")


def the_job_and_what_it_says(case: str) -> tuple[JsonObject, dict[str, JsonValue]]:
    """The job of protocol/conformance/worker/cases/`case`.json, and what it is to send on each channel, as the case states them."""
    names: dict[str, JsonValue] = dict(BOUND)
    sends: dict[str, JsonValue] = {}
    for step in steps(case):
        if isinstance(bindings := step.get("let"), dict):
            names.update({name: resolved(bound, names) for name, bound in bindings.items()})
        if isinstance(body := step.get("body"), dict) and body.get("channel") in SAID_OF_A_JOB:
            sends[text(body["channel"], "channel")] = resolved(body["payload"], names)
    (job,) = objects([names["job"]], "job")
    return job, sends


def test_a_job_for_a_text_says_so_as_it_starts_and_what_became_of_it_as_the_conformance_case_says() -> None:
    job, sends = the_job_and_what_it_says("text-job")
    (completed,) = objects([sends["job:complete"]], "job:complete")

    async def scenario() -> None:
        w = World(channels=WORKER)
        w.offered.append(job)
        async with w.client.job.claim(ClaimOptions(accepts=EVERYTHING)) as claims:
            held_job = await held(claims)
            assert isinstance(held_job, HeldYieldJob)
            assert held_job.annotation_id is None
            await held_job.start()
            await held_job.progress(JobProgress(percentage=40))
            await held_job.complete(AnchoredTextJobDone.model_validate(completed["result"]))
        assert w.said() == list(sends.items())
        await w.over()

    run(scenario())


def test_an_anchored_job_names_its_annotation_on_its_start_its_progress_and_its_failure_as_the_conformance_case_says() -> None:
    job, sends = the_job_and_what_it_says("anchored-job")

    async def scenario() -> None:
        w = World(channels=WORKER)
        w.offered.append(job)
        async with w.client.job.claim(ClaimOptions(accepts=EVERYTHING)) as claims:
            held_job = await held(claims)
            await held_job.start()
            await held_job.progress(JobProgress(percentage=40))
            await held_job.fail("the model timed out", JobFailure(failure_class="transient"))
        assert dict(w.said()) == sends
        await w.over()

    run(scenario())


@pytest.mark.parametrize(("case", "verb"), [("lifecycle", HeldMarkJob), ("anchored-job", HeldYieldJob), ("text-job", HeldYieldJob)])
def test_a_held_job_describes_its_params_as_its_verbs_without_what_the_dispatcher_adds_as_the_conformance_case_says(
    case: str, verb: type[HeldMarkJob] | type[HeldYieldJob]
) -> None:
    # protocol/conformance/worker/cases/<case>.json: the job it offers, and the params the job is claimed with.
    names: dict[str, JsonValue] = dict(BOUND)
    claimed: JsonObject = {}
    for step in steps(case):
        if isinstance(bindings := step.get("let"), dict):
            names.update({name: resolved(bound, names) for name, bound in bindings.items()})
        if isinstance(stated := step.get("claimed"), dict):
            (claimed,) = objects([resolved(stated, names)], "claimed")
    (offered,) = objects([names["job"]], "job")
    (params,) = objects([claimed["params"]], "params")
    added = {field.alias or name for name, field in JobParams.model_fields.items()}

    async def scenario() -> None:
        w = World(channels=WORKER)
        w.offered.append(offered)
        async with w.client.job.claim(ClaimOptions(accepts=EVERYTHING)) as claims:
            job = await held(claims)
            assert isinstance(job, verb)
            assert written(job.description) == {name: value for name, value in params.items() if name not in added}
            await job.fail("the model timed out")
        await w.over()

    run(scenario())


def test_a_failure_says_whether_it_will_be_retried_and_a_cancel_says_only_what_its_command_names() -> None:
    async def scenario() -> None:
        w = World(channels=WORKER)
        w.offered.extend(
            [
                running("job-1", metadata={"retryCount": 0, "maxRetries": 1}, params=highlighting()),
                running("job-2", metadata={"retryCount": 1, "maxRetries": 1}, params=highlighting()),
                running("job-3", params=highlighting()),
                running("job-4", params=highlighting()),
            ]
        )
        async with w.client.job.claim(ClaimOptions(accepts=EVERYTHING)) as claims:
            await (await held(claims)).fail("the model timed out", JobFailure(completed_units=["Person"]))
            await (await held(claims)).fail("the model timed out")
            await (await held(claims)).cancel(JobReached(completed_units=["Person"]))
            # A failure no second attempt can change.
            await (await held(claims)).fail("the resource has no text", JobFailure(failure_class="deterministic"))

        base: JsonObject = {"resourceId": "res-1", "jobType": "mark"}
        assert w.sent("job:fail") == [
            # A class the worker does not know is not stated.
            {**base, "jobId": "job-1", "attempt": 1, "error": "the model timed out", "completedUnits": ["Person"], "willRetry": True},
            {**base, "jobId": "job-2", "attempt": 2, "error": "the model timed out", "willRetry": False},
            {
                **base,
                "jobId": "job-4",
                "attempt": 1,
                "error": "the resource has no text",
                "failureClass": "deterministic",
                "willRetry": False,
            },
        ]
        assert w.sent("job:cancel") == [{**base, "jobId": "job-3", "completedUnits": ["Person"]}]
        await w.over()

    run(scenario())


def test_a_cancellation_that_names_the_held_job_is_signalled_and_any_other_is_not() -> None:
    async def scenario() -> None:
        w = World(channels=WORKER)
        w.offered.append(running("job-1", params=highlighting()))
        async with w.client.job.claim(ClaimOptions(accepts=EVERYTHING)) as claims:
            job = await held(claims)
            w.relay("job:cancel-requested", {"jobId": "job-7"})
            await turns()
            assert now(job.cancelled) is False

            w.relay("job:cancel-requested", {"jobId": "job-1"})
            await turns()
            assert now(job.cancelled) is True
            await job.cancel()
        await w.over()

    run(scenario())


# WORKER-CONTRACT L8, and what Python has in place of a value being let go of.
def test_a_worker_that_stops_fails_the_job_it_holds_and_a_job_left_unsettled_is_failed() -> None:
    async def scenario() -> None:
        w = World(channels=WORKER)
        w.offered.extend([running("job-1", params=highlighting()), running("job-2", params=highlighting())])
        async with w.client.job.claim(ClaimOptions(accepts=EVERYTHING)) as claims:
            async with await held(claims):
                pass  # Held, and left without being settled.
            assert [said["error"] for said in w.sent("job:fail")] == ["The worker let go of the job without settling it"]

            stopped_with = await held(claims)
        # The worker stopped while it held the second.
        assert w.sent("job:fail")[1] == {
            "resourceId": "res-1",
            "jobId": "job-2",
            "jobType": "mark",
            "attempt": 1,
            "error": "The worker stopped while it held the job",
            "willRetry": True,
        }
        assert stopped_with.settled
        with pytest.raises(StopAsyncIteration):
            await anext(claims)
        assert len(w.sent("job:claim")) == 2, "and it claims nothing more"
        await w.over()

    run(scenario())


# ── What each call was done with (WORKER-CONTRACT L9) ───────────


def used(name: str) -> list[Instrument]:
    """What a worker says one of its calls was done with: one thing, called `name`."""
    return [Instrument(name=name)]


def said_with(name: str) -> JsonObject:
    """That, as a message says it."""
    return {"instrument": [{"name": name}]}


def done_with(w: World, job_id: str) -> list[tuple[str, JsonObject]]:
    """Each message that names the job, in order: its channel, and the `instrument` it says, or nothing where it has no such member."""
    return [
        (frame.channel, {name: said for name, said in frame.payload.items() if name == "instrument"})
        for frame in w.transport.emitted
        if frame.payload.get("jobId") == job_id
    ]


async def complete(job: HeldJob, instrument: list[Instrument] | None) -> None:
    """Complete `job` with what a job of its verb reports."""
    match job:
        case HeldMarkJob():
            await job.complete(MarkJobDone(found=3, persisted=3), instrument)
        case HeldYieldJob():
            made_one = YieldJobDone(
                resource_id=ResourceId("res-2"), resource_name="A summary", truncated=False, citations=0, citations_dropped=0
            )
            await job.complete(made_one, instrument)


async def fail(job: HeldJob, instrument: list[Instrument] | None) -> None:
    """Fail `job` for what its own work met."""
    await job.fail("the model timed out", instrument=instrument)


SETTLES: Final = {"job:complete": complete, "job:fail": fail}
VERBS: Final[dict[JobType, JsonObject]] = {
    "mark": highlighting(),
    "yield": generation(gathered({"kind": "resource", "resource": described("res-1")})),
}
"""A job's params, by its verb."""


@pytest.mark.parametrize("job_type", VERBS)
@pytest.mark.parametrize("settled", SETTLES)
def test_each_message_of_a_held_job_says_what_its_own_call_was_given_and_one_given_none_says_none(settled: str, job_type: JobType) -> None:
    settle = SETTLES[settled]

    async def scenario() -> None:
        w = World(channels=WORKER)
        w.offered.extend(running(job_id, job_type, params=VERBS[job_type]) for job_id in ("job-1", "job-2"))
        async with w.client.job.claim(ClaimOptions(accepts=EVERYTHING)) as claims:
            job = await held(claims)
            await job.start(used("a starter"))
            await soon(job.commit(RESOURCE, [made("ann-1")], used("a model")))
            await soon(job.commit(RESOURCE, [made("ann-2")]))
            await soon(job.commit(RESOURCE, [made("ann-3")], used("another model")))
            await settle(job, used("a finisher"))

            job = await held(claims)
            await job.start()
            await soon(job.commit(RESOURCE, [made("ann-4")], used("a model")))
            await settle(job, None)

        assert done_with(w, "job-1") == [
            ("job:start", said_with("a starter")),
            ("mark:commit", said_with("a model")),
            ("mark:commit", {}),
            ("mark:commit", said_with("another model")),
            (settled, said_with("a finisher")),
        ]
        assert done_with(w, "job-2") == [("job:start", {}), ("mark:commit", said_with("a model")), (settled, {})]
        await w.over()

    run(scenario())


def test_what_the_sdk_says_of_itself_says_nothing_of_what_the_workers_calls_were_done_with() -> None:
    async def scenario() -> None:
        w = World(channels=WORKER)
        untitled = generation(gathered({"kind": "resource", "resource": described("res-1")}))
        del untitled["title"]
        w.offered.extend(
            [
                running("job-1", params=highlighting()),
                running("job-2", "yield", params=untitled),
                running("job-3", params=highlighting()),
            ]
        )
        async with w.client.job.claim(ClaimOptions(accepts=EVERYTHING)) as claims:
            async with await held(claims) as job:
                await job.start(used("a model"))
                await soon(job.commit(RESOURCE, [made("ann-1")], used("a model")))
            job = await held(claims)
            await job.start(used("a model"))
            await soon(job.commit(RESOURCE, [made("ann-2")], used("a model")))

        given = [("job:start", said_with("a model")), ("mark:commit", said_with("a model"))]
        # Left without being settled.
        assert done_with(w, "job-1") == [*given, ("job:fail", {})]
        # Its params are not its job type's (R3).
        assert done_with(w, "job-2") == [("job:fail", {})]
        # Held when the worker stopped (L8).
        assert done_with(w, "job-3") == [*given, ("job:fail", {})]
        await w.over()

    run(scenario())


# ── A held job commits for itself (WORKER-CONTRACT A1, A4, A5, L10) ──


def test_what_a_workers_stream_names_for_its_commits_is_the_replies_of_a_commit() -> None:
    assert reply_channels_for(MARK_COMMIT) == JOB_COMMIT_CHANNELS


def test_a_stream_that_does_not_name_what_a_commit_awaits_carries_a_workers_claims_and_none_of_its_commits() -> None:
    async def scenario() -> None:
        # A worker that never commits names nothing more, and claims as any other.
        w = World(channels=JOB_CLAIM_CHANNELS)
        async with holding(w) as (_, job):
            assert await ended(await begun(job.commit(RESOURCE, [made("ann-1")]))) == "bus.unsubscribed"
            assert w.sent("mark:commit") == []
            await job.fail("its stream names no reply to a commit")

    run_still(scenario())


def test_a_commit_cites_the_job_and_is_established_when_the_record_acknowledges_it_and_not_before() -> None:
    async def scenario() -> None:
        # The acknowledgement takes half a minute to arrive: inside the wait of the commit's first sending.
        w = World(channels=WORKER, wire=[Deliver(), Delay(30_000), Deliver()])
        async with holding(w) as (claims, job):
            before = claims.vitals()
            # A job commits on more than one resource: here, on one that is not its own.
            committing = await begun(job.commit(ResourceId("res-new"), [made("ann-1"), made("ann-2")]))
            await pass_time(29.0)
            assert w.sent("mark:commit") == [
                {"resourceId": "res-new", "annotations": [annotation("ann-1"), annotation("ann-2")], "jobId": "job-1"}
            ]
            (commit,) = w.requested("mark:commit")
            assert commit.correlation_id is not None, "a request, answered at its correlation id"
            assert not committing.done(), "the gateway taking the message says nothing of the record"

            await pass_time(1.0)
            assert await ended(committing) is None
            assert len(w.requested("mark:commit")) == 1
            assert w.said() == [], "a commit is no lifecycle message"
            assert claims.vitals() == before, "and no activity"

            # Nor is it the job's first message: that is still to be said.
            await job.start()
            await finish(job)
        assert w.sent("job:complete") == [
            {"resourceId": "res-1", "jobId": "job-1", "jobType": "mark", "attempt": 1, "result": {"found": 0, "persisted": 0}}
        ]

    run_still(scenario())


def test_a_batch_of_no_annotations_is_no_commit() -> None:
    async def scenario() -> None:
        w = World(channels=WORKER)
        async with holding(w) as (_, job):
            assert await ended(await begun(job.commit(RESOURCE, []))) is None
            assert w.requested("mark:commit") == []
            await finish(job)

    run_still(scenario())


def test_a_commit_the_record_refuses_raises_the_records_reason_at_once_and_is_not_sent_again() -> None:
    async def scenario() -> None:
        w = World(channels=WORKER)
        w.commit_refusals.append({"message": "the record could not append"})
        async with holding(w) as (_, job):
            with pytest.raises(BusRequestError) as refused:
                await soon(job.commit(RESOURCE, [made("ann-1")]))
            assert (refused.value.code, refused.value.message) == ("bus.rejected", "the record could not append")
            await pass_time(2 * COMMIT_WAIT)
            assert len(w.requested("mark:commit")) == 1, "the record has answered"
            await job.fail("the record could not append")

        assert w.sent("job:fail") == [
            {
                "resourceId": "res-1",
                "jobId": "job-1",
                "jobType": "mark",
                "attempt": 1,
                "error": "the record could not append",
                "willRetry": True,
            }
        ]

    run(scenario())


def test_a_commit_nobody_answers_is_sent_again_at_once_as_a_request_of_its_own() -> None:
    async def scenario() -> None:
        w = World(channels=WORKER, wire=[Deliver(), DropReply(), Deliver()])
        async with holding(w) as (_, job):
            committing = await begun(job.commit(ResourceId("res-new"), [made("ann-1"), made("ann-2")], used("a model")))
            await pass_time(COMMIT_WAIT - 1)
            assert len(w.requested("mark:commit")) == 1, "nothing is sent while the answer may still come"
            await pass_time(1)
            assert await ended(committing) is None

            first, second = w.requested("mark:commit")
            assert first.payload == {
                "resourceId": "res-new",
                "annotations": [annotation("ann-1"), annotation("ann-2")],
                "jobId": "job-1",
                **said_with("a model"),
            }
            assert second.payload == first.payload
            assert None not in (first.correlation_id, second.correlation_id)
            assert first.correlation_id != second.correlation_id
            await finish(job)

    run_still(scenario())


def test_a_commit_nobody_ever_answers_fails_as_its_second_sending_did() -> None:
    async def scenario() -> None:
        # Each sending's answer is lost: the schedule begins again at its end, so each is stated.
        w = World(channels=WORKER, wire=[Deliver(), DropReply(), DropReply()])
        async with holding(w) as (_, job):
            committing = await begun(job.commit(RESOURCE, [made("ann-1")]))
            await pass_time(2 * COMMIT_WAIT - 1)
            assert len(w.requested("mark:commit")) == 2
            assert not committing.done(), "the second is waited for as long as the first"
            await pass_time(1)
            assert await ended(committing) == "bus.timeout"
            await pass_time(COMMIT_WAIT)
            assert len(w.requested("mark:commit")) == 2
            assert w.transport.pending_replies == []
            await finish(job)

    run_still(scenario())


# An answer that cannot be read is no yes, and no refusal either.
@pytest.mark.parametrize(("unread", "outcome"), [(1, None), (2, "error")])
def test_a_commit_answered_with_what_cannot_be_read_is_sent_again_once(unread: int, outcome: RequestFailureCode | None) -> None:
    async def scenario() -> None:
        w = World(channels=WORKER)
        unreadable: JsonObject = {"stored": "every one of them"}
        w.transport.queue_reply("mark:commit", [unreadable] * unread)
        async with holding(w) as (_, job):
            committing = await begun(job.commit(RESOURCE, [made("ann-1")]))
            await pass_time(COMMIT_AGAIN - 1)
            assert len(w.requested("mark:commit")) == 1
            assert not committing.done()
            await pass_time(1)
            assert await ended(committing) == outcome
            await pass_time(2 * COMMIT_WAIT)
            assert len(w.requested("mark:commit")) == 2
            await finish(job)

    run_still(scenario())


FAILURES: Final[dict[str, Callable[[str], BusRequestError | TransportError]]] = {
    **{code: partial(BusRequestError, code) for code in BUS_REQUEST_ERROR_CODES},
    **{code: partial(TransportError, code) for code in TRANSPORT_ERROR_CODES},
}
"""What makes a failure of each code a request fails with, of its message."""
SENDINGS: Final = 2 * MARK_COMMIT_TIMEOUT_MS // MARK_COMMIT_AGAIN_MS
"""How many sendings a commit's time holds when each fails at once and the next follows after `MARK_COMMIT_AGAIN_MS`."""


def sendings_of(code: RequestFailureCode) -> int:
    """How many sendings a commit makes when each fails at once with `code`."""
    if code in ("bus.timeout", "error"):
        return 2
    return SENDINGS if FOLLOW.retryable(RetryFacts(code=code)) else 1


@pytest.mark.parametrize("stated", FAILURES)
def test_a_commit_is_sent_again_after_a_failure_the_follow_rule_names_once_after_error_and_after_no_other(stated: str) -> None:
    async def scenario() -> None:
        failing = FAILURES[stated]
        w = World(channels=WORKER, not_taken={"mark:commit": failing})
        async with holding(w) as (_, job):
            committing = await begun(job.commit(RESOURCE, [made("ann-1")]))
            await pass_time(2 * COMMIT_WAIT)
            code = failing("").code
            assert await ended(committing) == code
            assert len(w.requested("mark:commit")) == sendings_of(code)
            await finish(job)

    run_still(scenario())


def test_a_commit_is_over_when_its_next_sending_would_begin_as_its_time_ends() -> None:
    async def scenario() -> None:
        w = World(channels=WORKER)
        w.commit_refusals.extend([NOBODY_RECORDS] * (SENDINGS + 1))
        async with holding(w) as (_, job):
            committing = await begun(job.commit(RESOURCE, [made("ann-1")]))
            await pass_time(2 * COMMIT_WAIT - COMMIT_AGAIN - 1)
            assert len(w.requested("mark:commit")) == SENDINGS - 1
            assert not committing.done()
            await pass_time(1)
            assert await ended(committing) == "bus.peer-unavailable", "it does not wait out the time it has no use for"
            assert len(w.requested("mark:commit")) == SENDINGS
            await finish(job)

    run_still(scenario())


def test_a_wait_that_runs_past_its_commits_time_is_followed_by_no_sending() -> None:
    async def scenario() -> None:
        loop = asyncio.get_running_loop()
        assert isinstance(loop, StillLoop)
        w = World(channels=WORKER)
        w.commit_refusals.append(NOBODY_RECORDS)
        async with holding(w) as (_, job):
            committing = await begun(job.commit(RESOURCE, [made("ann-1")]))
            # In one step, as on a machine that slept through the wait.
            loop.move(2 * COMMIT_WAIT)
            assert await ended(committing) == "bus.peer-unavailable", "it fails as its last sending did"
            assert len(w.requested("mark:commit")) == 1
            await finish(job)

    run_still(scenario())


def test_a_sending_waits_no_longer_than_what_is_left_of_its_commits_time_and_is_the_last() -> None:
    async def scenario() -> None:
        w = World(channels=WORKER, wire=[Deliver(), Deliver(), DropReply()])
        w.commit_refusals.append(NOBODY_RECORDS)
        async with holding(w, timeout_ms=1_000, again_ms=1_500) as (_, job):
            committing = await begun(job.commit(RESOURCE, [made("ann-1")]))
            # Sent again at 1.5 of its 2 seconds, and given the half that is left.
            await pass_time(1.75, step=0.25)
            assert len(w.requested("mark:commit")) == 2
            assert not committing.done()
            await pass_time(0.25)
            assert await ended(committing) == "bus.timeout"
            await pass_time(2.0, step=0.25)
            assert len(w.requested("mark:commit")) == 2
            await finish(job)

    run_still(scenario())


def test_a_commit_sends_the_batch_it_was_called_with_whatever_its_caller_does_with_the_list_since() -> None:
    async def scenario() -> None:
        w = World(channels=WORKER, wire=[Deliver(), DropReply(), Deliver()])
        async with holding(w) as (_, job):
            batch = [made("ann-1"), made("ann-2")]
            commit = job.commit(RESOURCE, batch)
            batch.clear()
            committing = await begun(commit)
            batch.append(made("ann-3"))
            await pass_time(COMMIT_WAIT)
            assert await ended(committing) is None
            sent: JsonObject = {"resourceId": "res-1", "annotations": [annotation("ann-1"), annotation("ann-2")], "jobId": "job-1"}
            assert w.sent("mark:commit") == [sent, sent]
            await finish(job)

    run_still(scenario())


WAITS: Final[dict[str, FaultAction]] = {"for an answer": DropReply(), "between two sendings": Deliver()}
"""What a commit is waiting for, by what the wire does to the refusal its first sending is answered with: loses it, or delivers it."""


async def let_go(job: HeldJob) -> None:
    """Leave `job`'s block with the job unsettled."""
    async with job:
        pass


ENDINGS: Final[dict[str, tuple[str, Callable[[Claims, HeldJob], Awaitable[None]]]]] = {
    "completed": ("job:complete", lambda _, job: finish(job)),
    "failed": ("job:fail", lambda _, job: job.fail("the model timed out")),
    "cancelled": ("job:cancel", lambda _, job: job.cancel()),
    "let go of": ("job:fail", lambda _, job: let_go(job)),
    "stopped with its worker": ("job:fail", lambda claims, _: claims.aclose()),
}
"""Each way a job ends here: the outcome its worker says, and what is done."""


# WORKER-CONTRACT L10.
@pytest.mark.parametrize("waiting", WAITS)
@pytest.mark.parametrize("ending", ENDINGS)
def test_a_job_that_ends_waits_for_none_of_its_commits_and_each_fails_at_once_as_closed(ending: str, waiting: str) -> None:
    outcome, end = ENDINGS[ending]
    wire = WAITS[waiting]

    async def scenario() -> None:
        # The claim, and the first sending of each of two commits.
        w = World(channels=WORKER, wire=[Deliver(), wire, wire])
        w.commit_refusals.extend([NOBODY_RECORDS, NOBODY_RECORDS])
        async with holding(w) as (claims, job):
            commits = [await begun(job.commit(RESOURCE, [made(annotation_id)])) for annotation_id in ("ann-1", "ann-2")]
            await pass_time(COMMIT_AGAIN / 2)
            assert len(w.requested("mark:commit")) == 2
            assert len(w.transport.pending_replies) == (2 if waiting == "for an answer" else 0)
            assert not any(committing.done() for committing in commits)

            ending_it = asyncio.ensure_future(end(claims, job))
            # The clock stands still, so what waited for a commit would not come about.
            await until(ending_it.done)
            assert [channel for channel, _ in w.said()] == [outcome]
            assert [await ended(committing) for committing in commits] == ["bus.closed", "bus.closed"]
            await pass_time(2 * COMMIT_WAIT)
            assert len(w.requested("mark:commit")) == 2, "nothing more of them is sent"
            assert w.transport.pending_replies == []

    run_still(scenario())


def test_no_sending_follows_the_outcome_of_a_job_settled_as_its_commit_falls_due_to_be_sent_again() -> None:
    async def scenario() -> None:
        loop = asyncio.get_running_loop()
        assert isinstance(loop, StillLoop)
        outcomes: set[RequestFailureCode | None] = set()
        # The settle comes at each turn the loop takes from the sending's falling due to its answer.
        for turn in range(10):
            w = World(channels=WORKER)
            w.commit_refusals.append(NOBODY_RECORDS)
            async with holding(w) as (_, job):
                committing = await begun(job.commit(RESOURCE, [made("ann-1")]))
                loop.move(COMMIT_AGAIN)
                await turns(turn)
                await job.fail("the model timed out")
                outcomes.add(await ended(committing))
                await pass_time(2 * COMMIT_WAIT)
                sent = [frame.channel for frame in w.transport.emitted if frame.channel != "job:claim"]
                assert sent[-1] == "job:fail", f"settled {turn} turns after"
        assert outcomes == {None, "bus.closed"}, "it was settled both before the answer and after it"

    run_still(scenario())


def test_a_cancellation_asked_of_the_job_ends_no_commit() -> None:
    async def scenario() -> None:
        w = World(channels=WORKER, wire=[Deliver(), DropReply(), Deliver()])
        async with holding(w) as (_, job):
            committing = await begun(job.commit(RESOURCE, [made("ann-1")]))
            w.relay("job:cancel-requested", {"jobId": "job-1"})
            await turns()
            assert now(job.cancelled) is True
            await pass_time(COMMIT_WAIT)
            assert await ended(committing) is None
            assert len(w.requested("mark:commit")) == 2
            await job.cancel()

    run_still(scenario())


@pytest.mark.parametrize("waiting", WAITS)
def test_a_commit_its_caller_abandons_is_not_sent_again_and_its_job_is_still_held(waiting: str) -> None:
    async def scenario() -> None:
        w = World(channels=WORKER, wire=[Deliver(), WAITS[waiting]])
        w.commit_refusals.append(NOBODY_RECORDS)
        async with holding(w) as (_, job):
            committing = await begun(job.commit(RESOURCE, [made("ann-1")]))
            await pass_time(COMMIT_AGAIN / 2)
            committing.cancel()
            await turns()
            assert committing.cancelled(), "its caller's own cancellation, and no failure of the commit"
            await pass_time(2 * COMMIT_WAIT)
            assert len(w.requested("mark:commit")) == 1
            assert w.transport.pending_replies == []
            assert w.said() == []
            assert not job.settled
            await job.cancel()

    run_still(scenario())


@pytest.mark.parametrize("settled_first", [True, False])
def test_a_commit_abandoned_as_its_job_is_settled_is_its_callers_cancellation_whichever_came_first(settled_first: bool) -> None:
    async def scenario() -> None:
        w = World(channels=WORKER)
        w.commit_refusals.append(NOBODY_RECORDS)
        async with holding(w) as (_, job):
            committing = await begun(job.commit(RESOURCE, [made("ann-1")]))
            if settled_first:
                settling = asyncio.create_task(job.fail("the model timed out"))
                await turns(1)
                assert job.settled
                committing.cancel()
                await settling
            else:
                committing.cancel()
                await job.fail("the model timed out")
            await turns()
            assert committing.cancelled()

    run_still(scenario())


def test_a_settled_job_commits_nothing() -> None:
    async def scenario() -> None:
        w = World(channels=WORKER)
        async with holding(w) as (_, job):
            await finish(job)
            batches: list[list[Annotation]] = [[made("ann-1")], []]
            for batch in batches:
                with pytest.raises(RuntimeError, match="already settled: it cannot say mark:commit"):
                    await job.commit(RESOURCE, batch)
            assert w.requested("mark:commit") == []

    run_still(scenario())


def test_a_yield_job_commits_as_a_mark_job_does() -> None:
    async def scenario() -> None:
        w = World(channels=WORKER)
        w.offered.append(running("job-1", "yield", params=generation(gathered({"kind": "resource", "resource": described("res-1")}))))
        async with w.client.job.claim(ClaimOptions(accepts=EVERYTHING)) as claims:
            job = await held(claims)
            assert isinstance(job, HeldYieldJob)
            assert job.annotation_id is None, "focused on a resource, it is anchored to none"
            await soon(job.commit(RESOURCE, [made("ann-1")]))
            await job.complete(
                YieldJobDone(resource_id=job.resource_id, resource_name="Ouranos", truncated=False, citations=2, citations_dropped=1)
            )

        assert w.sent("mark:commit") == [{"resourceId": "res-1", "annotations": [annotation("ann-1")], "jobId": "job-1"}]
        assert [channel for channel, _ in w.said()] == ["job:complete"]
        await w.over()

    run(scenario())


def test_a_held_job_says_whether_its_claim_accepts_it() -> None:
    async def scenario() -> None:
        for accepts, accepted in ((EVERYTHING, True), (TAGGING, False)):
            w = World(channels=WORKER)
            w.offered.append(running("job-1", params=highlighting()))
            async with w.client.job.claim(ClaimOptions(accepts=accepts)) as claims:
                job = await held(claims)
                assert job.accepted is accepted
                await finish(job)
            await w.over()

    run(scenario())


def test_vitals_say_what_the_worker_holds_and_has_done_and_a_silent_held_job_is_stalled() -> None:
    async def scenario() -> None:
        w = World(channels=WORKER)
        w.offered.append(running("job-1", params=highlighting()))
        async with w.client.job.claim(ClaimOptions(accepts=EVERYTHING, held_job_stall_ms=400, held_job_stall_check_ms=100)) as claims:
            empty = claims.vitals()
            assert (empty.last_claim_at, empty.active_job, empty.jobs_completed) == (None, None, 0)
            stalls = Heard(claims.stalled())

            job = await held(claims)
            holding = claims.vitals()
            assert holding.active_job is not None
            assert (holding.active_job.job_id, holding.active_job.since) == ("job-1", holding.last_claim_at)
            w.relay("job:queued", queued("highlighting"))
            await turns()
            assert claims.vitals().last_queued_event_at is not None

            # It reports for a second, well past the threshold, and is never stalled.
            for step in range(10):
                await pass_time(0.1, step=0.1)
                await job.progress(JobProgress(percentage=step))
            assert await stalls.so_far() == [], "however long it runs"

            await pass_time(0.6, step=0.1)
            (stall,) = await stalls.so_far()
            assert (stall.job_id, stall.threshold_ms) == ("job-1", 400)
            assert stall.silent_for_ms > 400
            await pass_time(0.6, step=0.1)
            assert len(await stalls.so_far()) == 1, "reported once"

            await finish(job)
            done = claims.vitals()
            assert (done.active_job, done.jobs_completed) == (None, 1)
            assert done.last_finished_at is not None
        assert len(await stalls.ended()) == 1, "the stalls end when the claims are closed"
        await w.over()

    run(scenario())


def test_the_first_reader_of_stalls_is_given_the_latest_found_before_it_came_in_order_a_later_one_what_comes_after() -> None:
    beyond = 3
    found = ERRORS_KEPT_FOR_FIRST_READER_COUNT + beyond

    async def scenario() -> None:
        w = World(channels=WORKER)
        w.offered.extend(running(f"job-{serial}", params=highlighting()) for serial in range(found + 1))

        async def stalled_and_finished(claims: Claims) -> None:
            job = await held(claims)
            await pass_time(0.6, step=0.1)
            await finish(job)

        async with w.client.job.claim(ClaimOptions(accepts=EVERYTHING, held_job_stall_ms=400, held_job_stall_check_ms=100)) as claims:
            for _ in range(found):
                await stalled_and_finished(claims)
            first = Heard(claims.stalled())
            assert [stall.job_id for stall in await first.so_far()] == [f"job-{serial}" for serial in range(beyond, found)]

            later = Heard(claims.stalled())
            await stalled_and_finished(claims)
            assert (await first.so_far())[-1].job_id == f"job-{found}"
            assert [stall.job_id for stall in await later.so_far()] == [f"job-{found}"]
        assert len(await first.ended()) == ERRORS_KEPT_FOR_FIRST_READER_COUNT + 1
        assert len(await later.ended()) == 1
        await w.over()

    run(scenario())


def test_stalls_nobody_read_are_dropped_as_the_claims_close_so_a_reader_who_comes_after_hears_nothing() -> None:
    async def scenario() -> None:
        w = World(channels=WORKER)
        w.offered.append(running("job-1", params=highlighting()))
        async with w.client.job.claim(ClaimOptions(accepts=EVERYTHING, held_job_stall_ms=400, held_job_stall_check_ms=100)) as claims:
            job = await held(claims)
            await pass_time(0.6, step=0.1)
            await finish(job)
        assert [stall async for stall in claims.stalled()] == []
        await w.over()

    run(scenario())


def test_vitals_stamp_an_announcement_its_transport_refused_which_was_received_all_the_same() -> None:
    async def scenario() -> None:
        w = World(channels=WORKER)
        w.offered.append(running("job-1", params=highlighting()))
        async with w.client.job.claim(ClaimOptions(accepts=EVERYTHING)) as claims:
            job = await held(claims)
            assert claims.vitals().last_queued_event_at is None
            w.relay_refused("job:queued")
            await turns()
            assert claims.vitals().last_queued_event_at is not None
            await finish(job)
        await w.over()

    run(scenario())


# ── Each job has a trace of its own (WORKER-CONTRACT T1) ────────


def test_a_claim_is_made_in_no_trace_whatever_span_the_job_before_it_was_settled_in() -> None:
    async def scenario() -> None:
        w = World(channels=WORKER)
        w.offered.extend(running(job_id, params=highlighting()) for job_id in ("job-1", "job-2", "job-3"))
        async with w.client.job.claim(ClaimOptions(accepts=EVERYTHING)) as claims:
            first = await held(claims)
            # A worker's code settles each job inside the span it opened for it.
            with in_span(7):
                await finish(first)
            second = await held(claims)
            with in_span(8):
                await second.fail("kaboom")
            third = await held(claims)
            with in_span(9):
                await third.cancel()
            await turns()
            assert w.claimed_in == [None, None, None, None]
        await w.over()

    run(scenario())


def test_the_first_claim_and_one_an_announcement_wakes_are_made_in_no_trace_whatever_span_the_claims_are_first_read_in() -> None:
    async def scenario() -> None:
        w = World(channels=WORKER)
        async with w.client.job.claim(ClaimOptions(accepts=TAGGING)) as claims:
            with in_span(9):
                reading = asyncio.ensure_future(held(claims))
                await turns()
            assert w.claimed_in == [None], "the first claim, answered with nothing pending"

            w.offered.append(running("job-1", params=tagging()))
            w.relay("job:queued", queued("tagging"))
            await finish(await reading)
            await turns()
            assert w.claimed_in == [None, None, None], "the claim the announcement woke, and the one the settle made"
        await w.over()

    run(scenario())


def test_a_job_whose_reply_arrived_in_no_trace_is_sent_in_one_of_its_own_each_failure_the_sdk_makes_for_it() -> None:
    async def scenario() -> None:
        w = World(channels=WORKER)
        w.offered.extend(
            [running("job-1", params={"motivation": "highlighting", "density": "many"}), running("job-2", params=highlighting())]
        )
        # A worker that stops from inside a span of its own.
        with in_span(9):
            async with w.client.job.claim(ClaimOptions(accepts=EVERYTHING)) as claims:
                job = await held(claims)
                assert job.job_id == "job-2"
        failures = {text(frame.payload["jobId"], "jobId"): frame.trace for frame in w.transport.emitted if frame.channel == "job:fail"}
        assert sorted(failures) == ["job-1", "job-2"]
        traces = {job_id: None if trace is None else trace_of(trace) for job_id, trace in failures.items()}
        # R3's failure, in the trace begun for job-1; the stop's, in job-2's own, not the span the worker stopped in.
        assert None not in traces.values(), "a job's message was sent in no trace"
        assert traces["job-1"] != traces["job-2"]
        assert traces["job-2"] == trace_of(job.trace)
        assert "9" * 32 not in traces.values()
        assert w.claimed_in == [None, None], "and no claim is in either"
        await w.over()

    run(scenario())


def test_a_held_job_states_the_trace_its_reply_arrived_in_and_one_of_its_own_when_it_arrived_in_none() -> None:
    async def scenario() -> None:
        # The first claim's own answer is lost on the wire, and the test answers it by hand.
        w = World(channels=WORKER, wire=[DropReply(), Deliver(), Deliver(), Deliver()])
        arrived_in = TraceCarrier(traceparent="00-0af7651916cd43dd8448eb211c80319c-b7ad6b7169203331-01", tracestate="vendor=value")
        async with w.client.job.claim(ClaimOptions(accepts=EVERYTHING)) as claims:
            reading = asyncio.ensure_future(held(claims))
            await turns()
            (claim,) = w.requested("job:claim")
            w.transport.deliver(
                Frame(
                    channel="job:claimed",
                    payload={"response": running("job-1", params=highlighting())},
                    correlation_id=claim.correlation_id,
                    trace=arrived_in,
                )
            )
            first = await reading
            # In its reply's trace: the arrival's own span when the process's tracer records it, and what it brought otherwise.
            assert trace_of(first.trace) == trace_of(arrived_in)

            w.offered.append(running("job-2", params=highlighting()))
            with in_span(7):
                await finish(first)
            second = await held(claims)
            w.offered.append(running("job-3", params=highlighting()))
            await finish(second)
            third = await held(claims)
            # Its reply arrived in no trace: it is in one begun for it alone, not that of the job settled before it.
            begun = [trace_of(job.trace) for job in (second, third)]
            assert trace_of(arrived_in) not in begun
            assert "7" * 32 not in begun, "nor in the span the job before it was settled in"
            assert len(set(begun)) == 2, "each job whose reply arrived in no trace has one of its own"
            await finish(third)
        await w.over()

    run(scenario())


def trace_of(trace: TraceCarrier) -> str:
    """The id of the trace `trace` names."""
    return trace.traceparent.split("-")[1]


def sent_by_the_jobs(w: World) -> list[tuple[str, str | None]]:
    """Everything sent but the claims, in order: its channel, and the traceparent it was sent under, or nothing for none."""
    return [
        (frame.channel, None if frame.trace is None else frame.trace.traceparent)
        for frame in w.transport.emitted
        if frame.channel != "job:claim"
    ]


def test_a_held_job_sends_in_its_own_trace_from_code_running_in_a_span_of_another() -> None:
    async def scenario() -> None:
        # job-1's claim, its first commit, and three sendings of its second, one unanswered; then the claim each settle makes.
        w = World(channels=WORKER, wire=[Deliver(), Deliver(), Deliver(), DropReply(), Deliver(), Deliver(), Deliver(), Deliver()])
        w.offered.extend(running(job_id, params=highlighting()) for job_id in ("job-1", "job-2", "job-3"))
        async with w.client.job.claim(ClaimOptions(accepts=EVERYTHING)) as claims:
            first = await held(claims)
            # A worker's code serving something else, in a span of that other trace.
            with in_span(9):
                await first.start()
                await first.progress(JobProgress(percentage=40))
                await first.checkpoint(JobCheckpoint(completed_units=["Person"]))
                assert await ended(await begun(first.commit(RESOURCE, [made("ann-1")]))) is None
                # Refused as nobody is connected, then unanswered, then established.
                w.commit_refusals.append(NOBODY_RECORDS)
                committing = await begun(first.commit(RESOURCE, [made("ann-2")]))
                await pass_time(COMMIT_AGAIN + COMMIT_WAIT)
                assert await ended(committing) is None
                await finish(first)
            second = await held(claims)
            with in_span(9):
                await second.fail("kaboom")
            third = await held(claims)
            with in_span(9):
                await third.cancel()

        sent_in = [(channel, None if traceparent is None else traceparent.split("-")[1]) for channel, traceparent in sent_by_the_jobs(w)]
        first_trace, second_trace, third_trace = (trace_of(job.trace) for job in (first, second, third))
        assert sent_in == [
            ("job:start", first_trace),
            ("job:report-progress", first_trace),
            ("job:checkpoint", first_trace),
            ("mark:commit", first_trace),
            ("mark:commit", first_trace),
            ("mark:commit", first_trace),
            ("mark:commit", first_trace),
            ("job:complete", first_trace),
            ("job:fail", second_trace),
            ("job:cancel", third_trace),
        ]
        await w.over()

    run_still(scenario())


def test_a_held_job_sends_in_the_span_current_where_it_sends_when_that_span_is_of_its_own_trace() -> None:
    async def scenario() -> None:
        # The claim, two sendings of a commit, the first unanswered, and the claim the settle makes.
        w = World(channels=WORKER, wire=[Deliver(), DropReply(), Deliver(), Deliver()])
        w.offered.append(running("job-1", params=highlighting()))
        async with w.client.job.claim(ClaimOptions(accepts=EVERYTHING)) as claims:
            job = await held(claims)
            # A span the worker's code opened for the job, in the job's trace: it is kept, so the worker's spans for the job nest.
            worked_in = f"00-{trace_of(job.trace)}-{'5' * 16}-01"
            assert worked_in != job.trace.traceparent
            with in_span_of(trace_of(job.trace), "5" * 16):
                await job.start()
                committing = await begun(job.commit(RESOURCE, [made("ann-1")]))
                await pass_time(COMMIT_WAIT)
                assert await ended(committing) is None
                await finish(job)

        assert sent_by_the_jobs(w) == [
            ("job:start", worked_in),
            ("mark:commit", worked_in),
            ("mark:commit", worked_in),
            ("job:complete", worked_in),
        ]
        await w.over()

    run_still(scenario())


def started() -> str | None:
    """The trace a span started where this is called is in: its id, or nothing for one in none."""
    span = otel_trace.get_tracer("a worker").start_span("the work")
    within = span.get_span_context()
    span.end()
    return f"{within.trace_id:032x}" if within.is_valid else None


def test_a_job_held_with_async_with_runs_its_block_in_the_trace_its_reply_arrived_in_and_what_follows_the_block_does_not() -> None:
    async def scenario() -> None:
        # The first claim's own answer is lost on the wire, and the test answers it by hand.
        w = World(channels=WORKER, wire=[DropReply(), Deliver(), Deliver()])
        arrived_in = TraceCarrier(traceparent="00-0af7651916cd43dd8448eb211c80319c-b7ad6b7169203331-01")
        async with w.client.job.claim(ClaimOptions(accepts=EVERYTHING)) as claims:
            reading = asyncio.ensure_future(held(claims))
            await turns()
            (claim,) = w.requested("job:claim")
            w.transport.deliver(
                Frame(
                    channel="job:claimed",
                    payload={"response": running("job-1", params=highlighting())},
                    correlation_id=claim.correlation_id,
                    trace=arrived_in,
                )
            )
            first = await reading
            w.offered.append(running("job-2", params=highlighting()))

            assert started() != "0af7651916cd43dd8448eb211c80319c", "being handed a job enters nothing"
            async with first as job:
                # A span the worker's code starts for the job, with no code of its own to continue the trace.
                assert started() == "0af7651916cd43dd8448eb211c80319c"
                await job.start()
                assert started() == "0af7651916cd43dd8448eb211c80319c", "across what the job sends"
                await finish(job)
                assert started() == "0af7651916cd43dd8448eb211c80319c", "to the end of its block"
            assert started() != "0af7651916cd43dd8448eb211c80319c", "a span started after the block is not in the job's trace"

            # A job whose reply arrived in no trace enters the one begun for it, whatever its reader was in.
            second = await held(claims)
            with in_span(5):
                async with second as job:
                    assert started() == trace_of(second.trace)
                    await finish(job)
                assert started() == "5" * 32
            await turns()
            assert w.claimed_in == [None, None, None], "and a claim made from inside a block is in no trace"
        await w.over()

    run(scenario())


def test_a_held_jobs_trace_is_a_value_that_work_done_outside_its_block_continues() -> None:
    async def scenario() -> None:
        w = World(channels=WORKER, wire=[DropReply(), Deliver()])
        arrived_in = TraceCarrier(traceparent="00-0af7651916cd43dd8448eb211c80319c-b7ad6b7169203331-01")
        async with w.client.job.claim(ClaimOptions(accepts=EVERYTHING)) as claims:
            reading = asyncio.ensure_future(held(claims))
            await turns()
            (claim,) = w.requested("job:claim")
            w.transport.deliver(
                Frame(
                    channel="job:claimed",
                    payload={"response": running("job-1", params=highlighting())},
                    correlation_id=claim.correlation_id,
                    trace=arrived_in,
                )
            )
            job = await reading

            async def elsewhere() -> str | None:
                # Another task, which no block of the job's reaches: the trace is entered by name.
                with telemetry.continuing(job.trace):
                    return started()

            assert await asyncio.ensure_future(elsewhere()) == "0af7651916cd43dd8448eb211c80319c"
            assert started() != "0af7651916cd43dd8448eb211c80319c", "and nothing was entered here"
            await finish(job)
        await w.over()

    run(scenario())


def test_a_block_left_with_its_job_unsettled_fails_the_job_and_leaves_the_jobs_trace() -> None:
    async def scenario() -> None:
        w = World(channels=WORKER, wire=[DropReply(), Deliver()])
        arrived_in = TraceCarrier(traceparent="00-0af7651916cd43dd8448eb211c80319c-b7ad6b7169203331-01")
        async with w.client.job.claim(ClaimOptions(accepts=EVERYTHING)) as claims:
            reading = asyncio.ensure_future(held(claims))
            await turns()
            (claim,) = w.requested("job:claim")
            w.transport.deliver(
                Frame(
                    channel="job:claimed",
                    payload={"response": running("job-1", params=highlighting())},
                    correlation_id=claim.correlation_id,
                    trace=arrived_in,
                )
            )
            job = await reading

            async def breaking() -> None:
                async with job:
                    assert started() == "0af7651916cd43dd8448eb211c80319c"
                    raise RuntimeError("the work broke")

            with pytest.raises(RuntimeError, match="the work broke"):
                await breaking()
            assert started() != "0af7651916cd43dd8448eb211c80319c"
            assert [channel for channel, _ in w.said()] == ["job:fail"]
        await w.over()

    run(scenario())
