"""A worker's side of the job queue: `job.claim`.

A worker is any party that takes jobs and says how each one went. What it
promises the dispatcher, and everyone who follows a job, is
protocol/contract/WORKER-CONTRACT.md; this module is that contract for Python,
and the worker conformance suite (protocol/conformance/worker) holds it on the
wire.

THE MODEL. A program makes a `Worker` for each of its loops, and gives it to
`job.claim` of the client it has. The client says which workers it was given,
and each then asks the queue for a job at every moment it becomes idle, and
never otherwise. The dispatcher answers with a job the worker takes, which it
holds from then on, or declines. Queue state is the truth, and no message
carries correctness. The idle moments:

- its client's list of workers is answered, and the worker holds nothing. The
  client says the list as its claims are first read, and again when its stream
  opens again;
- the end of its attempt is answered;
- an announcement wakes it: of a job that waits and that it takes, or of one
  that it is said to hold and does not.

An announcement (`job:announce`) is a WAKE-UP with no memory. While the worker
holds nothing it causes a claim; while a claim is in flight it earns exactly
one more, so a wake-up cannot be lost in that window; while a job is held it
causes none, because the end of the attempt does. The check of a wake-up is a
PRE-FILTER: the worker asks its own filters' question of the job,
`job_matches_filter`, the comparison the dispatcher makes, and does not spend
a round trip to be declined. An announcement the transport refused cannot be
compared, so it counts as one that matches.

AN ATTEMPT ENDS ONCE. `complete`, `fail` and `release` each end it, and a
second is refused. An end is said until it is answered, and the worker holds
the job until then: work that is done is not lost because nobody could write
that it is. The call returns the queue's answer. Its caller may go away, by
cancelling the task that awaits it: the end is said all the same.

THE JOB IN HAND IS THE WORKER'S, not its client's. An end that was not
answered before the client closed fails its call as `bus.closed`, and the next
client the worker is given to says it, before the worker claims.

A HELD JOB IS FOLLOWED. The dispatcher stops no job: somebody asks for a stop,
the job says so, and the worker stops. The claims read each announcement of
the job held, and ask for its status when they may have missed one. The work
is told of a stop, and of an attempt that is over at the queue, by
`cancelled`.

A JOB THAT CANNOT BE RUN IS NEVER HANDED OUT. A reply that names no job is
refused (WORKER-CONTRACT C9). A job whose params are not its job type's is
failed at once, and the worker claims again (R3). One handed out gives its
params as they were read, as its job type's, in its `description`.

A HELD JOB COMMITS FOR ITSELF. `commit` sends a batch of annotations to the
record, citing the job and the attempt, and returns once the record has
answered. A batch nobody answered for is sent again, which records nothing
twice, and nothing else is asked. So a worker says neither which job a batch
is for nor how its commits went.

A HELD JOB SAYS WHAT EACH CALL WAS GIVEN, AND KEEPS NONE OF IT
(WORKER-CONTRACT L8). `commit`, `complete`, `fail` and `release` each take an
`instrument`, what that one act was done with, and the message says what its
own call was given: a call given none says none, whatever the one before it
was given. An end this module says of itself says none.

EACH JOB HAS A TRACE OF ITS OWN (WORKER-CONTRACT T1). A claim is made in no
trace, whatever span is current where the claims are read. A held job states
the trace its reply arrived in (`trace`), which is the claim's own once the
dispatcher has answered in it, and a job held with `async with` runs its block
in that trace: so a span a worker starts there continues the trace that began
with the claim, with nothing written for it. Every message the job sends is in
that trace wherever it is sent from: in the span current there when that span
is of the job's trace, so the worker's spans for the job nest, and continuing
the job's trace when a span of another trace is current, or none.

    worker = Worker(accepts, engine)
    async with client.job.claim(worker) as claims:
        async for handed in claims:
            if isinstance(handed, ClaimRefusal):
                continue  # the queue refused, or did not answer: the worker goes on
            async with handed as job:
                ...
                await job.complete(result, instrument)

Held with `async with`, the claims are stopped on the way out, and a job still
held then is given back. A held job held with `async with` runs its block in
its trace, and is failed on the way out if nothing ended it. Python tells
nobody when a value is let go of, so a job that is neither ended nor held that
way stays its worker's until the worker stops.
"""

import asyncio
from collections import deque
from collections.abc import Callable, Coroutine, Mapping
from contextlib import suppress
from types import TracebackType
from typing import Final, Self, final

