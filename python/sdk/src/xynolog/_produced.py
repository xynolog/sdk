"""An upload's source as the SDK reads it: produced bytes as they are, and a file the host holds as produced bytes of its size.

A held file is read a piece at a time, each read in a thread of its own: it
is never held whole, and the loop never waits on the disk.
"""

import asyncio
import os
from collections.abc import AsyncGenerator
from typing import Final

from xynolog.types import ByteSource, ProducedBytes

__all__ = ["produced"]

# How much of a held file one read takes.
_READ_BYTES: Final = 64 * 1024


async def produced(source: ByteSource) -> ProducedBytes:
    """`source` as bytes the SDK opens. A held file's length is its size now, and each opening reads it afresh, from its first byte.

    One upload has one length: the size the file has as it begins. A file
    that cannot be found raises here. An opening that finds the file another
    size fails before it gives a byte, and one that then reads other than
    that size gives other than the length it states, as any source can.
    """
    if isinstance(source, ProducedBytes):
        return source
    size = (await asyncio.to_thread(os.stat, source)).st_size
    return ProducedBytes(open=lambda: _read(source, size), length=size)


async def _read(path: os.PathLike[str], size: int) -> AsyncGenerator[bytes]:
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
