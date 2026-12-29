"""Which workers a client's program runs, said to the queue (WORKER-CONTRACT § Saying who works here).

A client says one list, of every worker it was given, and its answer says what
the account's workers hold. The list is the client's to say, and no worker says
one of its own. One list is unanswered at a time, and whatever asks for another
meanwhile has one more said, as things are by then.
"""

import asyncio
import uuid
from collections.abc import Sequence
from dataclasses import dataclass
from typing import Final, Literal, final

from xynolog import telemetry
from xynolog._job_end import End, EndWaits, RequestFailure, follows, job_error
from xynolog._worker import At, Own, Told
from xynolog.errors import BusRequestError, TransportError
from xynolog.namespaces.links import Links
from xynolog.operations import JOB_REGISTER_WORKERS
from xynolog.types import (
    ClaimRefusal,
    ConnectionState,
    FailedJobSettleCommand,
    JobHeld,
    JobRegisterWorkersCommand,
)
from xynolog.watched import Variable

__all__ = ["Held", "Roster", "refusal_of"]

_ENDED_UNSAID: Final = "The program that was doing this job ended without saying how it went."
"""The error of an attempt that an earlier run of the program left behind."""

type Held = Sequence[JobHeld]
"""What the account's workers hold, as a list's answer says it."""


def refusal_of(failure: RequestFailure) -> ClaimRefusal:
    """What a worker's code is told of a request that failed.

    A failure that no peer stated, of a reply that cannot be read among them, has no code.
    """
    return ClaimRefusal(code=failure.code if isinstance(failure, BusRequestError) else None, message=failure.message)


@final
@dataclass(slots=True, eq=False)
class _Member:
    """A worker the client was given."""

    own: Own
    at: At | None
    """Its claims, until they end."""
    standing: Literal["takes", "stopped", "elsewhere"] = "takes"
    """Whether it takes jobs here; was told to stop, and is listed as one that takes none now; or is another client's, which lists it."""
    stop: asyncio.Future[Held | None] | None = None
    """What a stop waits on: what the next list's answer shows, or nothing where it gets none."""


