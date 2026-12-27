"""`job.claim`: a worker's claims and the jobs it comes to hold.

The rules are protocol/contract/WORKER-CONTRACT.md's, and the worker conformance
suite (protocol/conformance/worker) holds them on the wire. These are the same
rules over a transport the test answers by hand, where a moment between two
frames can be chosen, and those the suite leaves to an SDK's own tests: a client
of several workers, an error cut to its longest, and a commit under way when its
attempt ends. The stand-in dispatcher below keeps who holds what, and answers
each claim with what a test offered, refused, or with nothing pending; the
stand-in record answers each commit. The table that says whether a job matches a
filter is run here too.
"""

import asyncio
from collections import deque
from collections.abc import AsyncGenerator, Awaitable, Callable, Collection, Coroutine, Generator, Mapping, Sequence
from contextlib import asynccontextmanager, contextmanager
from functools import partial
from types import TracebackType
from typing import Final, Self, final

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
from xynolog.channels import JOB_ANNOUNCE
from xynolog.claims import JOB_CLAIM_CHANNELS, JOB_COMMIT_CHANNELS, Claims, HeldJob, HeldMarkJob, HeldYieldJob, Worker
from xynolog.client import XynologClient
from xynolog.error_codes import BUS_REQUEST_ERROR_CODES, TRANSPORT_ERROR_CODES
from xynolog.errors import BusRequestError, TransportError, XynologError
from xynolog.events import Events
from xynolog.identifiers import ResourceId
from xynolog.job_filter import job_matches_filter
from xynolog.model import written
from xynolog.operations import JOB_CLAIM, JOB_REGISTER_WORKERS, JOB_SETTLE, JOB_STATUS_REQUESTED, MARK_COMMIT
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
from xynolog.timing import (
    ERRORS_KEPT_FOR_FIRST_READER_COUNT,
    JOB_CLAIM_TIMEOUT_MS,
    MARK_COMMIT_AGAIN_MS,
    MARK_COMMIT_TIMEOUT_MS,
    ClientTiming,
)
from xynolog.transport import ConnectionState, Frame, FrameSink, PendingReply, ResourceHold, Transport
from xynolog.types import (
    Annotation,
    ClaimRefusal,
    Engine,
    FrameRefusal,
    InferenceLimits,
    Instrument,
    JobCheckpoint,
    JobComplete,
    JobFailed,
    JobFailure,
    JobFilter,
    JobPending,
    JobProgress,
    JobReached,
    JobReply,
    JobRunning,
    MarkJobDone,
    MarkJobResult,
    RequestFailureCode,
    TraceCarrier,
    UnitCursor,
    YieldJobDone,
    YieldJobResult,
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
HIGHLIGHTING: Final = _FILTERS.validate_python([{"jobType": "mark", "params": {"motivation": "highlighting"}}])
TAGGING: Final = _FILTERS.validate_python([{"jobType": "mark", "params": {"motivation": "tagging"}}])

RESOURCE: Final = ResourceId("res-1")
WORKER_SUITE: Final = xynolog_protocol_data.worker_suite(PROTOCOL)
WORKER: Final = (*JOB_CLAIM_CHANNELS, *JOB_COMMIT_CHANNELS)
"""What a worker's stream names: what its claims read, and what its commits await."""

NOBODY_ANSWERS: Final[JsonObject] = {"message": "nobody answers", "code": "peer-unavailable"}
"""What the gateway answers a request with while no service that answers it is connected."""
CLAIM_WAIT: Final = JOB_CLAIM_TIMEOUT_MS / 1000
"""How long a claim, a list and an end each wait for their answer, in seconds."""
ASK_AGAIN: Final = ClientTiming().job_ask_again_ms / 1000
"""How long a client waits before it asks again what nobody answered, in seconds."""
COMMIT_WAIT: Final = MARK_COMMIT_TIMEOUT_MS / 1000
"""How long one sending of a commit waits for its answer, in seconds. The commit has twice this."""
COMMIT_AGAIN: Final = MARK_COMMIT_AGAIN_MS / 1000
"""How long after a sending failed the next is sent, in seconds, where it did not fail for want of time."""


# ── What a knowledge base sends ─────────────────────────────────


def running(
    job_id: str, job_type: str = "mark", /, *, params: JsonObject, metadata: JsonObject | None = None, **more: JsonValue
) -> JsonObject:
    """A job somebody holds, in its first attempt, as the queue has it: `params` as its caller sent them, and the resource it is about."""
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
        "attempt": 1,
        "holder": "did:web:kb.example:users:w",
        "startedAt": "2026-01-01T00:00:01.000Z",
        "progress": {},
        "heardAt": "2026-01-01T00:00:01.000Z",
        **more,
    }


def highlighting() -> JsonObject:
    """A highlighting job's params."""
    return {"motivation": "highlighting"}


def tagging() -> JsonObject:
    """A tagging job's params, as the caller sent them."""
    return {"motivation": "tagging", "schemaId": "legal-irac", "categories": ["Issue"]}


def generation() -> JsonObject:
    """The params of a yield job that makes a resource, without the context it is made from, which stands beside the job."""
    return {"yields": "resource", "title": "A summary", "storageUri": "file://summary.md"}


def malformed() -> JsonObject:
    """Params that are no highlighting job's."""
    return {"motivation": "highlighting", "density": "many"}


def waiting(motivation: str) -> JsonObject:
    """A `mark` job that waits for somebody, of `motivation`.

    It states less than the spec has a tagging job state, on purpose: an
    announcement is compared with what a worker takes as it came, so one this
    SDK could not type still wakes a worker that takes it.
    """
    return {
        "status": "pending",
        "metadata": {
            "id": "job-announced",
            "type": "mark",
            "userId": "did:web:kb.example:users:u",
            "created": "2026-01-01T00:00:00.000Z",
            "revision": 1,
            "retryCount": 0,
            "maxRetries": 1,
        },
        "params": {"resourceId": "res-9", "motivation": motivation},
    }


def described(resource_id: str) -> JsonObject:
    """A resource as a gathered context describes it."""
    return {"@context": "https://schema.org", "@id": resource_id, "name": "A resource", "representations": []}


def gathered(focus: JsonObject) -> JsonObject:
    """A gathered context focused on `focus`, with nothing around it."""
    return {"focus": focus, "graph": {"nodes": [], "edges": []}, "metadata": {}}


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


CURSOR: Final[JsonObject] = {"next": 1200, "size": 800, "found": 4, "emitted": 3, "errors": 0}
"""How far a unit got, as the wire carries it."""


def used(name: str) -> list[Instrument]:
    """What a worker says one of its calls was done with: one thing, called `name`."""
    return [Instrument(name=name)]


def settled(job_id: str, outcome: str, *, attempt: int = 1, **more: JsonValue) -> JsonObject:
    """The end of an attempt, as `job:settle` says it."""
    return {"jobId": job_id, "attempt": attempt, "outcome": outcome, **more}


STOP_ASKED: Final[JsonObject] = {"by": "did:web:kb.example:users:u", "at": "2026-01-01T00:00:05.000Z"}
"""Who asked for a stop, and when."""


def ended(job: JsonObject, end: Mapping[str, JsonValue]) -> JsonObject:
    """`job` as the queue has it once its attempt has `end`."""
    metadata = job["metadata"]
    assert isinstance(metadata, dict)
    revision = metadata["revision"]
    assert isinstance(revision, int)
    at = "2026-01-01T00:00:09.000Z"
    left = {name: held for name, held in job.items() if name not in ("heardAt", "worker")}
    left["metadata"] = {**metadata, "revision": revision + 1}
    if end["outcome"] == "released" and "cancelRequested" not in job:
        of_the_attempt = ("attempt", "holder", "startedAt", "progress")
        waits = {name: held for name, held in left.items() if name not in of_the_attempt}
        return {
            **waits,
            "status": "pending",
            "lastAttempt": {"attempt": job["attempt"], "holder": job["holder"], "endedAt": at},
        }
    status = {"completed": "complete", "failed": "failed", "released": "cancelled"}[text(end["outcome"], "outcome")]
    if status != "cancelled":
        left.pop("cancelRequested", None)
    stated = {name: end[name] for name in ("result", "error", "failureClass") if name in end}
    return {**left, "status": status, "completedAt": at, **stated}


# ── The world a worker claims in ────────────────────────────────


@final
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


OF_A_JOB: Final = ("job:report-progress", "job:checkpoint", "job:settle")
"""What is said of a job: what it reached, and its end."""


