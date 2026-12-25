"""A worker's side of the job queue: `job.claim`.

A worker is any party that takes jobs and says how each one went. What it
promises the dispatcher, and everyone who follows a job, is
protocol/contract/WORKER-CONTRACT.md; this module is that contract for Python,
and the worker conformance suite (protocol/conformance/worker) holds it on the
wire.

THE MODEL. A worker asks the queue at every moment it becomes idle, and never
otherwise. `job:claim` carries the jobs it takes; the dispatcher answers with
the next pending job that matches one of them, or declines. Queue state is
the truth, and no message carries correctness. The idle moments:

- its claims are first read, once the stream is open;
- it settles the job it holds, immediately, with no timer;
- a matching `job:queued` arrives while it holds nothing, or one its
  transport refused, which no filter can be compared with;
- the stream opens again: every change to `open` after the first.

`job:queued` is a WAKE-UP with no memory. While the worker holds nothing it
causes a claim; while a claim is in flight it sets a bit that earns exactly
one more claim, so a wake-up cannot be lost in that window; while a job is
held it is ignored, because the settle claims. The check of a wake-up is a
PRE-FILTER: an announcement carries the job description less its input, so
the worker asks its own claim's question of it, `job_matches_filter`, the
comparison the dispatcher makes, and does not spend a round trip to be
declined.

A JOB THAT CANNOT BE RUN IS NEVER HANDED OUT. A reply that names no job is
refused (WORKER-CONTRACT C9). A job whose params are not its job type's is
failed at once, with no `job:start`, and the worker claims again (R3). One
handed out gives its params as they were read, as its job type's, in its
`description`.

A HELD JOB owns its lifecycle. It says its own start, progress and
checkpoints, and it settles once: `complete`, `fail` and `cancel` each say
the outcome and release the job in one call, and a second is refused.

A HELD JOB COMMITS FOR ITSELF. `commit` sends a batch of annotations to the
record, citing the job, and returns once the batch is established: the record
acknowledged it, or, when no acknowledgement came, answered that the batch's
last annotation is on the resource. The job remembers the weakest of what its
commits observed and states it when it settles, so a worker says neither
which job a batch is for nor how its commits went.

A HELD JOB KEEPS NO INSTRUMENT (WORKER-CONTRACT L9). `start`, `commit`,
`complete` and `fail` each take an `instrument`, what that one act was done
with, and the message says what its own call was given: a call given none says
none, whatever the one before it was given. The question a commit asks of the
record says none, and so does a failure this module says of itself, which is
no act of the worker's.

EACH JOB HAS A TRACE OF ITS OWN (WORKER-CONTRACT T1). A claim is made in no
trace, whatever span is current where the idle moment came: the settle of the
job before it runs inside that job's span, and a claim made there would be in
that job's trace. A held job states the trace its reply arrived in (`trace`),
which is the claim's own once the dispatcher has answered in it, and a job
held with `async with` runs its block in that trace: so a span a worker
starts there continues the trace that began with the claim, with nothing
written for it. Every message the job sends is in that trace wherever it is
sent from: in the span current there when that span is of the job's trace,
so the worker's spans for the job nest, and continuing the job's trace when
a span of another trace is current, or none.

    async with client.job.claim(ClaimOptions(accepts=accepts)) as claims:
        async for handed in claims:
            if isinstance(handed, ClaimRefusal):
                continue  # the host judges: `bus.unauthorized` means stop
            async with handed as job:
                await job.start(instrument)
                ...
                await job.complete(result, instrument)

Held with `async with`, the claims are stopped on the way out, and a job
still held then is failed first. A held job held with `async with` runs its
block in its trace, and is failed on the way out if nothing settled it.
Python tells nobody when a value is let go of, so a job that is neither
settled nor held that way stays with the dispatcher until its worker stops.
"""

import asyncio
from collections.abc import Callable, Coroutine, Mapping, Sequence
from contextlib import AbstractContextManager, suppress
from dataclasses import dataclass
from datetime import UTC, datetime
from types import TracebackType
from typing import Final, Literal, Self, TypeAliasType, assert_never, final, override

from pydantic import JsonValue, TypeAdapter

