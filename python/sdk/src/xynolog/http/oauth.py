"""A Xynolog client as an OAuth public client of the issuer a knowledge base trusts.

Finding the issuer from the knowledge base's resource metadata (RFC 9728), the
authorization-code grant with PKCE (RFC 7636) for an application a person
uses, the device authorization grant (RFC 8628) for a process with no browser,
the refresh grant, and revocation (RFC 7009).

**A sign-in by a page redirect** is begun by `begin_authorization`, which
finds the issuer, remembers the pending sign-in in a `SessionStorage`, and
gives the address to send the person to. The issuer sends them back to the
redirect address with a code, and `complete_authorization` exchanges it.
Sending the person, and hearing them come back, are the host's.

Nothing here names a vendor, and no password passes through it. A client that
knows a gateway's address knows everything it needs: the knowledge base names
its issuer, and the issuer names its endpoints.

**A refusal and an outage are different events.** A `SignInError` that carries
a status is the issuer's answer. One that carries none got no answer. A kept
sign-in's renewal is tried again only on the second kind, and on an answer
that says "not now" (`xynolog.retry.REFRESH`), inside a bounded budget: a
refused grant is final, because trying again only delays a sign-in the person
has to perform anyway.

Each request of an issuer is to be answered within the `http_request_timeout_ms`
of the `TransportTiming` its caller gives: an issuer that accepts a connection
and never answers would otherwise hold a renewal, and the session waiting on
it, for as long as the process lives.
"""

import asyncio
import base64
import secrets
import sys
import time
from collections.abc import Callable, Mapping, Sequence
from contextlib import AbstractAsyncContextManager, nullcontext
from typing import Final
from urllib.parse import parse_qs, urlsplit

import httpx
from pydantic import JsonValue

from xynolog._digest import base64url_sha256
from xynolog.error_codes import SignInErrorCode
from xynolog.errors import SignInError, TransportError
from xynolog.http._withheld import why_unanswered
from xynolog.http.endpoint import gateway_url
from xynolog.http.transport import HttpTransport
from xynolog.identity import encode_uri_component
from xynolog.model import json_text, json_value
from xynolog.oauth_clients import BROWSER_CLIENT_ID, SCRIPT_CLIENT_ID, SIGN_IN_SCOPE
from xynolog.required import read_as
from xynolog.retry import REFRESH, RetryFacts, retry_with_backoff
from xynolog.session import SignInKept, is_token_expired
from xynolog.storage import SessionStorage
from xynolog.stored import PENDING_AUTHORIZATION_KEY
from xynolog.timing import DEVICE_POLL_FLOOR_MS, DEVICE_POLL_MS, DEVICE_SLOW_DOWN_MS, REFRESH_RETRY, TransportTiming
from xynolog.types import (
    AccessToken,
    BeginAuthorizationOptions,
    DeviceCode,
    Fault,
    IssuedTokens,
    PendingAuthorization,
    PendingAuthorizationIssuer,
    StoredSession,
)
from xynolog.watched import Variable

__all__ = [
    "Answer",
    "BeginAuthorizationOptions",
    "DeviceCode",
    "IssuedTokens",
    "begin_authorization",
    "code_challenge",
    "complete_authorization",
    "discover_issuer",
    "issuer_client",
    "object_in",
    "post_form",
    "refresh_at_issuer",
    "renew_kept",
    "revoke_at_issuer",
    "seconds_in",
    "sign_in_with_device_grant",
    "stored_session_of",
    "text_in",
]

_DEVICE_GRANT: Final = "urn:ietf:params:oauth:grant-type:device_code"

type Answer = Mapping[str, JsonValue] | None
"""What an issuer answered, when that was a JSON object."""


def stored_session_of(client_id: str, issuer: PendingAuthorizationIssuer, tokens: IssuedTokens) -> StoredSession:
    """What is kept of a sign-in: the tokens `issuer` issued to `client_id`, and where they are renewed and revoked.

    The redirect grant's client is `BROWSER_CLIENT_ID`, and its issuer the
    pending sign-in's (`complete_authorization`); the device grant's is
    `SCRIPT_CLIENT_ID`.
    """
    return StoredSession(
        access=AccessToken(tokens.access),
        refresh=tokens.refresh,
        client_id=client_id,
        token_endpoint=issuer.token,
        revocation_endpoint=issuer.revocation,
    )


