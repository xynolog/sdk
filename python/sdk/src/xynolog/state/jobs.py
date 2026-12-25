"""Every job of a knowledge base, or of one of its resources, as one state.

It is every job the queue has, whoever asked for it: the open ones, and each
that ended, for as long as the queue keeps it. It rests on the queue's word
alone (`protocol/contract/JOBS.md` § Following every job), and starts no job
and cancels none.

It lists the jobs each time the client's stream opens, a page after another,
and takes each change of a job as the dispatcher announces it. Of two copies of
a job it holds the one of the higher revision, however each reached it. An
announcement it cannot read may be of any job, so it lists them all again. A
listing that fails is told as the state's `failure`, and the jobs stay as they
were last known; one that may yet succeed is begun again after the client's
`job_status_poll_ms`.

Announcements, openings and pages each reach it in a task of its own, and each
is taken whole, in one turn of the loop: none is taken in the midst of another.
Which of two that are ready at once is taken first does not matter to the jobs
it comes to hold. A listing remembers what was announced since it began, so a
page that was read before an announcement neither brings back a job the queue
has let go of nor lets go of one it was too early to give; and an opening gives
up the listing before it, whose answer is then not read, though it has come.
"""

import asyncio
from collections.abc import Sequence
from dataclasses import replace
from types import TracebackType
from typing import Final, Self, final, override

from xynolog._reading import Reading
from xynolog.bus import Typed
from xynolog.client import XynologClient
from xynolog.errors import BusRequestError, TransportError
from xynolog.identifiers import JobId, ResourceId
from xynolog.retry import FOLLOW, RetryFacts
from xynolog.state._tasks import Tasks
from xynolog.state_unit import StateUnit
from xynolog.transport import ConnectionState, Transport
from xynolog.types import FrameRefusal, Job, JobAnnouncement, JobListRequest, JobPosition, JobsState
from xynolog.watched import Variable, Watched

__all__ = ["JobsStateUnit"]

_PAGE_JOBS: Final = 200
"""How many jobs each page is asked for."""


@final
class JobsStateUnit(StateUnit):
    """See the module's documentation. It follows the jobs of `resource_id`, or, without one, every job of the knowledge base."""

    def __init__(self, client: XynologClient[Transport], resource_id: ResourceId | None = None) -> None:
        self._client: Final = client
        self._resource_id: Final = resource_id
        self._state: Final = Variable(JobsState(jobs=[], is_listed=False))
        self._held: Final[dict[JobId, Job]] = {}
        self._heard_of: set[JobId] | None = None
        """Each job the listing under way has given, or that was announced since it began: none when no listing is."""
        self._listing: asyncio.Task[None] | asyncio.TimerHandle | None = None
        """The listing under way, or the wait to list again."""
        self._tasks: Final = Tasks()
        # Taken now, so each job announced from here on is heard.
        self._tasks.run(self._listen(client.job.announce()))
        self._tasks.run(self._list_at_openings(client.transport.state))

    @property
    def state(self) -> Watched[JobsState]:
        """The jobs, whether they have been listed yet, and why the last listing failed."""
        return Reading(self._state)

    async def _listen(self, announced: Typed[JobAnnouncement]) -> None:
        async with announced:
            async for one in announced:
                if isinstance(one, FrameRefusal):
                    self._list()
                else:
                    self._heard(one.payload)

    async def _list_at_openings(self, connection: Watched[ConnectionState]) -> None:
        # Each `open` given is an opening, though the state it opened from was missed: a state given again has changed since.
        async for now in connection:
            if now == "open":
                self._list()

    def _heard(self, announced: JobAnnouncement) -> None:
        job_id, job = announced.job_id, announced.job
        if job is not None and self._resource_id is not None and job.params.resource_id != self._resource_id:
            return
        if self._heard_of is not None:
            self._heard_of.add(job_id)
        changed = self._take(job) if job is not None else self._held.pop(job_id, None) is not None
        if changed:
            self._show()

    def _take(self, job: Job) -> bool:
        """Hold `job`, unless the copy held is as late. Whether it was taken."""
        held = self._held.get(job.metadata.id)
        if held is not None and held.metadata.revision >= job.metadata.revision:
            return False
        self._held[job.metadata.id] = job
        return True

    def _in_order(self) -> list[Job]:
        """The jobs held, oldest first and by id among equals: the queue's own order, which compares both as text."""
        return sorted(self._held.values(), key=lambda job: (job.metadata.created, job.metadata.id))

    def _show(self) -> None:
        self._state.set(replace(self._state.value, jobs=self._in_order()))

    def _list(self) -> None:
        """Begin a listing, in place of the one under way or the wait for one."""
        self._give_up_listing()
        self._heard_of = set()
        self._listing = self._tasks.run(self._listed(self._heard_of))

    def _give_up_listing(self) -> None:
        """Give up the listing under way, whose answer is then not read, or the wait for one."""
        if self._listing is not None:
            self._listing.cancel()
        self._listing = self._heard_of = None

    async def _listed(self, heard_of: set[JobId]) -> None:
        """A listing: every page of the jobs, one after another."""
        after: JobPosition | None = None
        while True:
            try:
                page = await self._client.job.list(JobListRequest(resource_id=self._resource_id, after=after, limit=_PAGE_JOBS))
            except (BusRequestError, TransportError) as failure:
                self._failed(failure)
                return
            self._take_page(page.jobs, heard_of)
            if page.next is None:
                break
            self._show()
            after = page.next
        self._heard_of = None
        for lacked in self._held.keys() - heard_of:
            del self._held[lacked]
        self._state.set(JobsState(jobs=self._in_order(), is_listed=True))

    def _take_page(self, jobs: Sequence[Job], heard_of: set[JobId]) -> None:
        for job in jobs:
            job_id = job.metadata.id
            if job_id in heard_of and job_id not in self._held:
                # The queue has let go of it since the page was read.
                continue
            heard_of.add(job_id)
            self._take(job)

    def _failed(self, failure: BusRequestError | TransportError) -> None:
        """Say why the listing under way failed, and wait to list again when it may yet succeed."""
        self._heard_of = None
        self._state.set(replace(self._state.value, failure=failure))
        if FOLLOW.retryable(RetryFacts(code=failure.code)):
            self._listing = asyncio.get_running_loop().call_later(self._client.timing.job_status_poll_ms / 1000, self._list)

    @override
    def dispose(self) -> None:
        self._tasks.stop()
        self._give_up_listing()
        self._state.end()

    async def __aenter__(self) -> Self:
        return self

    async def __aexit__(self, kind: type[BaseException] | None, error: BaseException | None, trace: TracebackType | None) -> None:
        self.dispose()
        await self._tasks.ended()