@final
class World:
    """A client, and the dispatcher and the record it talks to, which a test stands in for.

    What a claim is offered is held by the worker that claimed it until its
    end is said, and each list of a client's workers is answered with what is
    held. The record acknowledges every commit a test gives it no failure to
    answer with. Whether an answer arrives is the wire's: `lists` is what
    befalls the reply to each request up to the client's first list and
    `wire` to each after them, in turn, and every one past those is
    delivered. Its stream names `channels`.

    What is said on a channel of `not_taken` is sent, and the gateway does not
    take it: its emit raises that channel's failure, made of its message.

    Held with `async with`, its client and its transport are closed on the way out.
    """

    def __init__(
        self,
        *,
        channels: Collection[str] = WORKER,
        lists: Sequence[FaultAction] = (Deliver(),),
        wire: Sequence[FaultAction] = (),
        not_taken: Mapping[str, Callable[[str], XynologError]] | None = None,
    ) -> None:
        self.offered: Final[deque[JsonObject]] = deque()
        """What the next claims are answered with."""
        self.held: Final[dict[str, JsonObject]] = {}
        """The jobs that run, by their ids."""
        self._over: Final[dict[str, JsonObject]] = {}
        """How each attempt's end was answered, by its job's id. An end that was answered already is answered alike."""
        self._refusals: Final[dict[str, deque[JsonObject]]] = {}
        """The failures the next requests of an operation are answered with."""
        self.transport: Final = FaultyTransport(
            [*lists, *wire, *[Deliver()] * 1_000], make_response=self._answer, channels=frozenset(channels)
        )
        self.transport.refuse_when(self._refusal)
        over: Transport = self.transport if not_taken is None else NotTaking(self.transport, not_taken)
        self.client: Final = XynologClient(over, InMemoryContent(), StubGateway(), timing=ClientTiming())

    async def __aenter__(self) -> Self:
        return self

    async def __aexit__(self, kind: type[BaseException] | None, error: BaseException | None, trace: TracebackType | None) -> None:
        await self.client.close()
        await self.transport.close()

    def _refusal(self, operation: str, payload: Mapping[str, JsonValue]) -> JsonObject | None:
        if refusals := self._refusals.get(operation):
            return refusals.popleft()
        idle = operation == "job:claim" and not self.offered
        return {"message": "No pending job matches", "code": "none-pending"} if idle else None

    def _answer(self, operation: str, payload: Mapping[str, JsonValue]) -> JsonValue:
        match operation:
            case "job:register-workers":
                return {
                    "held": [{"jobId": job_id, "worker": job["worker"], "attempt": job["attempt"]} for job_id, job in self.held.items()]
                }
            case "job:claim":
                reply = self.offered.popleft()
                job = reply["job"]
                assert isinstance(job, dict)
                metadata = job.get("metadata")
                if not isinstance(metadata, dict) or not isinstance(job_id := metadata.get("id"), str):
                    return reply
                self.held[job_id] = {**job, "worker": payload["worker"]}
                return {**reply, "job": self.held[job_id]}
            case "job:settle":
                job_id = text(payload["jobId"], "jobId")
                if job_id in self.held:
                    self._over[job_id] = {"accepted": True, "job": ended(self.held.pop(job_id), payload)}
                return self._over[job_id]
            case "job:status-requested":
                return self.held[text(payload["jobId"], "jobId")]
            case "mark:commit":
                ids = [committed["id"] for committed in objects(payload["annotations"], "annotations")]
                return {"persisted": len(ids), "annotationIds": ids}
            case _:
                raise AssertionError(f"nothing is scripted to answer {operation}")

    # ── What a test has it do ───────────────────────────────────

    def offer(self, *jobs: JsonObject) -> None:
        """The next claims are answered with `jobs`, each with one."""
        self.offered.extend({"job": job} for job in jobs)

    def refuse(self, operation: str, *failures: JsonObject) -> None:
        """The next requests of `operation` are answered with `failures`, each with one."""
        self._refusals.setdefault(operation, deque()).extend(failures)

    def claims(self, accepts: Sequence[JobFilter] = EVERYTHING) -> Claims:
        """The claims of a worker of no engine that takes `accepts`."""
        return self.client.job.claim(Worker(accepts))

    def announce(self, job: JsonObject) -> None:
        """The queue says how `job` stands, to everyone."""
        metadata = job["metadata"]
        assert isinstance(metadata, dict)
        self.relay({"jobId": metadata["id"], "job": job})

    def relay(self, announcement: JsonObject) -> None:
        """An announcement the gateway relays to this worker."""
        self.transport.deliver(Frame(channel="job:announce", payload=announcement))

    def relay_refused(self) -> None:
        """An announcement the gateway relays to this worker that its transport refuses: its payload is no object."""
        self.transport.deliver(
            FrameRefusal(channel="job:announce", member="payload", reason="malformed", payload="job-8", scope=None, correlation_id=None)
        )

    def answer_the_claim(self, job: JsonObject, arrived_in: TraceCarrier) -> None:
        """Answer the first claim by hand with `job`, in the trace `arrived_in`: the wire dropped the dispatcher's own answer."""
        claim = self.requested("job:claim")[0]
        metadata = job["metadata"]
        assert isinstance(metadata, dict)
        held = {**job, "worker": claim.payload["worker"]}
        self.held[text(metadata["id"], "id")] = held
        self.transport.deliver(
            Frame(channel="job:claimed", payload={"response": {"job": held}}, correlation_id=claim.correlation_id, trace=arrived_in)
        )

    # ── What a test reads ───────────────────────────────────────

    def sent(self, channel: str) -> list[JsonObject]:
        """The payload of every frame sent on `channel` so far, in order."""
        return [dict(frame.payload) for frame in self.transport.emitted if frame.channel == channel]

    def listed(self) -> list[JsonObject]:
        """Every list of the client's workers sent so far."""
        return self.sent("job:register-workers")

    def claimed(self) -> list[JsonObject]:
        """Every claim sent so far."""
        return self.sent("job:claim")

    def order(self) -> list[str]:
        """The channel of everything sent so far, in order."""
        return [frame.channel for frame in self.transport.emitted]

    def requested(self, operation: str) -> list[RequestLogEntry]:
        """Every request of `operation` sent so far, in order."""
        return [entry for entry in self.transport.request_log if entry.channel == operation]

    def said(self) -> list[tuple[str, JsonObject]]:
        """Everything said of a job, in order: what it reached, and its end. Each is global."""
        said: list[tuple[str, JsonObject]] = []
        for frame in self.transport.emitted:
            if frame.channel in OF_A_JOB:
                assert frame.scope is None, frame.channel
                said.append((frame.channel, dict(frame.payload)))
        return said

    def sent_under(self, channel: str) -> list[str | None]:
        """The traceparent each frame sent on `channel` was sent under, in order: the span it was sent in, or none."""
        return [None if frame.trace is None else frame.trace.traceparent for frame in self.transport.emitted if frame.channel == channel]

    def made_in(self, channel: str) -> list[str | None]:
        """The id of the trace each frame sent on `channel` was sent in, in order: none for one sent in none."""
        return [None if traceparent is None else traceparent.split("-")[1] for traceparent in self.sent_under(channel)]


async def rest() -> None:
    """Let everything that needs no time come to rest: a list, a claim and an end, each with its answer."""
    await turns(60)


async def held(claims: Claims) -> HeldJob:
    """The job the claims hand out next."""
    handed = await soon(anext(claims))
    assert not isinstance(handed, ClaimRefusal), handed
    return handed


async def refused(claims: Claims) -> ClaimRefusal:
    """The refusal the claims hand out next."""
    handed = await soon(anext(claims))
    assert isinstance(handed, ClaimRefusal), handed.job_id
    return handed


async def over(claims: Claims) -> None:
    """The claiming has ended, and hands out nothing more."""
    with pytest.raises(StopAsyncIteration):
        await soon(anext(claims))


async def finish(job: HeldJob) -> JobReply:
    """Complete a held `mark` job that found nothing, within a minute. A completion is its verb's, so the verb is read first."""
    assert isinstance(job, HeldMarkJob)
    return await soon(job.complete(MarkJobDone(found=0)), within=60.0)


def now[T](watched: Watched[T]) -> T:
    """What `watched` holds at this moment: read again each time, since it changes under the test."""
    return watched.value


def still_loop() -> StillLoop:
    """The loop of a scenario `run_still` runs."""
    loop = asyncio.get_running_loop()
    assert isinstance(loop, StillLoop)
    return loop


# ── The table ───────────────────────────────────────────────────


def test_whether_a_job_matches_a_filter_is_the_tables_answer() -> None:
    cases = xynolog_protocol_data.jobs_filter_cases(PROTOCOL).cases
    for case in cases:
        assert isinstance(case.filter, dict), f"{case.why}: its filter is no object"
        assert job_matches_filter(case.filter, written(case.job)) is case.matches, case.why
    assert {case.matches for case in cases} == {True, False}, "the table asks both ways"


# ── A client says which workers it runs, and each claims when it is idle ──


def test_says_nothing_until_its_claims_are_read() -> None:
    async def scenario() -> None:
        async with World() as w:
            w.claims()
            await rest()
            assert w.order() == []

    run(scenario())


def test_a_client_lists_a_worker_as_it_is_and_the_worker_claims_by_its_id() -> None:
    async def scenario() -> None:
        async with World() as w:
            w.offer(
                running(
                    "job-1",
                    metadata={"retryCount": 1, "maxRetries": 3, "completedUnits": ["Person"], "unitCursors": {"Place": CURSOR}},
                    params={"motivation": "highlighting", "density": 3},
                    attempt=4,
                )
            )
            worker = Worker(
                HIGHLIGHTING,
                Engine(provider="anthropic", model="a-model"),
                InferenceLimits(context_tokens=200_000, max_output_tokens=8_000),
            )
            job = await held(w.client.job.claim(worker))

            (listed,) = w.listed()
            assert isinstance(listed["client"], str)
            assert listed == {
                "client": listed["client"],
                "number": 1,
                "workers": [
                    {
                        "id": worker.id,
                        "accepts": [{"jobType": "mark", "params": {"motivation": "highlighting"}}],
                        "engine": {"provider": "anthropic", "model": "a-model"},
                        "limits": {"contextTokens": 200_000, "maxOutputTokens": 8_000},
                    }
                ],
            }
            assert w.claimed() == [{"worker": worker.id}]
            assert (job.job_id, job.job_type, job.resource_id) == ("job-1", "mark", "res-1")
            assert written(job.params) == {"resourceId": "res-1", "motivation": "highlighting", "density": 3}
            assert (job.retry_count, job.max_retries, job.attempt) == (1, 3, 4)
            assert job.completed_units == ["Person"]
            assert job.unit_cursors == {"Place": UnitCursor.model_validate(CURSOR)}
            assert now(job.cancelled) is False
            await finish(job)

    run(scenario())


def test_a_held_job_is_accepted_when_a_filter_of_its_worker_states_what_it_is() -> None:
    async def scenario() -> None:
        async with World() as w:
            w.offer(running("job-1", params=highlighting()), running("job-2", params=tagging()))
            claims = w.claims(HIGHLIGHTING)
            for accepted in (True, False):
                job = await held(claims)
                assert job.accepted is accepted
                await finish(job)

    run(scenario())


# WORKER-CONTRACT G1, G2: a client has one list, of every worker it was given, and all of them wait for its answer.
def test_the_workers_of_a_client_are_one_list_and_none_claims_before_it_is_answered() -> None:
    async def scenario() -> None:
        async with World(lists=[DropReply(), DropReply()]) as w:
            workers = Worker(EVERYTHING), Worker(TAGGING)
            handed: list[Heard[HeldJob | ClaimRefusal]] = []
            for worker in workers:
                handed.append(Heard(w.client.job.claim(worker)))
                await rest()
            # The list that was said as the first was read is unanswered, and the second worker is on the one after it.
            assert len(w.listed()) == 1
            await pass_time(CLAIM_WAIT)
            await rest()
            assert w.claimed() == [], "neither claims"
            first, second = w.listed()
            assert (first["number"], second["number"]) == (1, 2)
            assert first["client"] == second["client"]
            ids = [worker.id for worker in workers]
            listed = [[worker["id"] for worker in objects(said["workers"], "workers")] for said in (first, second)]
            assert listed == [ids[:1], ids], "each list is the whole of them"

            # The third is answered, and each claims for itself.
            await pass_time(CLAIM_WAIT + ASK_AGAIN)
            assert len(w.listed()) == 3
            assert sorted(text(claim["worker"], "worker") for claim in w.claimed()) == sorted(ids)
            for heard in handed:
                refusals = [refusal for refusal in await heard.so_far() if isinstance(refusal, ClaimRefusal)]
                assert [refusal.code for refusal in refusals] == ["bus.timeout", "bus.timeout"]

    run_still(scenario())


def test_an_engines_limits_are_said_in_a_list_when_they_become_known_and_when_they_change() -> None:
    async def scenario() -> None:
        async with World() as w:
            worker = Worker(EVERYTHING)
            Heard(w.client.job.claim(worker))
            await rest()
            for tokens in (200_000, 200_000, 100_000):
                worker.set_limits(InferenceLimits(context_tokens=tokens, max_output_tokens=8_000))
                await rest()

            said = [listed.get("limits") for sent in w.listed() for listed in objects(sent["workers"], "workers")]
            assert said == [
                None,
                {"contextTokens": 200_000, "maxOutputTokens": 8_000},
                {"contextTokens": 100_000, "maxOutputTokens": 8_000},
            ]
            assert worker.limits == InferenceLimits(context_tokens=100_000, max_output_tokens=8_000)

    run(scenario())


def test_what_an_earlier_run_of_the_program_left_is_ended_before_anybody_claims() -> None:
    async def scenario() -> None:
        async with World() as w:
            w.held["job-1"] = running("job-1", params=highlighting(), worker="6f1c1a52-6a2f-4a7e-9d1c-0d6c1f7c2b11")
            w.offer(running("job-2", params=highlighting()))
            job = await held(w.claims())

            assert w.order() == ["job:register-workers", "job:settle", "job:claim"]
            assert w.sent("job:settle") == [
                settled(
                    "job-1",
                    "failed",
                    error="The program that was doing this job ended without saying how it went.",
                    failureClass="transient",
                )
            ]
            await finish(job)

    run(scenario())


def test_waits_for_the_stream_to_open_before_it_says_anything() -> None:
    async def scenario() -> None:
        async with World() as w:
            w.transport.set_state("connecting")
            w.offer(running("job-1", params=highlighting()))
            reading = asyncio.ensure_future(held(w.claims()))
            await rest()
            assert w.order() == []

            w.transport.set_state("open")
            job = await soon(reading)
            assert w.order() == ["job:register-workers", "job:claim"]
            await finish(job)

    run(scenario())


def test_claims_again_as_soon_as_an_end_is_answered_however_it_ended() -> None:
    async def scenario() -> None:
        async with World() as w:
            w.offer(*(running(job_id, params=highlighting()) for job_id in ("job-1", "job-2", "job-3")))
            claims = w.claims()

            completed = await finish(await held(claims))
            assert completed.accepted
            assert isinstance(completed.job, JobComplete)
            second = await held(claims)
            assert (len(w.claimed()), second.job_id) == (2, "job-2")

            failed = await soon(second.fail("kaboom"))
            assert isinstance(failed.job, JobFailed)
            assert failed.job.error == "kaboom"
            third = await held(claims)
            assert len(w.claimed()) == 3

            released = await soon(third.release())
            assert isinstance(released.job, JobPending), "it waits for somebody again"
            assert released.job.last_attempt is not None
            await rest()
            assert len(w.claimed()) == 4, "the end asks, and is told nothing is pending"

    run(scenario())