def issuer_client(*, http: httpx.AsyncClient | None = None) -> AbstractAsyncContextManager[httpx.AsyncClient]:
    """The HTTP client requests of an issuer are made with, held with `async with`.

    It is `http`, which its caller built and closes, and which is left open.
    With none, it is one of the package's own, closed on the way out, which
    reads no environment variable, as a transport's own reads none.
    """
    return httpx.AsyncClient(timeout=None, trust_env=False) if http is None else nullcontext(http)


def _within(timing: TransportTiming) -> asyncio.Timeout:
    return asyncio.timeout(timing.http_request_timeout_ms / 1000)


def object_in(body: bytes) -> Answer:
    """A body, when it is a JSON object."""
    try:
        value = json_value(body)
    except ValueError:
        return None
    return value if isinstance(value, dict) else None


def text_in(answer: Answer, name: str) -> str | None:
    """A member of an answer that is text, when it has one."""
    value = None if answer is None else answer.get(name)
    return value if isinstance(value, str) else None


def seconds_in(answer: Answer, name: str) -> float | None:
    """A span of time an answer states in seconds, when it states one that can be waited: a number from 0 to the greatest double."""
    value = None if answer is None else answer.get(name)
    # Written so that NaN, which no comparison holds for, is none.
    if isinstance(value, bool) or not isinstance(value, int | float) or not 0 <= value <= sys.float_info.max:
        return None
    return float(value)


def _whole_seconds_in(answer: Answer, name: str) -> int | None:
    """A span of time an answer states as a whole number of seconds, when it states one that can be waited."""
    seconds = seconds_in(answer, name)
    return None if seconds is None or not seconds.is_integer() else int(seconds)


def _no_issuer() -> SignInError:
    return SignInError("no-issuer", "The knowledge base trusts no external issuer")


async def discover_issuer(base_url: str, *, timing: TransportTiming, http: httpx.AsyncClient | None = None) -> PendingAuthorizationIssuer:
    """Ask the knowledge base at `base_url` which issuer it trusts, and the issuer where its endpoints are.

    Both are asked within `timing`'s request deadline, and with `http`, when
    one is given (`issuer_client`).
    """
    # Its resource metadata is public: asked with no token, by a transport that opens no stream.
    asking = HttpTransport(base_url, token=Variable[str | None](None), channels=(), timing=timing, http=http)
    try:
        metadata = await asking.get_protected_resource_metadata()
    except TransportError as error:
        if error.status == 404:
            raise _no_issuer() from error
        raise SignInError(
            "discovery", f"The knowledge base did not answer its resource metadata: {error.message}", status=error.status
        ) from error
    finally:
        await asking.close()
    if not metadata.authorization_servers:
        raise _no_issuer()
    issuer = metadata.authorization_servers[0]

    url = f"{issuer.rstrip('/')}/.well-known/openid-configuration"
    try:
        async with issuer_client(http=http) as client, _within(timing):
            response = await client.get(url, headers={"Accept": "application/json"})
    except TimeoutError:
        raise SignInError("discovery", f"Issuer {issuer}: discovery was not answered within {timing.http_request_timeout_ms}ms") from None
    except httpx.HTTPError as error:
        raise SignInError("discovery", f"Issuer {issuer}: discovery was not answered: {why_unanswered(error)}") from None
    status = response.status_code
    if not response.is_success:
        raise SignInError("discovery", f"Issuer {issuer}: discovery answered HTTP {status}", status=status)
    document = object_in(response.content)
    authorization, token = text_in(document, "authorization_endpoint"), text_in(document, "token_endpoint")
    if text_in(document, "issuer") != issuer or authorization is None or token is None:
        raise SignInError("discovery", f"Issuer {issuer}: its discovery document is not an OpenID configuration for it", status=status)
    return PendingAuthorizationIssuer(
        issuer=issuer,
        authorization=authorization,
        token=token,
        device=text_in(document, "device_authorization_endpoint"),
        revocation=text_in(document, "revocation_endpoint"),
    )


# ── The token endpoint ──────────────────────────────────────────────────


def _query(pairs: Sequence[tuple[str, str]]) -> str:
    """`pairs` as a form or a URL's query: each value as `encodeURIComponent` writes it."""
    return "&".join(f"{name}={encode_uri_component(value)}" for name, value in pairs)


def _form(pairs: Sequence[tuple[str, str]]) -> bytes:
    return _query(pairs).encode()