from xynolog import telemetry
from xynolog._held_job import HeldJobRecordMembers
from xynolog._instant import instant
from xynolog._instrument import carried
from xynolog._kept_for_first_reader import KeptForFirstReader, Latest
from xynolog._reading import Reading
from xynolog._worker_channels import JOB_CLAIM_CHANNELS, JOB_COMMIT_CHANNELS
from xynolog.bus import Bus, answer_of, request
from xynolog.channel import Channel, Operation
from xynolog.channels import (
    JOB_CANCEL,
    JOB_CANCEL_REQUESTED,
    JOB_CHECKPOINT,
    JOB_COMPLETE,
    JOB_FAIL,
    JOB_QUEUED,
    JOB_REPORT_PROGRESS,
    JOB_START,
)
from xynolog.errors import BusRequestError, XynologError
from xynolog.events import Events
from xynolog.identifiers import AnnotationId, ResourceId
from xynolog.job_filter import job_matches_filter
from xynolog.model import WireModel, written
from xynolog.operations import BROWSE_ANNOTATION_REQUESTED, JOB_CLAIM, MARK_COMMIT
from xynolog.required import decoded_as, said
from xynolog.timing import HELD_JOB_STALL_CHECK_MS, HELD_JOB_STALL_MS, JOB_CLAIM_TIMEOUT_MS, MARK_COMMIT_TIMEOUT_MS
from xynolog.transport import Frame, Transport
from xynolog.types import (
    Annotation,
    BrowseAnnotationRequest,
    ClaimRefusal,
    DurabilityEvidence,
    FailureClass,
    Fault,
    FrameRefusal,
    GatheredContextFocusAnnotation,
    GatheredContextFocusResource,
    GenerationJobParams,
    HeldJobRecord,
    HeldJobStall,
    Instrument,
    JobCancelCommand,
    JobCheckpoint,
    JobCheckpointCommand,
    JobClaimCommand,
    JobFailCommand,
    JobFailure,
    JobFilter,
    JobParams,
    JobProgress,
    JobReached,
    JobReportProgressCommand,
    JobRunning,
    JobStartCommand,
    JobType,
    MarkCommitCommand,
    MarkJobCompleteCommand,
    MarkJobParams,
    MarkJobResult,
    TraceCarrier,
    WorkerActiveJob,
    WorkerVitals,
    YieldJobCompleteCommand,
    YieldJobResult,
)
from xynolog.watched import Variable, Watched

__all__ = [
    "JOB_CLAIM_CHANNELS",
    "JOB_COMMIT_CHANNELS",
    "Claims",
    "HeldJob",
    "HeldMarkJob",
    "HeldYieldJob",
    "will_retry_after",
]

_STOPPED_WHILE_HELD: Final = "The worker stopped while it held the job"
"""The error of a job failed because its worker stopped, and not because the work failed."""
_LET_GO_UNSETTLED: Final = "The worker let go of the job without settling it"
"""The error of a job that was left without being settled."""

_FILTER: Final = TypeAdapter[JobFilter](JobFilter)


def will_retry_after(retry_count: int, max_retries: int, failure_class: FailureClass | None = None) -> bool:
    """Whether a failed attempt is retried.

    Exactly when the failure's class is one the queue retries and the job has
    retries left, on the record before the failure is applied. Two places need
    the answer and they must never disagree: the dispatcher's queue acts on
    it, and a worker reports it on `job:fail` as `willRetry`, so a follower of
    the job knows whether the failure it just saw is the end. Each language
    has one implementation, and protocol/specs/src/jobs/retry-cases.json is the table
    all of them answer alike.
    """
    return _retried(failure_class) and retry_count < max_retries


def _retried(failure_class: FailureClass | None) -> bool:
    """Whether the queue runs a failure of this class again while its job has retries left.

    A failure known to be deterministic is not: the same request cannot
    succeed on a second attempt. Neither is an answer the provider withheld:
    it withholds its answer to the same request again. A failure of no stated
    class is retried as a transient one is. Every class the spec names is
    answered here, and one it comes to name does not type-check until it is.
    """
    match failure_class:
        case None | "transient":
            return True
        case "deterministic" | "withheld":
            return False
        case _:
            assert_never(failure_class)


def _weakness(evidence: DurabilityEvidence) -> int:
    """How weak an observation of a commit is, as evidence that the batch is on the record.

    The two a commit is not established by are equally weak: one says the
    question was refused, the other that nobody answered it, and neither says
    more than the other.
    """
    match evidence:
        case "acknowledged":
            return 0
        case "probe-confirmed":
            return 1
        case "probe-refused" | "probe-unreachable":
            return 2
        case _:
            assert_never(evidence)


def _instant_or_none(at: datetime | None) -> str | None:
    return None if at is None else instant(at)


def _attempt_of(retry_count: int) -> int:
    """Which attempt a job is, 1-based, by its record's retry count. Every lifecycle message states it."""
    return retry_count + 1


_DISPATCHER_ADDS: Final = frozenset(field.alias or name for name, field in JobParams.model_fields.items())
"""The members of a job's params the dispatcher adds to what its caller sent: every one `JobParams` names."""
_MARK_PARAMS: Final = TypeAdapter[MarkJobParams](MarkJobParams)


@final
@dataclass(frozen=True, slots=True)
class _NotItsParams:
    """A claimed job whose params are not its job type's (WORKER-CONTRACT R3): it is failed at once, and never run."""

    error: str
    """What its `job:fail` says: the schema the params are not, and their first fault."""


def _read_params[P](
    job_type: JobType, declared: TypeAliasType | type[WireModel], decode: Callable[[JsonValue], P], sent: JsonValue
) -> P | _NotItsParams:
    """What a job's caller sent, read as `declared` and decoded by `decode`; or what is said of its first fault."""
    read = decoded_as(declared, sent, decode)
    if not isinstance(read, Fault):
        return read
    return _NotItsParams(f"the params of a `{job_type}` job are not `{declared.__name__}`'s: {said(read)}")


