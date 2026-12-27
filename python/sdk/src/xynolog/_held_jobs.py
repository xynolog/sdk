"""A job a worker holds, from its claim until its attempt is over, as its code has it."""

import asyncio
from collections.abc import Callable, Coroutine, Mapping, Sequence
from contextlib import AbstractContextManager
from dataclasses import dataclass
from types import TracebackType
from typing import Final, Literal, Self, TypeAliasType, assert_never, final, override

from pydantic import JsonValue, TypeAdapter

from xynolog import telemetry
from xynolog._held_job import HeldJobRecordMembers
from xynolog._instrument import carried
from xynolog._job_end import End, EndWaits, follows, job_error
from xynolog._job_in_hand import Holding
from xynolog._worker import At, Own
from xynolog.channel import Channel
from xynolog.channels import JOB_CHECKPOINT, JOB_REPORT_PROGRESS, JOB_SETTLE
from xynolog.errors import BusRequestError, TransportError
from xynolog.identifiers import JobId, ResourceId
from xynolog.job_description import asked_for
from xynolog.job_filter import job_matches_filter
from xynolog.model import WireModel, json_text, stated, written
from xynolog.operations import MARK_COMMIT
from xynolog.required import decoded_as, said
from xynolog.types import (
    Annotation,
    CompletedJobSettleCommand,
    FailedJobSettleCommand,
    Fault,
    HeldJobRecord,
    Instrument,
    JobAttempt,
    JobCheckpoint,
    JobCheckpointCommand,
    JobClaimReply,
    JobFailure,
    JobParams,
    JobProgress,
    JobReached,
    JobReply,
    JobReportProgressCommand,
    JobSettleCommand,
    JobType,
    MarkCommitCommand,
    MarkJobParams,
    MarkJobResult,
    ReleasedJobSettleCommand,
    TraceCarrier,
    YieldJobParams,
    YieldJobResult,
)
from xynolog.watched import Variable, Watched

__all__ = ["HeldJob", "HeldMarkJob", "HeldYieldJob", "give_back", "held"]

_LET_GO_UNSETTLED: Final = "The worker let go of the job without settling it"
"""The error of an attempt whose job was left before it was ended."""

_MARK_PARAMS: Final = TypeAdapter[MarkJobParams](MarkJobParams)
_YIELD_PARAMS: Final = TypeAdapter[YieldJobParams](YieldJobParams)


