"""Following a job from its creation to its end (`protocol/contract/JOBS.md` § Following a job).

A job's progress and its end reach the client that created it as passing
frames: a stream that is down when one is published does not carry it later.
So a follower that has heard nothing of its job for the client's
`job_silence_ms` asks for the job's status, and asks again every
`job_status_poll_ms` until the job says something or its status is an end.

The follower listens before it creates the job: a frame of the job can be
read from the stream beside the reply that names it. Frames that arrive before
the job's id is known are held, and the job's are then handled in the order
they came. The reply itself is the follower's first event: it names the job,
to `job.cancel` and to `job.status`.

A frame of the lifecycle refused, by the transport or as its channel's,
names no job: it is reported as `JobEventRefused`, held as the job's frames are
until the job has its id, and is no word of the job. It starts neither the
silence nor a stall deadline again, so a follower whose job's end was refused
learns the end from the job's status.

An ask for the job's status that fails is asked again at the next
`job_status_poll_ms` when the retry table's `follow` rule names its code
(`xynolog.retry.FOLLOW`). Any other failure ends the follower with it, a
`BusRequestError` or a `TransportError` under its `RequestFailureCode`, and the
job is not cancelled: the follower is what ends.

A failure the queue will retry is reported and followed past: the job is not
over. A failure it will not retry ends the follower with `job.failed`. The
dispatcher concludes a job itself where no worker says how it ended, with a
`job:conclude`: a cancellation ends the follower with `job.cancelled`, and the
conclusion of a job whose worker went silent is read as the `job:fail` it
stands for. A follower given a stall deadline that hears nothing for that long
asks for the cancellation and ends with `job.stalled`.

A job completes as its verb's jobs do: a `mark` job with a
`MarkJobCompleteCommand`, a `yield` job with a `YieldJobCompleteCommand`. The
follower of a job is told which, and reads the completion as that one, whether
it heard it or learned it from the job's status. A completion that is another
verb's is not the job's failure: it is an answer that is not the protocol's,
and ends the follower with a `TransportError`.

What the caller holds is a `Delegation`: the job's events as it goes, and its
completion.
"""

import asyncio
from collections.abc import AsyncIterator, Callable, Generator
from typing import Final, final

from pydantic import JsonValue, TypeAdapter, ValidationError

from xynolog.bus import Heard, heard
from xynolog.channel import Channel
from xynolog.channels import JOB_COMPLETE, JOB_CONCLUDE, JOB_FAIL, JOB_REPORT_PROGRESS
from xynolog.errors import BusRequestError, JobError, TransportError, XynologError
from xynolog.identifiers import JobId
from xynolog.model import WireModel, written
from xynolog.namespaces.links import Links
from xynolog.operations import JOB_CANCEL_REQUESTED, JOB_CREATE, JOB_STATUS_REQUESTED
from xynolog.required import decoded_as, said
from xynolog.retry import FOLLOW, RetryFacts
from xynolog.running import Running
from xynolog.transport import Frame
from xynolog.types import (
    CancelledJobConclusion,
    FailedJobConclusion,
    Fault,
    FrameRefusal,
    Job,
    JobCancelled,
    JobCancelRequest,
    JobComplete,
    JobCompleteCommand,
    JobCreateCommand,
    JobCreatedResult,
    JobEvent,
    JobEventComplete,
    JobEventCreated,
    JobEventFailed,
    JobEventProgress,
    JobEventRefused,
    JobEventRefusedData,
    JobFailCommand,
    JobFailed,
    JobPending,
    JobReportProgressCommand,
    JobRunning,
    JobStatusRequest,
    JobStoredResultEmpty,
    JobType,
    RequestFailureCode,
)

__all__ = ["Delegation", "follow"]


@final
class Delegation[C: JobCompleteCommand]:
    """A job another party does (`mark.delegate`, `yield_.delegate`), consumed one of two ways, once.

    `C` is the completion its verb's jobs give: `MarkJobCompleteCommand`,
    whose `result` is a `mark` job's counts or a decline, or
    `YieldJobCompleteCommand`, whose `result` is the resource a `yield` job
    made or a decline.

    - Awaited, it gives the job's completion.
    - Iterated (`async for`), it gives every event of the job, the
      completion's the last of them, and ends.

    A job that does not complete is a failure, raised where the completion
    would have been given: a `JobError`, a `BusRequestError` or a
    `TransportError`, whose `code` is a `DelegationFailureCode`. Nothing is sent until it is first awaited or
    iterated, and its caller abandons it by cancelling the task that awaits it
    or reads it: the job goes on, and is followed no more.
    """

    def __init__(self, following: Running[JobEvent[C]]) -> None:
        self._following: Final = following

    async def _completion(self) -> C:
        last = await self._following
        match last:
            case JobEventComplete(data=completion):
                return completion
            case JobEventCreated() | JobEventProgress() | JobEventFailed() | JobEventRefused():
                raise RuntimeError(f"a delegated job ended on a {last.kind} event, not on its completion")

    def __await__(self) -> Generator[object, None, C]:
        return self._completion().__await__()

    def __aiter__(self) -> AsyncIterator[JobEvent[C]]:
        return aiter(self._following)


