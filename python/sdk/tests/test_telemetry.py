"""What the SDK tells OpenTelemetry, held to the table every SDK is held to (`protocol/specs/src/sdk-telemetry/telemetry.json`).

The conformance suite holds it from outside, through an exporter. This holds
it here, in memory: every row arrives, of its kind, with the attributes every
one of them carries; nothing arrives under a row's name with an attribute the
row does not list; a trace crosses the wire in both directions; and it
travels by the propagator the process is configured with, or not at all.
"""

import re
import subprocess
import sys
from contextlib import aclosing
from pathlib import Path

import pytest
from aio import run, soon
from gateway_server import GatewayServer
from opentelemetry import metrics, trace
from opentelemetry.propagate import get_global_textmap, set_global_textmap
from opentelemetry.propagators.composite import CompositePropagator
from opentelemetry.sdk.metrics import MeterProvider
from opentelemetry.sdk.metrics.export import InMemoryMetricReader, Sum
from opentelemetry.sdk.trace import ReadableSpan, TracerProvider
from opentelemetry.sdk.trace.export import SimpleSpanProcessor
from opentelemetry.sdk.trace.export.in_memory_span_exporter import InMemorySpanExporter
from opentelemetry.trace import SpanKind

from xynolog import telemetry
from xynolog.errors import TransportError
from xynolog.http import HttpTransport
from xynolog.identifiers import ResourceId
from xynolog.telemetry_table import (
    ATTR_CONTENT_FORMAT,
    ATTR_CONTENT_SIZE_BYTES,
    BUS_RECV,
    CONTENT_PUT,
    METRICS,
    SPANS,
    SpanKindName,
    SpanRow,
)
from xynolog.timing import TransportTiming
from xynolog.transport import Frame, byte_source_of
from xynolog.types import PutBinaryRequest, TraceCarrier
from xynolog.watched import Variable, reached

KINDS: dict[SpanKindName, SpanKind] = {"client": SpanKind.CLIENT, "consumer": SpanKind.CONSUMER, "producer": SpanKind.PRODUCER}
RESOURCE = ResourceId("res-1")
SENT_UNDER = "00-0af7651916cd43dd8448eb211c80319c-b7ad6b7169203331-01"


@pytest.fixture(scope="session")
def exported() -> tuple[InMemorySpanExporter, InMemoryMetricReader]:
    """The process's providers, installed once: what the SDK tells them is kept here."""
    spans = InMemorySpanExporter()
    provider = TracerProvider()
    provider.add_span_processor(SimpleSpanProcessor(spans))
    trace.set_tracer_provider(provider)
    reader = InMemoryMetricReader()
    metrics.set_meter_provider(MeterProvider(metric_readers=[reader]))
    return spans, reader


def of(row: SpanRow, spans: tuple[ReadableSpan, ...]) -> list[ReadableSpan]:
    """The spans that arrived under a row's name."""
    pattern = re.compile(re.escape(row.name).replace(re.escape("{channel}"), ".+"))
    return [span for span in spans if pattern.fullmatch(span.name)]


async def traffic() -> tuple[Frame, str | None]:
    """One of everything the table lists. Returns the frame received, and the trace the emit carried."""
    async with (
        GatewayServer() as gateway,
        HttpTransport(
            gateway.origin, token=Variable[str | None]("t"), channels=("beckon:focus", "beckon:sparkle"), timing=TransportTiming()
        ) as transport,
    ):
        gateway.stored[RESOURCE] = ("image/png", b"bytes")
        gateway.described[RESOURCE] = {
            "resource": {"@context": "https://schema.org/", "@id": "res-1", "name": "n", "representations": []},
            "annotations": [],
        }
        gateway.annotations[RESOURCE] = {"annotations": [], "total": 0}
        gateway.anchored_texts[RESOURCE] = {"kind": "not-yet"}
        await soon(reached(transport.state, lambda state: state == "open"))
        frames = transport.frames("beckon:focus")
        gateway.send(
            "e-1",
            {
                "channel": "beckon:focus",
                "scope": "res-1",
                "payload": {"resourceId": "res-1", "annotationId": "a-1", "_trace": {"traceparent": SENT_UNDER}},
            },
        )
        frame = await soon(anext(frames))
        assert isinstance(frame, Frame), frame
        await transport.emit("beckon:sparkle", {"annotationId": "a-2"})
        await transport.emit("beckon:sparkle", {"annotationId": "a-3"}, scope=RESOURCE)
        await transport.content.put_binary(
            PutBinaryRequest(name="n", file=byte_source_of(b"12345"), format="image/png", storage_uri="file://n")
        )
        await transport.content.get_binary(RESOURCE)
        streamed = await transport.content.get_binary_stream(RESOURCE)
        async with aclosing(streamed.stream) as pieces:
            _ = [piece async for piece in pieces]
        await transport.content.get_resource_graph(RESOURCE)
        await transport.content.get_annotations(RESOURCE)
        await transport.content.get_anchored_text(RESOURCE)
        return frame, gateway.of("POST", "/bus/emit")[0].headers.get("traceparent")


