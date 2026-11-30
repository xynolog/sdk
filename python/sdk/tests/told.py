"""What a transport tells its failure report, and what a session says on its errors, read as the failures they are.

Each stream carries `XynologError`s, whose root has no code: a test that reads
a code reads it from the class that carries one, and fails on any other.
"""

from xynolog.errors import SessionError, TransportError, XynologError


def transport_error(error: XynologError) -> TransportError:
    """A failure that is a transport's: of a request a gateway refused or never answered, or of its stream."""
    assert isinstance(error, TransportError), f"{error!r} is no transport's failure"
    return error


def session_said(error: XynologError) -> SessionError | TransportError:
    """A failure a session said: one of its own, or one its transport told."""
    assert isinstance(error, SessionError | TransportError), f"a session said {error!r}"
    return error
