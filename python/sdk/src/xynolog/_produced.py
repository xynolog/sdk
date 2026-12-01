"""An upload's source as the SDK reads it: produced bytes as they are, and a file the host holds as produced bytes of its size.

A held file is read a piece at a time, each read in a thread of its own: it
is never held whole, and the loop never waits on the disk.

A source that cannot be opened or read, or that gives other than the length
it states, is `SourceFailed`, whatever it raised; the upload it was given to
ends `unsent`. Every content transport reads a source so, the HTTP one and the
in-memory double alike.
"""

import asyncio
import os
from collections.abc import AsyncGenerator
from typing import Final, final

from xynolog.errors import TransportError
from xynolog.types import ByteSource, ByteStream, ProducedBytes

__all__ = ["SourceFailed", "opening", "produced", "read", "unsent"]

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


async def produced(source: ByteSource) -> ProducedBytes:
    """`source` as bytes the SDK opens. A held file's length is the size of the file opened now; each opening reads it afresh.

    Each opening reads it from its first byte. One upload has one length:
    the size the file has as it begins. A file that cannot be opened fails
    here, a directory among them. An opening that finds the file another
    size fails before it gives a byte, and one that then reads other than
    that size gives other than the length it states, as any source can.
    """
    if isinstance(source, ProducedBytes):
        return source
    try:
        size = await asyncio.to_thread(_size_of, source)
    except Exception as error:
        raise SourceFailed(f"could not be opened: {error!r}", error) from error
    return ProducedBytes(open=lambda: _held(source, size), length=size)


def _size_of(path: os.PathLike[str]) -> int:
    """The size of the file at `path`, read from the file opened, and closed again."""
    with open(path, "rb") as file:
        return os.fstat(file.fileno()).st_size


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
        except Exception as error:
            raise SourceFailed(f"failed after {given} bytes: {error!r}", error) from error
        if source.length is not None and given + len(data) > source.length:
            raise SourceFailed(f"gave more bytes than the {source.length} it states", None)
        given += len(data)
        yield data
    if source.length is not None and given < source.length:
        raise SourceFailed(f"gave {given} bytes of the {source.length} it states", None)


async def _held(path: os.PathLike[str], size: int) -> AsyncGenerator[bytes]:
    """The bytes of the file at `path`, which is `size` bytes: opened when they are first asked for, and closed however the reading ends."""
    file = await asyncio.to_thread(open, path, "rb")
    try:
        found = (await asyncio.to_thread(os.fstat, file.fileno())).st_size
        if found != size:
            raise ValueError(f"the file is {found} bytes, not the {size} it states")
        while data := await asyncio.to_thread(file.read, _READ_BYTES):
            yield data
    finally:
        file.close()