def test_what_is_exported_is_what_the_table_lists(exported: tuple[InMemorySpanExporter, InMemoryMetricReader]) -> None:
    exporter, reader = exported
    exporter.clear()
    frame, carried = run(traffic())
    spans = exporter.get_finished_spans()

    for row in SPANS:
        arrived = of(row, spans)
        assert arrived, f"no {row.name} span"
        for span in arrived:
            keys = set(span.attributes or {})
            assert span.kind is KINDS[row.kind], f"{span.name} is of kind {span.kind}"
            assert keys <= set(row.attributes), f"{span.name} carries {keys - set(row.attributes)}, which the table does not list"
            assert set(row.always) <= keys, f"{span.name} lacks {set(row.always) - keys}"
    listed = [span for row in SPANS for span in of(row, spans)]
    assert sorted(span.name for span in spans) == sorted(span.name for span in listed), "a span no row names"
    # Traffic exercises scoped frames and streamed reads. Host runtime attributes may be absent.
    assert any((span.attributes or {}).get("bus.scope") == str(RESOURCE) for span in spans)
    assert any((span.attributes or {}).get("content.stream") is True for span in spans)

    data = reader.get_metrics_data()
    assert data is not None
    arrived_metrics = {
        metric.name: metric for resource in data.resource_metrics for scope in resource.scope_metrics for metric in scope.metrics
    }
    for metric_row in METRICS:
        metric = arrived_metrics[metric_row.name]
        assert isinstance(metric.data, Sum)
        assert metric.data.is_monotonic, f"{metric_row.name} is not a {metric_row.instrument}"
        for point in metric.data.data_points:
            keys = set(point.attributes or {})
            assert keys <= set(metric_row.attributes)
            assert set(metric_row.always) <= keys

    # A frame continues the trace it was sent under: its arrival is a span of that trace, and its reader is handed the span's context.
    (arrival,) = of(SPANS[1], spans)
    assert arrival.context is not None
    assert arrival.parent is not None
    assert f"{arrival.context.trace_id:032x}" == SENT_UNDER.split("-")[1]
    assert f"{arrival.parent.span_id:016x}" == SENT_UNDER.split("-")[2]
    assert frame.payload == {"resourceId": "res-1", "annotationId": "a-1"}, (
        "the trace a frame was sent under is beside its payload, never inside it"
    )
    assert frame.trace is not None
    assert frame.trace.traceparent.split("-")[1:3] == [SENT_UNDER.split("-")[1], f"{arrival.context.span_id:016x}"]

    # An emit carries the trace it is made in: the gateway is told the span it was sent in.
    sent = next(span for span in of(SPANS[0], spans) if "bus.scope" not in (span.attributes or {}))
    assert sent.context is not None
    assert carried is not None
    assert carried.split("-")[1:3] == [f"{sent.context.trace_id:032x}", f"{sent.context.span_id:016x}"]


def test_an_upload_of_a_held_file_that_cannot_be_opened_is_in_its_span_with_no_size(
    exported: tuple[InMemorySpanExporter, InMemoryMetricReader], tmp_path: Path
) -> None:
    exporter, _ = exported
    exporter.clear()

    async def scenario() -> None:
        async with (
            GatewayServer() as gateway,
            HttpTransport(
                gateway.origin, token=Variable[str | None]("t"), channels=("beckon:focus",), timing=TransportTiming()
            ) as transport,
        ):
            missing = PutBinaryRequest(name="n", file=tmp_path / "missing.png", format="image/png", storage_uri="file://n")
            with pytest.raises(TransportError):
                await soon(transport.content.put_binary(missing))

    run(scenario())
    (upload,) = of(CONTENT_PUT, exporter.get_finished_spans())
    attributes = upload.attributes or {}
    assert attributes.get(ATTR_CONTENT_FORMAT) == "image/png"
    assert ATTR_CONTENT_SIZE_BYTES not in attributes


def test_a_frame_whose_trace_the_table_refuses_arrives_in_none_of_it_and_without_it(
    exported: tuple[InMemorySpanExporter, InMemoryMetricReader],
) -> None:
    exporter, _ = exported
    exporter.clear()

    async def scenario() -> Frame:
        async with (
            GatewayServer() as gateway,
            HttpTransport(
                gateway.origin, token=Variable[str | None]("t"), channels=("beckon:focus",), timing=TransportTiming()
            ) as transport,
        ):
            await soon(reached(transport.state, lambda state: state == "open"))
            frames = transport.frames("beckon:focus")
            gateway.send(
                "e-1",
                {
                    "channel": "beckon:focus",
                    # TraceCarrier's `tracestate` is a text of at least one character.
                    "payload": {"resourceId": "res-1", "annotationId": "a-1", "_trace": {"traceparent": SENT_UNDER, "tracestate": ""}},
                },
            )
            frame = await soon(anext(frames))
            assert isinstance(frame, Frame), frame
            return frame

    frame = run(scenario())
    assert frame.payload == {"resourceId": "res-1", "annotationId": "a-1"}
    (arrival,) = of(BUS_RECV, exporter.get_finished_spans())
    assert arrival.parent is None, "a frame continues a trace the table refuses"
    assert frame.trace is not None
    assert arrival.context is not None
    assert frame.trace.traceparent.split("-")[1] == f"{arrival.context.trace_id:032x}", "a frame's work continues another trace"


