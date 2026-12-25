"""`job.claim`: a worker's claims and the jobs it comes to hold.

The rules are protocol/contract/WORKER-CONTRACT.md's, and the worker conformance
suite (protocol/conformance/worker) holds them on the wire. These are the same
rules over a transport the test answers by hand: the stand-in dispatcher
below answers each `job:claim` with what a test offered, refused, or with
nothing pending, and the stand-in record answers each commit and each
question asked about one. Two tables are run here too: whether a job matches
a filter, and whether a failed job is retried.
"""

import asyncio
from collections import deque
from collections.abc import AsyncGenerator, Collection, Generator, Mapping, Sequence
from contextlib import asynccontextmanager, contextmanager
from typing import Final, get_args

import pytest
from aio import Heard, hurried, pass_time, run, soon, turns
from checkout import PROTOCOL
from json_values import JsonObject, objects, text
from opentelemetry import context as otel_context
from opentelemetry import trace as otel_trace
from opentelemetry.trace import NonRecordingSpan, SpanContext, TraceFlags
from pydantic import JsonValue, TypeAdapter
from test_corpus_payloads import BOUND, resolved

from xynolog import protocol_data, telemetry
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
from xynolog.errors import BusRequestError, TransportError
from xynolog.events import Events
from xynolog.identifiers import ResourceId
from xynolog.job_filter import job_matches_filter
from xynolog.model import written
from xynolog.testing import (
    Delay,
    Deliver,
    DropReply,
    FaultAction,
    FaultyTransport,
    InMemoryContent,
    RejectEmit,
    RequestLogEntry,
    StubGateway,
)
from xynolog.timing import ERRORS_KEPT_FOR_FIRST_READER_COUNT, MARK_COMMIT_TIMEOUT_MS, ClientTiming
from xynolog.transport import ConnectionState, Frame, FrameSink, PendingReply, ResourceHold, Transport
from xynolog.types import (
    Annotation,
    ClaimOptions,
    ClaimRefusal,
    CommandErrorCode,
    DurabilityEvidence,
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
        {"jobType": "yield"},
    ]
)
TAGGING: Final = _FILTERS.validate_python([{"jobType": "mark", "params": {"motivation": "tagging"}}])

RESOURCE: Final = ResourceId("res-1")
WORKER_SUITE: Final = protocol_data.worker_suite(PROTOCOL)


def steps(case: str) -> list[JsonObject]:
    """The steps of the `worker` suite's case `case`."""
    stated = WORKER_SUITE[case]
    assert isinstance(stated, dict), f"{case} is no object"
    return objects(stated["steps"], f"{case}'s steps")


