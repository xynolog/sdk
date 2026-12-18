"""The time a client keeps, against `protocol/specs/src/client/clock-cases.json`.

Each case builds its subject over a network faked in this process, on a loop
whose clock moves only when the case moves it (`aio.StillLoop`), at this SDK's
timings, which are the table's, and with the lowest draw the jitter's random
source can give. A `pass` stops the clock at each instant a timer falls due,
in turn, and lets what falls due run there, so a wait ends at the instant it
was set to end, or the case fails. What the table may say is held by its
schema, `protocol/specs/src/client/ClientClockCases.json`, which
Protocol's compiler, `protocol/compiler`, holds it to.
"""

import asyncio
import random
import re
from collections import Counter
from collections.abc import AsyncIterable, AsyncIterator, Awaitable, Callable, Coroutine, Mapping, Sequence
from contextlib import AsyncExitStack
from dataclasses import dataclass
from typing import Final, Literal, NoReturn, Self, final, override

import httpx
import pytest
from aio import StillLoop, run_still, turns
from checkout import PROTOCOL
from json_values import JsonObject
from kb import RESOURCE, NothingRuns, asked_for, event, knowing, knowing_content, nothing_fetched
from pydantic import JsonValue, TypeAdapter
from timing_rows import timing_row
from tokens import token

from xynolog import protocol_data, retry, timing
from xynolog.bus import request
from xynolog.cache import Cache, CachePersister
from xynolog.channels import BRIDGED_CHANNELS
from xynolog.claims import JOB_CLAIM_CHANNELS
from xynolog.client import XynologClient
from xynolog.discovery import DiscoveryTransport, subscribe_discovery
from xynolog.errors import BusRequestError, SignInError, TransportError
from xynolog.http.agent import AgentToken, SecretCredential, ServiceToken
from xynolog.http.gateway_http import GET_CURRENT_USER
from xynolog.http.oauth import sign_in_with_device_grant
from xynolog.http.transport import HttpTransport
from xynolog.identifiers import JobId
from xynolog.operations import BROWSE_EVENTS_REQUESTED
from xynolog.protocol_data import (
    ClientClockCasesCasesItem,
    ClientClockCasesCounted,
    ClientClockCasesGiven,
    ClientClockCasesObject,
    ClientClockCasesPass,
    ClientClockCasesPassPass,
    ClientClockCasesStepsItem,
)
from xynolog.session import MemorySignIn, XynologSession
from xynolog.testing import FaultyTransport, InMemoryContent, StubGateway, create_test_client, refuse_unscripted_operation
from xynolog.timing import ClientTiming, TransportTiming
from xynolog.transport import Frame
from xynolog.types import (
    AccessToken,
    ClaimOptions,
    ClaimRefusal,
    DiscoveredKB,
    DiscoveryManaged,
    DiscoveryRead,
    DiscoveryUnchanged,
    HighlightingJobParams,
    HttpEndpoint,
    JobFilter,
    JobProgress,
    KbTarget,
    StoredSession,
    UserResponse,
)
from xynolog.watched import Variable

TABLE: Final = protocol_data.client_clock_cases(PROTOCOL)

SETTLE_TURNS: Final = 200
"""How many turns of the loop a settle lets pass: enough for what any case sets going to run as far as it can without the clock moving."""

AT_ONCE_TURNS: Final = 10 * SETTLE_TURNS
"""How many turns of the loop a piece of work that is to end without the clock moving is given to end in: room for settles of its own."""

SAME_INSTANT_S: Final = 1e-6
"""How near, in seconds, a timer falls due to an instant a case names for it to fall due at that instant.

A deadline is the instant it was set at plus its wait, and a case's instant is
where the case began plus all it has passed: sums made in different orders,
which can differ in their last places, and never by a millisecond.
"""


async def settle() -> None:
    """Let what is ready run, and what that makes ready, without moving the clock."""
    await turns(SETTLE_TURNS)


async def at_once[T](work: Awaitable[T]) -> T:
    """`work`, which is to end with what is ready, the clock not moving.

    A still clock never ends a wait, so a `work` that waits for time fails
    here, where an `await` of it would wait for ever.
    """
    task = asyncio.ensure_future(work)
    for _ in range(AT_ONCE_TURNS):
        if task.done():
            return task.result()
        await asyncio.sleep(0)
    task.cancel()
    await asyncio.gather(task, return_exceptions=True)
    raise AssertionError("it did not end without the clock moving")