def _description_of(job_type: JobType, params: JobParams) -> MarkJobParams | GenerationJobParams | _NotItsParams:
    """A claimed job's params as its job type's schema reads them, with what the dispatcher adds left out: its held job's `description`.

    Params that are not its job type's are said as `job:fail` says them
    (WORKER-CONTRACT R3).
    """
    sent: JsonValue = {name: held for name, held in written(params).items() if name not in _DISPATCHER_ADDS}
    match job_type:
        case "mark":
            return _read_params(job_type, MarkJobParams, _MARK_PARAMS.validate_python, sent)
        case "yield":
            return _read_params(job_type, GenerationJobParams, GenerationJobParams.model_validate, sent)
        case _:
            assert_never(job_type)


def _anchor_of(generation: GenerationJobParams) -> AnnotationId | None:
    """The annotation a `yield` job is anchored to: the one its context is focused on, and none for a context focused on a resource."""
    match generation.context.focus:
        case GatheredContextFocusAnnotation(annotation=annotation):
            return annotation.id
        case GatheredContextFocusResource():
            return None


@final
@dataclass(frozen=True, slots=True)
class _Holder:
    """What a held job asks of the claiming that handed it out."""

    transport: Transport
    wire: Bus
    mark_commit_timeout_ms: int
    """How long each of a commit's requests waits to be answered."""
    filters: tuple[Mapping[str, JsonValue], ...]
    """Each filter of the claim, as the wire carries it."""
    active: Callable[[], None]
    """The work showed it is alive."""
    released: Callable[["_Held", bool], None]
    """The job is settled, and no longer held: whether it was completed."""