REQUESTS: Final = ("job:claim", "mark:commit", "browse:annotation-requested")
"""What a worker asks and waits to be answered: its claims, its commits, and the question an unacknowledged commit asks."""
WORKER: Final = (*JOB_CLAIM_CHANNELS, *JOB_COMMIT_CHANNELS)
"""What a worker's stream names: what its claims read, and what its commits await."""
NOT_THERE: Final[JsonObject] = {"message": "Annotation not found", "code": "not-found"}
"""What the record answers when it is asked of an annotation it does not hold."""
WIRE_CODES: Final[tuple[CommandErrorCode, ...]] = get_args(get_args(CommandErrorCode.__value__)[0])
"""Every code the wire lists for a failure."""
UNCONNECTED: Final[CommandErrorCode] = "peer-unavailable"
"""The code of the one failure the gateway answers a question with itself: no service is connected to answer it."""
REFUSALS: Final[dict[str, JsonObject]] = {
    **{code: {"message": "refused", "code": code} for code in WIRE_CODES if code != UNCONNECTED},
    "a code from a later peer": {"message": "a code from a later peer", "code": "not-a-code-yet"},
    "no code": {"message": "the view is unreadable"},
}
"""The failures a service answers a question with, by the code each states."""
QUICK: Final = 200
"""A commit's wait, in milliseconds, for a scenario that passes the loop's clock a step at a time."""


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
    """A yield job's params: what it makes, and from `context`."""
    return {"title": "A summary", "storageUri": "file://summary.md", "context": context}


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
    """`transport`, but for what is said on `refused`: each is sent, and the gateway does not take it, so its emit raises."""

    def __init__(self, transport: FaultyTransport, refused: Collection[str]) -> None:
        self._transport: Final = transport
        self._refused: Final = frozenset(refused)

    @property
    def base_url(self) -> str:
        return self._transport.base_url

    async def emit(
        self, channel: str, payload: Mapping[str, JsonValue], *, scope: ResourceId | None = None, correlation_id: str | None = None
    ) -> int | None:
        sent = await self._transport.emit(channel, payload, scope=scope, correlation_id=correlation_id)
        if channel in self._refused:
            raise TransportError("error", f"the gateway did not take {channel}")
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

    The record acknowledges every commit, and answers every question about an
    annotation with that annotation, unless a test has it do otherwise. Its
    stream names `channels`: a worker's, `WORKER`, or what a test names. What
    the `wire` does to each request in turn is the transport's schedule: a
    reply it drops is an answer nobody receives. What is said on a channel of
    `not_taken` is sent, and the gateway does not take it.
    """

    def __init__(self, *, channels: tuple[str, ...], wire: Sequence[FaultAction] = (), not_taken: Collection[str] = ()) -> None:
        self.offered: Final[deque[JsonObject]] = deque()
        self.refusals: Final[deque[JsonObject]] = deque()
        self.refusing_commits = False
        """Whether the record refuses each commit, where it would acknowledge it."""
        self.asked_of: Final[dict[str, JsonObject]] = {}
        """The failure the record answers a question about an annotation with, by the annotation's id."""
        self.claimed_in: Final[list[str | None]] = []
        """The trace each claim was made in, in order: its id, or nothing for a claim made in none."""
        self.transport: Final = FaultyTransport(wire, make_response=self._answer, channels=channels)
        self.transport.refuse_when(self._refusal)
        over: Transport = NotTaking(self.transport, not_taken) if not_taken else self.transport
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
                return {"message": "the record could not append"} if self.refusing_commits else None
            case "browse:annotation-requested":
                return self.asked_of.get(text(payload["annotationId"], "annotationId"))
            case _:
                return None

    def _answer(self, operation: str, payload: Mapping[str, JsonValue]) -> JsonValue:
        match operation:
            case "job:claim":
                return self.offered.popleft()
            case "mark:commit":
                ids = [committed["id"] for committed in objects(payload["annotations"], "annotations")]
                return {"persisted": len(ids), "annotationIds": ids}
            case "browse:annotation-requested":
                return {"annotation": annotation(text(payload["annotationId"], "annotationId")), "resource": None, "resolvedResource": None}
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


def wire_for(*observed: DurabilityEvidence) -> list[FaultAction]:
    """What the wire does to each request of a worker that claims one job and commits once for each of `observed`, in order.

    A schedule counts every request: the claim, each commit, and the question
    that follows a commit whose acknowledgement is lost. A lost
    acknowledgement is a reply the wire drops, and so is an answer to the
    question that never comes.
    """
    wire: list[FaultAction] = [Deliver()]
    for how in observed:
        match how:
            case "acknowledged":
                wire.append(Deliver())
            case "probe-confirmed" | "probe-refused":
                wire.extend((DropReply(), Deliver()))
            case "probe-unreachable":
                wire.extend((DropReply(), DropReply()))
    # The claim the settle makes.
    wire.append(Deliver())
    return wire


async def commit_observing(w: World, job: HeldJob, how: DurabilityEvidence, annotation_id: str = "ann-1") -> BusRequestError | None:
    """Commit one annotation, the record played so that the commit observes `how` on a wire that is `wire_for` it.

    Nothing when the commit is established, and what it raised when it is not.
    """
    if how == "probe-refused":
        w.asked_of[annotation_id] = NOT_THERE
    try:
        await hurried(job.commit(RESOURCE, [made(annotation_id)]))
    except BusRequestError as failed:
        return failed
    return None


@asynccontextmanager
async def having_committed(*observed: DurabilityEvidence) -> AsyncGenerator[tuple[World, HeldJob]]:
    """A worker that holds `job-1` and has committed once for each of `observed`, in order. Leaving the block stops it."""
    w = World(channels=WORKER, wire=wire_for(*observed))
    w.offered.append(running("job-1", params=highlighting()))
    async with w.client.job.claim(ClaimOptions(accepts=EVERYTHING, mark_commit_timeout_ms=QUICK)) as claims:
        job = await held(claims)
        for at, how in enumerate(observed):
            failed = await commit_observing(w, job, how, f"ann-{at}")
            if how in ("acknowledged", "probe-confirmed"):
                assert failed is None, f"{how} establishes the commit"
            else:
                assert failed is not None, f"{how} does not"
                assert failed.code == "bus.timeout"
        assert len(w.sent("mark:commit")) == len(observed)
        yield w, job
    await w.over()