@final
class Clock:
    """A case's clock: where it stands, in whole milliseconds since the case began."""

    def __init__(self) -> None:
        loop = asyncio.get_running_loop()
        assert isinstance(loop, StillLoop), "a case is run by `run_still`"
        self._loop: Final = loop
        self._began: Final = loop.time()
        self.at_ms = 0

    async def pass_ms(self, ms: int) -> None:
        """Settle, then move the clock `ms` ahead: to each instant a timer falls due on the way, in turn, and what falls due runs there."""
        assert ms >= 0, "a case passes no time backwards"
        await settle()
        self.at_ms += ms
        until = self._began + self.at_ms / 1000
        while (due := self._loop.next_due()) is not None and due <= until + SAME_INSTANT_S:
            self._loop.move_to(due)
            await settle()
        if until > self._loop.time():
            self._loop.move_to(until)
            await settle()


@final
class LowestDraw(random.Random):
    """A random source whose every draw is the lowest it can give."""

    @override
    def random(self) -> float:
        return 0.0


# ── Durations ───────────────────────────────────────────────────────────


def snake(name: str) -> str:
    return re.sub(r"(?<!^)(?=[A-Z])", "_", name).lower()


def timing_ms(name: str) -> int:
    """A duration `protocol/specs/src/client/timing.json` names, as this SDK keeps it.

    A retry budget's member follows its budget and a `.`.
    """
    budget, _, member = name.partition(".")
    kept = timing_row(budget)
    if member:
        kept = getattr(kept, snake(member))
    assert isinstance(kept, int), f"{name} is no duration of this SDK's timing"
    return kept


def duration_ms(value: ClientClockCasesPassPass) -> int:
    """A duration as the table states it, in milliseconds: a whole number of them.

    A timing the table names is taken once, and nothing added to it, where it states no `times` and no `plusMs`.
    """
    match value:
        case int():
            return value
        case ClientClockCasesObject():
            times = 1 if value.times is None else value.times
            plus = 0 if value.plus_ms is None else value.plus_ms
            scaled = timing_ms(value.timing) * times + plus
            assert scaled == int(scaled), f"{value} is not a whole number of milliseconds"
            return int(scaled)


# ── What a case drives ──────────────────────────────────────────────────


@final
@dataclass(frozen=True, slots=True)
class Subject:
    """What a case drives: what it counts, and its action, when it has one."""

    counted: Callable[[], int]
    act: Callable[[], Awaitable[object]] | None


type Build = Callable[[ClientClockCasesGiven | None, AsyncExitStack], Awaitable[Subject]]
"""How a subject is built, from the case's `given`, if it states one, with what is to be closed once the case is over put on the stack."""


async def cancelled(task: asyncio.Task[object]) -> None:
    task.cancel()
    await asyncio.gather(task, return_exceptions=True)


def running(held: AsyncExitStack, work: Coroutine[object, object, object]) -> asyncio.Task[object]:
    """`work` set going, and cancelled once the case is over."""
    task = asyncio.ensure_future(work)
    held.push_async_callback(cancelled, task)
    return task


def tally[T](held: AsyncExitStack, given: AsyncIterable[T], counts: Callable[[T], bool]) -> Callable[[], int]:
    """How many of what `given` gives, a changing value's values or a stream's events, `counts` counts, from now on.

    A reader of a changing value is given the latest when it reads, so two
    changes between its reads are read as one: each count of a case comes
    after a settle, in which the reader reads every change before it.
    """
    seen = 0

    async def read() -> None:
        nonlocal seen
        async for value in given:
            if counts(value):
                seen += 1

    running(held, read())
    return lambda: seen


def stated(given: ClientClockCasesGiven | None) -> ClientClockCasesGiven:
    """The case's `given`, which its subject is built from."""
    assert given is not None, "the case states nothing given"
    return given


def retry_after_seconds(given: ClientClockCasesGiven | None) -> int | None:
    """The wait a refusal states, when the case's `given` states one."""
    return None if given is None else given.retry_after_seconds


# ── The gateway ─────────────────────────────────────────────────────────

GATEWAY: Final = "http://gateway.test"
SUBSCRIBE, EMIT, HEALTH = "/bus/subscribe", "/bus/emit", "/api/health"

type StreamAnswer = Literal["holds", "refuses", "never"]
"""How a gateway answers a subscribe: with a stream it holds open, with a 503, or not at all."""


async def never_answered() -> NoReturn:
    """Wait for an answer that never comes: until whoever waits is cancelled."""
    await asyncio.Event().wait()
    raise AssertionError("an event nobody can set was set")


