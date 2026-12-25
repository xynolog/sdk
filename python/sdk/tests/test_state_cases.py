"""The state units against `protocol/specs/src/client/state-units.json`.

Each case is run as the table states it: its units are built over a scripted
transport, driven step by step, and held to what the case says they hold and
said. What the table may say is held by
`.github/scripts/checks/check-state-unit-cases.mjs`; what a case cannot say, the axioms,
each unit's own test holds.
"""

import asyncio
import re
from collections.abc import AsyncGenerator, Callable, Mapping, Sequence
from dataclasses import dataclass, fields
from typing import Final, Protocol, TypedDict, final, get_type_hints

import pytest
from aio import pass_time, run_still, turns
from checkout import PROTOCOL
from json_values import text
from kb import job_held
from pydantic import JsonValue, TypeAdapter
from timing_rows import timing_row

from xynolog import protocol_data
from xynolog.channels import BRIDGED_CHANNELS
from xynolog.client import XynologClient
from xynolog.errors import BusRequestError, JobError, TransportError
from xynolog.events import Events
from xynolog.identifiers import ResourceId
from xynolog.model import WireModel, written
from xynolog.protocol_data import (
    ClientStateUnitsAnswer,
    ClientStateUnitsAnswers,
    ClientStateUnitsAnswerSearch,
    ClientStateUnitsBusDestroyed,
    ClientStateUnitsCasesItem,
    ClientStateUnitsCorrelationIdObject,
    ClientStateUnitsDeliver,
    ClientStateUnitsDispose,
    ClientStateUnitsEnded,
    ClientStateUnitsExpect,
    ClientStateUnitsHeard,
    ClientStateUnitsInvoke,
    ClientStateUnitsMadeValue,
    ClientStateUnitsNothingSent,
    ClientStateUnitsObject,
    ClientStateUnitsPass,
    ClientStateUnitsQueueReply,
    ClientStateUnitsReopen,
    ClientStateUnitsSay,
    ClientStateUnitsSearched,
    ClientStateUnitsSentCount,
    ClientStateUnitsSentPayloads,
    ClientStateUnitsStepsItem,
    ClientStateUnitsStepsItemPass,
    ClientStateUnitsTransport,
)
from xynolog.session_signals import SessionSignals
from xynolog.state import (
    BeckonStateUnit,
    GatherStateUnit,
    HoverDwell,
    JobsState,
    JobsStateUnit,
    MarkStateUnit,
    MatchStateUnit,
    SearchPipeline,
    YieldStateUnit,
)
from xynolog.state_unit import StateUnit
from xynolog.testing import Delay, DropReply, FaultAction, FaultyTransport, create_test_client, refuse_unscripted_operation
from xynolog.timing import ClientTiming
from xynolog.transport import Frame, Transport
from xynolog.types import FrameRefusal, GatherAnnotationOptions
from xynolog.watched import Watched

SETTLE_TURNS: Final = 200
"""How many turns of the loop a settle lets pass: enough for what any case sets going to run to its end, as a paused clock lets it."""


async def settle() -> None:
    """Let what is ready run, and what that makes ready, without moving the clock."""
    await turns(SETTLE_TURNS)


TABLE: Final = protocol_data.client_state_units(PROTOCOL)
NAMES: Final = protocol_data.client_surface(PROTOCOL)
FIXTURES: Final = written(TABLE.fixtures)

type Client = XynologClient[Transport]


@final
class Searches:
    """What a case's search pipeline searches with: it records each query it is asked, and gives each the answers a step gives it."""

    def __init__(self) -> None:
        self.asked: Final[list[tuple[str, asyncio.Queue[Sequence[str] | None]]]] = []

    def search(self, query: str) -> AsyncGenerator[Sequence[str] | None, None]:
        answers: asyncio.Queue[Sequence[str] | None] = asyncio.Queue()
        self.asked.append((query, answers))
        return self._answers(answers)

    @staticmethod
    async def _answers(answers: asyncio.Queue[Sequence[str] | None]) -> AsyncGenerator[Sequence[str] | None, None]:
        while True:
            yield await answers.get()

    def answer(self, nth: int, results: Sequence[str] | None) -> None:
        """Answer the `nth` query. One that was abandoned has nobody to give it to."""
        assert len(self.asked) > nth, f"query #{nth} was not asked"
        self.asked[nth][1].put_nowait(results)


