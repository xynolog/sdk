"""A worker, which is its program's and outlives a client: what it takes, the engine it does it with, and the job it has in hand.

The job in hand is the worker's, and not its client's. A client can close
while the worker's code is busy with the job, or before the end of its attempt
is answered. The next client the worker is given to says that end, before the
worker claims again.
"""

import asyncio
import uuid
from collections.abc import Callable, Mapping, Sequence
from dataclasses import dataclass
from datetime import UTC, datetime
from typing import Final, Literal, final

from pydantic import JsonValue, TypeAdapter

from xynolog._instant import instant
from xynolog._job_in_hand import Holding
from xynolog.model import stated
from xynolog.namespaces.links import Links
from xynolog.types import (
    ClaimRefusal,
    Engine,
    HeldJobStall,
    InferenceLimits,
    JobFilter,
    JobWorker,
    JobWorkerId,
    WorkerActiveJob,
    WorkerVitals,
)

__all__ = ["At", "ClaimWaits", "Own", "Told", "Worker"]

_FILTER: Final = TypeAdapter[JobFilter](JobFilter)


@final
@dataclass(frozen=True, slots=True)
class ClaimWaits:
    """The waits a worker keeps, each the value of protocol/specs/src/client/timing.json unless its `job.claim` stated another."""

    job_claim_ms: int
    """How long a claim, a list of workers or the end of an attempt waits for its answer."""
    held_job_stall_ms: int
    """How long a held job may show no activity before it is stalled."""
    held_job_stall_check_ms: int
    """How often a held job is looked at for a stall."""
    mark_commit_ms: int
    """How long one sending of a commit waits for the record's answer. The commit has twice this in all."""
    mark_commit_again_ms: int
    """How long after a sending failed the batch is sent again, where it did not fail by waiting."""


type Told = Literal["dropped", "listed", "given", "displaced", "closed"] | ClaimRefusal
"""What a worker's claims are told.

- `dropped`: their client's stream dropped, and the list of its workers is to
  be said again before the worker claims.
- `listed`: that list was answered.
- a `ClaimRefusal`: it was not taken.
- `given`: the attempt in hand was given its end.
- `displaced`: the worker was given to another client.
- `closed`: their client's stream has ended.
"""


@final
class At:
    """The claims a worker is given to: one client's."""

    def __init__(self, links: Links, waits: ClaimWaits, list_again: Callable[[], None], tell: Callable[[Told], None]) -> None:
        self.links: Final = links
        self.waits: Final = waits
        self.list_again: Final = list_again
        """Has the client say the list of its workers once more."""
        self.tell: Final = tell
        self.displaced = False
        """Whether the worker has been given to others since."""


def _told_at(at: datetime | None) -> str | None:
    return None if at is None else instant(at)