@final
class HeldOpen(httpx.AsyncByteStream):
    """The body of a stream a gateway holds open and says nothing on. Its reader waits on it until it closes it."""

    def __init__(self, closed: Callable[[], None]) -> None:
        self._closed: Final = closed
        self._closing: Final = asyncio.Event()

    @override
    def __aiter__(self) -> Self:
        return self

    async def __anext__(self) -> bytes:
        await self._closing.wait()
        raise StopAsyncIteration

    @override
    async def aclose(self) -> None:
        if not self._closing.is_set():
            self._closing.set()
            self._closed()


@final
class Gateway:
    """A gateway in this process. It answers each request at once, as the subject has it answer, and counts what it is asked.

    It answers a subscribe as `stream` says, a request of a path `refused`
    names with a 503, and one of a path `unanswered` names never. Its
    refusals carry a `Retry-After` of `retry_after_seconds`, when it states one.
    """

    def __init__(
        self, stream: StreamAnswer, *, retry_after_seconds: int | None, unanswered: frozenset[str], refused: frozenset[str] = frozenset()
    ) -> None:
        self._stream: Final = stream
        self._retry_after_seconds: Final = retry_after_seconds
        self._unanswered: Final = unanswered
        self._refused: Final = refused
        self.asked: Final = Counter[str]()
        """How many requests of each path it has been asked."""
        self.closed = 0
        """How many of the streams it held open their readers have closed."""

    async def answer(self, request: httpx.Request) -> httpx.Response:
        path = request.url.path
        self.asked[path] += 1
        if path in self._unanswered:
            await never_answered()
        if path in self._refused:
            return self._refusal()
        if path != SUBSCRIBE:
            raise AssertionError(f"the gateway was asked {request.method} {path}, which this subject does not have it answer")
        if self._stream == "holds":
            return httpx.Response(200, headers={"content-type": "text/event-stream"}, stream=HeldOpen(self._closed_one))
        if self._stream == "refuses":
            return self._refusal()
        return await never_answered()

    def _refusal(self) -> httpx.Response:
        stated = {} if self._retry_after_seconds is None else {"retry-after": str(self._retry_after_seconds)}
        return httpx.Response(503, headers=stated, json={"error": "The gateway is not ready"})

    def _closed_one(self) -> None:
        self.closed += 1

    async def transport(self, held: AsyncExitStack) -> HttpTransport:
        """A transport to this gateway, open and holding a token, so its stream is set going."""
        http = await held.enter_async_context(httpx.AsyncClient(transport=httpx.MockTransport(self.answer), trust_env=False))
        return await held.enter_async_context(
            HttpTransport(GATEWAY, token=Variable[str | None]("a-token"), channels=BRIDGED_CHANNELS, http=http, timing=TransportTiming())
        )


async def refused_stream(given: ClientClockCasesGiven | None, held: AsyncExitStack) -> Subject:
    gateway = Gateway("refuses", retry_after_seconds=retry_after_seconds(given), unanswered=frozenset())
    await gateway.transport(held)
    return Subject(counted=lambda: gateway.asked[SUBSCRIBE], act=None)


async def unanswered_stream(given: ClientClockCasesGiven | None, held: AsyncExitStack) -> Subject:
    gateway = Gateway("never", retry_after_seconds=None, unanswered=frozenset())
    await gateway.transport(held)
    return Subject(counted=lambda: gateway.asked[SUBSCRIBE], act=None)


async def degraded_stream(given: ClientClockCasesGiven | None, held: AsyncExitStack) -> Subject:
    gateway = Gateway("refuses", retry_after_seconds=retry_after_seconds(given), unanswered=frozenset())
    transport = await gateway.transport(held)
    return Subject(counted=tally(held, transport.state, lambda state: state == "degraded"), act=None)


async def scope_taken(given: ClientClockCasesGiven | None, held: AsyncExitStack) -> Subject:
    gateway = Gateway("holds", retry_after_seconds=None, unanswered=frozenset())
    transport = await gateway.transport(held)

    async def take() -> None:
        held.enter_context(transport.subscribe_to_resource(RESOURCE))

    return Subject(counted=lambda: gateway.asked[SUBSCRIBE], act=take)


async def scope_let_go(given: ClientClockCasesGiven | None, held: AsyncExitStack) -> Subject:
    gateway = Gateway("holds", retry_after_seconds=None, unanswered=frozenset())
    transport = await gateway.transport(held)
    await settle()
    assert transport.state.value == "open", "the stream opened"
    hold = transport.subscribe_to_resource(RESOURCE)

    async def let_go() -> None:
        hold.release()

    return Subject(counted=lambda: gateway.asked[SUBSCRIBE], act=let_go)


async def handoff_linger(given: ClientClockCasesGiven | None, held: AsyncExitStack) -> Subject:
    gateway = Gateway("holds", retry_after_seconds=None, unanswered=frozenset())
    transport = await gateway.transport(held)

    async def take() -> None:
        held.enter_context(transport.subscribe_to_resource(RESOURCE))

    return Subject(counted=lambda: gateway.closed, act=take)


