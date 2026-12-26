"""A `GatewayOperations` for tests that answers only what it was told to.

An operation nobody scripted is refused, naming it: a double that answered it
with a value of its own making would hand its caller a success nobody decided
on. Every call is recorded, answered or not.
"""

from collections.abc import Sequence
from typing import Final, final, override

from xynolog.errors import TransportError
from xynolog.identifiers import ResourceId
from xynolog.transport import GatewayOperations
from xynolog.types import HealthResponse, MediaUrl, ProtectedResourceMetadata, StatusResponse, UserResponse

__all__ = ["StubGateway"]


@final
class StubGateway(GatewayOperations):
    """See the module's documentation."""

    def __init__(self) -> None:
        self._current_user: UserResponse | None = None
        self._media_url: MediaUrl | None = None
        self._protected_resource_metadata: ProtectedResourceMetadata | None = None
        self._health: HealthResponse | None = None
        self._status: StatusResponse | None = None
        self._calls: Final[list[str]] = []

    # ── What a test says ────────────────────────────────────────────────

    def current_user(self, answer: UserResponse) -> None:
        """What `get_current_user` answers."""
        self._current_user = answer

    def media_url(self, answer: MediaUrl) -> None:
        """What `get_media_url` answers, of any file of any resource."""
        self._media_url = answer

    def protected_resource_metadata(self, answer: ProtectedResourceMetadata) -> None:
        """What `get_protected_resource_metadata` answers."""
        self._protected_resource_metadata = answer

    def health(self, answer: HealthResponse) -> None:
        """What `health_check` answers."""
        self._health = answer

    def status(self, answer: StatusResponse) -> None:
        """What `get_status` answers."""
        self._status = answer

    @property
    def calls(self) -> Sequence[str]:
        """Every operation called, in order, each with what it was given (`get_media_url res-1 <checksum>`)."""
        return self._calls

    def _answer[T](self, operation: str, scripted: T | None, *given: str) -> T:
        """Record a call of `operation` with what it was given, and give what was scripted for it."""
        self._calls.append(" ".join((operation, *given)))
        if scripted is None:
            raise TransportError("error", f"StubGateway: not scripted: {operation}")
        return scripted

    # ── The gateway's own operations ────────────────────────────────────

    @override
    async def get_current_user(self) -> UserResponse:
        return self._answer("get_current_user", self._current_user)

    @override
    async def get_media_url(self, resource_id: ResourceId, checksum: str) -> MediaUrl:
        return self._answer("get_media_url", self._media_url, resource_id, checksum)

    @override
    async def get_protected_resource_metadata(self) -> ProtectedResourceMetadata:
        return self._answer("get_protected_resource_metadata", self._protected_resource_metadata)

    @override
    async def health_check(self) -> HealthResponse:
        return self._answer("health_check", self._health)

    @override
    async def get_status(self) -> StatusResponse:
        return self._answer("get_status", self._status)
