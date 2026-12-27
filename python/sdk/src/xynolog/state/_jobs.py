"""The job a unit delegated last, as state: what is under way, the job as the queue has it, and why it ended without completing.

The job is held from the queue's answer to its creation, and stays once it has
ended, until it is dismissed or the next is asked for. A job asked for before
the last goes on, and is not shown.
"""

from typing import Final, final

from xynolog._reading import Reading
from xynolog.errors import BusRequestError, DelegationFailure, JobError, TransportError
from xynolog.namespaces.follow import Delegation
from xynolog.state._tasks import Tasks
from xynolog.types import Job
from xynolog.watched import Variable, Watched

__all__ = ["Delegated"]


@final
class Delegated[T]:
    """See the module's documentation. `T` is what the unit says of the job that is under way, `idle` when none is."""

    def __init__(self, tasks: Tasks, idle: T) -> None:
        self._tasks: Final = tasks
        self._idle: Final = idle
        self._under_way: Final = Variable[T](idle)
        self._job: Final = Variable[Job | None](None)
        self._failure: Final = Variable[DelegationFailure | None](None)
        self._asked = 0
        """How many were asked for: the last is the one shown."""

    @property
    def under_way(self) -> Watched[T]:
        """What is said of the job that is under way."""
        return Reading(self._under_way)

    @property
    def job(self) -> Watched[Job | None]:
        """The job asked for last, or none."""
        return Reading(self._job)

    @property
    def failure(self) -> Watched[DelegationFailure | None]:
        """Why it ended without completing, or none."""
        return Reading(self._failure)

    def show(self, under_way: T, delegation: Delegation) -> None:
        """Show the job `delegation` asks for from now on, as `under_way` until it ends, followed among the unit's tasks."""
        self._asked += 1
        self.dismiss()
        self._under_way.set(under_way)
        self._tasks.run(self._follow(delegation, self._asked))

    async def _follow(self, delegation: Delegation, turn: int) -> None:
        try:
            async for job in delegation:
                if turn == self._asked:
                    self._job.set(job)
        except (JobError, BusRequestError, TransportError) as failure:
            # Why it ended is said before the end itself.
            if turn == self._asked:
                self._failure.set(failure)
        finally:
            # An error that is no follower's is raised on, and nothing is under way all the same.
            if turn == self._asked:
                self._under_way.set(self._idle)

    def dismiss(self) -> None:
        """Show the job no more, nor why it ended."""
        self._job.set(None)
        self._failure.set(None)

    def end(self) -> None:
        """Nothing is under way here. The job is left as it was seen last."""
        self._under_way.set(self._idle)
        self._under_way.end()
        self._job.end()
        self._failure.end()