async def unanswered_request(given: ClientClockCasesGiven | None, held: AsyncExitStack) -> Subject:
    gateway = Gateway("holds", retry_after_seconds=None, unanswered=frozenset({HEALTH}))
    transport = await gateway.transport(held)
    asked = running(held, transport.health_check())

    def failed() -> int:
        if not asked.done():
            return 0
        error = asked.exception()
        assert isinstance(error, TransportError), f"the health check ended otherwise: {asked!r}"
        assert error.status is None, f"the health check was answered: {error!r}"
        return 1

    return Subject(counted=failed, act=None)


async def unanswered_emit(given: ClientClockCasesGiven | None, held: AsyncExitStack) -> Subject:
    gateway = Gateway("holds", retry_after_seconds=None, unanswered=frozenset({EMIT}))
    transport = await gateway.transport(held)
    # Its attempts are cut before the transport closes, which waits for every emit under way to end.
    running(held, transport.emit("beckon:hover", {"annotationId": "ann-1"}))
    return Subject(counted=lambda: gateway.asked[EMIT], act=None)


async def refused_request(given: ClientClockCasesGiven | None, held: AsyncExitStack) -> tuple[Gateway, asyncio.Task[object]]:
    """A bus request of a resource's events, made as the case begins, over a gateway that holds its stream open and refuses every emit."""
    gateway = Gateway("holds", retry_after_seconds=retry_after_seconds(given), unanswered=frozenset(), refused=frozenset({EMIT}))
    transport = await gateway.transport(held)
    return gateway, running(
        held, request(transport, BROWSE_EVENTS_REQUESTED, {"resourceId": RESOURCE}, timeout_ms=ClientTiming().bus_request_timeout_ms)
    )


async def refused_bus_request(given: ClientClockCasesGiven | None, held: AsyncExitStack) -> Subject:
    gateway, asked = await refused_request(given, held)

    def attempts() -> int:
        # How it fails is what timedOutBusRequest counts.
        if asked.done() and not asked.cancelled():
            assert asked.exception() is not None, "the request was answered"
        return gateway.asked[EMIT]

    return Subject(counted=attempts, act=None)


async def timed_out_bus_request(given: ClientClockCasesGiven | None, held: AsyncExitStack) -> Subject:
    _, asked = await refused_request(given, held)

    def timed_out() -> int:
        if not asked.done():
            return 0
        error = asked.exception()
        assert isinstance(error, BusRequestError), f"the request ended otherwise: {asked!r}"
        assert error.code == "bus.timeout", f"the request ended otherwise: {error!r}"
        return 1

    return Subject(counted=timed_out, act=None)


# ── The issuer ──────────────────────────────────────────────────────────

ISSUER: Final = "http://issuer.test/realms/xynolog"


@final
class Issuer:
    """A knowledge base that trusts an issuer, and the issuer, in this process: what a device grant asks.

    It mints a code that lives 900 seconds, with the interval the case states,
    and answers each ask of its token endpoint with the next of `answers`, the
    last repeating.
    """

    def __init__(self, *, interval_seconds: int | None, answers: Sequence[str]) -> None:
        assert answers, "the token endpoint has answers"
        self._interval_seconds: Final = interval_seconds
        self._answers: Final = tuple(answers)
        self.token_asks = 0

    async def answer(self, request: httpx.Request) -> httpx.Response:
        where = f"{request.url.scheme}://{request.url.host}{request.url.path}"
        if where == f"{GATEWAY}/.well-known/oauth-protected-resource":
            return httpx.Response(
                200, json={"resource": GATEWAY, "authorization_servers": [ISSUER], "bearer_methods_supported": ["header"]}
            )
        if where == f"{ISSUER}/.well-known/openid-configuration":
            return httpx.Response(
                200,
                json={
                    "issuer": ISSUER,
                    "authorization_endpoint": f"{ISSUER}/auth",
                    "token_endpoint": f"{ISSUER}/token",
                    "device_authorization_endpoint": f"{ISSUER}/device",
                },
            )
        if where == f"{ISSUER}/device":
            minted: JsonObject = {
                "device_code": "the-device-code",
                "user_code": "WDJB-MJHT",
                "verification_uri": "http://issuer.test/device",
                "expires_in": 900,
            }
            if self._interval_seconds is not None:
                minted["interval"] = self._interval_seconds
            return httpx.Response(200, json=minted)
        if where == f"{ISSUER}/token":
            said = self._answers[min(self.token_asks, len(self._answers) - 1)]
            self.token_asks += 1
            return httpx.Response(400, json={"error": said})
        raise AssertionError(f"the issuer was asked {request.method} {where}, which a device grant does not ask")


