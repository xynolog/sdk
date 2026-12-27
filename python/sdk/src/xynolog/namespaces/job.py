"""Job: asking for one, how each stands, taking one and ending it, asking for one to be stopped, who takes which, and a worker's claiming.

`mark.delegate` and `yield_.delegate` ask for a job and follow it to its end;
`create` asks for one and follows nothing.
"""

import builtins
from collections.abc import Sequence
from typing import Final, final

from xynolog._instrument import carried
from xynolog._roster import Roster
from xynolog._worker import ClaimWaits, Worker
from xynolog.bus import Typed
from xynolog.channels import JOB_ANNOUNCE
from xynolog.claims import Claims
from xynolog.identifiers import JobId, UserId
from xynolog.model import stated
from xynolog.namespaces.follow import asking
from xynolog.namespaces.links import Links
from xynolog.operations import (
    JOB_CANCEL_REQUESTED,
    JOB_CREATE,
    JOB_LIST_REQUESTED,
    JOB_SETTLE,
    JOB_STATUS_REQUESTED,
    JOB_TAKE,
    JOB_WORKERS_REQUESTED,
)
from xynolog.timing import (
    HELD_JOB_STALL_CHECK_MS,
    HELD_JOB_STALL_MS,
    JOB_CLAIM_TIMEOUT_MS,
    MARK_COMMIT_AGAIN_MS,
    MARK_COMMIT_TIMEOUT_MS,
)
from xynolog.types import (
    CompletedJobSettleCommand,
    Instrument,
    Job,
    JobAnnouncement,
    JobCancelRequest,
    JobDescription,
    JobListRequest,
    JobListResponse,
    JobPending,
    JobReply,
    JobResult,
    JobRunning,
    JobStatusRequest,
    JobTakeCommand,
    JobTakeReply,
    JobWorkersOfAccount,
    JobWorkersRequest,
    ReleasedJobSettleCommand,
    UnitCursor,
)

__all__ = ["JobNamespace"]


def _last_attempt(job: Job) -> int:
    """The last attempt at `job` that is over, 0 where there is none. A taking of the job names it, so one said twice takes it once."""
    return job.last_attempt.attempt if isinstance(job, JobPending | JobRunning) and job.last_attempt is not None else 0


