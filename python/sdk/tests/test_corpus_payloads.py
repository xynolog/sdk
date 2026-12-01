"""A client hands on what it was sent: every payload Protocol's conformance corpora state, read and written back, is the JSON it was.

Each payload is read as its channel's. The corpora are `protocol/conformance/sdk/wire`, `sdk/live` and
`worker/cases`, and every case of them is a `ConformanceCase`. A frame's
payload is read as a typed read of its channel reads a frame
(`xynolog.bus.heard`); a recorded event's payload, which a `record` step hands
the backend to record, as the event's own payload, which its channel names
(`event_payload`), as the channel reads it out of a stored event. What a
payload states is resolved as the suite resolves it
(`protocol/conformance/sdk/README.md`, Values): `$var` is a value the suite
binds before a case begins or a `let` step binds, and `$join` the text its
parts make. A payload that captures what only a run tells (an unbound `$var`,
or `_`) states nothing to compare, and is passed over. So is a frame a `carry`
step writes: the gateway never sends it, it is written for a client to refuse,
and its case holds the refusal. A member that a gateway stamps (its name
begins with `_`) and the payload's type does not declare is left out as it is
read.
"""

import contextlib
import json
from collections.abc import Iterator, Mapping
from dataclasses import dataclass
from pathlib import Path
from typing import Final

from pydantic import JsonValue, ValidationError
from spec import CONFORMANCE, JsonObject, read

from xynolog.bus import heard
from xynolog.channel import AnyChannel, Channel, RecordedChannel, ScopedChannel
from xynolog.channels import CHANNELS
from xynolog.model import written
from xynolog.required import decoded_as, said
from xynolog.transport import Frame
from xynolog.types import ConformanceCase, Fault, FrameRefusal

CORPORA: Final = tuple(CONFORMANCE / corpus for corpus in ("sdk/wire", "sdk/live", "worker/cases"))

BOUND: Final[Mapping[str, JsonValue]] = {
    **{name: name for name in ("r1", "r2", "r3", "a1", "a2")},
    **{name: f"did:web:example.org:users:{name}" for name in ("client", "participant")},
}
"""The values the suite binds before every case begins."""


@dataclass(frozen=True, slots=True)
class Refused:
    """A payload a client refuses."""


@dataclass(frozen=True, slots=True)
class ReadWithout:
    """A payload a client reads, and writes back without the members at `paths`: a code it does not recognize, which a reader leaves out."""

    paths: tuple[str, ...]


@dataclass(frozen=True, slots=True)
class TurnedAway:
    """A payload the corpus states to see a client turn it away, in the file it is in, as it is read, with why."""

    file: str
    payload: JsonObject
    read: Refused | ReadWithout
    why: str


TURNED_AWAY: Final = (
    TurnedAway(
        "failure-codes.json",
        {"message": "a code from the future", "code": "not-invented-yet"},
        ReadWithout(("$.code",)),
        "a failure's code no client knows: the request is rejected (errors/codes.json, busRequest's unrecognizedFailure), "
        "and the failure is its channel's",
    ),
    TurnedAway(
        "failure-codes.json", {"code": "not-found"}, Refused(), "a failure with no words, which the case expects every client to refuse"
    ),
    TurnedAway(
        "malformed-reply.json",
        {"response": {"status": "running", "params": {"resourceId": "r1"}}},
        Refused(),
        "a reply missing what its schema requires, which the case expects a client to refuse",
    ),
)
"""Each payload the corpus states to see a client turn it away: each must be found, and be read as it says."""


class OnlyARunTells(Exception):
    """A payload captures what only a run tells: an unbound `$var`, or `_`."""


def shown(value: JsonValue) -> str:
    """`value` as JSON, its objects' members in order of their names."""
    return json.dumps(value, sort_keys=True)


def same(value: JsonValue, other: JsonValue) -> bool:
    """Whether `value` and `other` are one JSON value: a number is its value, however it is written, and no boolean is a number."""
    match value, other:
        case dict(), dict():
            return value.keys() == other.keys() and all(same(member, other[name]) for name, member in value.items())
        case list(), list():
            return len(value) == len(other) and all(same(item, written_) for item, written_ in zip(value, other, strict=True))
        case bool(), _:
            return other is value
        case int() | float(), int() | float() if not isinstance(other, bool):
            return value == other
        case _:
            return type(value) is type(other) and value == other


def resolved(value: JsonValue, names: Mapping[str, JsonValue]) -> JsonValue:
    """`value` with what it states resolved by `names`. Raises `OnlyARunTells` where part of it is known only to a run."""
    match value:
        case {"$var": str(name)}:
            if name not in names:
                raise OnlyARunTells(name)
            return names[name]
        case {"$var": _}:
            raise AssertionError(f"a $var names no value: {shown(value)}")
        case {"$join": list(parts)}:
            joined = ""
            for part in parts:
                match resolved(part, names):
                    case bool() as flag:
                        raise AssertionError(f"a $join joins a boolean: {flag}")
                    case str() | int() as text:
                        joined += str(text)
                    case other:
                        raise AssertionError(f"a $join joins what is no text: {shown(other)}")
            return joined
        case {"$join": _}:
            raise AssertionError(f"a $join joins no list: {shown(value)}")
        case dict():
            return {name: resolved(member, names) for name, member in value.items()}
        case list():
            return [resolved(item, names) for item in value]
        case "_":
            raise OnlyARunTells("_")
        case _:
            return value


