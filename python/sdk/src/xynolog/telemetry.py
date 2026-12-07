"""What this SDK's transports tell OpenTelemetry (`protocol/specs/src/sdk-telemetry/telemetry.json`).

It takes OpenTelemetry's API and nothing more, so the tracer and the meter are
the application's: every call here does nothing until the process it runs in
installs a provider. What is told is the table's: a span for each frame sent
and each received, a span for each upload and each read, and a count of the
emits sent.

A trace is read and written as the wire carries one, W3C Trace Context's
`traceparent` and `tracestate`, whichever propagator the process installed, or
none. A request carries the trace it was made in. A frame brings the trace it
was sent under, and the span that marks its arrival continues that trace. One
sent under none is delivered in the trace its arrival began when the
installed tracer records that span, and in none otherwise. Work done
for a frame, or for a job a worker holds, is done `continuing` the trace it
brought. What a held job sends is sent `in_trace` of the job, wherever it is
sent from. What is nobody's to continue is done `untraced`, and begins a trace
of its own.
"""

import secrets
from collections.abc import Generator, Mapping
from contextlib import AbstractContextManager, contextmanager, nullcontext
from typing import Final, assert_never

from opentelemetry import metrics, trace
from opentelemetry.context import Context, attach, detach, get_current
from opentelemetry.trace import Span, SpanKind
from opentelemetry.trace.propagation.tracecontext import TraceContextTextMapPropagator

from xynolog.telemetry_table import (
    ATTR_BUS_CHANNEL,
    ATTR_BUS_SCOPE,
    ATTR_CONTENT_FORMAT,
    ATTR_CONTENT_SIZE_BYTES,
    ATTR_CONTENT_STREAM,
    ATTR_RESOURCE_ID,
    BUS_EMIT,
    BUS_RECV,
    CONTENT_GET,
    CONTENT_GET_ANCHORED_TEXT,
    CONTENT_GET_ANNOTATIONS,
    CONTENT_GET_GRAPH,
    CONTENT_PUT,
    XYNOLOG_BUS_SENT,
    SpanKindName,
    SpanRow,
)
from xynolog.types import TraceCarrier

__all__ = [
    "active",
    "begun",
    "continuing",
    "emitting",
    "getting",
    "getting_anchored_text",
    "getting_annotations",
    "getting_graph",
    "in_trace",
    "putting",
    "received",
    "trace_headers",
    "untraced",
]

_SCOPE: Final = "xynolog"
_TRACER: Final = trace.get_tracer(_SCOPE)
_SENT: Final = metrics.get_meter(_SCOPE).create_counter(XYNOLOG_BUS_SENT.name, description="Emits the client sent")
_CHANNEL: Final = "{channel}"
_W3C: Final = TraceContextTextMapPropagator()

# What an attribute of this SDK's telemetry is.
type _Attribute = str | bool | int


def _kind(name: SpanKindName) -> SpanKind:
    match name:
        case "client":
            return SpanKind.CLIENT
        case "consumer":
            return SpanKind.CONSUMER
        case "producer":
            return SpanKind.PRODUCER
        case _:
            assert_never(name)


@contextmanager
def _span(row: SpanRow, attributes: Mapping[str, _Attribute], *, channel: str = "", parent: Context | None = None) -> Generator[None]:
    """A span of the table, current for as long as it is held."""
    with _TRACER.start_as_current_span(row.name.replace(_CHANNEL, channel), context=parent, kind=_kind(row.kind), attributes=attributes):
        yield


def _on_the_bus(channel: str, scope: str | None) -> dict[str, _Attribute]:
    attributes: dict[str, _Attribute] = {ATTR_BUS_CHANNEL: channel}
    if scope is not None:
        attributes[ATTR_BUS_SCOPE] = scope
    return attributes


def trace_headers() -> dict[str, str]:
    """The headers that carry the trace a request is made in, as W3C Trace Context: none when it is made in none."""
    carrier: dict[str, str] = {}
    _W3C.inject(carrier)
    return carrier


def active() -> TraceCarrier | None:
    """The trace this code is running in, as the wire carries one."""
    carrier = trace_headers()
    return _carried(carrier) if "traceparent" in carrier else None


def _written(span: Span) -> TraceCarrier:
    """`span`'s context as W3C Trace Context writes it, whichever propagator the process installed: as the wire carries a trace."""
    carrier: dict[str, str] = {}
    _W3C.inject(carrier, trace.set_span_in_context(span))
    return _carried(carrier)


def _carried(carrier: Mapping[str, str]) -> TraceCarrier:
    """The trace the headers `carrier` carry. One with no state leaves it unsaid, so it is written with none, never a null one."""
    tracestate = carrier.get("tracestate")
    if tracestate:
        return TraceCarrier(traceparent=carrier["traceparent"], tracestate=tracestate)
    return TraceCarrier(traceparent=carrier["traceparent"])


def _carrier(trace: TraceCarrier) -> dict[str, str]:
    """`trace` as the headers that carry it."""
    carrier = {"traceparent": trace.traceparent}
    if trace.tracestate is not None:
        carrier["tracestate"] = trace.tracestate
    return carrier


