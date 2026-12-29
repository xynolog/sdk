"""What the surface test's calls (surface_calls.py, generated) read a case's arguments with.

Each argument is read as its parameter's type, by a pydantic adapter; one
whose type is never JSON, by a reader here of the name the calls give it.
"""

from collections.abc import Awaitable, Mapping
from typing import Final, Protocol, final

from json_values import JsonObject
from pydantic import JsonValue, TypeAdapter
from pydantic.alias_generators import to_snake

from xynolog.bus import Typed
from xynolog.cached import Cached
from xynolog.claims import Worker
from xynolog.client import XynologClient
from xynolog.model import WireModel, written
from xynolog.testing import FaultyTransport
from xynolog.transport import byte_source_of
from xynolog.types import (
    FrameRefusal,
    JobWorker,
    PutAnchoredTextRequest,
    PutBinaryRequest,
    PutGivenTextRequest,
    PutMessageRequest,
    PutRepresentationRequest,
)

type Client = XynologClient[FaultyTransport]
type Args = Mapping[str, JsonValue]


class Reads[T](Protocol):
    """What reads a value of type `T` from what a case states."""

    def validate_python(self, value: object, /) -> T: ...


_STATED: Final = TypeAdapter[dict[str, JsonValue]](dict[str, JsonValue])
_STATED_FILES: Final = TypeAdapter[list[JsonValue]](list[JsonValue])


@final
class _Uploads[T]:
    """Reads an upload a case states: each `file` the text of its bytes, held whole, and each other member by its name on the wire."""

    def __init__(self, reads: TypeAdapter[T]) -> None:
        self._reads: Final = reads

    def validate_python(self, value: object, /) -> T:
        stated: dict[str, object] = {to_snake(name): member for name, member in _STATED.validate_python(value).items()}
        file = stated["file"]
        assert isinstance(file, str), f"an upload's file is the text of its bytes, not {file!r}"
        stated["file"] = byte_source_of(file.encode())
        if "representations" in stated:
            stated["representations"] = [
                PUT_REPRESENTATION_REQUEST.validate_python(further) for further in _STATED_FILES.validate_python(stated["representations"])
            ]
        return self._reads.validate_python(stated)


PUT_REPRESENTATION_REQUEST: Final[Reads[PutRepresentationRequest]] = _Uploads(
    TypeAdapter[PutRepresentationRequest](PutRepresentationRequest)
)
PUT_ANCHORED_TEXT_REQUEST: Final[Reads[PutAnchoredTextRequest]] = _Uploads(TypeAdapter[PutAnchoredTextRequest](PutAnchoredTextRequest))
PUT_BINARY_REQUEST: Final[Reads[PutBinaryRequest]] = _Uploads(TypeAdapter[PutBinaryRequest](PutBinaryRequest))
PUT_MESSAGE_REQUEST: Final[Reads[PutMessageRequest]] = _Uploads(TypeAdapter[PutMessageRequest](PutMessageRequest))
PUT_GIVEN_TEXT_REQUEST: Final[Reads[PutGivenTextRequest]] = _Uploads(TypeAdapter[PutGivenTextRequest](PutGivenTextRequest))


def given[T](args: Args, name: str, reads: Reads[T]) -> T:
    """The argument `name` the case must state, read as its type."""
    assert name in args, f"the case states no {name}"
    return reads.validate_python(args[name])


def maybe[T](args: Args, name: str, reads: Reads[T]) -> T | None:
    """The argument `name` read as its type, or None when the case leaves it out."""
    return reads.validate_python(args[name]) if name in args else None


def member[T](args: Args, parameter: str, name: str, reads: Reads[T]) -> T | None:
    """The member `name` of the object the case states for `parameter`, or None when it leaves either out."""
    stated = args.get(parameter, {})
    assert isinstance(stated, dict), f"{parameter} is not an object"
    return reads.validate_python(stated[name]) if name in stated else None


def worker(args: Args, name: str, reads: Reads[JobWorker]) -> Worker:
    """A program's worker, made from what the case states of the one named `name`: its client lists it by an id of its own making."""
    stated = given(args, name, reads)
    return Worker(stated.accepts, stated.engine, stated.limits)


def fresh[T](query: Cached[T]) -> Awaitable[T]:
    """A query's value now, from the service."""
    return query.fresh()


async def first_payload[P: WireModel](events: Typed[P]) -> JsonObject:
    """The payload of the next event, as the wire would carry it. A refusal of it fails the case."""
    heard = await anext(events)
    if isinstance(heard, FrameRefusal):
        raise AssertionError(f"a payload on {heard.channel} was refused: its `{heard.member}` {heard.reason}")
    return written(heard.payload)