# ── The two tables ──────────────────────────────────────────────


def test_whether_a_job_matches_a_filter_is_the_tables_answer() -> None:
    cases = protocol_data.jobs_filter_cases(PROTOCOL).cases
    for case in cases:
        assert isinstance(case.filter, dict), f"{case.why}: its filter is no object"
        assert job_matches_filter(case.filter, written(case.job)) is case.matches, case.why
    assert {case.matches for case in cases} == {True, False}, "the table asks both ways"


def test_whether_a_failed_job_is_retried_is_the_tables_answer() -> None:
    cases = protocol_data.jobs_retry_cases(PROTOCOL).cases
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
            assert await commit_observing(w, job, "acknowledged") is None
            await job.complete(MarkJobDone(found=9, persisted=7))
            with pytest.raises(RuntimeError, match="already settled"):
                await job.fail("too late")

        identity: JsonObject = {"resourceId": "res-1", "jobId": "job-1", "jobType": "mark", "attempt": 2}
        assert w.said() == [
            ("job:start", identity),
            ("job:report-progress", {**identity, "percentage": 40, "progress": {"percentage": 40}}),
            ("job:checkpoint", {"jobId": "job-1", "completedUnits": ["Person"], "unitCursors": {"Place": cursor}}),
            ("job:complete", {**identity, "result": {"found": 9, "persisted": 7}, "durability": "acknowledged"}),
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
                failed("job-1", "yield", 1, "the params of a `yield` job are not `GenerationJobParams`'s: it has no `title`"),
                failed("job-2", "mark", 2, "the params of a `mark` job are not `MarkJobParams`'s: its `density` is malformed"),
                failed(
                    "job-3",
                    "yield",
                    1,
                    "the params of a `yield` job are not `GenerationJobParams`'s: its `context.semanticContext` is malformed",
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
        w = World(channels=WORKER, not_taken=("job:fail",))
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
        w = World(channels=WORKER, not_taken=("job:fail",))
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
        assert said[0] == ("job:start", identity)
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


def test_an_anchored_job_names_its_annotation_on_its_start_its_progress_and_its_failure_as_the_conformance_case_says() -> None:
    # protocol/conformance/worker/cases/anchored-job.json, its job and what it is to send, as the case states them.
    names: dict[str, JsonValue] = dict(BOUND)
    sends: dict[str, JsonValue] = {}
    for step in steps("anchored-job"):
        if isinstance(bindings := step.get("let"), dict):
            names.update({name: resolved(bound, names) for name, bound in bindings.items()})
        if isinstance(body := step.get("body"), dict) and body.get("channel") in ("job:start", "job:report-progress", "job:fail"):
            sends[text(body["channel"], "channel")] = resolved(body["payload"], names)
    (job,) = objects([names["job"]], "job")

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


@pytest.mark.parametrize(("case", "verb"), [("lifecycle", HeldMarkJob), ("anchored-job", HeldYieldJob)])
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
            ]
        )
        async with w.client.job.claim(ClaimOptions(accepts=EVERYTHING)) as claims:
            await (await held(claims)).fail("the model timed out", JobFailure(completed_units=["Person"]))
            await (await held(claims)).fail("the model timed out")
            await (await held(claims)).cancel(JobReached(completed_units=["Person"]))

        base: JsonObject = {"resourceId": "res-1", "jobType": "mark"}
        assert w.sent("job:fail") == [
            # A class the worker does not know is not stated.
            {**base, "jobId": "job-1", "attempt": 1, "error": "the model timed out", "completedUnits": ["Person"], "willRetry": True},
            {**base, "jobId": "job-2", "attempt": 2, "error": "the model timed out", "willRetry": False},
        ]
        assert w.sent("job:cancel") == [{**base, "jobId": "job-3", "completedUnits": ["Person"]}]
        await w.over()

        # A failure no second attempt can change, of a job one of whose commits was not established.
        async with having_committed("probe-refused") as (known, job):
            await job.fail("the resource has no text", JobFailure(failure_class="deterministic"))
        assert known.sent("job:fail") == [
            {
                **base,
                "jobId": "job-1",
                "attempt": 1,
                "error": "the resource has no text",
                "failureClass": "deterministic",
                "willRetry": False,
                "durability": "probe-refused",
            }
        ]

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
        w = World(channels=WORKER, wire=[*wire_for("probe-confirmed"), *wire_for("acknowledged")])
        untitled = generation(gathered({"kind": "resource", "resource": described("res-1")}))
        del untitled["title"]
        w.offered.extend(
            [
                running("job-1", params=highlighting()),
                running("job-2", "yield", params=untitled),
                running("job-3", params=highlighting()),
            ]
        )
        async with w.client.job.claim(ClaimOptions(accepts=EVERYTHING, mark_commit_timeout_ms=QUICK)) as claims:
            async with await held(claims) as job:
                await job.start(used("a model"))
                await hurried(job.commit(RESOURCE, [made("ann-1")], used("a model")))
            job = await held(claims)
            await job.start(used("a model"))
            await soon(job.commit(RESOURCE, [made("ann-2")], used("a model")))

        # Nobody acknowledged the first commit, so the record was asked what it holds.
        assert w.sent("browse:annotation-requested") == [{"resourceId": "res-1", "annotationId": "ann-1"}]
        given = [("job:start", said_with("a model")), ("mark:commit", said_with("a model"))]
        # Left without being settled.
        assert done_with(w, "job-1") == [*given, ("job:fail", {})]
        # Its params are not its job type's (R3).
        assert done_with(w, "job-2") == [("job:fail", {})]
        # Held when the worker stopped (L8).
        assert done_with(w, "job-3") == [*given, ("job:fail", {})]
        await w.over()

    run(scenario())