@final
class Own:
    """What a worker's claims and its held job share."""

    def __init__(self, accepts: Sequence[JobFilter], engine: Engine | None, limits: InferenceLimits | None) -> None:
        self.id: Final = JobWorkerId(str(uuid.uuid4()))
        self.accepts: Final = tuple(accepts)
        self.filters: Final[tuple[Mapping[str, JsonValue], ...]] = tuple(
            _FILTER.dump_python(accepted, mode="json", by_alias=True, exclude_none=True) for accepted in accepts
        )
        """Each filter as the wire carries it, which is what a job is compared with."""
        self.engine: Final = engine
        self.limits = limits
        self.at: At | None = None
        """The client's claims it is given to now."""
        self.held: Holding | None = None
        """The attempt in hand: one its code works on, or one whose end is still to be answered."""
        self._last_queued_event_at: datetime | None = None
        self._last_claim_at: datetime | None = None
        self._last_finished_at: datetime | None = None
        self._last_activity_at: datetime | None = None
        self._active_at: float | None = None
        """When the work was last active, by the loop's clock, which a silence is measured on."""
        self._held_since: datetime | None = None
        self._jobs_completed = 0

    def attach(self, at: At) -> None:
        """Give the worker to `at`, and take it from where it was."""
        before, self.at = self.at, at
        if before is not None:
            before.displaced = True
            before.tell("displaced")

    def detach(self, at: At) -> None:
        """The claims `at` have ended.

        A call that waits for the answer to an end fails as `bus.closed`, and
        the end stays the worker's to say. A commit that waits for the record
        fails so too. Claims whose worker is elsewhere change nothing.
        """
        if self.at is not at:
            return
        self.at = None
        if self.held is not None:
            self.held.end_commits()
            self.held.answered(None)

    def hold(self, holding: Holding) -> None:
        """`holding` is the attempt in hand, from now."""
        self.held = holding
        self.active()
        self._last_claim_at = self._held_since = self._last_activity_at

    def finished(self, *, completed: bool) -> None:
        """The end of the attempt in hand was answered: whether it ended as done."""
        self.held = self._held_since = None
        self.active()
        self._last_finished_at = self._last_activity_at
        if completed:
            self._jobs_completed += 1

    def active(self) -> None:
        """The work showed it is alive."""
        self._last_activity_at = datetime.now(UTC)
        self._active_at = asyncio.get_running_loop().time()

    def heard(self) -> None:
        """A job that waits was heard of."""
        self._last_queued_event_at = datetime.now(UTC)

    def stalled(self, threshold_ms: int) -> HeldJobStall | None:
        """The attempt in hand, when it has shown no activity for longer than `threshold_ms`.

        One is reported once. One whose end waits for its answer is never stalled.
        """
        holding = self.held
        if holding is None or holding.settled or holding.stall_reported:
            return None
        if self._active_at is None or self._last_activity_at is None or self._held_since is None:
            return None
        silent_for_ms = int((asyncio.get_running_loop().time() - self._active_at) * 1000)
        if silent_for_ms <= threshold_ms:
            return None
        holding.stall_reported = True
        return HeldJobStall(
            job_id=holding.record.job_id,
            job_type=holding.record.job_type,
            held_since=instant(self._held_since),
            last_activity_at=instant(self._last_activity_at),
            silent_for_ms=silent_for_ms,
            threshold_ms=threshold_ms,
        )

    def vitals(self) -> WorkerVitals:
        """What the worker can say of itself now."""
        return WorkerVitals(
            last_queued_event_at=_told_at(self._last_queued_event_at),
            last_claim_at=_told_at(self._last_claim_at),
            last_finished_at=_told_at(self._last_finished_at),
            last_activity_at=_told_at(self._last_activity_at),
            active_job=None
            if self.held is None or self._held_since is None
            else WorkerActiveJob(job_id=self.held.record.job_id, type=self.held.record.job_type, since=instant(self._held_since)),
            jobs_completed=self._jobs_completed,
        )

    def listed(self, *, takes: bool) -> JobWorker:
        """The worker as its client lists it: with its id when it takes jobs, and without when it takes none."""
        return stated(JobWorker(id=self.id if takes else None, accepts=list(self.accepts), engine=self.engine, limits=self.limits))


@final
class Worker:
    """One of the things a program runs that take jobs: what it takes, and the engine it does them with.

    A program makes one for each of its loops when it starts, and gives it to
    `job.claim` of whatever client it has. So a client made after a new
    sign-in finds that the job in hand is its worker's, and says the end that
    is still to be said before it claims.

    It is given to one client at a time: given to another, it is taken from
    the first, whose claims end.
    """

    def __init__(self, accepts: Sequence[JobFilter], engine: Engine | None = None, limits: InferenceLimits | None = None) -> None:
        """A worker that takes the jobs `accepts` describes, with an id made here, which is never another's.

        `engine` is what it does them with, and `limits` that engine's, where
        they are known.
        """
        self.own: Final = Own(accepts, engine, limits)
        """What the claims it is given to and its held job share. It is the package's: a program has its claims' `vitals`."""

    @property
    def id(self) -> JobWorkerId:
        """What it claims by."""
        return self.own.id

    @property
    def accepts(self) -> Sequence[JobFilter]:
        """The jobs it takes: each that matches any one of these."""
        return self.own.accepts

    @property
    def engine(self) -> Engine | None:
        """What it does them with. One that reads files for their text has none."""
        return self.own.engine

    @property
    def limits(self) -> InferenceLimits | None:
        """Its engine's limits, where they are known."""
        return self.own.limits

    def set_limits(self, limits: InferenceLimits) -> None:
        """Its engine's limits are `limits` from now on. The client it is given to says so to the queue."""
        if self.own.limits == limits:
            return
        self.own.limits = limits
        if self.own.at is not None:
            self.own.at.list_again()
