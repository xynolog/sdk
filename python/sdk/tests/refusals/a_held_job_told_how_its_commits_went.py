"""A settle is told nothing of how the job's commits went: a commit's own caller is told that."""

from xynolog.claims import HeldMarkJob, HeldYieldJob
from xynolog.types import MarkJobDone, YieldJobDone


async def a_mark_job_s_completion_told(job: HeldMarkJob, result: MarkJobDone) -> None:
    await job.complete(result, durability="acknowledged")  # type: ignore[call-arg]  # pyright: ignore[reportCallIssue]


async def a_yield_job_s_completion_told(job: HeldYieldJob, result: YieldJobDone) -> None:
    await job.complete(result, durability="probe-confirmed")  # type: ignore[call-arg]  # pyright: ignore[reportCallIssue]


async def a_failure_told(job: HeldMarkJob) -> None:
    await job.fail("the commit was not established", durability="probe-refused")  # type: ignore[call-arg]  # pyright: ignore[reportCallIssue]