# ── A held job commits for itself (WORKER-CONTRACT A1, A4, A5, A6) ──


def test_a_stream_that_does_not_name_what_a_commit_awaits_carries_a_workers_claims_and_none_of_its_commits() -> None:
    async def scenario() -> None:
        # A worker that never commits names nothing more, and claims as any other.
        w = World(channels=JOB_CLAIM_CHANNELS)
        w.offered.append(running("job-1", params=highlighting()))
        async with w.client.job.claim(ClaimOptions(accepts=EVERYTHING)) as claims:
            job = await held(claims)
            with pytest.raises(BusRequestError) as refused:
                await job.commit(RESOURCE, [made("ann-1")])
            assert refused.value.code == "bus.unsubscribed"
            assert w.sent("mark:commit") == []
            await job.fail("its stream names no reply to a commit")
        assert "durability" not in w.sent("job:fail")[0]
        await w.over()

    run(scenario())


def test_a_commit_cites_the_job_and_is_established_when_the_record_acknowledges_it_and_not_before() -> None:
    async def scenario() -> None:
        # The acknowledgement takes half a minute to arrive: inside the commit's wait, which is the table's.
        w = World(channels=WORKER, wire=[Deliver(), Delay(30_000), Deliver()])
        w.offered.append(running("job-1", params=highlighting()))
        async with w.client.job.claim(ClaimOptions(accepts=EVERYTHING)) as claims:
            job = await held(claims)
            before = claims.vitals()
            # A job commits on more than one resource: here, on one that is not its own.
            committing = asyncio.ensure_future(job.commit(ResourceId("res-new"), [made("ann-1"), made("ann-2")]))
            await pass_time(29.0)
            assert w.sent("mark:commit") == [
                {"resourceId": "res-new", "annotations": [annotation("ann-1"), annotation("ann-2")], "jobId": "job-1"}
            ]
            (commit,) = w.requested("mark:commit")
            assert commit.correlation_id is not None, "a request, answered at its correlation id"
            assert not committing.done(), "the gateway taking the message says nothing of the record"

            await pass_time(2.0)
            await soon(committing)
            assert w.sent("browse:annotation-requested") == [], "nothing is asked of a commit the record acknowledged"
            assert w.said() == [], "a commit is no lifecycle message"
            assert claims.vitals() == before, "and no activity"

            # Nor is it the job's first message: that is still to be said.
            await job.start()
            await finish(job)
        assert w.sent("job:complete") == [
            {
                "resourceId": "res-1",
                "jobId": "job-1",
                "jobType": "mark",
                "attempt": 1,
                "result": {"found": 0, "persisted": 0},
                "durability": "acknowledged",
            }
        ]
        await w.over()

    run(scenario())