async def post_form(
    http: httpx.AsyncClient, endpoint: str, form: Sequence[tuple[str, str]], *, timing: TransportTiming
) -> tuple[int, Answer]:
    """One form posted to the issuer: the status it answered, and its answer when that was a JSON object.

    No answer at all is an error with no status, and so is one that has not
    come by the request's deadline, `timing`'s `http_request_timeout_ms`.
    """
    try:
        async with _within(timing):
            response = await http.post(
                endpoint,
                content=_form(form),
                headers={"Content-Type": "application/x-www-form-urlencoded", "Accept": "application/json"},
            )
    except TimeoutError:
        raise SignInError("exchange", f"The issuer did not answer within {timing.http_request_timeout_ms}ms") from None
    except httpx.HTTPError as error:
        raise SignInError("exchange", f"The issuer did not answer: {why_unanswered(error)}") from None
    return response.status_code, object_in(response.content)


def _refusal(status: int, answer: Answer) -> str:
    """What the issuer said of a refusal: its error and description, or the status."""
    error, description = text_in(answer, "error"), text_in(answer, "error_description")
    if error is None:
        return f"HTTP {status}"
    return error if description is None else f"{error}: {description}"


def _no_refresh_token() -> SignInError:
    return SignInError("exchange", "The issuer returned no refresh token: the session could not outlive its first access token")


async def refresh_at_issuer(
    http: httpx.AsyncClient, token_endpoint: str, client_id: str, refresh_token: str, *, timing: TransportTiming
) -> IssuedTokens:
    """The refresh grant, within `timing`'s request deadline.

    An issuer that does not rotate refresh tokens returns none, and the one
    held stays current.
    """
    status, answer = await post_form(
        http, token_endpoint, [("grant_type", "refresh_token"), ("refresh_token", refresh_token), ("client_id", client_id)], timing=timing
    )
    access = text_in(answer, "access_token")
    if status != 200 or access is None:
        raise SignInError("exchange", f"The issuer refused the token request ({_refusal(status, answer)})", status=status)
    return IssuedTokens(access=access, refresh=text_in(answer, "refresh_token") or refresh_token)


async def renew_kept(
    kept: SignInKept, holding: str | None, *, timing: TransportTiming, http: httpx.AsyncClient | None = None
) -> str | None:
    """Renew a kept sign-in at its issuer, each attempt within `timing`'s request deadline, and keep what it rotated.

    It is asked with `http` when one is given (`issuer_client`).

    The new access token; nothing when no sign-in is kept, which is an absence
    and not a failure. `holding` is the token its holder has: the one the
    gateway refused, or the one due. A kept token that is not it, and has not
    expired, was renewed some other way meanwhile, and is given as it is, so no
    refresh token another program already replaced is spent. A renewal that
    fails says why in the issuer's own words, and, when the retry budget ran
    out, how many attempts it took to give up.

    What is kept is written against what is kept then
    (`protocol/definitions/schemas/sign_in_store/README.md`, Renewing it). A renewal another
    program made while the grant was in flight stands, and its access token is
    the one given. A sign-in that was signed out, or ended, while it was being
    renewed is gone: it is not written back, and its new token is given to
    nobody, since a session that is over is not handed a credential again.
    """
    held = await kept.held()
    if held is None:
        return None
    if held.access != holding and not is_token_expired(held.access, now=time.time()):
        return held.access
    attempts = 0
    async with issuer_client(http=http) as client:

        async def attempt() -> IssuedTokens:
            nonlocal attempts
            attempts += 1
            return await refresh_at_issuer(client, held.token_endpoint, held.client_id, held.refresh, timing=timing)

        try:
            tokens = await retry_with_backoff(
                REFRESH_RETRY,
                attempt,
                retryable=lambda error: REFRESH.retryable(RetryFacts(status=error.status, method="POST")),
                give_up=asyncio.Event(),
            )
        except SignInError as error:
            # One attempt: the issuer answered, and its answer was final.
            if attempts <= 1:
                raise
            raise SignInError(
                "exchange", f"The session could not be renewed after {attempts} attempts: {error.message}", status=error.status
            ) from error
    return await kept.renewed(held, tokens.access, tokens.refresh)


