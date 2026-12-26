"""Trying again, held to the cases every SDK runs (`protocol/specs/src/retry/cases.json`).

The table states five rules. This SDK keeps the ones it has a use for, and the
rest are named below with what will bring each: a rule the table gains, or one
this SDK comes to keep, fails here until this file says so.
"""

import asyncio
from typing import Final

import pytest
import xynolog_protocol_data
from aio import run
from checkout import PROTOCOL
from pydantic import TypeAdapter
from xynolog_protocol_data import (
    RetryCasesBoot,
    RetryCasesFollow,
    RetryCasesJob,
    RetryCasesRefresh,
    RetryCasesRetryAfterItem,
    RetryCasesRulesItem,
    RetryCasesTransport,
)

from xynolog.errors import TransportError, XynologError
from xynolog.retry import BOOT, RETRY_RULES, RetryFacts, equal_jitter, retry_after_ms, retry_with_backoff
from xynolog.types import RequestFailureCode, RetryBudget

TABLE: Final = xynolog_protocol_data.retry_cases(PROTOCOL)
CODE: TypeAdapter[RequestFailureCode] = TypeAdapter(RequestFailureCode)


def test_every_rule_of_the_table_is_kept() -> None:
    assert set(RETRY_RULES) == {row.rule for row in TABLE.rules}


def facts(row: RetryCasesRulesItem) -> RetryFacts:
    match row:
        case RetryCasesBoot() | RetryCasesJob() | RetryCasesRefresh():
            return RetryFacts(status=row.status)
        case RetryCasesTransport():
            # A row that omits `keyed` states a request with no key (the table's `$comment`).
            return RetryFacts(status=row.status, method=row.method, keyed=row.keyed is True)
        case RetryCasesFollow():
            return RetryFacts(code=CODE.validate_python(row.code))


@pytest.mark.parametrize("row", TABLE.rules, ids=lambda row: f"{row.rule}: {row.why}")
def test_a_rule_answers_as_the_table_does(row: RetryCasesRulesItem) -> None:
    assert RETRY_RULES[row.rule].retryable(facts(row)) is row.retries, row.why


@pytest.mark.parametrize("row", TABLE.retry_after, ids=lambda row: row.why)
def test_a_retry_after_header_states_the_wait_the_table_gives(row: RetryCasesRetryAfterItem) -> None:
    assert retry_after_ms(row.header) == row.ms, row.why


def test_jitter_stays_between_half_the_cap_and_the_cap() -> None:
    for _ in range(1000):
        assert 500 <= equal_jitter(1000) <= 1000


def refused(status: int, retry_after: int | None = None) -> TransportError:
    return TransportError.of_status(f"refused {status}", status, retry_after)


def worth_another(error: XynologError) -> bool:
    return BOOT.retryable(RetryFacts(status=error.status))


def test_a_budget_is_spent_and_the_last_failure_raised() -> None:
    async def scenario() -> tuple[int, int | None]:
        made = 0

        async def attempt() -> None:
            nonlocal made
            made += 1
            raise refused(503)

        try:
            await retry_with_backoff(
                RetryBudget(attempts=3, initial_delay_ms=1, max_delay_ms=2), attempt, retryable=worth_another, give_up=asyncio.Event()
            )
        except TransportError as error:
            return made, error.status
        return made, None

    assert run(scenario()) == (3, 503)


def test_a_failure_not_worth_another_attempt_is_raised_at_once_and_a_success_ends_the_attempts() -> None:
    async def scenario() -> tuple[int, str]:
        made = 0

        async def refused_outright() -> None:
            nonlocal made
            made += 1
            raise refused(409)

        async def third_time() -> str:
            nonlocal made
            made += 1
            if made < 4:
                raise refused(429)
            return "accepted"

        policy = RetryBudget(attempts=5, initial_delay_ms=1, max_delay_ms=1)
        with pytest.raises(TransportError):
            await retry_with_backoff(policy, refused_outright, retryable=worth_another, give_up=asyncio.Event())
        answer = await retry_with_backoff(policy, third_time, retryable=worth_another, give_up=asyncio.Event())
        return made, answer

    assert run(scenario()) == (4, "accepted")


def test_the_wait_a_failure_states_is_a_floor_under_the_backoff() -> None:
    async def scenario() -> float:
        made = 0

        async def attempt() -> None:
            nonlocal made
            made += 1
            if made == 1:
                raise refused(429, retry_after=60)

        started = asyncio.get_running_loop().time()
        await retry_with_backoff(
            RetryBudget(attempts=2, initial_delay_ms=1, max_delay_ms=1), attempt, retryable=worth_another, give_up=asyncio.Event()
        )
        return asyncio.get_running_loop().time() - started

    assert run(scenario()) >= 0.06


def test_giving_up_ends_a_wait_in_progress_with_the_failure_that_began_it() -> None:
    async def scenario() -> tuple[int, float]:
        made = 0
        give_up = asyncio.Event()

        async def attempt() -> None:
            nonlocal made
            made += 1
            raise refused(429, retry_after=60_000)

        started = asyncio.get_running_loop().time()
        retrying = asyncio.ensure_future(
            retry_with_backoff(
                RetryBudget(attempts=5, initial_delay_ms=1, max_delay_ms=1), attempt, retryable=worth_another, give_up=give_up
            )
        )
        await asyncio.sleep(0.01)
        give_up.set()
        with pytest.raises(TransportError):
            await retrying
        return made, asyncio.get_running_loop().time() - started

    made, took = run(scenario())
    assert made == 1
    assert took < 5
