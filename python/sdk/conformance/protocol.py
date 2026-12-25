"""The driver protocol of `protocol/conformance/sdk`, as a program speaks it.

A driver is a process. The suite writes one JSON object to its stdin per line
and reads one from its stdout per line. This is the part every driver shares:
it says it is ready, runs the operations it is asked for side by side, answers
each once, and when its stdin ends disposes of what it holds and exits 0. An
operation it has no way to perform is answered `unsupported` at once, before
the next is read.
"""

import asyncio
import os
import sys
from collections.abc import Awaitable, Callable, Collection, Generator, Mapping
from contextlib import contextmanager
from dataclasses import dataclass, fields
from typing import Final, final

from opentelemetry import trace as otel_trace
from pydantic import JsonValue, TypeAdapter, ValidationError

from xynolog import telemetry
from xynolog.errors import (
    BusRequestError,
    IdentityUnverifiableError,
    JobError,
    SessionError,
    SignInError,
    SpanRefusedError,
    TransportError,
    UnknownKbError,
    XynologError,
)
from xynolog.identifiers import InvalidIdentifier
from xynolog.model import json_text, json_value, stated
from xynolog.required import fault_of
from xynolog.timing import ClientTiming, TransportTiming
from xynolog.types import (
    ConformanceDriverLine,
    ConformanceDriverLineAbandoned,
    ConformanceDriverLineFailed,
    ConformanceDriverLineMisuse,
    ConformanceDriverLineOk,
    ConformanceDriverLineReady,
    ConformanceDriverLineUnsupported,
    ConformanceFailure,
    HttpStatus,
    Instrument,
    TraceCarrier,
)

__all__ = [
    "CLIENT_ROWS",
    "DRIVER_TRACER",
    "TRANSPORT_ROWS",
    "Arguments",
    "Misuse",
    "Operation",
    "client_timing",
    "continued",
    "count",
    "exporting",
    "failure",
    "flag",
    "identifier",
    "instrument_of",
    "object_of",
    "optional_text",
    "say",
    "serve",
    "text",
    "texts",
    "timing_of",
    "transport_timing",
]

type Arguments = Mapping[str, JsonValue]


class Misuse(Exception):
    """The suite sent something this driver cannot act on: the suite's mistake, never the SDK's."""


@final
@dataclass(frozen=True, slots=True)
class Operation:
    """One operation a driver performs."""

    perform: Callable[[int, Arguments], Awaitable[JsonValue]]
    """Given the operation's id and its arguments, what it answers with."""
    in_turn: bool = False
    """It settles before the next operation is read: what follows it finds it done."""
    abandonable: bool = False
    """Its caller can abandon it, and it then settles as `abandoned`."""


_LINE: Final = TypeAdapter[dict[str, JsonValue]](dict[str, JsonValue])
_INSTRUMENT: Final = TypeAdapter[list[Instrument]](list[Instrument])


def say(line: ConformanceDriverLine) -> None:
    """Write one line of the protocol: what it was given, and nothing it was not."""
    sys.stdout.write(json_text(line.model_dump(mode="json", exclude_unset=True)) + "\n")
    sys.stdout.flush()


def text(args: Arguments, name: str) -> str:
    """The argument `name`, which is text."""
    value = args.get(name)
    if not isinstance(value, str):
        raise Misuse(f"{name} must be a string")
    return value


def identifier[I](args: Arguments, name: str, kind: Callable[[str], I]) -> I:
    """The argument `name`, which is an id of `kind`."""
    try:
        return kind(text(args, name))
    except InvalidIdentifier as error:
        raise Misuse(f"{name}: {error}") from error


def optional_text(args: Arguments, name: str) -> str | None:
    """The argument `name`, which is text when it is given."""
    return None if args.get(name) is None else text(args, name)


def flag(args: Arguments, name: str) -> bool:
    """The argument `name`, which is true or false, and false when it is not given."""
    value = args.get(name, False)
    if not isinstance(value, bool):
        raise Misuse(f"{name} must be true or false")
    return value


DRIVER_TRACER: Final = otel_trace.get_tracer("xynolog-conformance-driver")


@contextmanager
def continued(args: Arguments, name: str) -> Generator[None]:
    """Where an operation given `continuing`, a W3C traceparent, is made, as code serving something else makes it:
    in a span of the driver's own, `name`, whose parent is that trace context."""
    with telemetry.continuing(TraceCarrier(traceparent=text(args, "continuing"))), DRIVER_TRACER.start_as_current_span(name):
        yield