def _nonzero_bits(count: int) -> int:
    """`count` bits from a cryptographic random source that are not all zero: an id W3C Trace Context does not read as none."""
    while True:
        drawn = secrets.randbits(count)
        if drawn:
            return drawn


def begun() -> TraceCarrier:
    """A trace of its own, for work that must be in one when what it was handed brought none and nothing recorded one.

    A frame that arrived in no trace is marked by a span of no parent, which
    begins one when the tracer the process installed records it (`received`).
    Where no tracer is installed, or its sampler drops that span, nothing
    recorded one, and this begins one: its ids are drawn from a cryptographic
    random source, and it is unsampled (`-00`), since W3C's flag says the
    caller may have recorded and nothing did. A worker's held job whose reply
    arrived in no trace is in the trace its reply's arrival began, or in one
    of these (WORKER-CONTRACT T1). A frame delivered to its readers never is:
    one nothing recorded is delivered in no trace.
    """
    return TraceCarrier(traceparent=f"00-{_nonzero_bits(128):032x}-{_nonzero_bits(64):016x}-00")


@contextmanager
def continuing(trace: TraceCarrier | None) -> Generator[None]:
    """Hold the trace `trace` names: a span started while this is held continues it. With no trace, nothing is entered.

    `trace` is what a frame brought (`frame.trace`), or what a job a worker
    holds states (`job.trace`). It is read as W3C Trace Context, whichever
    propagator the process installed.
    """
    if trace is None:
        yield
        return
    held = attach(_W3C.extract(_carrier(trace), get_current()))
    try:
        yield
    finally:
        detach(held)


def in_trace(stated: TraceCarrier) -> AbstractContextManager[None]:
    """Be in the trace `stated` names: in the span current here when that span is of it, and `continuing` it otherwise.

    For each message a job a worker holds sends, wherever it is sent from
    (WORKER-CONTRACT T1). A span the worker's code opened for the job is kept,
    so the worker's spans for the job nest; a span of another trace, or none,
    gives way to the job's own.
    """
    current = trace.get_current_span().get_span_context()
    named = trace.get_current_span(_W3C.extract(_carrier(stated))).get_span_context()
    if current.is_valid and current.trace_id == named.trace_id:
        return nullcontext()
    return continuing(stated)


@contextmanager
def untraced() -> Generator[None]:
    """Hold no trace: what is done while this is held has no parent, whatever span is current around it.

    For work that is nobody's: a worker's claim, which belongs to no job, is
    made here even when the task that makes it began inside the span of the
    job settled before it.
    """
    held = attach(Context())
    try:
        yield
    finally:
        detach(held)


def emitting(channel: str, scope: str | None) -> AbstractContextManager[None]:
    """One emit: counted as sent, and in a span for as long as it is held."""
    attributes = _on_the_bus(channel, scope)
    _SENT.add(1, attributes)
    return _span(BUS_EMIT, attributes, channel=channel)


def received(channel: str, scope: str | None, sent_under: TraceCarrier | None) -> TraceCarrier | None:
    """Mark a frame's arrival, in the trace it was sent under: one sent under none begins a trace of its own, of no parent.

    What a frame brought is W3C Trace Context, as the wire carries a trace,
    and is read as one whichever propagator the process installed. Returns the
    trace the work done for the frame continues: the arrival's own span,
    written as W3C Trace Context, when the installed tracer recorded it; and
    what the frame brought otherwise, which is none for a frame sent under
    none. The ids of a span nothing recorded are never handed on.
    """
    parent = Context() if sent_under is None else _W3C.extract(_carrier(sent_under))
    with _span(BUS_RECV, _on_the_bus(channel, scope), channel=channel, parent=parent):
        arrival = trace.get_current_span()
        return _written(arrival) if arrival.is_recording() else sent_under


def putting(media_type: str, size_bytes: int | None) -> AbstractContextManager[None]:
    """An upload, in a span for as long as it is held: its size where its source states one."""
    attributes: dict[str, _Attribute] = {ATTR_CONTENT_FORMAT: media_type}
    if size_bytes is not None:
        attributes[ATTR_CONTENT_SIZE_BYTES] = size_bytes
    return _span(CONTENT_PUT, attributes)


def getting(resource_id: str, *, stream: bool) -> AbstractContextManager[None]:
    """A read of a resource's bytes, in a span for as long as it is held."""
    attributes: dict[str, _Attribute] = {ATTR_RESOURCE_ID: resource_id}
    if stream:
        attributes[ATTR_CONTENT_STREAM] = True
    return _span(CONTENT_GET, attributes)


def getting_graph(resource_id: str) -> AbstractContextManager[None]:
    """A read of a resource's description, in a span for as long as it is held."""
    return _span(CONTENT_GET_GRAPH, {ATTR_RESOURCE_ID: resource_id})


def getting_annotations(resource_id: str) -> AbstractContextManager[None]:
    """A read of a resource's annotations, in a span for as long as it is held."""
    return _span(CONTENT_GET_ANNOTATIONS, {ATTR_RESOURCE_ID: resource_id})


def getting_anchored_text(resource_id: str) -> AbstractContextManager[None]:
    """A read of a resource's anchored text, in a span for as long as it is held."""
    return _span(CONTENT_GET_ANCHORED_TEXT, {ATTR_RESOURCE_ID: resource_id})
