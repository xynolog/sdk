"""The yield unit: what its cases in `protocol/specs/src/client/state-units.json` cannot state.

Its behaviour is the table's, run by `tests/test_state_cases.py`. Here are the
axioms, the gate that holds what `generate` takes after its parameters to what
`client.yield_.delegate` takes, which it restates, and a run whose follower
ends on an error that is no follower's, which no table states.
"""

import asyncio
import inspect
from collections.abc import AsyncIterable, Callable, Mapping, Sequence
from typing import NoReturn, final, override

from aio import run, soon, turns
from pydantic import JsonValue

from xynolog.channels import BRIDGED_CHANNELS
from xynolog.identifiers import JobId
from xynolog.namespaces.yield_ import YieldNamespace
from xynolog.state import YieldStateUnit
from xynolog.testing import FaultyTransport, create_test_client
from xynolog.testing.axioms import AxiomSubject, Fresh, assert_state_unit_axioms
from xynolog.timing import ClientTiming
from xynolog.transport import Frame
from xynolog.types import GatheredContext, GenerationJobParams, JobProgress

PARAMS = GenerationJobParams(
    yields="resource",
    title="A title",
    storage_uri="file://generated.md",
    context=GatheredContext.model_validate(
        {
            "focus": {
                "kind": "resource",
                "resource": {"@context": "https://schema.org", "@id": "res-1", "name": "A resource", "representations": []},
            },
            "graph": {"nodes": [], "edges": []},
            "metadata": {},
        }
    ),
)


def test_generate_takes_what_yield_delegate_takes() -> None:
    unit = list(inspect.signature(YieldStateUnit.generate).parameters.values())
    namespace = list(inspect.signature(YieldNamespace.delegate).parameters.values())
    # Each after `self`: by name, kind, default and type.
    assert unit[1:] == namespace[1:]


@final
class Yields(AxiomSubject[YieldStateUnit]):
    """How the axioms reach a yield unit: five states, a run to begin and its display to dismiss, and its client."""

    @override
    def setup(self) -> Fresh[YieldStateUnit]:
        made = create_test_client(timing=ClientTiming(), transport=FaultyTransport([], channels=BRIDGED_CHANNELS))
        return Fresh(YieldStateUnit(made.client, "en")).given(made.client)

    @override
    def surfaces(self, unit: YieldStateUnit) -> Sequence[AsyncIterable[object]]:
        return (unit.is_generating, unit.progress, unit.outcome, unit.failure, unit.job_id)

    @override
    def invocations(self, unit: YieldStateUnit) -> Sequence[Callable[[], object]]:
        return (lambda: unit.generate(PARAMS), unit.dismiss_progress)


def test_yield_keeps_the_state_unit_axioms() -> None:
    assert_state_unit_axioms(Yields())


def test_a_run_whose_follower_ends_on_an_error_that_is_no_follower_s_is_ended_all_the_same_and_the_error_is_raised_on() -> None:
    foreign = RuntimeError("the scripted gateway could not make its answer")

    def unanswerable(operation: str, asked: Mapping[str, JsonValue]) -> NoReturn:
        del operation, asked
        raise foreign

    async def scenario() -> None:
        transport = FaultyTransport([], make_response=unanswerable, channels=BRIDGED_CHANNELS)
        transport.queue_reply("job:create", [{"jobId": "job-1"}])
        made = create_test_client(timing=ClientTiming(), transport=transport)
        async with made.client, YieldStateUnit(made.client, "en") as unit:
            before = asyncio.all_tasks()
            unit.generate(PARAMS)
            (following,) = asyncio.all_tasks() - before
            await turns()
            progress: dict[str, JsonValue] = {
                "resourceId": "res-1",
                "jobId": "job-1",
                "jobType": "yield",
                "percentage": 5,
                "progress": {"percentage": 5},
            }
            transport.deliver(Frame(channel="job:report-progress", payload=progress))
            await turns()
            under_way = (unit.is_generating.value, unit.progress.value, unit.job_id.value)
            assert under_way == (True, JobProgress(percentage=5), JobId("job-1"))

            # A report that names no job has the follower ask, and the ask fails with an error that is none of a follower's.
            transport.deliver(Frame(channel="job:report-progress", payload={name: progress[name] for name in progress if name != "jobId"}))
            (ended,) = await soon(asyncio.gather(following, return_exceptions=True))
            assert ended is foreign
            # Ended as a run that failed is, with no failure of a follower's to say why.
            assert not unit.is_generating.value
            assert unit.progress.value is None
            assert unit.outcome.value is None
            assert unit.failure.value is None
            assert unit.job_id.value is None

    run(scenario())
