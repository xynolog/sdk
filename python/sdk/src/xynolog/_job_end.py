"""The end of an attempt at a job, said until it is answered (WORKER-CONTRACT L5, L6)."""

import asyncio
from contextlib import suppress
from dataclasses import dataclass
from typing import Final, final

from xynolog import telemetry
from xynolog.bus import Bus
from xynolog.errors import BusRequestError, TransportError
from xynolog.operations import JOB_SETTLE
from xynolog.required import bounds_of
from xynolog.retry import FOLLOW, RetryFacts
from xynolog.types import FailedJobSettleCommand, JobError, JobReply, JobSettleCommand, TraceCarrier
from xynolog.watched import Watched, reached

__all__ = ["End", "EndWaits", "RequestFailure", "follows", "job_error"]

type RequestFailure = BusRequestError | TransportError
"""Why a request did not resolve with its response."""


def follows(failure: RequestFailure) -> bool:
    """Whether a request that failed with `failure`'s code is made again."""
    return FOLLOW.retryable(RetryFacts(code=failure.code))


def job_error(text: str) -> JobError:
    """`text` as a job's error, cut to the longest its schema allows."""
    return JobError(text[: bounds_of(FailedJobSettleCommand, "error").max_length])


@final
@dataclass(frozen=True, slots=True)
class EndWaits:
    """What the saying of an end waits."""

    answer_ms: int
    """How long one saying of it waits for its answer."""
    again_ms: int
    """How long after one that failed it is said again."""


def _with_an_error_alone(refused: JobSettleCommand, refusal: RequestFailure) -> FailedJobSettleCommand:
    """The attempt of `refused` said once more, as a failure with an error alone: its own where it had one, or the refusal's words."""
    own = refused.error if isinstance(refused, FailedJobSettleCommand) else None
    return FailedJobSettleCommand(
        job_id=refused.job_id, attempt=refused.attempt, outcome="failed", error=own if own else job_error(refusal.message)
    )


async def _again(stopping: Watched[bool], after_ms: int) -> None:
    """Wait `after_ms`, or until the worker stops: one who asks for a stop has the end said once more, at once."""
    with suppress(TimeoutError):
        async with asyncio.timeout(after_ms / 1000):
            await reached(stopping, bool)


@final
class End:
    """How an attempt ended, and the trace it is said in."""

    def __init__(self, command: JobSettleCommand, context: TraceCarrier) -> None:
        self._command = command
        """What is said now."""
        self._refused: RequestFailure | None = None
        """Why what was said first is said no more: the queue refused it."""
        self._context: Final = context

    async def say(self, wire: Bus, waits: EndWaits, stopping: Watched[bool]) -> JobReply | RequestFailure | None:
        """Say it over `wire` until it is answered: what the queue answered, or why it refused what was said first.

        None when it was not answered, and is not said here again: the client
        closed, or its worker is `stopping`, which says each thing once. What
        is said now is kept, so that it can be said on from there.

        An attempt of a job the queue does not have is over, and so is one
        whose end was refused twice.
        """
        while True:
            try:
                with telemetry.continuing(self._context):
                    answer = await wire.request(JOB_SETTLE, self._command, timeout_ms=waits.answer_ms)
            except (BusRequestError, TransportError) as failed:
                failure = failed
            else:
                return answer.response if self._refused is None else self._refused
            if failure.code == "bus.closed":
                return None
            if follows(failure):
                if stopping.value:
                    return None
                await _again(stopping, waits.again_ms)
                continue
            if self._refused is not None:
                return self._refused
            if failure.code == "bus.not-found":
                return failure
            self._command, self._refused = _with_an_error_alone(self._command, failure), failure