type _Heard = JobReportProgressCommand | JobCompleteCommand | JobFailCommand | CancelledJobConclusion

# What is said of a job, by channel: by its worker, and by the dispatcher where it concludes the job itself.
_LIFECYCLE: Final = (JOB_REPORT_PROGRESS, JOB_COMPLETE, JOB_FAIL, JOB_CONCLUDE)

# A failed conclusion is a `job:fail` that states more, which reading it as one leaves behind.
_CONCLUDED_AS_FAILED: Final = Channel[JobFailCommand](JOB_CONCLUDE.name, JobFailCommand)


def _said[P: WireModel](read: Heard[P]) -> P | FrameRefusal:
    return read if isinstance(read, FrameRefusal) else read.payload


def _concluded(carried: Frame | FrameRefusal) -> JobFailCommand | CancelledJobConclusion | FrameRefusal:
    """A `job:conclude`, read as the end it names: a cancellation, or the `job:fail` a failed conclusion stands for; or its refusal."""
    conclusion = _said(heard(JOB_CONCLUDE, carried))
    if isinstance(conclusion, FailedJobConclusion):
        return _said(heard(_CONCLUDED_AS_FAILED, carried))
    return conclusion


def _heard(carried: Frame | FrameRefusal) -> _Heard | FrameRefusal:
    """A frame of some job's lifecycle, read as its channel's; or its refusal."""
    match carried.channel:
        case JOB_REPORT_PROGRESS.name:
            return _said(heard(JOB_REPORT_PROGRESS, carried))
        case JOB_COMPLETE.name:
            return _said(heard(JOB_COMPLETE, carried))
        case JOB_FAIL.name:
            return _said(heard(JOB_FAIL, carried))
        case JOB_CONCLUDE.name:
            return _concluded(carried)
        case other:
            raise AssertionError(f"a follower reads the lifecycle of a job, and {other} is not one of its channels")


def _learned[C: JobCompleteCommand](completion: type[C], delegated: JobType, job: JobComplete) -> C:
    """The completion a complete job stands for, read as the delegated verb's.

    A job states its type, and a result of any verb's. What it states is
    given to the verb's own shape to read: nothing here says which result is
    which verb's.
    """
    stated: dict[str, JsonValue] = {"resourceId": job.params.resource_id, "jobId": job.metadata.id, "jobType": job.metadata.type}
    # A job completed without a result is stored with an empty one: an object that holds nothing.
    if not isinstance(job.result, JobStoredResultEmpty):
        stated["result"] = written(job.result)
    completed = decoded_as(completion, stated, TypeAdapter(completion).validate_python)
    if isinstance(completed, Fault):
        raise TransportError("error", f"The status of job {job.metadata.id} is not a completed {delegated} job's: {said(completed)}")
    return completed


def _job_cancelled(job_id: JobId) -> JobError:
    """How the follower of a job ends once it was cancelled, whether it heard so or learned it from the job's status."""
    return JobError("job.cancelled", "The job was cancelled", job_id=job_id, failure_class=None)


def follow[C: JobCompleteCommand](links: Links, create: JobCreateCommand, completion: type[C], *, stall_ms: int | None) -> Delegation[C]:
    """Create a job and follow it to the completion its verb's jobs give.

    `completion` is that completion's shape. `stall_ms` is how long the job
    may say nothing before its follower gives up on it, when it gives up at
    all.
    """
    return Delegation(Running(lambda report: links.run(_followed(links, create, completion, stall_ms, report))))


async def _status(links: Links, job_id: JobId) -> Job:
    return (await links.request(JOB_STATUS_REQUESTED, JobStatusRequest(job_id=job_id))).response


async def _cancelled(links: Links, job_id: JobId) -> None:
    try:
        await links.request(JOB_CANCEL_REQUESTED, JobCancelRequest(job_id=job_id))
    except XynologError:
        return