async def device_grant(given: ClientClockCasesGiven | None, held: AsyncExitStack) -> Subject:
    answers = stated(given).answers
    assert answers is not None, "a device grant's case states its issuer's answers"
    issuer = Issuer(interval_seconds=stated(given).interval_seconds, answers=answers)
    http = await held.enter_async_context(httpx.AsyncClient(transport=httpx.MockTransport(issuer.answer), trust_env=False))
    running(held, sign_in_with_device_grant(GATEWAY, lambda code: None, http=http, timing=TransportTiming()))
    return Subject(counted=lambda: issuer.token_asks, act=None)


# ── An agent's sign-in ──────────────────────────────────────────────────

SMELTER: Final[JsonObject] = {
    "did": "did:web:example.org:agents:smelter",
    "email": None,
    "name": "Smelter",
    "image": None,
    "domain": "example.org",
}
"""The agent, as its gateway names it."""


@final
class AgentServers:
    """An agent's issuer and its gateway, in this process: what an agent's sign-in asks.

    The issuer grants a token that lives an hour each time it is asked, or
    answers the grant with `grant_status` when it states one. The gateway
    names the agent, or answers the naming request with `naming_status` when
    it states one, or fails every connection to it as it is made when
    `unreachable`. It counts the grants and the naming requests it is asked,
    and each connection to the gateway tried, and apart from them the tokens
    it granted. The issuer's discovery is none of them.
    """

    def __init__(self, *, grant_status: int | None, naming_status: int | None, unreachable: bool) -> None:
        self._grant_status: Final = grant_status
        self._naming_status: Final = naming_status
        self._unreachable: Final = unreachable
        self.asked = 0
        self.granted = 0

    async def answer(self, request: httpx.Request) -> httpx.Response:
        where = f"{request.url.scheme}://{request.url.host}{request.url.path}"
        if where.startswith(GATEWAY):
            self.asked += 1
            if self._unreachable:
                raise httpx.ConnectError("the gateway cannot be reached", request=request)
            if where != f"{GATEWAY}{GET_CURRENT_USER.path}":
                raise AssertionError(f"the gateway was asked {request.method} {where}, which an agent's sign-in does not ask")
            if self._naming_status is not None:
                return httpx.Response(self._naming_status, json={"error": "The gateway does not name the agent"})
            return httpx.Response(200, json=SMELTER)
        if where == f"{ISSUER}/.well-known/openid-configuration":
            return httpx.Response(200, json={"issuer": ISSUER, "token_endpoint": f"{ISSUER}/token"})
        if where == f"{ISSUER}/token":
            self.asked += 1
            if self._grant_status is not None:
                return httpx.Response(self._grant_status, json={"error": "temporarily_unavailable"})
            self.granted += 1
            return httpx.Response(200, json={"access_token": token(3600, self.asked), "token_type": "Bearer", "expires_in": 3600})
        raise AssertionError(f"the issuer was asked {request.method} {where}, which an agent's sign-in does not ask")


async def account(held: AsyncExitStack, servers: AgentServers) -> tuple[httpx.AsyncClient, ServiceToken]:
    """A client of `servers`, and the token of the agent's account over it."""
    http = await held.enter_async_context(httpx.AsyncClient(transport=httpx.MockTransport(servers.answer), trust_env=False))
    service = ServiceToken(
        SecretCredential(issuer=ISSUER, client_id="smelter", client_secret="a-client-secret"), http=http, timing=TransportTiming()
    )
    return http, service


async def agent_sign_in(held: AsyncExitStack, servers: AgentServers) -> Subject:
    """An agent's sign-in at `servers`, set going as the case begins. It fails, as each of these subjects has it fail."""
    http, service = await account(held, servers)

    async def sign_in() -> None:
        async with AgentToken(GATEWAY, service=service, http=http, timing=TransportTiming()):
            raise AssertionError("the agent signed in")

    signing_in = running(held, sign_in())

    def requests() -> int:
        if signing_in.done() and not signing_in.cancelled():
            error = signing_in.exception()
            assert isinstance(error, SignInError | TransportError), f"the sign-in ended otherwise: {signing_in!r}"
        return servers.asked

    return Subject(counted=requests, act=None)


def given_status(given: ClientClockCasesGiven | None) -> int:
    status = stated(given).status
    assert status is not None, "the case states a status"
    return status