class _Held(HeldJobRecordMembers):
    """What a held job is, whatever its verb."""

    def __init__(
        self,
        holder: _Holder,
        claimed: JobRunning,
        annotation_id: AnnotationId | None,
        cancelled: Variable[bool],
        trace: TraceCarrier,
    ) -> None:
        metadata, params = claimed.metadata, claimed.params
        # Both appear on the record once an attempt has checkpointed. Absent, each is empty.
        self.record = HeldJobRecord(
            job_id=metadata.id,
            job_type=metadata.type,
            resource_id=params.resource_id,
            params=params,
            completed_units=metadata.completed_units or [],
            unit_cursors=metadata.unit_cursors or {},
            retry_count=metadata.retry_count,
            max_retries=metadata.max_retries,
        )
        """The job as its claim handed it."""
        self._holder: Final = holder
        self.trace: Final = trace
        """The trace the job is run in: the one its reply arrived in, or, for a reply that arrived in none, one begun for the job alone
        where its reply was read (WORKER-CONTRACT T1). Every message the job sends is sent in it, wherever it is sent from.

        A block that holds the job with `async with` runs in it. It is a
        value, for what is done for the job where that block does not reach.
        """
        self._entered: Final[list[AbstractContextManager[None]]] = []
        """The job's trace, held once for each block that holds the job and has not been left."""
        self.attempt: Final = _attempt_of(self.retry_count)
        """Which attempt this is, 1-based. Every lifecycle message states it."""
        self.annotation_id: Final = annotation_id
        """The annotation the job is anchored to: the one a `yield` job's context is focused on."""
        filtered: Mapping[str, JsonValue] = {"jobType": self.job_type, "params": written(self.params)}
        self.accepted: Final = any(job_matches_filter(accepted, filtered) for accepted in holder.filters)
        """Whether its claim accepts the job. The dispatcher hands out no other, so a job it does not is one the two disagree about."""
        self._cancelled: Final = cancelled
        self._begun = False
        self._settled = False
        self._durability: DurabilityEvidence | None = None
        """The weakest of what this job's commits observed, across every batch and every resource it committed on.

        The strongest thing still true of the job as a whole. None until a
        batch is committed, and never a default: a job that commits nothing
        states nothing.
        """

    @property
    def cancelled(self) -> Watched[bool]:
        """Whether a cancellation has named this job: the answer now, and the change to it.

        The work stops where it can, and the worker says `cancel`.
        """
        return Reading(self._cancelled)

    @property
    def settled(self) -> bool:
        """Whether the job has been settled: completed, failed or cancelled."""
        return self._settled

    def _unsettled(self, saying: str) -> None:
        if self._settled:
            raise RuntimeError(f"Job {self.job_id} is already settled: it cannot say {saying}")

    async def start(self, instrument: Sequence[Instrument] | None = None) -> None:
        """`job:start`: the job's first message, said once."""
        self._unsettled(JOB_START.name)
        if self._begun:
            raise RuntimeError(f"job:start is a held job's first message, said once: job {self.job_id} has already said more")
        self._begun = True
        await self._said(
            JOB_START,
            JobStartCommand(
                resource_id=self.resource_id,
                job_id=self.job_id,
                job_type=self.job_type,
                attempt=self.attempt,
                annotation_id=self.annotation_id,
                instrument=carried(instrument),
            ),
        )

    async def progress(self, progress: JobProgress) -> None:
        """`job:report-progress`. Counts as activity."""
        self._unsettled(JOB_REPORT_PROGRESS.name)
        self._begun = True
        self._holder.active()
        said = progress if self.annotation_id is None else progress.model_copy(update={"annotation_id": self.annotation_id})
        await self._said(
            JOB_REPORT_PROGRESS,
            JobReportProgressCommand(
                resource_id=self.resource_id,
                job_id=self.job_id,
                job_type=self.job_type,
                attempt=self.attempt,
                annotation_id=self.annotation_id,
                percentage=progress.percentage,
                progress=said,
            ),
        )

    async def checkpoint(self, checkpoint: JobCheckpoint) -> None:
        """`job:checkpoint`: what a later attempt resumes from. Counts as activity.

        The units finished, and the furthest each unit begun got, a finished
        unit's cursor where it ended.
        """
        self._unsettled(JOB_CHECKPOINT.name)
        self._begun = True
        self._holder.active()
        await self._said(
            JOB_CHECKPOINT,
            JobCheckpointCommand(job_id=self.job_id, completed_units=checkpoint.completed_units, unit_cursors=checkpoint.unit_cursors),
        )

    async def commit(
        self, resource_id: ResourceId, annotations: Sequence[Annotation], instrument: Sequence[Instrument] | None = None
    ) -> None:
        """`mark:commit` for this job: returns once the batch is established.

        It sends the batch to the record and WAITS for the record to say it
        has it. The gateway taking the message says nothing of the record: a
        record that is down discards a batch the gateway accepted, and a job
        that counted the batch as done would report work that never landed.

        A commit the record does not acknowledge in time is not thereby lost.
        If the gateway goes down after the record appended the batch, the
        acknowledgement cannot be routed, and a job failed on that would be
        failed over annotations that are on the record. So the outcome
        follows what the record holds, and not the arrival of a message: the
        record is asked. A batch is never sent a second time to find out.
        That would double the work, and where the acknowledgement was lost
        because the gateway is down, the second commit would only time out as
        the first did.

        A commit that was not established raises what its unanswered request
        raised: that request's own failure. What was observed leaves by the
        job's settle, the one place it can still be told.
        """
        self._unsettled(MARK_COMMIT.request.name)
        if not annotations:
            # A batch of no annotations is no commit: there is nothing to establish.
            return
        batch = MarkCommitCommand(
            resource_id=resource_id, annotations=list(annotations), job_id=self.job_id, instrument=carried(instrument)
        )
        try:
            await self._answered(MARK_COMMIT, batch)
        except BusRequestError as unanswered:
            # The record's refusal, and every other failure of the request, is
            # the commit's failure as it is. Only an acknowledgement that did
            # not arrive leaves what the record holds unknown.
            if unanswered.code != "bus.timeout":
                raise
            observed = await self._ask_whether_recorded(resource_id, annotations[-1].id)
            self._observe(observed)
            if observed != "probe-confirmed":
                raise
            return
        self._observe("acknowledged")

    async def _ask_whether_recorded(self, resource_id: ResourceId, annotation_id: AnnotationId) -> DurabilityEvidence:
        """What asking whether the annotation is on the resource observes.

        Asked of the LAST annotation of a batch nobody acknowledged, and that
        is enough: the record appends a batch in order and stops at the first
        annotation it cannot append (WORKER-CONTRACT A5), so the last being
        there says every one before it is. One question, where asking of each
        would be a round trip for each annotation.

        Every answer but the annotation fails the commit, and the asymmetry
        is deliberate. The record appends only the annotations it does not
        hold, so a job retried over a batch that had landed costs one more
        run of the batch's unit; a wrong "it is there" loses the batch
        silently, which is what the acknowledgement exists to prevent. A
        question nobody answered is neither yes nor no. It is said as its own
        observation, and it does not establish the commit.
        """
        try:
            await self._answered(BROWSE_ANNOTATION_REQUESTED, BrowseAnnotationRequest(resource_id=resource_id, annotation_id=annotation_id))
        except XynologError as unconfirmed:
            # A failure reply is an answer, and not the annotation, so it does
            # not establish the commit: the job says what was observed, and
            # its reader judges. Only `peer-unavailable` is no answer: it is
            # the gateway's word that no service is connected to give one.
            refused = (
                isinstance(unconfirmed, BusRequestError) and unconfirmed.failure is not None and unconfirmed.code != "bus.peer-unavailable"
            )
            return "probe-refused" if refused else "probe-unreachable"
        return "probe-confirmed"

    async def _answered[Q: WireModel, R: WireModel, F: WireModel](self, operation: Operation[Q, R, F], payload: Q) -> None:
        """One of a commit's requests, awaited for the commit's wait: it returns once it is answered, and raises as a bus request does.

        What it is answered with is not read. That the record answered is
        what establishes a commit, so an acknowledgement, or an answer to the
        question, that this SDK cannot type is the answer it is all the same.
        """
        with telemetry.in_trace(self.trace):
            await request(
                self._holder.transport,
                operation,
                operation.request.encode(payload),
                timeout_ms=self._holder.mark_commit_timeout_ms,
            )

    async def _said[P: WireModel](self, channel: Channel[P], payload: P) -> None:
        """One of the job's messages that awaits no answer, sent in the job's trace."""
        with telemetry.in_trace(self.trace):
            await self._holder.wire.emit(channel, payload)

    def _observe(self, evidence: DurabilityEvidence) -> None:
        """Remember `evidence` if it is weaker than what is remembered. Of two equally weak, the first seen is kept."""
        if self._durability is None or _weakness(evidence) > _weakness(self._durability):
            self._durability = evidence

    async def fail(self, error: str, failure: JobFailure | None = None, instrument: Sequence[Instrument] | None = None) -> None:
        """Settle: `job:fail`.

        It says whether the queue will retry, from the record's budget and
        the failure's class, and what a commit that was not established
        observed. `failure` is what the worker knows beside the error: the
        failure's class, and what the job had reached.
        """
        self._settling(JOB_FAIL.name)
        stated = JobFailure() if failure is None else failure
        # Stated only when a commit was not established: what is weaker than
        # any observation that establishes one. Otherwise the failure says
        # nothing of the job's commits.
        observed = self._durability
        not_established = observed is not None and _weakness(observed) > _weakness("probe-confirmed")
        failed = JobFailCommand(
            resource_id=self.resource_id,
            job_id=self.job_id,
            job_type=self.job_type,
            attempt=self.attempt,
            annotation_id=self.annotation_id,
            error=error,
            completed_units=stated.completed_units,
            unit_cursors=stated.unit_cursors,
            failure_class=stated.failure_class,
            will_retry=will_retry_after(self.retry_count, self.max_retries, stated.failure_class),
            durability=observed if not_established else None,
            instrument=carried(instrument),
        )
        try:
            await self._said(JOB_FAIL, failed)
        finally:
            self._holder.released(self, False)

    async def cancel(self, reached: JobReached | None = None) -> None:
        """Settle: `job:cancel`, once the work has stopped for a cancellation.

        With what it had reached: the units it finished, and the furthest each
        unit begun got, a finished unit's cursor where it ended. The message
        is the command's own fields and no more: it names no attempt.
        """
        self._settling(JOB_CANCEL.name)
        stated = JobReached() if reached is None else reached
        cancelled = JobCancelCommand(
            resource_id=self.resource_id,
            job_id=self.job_id,
            job_type=self.job_type,
            annotation_id=self.annotation_id,
            completed_units=stated.completed_units,
            unit_cursors=stated.unit_cursors,
        )
        try:
            await self._said(JOB_CANCEL, cancelled)
        finally:
            self._holder.released(self, False)

    def _settling(self, saying: str) -> None:
        """The job is settled from the moment it is asked to be, so a second settle is refused while the first is on its way."""
        self._unsettled(saying)
        self._settled = True

    async def __aenter__(self) -> Self:
        # The block runs in the trace the job's reply arrived in.
        entered = telemetry.continuing(self.trace)
        entered.__enter__()
        self._entered.append(entered)
        return self

    async def __aexit__(self, kind: type[BaseException] | None, error: BaseException | None, trace: TracebackType | None) -> None:
        try:
            # Left without being settled: nobody will settle it now.
            await _fail_for(self, _LET_GO_UNSETTLED)
        finally:
            self._entered.pop().__exit__(kind, error, trace)