async def revoke_at_issuer(
    http: httpx.AsyncClient, revocation_endpoint: str, client_id: str, refresh_token: str, *, timing: TransportTiming
) -> None:
    """RFC 7009, within `timing`'s request deadline.

    The issuer answers 200 for a token it has already forgotten, so revoking
    twice is revoking once.
    """
    status, _ = await post_form(
        http,
        revocation_endpoint,
        [("token", refresh_token), ("token_type_hint", "refresh_token"), ("client_id", client_id)],
        timing=timing,
    )
    if status != 200:
        raise SignInError("exchange", f"The issuer refused the revocation (HTTP {status})", status=status)


# ── The authorization-code grant, with PKCE ─────────────────────────────


def code_challenge(verifier: str) -> str:
    """RFC 7636 §4.2: BASE64URL(SHA-256(verifier))."""
    return base64url_sha256(verifier)


def _random_url_safe(size: int) -> str:
    """`size` random bytes, as base64url."""
    return base64.urlsafe_b64encode(secrets.token_bytes(size)).rstrip(b"=").decode()


async def begin_authorization(
    options: BeginAuthorizationOptions, pending: SessionStorage, *, timing: TransportTiming, http: httpx.AsyncClient | None = None
) -> str:
    """Begin the authorization-code grant.

    It finds the issuer the target trusts, within `timing`'s request deadline
    and with `http` when one is given (`issuer_client`), remembers the pending sign-in in `pending`, and gives
    the URL to send the person to. The issuer sends them back only to a
    `redirect_uri` its registration of the client lists.

    Raises `SignInError` (`discovery`) for a target whose host is no host's
    name, and as `discover_issuer` does.
    """
    try:
        base_url = gateway_url(options.target)
    except ValueError as invalid:
        raise SignInError("discovery", str(invalid)) from None
    issuer = await discover_issuer(base_url, timing=timing, http=http)
    record = PendingAuthorization(
        state=_random_url_safe(24),
        verifier=_random_url_safe(48),
        redirect_uri=options.redirect_uri,
        target=options.target,
        issuer=issuer,
        kb_id=options.kb_id,
        expected_did=options.expected_did,
        expected_name=options.expected_name,
    )
    pending.set(PENDING_AUTHORIZATION_KEY, json_text(record.model_dump(mode="json", by_alias=True, exclude_none=True)))
    asked = _query(
        [
            ("response_type", "code"),
            ("client_id", BROWSER_CLIENT_ID),
            ("redirect_uri", record.redirect_uri),
            ("scope", SIGN_IN_SCOPE),
            ("state", record.state),
            ("code_challenge", code_challenge(record.verifier)),
            ("code_challenge_method", "S256"),
        ]
    )
    joiner = "&" if "?" in issuer.authorization else "?"
    return f"{issuer.authorization}{joiner}{asked}"


def _taken(pending: SessionStorage) -> PendingAuthorization | None:
    """The pending sign-in, taken out of `pending` as one step; nothing when none is there, or what is there is not one."""
    taken: list[str] = []

    def take(stored: str | None) -> None:
        if stored is not None:
            taken.append(stored)

    pending.update(PENDING_AUTHORIZATION_KEY, take)
    if not taken:
        return None
    read = read_as(PendingAuthorization, taken[0], PendingAuthorization.model_validate)
    return None if isinstance(read, Fault) else read


async def complete_authorization(
    callback_url: str, pending: SessionStorage, *, timing: TransportTiming, http: httpx.AsyncClient | None = None
) -> tuple[PendingAuthorization, IssuedTokens]:
    """Finish the authorization-code grant from the URL the issuer sent the person back to.

    The code is exchanged within `timing`'s request deadline, with `http`,
    when one is given (`issuer_client`).
    The pending sign-in is taken before anything else happens: a code is good
    once, and a callback that is replayed finds nothing to complete. Raises
    `SignInError`: `no-pending` when no sign-in is pending here, `denied` when
    the person refused it, `state` for a response that is not the pending
    sign-in's, and `exchange` when the issuer refused the code or answered
    without what was asked for.
    """
    record = _taken(pending)
    if record is None:
        raise SignInError("no-pending", "No sign-in is pending here")

    try:
        callback = urlsplit(callback_url)
    except ValueError as invalid:
        raise SignInError("exchange", f"The sign-in response is not a URL: {invalid}") from None
    if not callback.scheme:
        raise SignInError("exchange", "The sign-in response is not a URL: relative URL without a base")
    said = parse_qs(callback.query, keep_blank_values=True)
    if "error" in said:
        failure = said["error"][0]
        code: SignInErrorCode = "denied" if failure == "access_denied" else "exchange"
        raise SignInError(code, said["error_description"][0] if "error_description" in said else failure)
    if said.get("state", [])[:1] != [record.state]:
        raise SignInError("state", "The sign-in response does not belong to the pending sign-in")
    if "code" not in said:
        raise SignInError("exchange", "The sign-in response carries no authorization code")

    async with issuer_client(http=http) as client:
        status, answer = await post_form(
            client,
            record.issuer.token,
            [
                ("grant_type", "authorization_code"),
                ("code", said["code"][0]),
                ("redirect_uri", record.redirect_uri),
                ("client_id", BROWSER_CLIENT_ID),
                ("code_verifier", record.verifier),
            ],
            timing=timing,
        )
    access = text_in(answer, "access_token")
    if status != 200 or access is None:
        raise SignInError("exchange", f"The issuer refused the token request ({_refusal(status, answer)})", status=status)
    refresh = text_in(answer, "refresh_token")
    if refresh is None:
        raise _no_refresh_token()
    return record, IssuedTokens(access=access, refresh=refresh)