type Make = Callable[[Client, Searches, ClientStateUnitsMadeValue], StateUnit]


class _SearchOptions(TypedDict, total=False):
    """What a case makes a search pipeline from. One it leaves out is the pipeline's own."""

    debounce_ms: int
    initial_query: str


def search_pipeline(searches: Searches, made: ClientStateUnitsMadeValue) -> SearchPipeline[str]:
    options: _SearchOptions = {}
    if made.debounce_ms is not None:
        options["debounce_ms"] = made.debounce_ms
    if made.initial_query is not None:
        options["initial_query"] = made.initial_query
    return SearchPipeline(searches.search, **options)


def resource(made: ClientStateUnitsMadeValue) -> ResourceId:
    assert made.resource_id is not None, "the unit is made of a resource"
    return ResourceId(made.resource_id)


def dwell_ms(made: ClientStateUnitsMadeValue) -> int:
    assert made.delay_ms is not None, "the dwell is made of its delay"
    return round(duration_ms(made.delay_ms))


def locale(made: ClientStateUnitsMadeValue) -> str:
    assert made.locale is not None, "the unit is made of a locale"
    return made.locale


MAKERS: Final[Mapping[str, Make]] = {
    "match": lambda client, searches, made: MatchStateUnit(client),
    "beckon": lambda client, searches, made: BeckonStateUnit(client, resource(made)),
    "hoverDwell": lambda client, searches, made: HoverDwell(client.beckon.hover, dwell_ms(made)),
    "gather": lambda client, searches, made: GatherStateUnit(client, resource(made)),
    "search": lambda client, searches, made: search_pipeline(searches, made),
    "yield": lambda client, searches, made: YieldStateUnit(client, locale(made)),
    "mark": lambda client, searches, made: MarkStateUnit(client, resource(made)),
    "jobs": lambda client, searches, made: JobsStateUnit(client, None if made.resource_id is None else resource(made)),
    "sessionSignals": lambda client, searches, made: SessionSignals(),
}
"""How this SDK makes each unit, from the client and what the case makes it from."""


def fixture(name: str) -> JsonValue:
    assert name in FIXTURES, f"the table has no fixture {name}"
    return FIXTURES[name]


def resolved(value: JsonValue) -> JsonValue:
    """`value` with each `{"$fixture": name}` replaced by the table's fixture."""
    if isinstance(value, list):
        return [resolved(item) for item in value]
    if isinstance(value, dict):
        if list(value) == ["$fixture"]:
            return resolved(fixture(text(value["$fixture"], "a fixture's name")))
        return {key: resolved(item) for key, item in value.items()}
    return value


def payload(value: JsonValue) -> dict[str, JsonValue]:
    stated = resolved(value)
    assert isinstance(stated, dict), "a payload is an object"
    return stated


def snake(name: str) -> str:
    return re.sub(r"(?<!^)(?=[A-Z])", "_", name).lower()


def duration_ms(value: ClientStateUnitsPass) -> float:
    """A duration as the table states it, in milliseconds.

    A timing the table names is taken once, and nothing added to it, where it states no `times` and no `plusMs`.
    """
    match value:
        case int():
            return value
        case ClientStateUnitsObject():
            base = timing_row(value.timing)
            assert isinstance(base, int), f"{value.timing} is no duration of this SDK's timing"
            times = 1 if value.times is None else value.times
            plus = 0 if value.plus_ms is None else value.plus_ms
            return base * times + plus


# ── The transport ───────────────────────────────────────────────────────


def _never(operation: str, asked: Mapping[str, JsonValue]) -> JsonValue:
    """Nothing: the reply this answers with is dropped on its way, and a step answers instead."""
    del operation, asked
    return None


def _jobs(operation: str, asked: Mapping[str, JsonValue]) -> JsonValue:
    match operation:
        case "job:create":
            return {"jobId": "job-1"}
        case "job:status-requested":
            return job_held("running")
        case _:
            refuse_unscripted_operation(operation, asked)


