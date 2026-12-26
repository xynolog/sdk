"""What a transport does when the gateway refuses its token, with a refresher and without one.

A token is refused by a `401`, or by a `429` whose body names `refusal-rate`.
The stream asks its refresher once per outage, and opens again at once with
what it is given. A request or an emit asks once, and is made a second time,
at once, with what it is given when that is another token, whatever its
method: it was refused, not processed. Refused again, it fails as
`unauthorized`. An upload sent twice reports its progress once.
"""

import asyncio
from collections.abc import Callable
from typing import final

import pytest
from aio import run, settle, soon
from gateway_server import Answer, GatewayServer
from json_values import JsonObject

from xynolog.channels import BRIDGED_CHANNELS
from xynolog.errors import SignInError, TransportError
from xynolog.events import Events
from xynolog.http import HttpTransport, TransportTiming
from xynolog.http.exchange import refusal
from xynolog.identifiers import ConversationId, ResourceId, TurnId
from xynolog.transport import ContentTransport, Upload, UploadProgress, byte_source_of
from xynolog.types import (
    CreateResourceResponse,
    PutBinaryRequest,
    PutGivenTextRequest,
    PutMessageRequest,
    PutRepresentationRequest,
    RetryBudget,
    UploadProgressFinished,
    UploadProgressProgress,
    UploadProgressStarted,
)
from xynolog.watched import Variable, reached

QUICK = TransportTiming(
    reconnect_ms=20, lazy_remove_ms=10, linger_ms=10, emit_retry=RetryBudget(attempts=2, initial_delay_ms=1, max_delay_ms=1)
)
REFUSED = Answer(status=401, body=b'{"error":"The token is not one this gateway admits"}')
# Its `Retry-After` is longer than any test here waits: a client that waited it out would fail.
LIMITED = Answer(
    status=429,
    headers={"Retry-After": "600"},
    body=b'{"error":"The requests this holder has had refused have used their allowance","code":"refusal-rate"}',
)
STATUS: JsonObject = {
    "status": "operational",
    "version": "1.0.0",
    "features": {"semanticContent": "ready", "collaboration": "ready"},
    "message": "All is well",
}


@final
class Source:
    """A token, and what renews it: each renewal gives the next of `renewals`, or nothing once they are spent."""

    def __init__(self, first: str | None, *renewals: str | SignInError | None) -> None:
        self.token = Variable[str | None](first)
        self.renewals = list(renewals)
        self.asked: list[str | None] = []
        """The token each ask said the gateway refused."""

    async def refresh(self, refused: str | None) -> str | None:
        self.asked.append(refused)
        renewal = self.renewals.pop(0) if self.renewals else None
        if isinstance(renewal, SignInError):
            raise renewal
        if renewal is not None:
            # Whoever renews a transport's token also feeds it.
            self.token.set(renewal)
        return renewal


def sent_with(gateway: GatewayServer, method: str, path: str) -> list[str | None]:
    """The credential each request of a method and path carried."""
    return [asked.headers.get("authorization") for asked in gateway.of(method, path)]


async def state_is(transport: HttpTransport, wanted: str) -> None:
    await soon(reached(transport.state, lambda state: state == wanted))


async def nothing_reported(failures: Events[TransportError]) -> bool:
    """Whether the error stream has carried nothing more, once what was ready has run."""
    await settle()
    reported = asyncio.ensure_future(anext(failures))
    await settle()
    told = reported.done()
    reported.cancel()
    await asyncio.gather(reported, return_exceptions=True)
    return not told


# ── The stream ──────────────────────────────────────────────────────────


def test_a_stream_refused_asks_its_refresher_and_opens_at_once_with_what_it_is_given() -> None:
    source = Source("stale", "fresh")

    async def scenario() -> None:
        async with GatewayServer() as gateway:
            gateway.scripted[("POST", "/bus/subscribe")] = [REFUSED]
            # A reconnect that waited out its backoff would not have opened by the time this test ends.
            slow = TransportTiming(reconnect_ms=60_000)
            async with HttpTransport(
                gateway.origin, token=source.token, refresher=source.refresh, channels=BRIDGED_CHANNELS, timing=slow
            ) as transport:
                failures = transport.failures()
                await state_is(transport, "open")
                assert sent_with(gateway, "POST", "/bus/subscribe") == ["Bearer stale", "Bearer fresh"]
                assert [f"Bearer {refused}" for refused in source.asked] == sent_with(gateway, "POST", "/bus/subscribe")[:1]
                # A refused connect is a request the gateway refused, and is reported as one.
                refusal = await soon(anext(failures))
                assert (refusal.code, refusal.status) == ("unauthorized", 401)

    run(scenario())