# ── The device authorization grant ──────────────────────────────────────


def _expired() -> SignInError:
    return SignInError("expired", "The code expired before it was approved")


async def sign_in_with_device_grant(
    base_url: str, on_code: Callable[[DeviceCode], None], *, timing: TransportTiming, http: httpx.AsyncClient | None = None
) -> tuple[PendingAuthorizationIssuer, IssuedTokens]:
    """Sign in as a person from a process with no browser.

    The issuer the knowledge base at `base_url` trusts mints a code, `on_code`
    shows the person where to approve it, and the token endpoint is asked at
    the issuer's interval until the tokens arrive. Each is asked within
    `timing`'s request deadline, with `http`, when one is given
    (`issuer_client`). Cancelling it abandons the sign-in.
    """
    issuer = await discover_issuer(base_url, timing=timing, http=http)
    if issuer.device is None:
        raise SignInError(
            "discovery",
            f"Issuer {issuer.issuer} offers no device authorization endpoint: "
            f"the device grant needs one enabled for client {SCRIPT_CLIENT_ID}",
        )
    async with issuer_client(http=http) as client:
        status, body = await post_form(client, issuer.device, [("client_id", SCRIPT_CLIENT_ID), ("scope", SIGN_IN_SCOPE)], timing=timing)
        device_code, user_code, verification_uri, expires_in = (
            text_in(body, "device_code"),
            text_in(body, "user_code"),
            text_in(body, "verification_uri"),
            _whole_seconds_in(body, "expires_in"),
        )
        if status != 200 or device_code is None or user_code is None or verification_uri is None or expires_in is None:
            raise SignInError("exchange", f"The issuer refused the device authorization request ({_refusal(status, body)})", status=status)
        on_code(
            DeviceCode(
                user_code=user_code,
                verification_uri=verification_uri,
                verification_uri_complete=text_in(body, "verification_uri_complete"),
                expires_in=expires_in,
            )
        )

        stated = seconds_in(body, "interval")
        interval = max(DEVICE_POLL_MS if stated is None else stated * 1000, DEVICE_POLL_FLOOR_MS) / 1000
        loop = asyncio.get_running_loop()
        deadline = loop.time() + expires_in
        while True:
            await asyncio.sleep(interval)
            if loop.time() > deadline:
                raise _expired()
            status, answer = await post_form(
                client,
                issuer.token,
                [("grant_type", _DEVICE_GRANT), ("device_code", device_code), ("client_id", SCRIPT_CLIENT_ID)],
                timing=timing,
            )
            access = text_in(answer, "access_token")
            if status == 200 and access is not None:
                refresh = text_in(answer, "refresh_token")
                if refresh is None:
                    raise _no_refresh_token()
                return issuer, IssuedTokens(access=access, refresh=refresh)
            match text_in(answer, "error"):
                case "authorization_pending":
                    pass
                case "slow_down":
                    interval += DEVICE_SLOW_DOWN_MS / 1000
                case "access_denied":
                    raise SignInError("denied", "The sign-in was denied at the issuer", status=status)
                case "expired_token":
                    raise _expired()
                case _:
                    raise SignInError("exchange", f"The issuer refused the token request ({_refusal(status, answer)})", status=status)