def test_an_end_the_queue_did_not_take_is_an_answer_and_counts_as_no_completion() -> None:
    async def scenario() -> None:
        async with World() as w:
            w.offer(running("job-1", params=highlighting()))
            claims = w.claims()
            job = await held(claims)
            stands = running("job-1", metadata={"revision": 5}, params=highlighting(), attempt=2)
            w.transport.queue_reply("job:settle", [{"accepted": False, "job": stands}])

            reply = await finish(job)

            assert not reply.accepted
            assert isinstance(reply.job, JobRunning)
            assert reply.job.attempt == 2
            await rest()
            assert claims.vitals().jobs_completed == 0
            assert len(w.claimed()) == 2, "the worker goes on"

    run(scenario())


def test_an_announcement_of_a_job_it_takes_makes_an_idle_worker_claim_and_no_other_does() -> None:
    async def scenario() -> None:
        async with World() as w:
            worker = Worker(TAGGING)
            reading = asyncio.ensure_future(held(w.client.job.claim(worker)))
            await rest()
            assert len(w.claimed()) == 1, "the first claim, answered with nothing pending"

            w.announce(waiting("highlighting"))
            w.announce(running("job-5", params=tagging()))
            w.announce(running("job-5", params=tagging(), worker="somebody else's worker"))
            w.relay({"jobId": "job-5"})
            await rest()
            assert len(w.claimed()) == 1, "no round trip for a job this worker does not take, or that is somebody's"

            w.announce(waiting("tagging"))
            await rest()
            assert len(w.claimed()) == 2

            # It is said to hold a job it never heard of: the claim's answer was lost.
            w.offer(running("job-1", params=tagging()))
            w.announce(running("job-1", params=tagging(), worker=worker.id))
            job = await soon(reading)
            assert len(w.claimed()) == 3
            await finish(job)

    run(scenario())


def test_an_announcement_while_a_job_is_held_causes_no_claim_and_the_end_does() -> None:
    async def scenario() -> None:
        async with World() as w:
            w.offer(running("job-1", params=highlighting()))
            job = await held(w.claims())
            w.announce(waiting("highlighting"))
            await rest()
            assert len(w.claimed()) == 1, "no claim while holding a job"
            await finish(job)
            await rest()
            assert len(w.claimed()) == 2

    run(scenario())


@pytest.mark.parametrize("refused_by_its_transport", [False, True])
def test_an_announcement_during_a_claim_in_flight_earns_exactly_one_more(refused_by_its_transport: bool) -> None:
    async def scenario() -> None:
        # The first claim's answer takes a while; every later one is prompt.
        async with World(wire=[Delay(3_000)]) as w:
            Heard(w.claims())
            await rest()
            assert len(w.claimed()) == 1

            # Two announcements land while it is in flight: one bit, not a counter.
            for motivation in ("highlighting", "commenting"):
                if refused_by_its_transport:
                    w.relay_refused()
                else:
                    w.announce(waiting(motivation))
            await pass_time(2.0)
            assert len(w.claimed()) == 1

            await pass_time(1.0)
            await rest()
            assert len(w.claimed()) == 2, "exactly one more"
            await pass_time(CLAIM_WAIT)
            assert len(w.claimed()) == 2, "then nothing until the next idle moment"

    run_still(scenario())


def test_a_refused_announcement_is_stamped_as_heard_and_wakes_an_idle_worker() -> None:
    async def scenario() -> None:
        async with World() as w:
            claims = w.claims(TAGGING)
            reading = asyncio.ensure_future(held(claims))
            await rest()
            assert len(w.claimed()) == 1, "the first claim, answered with nothing pending"
            assert claims.vitals().last_queued_event_at is None

            # No filter can be compared with what cannot be read.
            w.offer(running("job-1", params=tagging()))
            w.relay_refused()
            job = await soon(reading)
            assert len(w.claimed()) == 2, "it claims"
            assert claims.vitals().last_queued_event_at is not None, "it was received, and is stamped as heard"

            # It may have been of the job held, which is asked for.
            w.relay_refused()
            await rest()
            assert len(w.claimed()) == 2, "no claim while holding a job"
            assert w.sent("job:status-requested") == [{"jobId": "job-1"}]
            await finish(job)

    run(scenario())


def test_the_list_is_said_again_when_the_stream_opens_again() -> None:
    async def scenario() -> None:
        async with World() as w:
            Heard(w.claims())
            await rest()
            assert w.order() == ["job:register-workers", "job:claim"]

            w.transport.set_state("reconnecting")
            await rest()
            assert w.order() == ["job:register-workers", "job:claim"]
            w.transport.set_state("open")
            await rest()
            assert w.order() == ["job:register-workers", "job:claim"] * 2, "regaining it asks, once the list is answered"

    run(scenario())


def test_a_refusal_is_handed_out_with_its_code_and_nothing_pending_is_not_one() -> None:
    async def scenario() -> None:
        async with World() as w:
            claims = w.claims()
            w.refuse("job:claim", {"message": "the queue could not be read"})
            assert await refused(claims) == ClaimRefusal(code="bus.rejected", message="the queue could not be read"), (
                "one that states no code is a rejection"
            )
            await rest()
            assert len(w.claimed()) == 1, "it does not ask again by itself"

            # An empty queue is told to nobody.
            w.announce(waiting("highlighting"))
            await rest()
            w.offer(running("job-1", params=highlighting()))
            w.announce(waiting("highlighting"))
            job = await held(claims)
            assert len(w.claimed()) == 3, "the second said nothing"
            await finish(job)

    run(scenario())


def test_of_the_refusals_nobody_has_read_the_latest_are_kept_in_order_and_the_job_claimed_after_them_is_handed_out_after_them() -> None:
    beyond = 3
    unread = ERRORS_KEPT_FOR_FIRST_READER_COUNT + beyond

    async def scenario() -> None:
        async with World() as w:
            for serial in range(unread + 1):
                w.refuse("job:claim", {"message": f"refusal {serial}"})
            claims = w.claims()
            # The first read begins claiming, and is handed the first refusal.
            assert (await refused(claims)).message == "refusal 0"
            # Then nobody reads while each wake-up is refused.
            for _ in range(unread):
                w.announce(waiting("highlighting"))
                await rest()
            assert len(w.claimed()) == unread + 1
            w.offer(running("job-1", params=highlighting()))
            w.announce(waiting("highlighting"))
            await rest()

            handed = [(await refused(claims)).message for _ in range(ERRORS_KEPT_FOR_FIRST_READER_COUNT)]
            assert handed == [f"refusal {serial}" for serial in range(1 + beyond, unread + 1)]
            job = await held(claims)
            assert job.job_id == "job-1"
            await finish(job)

    run(scenario())


# WORKER-CONTRACT C7: a queue that does not know the worker is told of it again, and one that does not straight after that says why.
def test_a_queue_that_does_not_know_the_worker_is_told_again_and_a_second_time_is_a_refusal() -> None:
    unknown: JsonObject = {"message": "no such worker", "code": "not-registered"}

    async def scenario() -> None:
        async with World() as w:
            w.refuse("job:claim", unknown)
            w.offer(running("job-1", params=highlighting()))
            claims = w.claims()
            job = await held(claims)
            assert (len(w.listed()), len(w.claimed())) == (2, 2)

            w.refuse("job:claim", unknown, unknown)
            await finish(job)
            assert (await refused(claims)).code == "bus.not-registered"
            assert (len(w.listed()), len(w.claimed())) == (3, 4)

    run(scenario())


def without(job: JsonObject, *members: str) -> JsonObject:
    """`job` without `members`."""
    return {name: held for name, held in job.items() if name not in members}


NAMING_NO_JOB: Final[dict[str, JsonObject]] = {
    "nothing but its status": {"status": "running"},
    "no id": running("job-1", params=highlighting(), metadata={"id": None}),
    "a verb there is none of": running("job-1", "weave", params=highlighting()),
    "no params": without(running("job-1", params=highlighting()), "params"),
    "no attempt": without(running("job-1", params=highlighting()), "attempt"),
}
"""What a claim is answered with that is no job a worker could hold, by what is wrong with it."""


# WORKER-CONTRACT C9. A worker must not run what it cannot read, and must not stop claiming because of it.
@pytest.mark.parametrize("wrong", NAMING_NO_JOB)
def test_a_reply_that_names_no_job_is_refused_here_never_held_and_the_next_announcement_claims(wrong: str) -> None:
    async def scenario() -> None:
        async with World() as w:
            w.offer(NAMING_NO_JOB[wrong])
            claims = w.claims()
            assert (await refused(claims)).code is None, "a failure of this worker's own, under no bus code"

            w.offer(running("job-1", params=highlighting()))
            w.announce(waiting("highlighting"))
            job = await held(claims)
            assert len(w.claimed()) == 2, "the worker is not left with a claim in flight"
            await finish(job)

    run(scenario())


# WORKER-CONTRACT C10. The table's wait is ten seconds; a caller that must not wait it out states its own.
def test_a_claim_nobody_answers_is_given_up_after_its_timeout_reported_and_made_again() -> None:
    async def scenario() -> None:
        async with World(wire=[DropReply()]) as w:
            handed = Heard(w.client.job.claim(Worker(EVERYTHING), job_claim_timeout_ms=2_000))
            await rest()
            await pass_time(1.0)
            assert await handed.so_far() == []
            await pass_time(1.0)
            (refusal,) = await handed.so_far()
            assert isinstance(refusal, ClaimRefusal)
            assert refusal.code == "bus.timeout"

            w.offer(running("job-1", params=highlighting()))
            await pass_time(ASK_AGAIN - 1)
            assert len(w.claimed()) == 1
            await pass_time(1.0)
            await rest()
            assert len(w.claimed()) == 2, "after the wait before a client asks again"
            job = (await handed.so_far())[-1]
            assert not isinstance(job, ClaimRefusal)
            await finish(job)

    run_still(scenario())


def test_what_a_workers_stream_names_for_its_claims_is_the_announcements_and_the_replies_of_what_it_asks() -> None:
    asked = (JOB_REGISTER_WORKERS, JOB_CLAIM, JOB_SETTLE, JOB_STATUS_REQUESTED)
    awaited = {channel for operation in asked for channel in reply_channels_for(operation)}
    assert set(JOB_CLAIM_CHANNELS) == {JOB_ANNOUNCE.name, *awaited}


# A worker on such a stream would never be answered, woken or told of a stop, with nothing to show for it.
@pytest.mark.parametrize("unnamed", JOB_CLAIM_CHANNELS)
def test_a_stream_that_does_not_name_what_claiming_reads_cannot_carry_a_workers_claims(unnamed: str) -> None:
    async def scenario() -> None:
        async with World(channels=[channel for channel in WORKER if channel != unnamed]) as w:
            async with w.claims() as claims:
                with pytest.raises(BusRequestError) as refused_to_begin:
                    await anext(claims)
            assert refused_to_begin.value.code == "bus.unsubscribed"
            assert unnamed in refused_to_begin.value.message
            assert w.order() == []

    run(scenario())


# ── The held job ────────────────────────────────────────────────


def test_a_held_job_says_what_it_reached_and_its_end_by_its_job_and_its_attempt() -> None:
    async def scenario() -> None:
        async with World() as w:
            w.offer(running("job-1", metadata={"retryCount": 1}, params=highlighting(), attempt=2))
            job = await held(w.claims())
            assert isinstance(job, HeldMarkJob)

            await job.progress(JobProgress(percentage=40, message=None))
            await job.checkpoint(JobCheckpoint(completed_units=["Person"], unit_cursors={"Place": UnitCursor.model_validate(CURSOR)}))
            await soon(job.commit(RESOURCE, [made("ann-1")]))
            # A member given as `None` is one not given.
            await soon(job.complete(MarkJobDone(found=9, errors=None)))

            assert w.said() == [
                ("job:report-progress", {"jobId": "job-1", "attempt": 2, "progress": {"percentage": 40}}),
                (
                    "job:checkpoint",
                    {"jobId": "job-1", "attempt": 2, "completedUnits": ["Person"], "unitCursors": {"Place": CURSOR}},
                ),
                ("job:settle", settled("job-1", "completed", attempt=2, result={"found": 9})),
            ]

    run(scenario())