from pydantic import JsonValue

from xynolog import telemetry
from xynolog._held_jobs import HeldJob, HeldMarkJob, HeldYieldJob, give_back, held
from xynolog._job_end import End, EndWaits, RequestFailure, follows
from xynolog._job_in_hand import Holding
from xynolog._kept_for_first_reader import KeptForFirstReader
from xynolog._roster import Held, Roster, refusal_of
from xynolog._worker import At, ClaimWaits, Told, Worker
from xynolog._worker_channels import JOB_CLAIM_CHANNELS, JOB_COMMIT_CHANNELS
from xynolog.bus import answer_of, decoded
from xynolog.channels import JOB_ANNOUNCE
from xynolog.errors import BusRequestError, TransportError
from xynolog.events import Events
from xynolog.identifiers import JobId
from xynolog.job_filter import job_matches_filter
from xynolog.namespaces.links import Links
from xynolog.operations import JOB_CLAIM, JOB_STATUS_REQUESTED
from xynolog.timing import ERRORS_KEPT_FOR_FIRST_READER_COUNT
from xynolog.transport import Frame
from xynolog.types import (
    ClaimRefusal,
    Delivered,
    Fault,
    FrameRefusal,
    HeldJobStall,
    JobAttempt,
    JobClaimCommand,
    JobClaimedResult,
    JobReply,
    JobStatusRequest,
    WorkerVitals,
)
from xynolog.watched import Variable

__all__ = [
    "JOB_CLAIM_CHANNELS",
    "JOB_COMMIT_CHANNELS",
    "Claims",
    "HeldJob",
    "HeldMarkJob",
    "HeldYieldJob",
    "Worker",
]


@final
class _Moment:
    """A moment to come at which something is wanted again: one at most."""

    def __init__(self, wanted: Callable[[], None]) -> None:
        self._wanted: Final = wanted
        self._timer: asyncio.TimerHandle | None = None

    def comes_in(self, after_ms: int) -> None:
        self._timer = asyncio.get_running_loop().call_later(after_ms / 1000, self._wanted)

    def forget(self) -> None:
        if self._timer is not None:
            self._timer.cancel()