@pytest.mark.parametrize(
    "gives", [None, "stale", SignInError("exchange", "the issuer is away")], ids=["nothing", "the token refused", "a failure"]
)
def test_a_stream_whose_refresher_gives_no_other_token_waits_for_one_and_asks_once_per_outage(gives: str | SignInError | None) -> None:
    source = Source("stale", gives)

    async def scenario() -> None:
        async with GatewayServer() as gateway:
            gateway.scripted[("POST", "/bus/subscribe")] = [REFUSED]
            async with HttpTransport(
                gateway.origin, token=source.token, refresher=source.refresh, channels=BRIDGED_CHANNELS, timing=QUICK
            ) as transport:
                await state_is(transport, "unauthenticated")
                # Many of its retries pass: the token the gateway refused is not sent again, and nobody is asked again.
                await asyncio.sleep(0.3)
                assert sent_with(gateway, "POST", "/bus/subscribe") == ["Bearer stale"]
                assert len(source.asked) == 1
                assert transport.state.value == "unauthenticated"

                source.token.set("another")
                await state_is(transport, "open")
                assert sent_with(gateway, "POST", "/bus/subscribe") == ["Bearer stale", "Bearer another"]
                assert len(source.asked) == 1

    run(scenario())


def test_a_stream_whose_renewed_token_is_refused_too_asks_for_no_third() -> None:
    # An issuer that goes on issuing what the gateway goes on refusing is asked once, not without end.
    source = Source("first", "second", "third")

    async def scenario() -> None:
        async with GatewayServer() as gateway:
            gateway.scripted[("POST", "/bus/subscribe")] = [REFUSED, REFUSED]
            async with HttpTransport(
                gateway.origin, token=source.token, refresher=source.refresh, channels=BRIDGED_CHANNELS, timing=QUICK
            ) as transport:
                await soon(gateway.arrived("POST", "/bus/subscribe", 2))
                await asyncio.sleep(0.2)
                assert sent_with(gateway, "POST", "/bus/subscribe") == ["Bearer first", "Bearer second"]
                assert len(source.asked) == 1
                assert transport.state.value == "unauthenticated"

                source.token.set("another")
                await state_is(transport, "open")
                assert len(source.asked) == 1

    run(scenario())


def test_a_stream_refused_again_after_it_opened_asks_its_refresher_again() -> None:
    source = Source("first", "second", "third")

    async def scenario() -> None:
        async with GatewayServer() as gateway:
            gateway.scripted[("POST", "/bus/subscribe")] = [REFUSED]
            async with HttpTransport(
                gateway.origin, token=source.token, refresher=source.refresh, channels=BRIDGED_CHANNELS, timing=QUICK
            ) as transport:
                await state_is(transport, "open")
                assert len(source.asked) == 1

                # The stream drops, and the gateway refuses the token it reconnects with: another outage.
                gateway.scripted[("POST", "/bus/subscribe")] = [REFUSED]
                gateway.drop()
                await soon(gateway.arrived("POST", "/bus/subscribe", 4))
                await state_is(transport, "open")
                assert sent_with(gateway, "POST", "/bus/subscribe") == ["Bearer first", "Bearer second", "Bearer second", "Bearer third"]
                assert len(source.asked) == 2

    run(scenario())


def test_a_stream_with_no_refresher_waits_for_its_token_to_change() -> None:
    token = Variable[str | None]("stale")

    async def scenario() -> None:
        async with GatewayServer() as gateway:
            gateway.scripted[("POST", "/bus/subscribe")] = [REFUSED]
            async with HttpTransport(gateway.origin, token=token, channels=BRIDGED_CHANNELS, timing=QUICK) as transport:
                await state_is(transport, "unauthenticated")
                await asyncio.sleep(0.1)
                assert sent_with(gateway, "POST", "/bus/subscribe") == ["Bearer stale"]
                token.set("fresh")
                await state_is(transport, "open")

    run(scenario())


# ── A request ───────────────────────────────────────────────────────────