class _Held(HeldJobRecordMembers):
    """What a held job is, whatever its verb."""

    def __init__(self, own: Own, holding: Holding) -> None:
        self.record = holding.record
        """The job as its claim handed it."""
        self._own: Final = own
        self._holding: Final = holding
        self.trace: Final = holding.trace
        """The trace the job is run in: the one its reply arrived in, or, for a reply that arrived in none, one begun for the job alone
        where its reply was read (WORKER-CONTRACT T1). Every message the job sends is sent in it, wherever it is sent from.

        A block that holds the job with `async with` runs in it. It is a
        value, for what is done for the job where that block does not reach.
        """
        self._entered: Final[list[AbstractContextManager[None]]] = []
        """The job's trace, held once for each block that holds the job and has not been left."""
        described: Mapping[str, JsonValue] = {"jobType": self.record.job_type, "params": written(self.record.params)}
        self.accepted: Final = any(job_matches_filter(accepted, described) for accepted in own.filters)
        """Whether a filter of its worker's accepts the job. The dispatcher hands out only what one does, so a job none accepts is one
        the two disagree about."""

    @property
    def cancelled(self) -> Watched[bool]:
        """Whether the work should stop: the answer now, and the change to it.

        Somebody asked for a stop, or the attempt is over at the queue. The
        work stops where it can, and the worker says `release`.
        """
        return self._holding.cancelled

    @property
    def settled(self) -> bool:
        """Whether the attempt has been ended here: completed, failed or released."""
        return self._holding.settled

    def _already_settled(self, saying: str) -> TransportError:
        return TransportError("error", f"Job {self.job_id} is already settled: it cannot say {saying}")

    def _at(self, saying: str) -> At:
        """The claims its messages go by: the client its worker is given to now."""
        if self._holding.settled:
            raise self._already_settled(saying)
        if self._own.at is None:
            raise BusRequestError("bus.closed", f"Job {self.job_id} is held by a worker that no client has: it cannot say {saying}")
        return self._own.at

    async def _say[P: WireModel](self, channel: Channel[P], payload: P) -> None:
        """One of the job's messages that awaits no answer, sent in the job's trace. Counts as activity."""
        at = self._at(channel.name)
        self._own.active()
        with telemetry.in_trace(self.trace):
            await at.links.wire.emit(channel, payload)

    async def progress(self, progress: JobProgress) -> None:
        """`job:report-progress`. Counts as activity."""
        await self._say(JOB_REPORT_PROGRESS, JobReportProgressCommand(job_id=self.job_id, attempt=self.attempt, progress=stated(progress)))

    async def checkpoint(self, checkpoint: JobCheckpoint) -> None:
        """`job:checkpoint`: what a later attempt resumes from. Counts as activity.

        The units finished, and the furthest each unit begun got, a finished
        unit's cursor where it ended.
        """
        await self._say(
            JOB_CHECKPOINT,
            JobCheckpointCommand(
                job_id=self.job_id,
                attempt=self.attempt,
                completed_units=checkpoint.completed_units,
                unit_cursors=checkpoint.unit_cursors,
            ),
        )

    def commit(
        self, resource_id: ResourceId, annotations: Sequence[Annotation], instrument: Sequence[Instrument] | None = None
    ) -> Coroutine[object, object, None]:
        """`mark:commit` for this job. Awaited, it returns once the record has answered that it holds the batch. Counts as activity.

        The gateway taking the message says nothing of the record: a record
        that is down discards a batch the gateway accepted, and a job that
        counted the batch as done would report work that never landed. So the
        commit waits for the record's own answer.

        Where none comes, or one that cannot be read, the batch is sent
        again, for up to twice `mark_commit_timeout_ms`. It may be on the
        record already, and is then recorded once all the same: an annotation
        is recorded once, by its `id`. The record's refusal fails the commit
        at once, with its reason. Any other failure is the last sending's
        own, and the record may hold the batch in spite of it.

        A commit still waiting when the attempt is ended, or its worker
        stops, ends then, as `bus.closed`. To abandon one, cancel the task
        that awaits it: the batch is not sent again, and the job is still
        held.

        The batch is taken at this call. What its caller does with the list
        afterwards changes nothing that is sent, even before the commit is
        awaited.
        """
        return self._commit(
            MarkCommitCommand(
                resource_id=resource_id,
                annotations=list(annotations),
                job_id=self.job_id,
                attempt=self.attempt,
                instrument=carried(instrument),
            )
        )

    async def _commit(self, batch: MarkCommitCommand) -> None:
        at = self._at(MARK_COMMIT.request.name)
        if not batch.annotations:
            # A batch of no annotations is no commit: there is nothing to establish.
            return
        self._own.active()
        # In a task of its own, which the attempt's end can end and leave its
        # caller running. A cancellation of the caller ends it too, and is
        # raised here once it has ended.
        establishing = at.links.run(self._establish(at, batch))
        self._holding.committing.add(establishing)
        establishing.add_done_callback(self._holding.committing.discard)
        await asyncio.gather(establishing, return_exceptions=True)
        if establishing.cancelled():
            what = "The attempt was ended" if self.settled else "The worker stopped"
            raise BusRequestError("bus.closed", f"{what} while {MARK_COMMIT.request.name} of job {self.job_id} waited for the record")
        establishing.result()

    async def _establish(self, at: At, batch: MarkCommitCommand) -> None:
        """Send `batch` until the record answers for it, or until twice `mark_commit_timeout_ms` is spent (WORKER-CONTRACT A5).

        Each sending is a request of its own, in the job's trace. A commit
        that is over raises what its last sending raised.
        """
        loop = asyncio.get_running_loop()
        each_ms = at.waits.mark_commit_ms
        ends = loop.time() + 2 * each_ms / 1000
        timed_out = unread = False
        while True:
            within_ms = min(each_ms, max(0, round((ends - loop.time()) * 1000)))
            try:
                with telemetry.in_trace(self.trace):
                    await at.links.wire.request(MARK_COMMIT, batch, timeout_ms=within_ms)
                return
            except (BusRequestError, TransportError) as failed:
                if failed.code == "bus.timeout":
                    if timed_out or within_ms < each_ms:
                        raise
                    timed_out, again_ms = True, 0
                elif follows(failed):
                    again_ms = at.waits.mark_commit_again_ms
                elif failed.code == "error" and not unread:
                    unread, again_ms = True, at.waits.mark_commit_again_ms
                else:
                    raise
                if loop.time() + again_ms / 1000 >= ends:
                    raise
                await asyncio.sleep(again_ms / 1000)
                # A wait can run past its end, and then past the commit's.
                if loop.time() >= ends:
                    raise

    async def fail(self, error: str, failure: JobFailure | None = None, instrument: Sequence[Instrument] | None = None) -> JobReply:
        """End the attempt: it could not be done, for `error`.

        `failure` is what the worker knows beside the error: the failure's
        class, and what the job had reached. The queue decides whether the job
        is tried again, and the answer shows it.
        """
        known = JobFailure() if failure is None else failure
        return await self._settle(
            FailedJobSettleCommand(
                job_id=self.job_id,
                attempt=self.attempt,
                outcome="failed",
                error=job_error(error),
                failure_class=known.failure_class,
                completed_units=known.completed_units,
                unit_cursors=known.unit_cursors,
                instrument=carried(instrument),
            )
        )

    async def release(self, reached: JobReached | None = None, instrument: Sequence[Instrument] | None = None) -> JobReply:
        """End the attempt: let go of the job, once the work has stopped.

        With what it reached: the units it finished, and the furthest each
        unit begun got, a finished unit's cursor where it ended. The job is
        cancelled when a stop was asked for, and otherwise waits for somebody
        again, with no retry spent.
        """
        known = JobReached() if reached is None else reached
        return await self._settle(
            ReleasedJobSettleCommand(
                job_id=self.job_id,
                attempt=self.attempt,
                outcome="released",
                completed_units=known.completed_units,
                unit_cursors=known.unit_cursors,
                instrument=carried(instrument),
            )
        )

    async def _settle(self, command: JobSettleCommand) -> JobReply:
        """End the attempt. The worker's claims say it until it is answered, so a caller that waits no longer takes nothing back.

        It is said in the trace it was called in, where that is the job's.
        """
        # What JSON writes no such value of is refused here, where whoever gave it is told, and the job is still theirs to end.
        json_text(JOB_SETTLE.encode(command))
        with telemetry.in_trace(self.trace):
            context = telemetry.active()
        answer = self._holding.settle(command, self.trace if context is None else context)
        if answer is None:
            # Ended before: by its code, or by its worker's stop, which gave it back while the work went on.
            raise self._already_settled(JOB_SETTLE.name)
        if self._own.at is None:
            self._holding.answered(None)
        else:
            self._own.at.tell("given")
        answered = await asyncio.shield(answer)
        match answered:
            case JobReply():
                return answered
            case None:
                raise BusRequestError(
                    "bus.closed",
                    f"The client closed before the end of job {self.job_id} was answered: the next one its worker is given to says it",
                )
            case _:
                raise answered

    async def __aenter__(self) -> Self:
        # The block runs in the trace the job's reply arrived in.
        entered = telemetry.continuing(self.trace)
        entered.__enter__()
        self._entered.append(entered)
        return self

    async def __aexit__(self, kind: type[BaseException] | None, error: BaseException | None, trace: TracebackType | None) -> None:
        self._entered.pop().__exit__(kind, error, trace)
        # Left without an end: nobody will give it one. It is ended as failed, of no class: code that lets go of its job has
        # not done it, and the job's budget says whether it is tried again.
        let_go = FailedJobSettleCommand(job_id=self.job_id, attempt=self.attempt, outcome="failed", error=job_error(_LET_GO_UNSETTLED))
        if self._holding.settle(let_go, self.trace) is not None and self._own.at is not None:
            self._own.at.tell("given")