@final
class Claims:
    """A worker's claims, from `job.claim`: each job the worker comes to hold, one at a time, and each claim that was refused.

    Iterated (`async for`). The next job is claimed when the end of the one
    held is answered. A refusal, of a claim or of the list of the client's
    workers, does not end the iteration: the worker waits for its next idle
    moment, and what the refusal means is its host's to judge. While nobody
    reads, the job claimed is kept for the next read and, of the refusals, the
    latest `ERRORS_KEPT_FOR_FIRST_READER_COUNT`, in order, the oldest dropped
    beyond them.

    Claiming begins when the claims are first read. It ends when `aclose` is
    called, which leaving `async with` does, when the worker is given to
    another client, or when the client's stream ends. A stream that does not
    name `JOB_CLAIM_CHANNELS` carries no worker's claims: reading them raises,
    as `bus.unsubscribed`.
    """

    def __init__(self, links: Links, roster: Roster, worker: Worker, waits: ClaimWaits) -> None:
        self._links: Final = links
        self._roster: Final = roster
        self._own: Final = worker.own
        self._waits: Final = waits
        self._at: Final = At(links, waits, roster.ask, self._told)

        self._handed: Final = deque[HeldJob | ClaimRefusal]()
        """What nobody has read yet, in order: at most one job, and the latest refusals."""
        self._handing: Final = asyncio.Event()
        """Set when a refusal or a job is handed out, and when the claiming ends: the reader looks again."""
        self._stalls: Final = KeptForFirstReader[HeldJobStall]()

        self._claiming: asyncio.Task[None] | None = None
        self._begun = False
        self._over = False
        self._changed: Final = asyncio.Event()
        """Set by whatever has happened: the claiming looks at what is to be done now."""
        self._work: Final[set[asyncio.Task[None]]] = set()
        """What the claiming has under way. Each ends with it."""

        self._known = False
        """Whether the client's list was ever answered here."""
        self._listed = False
        """Whether it is now: a drop of the stream takes it back."""
        self._stopping: Final = Variable[bool](False)
        """Whether the worker takes no more jobs, and says each end once more and no longer."""
        self._want = False
        """Whether an idle moment has asked for a claim. While one is in flight it earns one more."""
        self._claim: asyncio.Task[None] | None = None
        self._claim_again: Final = _Moment(self._wants_a_job)
        self._unknown = False
        """Whether the client says its list again because the queue did not know the worker."""
        self._first_since = False
        """Whether the claim in flight is the first after that."""

        self._ending: asyncio.Task[None] | None = None
        self._unanswered = False
        """Whether the end of the attempt in hand went unanswered, and is said here no more: its next client says it."""

        self._missed = True
        """Whether the job held may have changed unheard since it was last asked for. What an earlier client missed is not known."""
        self._asking: asyncio.Task[None] | None = None
        self._ask_again: Final = _Moment(self._wants_its_status)

        self._last_list: asyncio.Task[None] | None = None
        """Once the worker takes no more: the wait for what its client's last list shows it to hold."""
        self._giving_back = 0
        """How many attempts of its own that nobody here has are being given back."""

    # ── The claiming ────────────────────────────────────────────

    def _begin(self) -> None:
        """Begin the claiming, once."""
        transport = self._links.transport
        # A worker on a stream that does not name these would never be answered, woken or told of a stop, with nothing to show for it.
        unnamed = [channel for channel in JOB_CLAIM_CHANNELS if not transport.is_subscribed(channel)]
        if unnamed:
            raise BusRequestError(
                "bus.unsubscribed",
                f"This transport's stream does not name {', '.join(unnamed)}: a worker on it would never be answered, "
                "woken or told of a stop. Give the transport JOB_CLAIM_CHANNELS.",
            )
        self._begun = True
        if self._links.own.destroyed:
            # Nothing the client begins would end with it.
            self._end()
            return
        announced = transport.frames(JOB_ANNOUNCE.name)
        self._own.attach(self._at)
        self._roster.join(self._own, self._at)
        self._claiming = self._links.run(self._go(announced))
        # The client's closing can end the task before it has begun.
        self._claiming.add_done_callback(lambda _: self._end())

    async def _go(self, announced: Events[Frame | FrameRefusal]) -> None:
        """Do what is to be done, each time something has happened, until the claiming is over.

        In no trace, whatever span the first read of the claims was made in: a
        claim is no job's.
        """
        with telemetry.untraced():
            self._run(self._hear(announced))
            self._run(self._look_for_stalls())
            while True:
                self._do_what_is_next()
                if self._over or self._finished():
                    return
                self._changed.clear()
                await self._changed.wait()

    def _run(self, work: Coroutine[object, object, None]) -> asyncio.Task[None]:
        task = self._links.run(work)
        self._work.add(task)
        task.add_done_callback(self._work.discard)
        return task

    def _do_what_is_next(self) -> None:
        """Begin what the state asks for: the end of the attempt in hand said, its job's status asked for, or a claim made."""
        holding = self._own.held
        if holding is None:
            if self._listed and self._want and self._claim is None and not self._stopping.value:
                self._want = False
                self._claim_again.forget()
                self._first_since, self._unknown = self._unknown, False
                self._claim = self._run(self._ask_for_a_job())
        elif holding.end is not None:
            if self._asking is not None:
                self._asking.cancel()
                self._asking = None
            self._ask_again.forget()
            if self._known and not self._unanswered and self._ending is None:
                self._ending = self._run(self._say_the_end(holding, holding.end))
        elif self._listed and self._missed and self._asking is None:
            self._missed = False
            self._ask_again.forget()
            self._asking = self._run(self._ask_how_it_stands(holding))

    def _finished(self) -> bool:
        """Whether the worker takes no more, and has nothing left to say here. An attempt that could not be ended is the worker's still."""
        return self._stopping.value and self._last_list is None and self._giving_back == 0 and self._ending is None

    def _end(self) -> None:
        """The claiming is over: nothing more is claimed or handed out. What was handed out and not read still is."""
        self._over = True
        for task in self._work:
            task.cancel()
        self._claim_again.forget()
        self._ask_again.forget()
        self._own.detach(self._at)
        self._roster.leave(self._at)
        self._stalls.close()
        self._handing.set()

    def _told(self, told: Told) -> None:
        match told:
            case "dropped":
                self._listed = False
                self._missed = True
            case "listed":
                self._known = self._listed = self._want = True
            case "given":
                pass
            case "displaced" | "closed":
                self._over = True
            case ClaimRefusal():
                # A worker that is stopping reports nothing.
                if not self._stopping.value:
                    self._hand(told)
        self._changed.set()

    # ── Claiming ────────────────────────────────────────────────

    async def _ask_for_a_job(self) -> None:
        """Ask once. A claim names its worker, never a job.

        A reply that does not read as a claimed job is refused here and never run (WORKER-CONTRACT C9).
        """
        try:
            answer = await answer_of(self._links.transport, JOB_CLAIM, JobClaimCommand(worker=self._own.id), self._waits.job_claim_ms)
        except (BusRequestError, TransportError) as failed:
            self._not_given(failed)
        else:
            self._given(answer)
        self._claim = None
        self._changed.set()

    def _given(self, answer: Delivered[JobClaimedResult]) -> None:
        holding, job = held(self._own, answer.payload.response, answer.trace)
        # What was said of the job while the stream was down is not known.
        self._missed = not self._listed
        self._own.hold(holding)
        if job is not None:
            self._hand(job)

    def _not_given(self, failure: RequestFailure) -> None:
        if failure.code == "bus.none-pending":
            return
        if failure.code == "bus.not-registered" and not self._first_since:
            self._unknown, self._listed = True, False
            self._roster.ask()
            return
        if follows(failure):
            self._claim_again.comes_in(self._links.job_ask_again_ms)
        self._hand(refusal_of(failure))

    def _wants_a_job(self) -> None:
        self._want = True
        self._changed.set()

    async def _hear(self, announced: Events[Frame | FrameRefusal]) -> None:
        async for frame in announced:
            if isinstance(frame, FrameRefusal):
                # It was received all the same, and may have been of any job. Of a job held it is asked how that job
                # stands, and otherwise the queue is asked for one.
                self._own.heard()
                if self._own.held is None:
                    self._want = True
                else:
                    self._missed = True
            else:
                self._announced(frame.payload)
            self._changed.set()
        # The stream has ended: nothing more can be claimed.
        self._told("closed")

    def _announced(self, payload: Mapping[str, JsonValue]) -> None:
        """An announcement, read as it came, and not as this SDK types it.

        The comparison of a job with a filter knows no field by name, so a job
        this SDK cannot type still wakes a worker that takes it.
        """
        stated = payload.get("job")
        job: Mapping[str, JsonValue] = stated if isinstance(stated, dict) else {}
        waits = job.get("status") == "pending"
        if waits:
            self._own.heard()
        holding = self._own.held
        if holding is None:
            # One that runs, and is said to be this worker's: the answer to its claim was lost.
            wakes = self._takes(job) if waits else job.get("status") == "running" and job.get("worker") == self._own.id
            self._want = self._want or wakes
        elif not holding.settled and payload.get("jobId") == holding.record.job_id:
            announced = decoded(JOB_ANNOUNCE, payload)
            if isinstance(announced, Fault):
                self._missed = True
            elif announced.job is None:
                holding.signal()
            else:
                holding.stands(announced.job)

    def _takes(self, job: Mapping[str, JsonValue]) -> bool:
        """Whether the worker takes `job`, read from its announcement."""
        metadata = job.get("metadata")
        described = {"jobType": metadata.get("type") if isinstance(metadata, dict) else None, "params": job.get("params")}
        return any(job_matches_filter(accepted, described) for accepted in self._own.filters)

    # ── The job in hand ─────────────────────────────────────────

    async def _ask_how_it_stands(self, holding: Holding) -> None:
        try:
            # In the job's trace, as every message of the job is (T1).
            with telemetry.continuing(holding.trace):
                answer = await self._links.request(JOB_STATUS_REQUESTED, JobStatusRequest(job_id=holding.record.job_id))
        except (BusRequestError, TransportError) as failed:
            if failed.code == "bus.not-found":
                holding.signal()
            elif follows(failed):
                self._ask_again.comes_in(self._links.job_ask_again_ms)
        else:
            holding.stands(answer.response)
        self._asking = None
        self._changed.set()

    def _wants_its_status(self) -> None:
        self._missed = True
        self._changed.set()

    async def _say_the_end(self, holding: Holding, end: End) -> None:
        waits = EndWaits(answer_ms=self._waits.job_claim_ms, again_ms=self._links.job_ask_again_ms)
        answered = await end.say(self._links.wire, waits, self._stopping)
        if answered is None:
            self._unanswered = True
        else:
            self._own.finished(completed=holding.completes and isinstance(answered, JobReply) and answered.accepted)
            holding.answered(answered)
            self._want = True
        self._ending = None
        self._changed.set()

    async def _look_for_stalls(self) -> None:
        while True:
            await asyncio.sleep(self._waits.held_job_stall_check_ms / 1000)
            stall = self._own.stalled(self._waits.held_job_stall_ms)
            if stall is not None:
                self._stalls.deliver(stall)

    # ── Stopping ────────────────────────────────────────────────

    def _take_no_more(self) -> None:
        """The client says that the worker takes no more jobs, and what the answer shows it to hold is given back."""
        self._stopping.set(True)
        # A job the claim in flight is given is shown by the list's answer.
        if self._claim is not None:
            self._claim.cancel()
            self._claim = None
        self._claim_again.forget()
        unread = next((handed for handed in self._handed if not isinstance(handed, ClaimRefusal)), None)
        if unread is not None:
            self._handed.remove(unread)
        self._last_list = self._run(self._hear_the_last_list(self._roster.stop(self._at), self._own.held if unread is not None else None))
        self._changed.set()

    async def _hear_the_last_list(self, shown: asyncio.Future[Held | None], unread: Holding | None) -> None:
        """Give back what the list's answer shows the worker to hold, and `unread`, the job nobody here has read."""
        holds: Held | None = None
        with suppress(TimeoutError):
            async with asyncio.timeout(self._waits.job_claim_ms / 1000):
                holds = await shown
        if holds is None:
            # Nothing more is said: the job stays the worker's.
            self._unanswered = True
        else:
            self._known = True
            self._give_back(holds)
        if unread is not None:
            # Not shown, or not given back, it is the worker's still, and its end is owed.
            unread.release()
        self._last_list = None
        self._changed.set()

    def _give_back(self, holds: Held) -> None:
        holding = self._own.held
        for job in holds:
            if job.worker != self._own.id:
                continue
            if holding is not None and holding.is_of(job.job_id, job.attempt):
                holding.release()
            else:
                self._giving_back += 1
                self._run(self._give_back_one(job.job_id, job.attempt))

    async def _give_back_one(self, job_id: JobId, attempt: JobAttempt) -> None:
        await give_back(self._at, job_id, attempt)
        self._giving_back -= 1
        self._changed.set()

    # ── What its reader has ─────────────────────────────────────

    def _hand(self, handed: HeldJob | ClaimRefusal) -> None:
        self._handed.append(handed)
        refusals = [waiting for waiting in self._handed if isinstance(waiting, ClaimRefusal)]
        if len(refusals) > ERRORS_KEPT_FOR_FIRST_READER_COUNT:
            self._handed.remove(refusals[0])
        self._handing.set()

    def __aiter__(self) -> Self:
        return self

    async def __anext__(self) -> HeldJob | ClaimRefusal:
        if not self._begun:
            self._begin()
        while True:
            while self._handed:
                handed = self._handed.popleft()
                # A job its worker gave back before anybody read it is nobody's.
                if isinstance(handed, ClaimRefusal) or not handed.settled:
                    return handed
            if self._over:
                raise StopAsyncIteration
            self._handing.clear()
            await self._handing.wait()

    def vitals(self) -> WorkerVitals:
        """What this worker can say of itself now."""
        return self._own.vitals()

    def stalled(self) -> Events[HeldJobStall]:
        """Each stall found: a held job that has shown no activity for `held_job_stall_ms`, reported once.

        Its first reader is given first the latest
        `ERRORS_KEPT_FOR_FIRST_READER_COUNT` found before it came, in the
        order they were found, the oldest beyond them dropped; every later
        one, what is found from then on. It ends when the claiming does, and
        what is still kept then is dropped: a reader that comes after is given
        nothing.
        """
        return self._stalls.listen()

    async def aclose(self) -> None:
        """Take no more jobs, and let go of the one in hand.

        The client says so, and gives back what the answer shows the worker to
        hold. An end that is being said is waited for instead. A commit that
        waits for the record is not: it fails, as `bus.closed`. This returns
        once each has been answered, or has waited as long as a claim does.
        """
        if self._claiming is None:
            # Claiming that never began never will.
            if not self._begun:
                self._begun = True
                self._end()
            return
        if not self._over and not self._stopping.value:
            self._take_no_more()
        # Waited for, and not awaited: a caller that is cancelled leaves the stop to go on.
        await asyncio.wait({self._claiming, *self._work})

    async def __aenter__(self) -> Self:
        return self

    async def __aexit__(self, kind: type[BaseException] | None, error: BaseException | None, trace: TracebackType | None) -> None:
        await self.aclose()
