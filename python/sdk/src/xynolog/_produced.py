"""An upload's sources as the SDK reads them: produced bytes as they are, and a file the host holds as produced bytes of its size.

A held file is read a piece at a time, each read in a thread of its own: it
is never held whole, and the loop never waits on the disk.

A source that cannot be opened or read, or that gives other than the length
it states, is `SourceFailed`, whatever it raised; the upload it was given to
ends `unsent`. Every content transport reads a source so, the HTTP one and the
in-memory double alike.
"""

import asyncio
import os
import stat
from collections.abc import AsyncGenerator, Sequence
from contextlib import ExitStack
from io import BufferedReader
from typing import Final, final

from xynolog.errors import TransportError
from xynolog.types import ByteSource, ByteStream, ProducedBytes

__all__ = ["SourceFailed", "Sources", "opening", "produced", "read", "unsent"]

# How much of a held file one read takes.
_READ_BYTES: Final = 64 * 1024


@final
class SourceFailed(Exception):
    """An upload's source that could not be opened or read, or gave other than the bytes it states: the upload ends, unsent.

    It carries the source's own error as `error`, not as its cause: it is
    raised from within an HTTP client, which need not keep a cause.
    """

    def __init__(self, why: str, error: Exception | None) -> None:
        super().__init__(why)
        self.why: Final = why
        self.error: Final = error


def unsent(uploading: str, failed: SourceFailed) -> TransportError:
    """`uploading`, ended unsent by its source: `error`, raised from `failed.error`, the source's own error.

    Not the network's failure, so not sent again: the same source would fail
    the same way.
    """
    return TransportError("error", f"{uploading} was not sent: its source {failed.why}")


@final
class Sources:
    """An upload's files as the SDK opens them, `bytes`, in their order, and each held one's first opening, which the first sending reads.

    That opening is the one the file's length was taken from. Whoever made
    the upload closes them once the upload is over (`close`): no sending may
    have read them.
    """

    def __init__(self, opened: list[ProducedBytes], lent: ExitStack) -> None:
        self.bytes: Final = opened
        lengths = [source.length for source in opened if source.length is not None]
        self.length: Final = sum(lengths) if len(lengths) == len(opened) else None
        """How many bytes they give together, when each states how many it gives."""
        self._lent = lent

    def close(self) -> None:
        """Close the first opening of each held file no sending took."""
        self._lent.close()


async def produced(sources: Sequence[ByteSource]) -> Sources:
    """`sources` as bytes the SDK opens. A held file is opened now: its length is that opening's size, and its first sending reads it.

    Each later sending opens it afresh, from its first byte. One upload has
    one length: the size each file has as it begins. A file that cannot be
    opened fails here, as does one that is not a regular file, a directory
    among them. A later opening that finds the file another size fails before
    it gives a byte, and one that then reads other than that size gives other
    than the length it states, as any source can.
    """
    with ExitStack() as lent:
        opened = [source if isinstance(source, ProducedBytes) else await _measured(source, lent) for source in sources]
        return Sources(opened, lent.pop_all())


async def _measured(path: os.PathLike[str], lent: ExitStack) -> ProducedBytes:
    """The file at `path` as bytes of the size it has now. The opening that says so is lent to its first sending, and `lent` closes it."""
    try:
        file, size = await asyncio.to_thread(_opened, path)
    except SourceFailed:
        raise
    except Exception as error:
        raise SourceFailed(f"could not be opened: {error!r}", error) from error
    lent.enter_context(file)
    untaken = [file]
    return ProducedBytes(open=lambda: _held(path, size, untaken), length=size)


def _opened(path: os.PathLike[str]) -> tuple[BufferedReader, int]:
    """The file at `path`, opened, and its size, read from the file opened: one that is not a regular file is closed again, and fails."""
    with ExitStack() as opening:
        file = opening.enter_context(open(path, "rb"))
        found = os.fstat(file.fileno())
        if not stat.S_ISREG(found.st_mode):
            raise SourceFailed("could not be opened: it is not a regular file", None)
        opening.pop_all()
    return file, found.st_size


def opening(source: ProducedBytes) -> ByteStream:
    """An opening of `source`, which its opener closes however its reading ends."""
    try:
        return source.open()
    except Exception as error:
        raise SourceFailed(f"could not be opened: {error!r}", error) from error


async def read(source: ProducedBytes, opened: ByteStream) -> AsyncGenerator[bytes]:
    """What `opened`, an opening of `source`, gives, held to the length `source` states.

    A piece that would take it past that length fails before it is given, so
    nothing past it is ever sent.
    """
    given = 0
    while True:
        try:
            data = await anext(opened)
        except StopAsyncIteration:
            break
        except SourceFailed:
            raise
        except Exception as error:
            raise SourceFailed(f"failed after {given} bytes: {error!r}", error) from error
        if source.length is not None and given + len(data) > source.length:
            raise SourceFailed(f"gave more bytes than the {source.length} it states", None)
        given += len(data)
        yield data
    if source.length is not None and given < source.length:
        raise SourceFailed(f"gave {given} bytes of the {source.length} it states", None)


async def _held(path: os.PathLike[str], size: int, lent: list[BufferedReader]) -> AsyncGenerator[bytes]:
    """The bytes of the file at `path`, which is `size` bytes, closed however the reading ends.

    They are its first opening while no sending has taken it, else an opening
    made when they are first asked for.
    """
    if lent:
        file = lent.pop()
    else:
        file, found = await asyncio.to_thread(_opened, path)
        if found != size:
            file.close()
            raise ValueError(f"the file is {found} bytes, not the {size} it states")
    try:
        while data := await asyncio.to_thread(file.read, _READ_BYTES):
            yield data
    finally:
        file.close()