def test_a_batch_of_no_annotations_is_no_commit_and_a_job_that_committed_nothing_states_nothing_of_its_commits() -> None:
    async def scenario() -> None:
        w = World(channels=WORKER)
        w.offered.extend([running("job-1", params=highlighting()), running("job-2", params=highlighting())])
        async with w.client.job.claim(ClaimOptions(accepts=EVERYTHING)) as claims:
            job = await held(claims)
            await job.commit(RESOURCE, [])
            assert w.requested("mark:commit") == []
            await finish(job)
            await (await held(claims)).fail("the model timed out")

        identity: JsonObject = {"resourceId": "res-1", "jobType": "mark", "attempt": 1}
        assert w.sent("job:complete") == [{**identity, "jobId": "job-1", "result": {"found": 0, "persisted": 0}}]
        assert w.sent("job:fail") == [{**identity, "jobId": "job-2", "error": "the model timed out", "willRetry": True}]
        await w.over()

    run(scenario())


def test_a_commit_the_record_refuses_raises_the_records_reason_and_nothing_is_asked_or_observed() -> None:
    async def scenario() -> None:
        w = World(channels=WORKER)
        w.offered.append(running("job-1", params=highlighting()))
        w.refusing_commits = True
        async with w.client.job.claim(ClaimOptions(accepts=EVERYTHING, mark_commit_timeout_ms=QUICK)) as claims:
            job = await held(claims)
            with pytest.raises(BusRequestError) as refused:
                await soon(job.commit(RESOURCE, [made("ann-1")]))
            assert (refused.value.code, refused.value.message) == ("bus.rejected", "the record could not append")
            await pass_time(1.0, step=0.25)
            assert w.requested("browse:annotation-requested") == [], "the record has answered"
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
        await w.over()

    run(scenario())


def test_a_commit_nobody_acknowledges_asks_whether_the_batchs_last_annotation_is_on_the_resource_and_is_established_when_it_is() -> None:
    async def scenario() -> None:
        w = World(channels=WORKER, wire=wire_for("probe-confirmed"))
        w.offered.append(running("job-1", params=highlighting()))
        async with w.client.job.claim(ClaimOptions(accepts=EVERYTHING, mark_commit_timeout_ms=QUICK)) as claims:
            job = await held(claims)
            await hurried(job.commit(ResourceId("res-new"), [made("ann-1"), made("ann-2")]))

            # The last, on the resource the batch was for.
            assert w.sent("browse:annotation-requested") == [{"resourceId": "res-new", "annotationId": "ann-2"}]
            (question,) = w.requested("browse:annotation-requested")
            assert question.correlation_id is not None
            assert len(w.requested("mark:commit")) == 1, "the record is asked what it holds; the batch is not sent again"
            await finish(job)

        assert w.sent("job:complete")[0]["durability"] == "probe-confirmed"
        await w.over()

    run(scenario())


@pytest.mark.parametrize("refusal", REFUSALS.values(), ids=REFUSALS)
def test_answered_with_a_refusal_the_commit_raises_what_its_unanswered_request_did_and_the_failure_says_what_was_observed(
    refusal: JsonObject,
) -> None:
    assert UNCONNECTED in WIRE_CODES, "the wire's codes are not read"

    async def scenario() -> None:
        w = World(channels=WORKER, wire=wire_for("probe-refused"))
        w.asked_of["ann-1"] = refusal
        w.offered.append(running("job-1", params=highlighting()))
        async with w.client.job.claim(ClaimOptions(accepts=EVERYTHING, mark_commit_timeout_ms=QUICK)) as claims:
            job = await held(claims)
            with pytest.raises(BusRequestError) as failed:
                await hurried(job.commit(RESOURCE, [made("ann-1")]))

            # The failure of the `mark:commit` request itself, and not one made
            # of it, nor the question's: that one carries what the record answered.
            assert (failed.value.code, failed.value.message) == ("bus.timeout", f"Bus request timed out after {QUICK}ms on mark:commit-ok")
            assert failed.value.failure is None
            assert len(w.requested("browse:annotation-requested")) == 1
            await job.fail("the commit was not established")

        assert w.sent("job:fail") == [
            {
                "resourceId": "res-1",
                "jobId": "job-1",
                "jobType": "mark",
                "attempt": 1,
                "error": "the commit was not established",
                "willRetry": True,
                "durability": "probe-refused",
            }
        ]
        await w.over()

    run(scenario())


