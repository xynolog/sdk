"""Trying again: which failures are worth another attempt, and how long to keep at it.

The two are separate questions. A `RetryRule` answers the first for one
context, as `protocol/specs/src/retry/cases.json` states it. A `RetryBudget` answers
the second: a budget of attempts, and the backoff between them. The budgets a
client keeps are `protocol/specs/src/client/timing.json`'s (`xynolog.timing`).
"""

import asyncio
import random
import re
from collections.abc import Awaitable, Callable
from dataclasses import dataclass
from typing import Final, final

from xynolog.errors import XynologError
from xynolog.types import RetryBudget

__all__ = [
    "RetryFacts",
    "RetryRule",
    "equal_jitter",
    "retry_after_ms",
    "retry_with_backoff",
]


@final
@dataclass(frozen=True, slots=True, kw_only=True)
class RetryFacts:
    """What is known of a failure when someone asks whether to try again. A status or method not stated is `None`."""

    status: int | None = None
    method: str | None = None
    keyed: bool = False
    """Whether the request carries an `Idempotency-Key`. Not stated is no key, as the table reads a row that omits it."""


@final
@dataclass(frozen=True, slots=True, kw_only=True)
class RetryRule:
    """Which failures one context tries again: one rule of `protocol/specs/src/retry/rules.json`.

    `xynolog.retry_rules` holds each rule's values.
    """

    name: str
    """The rule's name in the table."""
    statuses: tuple[int, ...]
    """The statuses it retries."""
    status_from: int | None
    """When the rule states it, a status at or above which every status is retried too."""
    idempotent_methods: tuple[str, ...] | None
    """When the rule states them, the methods a repeat of which cannot cause a second effect: a request of
    another method is retried only when it carries an `Idempotency-Key`. A rule that states none does not
    ask about the request."""
    no_response: bool
    """Whether it retries a failure that had no response."""

    def retryable(self, facts: RetryFacts) -> bool:
        """Whether a failure of these facts is worth another attempt."""
        if facts.status is None:
            return self.no_response
        if (
            self.idempotent_methods is not None
            and not facts.keyed
            and (facts.method is None or facts.method.upper() not in self.idempotent_methods)
        ):
            return False
        return facts.status in self.statuses or (self.status_from is not None and facts.status >= self.status_from)


_WHOLE_SECONDS: Final = re.compile(r"[0-9]+", re.ASCII)


def retry_after_ms(header: str | None) -> int | None:
    """The wait a `Retry-After` header states, when it gives whole seconds, the form the gateway sends."""
    if header is None:
        return None
    stated = header.strip()
    return int(stated) * 1000 if _WHOLE_SECONDS.fullmatch(stated) else None


def equal_jitter(cap_ms: float) -> float:
    """Half of `cap_ms`, and a random share of the other half.

    Callers that back off by one schedule against one gateway come back at the
    same instant and deliver again the burst that failed. The random half
    keeps them apart, and the wait never exceeds the cap.
    """
    return cap_ms / 2 + random.random() * (cap_ms / 2)


async def _set_within(event: asyncio.Event, wait_ms: float) -> bool:
    """Whether `event` was set by the end of the wait, which ends as soon as it is."""
    try:
        async with asyncio.timeout(wait_ms / 1000):
            await event.wait()
    except TimeoutError:
        return False
    return True


async def retry_with_backoff[T](
    policy: RetryBudget,
    attempt: Callable[[], Awaitable[T]],
    *,
    retryable: Callable[[XynologError], bool],
    give_up: asyncio.Event,
) -> T:
    """Run `attempt` until it succeeds, `policy`'s attempts are spent, or it fails in a way `retryable` does not accept.

    The wait before each further attempt is the policy's jittered backoff, and
    never less than the wait the failure itself stated (a refusal's
    `Retry-After`). Once `give_up` is set no further attempt is made, and a
    wait in progress ends. The last failure is raised as it was.
    """
    cap_ms = policy.initial_delay_ms
    made = 1
    while True:
        try:
            return await attempt()
        except XynologError as error:
            if made >= policy.attempts or give_up.is_set() or not retryable(error):
                raise
            wait_ms = max(equal_jitter(cap_ms), error.retry_after_ms or 0)
            if await _set_within(give_up, wait_ms):
                raise
        cap_ms = min(cap_ms * 2, policy.max_delay_ms)
        made += 1