def test_a_request_refused_is_made_once_more_with_the_token_its_refresher_gives() -> None:
    source = Source("stale", "fresh")

    async def scenario() -> None:
        async with GatewayServer() as gateway:
            gateway.answers["/api/status"] = STATUS
            gateway.scripted[("GET", "/api/status")] = [REFUSED]
            # No stream: only the request is refused here.
            transport = HttpTransport(gateway.origin, token=source.token, refresher=source.refresh, channels=(), timing=TransportTiming())
            try:
                failures = transport.failures()
                assert (await soon(transport.get_status())).version == "1.0.0"
                assert sent_with(gateway, "GET", "/api/status") == ["Bearer stale", "Bearer fresh"]
                assert [f"Bearer {refused}" for refused in source.asked] == sent_with(gateway, "GET", "/api/status")[:1]
                # A request that was answered in the end failed nobody.
                assert await nothing_reported(failures)
            finally:
                await transport.close()

    run(scenario())


def test_a_request_that_may_have_an_effect_is_made_again_too_for_it_was_refused_and_not_processed() -> None:
    source = Source("stale", "fresh")

    async def scenario() -> None:
        async with GatewayServer() as gateway:
            gateway.answers["/api/tokens/media"] = {"token": "a-media-token", "expiresInSeconds": 90}
            gateway.scripted[("POST", "/api/tokens/media")] = [REFUSED]
            transport = HttpTransport(gateway.origin, token=source.token, refresher=source.refresh, channels=(), timing=TransportTiming())
            try:
                assert (await soon(transport.get_media_url(ResourceId("res-1"), "c-1"))).expires_in_seconds == 90
                asked = gateway.of("POST", "/api/tokens/media")
                assert [request.headers.get("authorization") for request in asked] == ["Bearer stale", "Bearer fresh"]
                assert asked[0].body == asked[1].body
            finally:
                await transport.close()

    run(scenario())


def test_a_request_refused_twice_is_refused_and_its_refresher_was_asked_once() -> None:
    source = Source("stale", "fresh", "fresher")

    async def scenario() -> None:
        async with GatewayServer() as gateway:
            gateway.scripted[("GET", "/api/status")] = [REFUSED, REFUSED]
            transport = HttpTransport(gateway.origin, token=source.token, refresher=source.refresh, channels=(), timing=TransportTiming())
            try:
                with pytest.raises(TransportError) as refused:
                    await soon(transport.get_status())
                assert (refused.value.code, refused.value.status) == ("unauthorized", 401)
                assert refused.value.message == "The token is not one this gateway admits"
                assert sent_with(gateway, "GET", "/api/status") == ["Bearer stale", "Bearer fresh"]
                assert len(source.asked) == 1
            finally:
                await transport.close()

    run(scenario())


@pytest.mark.parametrize("gives", [None, SignInError("exchange", "the issuer is away")], ids=["nothing", "a failure"])
def test_a_request_refused_with_nothing_to_renew_with_is_refused_at_once(gives: SignInError | None) -> None:
    async def scenario(transport_of: str) -> None:
        source = Source("stale", gives)
        async with GatewayServer() as gateway:
            gateway.scripted[("GET", "/api/status")] = [REFUSED]
            gateway.answers["/api/status"] = STATUS
            refresher = source.refresh if transport_of == "a refresher that gives nothing" else None
            transport = HttpTransport(gateway.origin, token=source.token, refresher=refresher, channels=(), timing=TransportTiming())
            try:
                with pytest.raises(TransportError) as refused:
                    await soon(transport.get_status())
                assert refused.value.code == "unauthorized"
                assert sent_with(gateway, "GET", "/api/status") == ["Bearer stale"]
                assert len(source.asked) == (0 if refresher is None else 1)
            finally:
                await transport.close()

    run(scenario("a refresher that gives nothing"))
    run(scenario("no refresher"))


def test_a_request_refused_by_the_limit_on_refused_credentials_is_not_made_again_with_the_token_it_was_refused() -> None:
    # The refresher gives back the token the gateway refused, which would get the same answer.
    source = Source("stale", "stale")

    async def scenario() -> None:
        async with GatewayServer() as gateway:
            gateway.answers["/api/status"] = STATUS
            gateway.scripted[("GET", "/api/status")] = [LIMITED]
            transport = HttpTransport(gateway.origin, token=source.token, refresher=source.refresh, channels=(), timing=TransportTiming())
            try:
                with pytest.raises(TransportError) as refused:
                    await soon(transport.get_status())
                # It says what a `401` says, with the status it was answered: never `rate-limited`, and not waited out.
                assert (refused.value.code, refused.value.status) == ("unauthorized", 429)
                assert sent_with(gateway, "GET", "/api/status") == ["Bearer stale"]
                assert len(source.asked) == 1
            finally:
                await transport.close()

    run(scenario())


