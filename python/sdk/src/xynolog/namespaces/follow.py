"""Following a job from its creation to its end (`protocol/contract/JOBS.md` § Following a job).

A follower gives the job, each time it learns of a change of it. The first is
what the queue answered its `job:create` with. It is told how its job goes,
and never asks because time has passed: it reads the job as the queue has it
after each change (`job:announce`), and gives each copy later than the last it
gave, by its revision. What there is to say of a job is all in it: who holds
it, how far they are, that an attempt is over and why, that a stop was asked
for, and how it ended.

An announcement is a passing frame: a stream that is down when one is
published does not carry it later. So a follower asks for the job's status
when it may have missed something, and at no other time: its stream opened
again after a drop, an announcement was refused, or the queue let go of the
job. It has one ask unanswered at a time, and what has it ask meanwhile, or
before the job has its id, is one more ask, once it can be made.

The follower listens before it creates the job: an announcement of the job can
be read from the stream beside the reply that names it. Those that arrive
before the job's id is known are held, and the job's are given after the
reply.

An ask for the job's status that fails is made again after the client's
`job_ask_again_ms` when the retry table's `follow` rule names its code
(`xynolog.retry.FOLLOW`), or at once when something else has the follower ask.
Any other failure ends the follower with it, a `BusRequestError` or a
`TransportError` whose code is a `DelegationFailureCode`. The job is not
cancelled: the follower is what ends.

A follower ends with its job. One that is complete is given, and the follower
is done. One that failed, or was cancelled, is given, and then the follower
fails, as `job.failed` with the job's error or as `job.cancelled`. An attempt
that failed and is to be tried again is no end: the job waits again. A
follower gives up on no job by itself, however long nothing is said of it:
whoever has it may be a person, who may need days for it.

What the caller holds is a `Delegation`: the job at each change, and as it is
once complete.
"""

import asyncio
import uuid
from collections.abc import AsyncIterator, Callable, Generator
from typing import Final, final

from xynolog.bus import Heard
from xynolog.channels import JOB_ANNOUNCE
from xynolog.errors import BusRequestError, JobError, TransportError
from xynolog.identifiers import JobId, UserId
from xynolog.namespaces.links import Links
from xynolog.operations import JOB_CREATE, JOB_STATUS_REQUESTED
from xynolog.retry import FOLLOW, RetryFacts
from xynolog.running import Running
from xynolog.transport import ConnectionState
from xynolog.types import (
    FrameRefusal,
    Job,
    JobAnnouncement,
    JobCancelled,
    JobComplete,
    JobCreateCommand,
    JobCreatedResult,
    JobDescription,
    JobFailed,
    JobPending,
    JobRunning,
    JobStatusRequest,
)

__all__ = ["Delegation", "asking", "follow"]


@final
class Delegation:
    """A job another party does (`mark.delegate`, `yield_.delegate`), consumed one of two ways, once.

    - Awaited, it gives the job once it is complete.
    - Iterated (`async for`), it gives the job at each change, the complete one
      last, and ends.

    A job that does not complete is a failure, raised where the complete job
    would have been given: a `JobError`, a `BusRequestError` or a
    `TransportError`, whose `code` is a `DelegationFailureCode`. Iterated, it
    gives the job as it ended before it raises a `JobError`. Nothing is sent
    until it is first awaited or iterated, and its caller abandons it by
    cancelling the task that awaits it or reads it: the job goes on, and is
    followed no more.
    """

    def __init__(self, following: Running[Job]) -> None:
        self._following: Final = following

    async def _completion(self) -> JobComplete:
        last = await self._following
        if not isinstance(last, JobComplete):
            raise RuntimeError(f"a delegated job was followed until it was {last.status}, and not until it was complete")
        return last

    def __await__(self) -> Generator[object, None, JobComplete]:
        return self._completion().__await__()

    def __aiter__(self) -> AsyncIterator[Job]:
        return aiter(self._following)


def asking(job: JobDescription, asked_of: UserId | None) -> JobCreateCommand:
    """The asking for `job`, of `asked_of` where somebody is asked by name. Its key is made here: asked for twice, there are two jobs."""
    return JobCreateCommand(key=str(uuid.uuid4()), job=job, asked_of=asked_of)


def follow(links: Links, job: JobDescription, asked_of: UserId | None) -> Delegation:
    """Ask for `job`, and follow it."""
    create = asking(job, asked_of)
    return Delegation(Running(lambda report: links.run(_followed(links, create, report))))


