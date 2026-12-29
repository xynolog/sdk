"""The attempt at a job that a worker has in hand, as its claims know it."""

import asyncio
from typing import Final, final

from xynolog._job_end import End, RequestFailure
from xynolog._reading import Reading
from xynolog.identifiers import JobId
from xynolog.types import (
    HeldJobRecord,
    Job,
    JobAttempt,
    JobReply,
    JobRunning,
    JobSettleCommand,
    ReleasedJobSettleCommand,
    TraceCarrier,
)
from xynolog.watched import Variable, Watched

__all__ = ["Answered", "Holding"]

type Answered = JobReply | RequestFailure | None
"""What came of an end: what the queue answered, or why it refused it; or nothing, when nobody says it any more."""


@final
class Holding:
    """What an attempt's messages name it by, how its job stands as far as its worker knows, and its end once it has one."""

    def __init__(self, record: HeldJobRecord, trace: TraceCarrier, *, revision: int, stop_asked_for: bool) -> None:
        self.record: Final = record
        self.trace: Final = trace
        """The trace the reply that handed the job over arrived in, or the one begun for it when that reply arrived in none."""
        self._revision = revision
        """Of the last copy taken of the job."""
        self._cancelled: Final = Variable[bool](stop_asked_for)
        self.end: End | None = None
        """Given once, by whoever is first: the job's code, or its worker's stop."""
        self.completes = False
        """Whether it was ended as done."""
        self.stall_reported = False
        self.committing: Final[set[asyncio.Task[None]]] = set()
        """The commits that wait for the record. Each ends with the attempt."""
        self._waits: asyncio.Future[Answered] | None = None
        """What the call that gave the end waits on."""

    @property
    def settled(self) -> bool:
        """Whether its end has been given."""
        return self.end is not None

    @property
    def cancelled(self) -> Watched[bool]:
        """Whether the work has been signalled: a stop was asked for, or the attempt is over at the queue."""
        return Reading(self._cancelled)

    def settle(self, command: JobSettleCommand, context: TraceCarrier) -> asyncio.Future[Answered] | None:
        """Give it its end, which is said in `context`. What the answer comes on, or None where it was ended before."""
        if self.end is not None:
            return None
        self.end = End(command, context)
        self.completes = command.outcome == "completed"
        # An attempt that was ended is told of no stop, and whoever watches for one is told so.
        self._cancelled.end()
        self.end_commits()
        self._waits = asyncio.get_running_loop().create_future()
        return self._waits

    def release(self) -> None:
        """End it as given back, with nothing more to say of it, unless it was ended before."""
        self.settle(ReleasedJobSettleCommand(job_id=self.record.job_id, attempt=self.record.attempt, outcome="released"), self.trace)

    def answered(self, answered: Answered) -> None:
        """Tell the call that waits what came of the end. One that was told before is told nothing more."""
        if self._waits is not None and not self._waits.done():
            self._waits.set_result(answered)

    def end_commits(self) -> None:
        """End each commit that waits for the record."""
        for establishing in self.committing:
            establishing.cancel()

    def signal(self) -> None:
        """Tell the work, once, that it should stop. An attempt that was ended is told nothing."""
        self._cancelled.set(True)

    def stands(self, job: Job) -> None:
        """The job as the queue has it now.

        The work is told when a stop was asked for, and when the job does not
        run in this attempt. A copy no later than the last taken says nothing.
        """
        if job.metadata.revision <= self._revision:
            return
        self._revision = job.metadata.revision
        if not isinstance(job, JobRunning) or job.attempt != self.record.attempt or job.cancel_requested is not None:
            self.signal()

    def is_of(self, job_id: JobId, attempt: JobAttempt) -> bool:
        """Whether it is that attempt at that job."""
        return self.record.job_id == job_id and self.record.attempt == attempt
