"""A failure, as this SDK reports one.

Every failure is a `XynologError`. Each vocabulary of codes in
`protocol/specs/src/errors/codes.json` has a class of its own, which carries
its `code`, so `except BusRequestError` reads as what it catches and a `match`
over `error.code` is checked to name every code. A caller's mistake carries no
code: `UnknownKbError` is one.
"""

from collections.abc import Mapping
from typing import Final, final

from pydantic import JsonValue

from xynolog.error_codes import (
    BusRequestErrorCode,
    IdentityUnverifiableReason,
    JobErrorCode,
    SignInErrorCode,
    SpanRefusal,
    TransportErrorCode,
    XynologSessionErrorCode,
    bus_request_code_for_wire_code,
    transport_error_code_for_status,
)
from xynolog.identifiers import JobId
from xynolog.types import CommandError, FailureClass

__all__ = [
    "BusRequestError",
    "DelegationFailure",
    "IdentityUnverifiableError",
    "JobError",
    "SessionError",
    "SignInError",
    "SpanRefusedError",
    "TransportError",
    "UnknownKbError",
    "XynologError",
]


class XynologError(Exception):
    """One failure. Its text is for a person; a program reads its class, and the `code` of a class that carries one."""

    def __init__(self, message: str, *, status: int | None = None, retry_after_ms: int | None = None) -> None:
        super().__init__(message)
        self.message: Final = message
        self.status: Final = status
        """The HTTP status, when a server stated one."""
        self.retry_after_ms: Final = retry_after_ms
        """The wait a refusal's `Retry-After` stated, in milliseconds, when it stated one."""


@final
class TransportError(XynologError):
    """A request a server refused, or one that got no answer."""

    def __init__(self, code: TransportErrorCode, message: str, *, status: int | None = None, retry_after_ms: int | None = None) -> None:
        super().__init__(message, status=status, retry_after_ms=retry_after_ms)
        self._code: Final = code

    @property
    def code(self) -> TransportErrorCode:
        """Which failure this is, in its vocabulary."""
        return self._code

    @classmethod
    def of_status(cls, message: str, status: int, retry_after_ms: int | None) -> "TransportError":
        """A server answered, and its status decides the code."""
        return cls(transport_error_code_for_status(status), message, status=status, retry_after_ms=retry_after_ms)

    @classmethod
    def without_response(cls, message: str) -> "TransportError":
        """Nothing answered: the connection failed, or the request's deadline passed."""
        return cls("unavailable", message)


@final
class BusRequestError(XynologError):
    """A request over the bus that did not resolve with its response."""

    def __init__(self, code: BusRequestErrorCode, message: str, *, failure: Mapping[str, JsonValue] | None = None) -> None:
        super().__init__(message)
        self._code: Final = code
        self.failure: Final = failure
        """What the peer answered on the operation's failure channel, when the peer answered."""

    @property
    def code(self) -> BusRequestErrorCode:
        """Which failure this is, in its vocabulary."""
        return self._code

    @classmethod
    def answered(cls, said: CommandError, failure: Mapping[str, JsonValue]) -> "BusRequestError":
        """The failure a peer answered with, in its own words and under the code its own code becomes.

        `failure` is the failure as read, and `said` is it read as a
        `CommandError`.

        A failure that states no code is the unrecognized failure
        (`xynolog.error_codes.bus_request_code_for_wire_code`): the peer may
        be newer than this build, and a code the wire does not list is read
        as none.
        """
        return cls(bus_request_code_for_wire_code(said.code), said.message, failure=failure)


@final
class JobError(XynologError):
    """A job its follower saw end without completing: it failed for good, was cancelled, or said nothing for too long."""

    def __init__(self, code: JobErrorCode, message: str, *, job_id: JobId | None, failure_class: FailureClass | None) -> None:
        super().__init__(message)
        self._code: Final = code
        self.job_id: Final = job_id
        """The job, when its creation was answered: one that stalled before that has no id."""
        self.failure_class: Final = failure_class
        """The failure's class, for a job that failed and whose failure has one.

        A caller tells "the provider would not answer" (`withheld`) from "the
        job broke" (`deterministic`) by it, without reading the message. A
        cancellation and a stall have none.
        """

    @property
    def code(self) -> JobErrorCode:
        """Which failure this is, in its vocabulary."""
        return self._code


type DelegationFailure = JobError | BusRequestError | TransportError
"""Why a follower ended without its job's result: how the job ended, or why a request of the follower failed.

Each carries its code as a `DelegationFailureCode`.
"""


@final
class SignInError(XynologError):
    """A sign-in at the issuer a knowledge base trusts, or a renewal there, that did not succeed.

    One that carries a status is the issuer's answer. One that carries none
    got no answer: a refusal and an outage are different events.
    """

    def __init__(self, code: SignInErrorCode, message: str, *, status: int | None = None) -> None:
        super().__init__(message, status=status)
        self._code: Final = code

    @property
    def code(self) -> SignInErrorCode:
        """Which failure this is, in its vocabulary."""
        return self._code


@final
class SessionError(XynologError):
    """A failure of a session itself: one that makes it unusable, or one that ends what its client keeps (`session.keep-failed`).

    A request's own failure stays with its caller.
    """

    def __init__(self, code: XynologSessionErrorCode, message: str, *, kb_id: str) -> None:
        super().__init__(message)
        self._code: Final = code
        self.kb_id: Final = kb_id
        """The knowledge base the session was with."""

    @property
    def code(self) -> XynologSessionErrorCode:
        """Which failure this is, in its vocabulary."""
        return self._code


@final
class IdentityUnverifiableError(XynologError):
    """A knowledge base whose identity a sign-in could not learn: it was not reached, or it answered that it cannot say what it is.

    Either way nothing is registered, and the sign-in stops there.
    """

    def __init__(self, code: IdentityUnverifiableReason, message: str) -> None:
        super().__init__(message)
        self._code: Final = code

    @property
    def code(self) -> IdentityUnverifiableReason:
        """Which failure this is, in its vocabulary."""
        return self._code


@final
class SpanRefusedError(XynologError):
    """A span no annotation was built of: it is not the text's, or, for a PDF, is nowhere on its pages."""

    def __init__(self, code: SpanRefusal, message: str) -> None:
        super().__init__(message)
        self._code: Final = code

    @property
    def code(self) -> SpanRefusal:
        """Which failure this is, in its vocabulary."""
        return self._code


@final
class UnknownKbError(XynologError):
    """A registry was asked to activate a knowledge base it holds no entry of.

    An id is all it was given, and an entry is an address and a session,
    which only a sign-in brings: it refuses, and changes nothing it holds or
    keeps. A caller's mistake, so it carries no code.
    """

    def __init__(self, kb_id: str) -> None:
        super().__init__(f"The registry holds no knowledge base {kb_id}")
        self.kb_id: Final = kb_id
        """The id it was asked to activate."""