def count(args: Arguments, name: str) -> int:
    """The argument `name`, which is a whole number."""
    value = args.get(name)
    if isinstance(value, bool) or not isinstance(value, int):
        raise Misuse(f"{name} must be a number")
    return value


def object_of(args: Arguments, name: str) -> Arguments:
    """The argument `name`, which is an object."""
    value = args.get(name)
    if not isinstance(value, dict):
        raise Misuse(f"{name} must be an object")
    return value


def texts(args: Arguments, name: str) -> list[str]:
    """The argument `name`, which is a list of text."""
    value = args.get(name)
    if not isinstance(value, list):
        raise Misuse(f"{name} must be a list of strings")
    found: list[str] = []
    for item in value:
        if not isinstance(item, str):
            raise Misuse(f"{name} must be a list of strings")
        found.append(item)
    return found


def instrument_of(args: Arguments) -> list[Instrument] | None:
    """What a case says an act was done with, its `instrument`, when it says anything of it."""
    if "instrument" not in args:
        return None
    try:
        return _INSTRUMENT.validate_python(args["instrument"])
    except ValidationError as error:
        raise Misuse(f"instrument: {error}") from error


def _row(member: str) -> str:
    """A timing record's member as `protocol/specs/src/client/timing.json` names its row: `linger_ms` is `lingerMs`."""
    first, *rest = member.split("_")
    return first + "".join(word.capitalize() for word in rest)


CLIENT_ROWS: Final = {_row(member.name): member.name for member in fields(ClientTiming)}
"""Each row `ClientTiming` holds, and its member there."""

TRANSPORT_ROWS: Final = {_row(member.name): member.name for member in fields(TransportTiming)}
"""Each row `TransportTiming` holds, and its member there."""

_CLIENT_TIMING: Final = TypeAdapter(ClientTiming)
_TRANSPORT_TIMING: Final = TypeAdapter(TransportTiming)


def timing_of(args: Arguments, *held: Collection[str]) -> Arguments:
    """A case's `timing`, empty when it states none. A row it names that none of `held` holds is a misuse."""
    timed: Arguments = object_of(args, "timing") if "timing" in args else {}
    for name in timed:
        if not any(name in rows for rows in held):
            raise Misuse(f"this driver cannot override {name}")
    return timed


def _timing[T](record: TypeAdapter[T], rows: Mapping[str, str], stated: Arguments) -> T:
    named = {member: stated[row] for row, member in rows.items() if row in stated}
    try:
        return record.validate_json(_LINE.dump_json(named), strict=True)
    except ValidationError as error:
        raise Misuse(f"timing: {error}") from error


def client_timing(stated: Arguments) -> ClientTiming:
    """The client's timing for a case: the table's, but for each of its rows the case's `timing` states."""
    return _timing(_CLIENT_TIMING, CLIENT_ROWS, stated)


def transport_timing(stated: Arguments) -> TransportTiming:
    """The transport's timing for a case: the table's, but for each of its rows the case's `timing` states."""
    return _timing(_TRANSPORT_TIMING, TRANSPORT_ROWS, stated)


def failure(error: BaseException) -> ConformanceFailure:
    """A failure as the protocol carries it: the SDK's code, a server's status, and a job failure's class, each where there is one."""
    detail = f"{type(error).__name__}: {error}"
    if not isinstance(error, XynologError):
        return ConformanceFailure(detail=detail)
    code: str | None
    match error:
        case (
            TransportError()
            | BusRequestError()
            | JobError()
            | SignInError()
            | SessionError()
            | IdentityUnverifiableError()
            | SpanRefusedError()
        ):
            code = error.code
        case UnknownKbError():
            # A caller's mistake carries no code.
            code = None
        case _:
            raise AssertionError(f"{type(error).__name__} is an error this driver does not know whether to read a code of")
    failure_class = error.failure_class if isinstance(error, JobError) else None
    return stated(ConformanceFailure(code=code, status=_status(error.status), failure_class=failure_class, detail=detail))


def _status(status: int | None) -> HttpStatus | None:
    """A server's status, as its own schema reads one; none where it reads none."""
    return None if status is None or fault_of(HttpStatus, status) is not None else HttpStatus(status)