def frames(case: JsonValue) -> Iterator[tuple[str, JsonValue]]:
    """Every frame `case` states that a run does not alone tell, each its channel and its payload as resolved, in the case's order.

    A name a `let` step binds holds from that step on.
    """
    names: dict[str, JsonValue] = dict(BOUND)

    def walk(value: JsonValue) -> Iterator[tuple[str, JsonValue]]:
        match value:
            case {"backend": "carry"}:
                return
            case dict():
                if isinstance(bindings := value.get("let"), dict):
                    for name, bound in bindings.items():
                        with contextlib.suppress(OnlyARunTells):
                            names[name] = resolved(bound, names)
                match value:
                    case {"channel": str(channel), "payload": payload}:
                        with contextlib.suppress(OnlyARunTells):
                            yield channel, resolved(payload, names)
                    case _:
                        pass
                for member in value.values():
                    yield from walk(member)
            case list():
                for item in value:
                    yield from walk(item)
            case _:
                return

    return walk(case)


def left_out(path: str, read_: JsonValue, back: JsonValue) -> list[str]:
    """The paths of the members of `read_` that `back` leaves out."""
    match read_, back:
        case dict(), dict():
            return [
                found
                for name, member in read_.items()
                for found in ([f"{path}.{name}"] if name not in back else left_out(f"{path}.{name}", member, back[name]))
            ]
        case list(), list() if len(read_) == len(back):
            return [
                found
                for index, (item, written_) in enumerate(zip(read_, back, strict=True))
                for found in left_out(f"{path}[{index}]", item, written_)
            ]
        case _:
            return []


def without(value: JsonValue, back: JsonValue) -> JsonValue:
    """`value` without the members `back` leaves out."""
    match value, back:
        case dict(), dict():
            return {name: without(member, back[name]) for name, member in value.items() if name in back}
        case list(), list() if len(value) == len(back):
            return [without(item, written_) for item, written_ in zip(value, back, strict=True)]
        case _:
            return value


def is_recorded(channel: AnyChannel) -> bool:
    """Whether `channel` carries events of the record, whose own payload a `record` step states."""
    return isinstance(channel, RecordedChannel | ScopedChannel)


def read_back(channel: AnyChannel, payload: JsonObject) -> JsonValue | str:
    """`payload` as `channel` reads it and writes it back, or why it is not read."""
    match channel:
        case RecordedChannel() | ScopedChannel():
            event = channel.event_payload
            read_ = decoded_as(event, payload, event.model_validate)
            return said(read_) if isinstance(read_, Fault) else written(read_)
        case Channel():
            match heard(channel, Frame(channel=channel.name, payload=payload)):
                case FrameRefusal() as refusal:
                    return said(Fault(member=refusal.member, reason=refusal.reason))
                case delivered:
                    return written(delivered.payload)
        case _:
            raise AssertionError(f"{channel.name} is no channel this walk reads")


def corpus() -> list[tuple[Path, JsonObject]]:
    """Every case of the corpora, each with its file."""
    return [(file, read(file)) for directory in CORPORA for file in sorted(directory.rglob("*.json"))]


def test_every_case_is_a_conformance_case() -> None:
    cases = corpus()
    assert cases, "the corpora state no case"
    refused: list[str] = []
    for file, case in cases:
        try:
            ConformanceCase.model_validate(case)
        except ValidationError as error:
            refused.append(f"{file.relative_to(CONFORMANCE)}: {error}")
    assert refused == []


def test_every_payload_is_written_back_as_it_was_read() -> None:
    failed: list[str] = []
    found: set[str] = set()
    held = 0
    recorded = 0
    for file, case in corpus():
        for name, payload in frames(case):
            where = f"{file.relative_to(CONFORMANCE)} {name}"
            channel = CHANNELS.get(name)
            if channel is None:
                failed.append(f"{where}: no channel of the registry")
                continue
            if not isinstance(payload, dict):
                failed.append(f"{where}: {shown(payload)} is no object")
                continue
            said_ = next((said_ for said_ in TURNED_AWAY if said_.file == file.name and shown(said_.payload) == shown(payload)), None)
            back = read_back(channel, payload)
            if said_ is None:
                if isinstance(back, str):
                    failed.append(f"{where}: {shown(payload)} was not read: {back}")
                    continue
                held += 1
                recorded += is_recorded(channel)
                lost = [path for path in left_out("$", payload, back) if not path.rsplit(".", 1)[-1].startswith("_")]
                if lost:
                    failed.append(f"{where}: {shown(payload)} lost {', '.join(lost)}, written back as {shown(back)}")
                elif not same(without(payload, back), back):
                    failed.append(f"{where}: {shown(payload)} was written back as {shown(back)}")
                continue
            found.add(said_.why)
            match said_.read, back:
                case Refused(), str():
                    pass
                case Refused(), _:
                    failed.append(f"{where}: {shown(payload)} is said to be refused, and was read as {shown(back)}")
                case ReadWithout(paths=paths), str(why):
                    failed.append(f"{where}: {shown(payload)} is said to be read without {', '.join(paths)}, and was not read: {why}")
                case ReadWithout(paths=paths), _:
                    if tuple(left_out("$", payload, back)) != paths or not same(without(payload, back), back):
                        stated = f"{where}: {shown(payload)} is said to be read without {', '.join(paths)}"
                        failed.append(f"{stated}, and was written back as {shown(back)}")
    assert failed == []
    assert [said_.why for said_ in TURNED_AWAY if said_.why not in found] == [], "a payload said to be turned away is not in the corpora"
    assert held >= 150, f"the corpora gave {held} payloads: the walk is reading the wrong thing"
    assert recorded > 0, "the corpora gave no recorded event: the walk is reading the wrong thing"