# WORKER-CONTRACT R1: what a `yield` job makes its resource from stands beside the job in the claim's answer.
def test_a_yield_job_is_held_with_the_context_that_came_beside_it() -> None:
    context = gathered({"kind": "annotation", "annotation": annotation("ann-7"), "sourceResource": described("res-1")})

    async def scenario() -> None:
        async with World() as w:
            w.offered.append({"job": running("job-1", "yield", params=generation()), "context": context})
            job = await held(w.claims())
            assert isinstance(job, HeldYieldJob)
            assert job.job_type == "yield"
            assert written(job.params)["context"] == context
            assert job.description.yields == "resource"
            assert written(job.description.context) == context

            await soon(job.commit(RESOURCE, [made("ann-1")]))
            assert [commit["jobId"] for commit in w.sent("mark:commit")] == ["job-1"], "it commits as a `mark` job does"
            await soon(job.complete(YieldJobDone(truncated=False, citations=2, citations_dropped=1)))
            assert w.sent("job:settle") == [
                settled("job-1", "completed", result={"truncated": False, "citations": 2, "citationsDropped": 1})
            ]

    run(scenario())


# WORKER-CONTRACT R3.
def test_a_job_whose_params_are_not_its_job_types_is_failed_at_once_and_never_handed_out() -> None:
    async def scenario() -> None:
        async with World() as w:
            context = gathered({"kind": "resource", "resource": described("res-1")})
            w.offered.append({"job": running("job-1", "yield", params=without(generation(), "title")), "context": context})
            w.offer(
                running("job-2", params=malformed()),
                # The queue gives what it is made from, or it cannot be made.
                running("job-3", "yield", params=generation()),
                running("job-4", params=highlighting()),
            )
            job = await held(w.claims())

            assert job.job_id == "job-4"
            assert len(w.claimed()) == 4, "it goes on claiming after each"
            errors = {
                "job-1": "the params of a `yield` job are not `YieldJobParams`'s: it has no `title`",
                "job-2": "the params of a `mark` job are not `MarkJobParams`'s: its `density` is malformed",
                "job-3": "the params of a `yield` job are not `YieldJobParams`'s: it has no `context`",
            }
            assert w.sent("job:settle") == [
                settled(job_id, "failed", error=error, failureClass="deterministic") for job_id, error in errors.items()
            ]
            await finish(job)

    run(scenario())


# WORKER-CONTRACT L8.
def test_each_call_of_a_held_job_says_the_instrument_it_was_given_and_the_job_keeps_none() -> None:
    async def scenario() -> None:
        async with World() as w:
            w.offer(*(running(f"job-{serial}", params=highlighting()) for serial in range(1, 6)))
            claims = w.claims()

            job = await held(claims)
            await job.progress(JobProgress(percentage=40))
            await job.checkpoint(JobCheckpoint(completed_units=["Person"]))
            given: list[list[Instrument] | None] = [used("a"), None, []]
            for serial, instrument in enumerate(given):
                await soon(job.commit(RESOURCE, [made(f"ann-{serial}")], instrument))
            await finish(job)

            job = await held(claims)
            assert isinstance(job, HeldMarkJob)
            await soon(job.complete(MarkJobDone(found=0), used("b")))
            await soon((await held(claims)).fail("the model timed out", instrument=used("c")))
            await soon((await held(claims)).release(instrument=used("d")))
            # What the SDK says of itself says nothing of what the worker's calls were done with.
            async with await held(claims) as job:
                await soon(job.commit(RESOURCE, [made("ann-3")], used("e")))
            await rest()

            said = [
                (frame.channel, frame.payload.get("instrument", "none said"))
                for frame in w.transport.emitted
                if frame.channel in (*OF_A_JOB, "mark:commit")
            ]
            assert said == [
                ("job:report-progress", "none said"),
                ("job:checkpoint", "none said"),
                ("mark:commit", [{"name": "a"}]),
                ("mark:commit", "none said"),
                ("mark:commit", []),
                ("job:settle", "none said"),
                ("job:settle", [{"name": "b"}]),
                ("job:settle", [{"name": "c"}]),
                ("job:settle", [{"name": "d"}]),
                ("mark:commit", [{"name": "e"}]),
                ("job:settle", "none said"),
            ]

    run(scenario())


def test_a_failure_and_a_release_say_what_was_reached() -> None:
    async def scenario() -> None:
        async with World() as w:
            w.offer(running("job-1", params=highlighting()), running("job-2", params=highlighting()))
            claims = w.claims()
            withheld = JobFailure(completed_units=["Person"], failure_class="withheld")
            await soon((await held(claims)).fail("the answer was withheld", withheld))
            await soon((await held(claims)).release(JobReached(completed_units=["Person"])))
            assert w.sent("job:settle") == [
                settled("job-1", "failed", error="the answer was withheld", failureClass="withheld", completedUnits=["Person"]),
                settled("job-2", "released", completedUnits=["Person"]),
            ]

    run(scenario())


# WORKER-CONTRACT L4: an error is cut to the longest its schema allows, by whole characters.
def test_an_error_longer_than_its_schema_allows_is_cut_to_its_longest() -> None:
    longest = 2000

    async def scenario() -> None:
        async with World() as w:
            w.offer(running("job-1", params=highlighting()))
            await soon((await held(w.claims())).fail("é" * (longest + 1)))
            assert w.sent("job:settle")[0]["error"] == "é" * longest

    run(scenario())


# WORKER-CONTRACT L5: work that is done is not lost because nobody could write that it is.
def test_an_end_is_said_until_it_is_answered_and_the_job_is_held_until_then() -> None:
    async def scenario() -> None:
        # The claim is answered, and the first saying of the end is not; the second finds nobody; the third is answered.
        async with World(wire=[Deliver(), DropReply()]) as w:
            w.offer(running("job-1", params=highlighting()))
            claims = w.claims()
            job = await held(claims)
            ending = asyncio.ensure_future(finish(job))
            await rest()
            w.refuse("job:settle", NOBODY_ANSWERS)
            w.announce(waiting("highlighting"))
            await pass_time(CLAIM_WAIT + 2 * ASK_AGAIN - 1)
            assert len(w.sent("job:settle")) == 2
            assert not ending.done()
            assert len(w.claimed()) == 1, "it holds the job still"
            assert claims.vitals().active_job is not None

            await pass_time(1.0)
            assert (await soon(ending)).accepted
            assert w.sent("job:settle") == [settled("job-1", "completed", result={"found": 0})] * 3
            await rest()
            assert claims.vitals().active_job is None
            assert len(w.claimed()) == 2

    run_still(scenario())


# WORKER-CONTRACT L6: an end the queue refuses as it was said is said once more as a failure with an error alone.
def test_an_end_the_queue_refuses_is_said_once_more_as_a_failure_with_an_error_alone() -> None:
    async def scenario() -> None:
        async with World() as w:
            w.offer(running("job-1", params=highlighting()), running("job-2", params=highlighting()))
            claims = w.claims()

            job = await held(claims)
            assert isinstance(job, HeldMarkJob)
            w.refuse("job:settle", {"message": "no such category"})
            with pytest.raises(BusRequestError, match="no such category") as refusal:
                await soon(job.complete(MarkJobDone(found=9), used("a")))
            assert refusal.value.code == "bus.rejected"

            # One that has an error of its own keeps it.
            job = await held(claims)
            w.refuse("job:settle", {"message": "no such unit"})
            with pytest.raises(BusRequestError, match="no such unit"):
                await soon(job.fail("kaboom", JobFailure(completed_units=["Nobody"], failure_class="transient"), used("a")))

            assert w.sent("job:settle") == [
                settled("job-1", "completed", result={"found": 9}, instrument=[{"name": "a"}]),
                settled("job-1", "failed", error="no such category"),
                settled("job-2", "failed", error="kaboom", completedUnits=["Nobody"], failureClass="transient", instrument=[{"name": "a"}]),
                settled("job-2", "failed", error="kaboom"),
            ]
            await rest()
            assert len(w.claimed()) == 3, "each attempt is over"

    run(scenario())


@pytest.mark.parametrize(
    ("refusals", "code"),
    [
        ([{"message": "no such job", "code": "not-found"}], "bus.not-found"),
        ([{"message": "no such category"}, {"message": "not for you", "code": "forbidden"}], "bus.rejected"),
    ],
    ids=["a job the queue does not have", "an end refused twice"],
)
def test_an_end_that_cannot_be_written_is_said_no_more_and_the_worker_goes_on(refusals: list[JsonObject], code: RequestFailureCode) -> None:
    async def scenario() -> None:
        async with World() as w:
            w.offer(running("job-1", params=highlighting()))
            job = await held(w.claims())
            w.refuse("job:settle", *refusals)
            with pytest.raises(BusRequestError) as refusal:
                await finish(job)
            assert refusal.value.code == code
            await rest()
            assert (len(w.sent("job:settle")), len(w.claimed())) == (len(refusals), 2)

    run(scenario())


def stands(revision: int, **more: JsonValue) -> JsonObject:
    """How the queue says the job a worker holds stands at `revision`."""
    return running("job-1", metadata={"revision": revision}, params=highlighting(), **more)


SIGNALS: Final[dict[str, JsonObject]] = {
    "a stop was asked for": {"jobId": "job-1", "job": stands(4, cancelRequested=STOP_ASKED)},
    "it runs in another attempt": {"jobId": "job-1", "job": stands(4, attempt=2)},
    "its attempt is over": {"jobId": "job-1", "job": ended(stands(4), {"outcome": "failed", "error": "it took too long"})},
    "it is gone": {"jobId": "job-1"},
}
"""What is announced of a job that its worker is to stop working on, by what it says."""


# WORKER-CONTRACT X2, X3, X4.
@pytest.mark.parametrize("says", SIGNALS)
def test_the_work_is_signalled_when_a_stop_is_asked_for_or_its_attempt_is_over(says: str) -> None:
    async def scenario() -> None:
        async with World() as w:
            w.offer(running("job-1", params=highlighting()))
            job = await held(w.claims())

            # Another job's stop, a report of its own, and a copy older than one that was heard already.
            w.announce(running("job-7", metadata={"revision": 4}, params=highlighting(), cancelRequested=STOP_ASKED))
            w.announce(stands(3, progress={"percentage": 5}))
            w.announce(stands(3, cancelRequested=STOP_ASKED))
            await rest()
            assert now(job.cancelled) is False

            w.relay(SIGNALS[says])
            await rest()
            assert now(job.cancelled) is True
            assert not job.settled, "the worker ends it, once its work has stopped"
            await soon(job.release())

    run(scenario())


def test_a_job_that_was_asked_to_stop_before_it_was_claimed_is_handed_out_signalled() -> None:
    async def scenario() -> None:
        async with World() as w:
            w.offer(running("job-1", params=highlighting(), cancelRequested=STOP_ASKED))
            job = await held(w.claims())
            assert now(job.cancelled) is True
            await soon(job.release())

    run(scenario())


# WORKER-CONTRACT X1: a worker that may have missed an announcement asks how its job stands.
def test_a_worker_whose_stream_opens_again_asks_how_the_job_it_holds_stands() -> None:
    async def scenario() -> None:
        async with World() as w:
            w.offer(running("job-1", params=highlighting()))
            job = await held(w.claims())

            w.transport.set_state("reconnecting")
            await rest()
            w.held["job-1"] = stands(4, cancelRequested=STOP_ASKED, worker=w.claimed()[0]["worker"])
            w.transport.set_state("open")
            await rest()

            assert w.sent("job:status-requested") == [{"jobId": "job-1"}]
            assert now(job.cancelled) is True
            await soon(job.release())

    run(scenario())


