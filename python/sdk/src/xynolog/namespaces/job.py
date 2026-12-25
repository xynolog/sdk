"""Job: a job's lifecycle as it is announced, its status, the queue's jobs, a job's cancellation, and, for a worker, the claiming of jobs.

Creating a job is `mark.delegate` and `yield_.delegate`.
"""

import asyncio
from collections.abc import Callable
from typing import Final, final

from xynolog.bus import Typed
from xynolog.channels import JOB_ANNOUNCE, JOB_COMPLETE, JOB_CONCLUDE, JOB_FAIL, JOB_QUEUED, JOB_REPORT_PROGRESS
from xynolog.claims import Claims
from xynolog.errors import BusRequestError
from xynolog.identifiers import JobId
from xynolog.namespaces.links import Links
from xynolog.operations import JOB_CANCEL_REQUESTED, JOB_LIST_REQUESTED, JOB_STATUS_REQUESTED
from xynolog.timing import (
    HELD_JOB_STALL_CHECK_MS,
    HELD_JOB_STALL_MS,
    JOB_CLAIM_TIMEOUT_MS,
    JOB_POLL_MS,
    JOB_POLL_TIMEOUT_MS,
    MARK_COMMIT_AGAIN_MS,
    MARK_COMMIT_TIMEOUT_MS,
)
from xynolog.types import (
    ClaimOptions,
    Job,
    JobAnnouncement,
    JobCancelled,
    JobCancelRequest,
    JobComplete,
    JobCompleteCommand,
    JobConclusion,
    JobFailCommand,
    JobFailed,
    JobListRequest,
    JobListResponse,
    JobQueuedEvent,
    JobReportProgressCommand,
    JobStatusRequest,
)

__all__ = ["JobNamespace"]


@final
class JobNamespace:
    """See the module's documentation."""

    def __init__(self, links: Links) -> None:
        self._links: Final = links

    def queued(self) -> Typed[JobQueuedEvent]:
        """Every `job:queued` from now on: each a `mark` job's announcement or a `yield` job's, as its `job_type` says."""
        return self._links.own.frames(JOB_QUEUED)

    def progress(self) -> Typed[JobReportProgressCommand]:
        """Every `job:report-progress` from now on, of every job."""
        return self._links.own.frames(JOB_REPORT_PROGRESS)

    def complete(self) -> Typed[JobCompleteCommand]:
        """Every `job:complete` from now on, of every job: each a `mark` job's completion or a `yield` job's, as its `job_type` says."""
        return self._links.own.frames(JOB_COMPLETE)

    def fail(self) -> Typed[JobFailCommand]:
        """Every `job:fail` from now on, of every job."""
        return self._links.own.frames(JOB_FAIL)

    def conclude(self) -> Typed[JobConclusion]:
        """Every `job:conclude` from now on, of every job.

        Each is a cancellation, or the dispatcher's conclusion of a job whose
        worker went silent, as its `outcome` says.
        """
        return self._links.own.frames(JOB_CONCLUDE)

    def announce(self) -> Typed[JobAnnouncement]:
        """Every `job:announce` from now on, of every job.

        Each is a job as the queue has it after a change, or, with no `job`,
        the queue's letting go of one.
        """
        return self._links.own.frames(JOB_ANNOUNCE)

    async def status(self, job_id: JobId) -> Job:
        """The job as the queue holds it: which of `Job`'s members it is says its status."""
        return (await self._links.request(JOB_STATUS_REQUESTED, JobStatusRequest(job_id=job_id))).response

    async def poll_until_complete(
        self,
        job_id: JobId,
        *,
        every_ms: int | None = None,
        within_ms: int | None = None,
        on_status: Callable[[Job], None] | None = None,
    ) -> Job:
        """Ask for a job's status every `every_ms` until it has ended, giving each answer to `on_status`.

        The job as it ended. One that has not ended `within_ms` after the
        first ask, its asks and the waits between them included, fails as a
        timeout then: the ask or the wait under way is given up, and no ask
        follows. The two are the values of protocol/specs/src/client/timing.json
        unless a caller states others.
        """
        every_ms = JOB_POLL_MS if every_ms is None else every_ms
        within_ms = JOB_POLL_TIMEOUT_MS if within_ms is None else within_ms
        due = asyncio.timeout_at(asyncio.get_running_loop().time() + within_ms / 1000)
        try:
            async with due:
                while True:
                    job = await self.status(job_id)
                    if on_status is not None:
                        on_status(job)
                    if isinstance(job, JobComplete | JobFailed | JobCancelled):
                        return job
                    await asyncio.sleep(every_ms / 1000)
        except TimeoutError:
            # Only the poll's own deadline times it out.
            if not due.expired():
                raise
            raise BusRequestError("bus.timeout", f"Job polling timeout after {within_ms}ms") from None

    async def list(self, page: JobListRequest) -> JobListResponse:
        """One page of the jobs the queue has, or of one resource's, oldest first.

        They are the open ones, and each that ended, for as long as the queue
        keeps it. A page begins `after` the `next` of the one before. An
        answer with no `next` is the last page, however many jobs it has.
        """
        return (await self._links.request(JOB_LIST_REQUESTED, page)).response

    async def cancel(self, job_id: JobId) -> bool:
        """Cancel one job: whether the queue acted on it.

        A pending job is cancelled outright. A running one is left to its
        worker, so true means accepted, not stopped. False is a job the
        queue does not know, or one already over.
        """
        return (await self._links.request(JOB_CANCEL_REQUESTED, JobCancelRequest(job_id=job_id))).response.cancelled

    def claim(self, options: ClaimOptions) -> Claims:
        """A worker's side: claim the jobs `options.accepts` describes, and hold one at a time.

        Claiming begins when the claims are first read, and each job they
        hand out says its own lifecycle, commits its own annotations and
        settles once (protocol/contract/WORKER-CONTRACT.md). The transport's
        stream must name `xynolog.claims.JOB_CLAIM_CHANNELS`, and
        `xynolog.claims.JOB_COMMIT_CHANNELS` for a worker that commits. The
        five waits are the values of protocol/specs/src/client/timing.json unless a
        caller that must not wait them out states others.
        """

        def wait(stated: int | None, table: int) -> int:
            return table if stated is None else stated

        return Claims(
            self._links.transport,
            self._links.wire,
            self._links.run,
            options.accepts,
            job_claim_timeout_ms=wait(options.job_claim_timeout_ms, JOB_CLAIM_TIMEOUT_MS),
            held_job_stall_ms=wait(options.held_job_stall_ms, HELD_JOB_STALL_MS),
            held_job_stall_check_ms=wait(options.held_job_stall_check_ms, HELD_JOB_STALL_CHECK_MS),
            mark_commit_timeout_ms=wait(options.mark_commit_timeout_ms, MARK_COMMIT_TIMEOUT_MS),
            mark_commit_again_ms=wait(options.mark_commit_again_ms, MARK_COMMIT_AGAIN_MS),
        )