def exporting() -> Callable[[], None] | None:
    """Export telemetry over OTLP/HTTP when the suite says where. Returns what sends the last of it.

    With no `OTEL_EXPORTER_OTLP_ENDPOINT` no tracer is installed, and a frame
    sent in no trace is delivered in none. The tracer's sampler is the one
    `OTEL_TRACES_SAMPLER` names, which OpenTelemetry's `TracerProvider` reads
    when it is given none: under `always_off` no span is exported, and the
    metrics are.
    """
    if "OTEL_EXPORTER_OTLP_ENDPOINT" not in os.environ:
        return None
    # Taken only by a driver that exports, and only then: it is most of a second to load.
    from opentelemetry import metrics, trace
    from opentelemetry.exporter.otlp.proto.http.metric_exporter import OTLPMetricExporter
    from opentelemetry.exporter.otlp.proto.http.trace_exporter import OTLPSpanExporter
    from opentelemetry.sdk.metrics import MeterProvider
    from opentelemetry.sdk.metrics.export import PeriodicExportingMetricReader
    from opentelemetry.sdk.resources import Resource
    from opentelemetry.sdk.trace import TracerProvider
    from opentelemetry.sdk.trace.export import BatchSpanProcessor

    resource = Resource.create({"service.name": "xynolog-conformance-driver"})
    spans = TracerProvider(resource=resource)
    spans.add_span_processor(BatchSpanProcessor(OTLPSpanExporter()))
    meters = MeterProvider(resource=resource, metric_readers=[PeriodicExportingMetricReader(OTLPMetricExporter())])
    trace.set_tracer_provider(spans)
    metrics.set_meter_provider(meters)

    def flush() -> None:
        spans.shutdown()
        meters.shutdown()

    return flush


@final
class _Serving:
    """The operations a driver is running, each answered once."""

    def __init__(self, operations: Mapping[str, Operation]) -> None:
        self._operations = operations
        self._unsettled: dict[int, asyncio.Task[None]] = {}
        self._abandoned: set[int] = set()

    async def _settle(self, asked: int, operation: Operation, args: Arguments) -> None:
        try:
            value = await operation.perform(asked, args)
        except Misuse as misuse:
            say(ConformanceDriverLineMisuse(id=asked, misuse=str(misuse)))
        except asyncio.CancelledError:
            if asked not in self._abandoned:
                raise
            say(ConformanceDriverLineAbandoned(id=asked, abandoned=True))
        except Exception as error:
            # Whatever the SDK raised is what the suite judges: under its code when it has one.
            say(ConformanceDriverLineFailed(id=asked, error=failure(error)))
        else:
            say(ConformanceDriverLineOk(id=asked, ok=value))

    def _abandon(self, asked: int, args: Arguments) -> None:
        try:
            abandoned = count(args, "request")
            running = self._unsettled.get(abandoned)
            if running is None or running.done():
                raise Misuse("no such request is unsettled")
        except Misuse as misuse:
            say(ConformanceDriverLineMisuse(id=asked, misuse=str(misuse)))
            return
        self._abandoned.add(abandoned)
        running.cancel()
        say(ConformanceDriverLineOk(id=asked, ok=None))

    async def line(self, running: asyncio.TaskGroup, line: bytes) -> None:
        """Act on one line of the suite's."""
        try:
            said = json_value(line)
        except ValueError as error:
            print(f"a line that is not an operation: {error}", file=sys.stderr)
            return
        if not isinstance(said, dict):
            print(f"a line that is not an operation: {line!r}", file=sys.stderr)
            return
        asked, op = said.get("id"), said.get("op")
        if isinstance(asked, bool) or not isinstance(asked, int) or not isinstance(op, str):
            print(f"a line that is not an operation: {line!r}", file=sys.stderr)
            return
        args = {name: value for name, value in said.items() if name not in ("id", "op")}
        if op == "abandon" and any(operation.abandonable for operation in self._operations.values()):
            self._abandon(asked, args)
            return
        operation = self._operations.get(op)
        if operation is None:
            say(ConformanceDriverLineUnsupported(id=asked, unsupported=True))
        elif operation.in_turn:
            await self._settle(asked, operation, args)
        else:
            self._unsettled[asked] = running.create_task(self._settle(asked, operation, args))

    def end(self) -> None:
        """The suite has no more to ask: what is still running is left, and reports nothing."""
        for running in self._unsettled.values():
            running.cancel()


async def serve(operations: Mapping[str, Operation], dispose: Callable[[], Awaitable[None]]) -> int:
    """Answer the suite until its stdin ends, then `dispose`. Returns the process's exit status."""
    serving = _Serving(operations)
    say(ConformanceDriverLineReady(ready=True))
    async with asyncio.TaskGroup() as running:
        # Read on a thread: a pipe, a file and a terminal are all read alike.
        while line := await asyncio.to_thread(sys.stdin.buffer.readline):
            await serving.line(running, line)
        serving.end()
    await dispose()
    return 0
