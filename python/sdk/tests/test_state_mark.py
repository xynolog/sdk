"""The mark unit: what its cases in `protocol/specs/src/client/state-units.json` cannot state.

Its behaviour is the table's, run by `tests/test_state_cases.py`. Here are the
axioms: they hold its six states, its three methods and its end. And here is a
job whose follower ends on an error that is no follower's, which no table
states.
"""

import asyncio
from collections.abc import AsyncIterable, Callable, Mapping, Sequence
from typing import NoReturn, final, override

from aio import run, soon, turns
from pydantic import JsonValue

from xynolog.channels import BRIDGED_CHANNELS
from xynolog.identifiers import JobId, ResourceId
from xynolog.state import MarkStateUnit
from xynolog.testing import FaultyTransport, create_test_client
from xynolog.testing.axioms import AxiomSubject, Fresh, assert_state_unit_axioms
from xynolog.timing import ClientTiming
from xynolog.transport import Frame
from xynolog.types import HighlightingJobParams, JobProgress

PARAMS = HighlightingJobParams(motivation="highlighting")


@final
class Marks(AxiomSubject[MarkStateUnit]):
    """How the axioms reach a mark unit: its six states, its three methods, and its client."""

    @override
    def setup(self) -> Fresh[MarkStateUnit]:
        made = create_test_client(timing=ClientTiming(), transport=FaultyTransport([], channels=BRIDGED_CHANNELS))
        return Fresh(MarkStateUnit(made.client, ResourceId("res-1"))).given(made.client)

    @override
    def surfaces(self, unit: MarkStateUnit) -> Sequence[AsyncIterable[object]]:
        return (unit.pending_annotation, unit.delegating_motivation, unit.progress, unit.progress_motivation, unit.failure, unit.job_id)

    @override
    def invocations(self, unit: MarkStateUnit) -> Sequence[Callable[[], object]]:
        return (lambda: unit.request_delegate(PARAMS), unit.cancel_pending, unit.dismiss_progress)


def test_mark_keeps_the_state_unit_axioms() -> None:
    assert_state_unit_axioms(Marks())


def test_a_job_whose_follower_ends_on_an_error_that_is_no_follower_s_is_ended_all_the_same_and_the_error_is_raised_on() -> None:
    foreign = RuntimeError("the scripted gateway could not make its answer")

    def unanswerable(operation: str, asked: Mapping[str, JsonValue]) -> NoReturn:
        del operation, asked
        raise foreign

    async def scenario() -> None:
        transport = FaultyTransport([], make_response=unanswerable, channels=BRIDGED_CHANNELS)
        transport.queue_reply("job:create", [{"jobId": "job-1"}])
        made = create_test_client(timing=ClientTiming(), transport=transport)
        async with made.client, MarkStateUnit(made.client, ResourceId("res-1")) as unit:
            before = asyncio.all_tasks()
            unit.request_delegate(PARAMS)
            (following,) = asyncio.all_tasks() - before
            await turns()
            progress: dict[str, JsonValue] = {
                "resourceId": "res-1",
                "jobId": "job-1",
                "jobType": "mark",
                "percentage": 5,
                "progress": {"percentage": 5},
            }
            transport.deliver(Frame(channel="job:report-progress", payload=progress))
            await turns()
            under_way = (unit.delegating_motivation.value, unit.progress.value, unit.job_id.value)
            assert under_way == ("highlighting", JobProgress(percentage=5), JobId("job-1"))

            # A report that names no job has the follower ask, and the ask fails with an error that is none of a follower's.
            transport.deliver(Frame(channel="job:report-progress", payload={name: progress[name] for name in progress if name != "jobId"}))
            (ended,) = await soon(asyncio.gather(following, return_exceptions=True))
            assert ended is foreign
            # Ended as a job that failed is, with no failure of a follower's to say why.
            assert unit.delegating_motivation.value is None
            assert unit.progress.value is None
            assert unit.progress_motivation.value is None
            assert unit.failure.value is None
            assert unit.job_id.value is None

    run(scenario())