async def _fail_for(job: _Held, reason: str) -> None:
    """Fail `job` for a reason that is not the work's, unless it is settled already.

    The failure states no class, so the record's retry budget decides what
    becomes of the job. One that cannot be said is not said: the job is
    released, and the dispatcher's sweep concludes it.
    """
    if job.settled:
        return
    try:
        await job.fail(reason)
    except XynologError:
        return


@final
class HeldMarkJob(_Held):
    """A `mark` job this worker holds, from its claim until it settles it.

    Each settle says the outcome and releases the job together; a second is
    refused. A settle the gateway did not take still releases the job, and
    raises.
    """

    def __init__(
        self, holder: _Holder, claimed: JobRunning, description: MarkJobParams, cancelled: Variable[bool], trace: TraceCarrier
    ) -> None:
        super().__init__(holder, claimed, None, cancelled, trace)
        self.description: Final = description
        """The job's params as the worker read them, a `mark` job's, without what the dispatcher adds (WORKER-CONTRACT R3).

        Whoever holds the job reads its params here, never from `params` again.
        """

    @property
    @override
    def job_type(self) -> Literal["mark"]:
        if self.record.job_type != "mark":
            raise RuntimeError(f"Job {self.job_id} is a {self.record.job_type} job: it cannot be held as a mark job")
        return "mark"

    async def complete(self, result: MarkJobResult, instrument: Sequence[Instrument] | None = None) -> None:
        """Settle: `job:complete`, with what a `mark` job reports, and how its commits were established."""
        self._settling(JOB_COMPLETE.name)
        completed = MarkJobCompleteCommand(
            resource_id=self.resource_id,
            job_id=self.job_id,
            job_type="mark",
            attempt=self.attempt,
            result=result,
            durability=self._durability,
            instrument=carried(instrument),
        )
        try:
            await self._said(JOB_COMPLETE, completed)
        finally:
            self._holder.released(self, True)