def test_the_emits_sent_are_counted(exported: tuple[InMemorySpanExporter, InMemoryMetricReader]) -> None:
    _, reader = exported

    def sent() -> int:
        data = reader.get_metrics_data()
        if data is None:
            return 0
        total = 0
        for resource in data.resource_metrics:
            for scope in resource.scope_metrics:
                for metric in scope.metrics:
                    if metric.name == METRICS[0].name and isinstance(metric.data, Sum):
                        total += sum(int(point.value) for point in metric.data.data_points)
        return total

    before = sent()
    run(traffic())
    assert sent() - before == 2


def test_with_no_propagator_no_trace_travels(exported: tuple[InMemorySpanExporter, InMemoryMetricReader]) -> None:
    """Which propagator carries a trace is the application's: with none configured, none travels, and a frame keeps the trace it brought."""
    configured = get_global_textmap()
    set_global_textmap(CompositePropagator([]))
    try:
        with trace.get_tracer("test").start_as_current_span("work"):
            assert telemetry.trace_headers() == {}, "a request made in a trace carries one with no propagator to write it"
            assert telemetry.active() is None
        sent = TraceCarrier(traceparent=SENT_UNDER, tracestate=None)
        assert telemetry.received("beckon:focus", None, sent) == sent, "a frame is continued in another trace than the one it brought"
    finally:
        set_global_textmap(configured)


def test_a_frame_that_arrived_in_no_trace_begins_one_of_its_own_in_its_arrival_of_no_parent(
    exported: tuple[InMemorySpanExporter, InMemoryMetricReader],
) -> None:
    exporter, _ = exported
    exporter.clear()
    # Whatever span is current where the frame is read, the trace it begins is its own.
    with trace.get_tracer("test").start_as_current_span("the reader's"):
        began = telemetry.received("job:claimed", None, None)
    (arrival,) = of(BUS_RECV, exporter.get_finished_spans())
    assert arrival.name == "bus.recv:job:claimed"
    assert arrival.parent is None, "a frame that arrived in no trace continues another"
    assert arrival.context is not None
    # Its flags are the tracer's, as W3C's propagator writes them: the default sampler samples a span of no parent.
    assert arrival.context.trace_flags.sampled
    assert began == TraceCarrier(
        traceparent=f"00-{arrival.context.trace_id:032x}-{arrival.context.span_id:016x}-{arrival.context.trace_flags:02x}"
    )


ARRIVED_UNDER_A_SAMPLER_THAT_SAMPLES_NOTHING = """
from opentelemetry import trace
from opentelemetry.sdk.trace import TracerProvider
from opentelemetry.sdk.trace.id_generator import IdGenerator
from opentelemetry.sdk.trace.sampling import ALWAYS_OFF

class Stated(IdGenerator):
    def generate_trace_id(self) -> int:
        return int("5" * 32, 16)

    def generate_span_id(self) -> int:
        return int("6" * 16, 16)

trace.set_tracer_provider(TracerProvider(sampler=ALWAYS_OFF, id_generator=Stated()))

from xynolog import telemetry

print(telemetry.received("job:claimed", None, None).traceparent)
"""

WITH_NO_TRACER = """
from xynolog import telemetry

print(telemetry.received("job:claimed", None, None))
print(telemetry.begun().traceparent)
print(telemetry.begun().traceparent)
"""


def said_in_a_process_of_its_own(program: str) -> list[str]:
    """What `program` prints, in a process of its own: which tracer a process installs is its own, and once only."""
    ran = subprocess.run([sys.executable, "-c", program], capture_output=True, text=True, check=True, timeout=20)
    return ran.stdout.split()


def test_the_trace_a_frame_of_no_trace_begins_under_a_sampler_that_samples_nothing_is_written_unsampled_with_its_ids() -> None:
    assert said_in_a_process_of_its_own(ARRIVED_UNDER_A_SAMPLER_THAT_SAMPLES_NOTHING) == [f"00-{'5' * 32}-{'6' * 16}-00"]


def test_with_no_tracer_installed_a_frame_of_no_trace_begins_none_and_one_begun_is_unsampled_with_ids_of_its_own() -> None:
    arrived_in, first, second = said_in_a_process_of_its_own(WITH_NO_TRACER)
    assert arrived_in == "None", "with no tracer installed, the arrival of a frame of no trace recorded one"
    for began in (first, second):
        assert re.fullmatch(r"00-[0-9a-f]{32}-[0-9a-f]{16}-00", began), began
        _, trace_id, span_id, _ = began.split("-")
        assert int(trace_id, 16), "a trace id W3C reads as none"
        assert int(span_id, 16), "a span id W3C reads as none"
    assert first.split("-")[1] != second.split("-")[1], "two jobs in one trace"