def answering(answers: ClientStateUnitsAnswers, delay_ms: int | None) -> FaultyTransport:
    """A transport that answers as `answers` says, after `delay_ms`, when the case states one."""
    schedule: list[FaultAction] = [] if delay_ms is None else [Delay(ms=delay_ms)]
    match answers:
        case "never":
            assert delay_ms is None, "a transport that never answers holds no reply"
            return FaultyTransport([DropReply()], make_response=_never, channels=BRIDGED_CHANNELS)
        case "refuses":
            return FaultyTransport(schedule, channels=BRIDGED_CHANNELS)
        case "jobs":
            return FaultyTransport(schedule, make_response=_jobs, channels=BRIDGED_CHANNELS)


def transport_of(stated: ClientStateUnitsTransport) -> FaultyTransport:
    """The transport a case states. Its stream carries what a client's does: the replies and the broadcasts, never the requests."""
    transport = answering(stated.answers, stated.delay_ms)
    if stated.replies is not None:
        for operation, responses in stated.replies.items():
            transport.queue_reply(operation, [resolved(response) for response in responses])
    return transport


# ── What a unit holds, as the wire writes it ────────────────────────────


@final
@dataclass(frozen=True, slots=True)
class WrittenError:
    """An error as a case states one: its code and its message."""

    code: str
    message: str


type Written = JsonValue | WrittenError | list[Written] | dict[str, Written]


def wire(held: object) -> Written:
    """What a state holds, as the wire writes it, an error in it as a case states one."""
    if isinstance(held, WireModel):
        return written(held)
    if isinstance(held, JobError | BusRequestError | TransportError):
        return WrittenError(held.code, held.message)
    if isinstance(held, JobsState):
        # It has no wire form, holding an error: it is written by its fields, a failure it does not have left out.
        members: dict[str, Written] = {"jobs": [wire(job) for job in held.jobs], "isListed": held.is_listed}
        if held.failure is not None:
            members["failure"] = wire(held.failure)
        return members
    if held is None or isinstance(held, str | bool | int | float):
        return held
    raise AssertionError(f"a state holds {held!r}, which this runner cannot write as the wire does")


def matches(expected: JsonValue, actual: Written) -> bool:
    """Whether `actual` is what `expected` states.

    It is exactly that, but where `$has` asks only for some members, and of an error, wherever it is, only what is stated.
    """
    if isinstance(actual, WrittenError):
        error = {"code": actual.code, "message": actual.message}
        return isinstance(expected, dict) and all(key in error and error[key] == value for key, value in expected.items())
    if isinstance(expected, dict) and list(expected) == ["$has"]:
        has = expected["$has"]
        assert isinstance(has, dict)
        return isinstance(actual, dict) and all(key in actual and matches(value, actual[key]) for key, value in has.items())
    if isinstance(expected, dict):
        return (
            isinstance(actual, dict)
            and expected.keys() == actual.keys()
            and all(matches(value, actual[key]) for key, value in expected.items())
        )
    if isinstance(expected, list):
        return (
            isinstance(actual, list)
            and len(expected) == len(actual)
            and all(matches(one, other) for one, other in zip(expected, actual, strict=True))
        )
    if isinstance(expected, bool) or isinstance(actual, bool):
        return expected is actual
    return expected == actual


class Method(Protocol):
    """A unit's method, as a case calls it: by its parameters' names."""

    def __call__(self, **args: object) -> object: ...


def argument(method: Method, name: str, value: JsonValue) -> object:
    """An argument as the method takes it: what the case states, read as the type the method states for it."""
    stated = get_type_hints(method)[name]
    return TypeAdapter[object](stated).validate_python(resolved(value))


OPTIONS: Final[Mapping[str, type[WireModel]]] = {"gatherAnnotation": GatherAnnotationOptions}
"""The generated options each method's signature takes as `options`, which the Python method takes member by member, as its keywords."""


