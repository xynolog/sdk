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
or `_`) states nothing to compare, and is passed over. So is one that holds a
`$number`, a number by the text it is written as: that text is a read or a
written text of `json/number-cases.json`, which `test_number_cases` holds. So
is a frame a `carry` step writes onto the stream as it is: one the gateway
never sends, such as one a client refuses or one whose payload's `_trace`
carries the trace it was sent in, which a gateway sends only when it exports. A member that a gateway stamps
(its name begins with `_`) and the payload's type does not declare is left out
as it is read.

A backend's `emit` may state that its payload is one a client turns away
(`turnedAway`, read off the step as `ConformanceStepBackend` reads it):
`refused`, which a client cannot read, or read without the members it names,
which hold no value a client recognizes. Every other payload is read whole.
"""

import contextlib
import json
from collections.abc import Iterator, Mapping
from pathlib import Path
from typing import Final

from pydantic import JsonValue, ValidationError
from spec import CONFORMANCE, JsonObject, read

from xynolog.bus import heard
from xynolog.channel import AnyChannel, Channel, RecordedChannel, ScopedChannel
from xynolog.channels import CHANNELS
from xynolog.model import json_text, written
from xynolog.required import decoded_as, said
from xynolog.transport import Frame
from xynolog.types import (
    ConformanceCase,
    ConformanceStepBackend,
    ConformanceStepBackendTurnedAwayObject,
    ConformanceStepBackendTurnedAwayRefused,
    Fault,
    FrameRefusal,
)

CORPORA: Final = tuple(CONFORMANCE / corpus for corpus in ("sdk/wire", "sdk/live", "worker/cases"))

BOUND: Final[Mapping[str, JsonValue]] = {
    **{name: name for name in ("r1", "r2", "r3", "a1", "a2")},
    **{name: f"did:web:example.org:users:{name}" for name in ("client", "participant")},
}
"""The values the suite binds before every case begins."""


class OnlyARunTells(Exception):
    """A payload captures what only a run tells: an unbound `$var`, or `_`."""


class WrittenByText(Exception):
    """A payload holds a `$number`: a number by the text it is written as, which its value does not say."""


def shown(value: JsonValue) -> str:
    """`value` as JSON, its objects' members in order of their names."""
    return json.dumps(value, sort_keys=True)


def same(value: JsonValue, other: JsonValue) -> bool:
    """Whether `other`, written back, is the JSON value `value` was read as.

    Each value that holds no other is compared as the wire writes it
    (`json_text`), so a number is the same where its text is. No boolean is
    a number.
    """
    match value, other:
        case dict(), dict():
            return value.keys() == other.keys() and all(same(member, other[name]) for name, member in value.items())
        case list(), list():
            return len(value) == len(other) and all(same(item, written_) for item, written_ in zip(value, other, strict=True))
        case _:
            return json_text(value) == json_text(other)


def resolved(value: JsonValue, names: Mapping[str, JsonValue]) -> JsonValue:
    """`value` with what it states resolved by `names`.

    Raises `OnlyARunTells` where part of it is known only to a run, and `WrittenByText` where it holds a `$number`.
    """
    match value:
        case {"$number": _}:
            raise WrittenByText(shown(value))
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


type TurnedAway = ConformanceStepBackendTurnedAwayRefused | ConformanceStepBackendTurnedAwayObject | None
"""How a payload is turned away, as a backend step states it: nothing for a payload a client reads whole."""


def frames(case: JsonValue) -> Iterator[tuple[str, JsonValue, TurnedAway]]:
    """Every frame `case` states that a run does not alone tell, in order: its channel, its payload as resolved, and how it is turned away.

    A name a `let` step binds holds from that step on.
    """
    names: dict[str, JsonValue] = dict(BOUND)

    def walk(value: JsonValue, turned_away: TurnedAway = None) -> Iterator[tuple[str, JsonValue, TurnedAway]]:
        match value:
            case {"backend": "carry"}:
                return
            case dict() if "backend" in value:
                step = ConformanceStepBackend.model_validate(value)
                for name, member in value.items():
                    # The step's marker is of the frame its `with` states, and of nothing within it.
                    yield from walk(member, step.turned_away if name == "with" else None)
            case dict():
                if isinstance(bindings := value.get("let"), dict):
                    for name, bound in bindings.items():
                        with contextlib.suppress(OnlyARunTells, WrittenByText):
                            names[name] = resolved(bound, names)
                match value:
                    case {"channel": str(channel), "payload": payload}:
                        with contextlib.suppress(OnlyARunTells, WrittenByText):
                            yield channel, resolved(payload, names), turned_away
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
    """The paths of the members of `read_` that `back` leaves out, each the names of the members it is within and its own joined by dots."""
    match read_, back:
        case dict(), dict():
            return [
                found
                for name, member in read_.items()
                for within in [f"{path}.{name}" if path else name]
                for found in ([within] if name not in back else left_out(within, member, back[name]))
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
    held = 0
    refused = 0
    read_without = 0
    recorded = 0
    for file, case in corpus():
        for name, payload, turned_away in frames(case):
            where = f"{file.relative_to(CONFORMANCE)} {name}"
            channel = CHANNELS.get(name)
            if channel is None:
                failed.append(f"{where}: no channel of the registry")
                continue
            if not isinstance(payload, dict):
                failed.append(f"{where}: {shown(payload)} is no object")
                continue
            back = read_back(channel, payload)
            match turned_away:
                case None:
                    if isinstance(back, str):
                        failed.append(f"{where}: {shown(payload)} was not read: {back}")
                        continue
                    held += 1
                    recorded += is_recorded(channel)
                    lost = [path for path in left_out("", payload, back) if not path.rsplit(".", 1)[-1].startswith("_")]
                    if lost:
                        failed.append(f"{where}: {shown(payload)} lost {', '.join(lost)}, written back as {shown(back)}")
                    elif not same(without(payload, back), back):
                        failed.append(f"{where}: {shown(payload)} was written back as {shown(back)}")
                case "refused":
                    refused += 1
                    if not isinstance(back, str):
                        failed.append(f"{where}: {shown(payload)} is said to be refused, and was read as {shown(back)}")
                case ConformanceStepBackendTurnedAwayObject(read_without=paths):
                    read_without += 1
                    if isinstance(back, str):
                        failed.append(f"{where}: {shown(payload)} is said to be read without {', '.join(paths)}, and was not read: {back}")
                    elif sorted(left_out("", payload, back)) != sorted(paths) or not same(without(payload, back), back):
                        stated = f"{where}: {shown(payload)} is said to be read without {', '.join(paths)}"
                        failed.append(f"{stated}, and was written back as {shown(back)}")
    assert failed == []
    assert refused > 0, "the corpora turned no payload away as refused: the walk is not reading `turnedAway`"
    assert read_without > 0, "the corpora turned no payload away as read without a member: the walk is not reading `turnedAway`"
    assert held >= 150, f"the corpora gave {held} payloads: the walk is reading the wrong thing"
    assert recorded > 0, "the corpora gave no recorded event: the walk is reading the wrong thing"