def test_how_a_held_job_stands_is_asked_again_after_the_clients_wait_and_not_before_when_nobody_answered() -> None:
    async def scenario() -> None:
        async with World() as w:
            w.offer(running("job-1", params=highlighting()))
            job = await held(w.claims())
            w.refuse("job:status-requested", NOBODY_ANSWERS)
            w.relay_refused()
            await rest()
            w.held["job-1"] = stands(4, cancelRequested=STOP_ASKED, worker=w.claimed()[0]["worker"])
            await pass_time(ASK_AGAIN - 1)
            assert len(w.sent("job:status-requested")) == 1
            assert now(job.cancelled) is False

            await pass_time(1.0)
            await rest()
            assert len(w.sent("job:status-requested")) == 2
            assert now(job.cancelled) is True
            await soon(job.release())

    run_still(scenario())


def test_the_work_is_signalled_when_the_queue_asked_how_its_job_stands_has_no_such_job() -> None:
    async def scenario() -> None:
        async with World() as w:
            w.offer(running("job-1", params=highlighting()))
            job = await held(w.claims())
            w.refuse("job:status-requested", {"message": "No such job", "code": "not-found"})
            # An announcement of the job that cannot be read as one says that it changed, and not how.
            w.relay({"jobId": "job-1", "job": {"status": "running"}})
            await rest()
            assert w.sent("job:status-requested") == [{"jobId": "job-1"}]
            assert now(job.cancelled) is True
            await soon(job.release())

    run(scenario())


def test_an_end_does_not_wait_for_the_answer_to_how_its_job_stands() -> None:
    async def scenario() -> None:
        # The claim is answered at once, and how the job stands is not answered at all.
        async with World(wire=[Deliver(), DropReply()]) as w:
            w.offer(running("job-1", params=highlighting()))
            job = await held(w.claims())
            w.relay_refused()
            await rest()
            assert len(w.sent("job:status-requested")) == 1
            assert (await finish(job)).accepted
            await rest()
            assert len(w.claimed()) == 2, "the worker goes on"
            await pass_time(CLAIM_WAIT + ASK_AGAIN)
            assert len(w.sent("job:status-requested")) == 1, "nothing more is asked of a job that ended"

    run_still(scenario())


# A job left is a job nobody will end. It is failed, of no class, and the job's budget says whether it is tried again.
def test_a_block_left_with_its_job_unsettled_fails_the_job_and_the_worker_claims_again() -> None:
    async def scenario() -> None:
        async with World() as w:
            w.offer(running("job-1", params=highlighting()), running("job-2", params=highlighting()))
            claims = w.claims()

            async with await held(claims) as job:
                pass
            assert job.settled

            async def breaking() -> None:
                async with await held(claims):
                    raise RuntimeError("the work broke")

            with pytest.raises(RuntimeError, match="the work broke"):
                await breaking()
            await rest()

            let_go = "The worker let go of the job without settling it"
            assert w.sent("job:settle") == [settled(job_id, "failed", error=let_go) for job_id in ("job-1", "job-2")]
            assert len(w.claimed()) == 3

    run(scenario())


def test_a_job_that_was_ended_says_nothing_more_and_cannot_be_ended_again() -> None:
    async def scenario() -> None:
        async with World() as w:
            w.offer(running("job-1", params=highlighting()))
            async with await held(w.claims()) as job:
                await finish(job)
                assert job.settled
                for again in (finish(job), job.fail("kaboom"), job.release(), job.progress(JobProgress(percentage=100))):
                    with pytest.raises(TransportError, match="Job job-1 is already settled"):
                        await again
            await rest()
            assert [channel for channel, _ in w.said()] == ["job:settle"], "one end, and none after it"

    run(scenario())


def test_an_end_whose_caller_waits_no_longer_is_said_all_the_same() -> None:
    async def scenario() -> None:
        async with World() as w:
            w.offer(running("job-1", params=highlighting()))
            job = await held(w.claims())
            w.refuse("job:settle", NOBODY_ANSWERS)
            ending = asyncio.ensure_future(finish(job))
            await rest()
            ending.cancel()
            await pass_time(ASK_AGAIN)
            await rest()
            assert w.sent("job:settle") == [settled("job-1", "completed", result={"found": 0})] * 2
            assert len(w.claimed()) == 2

    run_still(scenario())


# ── A worker that stops ─────────────────────────────────────────


# WORKER-CONTRACT Q1.
def test_a_worker_that_stops_is_listed_as_taking_none_and_gives_back_the_job_it_holds() -> None:
    async def scenario() -> None:
        async with World() as w:
            w.offer(running("job-1", params=highlighting()), running("job-2", params=highlighting()))
            async with w.claims(HIGHLIGHTING) as claims:
                job = await held(claims)

            _, last = w.listed()
            # It is listed without the id it claims by.
            assert (last["number"], last["workers"]) == (
                2,
                [{"accepts": [{"jobType": "mark", "params": {"motivation": "highlighting"}}]}],
            )
            assert w.sent("job:settle") == [settled("job-1", "released")]
            await over(claims)
            # The work went on, and learns that its attempt is over.
            with pytest.raises(TransportError, match="already settled"):
                await job.fail("too late")
            await rest()
            assert (len(w.sent("job:settle")), len(w.claimed())) == (1, 1)

    run(scenario())


def test_one_of_two_workers_that_stops_gives_back_the_job_it_holds_and_the_other_works_on() -> None:
    async def scenario() -> None:
        async with World() as w:
            w.offer(*(running(job_id, params=highlighting()) for job_id in ("job-1", "job-2")))
            first, second = w.claims(), w.claims()
            stops, stays = await held(first), await held(second)
            await soon(first.aclose())
            assert w.sent("job:settle") == [settled(stops.job_id, "released")]
            assert (await finish(stays)).accepted

    run(scenario())


def test_a_stop_nobody_answers_is_over_after_as_long_as_a_claim_waits_and_the_job_stays_its_workers() -> None:
    async def scenario() -> None:
        # The claim is answered, and the list that says the worker takes no more is not.
        async with World(wire=[Deliver(), DropReply()]) as w:
            w.offer(running("job-1", params=highlighting()))
            claims = w.claims()
            job = await held(claims)
            stopping = await begun(claims.aclose())
            await pass_time(CLAIM_WAIT - 1)
            assert not stopping.done()
            await pass_time(1.0)
            await soon(stopping)
            assert w.sent("job:settle") == [], "what the queue has of it is not known"
            assert not job.settled

    run_still(scenario())


def test_an_end_nobody_answers_is_said_once_more_when_its_worker_stops_and_no_time_is_waited() -> None:
    async def scenario() -> None:
        async with World() as w:
            w.offer(running("job-1", params=highlighting()))
            claims = w.claims()
            job = await held(claims)
            w.refuse("job:settle", NOBODY_ANSWERS, NOBODY_ANSWERS)
            ending = await begun(finish(job))
            await rest()
            assert len(w.sent("job:settle")) == 1
            await soon(claims.aclose())
            assert w.sent("job:settle") == [settled("job-1", "completed", result={"found": 0})] * 2
            with pytest.raises(BusRequestError) as unanswered:
                await soon(ending)
            assert unanswered.value.code == "bus.closed"

    run_still(scenario())


@pytest.mark.parametrize("read_first", [True, False])
def test_the_claims_of_a_client_whose_stream_has_ended_are_over(read_first: bool) -> None:
    async def scenario() -> None:
        async with World() as w:
            claims = w.claims()
            if read_first:
                reading = await begun(over(claims))
                await rest()
                assert not reading.done()
                await w.transport.close()
                await soon(reading)
            else:
                await w.transport.close()
                await over(claims)

    run(scenario())


def test_the_claims_of_a_closed_client_are_over_and_say_nothing() -> None:
    async def scenario() -> None:
        async with World() as w:
            await w.client.close()
            await over(w.claims())
            assert w.order() == []

    run(scenario())


def test_a_worker_that_was_never_asked_for_a_job_stops_without_a_word() -> None:
    async def scenario() -> None:
        async with World() as w:
            async with w.claims() as claims:
                pass
            await over(claims)
            assert w.order() == []

    run(scenario())


def test_a_worker_that_stops_while_it_claims_gives_back_what_it_was_given() -> None:
    async def scenario() -> None:
        async with World(wire=[Delay(3_000)]) as w:
            w.offer(running("job-1", params=highlighting()))
            claims = w.claims()
            handed = Heard(claims)
            await rest()
            assert len(w.claimed()) == 1
            await soon(claims.aclose())
            assert w.sent("job:settle") == [settled("job-1", "released")]
            await pass_time(CLAIM_WAIT)
            assert await handed.ended() == [], "and nobody is handed the job"
            assert len(w.sent("job:settle")) == 1

    run_still(scenario())


@pytest.mark.parametrize("after", range(12))
def test_a_worker_stopped_at_any_moment_around_its_claims_answer_gives_the_job_back_once(after: int) -> None:
    async def scenario() -> None:
        async with World() as w:
            w.offer(running("job-1", params=highlighting()))
            claims = w.claims()
            handed = Heard(claims)
            await until(lambda: len(w.claimed()) == 1)
            await turns(after)
            await soon(claims.aclose())
            await handed.ended()
            assert w.sent("job:settle") == [settled("job-1", "released")]
            assert w.held == {}

    run(scenario())


def test_a_job_nobody_has_read_is_given_back_when_its_worker_stops_and_is_not_handed_out() -> None:
    async def scenario() -> None:
        async with World() as w:
            w.refuse("job:claim", {"message": "the queue could not be read"})
            claims = w.claims()
            await refused(claims)
            w.offer(running("job-1", params=highlighting()))
            w.announce(waiting("highlighting"))
            await rest()
            assert list(w.held) == ["job-1"]

            await soon(claims.aclose())
            assert w.sent("job:settle") == [settled("job-1", "released")]
            await over(claims)

    run(scenario())


def test_a_worker_that_stops_waits_for_the_end_that_is_being_said() -> None:
    async def scenario() -> None:
        # The claim is answered at once, and the end after a while.
        async with World(wire=[Deliver(), Delay(3_000)]) as w:
            w.offer(running("job-1", params=highlighting()))
            claims = w.claims()
            ending = asyncio.ensure_future(finish(await held(claims)))
            await rest()
            stopping = asyncio.ensure_future(claims.aclose())
            await pass_time(2.0)
            assert not stopping.done()
            await pass_time(1.0)
            await soon(stopping)
            assert isinstance((await soon(ending)).job, JobComplete)
            assert len(w.sent("job:settle")) == 1

    run_still(scenario())


# WORKER-CONTRACT L7: the job in hand is its worker's, and not its client's.
def test_an_end_a_closed_client_could_not_say_is_said_by_the_next_the_worker_is_given_to() -> None:
    async def scenario() -> None:
        worker = Worker(EVERYTHING)
        async with World() as first:
            first.offer(running("job-1", params=highlighting()))
            claims = first.client.job.claim(worker)
            job = await held(claims)
            assert isinstance(job, HeldMarkJob)
            first.refuse("job:settle", NOBODY_ANSWERS)
            ending = asyncio.ensure_future(job.complete(MarkJobDone(found=9)))
            await rest()
            await first.client.close()
            with pytest.raises(BusRequestError) as unanswered:
                await soon(ending)
            assert unanswered.value.code == "bus.closed"
            await over(claims)

        async with World() as second:
            second.held["job-1"] = running("job-1", params=highlighting(), worker=worker.id)
            second.offer(running("job-2", params=highlighting()))
            job = await held(second.client.job.claim(worker))
            assert job.job_id == "job-2"
            assert second.order() == ["job:register-workers", "job:settle", "job:claim"]
            assert second.sent("job:settle") == [settled("job-1", "completed", result={"found": 9})]
            await finish(job)

    run(scenario())