@final
class HeldYieldJob(_Held):
    """A `yield` job this worker holds, from its claim until it settles it.

    Each settle says the outcome and releases the job together; a second is
    refused. A settle the gateway did not take still releases the job, and
    raises.
    """

    def __init__(
        self, holder: _Holder, claimed: JobRunning, description: GenerationJobParams, cancelled: Variable[bool], trace: TraceCarrier
    ) -> None:
        super().__init__(holder, claimed, _anchor_of(description), cancelled, trace)
        self.description: Final = description
        """The job's params as the worker read them, a `yield` job's, without what the dispatcher adds (WORKER-CONTRACT R3).

        Whoever holds the job reads its params here, never from `params` again.
        """

    @property
    @override
    def job_type(self) -> Literal["yield"]:
        if self.record.job_type != "yield":
            raise RuntimeError(f"Job {self.job_id} is a {self.record.job_type} job: it cannot be held as a yield job")
        return "yield"

    async def complete(self, result: YieldJobResult, instrument: Sequence[Instrument] | None = None) -> None:
        """Settle: `job:complete`, with what a `yield` job reports, and how its commits were established."""
        self._settling(JOB_COMPLETE.name)
        completed = YieldJobCompleteCommand(
            resource_id=self.resource_id,
            job_id=self.job_id,
            job_type="yield",
            attempt=self.attempt,
            annotation_id=self.annotation_id,
            result=result,
            durability=self._durability,
            instrument=carried(instrument),
        )
        try:
            await self._said(JOB_COMPLETE, completed)
        finally:
            self._holder.released(self, True)


type HeldJob = HeldMarkJob | HeldYieldJob
"""A job this worker holds, as its verb's: a completion is its verb's, so `job_type` is read before `complete` is called."""