@final
class JobNamespace:
    """See the module's documentation."""

    def __init__(self, links: Links) -> None:
        self._links: Final = links
        self._roster: Final = Roster(links)
        """The workers this client was given."""

    def announce(self) -> Typed[JobAnnouncement]:
        """Every `job:announce` from now on, of every job.

        Each is a job as the queue has it after a change, or, with no `job`,
        the queue's letting go of one.
        """
        return self._links.own.frames(JOB_ANNOUNCE)

    async def status(self, job_id: JobId) -> Job:
        """The job as the queue holds it: which of `Job`'s members it is says its status."""
        return (await self._links.request(JOB_STATUS_REQUESTED, JobStatusRequest(job_id=job_id))).response

    async def list(self, page: JobListRequest) -> JobListResponse:
        """One page of the jobs the queue has, or of one resource's, oldest first.

        They are the open ones, and each that ended, for as long as the queue
        keeps it. A page begins `after` the `next` of the one before. An
        answer with no `next` is the last page, however many jobs it has.
        """
        return (await self._links.request(JOB_LIST_REQUESTED, page)).response

    async def create(self, job: JobDescription, asked_of: UserId | None = None) -> Job:
        """Ask for a job, of `asked_of` where somebody is asked by name: the job as the queue has it.

        It follows nothing. Asked twice, two jobs are.
        """
        return (await self._links.request(JOB_CREATE, asking(job, asked_of))).response

    async def take(self, job: Job, instrument: Sequence[Instrument] | None = None) -> JobTakeReply:
        """Take a job that waits, as its taker sees it in `job`, to do it oneself.

        Whether it was taken is the answer's `accepted`, and `job` in it is the
        job as the queue has it: whoever took it holds it until they
        `complete` or `release` it. For a job that yields a resource, the
        answer gives the context to make it from.
        """
        take = JobTakeCommand(job_id=job.metadata.id, last_attempt=_last_attempt(job), instrument=carried(instrument))
        return (await self._links.request(JOB_TAKE, take)).response

    async def complete(self, job: JobRunning, result: JobResult | None = None, instrument: Sequence[Instrument] | None = None) -> JobReply:
        """Say that a job one took is done.

        A call that comes too late is answered and does not fail: `accepted`
        says whether the queue did it, and `job` is the job as the queue has
        it.
        """
        completed = CompletedJobSettleCommand(
            job_id=job.metadata.id,
            attempt=job.attempt,
            outcome="completed",
            result=None if result is None else stated(result),
            instrument=carried(instrument),
        )
        return (await self._links.request(JOB_SETTLE, completed)).response

    async def release(
        self,
        job: JobRunning,
        *,
        completed_units: Sequence[str] | None = None,
        unit_cursors: dict[str, UnitCursor] | None = None,
        instrument: Sequence[Instrument] | None = None,
    ) -> JobReply:
        """Let go of a job one took, with what was reached: it waits for somebody again.

        A call that comes too late is answered and does not fail, as
        `complete`'s is.
        """
        released = ReleasedJobSettleCommand(
            job_id=job.metadata.id,
            attempt=job.attempt,
            outcome="released",
            completed_units=None if completed_units is None else builtins.list(completed_units),
            unit_cursors=unit_cursors,
            instrument=carried(instrument),
        )
        return (await self._links.request(JOB_SETTLE, released)).response

    async def cancel(self, job_id: JobId, instrument: Sequence[Instrument] | None = None) -> JobReply:
        """Ask that a job be stopped.

        One that waits is cancelled. One that somebody holds says that a stop
        is asked for, and is cancelled once they let go of it: so `accepted`
        means asked for, and `job` says which.
        """
        request = JobCancelRequest(job_id=job_id, instrument=carried(instrument))
        return (await self._links.request(JOB_CANCEL_REQUESTED, request)).response

    async def workers(self) -> builtins.list[JobWorkersOfAccount]:
        """Who works here: each account's workers, as its client last said them."""
        return (await self._links.request(JOB_WORKERS_REQUESTED, JobWorkersRequest())).response.accounts

    def claim(
        self,
        worker: Worker,
        *,
        job_claim_timeout_ms: int | None = None,
        held_job_stall_ms: int | None = None,
        held_job_stall_check_ms: int | None = None,
        mark_commit_timeout_ms: int | None = None,
        mark_commit_again_ms: int | None = None,
    ) -> Claims:
        """A worker's side: claim the jobs `worker` takes, and hold one at a time.

        Claiming begins when the claims are first read, and each job they hand
        out commits its own annotations and ends once
        (protocol/contract/WORKER-CONTRACT.md). The transport's stream must
        name `xynolog.claims.JOB_CLAIM_CHANNELS`, and
        `xynolog.claims.JOB_COMMIT_CHANNELS` for a worker that commits. A
        worker is given to one client at a time: given to another, it is taken
        from the first, whose claims end. The five waits are the values of
        protocol/specs/src/client/timing.json unless a caller that must not
        wait them out states others.
        """

        def wait(stated: int | None, table: int) -> int:
            return table if stated is None else stated

        waits = ClaimWaits(
            job_claim_ms=wait(job_claim_timeout_ms, JOB_CLAIM_TIMEOUT_MS),
            held_job_stall_ms=wait(held_job_stall_ms, HELD_JOB_STALL_MS),
            held_job_stall_check_ms=wait(held_job_stall_check_ms, HELD_JOB_STALL_CHECK_MS),
            mark_commit_ms=wait(mark_commit_timeout_ms, MARK_COMMIT_TIMEOUT_MS),
            mark_commit_again_ms=wait(mark_commit_again_ms, MARK_COMMIT_AGAIN_MS),
        )
        return Claims(self._links, self._roster, worker, waits)
