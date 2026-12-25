"""The jobs unit: what its cases in `protocol/specs/src/client/state-units.json` cannot state.

Its behaviour is the table's, run by `tests/test_state_cases.py`. Here are the
axioms; a unit made while the stream is down; and the wait to list again, which
is the client's own `job_status_poll_ms`, and which a stream that opens again
ends.
"""

from collections.abc import AsyncIterable, Mapping, Sequence
from typing import Final, final, override

from aio import pass_time, run_still, turns
from pydantic import JsonValue

from xynolog.channels import BRIDGED_CHANNELS
from xynolog.errors import BusRequestError
from xynolog.state import JobsState, JobsStateUnit
from xynolog.testing import FaultyTransport, create_test_client
from xynolog.testing.axioms import AxiomSubject, Fresh, assert_state_unit_axioms
from xynolog.timing import ClientTiming

LIST: Final = "job:list-requested"

WAIT_MS: Final = 17_000
"""How long this client waits to list again: not the default, which a unit that did not ask the client would wait."""

LISTED: Final = JobsState(jobs=[], is_listed=True)


def no_jobs(operation: str, asked: Mapping[str, JsonValue]) -> JsonValue:
    """The answer of a queue that has no job."""
    del asked
    assert operation == LIST
    return {"jobs": [], "limit": 200, "total": 0}


def nobody_answers(operation: str, asked: Mapping[str, JsonValue]) -> Mapping[str, JsonValue]:
    """The failure of a request nobody was there to answer, which may yet succeed."""
    del operation, asked
    return {"code": "peer-unavailable", "message": "no dispatcher is there"}


def answers(operation: str, asked: Mapping[str, JsonValue]) -> None:
    """Refuse nothing."""
    del operation, asked


def listing() -> FaultyTransport:
    """A transport over which a queue of no jobs is listed."""
    return FaultyTransport(channels=BRIDGED_CHANNELS, make_response=no_jobs)


def asked_to_list(transport: FaultyTransport) -> int:
    return sum(entry.channel == LIST for entry in transport.request_log)


@final
class Jobs(AxiomSubject[JobsStateUnit]):
    """How the axioms reach a jobs unit: its one state, with a listing under way, and its client."""

    @override
    def setup(self) -> Fresh[JobsStateUnit]:
        made = create_test_client(timing=ClientTiming(), transport=listing())
        return Fresh(JobsStateUnit(made.client)).given(made.client)

    @override
    def surfaces(self, unit: JobsStateUnit) -> Sequence[AsyncIterable[object]]:
        return (unit.state,)


def test_jobs_keeps_the_state_unit_axioms() -> None:
    assert_state_unit_axioms(Jobs())


def test_made_while_the_stream_is_down_it_lists_once_it_opens() -> None:
    async def scenario() -> None:
        transport = listing()
        transport.set_state("reconnecting")
        made = create_test_client(timing=ClientTiming(), transport=transport)
        async with made.client, JobsStateUnit(made.client) as unit:
            await turns()
            assert asked_to_list(transport) == 0
            assert unit.state.value == JobsState(jobs=[], is_listed=False)

            transport.set_state("open")
            await turns()
            assert asked_to_list(transport) == 1
            assert unit.state.value == LISTED

    run_still(scenario())


def test_it_lists_again_once_the_client_s_own_job_status_poll_ms_has_passed() -> None:
    async def scenario() -> None:
        transport = listing()
        transport.refuse_when(nobody_answers)
        made = create_test_client(timing=ClientTiming(job_status_poll_ms=WAIT_MS), transport=transport)
        async with made.client, JobsStateUnit(made.client) as unit:
            await turns()
            assert asked_to_list(transport) == 1
            failure = unit.state.value.failure
            assert isinstance(failure, BusRequestError)
            assert failure.code == "bus.peer-unavailable"

            transport.refuse_when(answers)
            await pass_time((WAIT_MS - 1) / 1000)
            assert asked_to_list(transport) == 1

            await pass_time(1 / 1000)
            assert asked_to_list(transport) == 2
            assert unit.state.value == LISTED

    run_still(scenario())


def test_a_stream_that_opens_again_ends_the_wait_and_nothing_is_listed_when_it_would_have_run_out() -> None:
    async def scenario() -> None:
        transport = listing()
        transport.refuse_when(nobody_answers)
        made = create_test_client(timing=ClientTiming(job_status_poll_ms=WAIT_MS), transport=transport)
        async with made.client, JobsStateUnit(made.client) as unit:
            await turns()
            assert asked_to_list(transport) == 1

            transport.refuse_when(answers)
            transport.set_state("reconnecting")
            await turns()
            transport.set_state("open")
            await turns()
            assert asked_to_list(transport) == 2
            assert unit.state.value == LISTED

            await pass_time(2 * WAIT_MS / 1000)
            assert asked_to_list(transport) == 2

    run_still(scenario())