@final
class Claims:
    """A worker's claims, from `job.claim`: each job the worker comes to hold, one at a time, and each claim it was refused.

    Iterated (`async for`). The next job is claimed when the one held is
    settled, and a refusal does not end the iteration: the worker waits for
    its next idle moment, and what the refusal means is its host's to judge.
    While nobody reads, every job claimed is kept for the next read and, of
    the refusals, the latest `ERRORS_KEPT_FOR_FIRST_READER_COUNT`, in order,
    the oldest dropped beyond them. Claiming begins when the claims are first
    read. It ends when `aclose` is called, which leaving `async with` does,
    or when the transport's stream ends; a job still held when it is stopped
    is failed first. What a held job says of itself is sent over `wire`, the
    client's bus over `transport`.
    """

    def __init__(
        self,
        transport: Transport,
        wire: Bus,
        run: Callable[[Coroutine[object, object, None]], asyncio.Task[None]],
        accepts: Sequence[JobFilter],
        *,
        job_claim_timeout_ms: int = JOB_CLAIM_TIMEOUT_MS,
        held_job_stall_ms: int = HELD_JOB_STALL_MS,
        held_job_stall_check_ms: int = HELD_JOB_STALL_CHECK_MS,
        mark_commit_timeout_ms: int = MARK_COMMIT_TIMEOUT_MS,
    ) -> None:
        self._transport: Final = transport
        self._spawn: Final = run
        """Runs a task as the client's: one that has ended by the time the client has closed."""
        self._accepts: Final = tuple(accepts)
        self._filters: Final = tuple(_FILTER.dump_python(accepted, mode="json", by_alias=True, exclude_none=True) for accepted in accepts)
        """Each filter as the wire carries it, which is what an announcement is compared with."""
        self._job_claim_timeout_ms: Final = job_claim_timeout_ms
        self._held_job_stall_ms: Final = held_job_stall_ms
        self._held_job_stall_check_ms: Final = held_job_stall_check_ms
        self._holder: Final = _Holder(
            transport=transport,
            wire=wire,
            mark_commit_timeout_ms=mark_commit_timeout_ms,
            filters=self._filters,
            active=self._active,
            released=self._released,
        )
        self._refused: Final = Latest[ClaimRefusal]()
        """The refusals not read yet. Nothing is claimed while a job is held, so each is older than a job claimed and not read yet."""
        self._claimed: HeldJob | None = None
        """The job claimed and not read yet."""
        self._handing: Final = asyncio.Event()
        """Set when a refusal or a job is handed out, and when the claiming ends: the reader looks again."""
        self._tasks: Final[set[asyncio.Task[None]]] = set()
        self._claim_in_flight: asyncio.Task[None] | None = None
        self._listening: Final[list[Events[Frame | FrameRefusal]]] = []
        self._stalls: Final = KeptForFirstReader[HeldJobStall]()
        self._begun = False
        self._stopped = False
        self._held: HeldJob | None = None
        self._cancelling: Variable[bool] | None = None
        """What tells the held job that a cancellation named it."""
        self._stall_reported = False
        # The loop's two bits: one claim in flight at a time, and a wake-up that
        # arrived during it, honoured with exactly one more claim.
        self._claiming = False
        self._wake_pending = False
        self._last_queued_event_at: datetime | None = None
        self._last_claim_at: datetime | None = None
        self._last_finished_at: datetime | None = None
        self._last_activity_at: datetime | None = None
        self._active_at: float | None = None
        """When the work was last active, by the loop's clock, which a silence is measured on."""
        self._held_since: datetime | None = None
        self._jobs_completed = 0

    # ── What a held job asks ────────────────────────────────────

    def _active(self) -> None:
        """The work showed it is alive."""
        self._last_activity_at = datetime.now(UTC)
        self._active_at = asyncio.get_running_loop().time()

    def _released(self, job: _Held, completed: bool) -> None:
        """`job` is settled, and no longer held."""
        if self._held is not job:
            return
        self._active()
        self._last_finished_at = self._last_activity_at
        self._held = None
        if self._cancelling is not None:
            # Settled: no cancellation will be signalled to it now, and whoever watches for one is told so.
            self._cancelling.end()
        self._cancelling = None
        self._held_since = None
        if completed:
            self._jobs_completed += 1
        self._pull()

    # ── The loop ────────────────────────────────────────────────

    def _run(self, work: Coroutine[object, object, None]) -> asyncio.Task[None]:
        task = self._spawn(work)
        self._tasks.add(task)
        task.add_done_callback(self._tasks.discard)
        return task

    def _begin(self) -> None:
        transport = self._transport
        unnamed = [channel for channel in JOB_CLAIM_CHANNELS if not transport.is_subscribed(channel)]
        if unnamed:
            raise BusRequestError(
                "bus.unsubscribed",
                f"This transport's stream does not name {', '.join(unnamed)}: a worker on it would never be answered, "
                "woken or told of a cancellation. Give the transport JOB_CLAIM_CHANNELS.",
            )
        # Both broadcasts are read as they come, and not as this SDK types them:
        # the comparison of an announcement with a filter knows no field by
        # name, so a job this SDK cannot type still wakes a worker whose claim
        # it matches.
        announced, cancellations = transport.frames(JOB_QUEUED.name), transport.frames(JOB_CANCEL_REQUESTED.name)
        self._listening.extend((announced, cancellations))
        self._run(self._hear_announcements(announced))
        self._run(self._hear_cancellations(cancellations))
        self._run(self._watch_the_stream())
        self._run(self._look_for_stalls())

    async def _hear_announcements(self, announced: Events[Frame | FrameRefusal]) -> None:
        async for frame in announced:
            # Every announcement received is stamped, before any filtering, a refused one among them.
            self._last_queued_event_at = datetime.now(UTC)
            # What cannot be read cannot be compared with a filter: a refused one wakes the worker as a matching one does.
            if isinstance(frame, FrameRefusal) or any(job_matches_filter(accepted, frame.payload) for accepted in self._filters):
                self._pull()
        # The stream has ended: nothing more can be claimed.
        self._end()

    async def _hear_cancellations(self, cancellations: Events[Frame | FrameRefusal]) -> None:
        async for frame in cancellations:
            if isinstance(frame, FrameRefusal):
                # A frame refused names no job to cancel.
                continue
            # A cancellation is the held job's only when it names it, and one
            # that arrives after the settle signals nothing.
            held, cancelling = self._held, self._cancelling
            if held is not None and cancelling is not None and not held.settled and frame.payload.get("jobId") == held.job_id:
                cancelling.set(True)

    async def _watch_the_stream(self) -> None:
        # The stream opening again is a change to `open` after the first
        # observation. The first observation decides whether the first claim
        # is made now or waits for the stream to open: a claim on a closed
        # stream would only be refused here.
        state = self._transport.state
        was_open = state.value == "open"
        if was_open:
            self._pull()
        async for now in state:
            is_open = now == "open"
            if is_open and not was_open:
                self._pull()
            was_open = is_open

    async def _look_for_stalls(self) -> None:
        while True:
            await asyncio.sleep(self._held_job_stall_check_ms / 1000)
            held = self._held
            if held is None or self._stall_reported or self._active_at is None:
                continue
            if self._last_activity_at is None or self._held_since is None:
                continue
            silent_for_ms = int((asyncio.get_running_loop().time() - self._active_at) * 1000)
            if silent_for_ms <= self._held_job_stall_ms:
                continue
            self._stall_reported = True
            self._stalls.deliver(
                HeldJobStall(
                    job_id=held.job_id,
                    job_type=held.job_type,
                    held_since=instant(self._held_since),
                    last_activity_at=instant(self._last_activity_at),
                    silent_for_ms=silent_for_ms,
                    threshold_ms=self._held_job_stall_ms,
                )
            )

    def _pull(self) -> None:
        """One idle moment: ask once, or remember that we were asked to."""
        if self._stopped or self._held is not None:
            # Holding a job: the settle claims. Nothing to remember.
            return
        if self._claiming:
            self._wake_pending = True
            return
        self._claiming = True
        self._wake_pending = False
        self._claim_in_flight = self._run(self._claim())

    async def _claim(self) -> None:
        # In no trace: the claim, and the reading of its answer. The task
        # this runs in began in whatever span was current at the idle moment.
        with telemetry.untraced():
            handed = await self._claim_next()
            self._claiming = False
            if self._stopped:
                # Answered after the worker stopped: the job is this worker's at
                # the dispatcher, and nobody here will run it.
                if isinstance(handed, HeldMarkJob | HeldYieldJob):
                    await _fail_for(handed, _STOPPED_WHILE_HELD)
                return
            if isinstance(handed, _NotItsParams):
                # Failed at once, the job is settled: the worker goes on claiming.
                self._pull()
                return
            if isinstance(handed, HeldMarkJob | HeldYieldJob):
                self._active()
                self._last_claim_at = self._last_activity_at
                self._held_since = self._last_activity_at
                self._stall_reported = False
                # A wake-up that arrived during the claim is moot: the settle claims.
                self._wake_pending = False
                self._held = self._claimed = handed
                self._handing.set()
                return
            if handed is not None:
                self._refused.append(handed)
                self._handing.set()
            if self._wake_pending:
                self._wake_pending = False
                self._pull()

    async def _claim_next(self) -> HeldJob | ClaimRefusal | _NotItsParams | None:
        """Ask once: the job claimed, the refusal, a job failed at once, or nothing when nothing is pending.

        A claim names fields of the job description, never a job id. A reply
        that does not read as a claimed job is refused here and never run
        (WORKER-CONTRACT C9): it names no job id, no job type or no
        parameters. One whose params are not its job type's is failed here
        and never run (R3): params that are wrong are wrong at every attempt.
        """
        try:
            answer = await answer_of(self._transport, JOB_CLAIM, JobClaimCommand(accepts=list(self._accepts)), self._job_claim_timeout_ms)
        except BusRequestError as refused:
            if refused.code == "bus.none-pending":
                return None
            return ClaimRefusal(code=refused.code, message=refused.message)
        except XynologError as error:
            return ClaimRefusal(code=None, message=error.message)
        claimed = answer.payload.response
        metadata = claimed.metadata
        # A reply that arrived in no trace, and whose arrival no tracer recorded, begins one of its own, here, which the job is in (T1).
        trace = telemetry.begun() if answer.trace is None else answer.trace
        description = _description_of(metadata.type, claimed.params)
        if isinstance(description, _NotItsParams):
            failed = JobFailCommand(
                resource_id=claimed.params.resource_id,
                job_id=metadata.id,
                job_type=metadata.type,
                attempt=_attempt_of(metadata.retry_count),
                error=description.error,
                failure_class="deterministic",
                will_retry=will_retry_after(metadata.retry_count, metadata.max_retries, "deterministic"),
            )
            # Said in the job's trace (T1). One that cannot be said is not
            # said: the dispatcher's sweep concludes the job.
            with telemetry.continuing(trace), suppress(XynologError):
                await self._holder.wire.emit(JOB_FAIL, failed)
            return description
        self._cancelling = Variable[bool](False)
        if isinstance(description, GenerationJobParams):
            return HeldYieldJob(self._holder, claimed, description, self._cancelling, trace)
        return HeldMarkJob(self._holder, claimed, description, self._cancelling, trace)

    def _end(self) -> None:
        """Nothing more is claimed or handed out, and what watched for an idle moment stops watching."""
        if self._stopped:
            return
        self._stopped = True
        self._handing.set()
        current = asyncio.current_task()
        for task in self._tasks:
            # A claim in flight is left to be answered: a job it is answered
            # with is failed, and not left held by nobody.
            if task is not current and task is not self._claim_in_flight:
                task.cancel()

    # ── What its reader has ─────────────────────────────────────

    def __aiter__(self) -> Self:
        return self

    async def __anext__(self) -> HeldJob | ClaimRefusal:
        if not self._begun:
            self._begun = True
            self._begin()
        while True:
            if self._refused:
                return self._refused.popleft()
            claimed, self._claimed = self._claimed, None
            # Claimed, and failed by the worker's stop before anybody read it.
            if claimed is not None and not claimed.settled:
                return claimed
            if self._stopped:
                raise StopAsyncIteration
            self._handing.clear()
            await self._handing.wait()

    def vitals(self) -> WorkerVitals:
        """What this worker can say of itself now."""
        held = self._held
        return WorkerVitals(
            last_queued_event_at=_instant_or_none(self._last_queued_event_at),
            last_claim_at=_instant_or_none(self._last_claim_at),
            last_finished_at=_instant_or_none(self._last_finished_at),
            last_activity_at=_instant_or_none(self._last_activity_at),
            active_job=None
            if held is None or self._held_since is None
            else WorkerActiveJob(job_id=held.job_id, type=held.job_type, since=instant(self._held_since)),
            jobs_completed=self._jobs_completed,
        )

    def stalled(self) -> Events[HeldJobStall]:
        """Each stall found: a held job that has shown no activity for `held_job_stall_ms`, reported once.

        Its first reader is given first the latest
        `ERRORS_KEPT_FOR_FIRST_READER_COUNT` found before it came, in the
        order they were found, the oldest beyond them dropped; every later
        one, what is found from then on. It ends as `aclose` returns, once a
        job still held has been failed, and what is still kept then is
        dropped: a reader that comes after is given nothing.
        """
        return self._stalls.listen()

    async def aclose(self) -> None:
        """Stop claiming.

        A job still held is failed first, and this returns once that has been
        said, or could not be. A claim in flight is waited for, up to its
        timeout: a job it is answered with is failed too.
        """
        held = self._held
        self._end()
        if held is not None:
            await _fail_for(held, _STOPPED_WHILE_HELD)
        current = asyncio.current_task()
        await asyncio.gather(*(task for task in self._tasks if task is not current), return_exceptions=True)
        for listening in self._listening:
            await listening.aclose()
        self._listening.clear()
        self._stalls.close()

    async def __aenter__(self) -> Self:
        return self

    async def __aexit__(self, kind: type[BaseException] | None, error: BaseException | None, trace: TracebackType | None) -> None:
        await self.aclose()