@final
class HeldMarkJob(_Held):
    """A `mark` job this worker holds, from its claim until its attempt is over.

    `complete`, `fail` and `release` each end the attempt, and there is no
    ending it twice. Each returns what the queue answered.
    """

    def __init__(self, own: Own, holding: Holding, description: MarkJobParams) -> None:
        super().__init__(own, holding)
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

    async def complete(self, result: MarkJobResult, instrument: Sequence[Instrument] | None = None) -> JobReply:
        """End the attempt: the job is done, with what a `mark` job reports."""
        return await self._settle(
            CompletedJobSettleCommand(
                job_id=self.job_id, attempt=self.attempt, outcome="completed", result=stated(result), instrument=carried(instrument)
            )
        )


@final
class HeldYieldJob(_Held):
    """A `yield` job this worker holds, from its claim until its attempt is over.

    `complete`, `fail` and `release` each end the attempt, and there is no
    ending it twice. Each returns what the queue answered.
    """

    def __init__(self, own: Own, holding: Holding, description: YieldJobParams) -> None:
        super().__init__(own, holding)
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

    async def complete(self, result: YieldJobResult, instrument: Sequence[Instrument] | None = None) -> JobReply:
        """End the attempt: the job is done, with what a `yield` job reports.

        That is how its resource was written, what became of the anchored
        text it was to add, or a decline.
        """
        return await self._settle(
            CompletedJobSettleCommand(
                job_id=self.job_id, attempt=self.attempt, outcome="completed", result=stated(result), instrument=carried(instrument)
            )
        )