def test_not_answered_the_commit_waits_as_long_again_raises_the_same_and_the_failure_says_that_nobody_answered() -> None:
    async def scenario() -> None:
        w = World(channels=WORKER, wire=wire_for("probe-unreachable"))
        w.offered.append(running("job-1", params=highlighting()))
        # Each wait is the table's: for the acknowledgement, and then for the answer.
        wait = MARK_COMMIT_TIMEOUT_MS / 1000
        async with w.client.job.claim(ClaimOptions(accepts=EVERYTHING)) as claims:
            job = await held(claims)
            committing = asyncio.ensure_future(job.commit(RESOURCE, [made("ann-1")]))
            await pass_time(wait - 1)
            assert w.requested("browse:annotation-requested") == [], "nothing is asked while the acknowledgement may still come"
            await pass_time(2)
            assert len(w.requested("browse:annotation-requested")) == 1
            await pass_time(wait - 2)
            assert not committing.done(), "the answer is waited for as long again"
            await pass_time(2)
            with pytest.raises(BusRequestError) as failed:
                await soon(committing)
            assert (failed.value.code, failed.value.message) == (
                "bus.timeout",
                f"Bus request timed out after {MARK_COMMIT_TIMEOUT_MS}ms on mark:commit-ok",
            )
            assert len(w.requested("browse:annotation-requested")) == 1
            await job.fail("the commit was not established")

        assert w.sent("job:fail")[0]["durability"] == "probe-unreachable"
        await w.over()

    run(scenario())


# What establishes a commit is that the record answered, and not what this SDK
# makes of the answer: neither reply is read.
def test_an_acknowledgement_this_sdk_cannot_type_establishes_the_commit_all_the_same() -> None:
    async def scenario() -> None:
        w = World(channels=WORKER)
        w.offered.append(running("job-1", params=highlighting()))
        w.transport.queue_reply("mark:commit", [{"stored": "every one of them"}])
        async with w.client.job.claim(ClaimOptions(accepts=EVERYTHING)) as claims:
            job = await held(claims)
            await soon(job.commit(RESOURCE, [made("ann-1")]))
            assert w.requested("browse:annotation-requested") == [], "the record has answered"
            await finish(job)

        assert w.sent("job:complete")[0]["durability"] == "acknowledged"
        await w.over()

    run(scenario())


def test_an_answer_this_sdk_cannot_type_establishes_the_commit_all_the_same() -> None:
    async def scenario() -> None:
        w = World(channels=WORKER, wire=wire_for("probe-confirmed"))
        w.offered.append(running("job-1", params=highlighting()))
        w.transport.queue_reply("browse:annotation-requested", [{"held": True}])
        async with w.client.job.claim(ClaimOptions(accepts=EVERYTHING, mark_commit_timeout_ms=QUICK)) as claims:
            job = await held(claims)
            await hurried(job.commit(RESOURCE, [made("ann-1")]))
            assert len(w.requested("browse:annotation-requested")) == 1
            await finish(job)

        assert w.sent("job:complete")[0]["durability"] == "probe-confirmed"
        await w.over()

    run(scenario())


def test_a_question_that_fails_with_no_reply_or_for_want_of_a_connected_service_is_one_nobody_answered() -> None:
    async def observed(w: World) -> JsonValue:
        w.offered.append(running("job-1", params=highlighting()))
        async with w.client.job.claim(ClaimOptions(accepts=EVERYTHING, mark_commit_timeout_ms=QUICK)) as claims:
            job = await held(claims)
            with pytest.raises(BusRequestError) as failed:
                await hurried(job.commit(RESOURCE, [made("ann-1")]))
            # The commit's own failure, never the question's.
            assert (failed.value.code, failed.value.message) == ("bus.timeout", f"Bus request timed out after {QUICK}ms on mark:commit-ok")
            await job.fail("the commit was not established")
        await w.over()
        return w.sent("job:fail")[0]["durability"]

    async def scenario() -> None:
        # The gateway did not take the question.
        assert await observed(World(channels=WORKER, wire=[Deliver(), DropReply(), RejectEmit(), Deliver()])) == "probe-unreachable"

        # The gateway answered that no service is connected.
        unconnected = World(channels=WORKER, wire=wire_for("probe-refused"))
        unconnected.asked_of["ann-1"] = {"message": "nobody answers browse:annotation-requested", "code": UNCONNECTED}
        assert await observed(unconnected) == "probe-unreachable"

        # The stream names the commit's replies, and not the question's.
        unnamed = (*JOB_CLAIM_CHANNELS, "mark:commit-ok", "mark:commit-failed")
        assert await observed(World(channels=unnamed, wire=[Deliver(), DropReply(), Deliver()])) == "probe-unreachable"

    run(scenario())


