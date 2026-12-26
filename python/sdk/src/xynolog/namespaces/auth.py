"""Auth: the gateway's view of who is signed in.

Signing in happens at the issuer. This only asks the gateway what it sees.
"""

from typing import Final, final

from xynolog.identifiers import ResourceId
from xynolog.transport import GatewayOperations
from xynolog.types import MediaUrl, ProtectedResourceMetadata, UserResponse

__all__ = ["AuthNamespace"]


@final
class AuthNamespace:
    """See the module's documentation."""

    def __init__(self, gateway: GatewayOperations) -> None:
        self._gateway: Final = gateway

    async def me(self) -> UserResponse:
        """The signed-in principal."""
        return await self._gateway.get_current_user()

    async def media_url(self, resource_id: ResourceId, checksum: str) -> MediaUrl:
        """An address that opens one file of a resource by itself, the one that has `checksum`.

        For what is given an address and nothing else: an image, a media player, a download link.
        """
        return await self._gateway.get_media_url(resource_id, checksum)

    async def protected_resource_metadata(self) -> ProtectedResourceMetadata:
        """Which issuer the knowledge base trusts: where to send someone to sign in."""
        return await self._gateway.get_protected_resource_metadata()