type HeldJob = HeldMarkJob | HeldYieldJob
"""A job this worker holds, as its verb's: a completion is its verb's, so `job_type` is read before `complete` is called."""


# ── A claim's answer, read ──────────────────────────────────────────────


@final
@dataclass(frozen=True, slots=True)
class _NotItsParams:
    """The params of a claimed job that are not its job type's (WORKER-CONTRACT R3): its attempt is ended at once, and never run."""

    error: str
    """What its end says: the schema the params are not, and their first fault."""


def _read[P](
    job_type: JobType, declared: TypeAliasType | type[WireModel], decode: Callable[[JsonValue], P], asked: JsonValue
) -> P | _NotItsParams:
    read = decoded_as(declared, asked, decode)
    if not isinstance(read, Fault):
        return read
    return _NotItsParams(f"the params of a `{job_type}` job are not `{declared.__name__}`'s: {said(read)}")


def _handed_over(own: Own, holding: Holding) -> HeldJob | _NotItsParams:
    """The job of `holding` as its verb's, its params read as its job type's schema states them."""
    job_type, asked = holding.record.job_type, asked_for(holding.record.params)
    match job_type:
        case "mark":
            mark = _read(job_type, MarkJobParams, _MARK_PARAMS.validate_python, asked)
            return mark if isinstance(mark, _NotItsParams) else HeldMarkJob(own, holding, mark)
        case "yield":
            made = _read(job_type, YieldJobParams, _YIELD_PARAMS.validate_python, asked)
            return made if isinstance(made, _NotItsParams) else HeldYieldJob(own, holding, made)
        case _:
            assert_never(job_type)


def held(own: Own, claimed: JobClaimReply, trace: TraceCarrier | None) -> tuple[Holding, HeldJob | None]:
    """The attempt the claim of `own` was answered with, and the job, for its code.

    It is in the trace its answer arrived in, or, when it arrived in none, one
    of its own, begun here (WORKER-CONTRACT T1). There is no job where the
    params are not its job type's: the attempt is ended here, and never run
    (R3). Params that are wrong are wrong at every attempt.
    """
    metadata, params = claimed.job.metadata, claimed.job.params
    if claimed.context is not None:
        # What a `yield` job is to make its resource from stands beside the job, and is held with the rest of its params (R1).
        params = JobParams.model_validate({**written(params), "context": written(claimed.context)})
    record = HeldJobRecord(
        job_id=metadata.id,
        job_type=metadata.type,
        resource_id=params.resource_id,
        params=params,
        attempt=claimed.job.attempt,
        # Both appear on the metadata once an attempt has checkpointed. Absent, each is empty.
        completed_units=metadata.completed_units or [],
        unit_cursors=metadata.unit_cursors or {},
        retry_count=metadata.retry_count,
        max_retries=metadata.max_retries,
    )
    holding = Holding(
        record,
        telemetry.begun() if trace is None else trace,
        revision=metadata.revision,
        stop_asked_for=claimed.job.cancel_requested is not None,
    )
    job = _handed_over(own, holding)
    if not isinstance(job, _NotItsParams):
        return holding, job
    failed = FailedJobSettleCommand(
        job_id=record.job_id, attempt=record.attempt, outcome="failed", error=job_error(job.error), failure_class="deterministic"
    )
    holding.settle(failed, holding.trace)
    return holding, None


async def give_back(at: At, job_id: JobId, attempt: JobAttempt) -> None:
    """Give back an attempt nobody here has the job of. It is said once."""
    released = ReleasedJobSettleCommand(job_id=job_id, attempt=attempt, outcome="released")
    waits = EndWaits(answer_ms=at.waits.job_claim_ms, again_ms=0)
    await End(released, telemetry.begun()).say(at.links.wire, waits, Variable[bool](True))