async def refused_agent_sign_in(given: ClientClockCasesGiven | None, held: AsyncExitStack) -> Subject:
    return await agent_sign_in(held, AgentServers(grant_status=None, naming_status=given_status(given), unreachable=False))


async def unreachable_agent_sign_in(given: ClientClockCasesGiven | None, held: AsyncExitStack) -> Subject:
    return await agent_sign_in(held, AgentServers(grant_status=None, naming_status=None, unreachable=True))


async def refused_agent_grant(given: ClientClockCasesGiven | None, held: AsyncExitStack) -> Subject:
    return await agent_sign_in(held, AgentServers(grant_status=given_status(given), naming_status=None, unreachable=False))


# ── One account's token ─────────────────────────────────────────────────


async def signed_in(held: AsyncExitStack) -> tuple[AgentServers, ServiceToken, AgentToken]:
    """An agent signed in as the case begins, and the `ServiceToken` it was made with, which a second client of its account asks too."""
    servers = AgentServers(grant_status=None, naming_status=None, unreachable=False)
    http, service = await account(held, servers)
    agent = await held.enter_async_context(AgentToken(GATEWAY, service=service, http=http, timing=TransportTiming()))
    return servers, service, agent


async def shared_account_token(given: ClientClockCasesGiven | None, held: AsyncExitStack) -> Subject:
    servers, service, _ = await signed_in(held)
    return Subject(counted=lambda: servers.granted, act=service.token)


async def refused_account_token(given: ClientClockCasesGiven | None, held: AsyncExitStack) -> Subject:
    servers, service, agent = await signed_in(held)
    holding = await service.token()

    async def refused() -> None:
        nonlocal holding
        old = holding
        _, holding = await asyncio.gather(agent.refresh(agent.token.value), service.renew(old))
        await service.renew(old)

    return Subject(counted=lambda: servers.granted, act=refused)


# ── A session ───────────────────────────────────────────────────────────

KB: Final = KbTarget(id="kb-alpha", label="Alpha", endpoint=HttpEndpoint(kind="http", host="localhost", port=4000, protocol="http"))
ALICE: Final = UserResponse.model_validate(
    {"did": "did:web:example.org:users:alice", "email": "alice@example.org", "name": "Alice", "image": None, "domain": "example.org"}
)


async def renewal(given: ClientClockCasesGiven | None, held: AsyncExitStack) -> Subject:
    lifetime = stated(given).lifetime_seconds
    assert lifetime is not None, "a renewal's case states how long its tokens live"
    renewals = 0

    async def renew(_holding: str | None) -> str | None:
        nonlocal renewals
        renewals += 1
        return token(lifetime, renewals)

    async def accepted(_token: str) -> UserResponse:
        return ALICE

    kept = MemorySignIn(
        StoredSession(
            access=AccessToken(token(lifetime, 0)), refresh="a-refresh-token", client_id="xynolog-cli", token_endpoint=f"{ISSUER}/token"
        )
    )
    session = XynologSession(
        kb=KB,
        client=create_test_client(timing=ClientTiming()).client,
        token=Variable[str | None](None),
        kept=kept,
        refresh=renew,
        validate=accepted,
        transport_timing=TransportTiming(),
    )
    await held.enter_async_context(session)
    return Subject(counted=lambda: renewals, act=None)


# ── A worker's claims ───────────────────────────────────────────────────

MARK_JOBS: Final = TypeAdapter[list[JobFilter]](list[JobFilter]).validate_python(
    [{"jobType": "mark", "params": {"motivation": "highlighting"}}]
)
CLAIMED: Final[JsonObject] = {
    "status": "running",
    "metadata": {
        "id": "job-1",
        "type": "mark",
        "userId": "did:web:example.org:users:alice",
        "created": "2026-10-01T00:00:00.000Z",
        "retryCount": 0,
        "maxRetries": 1,
    },
    "params": {"resourceId": "res-1", "motivation": "highlighting"},
    "startedAt": "2026-10-01T00:00:01.000Z",
    "progress": {},
}


def dispatcher(operation: str, asked: Mapping[str, JsonValue]) -> JsonValue:
    """A dispatcher with one job: it answers `job:claim` with it."""
    if operation == "job:claim":
        return CLAIMED
    refuse_unscripted_operation(operation, asked)


async def held_job_stall(given: ClientClockCasesGiven | None, held: AsyncExitStack) -> Subject:
    transport = FaultyTransport(channels=JOB_CLAIM_CHANNELS, make_response=dispatcher)
    held.push_async_callback(transport.close)
    client = XynologClient(transport, InMemoryContent(), StubGateway(), timing=ClientTiming())
    held.push_async_callback(client.close)
    claims = await held.enter_async_context(client.job.claim(ClaimOptions(accepts=MARK_JOBS)))
    job = await anext(claims)
    assert not isinstance(job, ClaimRefusal), job

    async def report() -> None:
        await job.progress(JobProgress(percentage=50))

    return Subject(counted=tally(held, claims.stalled(), lambda _: True), act=report)