def test_any_other_failure_of_the_commits_request_is_raised_as_it_is_and_nothing_is_asked_or_observed() -> None:
    async def scenario() -> None:
        w = World(channels=WORKER, wire=[Deliver(), RejectEmit(), Deliver()])
        w.offered.append(running("job-1", params=highlighting()))
        async with w.client.job.claim(ClaimOptions(accepts=EVERYTHING, mark_commit_timeout_ms=QUICK)) as claims:
            job = await held(claims)
            with pytest.raises(TransportError, match="emit rejected by schedule on mark:commit"):
                await soon(job.commit(RESOURCE, [made("ann-1")]))
            await pass_time(1.0, step=0.25)
            assert w.requested("browse:annotation-requested") == []
            await job.fail("the gateway did not take the commit")

        assert "durability" not in w.sent("job:fail")[0]
        await w.over()

    run(scenario())


def test_a_settled_job_commits_nothing() -> None:
    async def scenario() -> None:
        w = World(channels=WORKER)
        w.offered.append(running("job-1", params=highlighting()))
        async with w.client.job.claim(ClaimOptions(accepts=EVERYTHING)) as claims:
            job = await held(claims)
            await finish(job)
            with pytest.raises(RuntimeError, match="already settled"):
                await job.commit(RESOURCE, [made("ann-1")])
            assert w.requested("mark:commit") == []
        await w.over()

    run(scenario())


# WORKER-CONTRACT A6. The job remembers the weakest of what its commits
# observed: acknowledged, then established by asking, then not established.
# The two ways of not being established are equally weak, and the first seen
# is kept.
ESTABLISHED: Final[list[tuple[list[DurabilityEvidence], DurabilityEvidence]]] = [
    (["acknowledged"], "acknowledged"),
    (["acknowledged", "acknowledged"], "acknowledged"),
    (["probe-confirmed"], "probe-confirmed"),
    (["acknowledged", "probe-confirmed"], "probe-confirmed"),
    (["probe-confirmed", "acknowledged"], "probe-confirmed"),
    (["acknowledged", "probe-confirmed", "acknowledged"], "probe-confirmed"),
]
NOT_ESTABLISHED: Final[list[tuple[list[DurabilityEvidence], DurabilityEvidence]]] = [
    (["probe-refused"], "probe-refused"),
    (["probe-unreachable"], "probe-unreachable"),
    (["acknowledged", "probe-refused"], "probe-refused"),
    (["probe-confirmed", "probe-unreachable"], "probe-unreachable"),
    (["probe-refused", "acknowledged"], "probe-refused"),
    (["probe-unreachable", "probe-confirmed"], "probe-unreachable"),
    (["probe-refused", "probe-unreachable"], "probe-refused"),
    (["probe-unreachable", "probe-refused"], "probe-unreachable"),
]


def test_a_completion_says_the_weakest_of_what_the_jobs_commits_observed() -> None:
    async def scenario() -> None:
        for observed, weakest in (*ESTABLISHED, *NOT_ESTABLISHED):
            async with having_committed(*observed) as (w, job):
                await finish(job)
            assert [said["durability"] for said in w.sent("job:complete")] == [weakest], observed

    run(scenario())


def test_a_failure_says_what_a_commit_that_was_not_established_observed_and_nothing_of_commits_that_all_were() -> None:
    async def scenario() -> None:
        for observed, weakest in NOT_ESTABLISHED:
            async with having_committed(*observed) as (w, job):
                await job.fail("the commit was not established")
            assert [said["durability"] for said in w.sent("job:fail")] == [weakest], observed

        for observed, _ in ESTABLISHED:
            async with having_committed(*observed) as (w, job):
                await job.fail("the model timed out")
            (said,) = w.sent("job:fail")
            assert "durability" not in said, observed

    run(scenario())


