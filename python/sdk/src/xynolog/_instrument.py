"""What an act was done with, as a message that says it carries it."""

from collections.abc import Sequence

from xynolog.model import stated
from xynolog.types import Instrument

__all__ = ["carried"]


def carried(instrument: Sequence[Instrument] | None) -> list[Instrument] | None:
    """`instrument` as it was given, or nothing where none was.

    An empty list is given: the knowledge base refuses it, in its own words.
    An option of a thing given as `None` is an option not given.
    """
    return None if instrument is None else [stated(thing) for thing in instrument]