def test_an_end_given_while_its_worker_has_no_client_is_said_by_the_next() -> None:
    async def scenario() -> None:
        worker = Worker(EVERYTHING)
        async with World() as first:
            first.offer(running("job-1", params=highlighting()))
            job = await held(first.client.job.claim(worker))
        with pytest.raises(BusRequestError) as unsaid:
            await finish(job)
        assert unsaid.value.code == "bus.closed"
        assert job.settled

        async with World() as second:
            second.held["job-1"] = running("job-1", params=highlighting(), worker=worker.id)
            Heard(second.client.job.claim(worker))
            await rest()
            assert second.order() == ["job:register-workers", "job:settle", "job:claim"]
            assert second.sent("job:settle") == [settled("job-1", "completed", result={"found": 0})]

    run(scenario())


def test_a_job_held_while_its_worker_has_no_client_is_worked_on_and_ended_at_the_next() -> None:
    async def scenario() -> None:
        worker = Worker(EVERYTHING)
        async with World() as first:
            first.offer(running("job-1", params=highlighting()))
            job = await held(first.client.job.claim(worker))
            assert isinstance(job, HeldMarkJob)
        # Nobody can say anything of it, and the job is held all the same.
        for saying in (job.progress(JobProgress(percentage=5)), job.commit(RESOURCE, [made("ann-1")])):
            with pytest.raises(BusRequestError) as unsaid:
                await soon(saying)
            assert unsaid.value.code == "bus.closed"
        assert not job.settled

        async with World() as second:
            second.held["job-1"] = running("job-1", params=highlighting(), worker=worker.id)
            Heard(second.client.job.claim(worker))
            await rest()
            assert second.claimed() == [], "it holds a job"
            assert second.sent("job:status-requested") == [{"jobId": "job-1"}], "what happened to it meanwhile is not known"
            await soon(job.commit(RESOURCE, [made("ann-1")]))
            assert (await soon(job.complete(MarkJobDone(found=1)))).accepted
            await rest()
            assert len(second.claimed()) == 1

    run(scenario())


def test_a_worker_given_to_another_client_is_taken_from_the_first_whose_claims_end() -> None:
    async def scenario() -> None:
        worker = Worker(EVERYTHING)
        async with World() as first, World() as second:
            claims = first.client.job.claim(worker)
            handed = Heard(claims)
            await rest()
            Heard(second.client.job.claim(worker))
            assert await handed.ended() == []
            await rest()
            assert second.order() == ["job:register-workers", "job:claim"]

            first.announce(waiting("highlighting"))
            await rest()
            assert first.order() == ["job:register-workers", "job:claim"], "nothing more is said by the first"

    run(scenario())


# ── A held job commits for itself (WORKER-CONTRACT A1, A4, A5, L9) ──


@asynccontextmanager
async def holding(
    w: World, *, timeout_ms: int = MARK_COMMIT_TIMEOUT_MS, again_ms: int = MARK_COMMIT_AGAIN_MS
) -> AsyncGenerator[tuple[Claims, HeldJob]]:
    """The claims of a worker of `w`, and `job-1`, which it holds. Leaving the block ends the world."""
    async with w:
        w.offer(running("job-1", params=highlighting()))
        claims = w.client.job.claim(Worker(EVERYTHING), mark_commit_timeout_ms=timeout_ms, mark_commit_again_ms=again_ms)
        yield claims, await held(claims)


async def begun[T](said: Coroutine[object, object, T]) -> asyncio.Task[T]:
    """A commit or an end, begun: its first sending is out, and an answer the wire neither delays nor drops has come."""
    saying = asyncio.create_task(said)
    await turns()
    return saying


async def came_of(committing: asyncio.Task[None]) -> RequestFailureCode | None:
    """What a commit that is over by now ended with: the code it failed with, or nothing when it was established."""
    await turns()
    assert committing.done(), "the commit still waits"
    failed = committing.exception()
    if failed is None:
        return None
    assert isinstance(failed, BusRequestError | TransportError), failed
    return failed.code


def test_what_a_workers_stream_names_for_its_commits_is_the_replies_of_a_commit() -> None:
    assert reply_channels_for(MARK_COMMIT) == JOB_COMMIT_CHANNELS


def test_a_stream_that_does_not_name_what_a_commit_awaits_carries_a_workers_claims_and_none_of_its_commits() -> None:
    async def scenario() -> None:
        # A worker that never commits names nothing more, and claims as any other.
        w = World(channels=JOB_CLAIM_CHANNELS)
        async with holding(w) as (_, job):
            assert await came_of(await begun(job.commit(RESOURCE, [made("ann-1")]))) == "bus.unsubscribed"
            assert w.sent("mark:commit") == []

    run_still(scenario())


def test_a_commit_cites_the_job_and_its_attempt_and_is_established_when_the_record_acknowledges_it_and_not_before() -> None:
    async def scenario() -> None:
        # The acknowledgement takes half a minute to arrive: inside the wait of the commit's first sending.
        w = World(wire=[Deliver(), Delay(30_000)])
        async with holding(w) as (_, job):
            # A job commits on more than one resource: here, on one that is not its own.
            committing = await begun(job.commit(ResourceId("res-new"), [made("ann-1"), made("ann-2")]))
            await pass_time(29.0)
            assert w.sent("mark:commit") == [
                {
                    "resourceId": "res-new",
                    "annotations": [annotation("ann-1"), annotation("ann-2")],
                    "jobId": "job-1",
                    "attempt": 1,
                }
            ]
            (commit,) = w.requested("mark:commit")
            assert commit.correlation_id is not None, "a request, answered at its correlation id"
            assert not committing.done(), "the gateway taking the message says nothing of the record"

            await pass_time(1.0)
            assert await came_of(committing) is None
            assert len(w.requested("mark:commit")) == 1
            assert w.said() == [], "a commit says nothing of the job"
            await finish(job)

    run_still(scenario())


def test_a_batch_of_no_annotations_is_no_commit() -> None:
    async def scenario() -> None:
        w = World()
        async with holding(w) as (_, job):
            assert await came_of(await begun(job.commit(RESOURCE, []))) is None
            assert w.requested("mark:commit") == []

    run_still(scenario())


def test_a_commit_the_record_refuses_raises_the_records_reason_at_once_and_is_not_sent_again() -> None:
    async def scenario() -> None:
        w = World()
        w.refuse("mark:commit", {"message": "the record could not append"})
        async with holding(w) as (_, job):
            with pytest.raises(BusRequestError) as refusal:
                await soon(job.commit(RESOURCE, [made("ann-1")]))
            assert (refusal.value.code, refusal.value.message) == ("bus.rejected", "the record could not append")
            await pass_time(2 * COMMIT_WAIT)
            assert len(w.requested("mark:commit")) == 1, "the record has answered"

    run_still(scenario())


def test_a_commit_nobody_answers_is_sent_again_at_once_as_a_request_of_its_own() -> None:
    async def scenario() -> None:
        w = World(wire=[Deliver(), DropReply()])
        async with holding(w) as (_, job):
            committing = await begun(job.commit(ResourceId("res-new"), [made("ann-1"), made("ann-2")], used("a model")))
            await pass_time(COMMIT_WAIT - 1)
            assert len(w.requested("mark:commit")) == 1, "nothing is sent while the answer may still come"
            await pass_time(1)
            assert await came_of(committing) is None

            first, second = w.requested("mark:commit")
            assert first.payload == {
                "resourceId": "res-new",
                "annotations": [annotation("ann-1"), annotation("ann-2")],
                "jobId": "job-1",
                "attempt": 1,
                "instrument": [{"name": "a model"}],
            }
            assert second.payload == first.payload
            assert None not in (first.correlation_id, second.correlation_id)
            assert first.correlation_id != second.correlation_id

    run_still(scenario())


def test_a_commit_nobody_ever_answers_fails_as_its_second_sending_did() -> None:
    async def scenario() -> None:
        w = World(wire=[Deliver(), DropReply(), DropReply()])
        async with holding(w) as (_, job):
            committing = await begun(job.commit(RESOURCE, [made("ann-1")]))
            await pass_time(2 * COMMIT_WAIT - 1)
            assert len(w.requested("mark:commit")) == 2
            assert not committing.done(), "the second is waited for as long as the first"
            await pass_time(1)
            assert await came_of(committing) == "bus.timeout"
            await pass_time(COMMIT_WAIT)
            assert len(w.requested("mark:commit")) == 2
            assert w.transport.pending_replies == []

    run_still(scenario())


# An answer that cannot be read is no yes, and no refusal either.
@pytest.mark.parametrize(("unread", "outcome"), [(1, None), (2, "error")])
def test_a_commit_answered_with_what_cannot_be_read_is_sent_again_once(unread: int, outcome: RequestFailureCode | None) -> None:
    async def scenario() -> None:
        w = World()
        unreadable: JsonObject = {"stored": "every one of them"}
        w.transport.queue_reply("mark:commit", [unreadable] * unread)
        async with holding(w) as (_, job):
            committing = await begun(job.commit(RESOURCE, [made("ann-1")]))
            await pass_time(COMMIT_AGAIN - 1)
            assert len(w.requested("mark:commit")) == 1
            assert not committing.done()
            await pass_time(1)
            assert await came_of(committing) == outcome
            await pass_time(2 * COMMIT_WAIT)
            assert len(w.requested("mark:commit")) == 2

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
        w = World(not_taken={"mark:commit": failing})
        async with holding(w) as (_, job):
            committing = await begun(job.commit(RESOURCE, [made("ann-1")]))
            await pass_time(2 * COMMIT_WAIT)
            code = failing("").code
            assert await came_of(committing) == code
            assert len(w.requested("mark:commit")) == sendings_of(code)

    run_still(scenario())


def test_a_commit_is_over_when_its_next_sending_would_begin_as_its_time_ends() -> None:
    async def scenario() -> None:
        w = World()
        w.refuse("mark:commit", *[NOBODY_ANSWERS] * (SENDINGS + 1))
        async with holding(w) as (_, job):
            committing = await begun(job.commit(RESOURCE, [made("ann-1")]))
            await pass_time(2 * COMMIT_WAIT - COMMIT_AGAIN - 1)
            assert len(w.requested("mark:commit")) == SENDINGS - 1
            assert not committing.done()
            await pass_time(1)
            assert await came_of(committing) == "bus.peer-unavailable", "it does not wait out the time it has no use for"
            assert len(w.requested("mark:commit")) == SENDINGS

    run_still(scenario())


def test_a_wait_that_runs_past_its_commits_time_is_followed_by_no_sending() -> None:
    async def scenario() -> None:
        w = World()
        w.refuse("mark:commit", NOBODY_ANSWERS)
        async with holding(w) as (_, job):
            committing = await begun(job.commit(RESOURCE, [made("ann-1")]))
            # In one step, as on a machine that slept through the wait.
            still_loop().move(2 * COMMIT_WAIT)
            assert await came_of(committing) == "bus.peer-unavailable", "it fails as its last sending did"
            assert len(w.requested("mark:commit")) == 1

    run_still(scenario())


def test_a_sending_waits_no_longer_than_what_is_left_of_its_commits_time_and_is_the_last() -> None:
    async def scenario() -> None:
        w = World(wire=[Deliver(), Deliver(), DropReply()])
        w.refuse("mark:commit", NOBODY_ANSWERS)
        async with holding(w, timeout_ms=1_000, again_ms=1_500) as (_, job):
            committing = await begun(job.commit(RESOURCE, [made("ann-1")]))
            # Sent again at 1.5 of its 2 seconds, and given the half that is left.
            await pass_time(1.75, step=0.25)
            assert len(w.requested("mark:commit")) == 2
            assert not committing.done()
            await pass_time(0.25)
            assert await came_of(committing) == "bus.timeout"
            await pass_time(2.0, step=0.25)
            assert len(w.requested("mark:commit")) == 2

    run_still(scenario())