# ── Discovery ───────────────────────────────────────────────────────────

MANAGED: Final = DiscoveryManaged(
    kind="managed",
    kbs=[
        DiscoveredKB.model_validate(
            {"host": "localhost", "port": 4000, "placement": "local", "managedBy": "xynolog-launcher", "did": "did:web:example.org:kb-a"}
        )
    ],
)


@final
class LauncherDocument(DiscoveryTransport):
    """A launcher's document: one managed knowledge base at the first read, and unchanged at every read after it."""

    def __init__(self) -> None:
        self.reads = 0

    @override
    async def read(self) -> DiscoveryRead:
        self.reads += 1
        return MANAGED if self.reads == 1 else DiscoveryUnchanged(kind="unchanged")


async def discovery(given: ClientClockCasesGiven | None, held: AsyncExitStack) -> Subject:
    document = LauncherDocument()

    async def follow() -> None:
        async for _ in subscribe_discovery(document, timing.DISCOVERY_INTERVAL_MS):
            pass

    running(held, follow())
    return Subject(counted=lambda: document.reads, act=None)


# ── A client's queries and caches ───────────────────────────────────────


async def drained(values: AsyncIterator[object]) -> None:
    async for _ in values:
        pass


async def invalidation_window(given: ClientClockCasesGiven | None, held: AsyncExitStack) -> Subject:
    transport = FaultyTransport(channels=BRIDGED_CHANNELS, make_response=knowing)
    client = XynologClient(transport, knowing_content(), StubGateway(), timing=ClientTiming())
    await held.enter_async_context(client)
    running(held, drained(await held.enter_async_context(client.browse.events(RESOURCE))))

    async def mark_added() -> None:
        transport.deliver(event("mark:added"))

    return Subject(counted=lambda: len(asked_for(transport, "browse:events-requested")), act=mark_added)


@final
class Saves(CachePersister[str, int]):
    """A cache's storage: it keeps nothing to begin with, and records each save."""

    def __init__(self) -> None:
        self.saved: Final[list[dict[str, str]]] = []

    @override
    def load(self) -> Mapping[str, int] | None:
        return None

    @override
    def written(self, key: str, value: int) -> str:
        return str(value)

    @override
    def save(self, entries: Mapping[str, str]) -> None:
        self.saved.append(dict(entries))


async def save_debounce(given: ClientClockCasesGiven | None, held: AsyncExitStack) -> Subject:
    saves = Saves()
    cache = Cache[str, int](nothing_fetched, tasks=NothingRuns(), persister=saves)
    held.callback(cache.dispose)
    changes = 0

    async def change() -> None:
        nonlocal changes
        changes += 1
        cache.set("a key", changes)

    return Subject(counted=lambda: len(saves.saved), act=change)


JOB_RUNNING: Final[JsonObject] = {
    "jobId": "job-1",
    "type": "mark",
    "status": "running",
    "userId": "did:web:example.org:users:alice",
    "created": "2026-10-01T00:00:00.000Z",
}


def job_queue(operation: str, asked: Mapping[str, JsonValue]) -> JsonValue:
    """A job queue with one job, `job-1`, which it creates when asked and says is running whenever it is asked."""
    match operation:
        case "job:create":
            return {"jobId": "job-1"}
        case "job:status-requested":
            return JOB_RUNNING
        case _:
            return refuse_unscripted_operation(operation, asked)


async def job_follower(given: ClientClockCasesGiven | None, held: AsyncExitStack) -> Subject:
    transport = FaultyTransport(make_response=job_queue, channels=BRIDGED_CHANNELS)
    client = XynologClient(transport, InMemoryContent(), StubGateway(), timing=ClientTiming())
    await held.enter_async_context(client)

    async def follow() -> None:
        async for _ in client.mark.delegate(RESOURCE, HighlightingJobParams(motivation="highlighting")):
            pass

    running(held, follow())

    async def progressed() -> None:
        report: JsonObject = {"resourceId": "res-1", "jobId": "job-1", "jobType": "mark", "percentage": 10, "progress": {"percentage": 10}}
        transport.deliver(Frame(channel="job:report-progress", payload=report))

    return Subject(counted=lambda: len(asked_for(transport, "job:status-requested")), act=progressed)