def test_a_cancel_says_nothing_of_the_jobs_commits_and_a_job_failed_for_its_worker_says_what_an_unestablished_one_observed() -> None:
    async def scenario() -> None:
        async with having_committed("probe-refused") as (w, job):
            await job.cancel()
        assert w.sent("job:cancel") == [{"resourceId": "res-1", "jobId": "job-1", "jobType": "mark"}]

        async with having_committed("probe-unreachable") as (w, job):
            pass  # The worker stops while it holds the job.
        (stopped,) = w.sent("job:fail")
        assert (stopped["error"], stopped["durability"]) == ("The worker stopped while it held the job", "probe-unreachable")

        async with having_committed("probe-refused") as (w, job), job:
            pass  # Held, and left without being settled.
        (left,) = w.sent("job:fail")
        assert (left["error"], left["durability"]) == ("The worker let go of the job without settling it", "probe-refused")

    run(scenario())


def test_a_yield_job_commits_and_says_how_its_commits_were_established_as_a_mark_job_does() -> None:
    async def scenario() -> None:
        w = World(channels=WORKER, wire=wire_for("probe-confirmed"))
        w.offered.append(running("job-1", "yield", params=generation(gathered({"kind": "resource", "resource": described("res-1")}))))
        async with w.client.job.claim(ClaimOptions(accepts=EVERYTHING, mark_commit_timeout_ms=QUICK)) as claims:
            job = await held(claims)
            assert isinstance(job, HeldYieldJob)
            assert job.annotation_id is None, "focused on a resource, it is anchored to none"
            assert await commit_observing(w, job, "probe-confirmed") is None
            await job.complete(
                YieldJobDone(resource_id=job.resource_id, resource_name="Ouranos", truncated=False, citations=2, citations_dropped=1)
            )

        assert w.sent("mark:commit")[0]["jobId"] == "job-1"
        assert w.sent("job:complete")[0]["durability"] == "probe-confirmed"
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
        # job-1's claim, its acknowledged commit, its unacknowledged one and the question that commit asks; the claims after each settle.
        w = World(channels=WORKER, wire=[Deliver(), Deliver(), DropReply(), Deliver(), Deliver(), Deliver(), Deliver()])
        w.offered.extend(running(job_id, params=highlighting()) for job_id in ("job-1", "job-2", "job-3"))
        async with w.client.job.claim(ClaimOptions(accepts=EVERYTHING, mark_commit_timeout_ms=QUICK)) as claims:
            first = await held(claims)
            # A worker's code serving something else, in a span of that other trace.
            with in_span(9):
                await first.start()
                await first.progress(JobProgress(percentage=40))
                await first.checkpoint(JobCheckpoint(completed_units=["Person"]))
                assert await commit_observing(w, first, "acknowledged", "ann-1") is None
                assert await commit_observing(w, first, "probe-confirmed", "ann-2") is None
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
            ("browse:annotation-requested", first_trace),
            ("job:complete", first_trace),
            ("job:fail", second_trace),
            ("job:cancel", third_trace),
        ]
        await w.over()

    run(scenario())


def test_a_held_job_sends_in_the_span_current_where_it_sends_when_that_span_is_of_its_own_trace() -> None:
    async def scenario() -> None:
        # The claim, a commit nobody acknowledges and the question it asks, and the claim the settle makes.
        w = World(channels=WORKER, wire=[Deliver(), DropReply(), Deliver(), Deliver()])
        w.offered.append(running("job-1", params=highlighting()))
        async with w.client.job.claim(ClaimOptions(accepts=EVERYTHING, mark_commit_timeout_ms=QUICK)) as claims:
            job = await held(claims)
            # A span the worker's code opened for the job, in the job's trace: it is kept, so the worker's spans for the job nest.
            worked_in = f"00-{trace_of(job.trace)}-{'5' * 16}-01"
            assert worked_in != job.trace.traceparent
            with in_span_of(trace_of(job.trace), "5" * 16):
                await job.start()
                assert await commit_observing(w, job, "probe-confirmed") is None
                await finish(job)

        assert sent_by_the_jobs(w) == [
            ("job:start", worked_in),
            ("mark:commit", worked_in),
            ("browse:annotation-requested", worked_in),
            ("job:complete", worked_in),
        ]
        await w.over()

    run(scenario())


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