def test_a_commit_sends_the_batch_it_was_called_with_whatever_its_caller_does_with_the_list_since() -> None:
    async def scenario() -> None:
        w = World(wire=[Deliver(), DropReply()])
        async with holding(w) as (_, job):
            batch = [made("ann-1"), made("ann-2")]
            commit = job.commit(RESOURCE, batch)
            batch.clear()
            committing = await begun(commit)
            batch.append(made("ann-3"))
            await pass_time(COMMIT_WAIT)
            assert await came_of(committing) is None
            sent = [annotation("ann-1"), annotation("ann-2")]
            assert [commit["annotations"] for commit in w.sent("mark:commit")] == [sent, sent]

    run_still(scenario())


WAITS: Final[dict[str, FaultAction]] = {"for an answer": DropReply(), "between two sendings": Deliver()}
"""What a commit is waiting for, by what the wire does to the refusal its first sending is answered with: loses it, or delivers it."""


async def let_go(job: HeldJob) -> None:
    """Leave `job`'s block with the job unsettled."""
    async with job:
        pass


ENDINGS: Final[dict[str, tuple[str, Callable[[Claims, HeldJob], Awaitable[object]]]]] = {
    "completed": ("completed", lambda _, job: finish(job)),
    "failed": ("failed", lambda _, job: job.fail("the model timed out")),
    "released": ("released", lambda _, job: job.release()),
    "let go of": ("failed", lambda _, job: let_go(job)),
    "stopped with its worker": ("released", lambda claims, _: claims.aclose()),
}
"""Each way an attempt ends here: the outcome its worker says, and what is done."""


# WORKER-CONTRACT L9.
@pytest.mark.parametrize("waits", WAITS)
@pytest.mark.parametrize("ending", ENDINGS)
def test_an_attempt_that_ends_waits_for_none_of_its_commits_and_each_fails_at_once_as_closed(ending: str, waits: str) -> None:
    outcome, end = ENDINGS[ending]
    wire = WAITS[waits]

    async def scenario() -> None:
        # The claim, and the first sending of each of two commits.
        w = World(wire=[Deliver(), wire, wire])
        w.refuse("mark:commit", NOBODY_ANSWERS, NOBODY_ANSWERS)
        async with holding(w) as (claims, job):
            commits = [await begun(job.commit(RESOURCE, [made(annotation_id)])) for annotation_id in ("ann-1", "ann-2")]
            await pass_time(COMMIT_AGAIN / 2)
            assert len(w.requested("mark:commit")) == 2
            assert len(w.transport.pending_replies) == (2 if waits == "for an answer" else 0)
            assert not any(committing.done() for committing in commits)

            ending_it = asyncio.ensure_future(end(claims, job))
            # The clock stands still, so what waited for a commit would not come about.
            await until(ending_it.done)
            await rest()
            assert [said["outcome"] for said in w.sent("job:settle")] == [outcome]
            assert [await came_of(committing) for committing in commits] == ["bus.closed", "bus.closed"]
            await pass_time(2 * COMMIT_WAIT)
            assert len(w.requested("mark:commit")) == 2, "nothing more of them is sent"
            assert w.transport.pending_replies == []

    run_still(scenario())


def test_no_sending_follows_the_end_of_an_attempt_ended_as_its_commit_falls_due_to_be_sent_again() -> None:
    async def scenario() -> None:
        outcomes: set[RequestFailureCode | None] = set()
        # The end comes at each turn the loop takes from the sending's falling due to its answer.
        for turn in range(10):
            w = World()
            w.refuse("mark:commit", NOBODY_ANSWERS)
            async with holding(w) as (_, job):
                committing = await begun(job.commit(RESOURCE, [made("ann-1")]))
                still_loop().move(COMMIT_AGAIN)
                await turns(turn)
                await job.fail("the model timed out")
                outcomes.add(await came_of(committing))
                await pass_time(2 * COMMIT_WAIT)
                of_the_job = [channel for channel in w.order() if channel in ("mark:commit", "job:settle")]
                assert of_the_job[-1] == "job:settle", f"ended {turn} turns after"
        assert outcomes == {None, "bus.closed"}, "it was ended both before the answer and after it"

    run_still(scenario())


def test_a_stop_asked_of_the_job_ends_no_commit() -> None:
    async def scenario() -> None:
        w = World(wire=[Deliver(), DropReply()])
        async with holding(w) as (_, job):
            committing = await begun(job.commit(RESOURCE, [made("ann-1")]))
            w.announce(stands(4, cancelRequested=STOP_ASKED))
            await turns()
            assert now(job.cancelled) is True
            await pass_time(COMMIT_WAIT)
            assert await came_of(committing) is None
            assert len(w.requested("mark:commit")) == 2

    run_still(scenario())


@pytest.mark.parametrize("waits", WAITS)
def test_a_commit_its_caller_abandons_is_not_sent_again_and_its_job_is_still_held(waits: str) -> None:
    async def scenario() -> None:
        w = World(wire=[Deliver(), WAITS[waits]])
        w.refuse("mark:commit", NOBODY_ANSWERS)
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

    run_still(scenario())


@pytest.mark.parametrize("ended_first", [True, False])
def test_a_commit_abandoned_as_its_attempt_is_ended_is_its_callers_cancellation_whichever_came_first(ended_first: bool) -> None:
    async def scenario() -> None:
        w = World()
        w.refuse("mark:commit", NOBODY_ANSWERS)
        async with holding(w) as (_, job):
            committing = await begun(job.commit(RESOURCE, [made("ann-1")]))
            if ended_first:
                ending = asyncio.create_task(job.fail("the model timed out"))
                await turns(1)
                assert job.settled
                committing.cancel()
                await ending
            else:
                committing.cancel()
                await job.fail("the model timed out")
            await turns()
            assert committing.cancelled()

    run_still(scenario())


def test_a_settled_job_commits_nothing() -> None:
    async def scenario() -> None:
        w = World()
        async with holding(w) as (_, job):
            await finish(job)
            batches: list[list[Annotation]] = [[made("ann-1")], []]
            for batch in batches:
                with pytest.raises(TransportError, match="already settled: it cannot say mark:commit"):
                    await job.commit(RESOURCE, batch)
            assert w.requested("mark:commit") == []

    run_still(scenario())


# ── Vitals and the stall rule ───────────────────────────────────


def test_vitals_say_what_the_worker_heard_holds_and_has_done() -> None:
    async def scenario() -> None:
        async with World() as w:
            w.offer(running("job-1", params=highlighting()))
            claims = w.claims()
            empty = claims.vitals()
            assert (empty.last_queued_event_at, empty.last_claim_at, empty.last_finished_at) == (None, None, None)
            assert (empty.last_activity_at, empty.active_job, empty.jobs_completed) == (None, None, 0)

            job = await held(claims)
            busy = claims.vitals()
            assert busy.active_job is not None
            assert busy.last_claim_at is not None
            assert (busy.active_job.job_id, busy.active_job.type, busy.active_job.since) == ("job-1", "mark", busy.last_claim_at)
            assert busy.last_activity_at == busy.last_claim_at
            assert (busy.last_queued_event_at, busy.last_finished_at) == (None, None)

            # Every announcement of a job that waits is stamped, and no other is.
            w.announce(stands(3))
            await rest()
            assert claims.vitals().last_queued_event_at is None
            w.announce(waiting("highlighting"))
            await rest()
            assert claims.vitals().last_queued_event_at is not None

            await finish(job)
            done = claims.vitals()
            assert (done.active_job, done.jobs_completed) == (None, 1)
            assert done.last_finished_at is not None

            # A failure stamps the finish and counts no completion.
            await rest()
            w.offer(running("job-2", params=highlighting()))
            w.announce(waiting("highlighting"))
            await soon((await held(claims)).fail("kaboom"))
            assert claims.vitals().jobs_completed == 1

    run(scenario())


def stall_soon(w: World) -> Claims:
    """The claims of a worker of `w` whose held job is stalled after four seconds without activity, and looked at each second."""
    return w.client.job.claim(Worker(EVERYTHING), held_job_stall_ms=4_000, held_job_stall_check_ms=1_000)


PAST_THE_STALL: Final = 6.0
"""Longer than that, in seconds, and the next look after it."""


async def hold_silent(claims: Claims) -> None:
    """Hold the next job past the stall threshold, then end it."""
    job = await held(claims)
    await pass_time(PAST_THE_STALL)
    await finish(job)


@pytest.mark.parametrize("shown_by", ["its reports", "its commits"])
def test_a_held_job_that_shows_no_activity_is_stalled_once_and_one_that_keeps_showing_it_is_not(shown_by: str) -> None:
    async def scenario() -> None:
        async with World() as w:
            w.offer(running("job-1", params=highlighting()), running("job-2", params=highlighting()))
            claims = stall_soon(w)
            stalls = Heard(claims.stalled())

            # It shows that it is worked on for ten seconds, well past the threshold.
            job = await held(claims)
            for step in range(10):
                await pass_time(1.0)
                if shown_by == "its reports":
                    await job.progress(JobProgress(percentage=step))
                else:
                    await soon(job.commit(RESOURCE, [made(f"ann-{step}")]))
            await finish(job)
            assert await stalls.so_far() == [], "however long it runs"

            await hold_silent(claims)
            (stall,) = await stalls.so_far()
            assert (stall.job_id, stall.job_type, stall.threshold_ms) == ("job-2", "mark", 4_000)
            assert stall.silent_for_ms > 4_000

    run_still(scenario())


def test_a_job_whose_end_waits_for_its_answer_and_an_idle_worker_are_never_stalled() -> None:
    async def scenario() -> None:
        async with World(wire=[Deliver(), DropReply()]) as w:
            w.offer(running("job-1", params=highlighting()))
            claims = stall_soon(w)
            stalls = Heard(claims.stalled())
            ending = await begun(finish(await held(claims)))
            await pass_time(CLAIM_WAIT + ASK_AGAIN)
            await soon(ending)
            assert len(w.sent("job:settle")) == 2
            await pass_time(PAST_THE_STALL)
            assert await stalls.so_far() == []

    run_still(scenario())


def test_the_first_reader_of_stalls_is_given_the_latest_found_before_it_came_in_order_a_later_one_what_comes_after() -> None:
    beyond = 3
    found = ERRORS_KEPT_FOR_FIRST_READER_COUNT + beyond

    async def scenario() -> None:
        async with World() as w:
            w.offer(*(running(f"job-{serial}", params=highlighting()) for serial in range(found + 1)))
            async with stall_soon(w) as claims:
                for _ in range(found):
                    await hold_silent(claims)
                first, later = Heard(claims.stalled()), Heard(claims.stalled())
                await hold_silent(claims)
            assert [stall.job_id for stall in await first.ended()] == [f"job-{serial}" for serial in range(beyond, found + 1)]
            assert [stall.job_id for stall in await later.ended()] == [f"job-{found}"]

    run_still(scenario())


def test_stalls_nobody_read_are_dropped_as_the_claims_end_so_a_reader_who_comes_after_hears_nothing() -> None:
    async def scenario() -> None:
        async with World() as w:
            w.offer(running("job-1", params=highlighting()))
            async with stall_soon(w) as claims:
                await hold_silent(claims)
            assert [stall async for stall in claims.stalled()] == []

    run_still(scenario())


# ── Each job has a trace of its own (WORKER-CONTRACT T1) ────────


@contextmanager
def in_span(digit: int) -> Generator[None]:
    """Be inside a span of the trace `digit` names, which is no job's: as a worker's code serving something else is."""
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


REPLYS_TRACE: Final = "0af7651916cd43dd8448eb211c80319c"
ARRIVED_IN: Final = TraceCarrier(traceparent=f"00-{REPLYS_TRACE}-b7ad6b7169203331-01")
"""The trace a claim's reply arrives in, and its id."""


def trace_of(job: HeldJob) -> str:
    """The id of the trace `job` states."""
    return job.trace.traceparent.split("-")[1]