@final
class Roster:
    """The workers a client was given."""

    def __init__(self, links: Links) -> None:
        self._links: Final = links
        self._client: Final = str(uuid.uuid4())
        """The client's own id, made with it."""
        self._number = 0
        """How many lists have been said."""
        self._members: list[_Member] = []
        self._asked = False
        """Whether a list is to be said."""
        self._changed: Final = asyncio.Event()
        self._speaking: asyncio.Task[None] | None = None
        """What says the lists, for as long as a worker's claims need them."""
        self._watching: asyncio.Task[None] | None = None
        self._open = False
        self._closed = False
        """Whether the client's stream has ended."""
        self._saying: asyncio.Task[None] | None = None
        self._again: asyncio.TimerHandle | None = None
        self._left_behind: Final[list[JobHeld]] = []
        """The attempts of an earlier run on the last list, which are ended before a worker is told that it was answered."""
        self._ending = 0
        """How many of them are not ended yet."""
        self._answered = False
        """Whether the last list was answered, and no worker told so yet."""

    # ── What a worker's claims ask ──────────────────────────────

    def ask(self) -> None:
        """Have a list said, or one more when one is unanswered."""
        self._asked = True
        self._changed.set()

    def join(self, own: Own, at: At) -> None:
        """`own` takes jobs here, by the claims `at`, which are told what becomes of each list from now on."""
        self._members = [member for member in self._members if member.own is not own]
        self._members.append(_Member(own, at))
        self.ask()
        if self._speaking is None:
            state = self._links.transport.state.value
            self._open, self._closed = state == "open", state == "closed"
            self._watching = self._links.run(self._watch(state))
            self._speaking = self._links.run(self._speak())
            self._speaking.add_done_callback(self._cut_short)

    def stop(self, at: At) -> asyncio.Future[Held | None]:
        """The worker of the claims `at` takes no more jobs: a list says so at once.

        What it gives is what the account's workers hold by that list's answer, or nothing where the list was not answered.
        """
        told: asyncio.Future[Held | None] = asyncio.get_running_loop().create_future()
        for member in self._members:
            if member.at is at:
                member.standing, member.stop = "stopped", told
        self.ask()
        return told

    def leave(self, at: At) -> None:
        """The claims `at` have ended: they are told nothing more.

        A worker that went to another client is on this one's list no more, of which nothing is said.
        """
        for member in self._members:
            if member.at is at:
                if at.displaced:
                    member.standing = "elsewhere"
                member.at = member.stop = None
        self._changed.set()

    # ── The saying ──────────────────────────────────────────────

    async def _speak(self) -> None:
        """Say the client's lists, while it has a worker's claims to say them for. A list is said in no trace: it is no job's."""
        with telemetry.untraced():
            while self._go_on():
                self._changed.clear()
                await self._changed.wait()
        self._fall_silent()

    def _go_on(self) -> bool:
        """Do what is to be done now. Whether there is more to wait for."""
        if self._closed:
            return False
        if self._answered and not self._ending:
            self._answered = False
            self._left_behind.clear()
            # One that comes after it is as things are by then, and is told when it is answered.
            if not self._asked:
                self._tell("listed")
        # A list waits for the stream to be open, unless a worker is stopping: that is said at once, or not at all.
        if self._asked and self._saying is None and (self._open or any(member.stop is not None for member in self._members)):
            self._say_next()
        return self._saying is not None or self._ending > 0 or any(member.at is not None for member in self._members)

    def _say_next(self) -> None:
        within_ms = max((member.at.waits.job_claim_ms for member in self._members if member.at is not None), default=None)
        if within_ms is None:
            return
        self._asked = self._answered = False
        self._forget_again()
        self._number += 1
        workers = [member.own.listed(takes=member.standing == "takes") for member in self._members if member.standing != "elsewhere"]
        stops: list[asyncio.Future[Held | None]] = []
        for member in self._members:
            if member.stop is not None:
                stops.append(member.stop)
                member.stop = None
        self._saying = self._links.run(
            self._say(JobRegisterWorkersCommand(client=self._client, number=self._number, workers=workers), within_ms, stops)
        )

    async def _say(self, command: JobRegisterWorkersCommand, within_ms: int, stops: Sequence[asyncio.Future[Held | None]]) -> None:
        held: Held | None = None
        try:
            answer = await self._links.wire.request(JOB_REGISTER_WORKERS, command, timeout_ms=within_ms)
        except (BusRequestError, TransportError) as failed:
            # A list said for a stop alone is said once, and nobody is told of its failure. A client
            # that closes, its claims see for themselves.
            if any(worker.id is not None for worker in command.workers) and failed.code != "bus.closed":
                if follows(failed):
                    self._again = asyncio.get_running_loop().call_later(self._links.job_ask_again_ms / 1000, self.ask)
                self._tell(refusal_of(failed))
        else:
            held = answer.response.held
            for left in held:
                if left not in self._left_behind and all(member.own.id != left.worker for member in self._members):
                    self._left_behind.append(left)
                    self._ending += 1
                    self._links.run(self._end_left_behind(left, within_ms))
            # An answer that comes after the stream has dropped again lists nobody: the next one does.
            self._answered = self._open
        for stop in stops:
            # One that waited as long as a claim does has given up.
            if not stop.done():
                stop.set_result(held)
        self._saying = None
        self._changed.set()

    async def _end_left_behind(self, left: JobHeld, within_ms: int) -> None:
        """End an attempt an earlier run of the program left behind.

        How that was answered is nobody's to act on: the attempt is over, or the next list shows it again.
        """
        failed = FailedJobSettleCommand(
            job_id=left.job_id, attempt=left.attempt, outcome="failed", error=job_error(_ENDED_UNSAID), failure_class="transient"
        )
        waits = EndWaits(answer_ms=within_ms, again_ms=self._links.job_ask_again_ms)
        await End(failed, telemetry.begun()).say(self._links.wire, waits, Variable[bool](False))
        self._ending -= 1
        self._changed.set()

    async def _watch(self, was: ConnectionState) -> None:
        """Follow the client's stream from the state it `was` in when the first of its workers was given."""
        changes = False
        async for state in self._links.transport.state:
            if changes or state != was:
                self._came_to(state)
            changes = True
        self._came_to("closed")

    def _came_to(self, state: ConnectionState) -> None:
        """The stream's state is `state`. An `open` told here is an opening, though the state it opened from was missed."""
        self._open, self._closed = state == "open", state == "closed"
        self._answered = False
        self._tell("dropped")
        self.ask()

    def _tell(self, told: Told) -> None:
        for member in self._members:
            if member.at is not None:
                member.at.tell(told)

    def _forget_again(self) -> None:
        if self._again is not None:
            self._again.cancel()
            self._again = None

    def _cut_short(self, spoke: asyncio.Task[None]) -> None:
        """What said the lists was ended from outside: the client closes."""
        if self._speaking is spoke:
            self._fall_silent()

    def _fall_silent(self) -> None:
        """No list is said until a worker is given again. Claims that are left are told that their client's stream has ended."""
        if self._watching is not None:
            self._watching.cancel()
        self._speaking = self._watching = None
        self._forget_again()
        for member in self._members:
            at, member.at, member.stop = member.at, None, None
            if at is not None:
                at.tell("closed")
