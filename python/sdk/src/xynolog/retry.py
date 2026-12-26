"""Trying again: which failures are worth another attempt, and how long to keep at it.

The two are separate questions. A `RetryRule` answers the first for one
context, as `protocol/specs/src/retry/cases.json` states it. A `RetryBudget` answers
the second: a budget of attempts, and the backoff between them. The budgets a
client keeps are `protocol/specs/src/client/timing.json`'s (`xynolog.timing`).
"""

import asyncio
import random
import re
from collections.abc import Awaitable, Callable, Mapping
from dataclasses import dataclass
from types import MappingProxyType
from typing import Final, final

from xynolog._retry_rules import RULES
from xynolog.errors import XynologError
from xynolog.types import RequestFailureCode, RetryBudget

__all__ = [
    "BOOT",
    "FOLLOW",
    "JOB",
    "REFRESH",
    "RETRY_RULES",
    "TRANSPORT",
    "RetryFacts",
    "RetryRule",
    "equal_jitter",
    "retry_after_ms",
    "retry_with_backoff",
]


@final
@dataclass(frozen=True, slots=True, kw_only=True)
class RetryFacts:
    """What is known of a failure when someone asks whether to try again. A status, method or code not stated is `None`."""

    status: int | None = None
    method: str | None = None
    keyed: bool = False
    """Whether the request carries an `Idempotency-Key`. Not stated is no key, as the table reads a row that omits it."""
    code: RequestFailureCode | None = None
    """The code the request failed with, which only `FOLLOW` is asked about."""


@final
@dataclass(frozen=True, slots=True)
class RetryRule:
    """Which failures one context tries again."""

    name: str
    retryable: Callable[[RetryFacts], bool]


def _boot(facts: RetryFacts) -> bool:
    return facts.status in RULES.boot.statuses


BOOT: Final = RetryRule("boot", _boot)
"""A boot pass or a bus request, where the peer is usually seconds from ready:
the statuses that say "up, but not now". A `500` is not among them: replaying
it re-runs whatever broke it."""


def _transport(facts: RetryFacts) -> bool:
    rule = RULES.transport
    if facts.status is None:
        return False
    repeatable = facts.keyed or (facts.method is not None and facts.method.upper() in rule.idempotent_methods)
    return repeatable and facts.status in rule.statuses


TRANSPORT: Final = RetryRule("transport", _transport)
"""An HTTP client's request. A retryable status applies only when a repeat
cannot cause a second effect: its method cannot, or it carries an
`Idempotency-Key`, whose repeat the server answers as it answered the first.
An unkeyed POST answered `502` may already have been processed. A `401` is not
retried: a refused credential is renewed before any rule is asked, and the
same token gets the same answer."""


def _refresh(facts: RetryFacts) -> bool:
    rule = RULES.refresh
    if facts.status is None:
        return rule.no_response
    return facts.status in rule.statuses or facts.status >= rule.status_from


REFRESH: Final = RetryRule("refresh", _refresh)
"""Exchanging a refresh token at its issuer. The issuer's answer is the verdict
and its absence never is: no response at all, or one saying "not now", is
transient; a refused grant, and any fault this rule does not name, is
terminal, because trying again only delays a sign-in the person must perform
anyway."""


def _job(facts: RetryFacts) -> bool:
    rule = RULES.job
    return facts.status is not None and (facts.status in rule.statuses or facts.status >= rule.status_from)


JOB: Final = RetryRule("job", _job)
"""A job, which a worker failed, tried again: where not trying again discards
paid work. A status from 500 up is retried here where a boot pass refuses it,
because the alternative is throwing a long attempt away over one fault, and a
retried job takes its units up where their cursors stand. A worker that
classes a failure it was given a status for asks this rule whether it is
`transient` (`FailureClass`)."""


def _follow(facts: RetryFacts) -> bool:
    return facts.code is not None and facts.code in RULES.follow.codes


FOLLOW: Final = RetryRule("follow", _follow)
"""A job's follower's ask for the job's status (`job:status-requested`), asked
about the code the ask failed with. The follower may have missed how its job
ended, so an ask that failed with one of the table's `follow.codes` is made
again after the client's `job_ask_again_ms`. Any other ends the follower with
it, never the job (`protocol/contract/JOBS.md` § Following a job). And a listing of
every job (`xynolog.state.JobsStateUnit`), asked the same: one that failed with
such a code is begun again after the same wait, and after any other the jobs
are listed at the stream's next opening, or the next announcement that cannot
be read (§ Following every job). And a held job's commit
(`xynolog.claims.HeldJob`), asked the same of each sending of its batch: one
that failed with such a code is followed by another
(`protocol/contract/WORKER-CONTRACT.md` A5)."""

RETRY_RULES: Final[Mapping[str, RetryRule]] = MappingProxyType({rule.name: rule for rule in (BOOT, FOLLOW, JOB, REFRESH, TRANSPORT)})
"""Every rule this SDK keeps, by its name in the table."""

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