def test_a_request_that_sends_no_token_asks_nobody_to_renew_one() -> None:
    source = Source("stale", "fresh")

    async def scenario() -> None:
        async with GatewayServer() as gateway:
            gateway.scripted[("GET", "/.well-known/oauth-protected-resource")] = [REFUSED]
            transport = HttpTransport(gateway.origin, token=source.token, refresher=source.refresh, channels=(), timing=TransportTiming())
            try:
                with pytest.raises(TransportError):
                    await soon(transport.get_protected_resource_metadata())
                assert len(source.asked) == 0
                assert sent_with(gateway, "GET", "/.well-known/oauth-protected-resource") == [None]
            finally:
                await transport.close()

    run(scenario())


# ── An emit ─────────────────────────────────────────────────────────────


@pytest.mark.parametrize("refusal", [REFUSED, LIMITED], ids=["401", "429 refusal-rate"])
def test_an_emit_whose_token_is_refused_is_sent_again_at_once_with_the_token_its_refresher_gives(refusal: Answer) -> None:
    source = Source("stale", "fresh")

    async def scenario() -> None:
        async with GatewayServer() as gateway:
            gateway.scripted[("POST", "/bus/emit")] = [refusal]
            async with HttpTransport(
                gateway.origin, token=source.token, refresher=source.refresh, channels=("beckon:focus",), timing=TransportTiming()
            ) as transport:
                await state_is(transport, "open")
                failures = transport.failures()
                assert await soon(transport.emit("beckon:focus", {"resourceId": "res-1"})) == 1
                assert sent_with(gateway, "POST", "/bus/emit") == ["Bearer stale", "Bearer fresh"]
                assert [f"Bearer {refused}" for refused in source.asked] == sent_with(gateway, "POST", "/bus/emit")[:1]
                # An emit accepted in the end failed nobody.
                assert await nothing_reported(failures)
                # Both attempts were the one emit, by its key; the next emit is another.
                assert await soon(transport.emit("beckon:focus", {"resourceId": "res-2"})) == 1
                first, again, second = (asked.headers["idempotency-key"] for asked in gateway.of("POST", "/bus/emit"))
                assert first == again != second

    run(scenario())


def test_an_emit_whose_renewed_token_is_refused_too_fails_as_unauthorized_and_is_not_sent_a_third_time() -> None:
    source = Source("stale", "fresh", "fresher")

    async def scenario() -> None:
        async with GatewayServer() as gateway:
            gateway.scripted[("POST", "/bus/emit")] = [LIMITED, LIMITED]
            async with HttpTransport(
                gateway.origin, token=source.token, refresher=source.refresh, channels=("beckon:focus",), timing=QUICK
            ) as transport:
                await state_is(transport, "open")
                failures = transport.failures()
                with pytest.raises(TransportError) as refused:
                    await soon(transport.emit("beckon:focus", {"resourceId": "res-1"}))
                # Neither waited out nor made again inside the emit's budget, though the budget allows another attempt.
                assert (refused.value.code, refused.value.status) == ("unauthorized", 429)
                assert await soon(anext(failures)) is refused.value
                assert await nothing_reported(failures)
                await asyncio.sleep(0.1)
                assert sent_with(gateway, "POST", "/bus/emit") == ["Bearer stale", "Bearer fresh"]
                assert len(source.asked) == 1

    run(scenario())


# ── An upload ───────────────────────────────────────────────────────────


def test_an_upload_refused_is_sent_again_whole_and_its_progress_is_reported_once() -> None:
    source = Source("stale", "fresh")
    data = bytes(range(256)) * 1024  # Four pieces of the grain an upload is sent in.

    async def scenario() -> None:
        async with GatewayServer() as gateway:
            gateway.scripted[("POST", "/resources")] = [REFUSED]
            transport = HttpTransport(gateway.origin, token=source.token, refresher=source.refresh, channels=(), timing=TransportTiming())
            try:
                upload = transport.content.put_binary(
                    PutBinaryRequest(name="a.bin", file=byte_source_of(data), format="application/octet-stream", storage_uri="file://a.bin")
                )
                reported: list[UploadProgress] = []

                async def watch() -> None:
                    async for progress in upload:
                        reported.append(progress)

                watching = asyncio.create_task(watch())
                created = await soon(upload)
                await soon(watching)

                sent = gateway.of("POST", "/resources")
                assert [request.headers.get("authorization") for request in sent] == ["Bearer stale", "Bearer fresh"]
                # Both were the one upload, by its key.
                assert sent[0].headers["idempotency-key"] == sent[1].headers["idempotency-key"]
                # The body was sent from its start both times.
                assert sent[0].body == sent[1].body
                assert sent[1].form()["file"][0] == data
                assert created.resource_id == "res-uploaded-2"
                # Its size once, for both sendings; progress that never goes back, and ends at its bytes' length; then the resource made.
                started, *sending, finished = reported
                assert started == UploadProgressStarted(phase="started", total_bytes=len(data))
                assert finished == UploadProgressFinished(phase="finished", resource_id=created.resource_id)
                progress = [report for report in sending if isinstance(report, UploadProgressProgress)]
                assert progress == sending
                uploaded = [report.bytes_uploaded for report in progress]
                assert uploaded == sorted(set(uploaded)), "a piece was reported twice"
                assert progress[-1].bytes_uploaded == progress[-1].total_bytes == len(data)
                assert len(progress) >= 4
            finally:
                await transport.close()

    run(scenario())


