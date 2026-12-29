"""Generation, as state: whether a resource is being generated, the job as the queue has it, and why it ended without a result.

The job stays once it has ended, until it is dismissed (`dismiss_job`) or the
next generation begins, and so does why it ended without a result.
"""

from types import TracebackType
from typing import Final, Self, final, override

from xynolog.client import XynologClient
from xynolog.errors import DelegationFailure
from xynolog.identifiers import UserId
from xynolog.state._jobs import Delegated
from xynolog.state._tasks import Tasks
from xynolog.state_unit import StateUnit
from xynolog.transport import Transport
from xynolog.types import GenerationJobParams, Job
from xynolog.watched import Watched

__all__ = ["YieldStateUnit"]


@final
class YieldStateUnit(StateUnit):
    """See the module's documentation. `locale` is the language a generation is written in when its request states none: BCP 47."""

    def __init__(self, client: XynologClient[Transport], locale: str) -> None:
        self._client: Final = client
        self._locale: Final = locale
        self._tasks: Final = Tasks()
        self._delegated: Final = Delegated[bool](self._tasks, False)
        self._disposed = False

    @property
    def is_generating(self) -> Watched[bool]:
        """Whether a generation is on its way: from the asking for it to its end."""
        return self._delegated.under_way

    @property
    def job(self) -> Watched[Job | None]:
        """The generation asked for last, as the queue has it: who holds it, how far they are, and how it ended.

        There is none before the queue has answered for it, and once it is dismissed.
        """
        return self._delegated.job

    @property
    def failure(self) -> Watched[DelegationFailure | None]:
        """Why the last generation ended without a result, until it is dismissed or the next begins."""
        return self._delegated.failure

    def generate(self, params: GenerationJobParams, asked_of: UserId | None = None) -> None:
        """Generate a resource from a gathered context, as `client.yield_.delegate` does.

        It is written in this unit's locale when `params` states no language.
        """
        if self._disposed:
            return
        if not params.language:
            params = params.model_copy(update={"language": self._locale})
        self._delegated.show(True, self._client.yield_.delegate(params, asked_of))

    def dismiss_job(self) -> None:
        """Show the last generation no more, nor why it ended."""
        if self._disposed:
            return
        self._delegated.dismiss()

    @override
    def dispose(self) -> None:
        self._disposed = True
        self._tasks.stop()
        self._delegated.end()

    async def __aenter__(self) -> Self:
        return self

    async def __aexit__(self, kind: type[BaseException] | None, error: BaseException | None, trace: TracebackType | None) -> None:
        self.dispose()
        await self._tasks.ended()