def arguments(member: str, method: Method, args: Mapping[str, JsonValue]) -> dict[str, object]:
    """The method's arguments, by its parameters' names: each the case states, and each member of the options it states."""
    given = {snake(name): argument(method, snake(name), value) for name, value in args.items() if name != "options"}
    if "options" in args:
        options = OPTIONS[member].model_validate(resolved(args["options"]))
        given |= {name: getattr(options, name) for name in options.model_fields_set}
    return given


def state_of(units: Mapping[str, StateUnit], name: str, member: str) -> Watched[object]:
    """The state a unit's member holds, read by the member's name."""
    state: Watched[object] = getattr(units[name], snake(member))
    return state


class _End:
    """What a reader gives once it has ended."""


_END: Final = _End()


async def has_ended(state: Watched[object]) -> bool:
    """Whether a reader of `state` is given what it holds and then ends."""
    readers = aiter(state)
    await anext(readers)
    rest = asyncio.ensure_future(anext(readers, _END))
    await turns()
    if not rest.done():
        rest.cancel()
        await asyncio.gather(rest, return_exceptions=True)
        return False
    return rest.result() is _END


# ── A case, played ──────────────────────────────────────────────────────


async def collect(frames: Events[Frame | FrameRefusal], heard: list[Frame | FrameRefusal]) -> None:
    """Keep what `frames` gives, in order."""
    async with frames:
        async for frame in frames:
            heard.append(frame)


async def play(case: ClientStateUnitsCasesItem) -> None:
    transport = transport_of(case.transport)
    made = create_test_client(timing=ClientTiming(), transport=transport)
    client = made.client
    searches = Searches()
    async with client:
        units: dict[str, StateUnit] = {name: MAKERS[case.unit](client, searches, given) for name, given in case.made.items()}
        heard: list[Frame | FrameRefusal] = []
        listening = case.listen
        # Taken now, before anything runs, so what is said from the moment the units are made is heard.
        collector = asyncio.ensure_future(collect(client.bus.frames_among(listening), heard)) if listening else None
        told = 0
        try:
            for at, step in enumerate(case.steps):
                try:
                    told = await perform(step, client, transport, searches, units, heard, told)
                except AssertionError as broken:
                    raise AssertionError(f"steps[{at}] {step}: {broken}") from broken
        finally:
            for unit in units.values():
                unit.dispose()
            if collector is not None:
                collector.cancel()
                await asyncio.gather(collector, return_exceptions=True)
            await settle()


def request_id(transport: FaultyTransport, channel: str, nth: int) -> str | None:
    """The correlation id the `nth` request sent on `channel` carried."""
    sent = [entry for entry in transport.request_log if entry.channel == channel]
    assert len(sent) > nth, f"request #{nth} on {channel} was not sent"
    return sent[nth].correlation_id


def sent_on(transport: FaultyTransport, channel: str) -> list[JsonValue]:
    """The payload of each request sent on `channel`, in order."""
    return [dict(entry.payload) for entry in transport.request_log if entry.channel == channel]