async def _status(links: Links, job_id: JobId) -> Job:
    return (await links.request(JOB_STATUS_REQUESTED, JobStatusRequest(job_id=job_id))).response


@final
class _Given:
    """The job as its follower has given it: each copy later than the last."""

    def __init__(self, report: Callable[[Job], None]) -> None:
        self._report: Final = report
        self._revision = -1

    def give(self, job: Job) -> JobComplete | None:
        """Give `job`, unless it is no later than the last given.

        A complete one is answered, for its follower to end with; one that ended otherwise is raised.
        """
        if job.metadata.revision <= self._revision:
            return None
        self._revision = job.metadata.revision
        match job:
            case JobPending() | JobRunning():
                self._report(job)
                return None
            case JobComplete():
                return job
            case JobFailed():
                self._report(job)
                raise JobError("job.failed", job.error, job_id=job.metadata.id, failure_class=job.failure_class)
            case JobCancelled():
                self._report(job)
                raise JobError("job.cancelled", "The job was cancelled", job_id=job.metadata.id, failure_class=None)


async def _followed(links: Links, create: JobCreateCommand, report: Callable[[Job], None]) -> JobComplete:
    loop = asyncio.get_running_loop()
    announced = links.own.frames(JOB_ANNOUNCE)
    states = aiter(links.transport.state)
    # Read first from before the job is asked for, so each drop after that is noticed.
    connecting: asyncio.Task[ConnectionState | None] | None = asyncio.ensure_future(anext(states, None))
    creating: asyncio.Task[JobCreatedResult] | None = asyncio.ensure_future(links.request(JOB_CREATE, create))
    hearing: asyncio.Task[Heard[JobAnnouncement] | None] = asyncio.ensure_future(anext(announced, None))
    status: asyncio.Task[Job] | None = None
    given = _Given(report)
    job_id: JobId | None = None
    held: list[JobAnnouncement] = []
    has_opened = False
    # Whether something has come up that no ask has been made for since.
    may_have_missed = False
    ask_at: float | None = None
    try:
        while True:
            waiting: set[asyncio.Task[object]] = {task for task in (creating, connecting, hearing, status) if task is not None}
            due = None if ask_at is None else max(ask_at - loop.time(), 0)
            done, _ = await asyncio.wait(waiting, timeout=due, return_when=asyncio.FIRST_COMPLETED)
            copies: list[Job] = []

            if creating is not None and creating in done:
                created = creating.result().response
                creating = None
                job_id = created.metadata.id
                # Ahead of what was announced of it: the reply is the first copy its follower gives.
                copies.append(created)

            if hearing in done:
                said = hearing.result()
                if said is None:
                    raise BusRequestError("bus.closed", "The client closed while it was following a job")
                hearing = asyncio.ensure_future(anext(announced, None))
                if isinstance(said, FrameRefusal):
                    # It names no job, and may have been of this one.
                    may_have_missed = True
                else:
                    held.append(said.payload)

            if job_id is not None:
                for announcement in held:
                    if announcement.job_id != job_id:
                        continue
                    if announcement.job is None:
                        # The queue let go of the job: an ask for its status fails, which ends the follower.
                        may_have_missed = True
                    else:
                        copies.append(announcement.job)
                held.clear()

            if connecting is not None and connecting in done:
                state = connecting.result()
                connecting = None if state is None else asyncio.ensure_future(anext(states, None))
                if state == "open":
                    # Each `open` given is an opening, though the state it opened from was missed: a state given again
                    # has changed since. The first follows no drop, and `job:create` waits for it, so nothing was said
                    # of the job before it.
                    may_have_missed = may_have_missed or has_opened
                    has_opened = True

            if status is not None and status in done:
                answered, status = status, None
                failure = answered.exception()
                if failure is None:
                    copies.append(answered.result())
                elif isinstance(failure, BusRequestError | TransportError) and FOLLOW.retryable(RetryFacts(code=failure.code)):
                    ask_at = loop.time() + links.job_ask_again_ms / 1000
                else:
                    raise failure

            for job in copies:
                complete = given.give(job)
                if complete is not None:
                    return complete

            if ask_at is not None and loop.time() >= ask_at:
                may_have_missed = True
            if may_have_missed and status is None and job_id is not None:
                may_have_missed, ask_at = False, None
                status = asyncio.ensure_future(_status(links, job_id))
    finally:
        left: list[asyncio.Task[object]] = [task for task in (connecting, creating, hearing, status) if task is not None]
        for task in left:
            task.cancel()
        await asyncio.gather(*left, return_exceptions=True)
        await announced.aclose()
