"""`Bus.answer`, held to `protocol/specs/src/bus/answer-cases.json`: the table every SDK's answer runs.

Each case's frame is read as its transport carried it on the operation's
request channel (`heard`), and handed to `answer` with a handler that does
what the case's `handled` says. What the answer sent, its channel, its
payload and its correlation id, is held to the case's `sends`.
"""

from collections.abc import Coroutine
from typing import Final

import pytest
import xynolog_protocol_data
from aio import run
from checkout import PROTOCOL
from json_values import JsonObject
from xynolog_protocol_data import BusAnswerCasesAnswers, BusAnswerCasesCasesItem, BusAnswerCasesFails, BusAnswerCasesRaises

from xynolog import operations
from xynolog.bus import Bus, heard
from xynolog.channel import Operation
from xynolog.model import WireModel, written
from xynolog.testing import FaultyTransport
from xynolog.timing import ClientTiming
from xynolog.transport import Frame
from xynolog.types import CommandError, Delivered

TABLE: Final = xynolog_protocol_data.bus_answer_cases(PROTOCOL)
"""A case's `handled` is what the handler does when it is handed the request; left out, it is never handed one. Its `sends`
is what the answer sends; null when it sends nothing."""


def stated(frame: Frame) -> JsonObject:
    """What was sent, as a case states it."""
    sent: JsonObject = {"channel": frame.channel, "payload": dict(frame.payload)}
    if frame.correlation_id is not None:
        sent["correlationId"] = frame.correlation_id
    return sent


async def answered[Q: WireModel, R: WireModel, F: WireModel](
    operation: Operation[Q, R, F], case: BusAnswerCasesCasesItem
) -> list[JsonObject]:
    """What `answer` sent for the case's frame, read on `operation`'s request channel."""
    transport = FaultyTransport(channels=())
    handed: list[Delivered[Q]] = []

    async def handle(request: Delivered[Q]) -> R | CommandError:
        handed.append(request)
        match case.handled:
            case BusAnswerCasesAnswers(answers=result):
                return operation.result.decode(result)
            case BusAnswerCasesFails(fails=failure):
                return CommandError.model_validate(failure)
            case BusAnswerCasesRaises(raises=message):
                raise RuntimeError(message)
            case None:
                return CommandError(message="a request the case never hands the handler was handed it")

    payload = case.frame.payload
    assert isinstance(payload, dict), f"{case.why}: the frame's payload is no object"
    carried = Frame(channel=case.frame.channel, payload=payload, correlation_id=case.frame.correlation_id)
    await Bus(transport, ClientTiming()).answer(operation, heard(operation.request, carried), handle)
    assert len(handed) == (0 if case.handled is None else 1), "the handler is handed what the case hands it, once"
    return [stated(frame) for frame in transport.emitted]


def answered_by_name(case: BusAnswerCasesCasesItem) -> Coroutine[None, None, list[JsonObject]]:
    """What `answer` sent for `case`, by the operation the case names."""
    match case.operation:
        case operations.GATHER_LIMITS_REQUESTED.request.name:
            return answered(operations.GATHER_LIMITS_REQUESTED, case)
        case operations.BROWSE_DIRECTORY_REQUESTED.request.name:
            return answered(operations.BROWSE_DIRECTORY_REQUESTED, case)
        case operations.BROWSE_RESOURCE_REQUESTED.request.name:
            return answered(operations.BROWSE_RESOURCE_REQUESTED, case)
        case named:
            raise AssertionError(f"this runner answers no request of {named}")


def test_the_table_has_a_case_of_each_kind() -> None:
    assert {type(case.handled) for case in TABLE.cases} == {BusAnswerCasesAnswers, BusAnswerCasesFails, BusAnswerCasesRaises, type(None)}
    assert any(case.sends is None for case in TABLE.cases)
    assert any(case.frame.correlation_id is None for case in TABLE.cases)


@pytest.mark.parametrize("case", TABLE.cases, ids=lambda case: case.why)
def test_a_request_is_answered_as_the_table_states(case: BusAnswerCasesCasesItem) -> None:
    assert case.frame.channel == case.operation
    assert run(answered_by_name(case)) == ([] if case.sends is None else [written(case.sends)])