async def perform(
    step: ClientStateUnitsStepsItem,
    client: Client,
    transport: FaultyTransport,
    searches: Searches,
    units: Mapping[str, StateUnit],
    heard: list[Frame | FrameRefusal],
    told: int,
) -> int:
    """Perform one step. Returns how much of what was heard has been checked."""
    match step:
        case "settle":
            await settle()
        case ClientStateUnitsSay():
            client.bus.emit(step.say, payload(step.payload), correlation_id=step.correlation_id)
        case ClientStateUnitsDeliver():
            transport.deliver(Frame(channel=step.deliver, payload=payload(step.payload), correlation_id=step.correlation_id))
        case ClientStateUnitsAnswer():
            asked = request_id(transport, step.answer, step.nth)
            transport.deliver(Frame(channel=step.reply, payload=payload(step.payload), correlation_id=asked))
        case ClientStateUnitsQueueReply():
            transport.queue_reply(step.queue_reply, [resolved(step.response)])
        case ClientStateUnitsInvoke():
            method: Method = getattr(units[step.of], snake(step.invoke))
            method(**arguments(step.invoke, method, step.args))
        case ClientStateUnitsStepsItemPass():
            # What is ready runs at the time it became ready, before the clock moves; what falls due runs to its end.
            await settle()
            await pass_time(duration_ms(step.pass_) / 1000)
            await settle()
        case ClientStateUnitsDispose():
            units[step.dispose].dispose()
        case ClientStateUnitsReopen():
            transport.set_state("reconnecting")
            transport.set_state("open")
        case ClientStateUnitsAnswerSearch():
            searches.answer(step.answer_search, step.results)
        case ClientStateUnitsSearched():
            queries = [query for query, _ in searches.asked]
            assert queries == step.searched, f"the search was asked {queries!r}"
        case ClientStateUnitsExpect():
            for name, members in step.expect.items():
                for member, value in members.items():
                    held = wire(state_of(units, name, member).value)
                    assert matches(resolved(value), held), f"{name}.{member} holds {held!r}, not {value!r}"
        case ClientStateUnitsSentCount():
            sent = sent_on(transport, step.sent)
            assert len(sent) == step.count, f"{len(sent)} requests were sent on {step.sent}, not {step.count}"
        case ClientStateUnitsSentPayloads():
            sent = sent_on(transport, step.sent)
            assert matches(resolved(step.payloads), sent), f"sent on {step.sent}: {sent!r}"
        case ClientStateUnitsNothingSent():
            assert list(transport.request_log) == [], f"requests were sent: {list(transport.request_log)!r}"
        case ClientStateUnitsHeard():
            await settle()
            frames: list[Frame] = []
            for one in heard[told:]:
                assert isinstance(one, Frame), f"heard a refusal: {one!r}"
                frames.append(one)
            got = [{"channel": frame.channel, "payload": dict(frame.payload), "correlationId": frame.correlation_id} for frame in frames]
            assert len(step.heard) == len(got), f"heard {got!r}"
            for wanted, frame in zip(step.heard, frames, strict=True):
                correlation = wanted.correlation_id
                expected_id = (
                    request_id(transport, correlation.sent, correlation.nth)
                    if isinstance(correlation, ClientStateUnitsCorrelationIdObject)
                    else correlation
                )
                assert frame.channel == wanted.channel, f"heard {got!r}"
                assert matches(resolved(wanted.payload), dict(frame.payload)), f"heard {got!r}"
                assert frame.correlation_id == expected_id, f"heard {got!r}"
            return len(heard)
        case ClientStateUnitsEnded():
            for name, ended in step.ended.items():
                for member in ended:
                    assert await has_ended(state_of(units, name, member)), f"{name}.{member} has not ended"
        case ClientStateUnitsBusDestroyed():
            destroyed = client.bus.destroyed
            assert destroyed is step.bus_destroyed, f"the client's bus is{'' if destroyed else ' not'} destroyed"
    return told


# ── The tests ───────────────────────────────────────────────────────────


def test_this_sdk_makes_each_unit_it_has_cases_of_and_no_other() -> None:
    # A unit the table states no case of (the cache, whose behaviour its own tables hold) needs no maker here.
    assert set(MAKERS) == {case.unit for case in TABLE.cases}


def test_every_case_is_of_a_unit_the_names_table_has() -> None:
    named = {row.unit for row in NAMES.state_units}
    assert {case.unit for case in TABLE.cases} <= named


@pytest.mark.parametrize("case", TABLE.cases, ids=[f"{case.unit}: {case.case}" for case in TABLE.cases])
def test_a_unit_does_what_its_case_says(case: ClientStateUnitsCasesItem) -> None:
    run_still(play(case))


def test_the_jobs_state_is_written_with_every_field_it_has() -> None:
    whole = wire(JobsState(jobs=[], is_listed=True, failure=BusRequestError("bus.timeout", "nobody answered")))
    assert isinstance(whole, dict)
    assert {snake(name) for name in whole} == {field.name for field in fields(JobsState)}


def test_the_runner_fails_a_case_whose_check_is_wrong() -> None:
    case = next(case for case in TABLE.cases if case.unit == "match")
    steps = [ClientStateUnitsHeard(heard=[]) if isinstance(step, ClientStateUnitsHeard) else step for step in case.steps]
    told = case.model_copy(update={"steps": steps})
    with pytest.raises(AssertionError, match="heard"):
        run_still(play(told))