async def _followed[C: JobCompleteCommand](
    links: Links,
    create: JobCreateCommand,
    completion: type[C],
    stall_ms: int | None,
    report: Callable[[JobEvent[C]], None],
) -> JobEventComplete[C]:
    loop = asyncio.get_running_loop()
    silence, poll = links.job_silence_ms / 1000, links.job_status_poll_ms / 1000
    stall = None if stall_ms is None else stall_ms / 1000

    # One reader of the job's channels, so the job's frames are heard in the order they were published.
    frames = links.own.frames_among([channel.name for channel in _LIFECYCLE])
    creating: asyncio.Task[JobCreatedResult] | None = asyncio.ensure_future(links.request(JOB_CREATE, create))
    hearing: asyncio.Task[Frame | FrameRefusal | None] = asyncio.ensure_future(anext(frames, None))
    asking: asyncio.Task[Job] | None = None
    job_id: JobId | None = None
    held: list[_Heard | FrameRefusal] = []
    ask_at: float | None = None
    stall_at = None if stall is None else loop.time() + stall
    try:
        while True:
            now = loop.time()
            if stall is not None and stall_at is not None and now >= stall_at:
                # A job whose creation was never answered has no id, and
                # there is nothing to cancel. Asked for on a task of the
                # client's: the follower ends here, and the request must
                # outlive it.
                if job_id is not None:
                    links.run(_cancelled(links, job_id))
                raise JobError(
                    "job.stalled", f"The job stalled: nothing was heard of it within {stall_ms}ms", job_id=job_id, failure_class=None
                )

            waiting: set[asyncio.Task[object]] = {hearing}
            if creating is not None:
                waiting.add(creating)
            if asking is not None:
                waiting.add(asking)
            due = min((at for at in (ask_at, stall_at) if at is not None), default=None)
            done, _ = await asyncio.wait(waiting, timeout=None if due is None else max(due - now, 0), return_when=asyncio.FIRST_COMPLETED)
            now = loop.time()
            to_act_on: list[_Heard | FrameRefusal] = []

            if creating is not None and creating in done:
                created = creating.result()
                creating = None
                job_id = created.response.job_id
                # Ahead of the frames held for it: the job's id is the first thing its follower gives.
                report(JobEventCreated(kind="created", data=created.response))
                ask_at = now + silence
                to_act_on, held = held, []

            if hearing in done:
                frame = hearing.result()
                if frame is None:
                    raise BusRequestError("bus.closed", "The client closed while it was following a job")
                hearing = asyncio.ensure_future(anext(frames, None))
                (held if job_id is None else to_act_on).append(_heard(frame))

            if asking is not None and asking in done:
                answered, asking = asking, None
                failure = answered.exception()
                if failure is not None:
                    # A status that could not be had is asked for again at the next poll when the follow rule says so.
                    # Any other failure ends the follower with its code, and the job is not cancelled.
                    if not isinstance(failure, BusRequestError | TransportError):
                        raise failure
                    code: RequestFailureCode = failure.code
                    if not FOLLOW.retryable(RetryFacts(code=code)):
                        raise failure
                else:
                    job = answered.result()
                    match job:
                        case JobComplete():
                            return JobEventComplete(kind="complete", data=_learned(completion, create.job_type, job))
                        case JobFailed():
                            raise JobError("job.failed", job.error, job_id=job.metadata.id, failure_class=job.failure_class)
                        case JobCancelled():
                            raise _job_cancelled(job.metadata.id)
                        case JobPending() | JobRunning():
                            pass

            if ask_at is not None and now >= ask_at:
                ask_at = now + poll
                if asking is None and job_id is not None:
                    asking = asyncio.ensure_future(_status(links, job_id))

            for message in to_act_on:
                if isinstance(message, FrameRefusal):
                    report(
                        JobEventRefused(
                            kind="refused", data=JobEventRefusedData(channel=message.channel, member=message.member, reason=message.reason)
                        )
                    )
                    continue
                if message.job_id != job_id:
                    continue
                match message:
                    case JobReportProgressCommand():
                        if message.progress is not None:
                            report(JobEventProgress(kind="progress", data=message.progress))
                        ask_at = now + silence
                        stall_at = None if stall is None else now + stall
                    case JobFailCommand():
                        # Absent reads as final: a follower that ends early is seen, one that never ends is not.
                        if message.will_retry is not True:
                            raise JobError("job.failed", message.error, job_id=message.job_id, failure_class=message.failure_class)
                        # The queue re-queues the job and another attempt
                        # continues it. The dead attempt's status is not asked
                        # for: the next attempt's first frame starts the
                        # silence again. The setback was heard, so the stall
                        # deadline starts again: one left running would cancel
                        # the attempt that is coming.
                        ask_at = None
                        stall_at = None if stall is None else now + stall
                        report(JobEventFailed(kind="failed", data=message))
                    case CancelledJobConclusion():
                        raise _job_cancelled(message.job_id)
                    case _:
                        # What is left is that the job completed, read as the delegated verb's completion.
                        try:
                            return JobEventComplete(kind="complete", data=TypeAdapter(completion).validate_python(message))
                        except ValidationError:
                            completed, delegated = message.job_type, create.job_type
                            raise TransportError(
                                "error",
                                f"The job:complete of job {message.job_id} is a {completed} job's, "
                                f"and the job delegated is a {delegated} job",
                            ) from None
    finally:
        left: list[asyncio.Task[object]] = [task for task in (creating, hearing, asking) if task is not None]
        for task in left:
            task.cancel()
        await asyncio.gather(*left, return_exceptions=True)
        await frames.aclose()
