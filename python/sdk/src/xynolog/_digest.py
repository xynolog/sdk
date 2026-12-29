"""The SHA-256 of bytes, as the protocol writes one."""

import base64
import hashlib

__all__ = ["base64url_sha256", "hex_sha256"]


def base64url_sha256(text: str) -> str:
    """BASE64URL(SHA-256(UTF-8 of `text`)) (RFC 4648 §5), with no padding.

    It is a PKCE challenge, and the key a person's caches are kept under.
    """
    return base64.urlsafe_b64encode(hashlib.sha256(text.encode()).digest()).rstrip(b"=").decode()


def hex_sha256(data: bytes) -> str:
    """The SHA-256 of a file's bytes in lower-case hexadecimal: its `checksum`, as a `Representation` states it."""
    return hashlib.sha256(data).hexdigest()
