"""The bus log: with `XYNOLOG_BUS_LOG` set, a line on stderr for each frame a transport sends or receives, each read and each upload.

    [bus EMIT] mark:create-request scope=res-1 cid=a89a670a trace=8f3ca4ed {"resourceId":"res-1"}

Every Xynolog SDK writes it, in one form, so that the lines of several
processes read as one timeline (`protocol/contract/EVENT-BUS.md` § Wire format).
A line is what was sent or asked for, written when it is, in the form
Protocol's `service-telemetry/log-lines.json` `bus` states: its head, the op
and the frame's channel, or `content` for a read or an upload; then each of
its parts, in the table's order and as many of its characters as the table
shows, where there is one: the resource's scope, the correlation id, and the
id of the trace what it says travels in; and the payload, as JSON. It goes
to stderr: a program's stdout is its own.

Set is any value that is not empty. The variable is read once, when the
first line would be written, and it is the one environment variable this
package reads.

No line holds a credential. The value of a member whose whole name is one a
credential goes by (`token`, which is what the spec names the token a
resource is cloned by, and the rest of `CREDENTIALS`) is not written,
wherever in a payload it is: `[withheld]` is written in its place, as every
bus log writes it (`protocol/specs/src/bus/log-cases.json`).
"""

import json
import os
import sys
from collections.abc import Mapping
from functools import cache
from typing import Final, assert_never

from pydantic import JsonValue

from xynolog._bus_log_credentials import CREDENTIALS
from xynolog._bus_log_line import BUS_PARTS, BusPart
from xynolog.identifiers import ResourceId
from xynolog.service_environment import XYNOLOG_BUS_LOG
from xynolog.service_tables import SERVICE_TELEMETRY_LOG_LINES
from xynolog.types import ServiceTelemetryLogLinesBusOpsItem, ServiceTelemetryLogLinesBusPartsItem, TraceCarrier

_BUS: Final = SERVICE_TELEMETRY_LOG_LINES.bus

_WITHHELD: Final = "[withheld]"
"""What a line says in place of a credential."""


def _placeholder(part: BusPart) -> str:
    return f"{{{part}}}"


def _part_of(row: ServiceTelemetryLogLinesBusPartsItem) -> BusPart:
    """The one part whose placeholder a row of the table's `parts` holds."""
    held: list[BusPart] = [part for part in BUS_PARTS if _placeholder(part) in row.text]
    (part,) = held
    return part


_PARTS: Final[tuple[tuple[BusPart, ServiceTelemetryLogLinesBusPartsItem], ...]] = tuple((_part_of(row), row) for row in _BUS.parts)
"""Each row of the table's `parts`, in its order, with the part it shows."""


@cache
def enabled() -> bool:
    """Whether the bus log is written: what the process's environment said when this was first asked."""
    return bool(os.environ.get(XYNOLOG_BUS_LOG))


def _shown(value: JsonValue) -> JsonValue:
    """A payload as a line shows it: as it is, less the value of each credential."""
    if isinstance(value, dict):
        return {name: _WITHHELD if name in CREDENTIALS else _shown(member) for name, member in value.items()}
    if isinstance(value, list):
        return [_shown(item) for item in value]
    return value


def _head(op: ServiceTelemetryLogLinesBusOpsItem, channel: str) -> str:
    """The table's `line`, of `op` on `channel`."""
    return _BUS.line.replace("{op}", op).replace("{channel}", channel)


def _value(part: BusPart, scope: ResourceId | None, correlation_id: str | None, trace: TraceCarrier | None) -> str | None:
    """What `part` shows of a line, in full: none where there is none."""
    match part:
        case "scope":
            return scope
        case "correlationId":
            return correlation_id
        case "traceId":
            # A trace context's second field is the trace's id.
            return None if trace is None else trace.traceparent.split("-")[1]
        case _:
            assert_never(part)


def bus_lingered(channel: str) -> None:
    """Write the `LINGER` line of a frame on `channel` that a retired connection delivered: its head, and the table's `lingerNote`."""
    if enabled():
        print(f"{_head('LINGER', channel)} {_BUS.linger_note}", file=sys.stderr, flush=True)


def bus_log(
    op: ServiceTelemetryLogLinesBusOpsItem,
    channel: str,
    payload: Mapping[str, JsonValue],
    *,
    scope: ResourceId | None,
    correlation_id: str | None,
    trace: TraceCarrier | None,
) -> None:
    """Write the line of one frame sent or received, or of one read or upload of content.

    `trace` is the one it travels in: for what is sent, the trace its request is
    sent with; for a frame received, the trace it is delivered in.
    """
    if not enabled():
        return
    said = _head(op, channel)
    for part, row in _PARTS:
        value = _value(part, scope, correlation_id, trace)
        if value:
            # A row with no `characters` shows all of it.
            said += row.text.replace(_placeholder(part), value[: row.characters])
    print(f"{said} {json.dumps(_shown(dict(payload)), ensure_ascii=False, separators=(',', ':'))}", file=sys.stderr, flush=True)