def test_a_file_added_to_a_resource_is_sent_again_whole_with_the_token_its_refusal_was_answered_with() -> None:
    source = Source("stale", "fresh")
    path = "/resources/res-1/representations"

    async def scenario() -> None:
        async with GatewayServer() as gateway:
            gateway.scripted[("POST", path)] = [REFUSED]
            async with HttpTransport(
                gateway.origin, token=source.token, refresher=source.refresh, channels=(), timing=TransportTiming()
            ) as transport:
                failures = transport.failures()
                added = await soon(
                    transport.content.put_representation(
                        ResourceId("res-1"),
                        PutRepresentationRequest(
                            file=byte_source_of(b"# A page"), format="text/markdown", rel="source", storage_uri="file://a.md"
                        ),
                    )
                )
                assert added.representation.storage_uri == "file://a.md"
                assert sent_with(gateway, "POST", path) == ["Bearer stale", "Bearer fresh"]
                assert source.asked == ["stale"]
                refused, accepted = gateway.of("POST", path)
                assert refused.headers["idempotency-key"] == accepted.headers["idempotency-key"]
                assert refused.body == accepted.body
                assert await nothing_reported(failures)

    run(scenario())


UNKEYED: dict[str, tuple[str, str, Callable[[ContentTransport], Upload[CreateResourceResponse]]]] = {
    "a message": (
        "PUT",
        "/conversations/c-1/turns/t-1",
        lambda content: content.put_message(
            ConversationId("c-1"), TurnId("t-1"), PutMessageRequest(name="Asked", file=byte_source_of(b"Where?"), format="text/plain")
        ),
    ),
    "a given text": (
        "POST",
        "/given-texts",
        lambda content: content.put_given_text(PutGivenTextRequest(made_as="instructions", file=byte_source_of(b"Answer briefly."))),
    ),
}
"""Each upload that carries no key: its method, its path and its sending."""


@pytest.mark.parametrize(("method", "path", "send"), list(UNKEYED.values()), ids=list(UNKEYED))
def test_an_upload_that_carries_no_key_is_sent_again_whole_with_the_token_its_refusal_was_answered_with(
    method: str, path: str, send: Callable[[ContentTransport], Upload[CreateResourceResponse]]
) -> None:
    source = Source("stale", "fresh")

    async def scenario() -> None:
        async with GatewayServer() as gateway:
            gateway.scripted[(method, path)] = [REFUSED]
            async with HttpTransport(
                gateway.origin, token=source.token, refresher=source.refresh, channels=(), timing=TransportTiming()
            ) as transport:
                failures = transport.failures()
                assert (await soon(send(transport.content))).resource_id
                assert sent_with(gateway, method, path) == ["Bearer stale", "Bearer fresh"]
                assert source.asked == ["stale"]
                refused, accepted = gateway.of(method, path)
                assert refused.body == accepted.body
                assert [sent.headers.get("idempotency-key") for sent in (refused, accepted)] == [None, None]
                assert await nothing_reported(failures)

    run(scenario())


@pytest.mark.parametrize(
    ("body", "refuses"),
    [
        (b'{"error":"refused","code":"refusal-rate"}', True),
        (b'{"error":"refused","code":"emit-rate"}', False),
        (b'{"error":"refused","code":"refusal-rate","hint":null}', False),
        (b'{"code":"refusal-rate"}', False),
    ],
)
def test_a_429_refuses_the_token_only_by_a_limit_refusal_naming_refusal_rate(body: bytes, refuses: bool) -> None:
    # A null where LimitRefusal allows none makes it a limit's, as its status says.
    assert (refusal("refused", 429, body, None).code == "unauthorized") == refuses
