"""What a request raised, read as the failure it is.

A raised error is any `XynologError`, whose root has no code: a test that
reads a code reads it from the class that carries one, and fails on any other.
"""

from xynolog.errors import TransportError, XynologError


def transport_error(error: XynologError) -> TransportError:
    """A failure that is a transport's: of a request a gateway refused or never answered."""
    assert isinstance(error, TransportError), f"{error!r} is no transport's failure"
    return error