async def polled(held: AsyncExitStack) -> tuple[FaultyTransport, asyncio.Task[object]]:
    """A client's `job.poll_until_complete` of `job-1`, naming no interval and no limit, set going as the case begins."""
    transport = FaultyTransport(make_response=job_queue, channels=BRIDGED_CHANNELS)
    client = XynologClient(transport, InMemoryContent(), StubGateway(), timing=ClientTiming())
    await held.enter_async_context(client)
    return transport, running(held, client.job.poll_until_complete(JobId("job-1")))


async def job_poll(given: ClientClockCasesGiven | None, held: AsyncExitStack) -> Subject:
    transport, _ = await polled(held)
    return Subject(counted=lambda: len(asked_for(transport, "job:status-requested")), act=None)


async def job_poll_timeout(given: ClientClockCasesGiven | None, held: AsyncExitStack) -> Subject:
    _, polling = await polled(held)

    def timed_out() -> int:
        if not polling.done():
            return 0
        error = polling.exception()
        assert isinstance(error, BusRequestError), f"the poll ended otherwise: {polling!r}"
        assert error.code == "bus.timeout", f"the poll ended otherwise: {error!r}"
        return 1

    return Subject(counted=timed_out, act=None)


SUBJECTS: Final[Mapping[str, Build]] = {
    "refusedStream": refused_stream,
    "unansweredStream": unanswered_stream,
    "degradedStream": degraded_stream,
    "scopeTaken": scope_taken,
    "scopeLetGo": scope_let_go,
    "handoffLinger": handoff_linger,
    "renewal": renewal,
    "deviceGrant": device_grant,
    "heldJobStall": held_job_stall,
    "discovery": discovery,
    "invalidationWindow": invalidation_window,
    "saveDebounce": save_debounce,
    "jobFollower": job_follower,
    "unansweredRequest": unanswered_request,
    "unansweredEmit": unanswered_emit,
    "refusedBusRequest": refused_bus_request,
    "timedOutBusRequest": timed_out_bus_request,
    "jobPoll": job_poll,
    "jobPollTimeout": job_poll_timeout,
    "refusedAgentSignIn": refused_agent_sign_in,
    "unreachableAgentSignIn": unreachable_agent_sign_in,
    "refusedAgentGrant": refused_agent_grant,
    "sharedAccountToken": shared_account_token,
    "refusedAccountToken": refused_account_token,
}
"""How this SDK builds each subject the table names."""


# ── A case, played ──────────────────────────────────────────────────────


async def perform(step: ClientClockCasesStepsItem, subject: Subject, clock: Clock) -> None:
    match step:
        case "settle":
            await settle()
        case "act":
            assert subject.act is not None, "the subject has no action"
            await at_once(subject.act())
            await settle()
        case ClientClockCasesPass(pass_=duration):
            await clock.pass_ms(duration_ms(duration))
        case ClientClockCasesCounted(counted=stated_count):
            await settle()
            counted = subject.counted()
            assert counted == stated_count, f"counted {counted}, not {stated_count}"


async def play(case: ClientClockCasesCasesItem) -> None:
    clock = Clock()
    held = AsyncExitStack()
    try:
        subject = await at_once(SUBJECTS[case.subject](case.given, held))
        for at, step in enumerate(case.steps):
            try:
                await perform(step, subject, clock)
            except AssertionError as broken:
                raise AssertionError(f"steps[{at}] {step}, at {clock.at_ms} ms: {broken}") from broken
    finally:
        await at_once(held.aclose())


# ── The tests ───────────────────────────────────────────────────────────


def test_this_runner_builds_every_subject_the_table_names_and_no_other() -> None:
    assert set(SUBJECTS) == {case.subject for case in TABLE.cases}


@pytest.mark.parametrize("case", TABLE.cases, ids=[f"{case.subject}: {case.case}" for case in TABLE.cases])
def test_a_wait_ends_when_its_case_says(case: ClientClockCasesCasesItem, monkeypatch: pytest.MonkeyPatch) -> None:
    monkeypatch.setattr(retry, "random", LowestDraw())
    run_still(play(case))


def test_the_runner_fails_a_case_whose_wait_ends_a_millisecond_early(monkeypatch: pytest.MonkeyPatch) -> None:
    monkeypatch.setattr(retry, "random", LowestDraw())
    case = next(case for case in TABLE.cases if case.subject == "refusedStream")
    # The last millisecond of the first wait: the case is told the stream was opened again in it.
    assert case.steps[2] == ClientClockCasesCounted(counted=1)
    told = case.model_copy(update={"steps": [*case.steps[:2], ClientClockCasesCounted(counted=2), *case.steps[3:]]})
    with pytest.raises(AssertionError, match="steps\\[2\\]"):
        run_still(play(told))