async def held_in_its_replys_trace(w: World, claims: Claims) -> HeldJob:
    """`job-1`, handed over by a reply that arrived in `ARRIVED_IN`: the wire of `w` drops the first claim's own answer."""
    reading = asyncio.ensure_future(held(claims))
    await rest()
    w.answer_the_claim(running("job-1", params=highlighting()), ARRIVED_IN)
    return await soon(reading)


def test_a_claim_and_a_list_are_made_in_no_trace_whatever_span_the_claims_are_read_in_or_a_job_is_ended_in() -> None:
    async def scenario() -> None:
        async with World() as w:
            claims = w.claims(TAGGING)
            with in_span(9):
                reading = asyncio.ensure_future(held(claims))
                await rest()
            assert w.made_in("job:register-workers") == [None]
            assert w.made_in("job:claim") == [None], "the first claim, answered with nothing pending"

            w.offer(*(running(job_id, params=tagging()) for job_id in ("job-1", "job-2", "job-3")))
            w.announce(waiting("tagging"))
            first = await soon(reading)
            # A worker's code ends each job inside the span it opened for it.
            with in_span(7):
                await finish(first)
            with in_span(8):
                await soon((await held(claims)).fail("kaboom"))
            with in_span(9):
                await soon((await held(claims)).release())
            await rest()
            assert w.made_in("job:claim") == [None] * 5, "the one an announcement woke, and each an end made"

    run(scenario())


def test_a_held_job_states_the_trace_its_reply_arrived_in_and_one_of_its_own_when_it_arrived_in_none() -> None:
    async def scenario() -> None:
        async with World(wire=[DropReply()]) as w:
            claims = w.claims()
            first = await held_in_its_replys_trace(w, claims)
            assert trace_of(first) == REPLYS_TRACE

            w.offer(running("job-2", params=highlighting()), running("job-3", params=highlighting()))
            with in_span(7):
                await finish(first)
            second = await held(claims)
            await finish(second)
            third = await held(claims)
            # Its reply arrived in no trace: it is in one begun for it alone, not that of the job or the span before it.
            assert len({REPLYS_TRACE, "7" * 32, trace_of(second), trace_of(third)}) == 4

    run(scenario())


async def send_everything(job: HeldJob) -> None:
    """Send each message of a job that is completed."""
    await job.progress(JobProgress(percentage=50))
    await job.checkpoint(JobCheckpoint(completed_units=["Person"]))
    await soon(job.commit(RESOURCE, [made("ann-1")]))
    await finish(job)


SENDINGS_OF_A_JOB: Final = (*OF_A_JOB, "mark:commit")
"""Everything a held job sends up to its completion."""


@pytest.mark.parametrize("within", [None, 9])
def test_what_a_job_sends_is_sent_in_its_own_trace_from_code_in_another_or_in_none(within: int | None) -> None:
    async def scenario() -> None:
        w = World()
        async with holding(w) as (claims, job):
            if within is None:
                await send_everything(job)
            else:
                with in_span(within):
                    await send_everything(job)
            assert [w.made_in(channel) for channel in SENDINGS_OF_A_JOB] == [[trace_of(job)]] * len(SENDINGS_OF_A_JOB)

            w.offer(running("job-2", params=highlighting()), running("job-3", params=highlighting()))
            w.announce(waiting("highlighting"))
            second = await held(claims)
            with in_span(8):
                await soon(second.fail("kaboom"))
            third = await held(claims)
            with in_span(9):
                await soon(third.release())
            assert w.made_in("job:settle") == [trace_of(ended_job) for ended_job in (job, second, third)]

    run(scenario())


def test_each_sending_of_a_commit_and_each_saying_of_an_end_is_sent_in_the_jobs_trace() -> None:
    async def scenario() -> None:
        # The claim, and a commit's first sending, unanswered.
        w = World(wire=[Deliver(), DropReply()])
        async with holding(w) as (_, job):
            with in_span(9):
                committing = await begun(job.commit(RESOURCE, [made("ann-1")]))
                await pass_time(COMMIT_WAIT)
                assert await came_of(committing) is None
                w.refuse("job:settle", NOBODY_ANSWERS)
                ending = asyncio.ensure_future(finish(job))
                await rest()
                await pass_time(ASK_AGAIN)
                await soon(ending)
            assert w.made_in("mark:commit") == [trace_of(job)] * 2
            assert w.made_in("job:settle") == [trace_of(job)] * 2

    run_still(scenario())


def test_what_a_job_sends_from_a_span_of_its_own_trace_is_sent_in_that_span() -> None:
    async def scenario() -> None:
        w = World()
        async with holding(w) as (_, job):
            # A span the worker's code opened for the job, in the job's trace: it is kept, so the worker's spans for the job nest.
            with in_span_of(trace_of(job), "5" * 16):
                await send_everything(job)
            worked_in = f"00-{trace_of(job)}-{'5' * 16}-01"
            assert [w.sent_under(channel) for channel in SENDINGS_OF_A_JOB] == [[worked_in]] * len(SENDINGS_OF_A_JOB)

    run(scenario())


def test_what_the_sdk_says_and_asks_of_a_job_itself_is_in_the_jobs_trace_not_in_the_span_it_was_let_go_of_in() -> None:
    async def scenario() -> None:
        # Params that are no job type's, in a reply that arrived in a trace, and in one that arrived in none.
        async with World(wire=[DropReply()]) as w:
            claims = w.claims()
            reading = asyncio.ensure_future(held(claims))
            await rest()
            w.offer(running("job-2", params=malformed()), *(running(job_id, params=highlighting()) for job_id in ("job-3", "job-4")))
            w.answer_the_claim(running("job-1", params=malformed()), ARRIVED_IN)
            third = await soon(reading)
            assert third.job_id == "job-3"

            w.relay_refused()
            await rest()
            assert w.made_in("job:status-requested") == [trace_of(third)]
            with in_span(9):
                await let_go(third)
            fourth = await held(claims)
            with in_span(9):
                await soon(claims.aclose())

            first, second, *others = w.made_in("job:settle")
            assert first == REPLYS_TRACE
            assert second not in (None, REPLYS_TRACE, trace_of(third), trace_of(fourth)), "each has one of its own"
            assert others == [trace_of(third), trace_of(fourth)]
            assert w.made_in("job:claim") == [None] * 4, "and no claim is in any"

    run(scenario())


def started() -> str | None:
    """The trace a span started where this is called is in: its id, or nothing for one in none."""
    span = otel_trace.get_tracer("a worker").start_span("the work")
    within = span.get_span_context()
    span.end()
    return f"{within.trace_id:032x}" if within.is_valid else None


def test_a_job_held_with_async_with_runs_its_block_in_its_trace_and_what_follows_the_block_does_not() -> None:
    async def scenario() -> None:
        async with World(wire=[DropReply()]) as w:
            claims = w.claims()
            first = await held_in_its_replys_trace(w, claims)
            w.offer(running("job-2", params=highlighting()), running("job-3", params=highlighting()))

            assert started() != REPLYS_TRACE, "being handed a job enters nothing"
            async with first as job:
                # A span the worker's code starts for the job, with no code of its own to continue the trace.
                assert started() == REPLYS_TRACE
                await job.progress(JobProgress(percentage=5))
                assert started() == REPLYS_TRACE, "across what the job sends"
                await finish(job)
                assert started() == REPLYS_TRACE, "to the end of its block"
            assert started() != REPLYS_TRACE, "a span started after the block is not in the job's trace"

            # A job whose reply arrived in no trace enters the one begun for it, whatever its reader was in.
            second = await held(claims)
            with in_span(5):
                async with second as job:
                    assert started() == trace_of(second)
                    await finish(job)
                assert started() == "5" * 32

            third = await held(claims)

            async def breaking() -> None:
                async with third:
                    assert started() == trace_of(third)
                    raise RuntimeError("the work broke")

            with pytest.raises(RuntimeError, match="the work broke"):
                await breaking()
            assert started() != trace_of(third), "nor is one started after a block that broke"
            await rest()
            assert w.made_in("job:claim") == [None] * 4, "and a claim made from inside a block is in no trace"

    run(scenario())


def test_a_held_jobs_trace_is_a_value_that_work_done_outside_its_block_continues() -> None:
    async def scenario() -> None:
        async with World(wire=[DropReply()]) as w:
            job = await held_in_its_replys_trace(w, w.claims())

            async def elsewhere() -> str | None:
                # Another task, which no block of the job's reaches: the trace is entered by name.
                with telemetry.continuing(job.trace):
                    return started()

            assert await asyncio.ensure_future(elsewhere()) == REPLYS_TRACE
            assert started() != REPLYS_TRACE, "and nothing was entered here"

    run(scenario())


# ── A job of each kind, as the conformance suite has it ─────────

_MARK_RESULT: Final = TypeAdapter[MarkJobResult](MarkJobResult)
_YIELD_RESULT: Final = TypeAdapter[YieldJobResult](YieldJobResult)
_INSTRUMENT: Final = TypeAdapter[list[Instrument] | None](list[Instrument] | None)


def an_object(value: JsonValue) -> JsonObject:
    """`value`, which is an object."""
    assert isinstance(value, dict), value
    return value


# The cases whose worker does a job of each kind to its end: a `mark` job, and a `yield` job of a resource and of a text. A held
# job is described by its params as its verb's schema reads them, without the resource the dispatcher adds (WORKER-CONTRACT R3),
# and says on the wire what the case states.
@pytest.mark.parametrize(("case", "yields"), [("lifecycle", None), ("resource-job", "resource"), ("text-job", "anchored-text")])
def test_a_job_of_each_kind_is_described_and_done_as_its_case_states(case: str, yields: str | None) -> None:
    names: dict[str, JsonValue] = {**BOUND, "worker": "a worker"}
    steps = objects(an_object(WORKER_SUITE[case])["steps"], f"{case}'s steps")

    async def scenario() -> None:
        async with World() as w:
            claims: Claims | None = None
            job: HeldJob | None = None
            described_as: list[str | None] = []
            expected: list[tuple[str, JsonObject]] = []
            for step in steps:
                given = an_object(step.get("with", {}))
                if step.get("driver") == "claim":
                    claims = w.claims(_FILTERS.validate_python(resolved(given["accepts"], names)))
                elif step.get("backend") == "emit" and given["channel"] == "job:claimed":
                    assert claims is not None
                    w.offered.append(an_object(resolved(an_object(given["payload"])["response"], names)))
                    job = await held(claims)
                elif step.get("driver") == "progress":
                    assert job is not None
                    await job.progress(JobProgress.model_validate(resolved(given, names)))
                elif step.get("driver") == "checkpoint":
                    assert job is not None
                    await job.checkpoint(JobCheckpoint.model_validate(resolved(given, names)))
                elif step.get("driver") == "complete":
                    assert job is not None
                    result, instrument = given["result"], _INSTRUMENT.validate_python(given.get("instrument"))
                    match job:
                        case HeldMarkJob():
                            assert (await soon(job.complete(_MARK_RESULT.validate_python(result), instrument))).accepted
                        case HeldYieldJob():
                            assert (await soon(job.complete(_YIELD_RESULT.validate_python(result), instrument))).accepted
                elif step.get("driver") == "fail":
                    assert job is not None
                    failure = JobFailure.model_validate({name: said for name, said in given.items() if name == "failureClass"})
                    assert (await soon(job.fail(text(given["error"], "error"), failure))).accepted
                elif "claimed" in step:
                    assert job is not None
                    assert written(job.description) == resolved(an_object(step["claimed"])["description"], names)
                    described_as.append(None if isinstance(job, HeldMarkJob) else job.description.yields)
                # What the job says is its payload: the body's other members are the wire's, which no job decides.
                body = step.get("body")
                if isinstance(body, dict) and body.get("channel") in OF_A_JOB:
                    expected.append((text(body["channel"], "channel"), an_object(resolved(body["payload"], names))))
            assert described_as == [yields]
            assert len(expected) > 1, "the case says how its job goes and ends"
            assert w.said() == expected

    run(scenario())
