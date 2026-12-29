"""What the SDK tells OpenTelemetry, held to the table every SDK is held to (`protocol/specs/src/sdk-telemetry/telemetry.json`).

The conformance suite holds it from outside, through an exporter. This holds
it here, in memory: every row arrives, of its kind, with the attributes every
one of them carries; nothing arrives under a row's name with an attribute the
row does not list; a trace crosses the wire in both directions, as W3C Trace
Context whichever propagator the process installed, or none; and a frame that
arrived in no trace is delivered in the trace its arrival began when that
span is recorded, and in none when no tracer is installed or the sampler
drops it.
"""

import re
import subprocess
import sys
from collections.abc import Mapping
from contextlib import aclosing
from dataclasses import replace
from pathlib import Path

import pytest
import xynolog_protocol_data
from aio import run, soon
from checkout import PROTOCOL
from gateway_server import GatewayServer
from json_values import JsonObject, objects, text
from kb import conversation, conversation_run
from opentelemetry import metrics, trace
from opentelemetry.baggage.propagation import W3CBaggagePropagator
from opentelemetry.propagate import get_global_textmap, set_global_textmap
from opentelemetry.propagators.composite import CompositePropagator
from opentelemetry.propagators.textmap import TextMapPropagator
from opentelemetry.sdk.metrics import MeterProvider
from opentelemetry.sdk.metrics.export import InMemoryMetricReader, Sum
from opentelemetry.sdk.trace import ReadableSpan, TracerProvider
from opentelemetry.sdk.trace.export import SimpleSpanProcessor
from opentelemetry.sdk.trace.export.in_memory_span_exporter import InMemorySpanExporter
from opentelemetry.trace import SpanKind
from pydantic import JsonValue, TypeAdapter
from test_corpus_payloads import BOUND, resolved

from xynolog import telemetry
from xynolog.claims import JOB_CLAIM_CHANNELS, Worker
from xynolog.client import XynologClient
from xynolog.errors import TransportError
from xynolog.http import HttpTransport
from xynolog.identifiers import ConversationId, ResourceId, RunId, TurnId
from xynolog.telemetry_table import (
    ATTR_CONTENT_FORMAT,
    ATTR_CONTENT_SIZE_BYTES,
    BUS_EMIT,
    BUS_RECV,
    CONTENT_PUT,
    METRICS,
    SPANS,
    SpanKindName,
    SpanRow,
)
from xynolog.testing import FaultyTransport, InMemoryContent, StubGateway
from xynolog.timing import ClientTiming, TransportTiming
from xynolog.transport import Frame, byte_source_of
from xynolog.types import (
    ClaimRefusal,
    JobFilter,
    PutBinaryRequest,
    PutGivenTextRequest,
    PutMessageRequest,
    PutRepresentationRequest,
    TraceCarrier,
)
from xynolog.watched import Variable, reached

KINDS: dict[SpanKindName, SpanKind] = {"client": SpanKind.CLIENT, "consumer": SpanKind.CONSUMER, "producer": SpanKind.PRODUCER}
RESOURCE = ResourceId("res-1")
SENT_UNDER = "00-0af7651916cd43dd8448eb211c80319c-b7ad6b7169203331-01"
TRACESTATE = "congo=t61rcWkgMzE"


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
        await transport.content.put_representation(
            RESOURCE, PutRepresentationRequest(file=byte_source_of(b"123"), format="text/plain", rel="source", storage_uri="file://n.txt")
        )
        await transport.content.get_binary(RESOURCE)
        streamed = await transport.content.get_binary_stream(RESOURCE)
        async with aclosing(streamed.stream) as pieces:
            _ = [piece async for piece in pieces]
        await transport.content.get_resource_graph(RESOURCE)
        await transport.content.get_annotations(RESOURCE)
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


def test_a_message_and_a_given_text_are_each_a_span_and_a_read_of_a_conversation_or_a_run_is_none(
    exported: tuple[InMemorySpanExporter, InMemoryMetricReader],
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
            gateway.conversations = {"c-1": conversation("c-1"), "c-1/runs/run-1": conversation_run("c-1", "run-1")}
            asked = PutMessageRequest(name="Asked", file=byte_source_of(b"12345"), format="text/markdown")
            await transport.content.put_message(ConversationId("c-1"), TurnId("t-1"), asked)
            await transport.content.put_given_text(PutGivenTextRequest(made_as="tool-definitions", file=byte_source_of(b"[]")))
            await transport.content.get_conversation(ConversationId("c-1"))
            await transport.content.get_conversation_run(ConversationId("c-1"), RunId("run-1"))

    run(scenario())
    assert [(span.name, dict(span.attributes or {})) for span in exporter.get_finished_spans()] == [
        (CONTENT_PUT.name, {ATTR_CONTENT_FORMAT: "text/markdown", ATTR_CONTENT_SIZE_BYTES: 5}),
        (CONTENT_PUT.name, {ATTR_CONTENT_FORMAT: "application/json", ATTR_CONTENT_SIZE_BYTES: 2}),
    ]


def test_an_upload_s_span_has_the_size_of_all_its_files_and_none_when_one_states_none(
    exported: tuple[InMemorySpanExporter, InMemoryMetricReader],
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
            for drawn in (byte_source_of(b"123"), replace(byte_source_of(b"123"), length=None)):
                drawing = PutRepresentationRequest(
                    file=drawn, format="application/vnd.apple.drawing", rel="source", storage_uri="file://n.drawing"
                )
                await transport.content.put_binary(
                    PutBinaryRequest(
                        name="n", file=byte_source_of(b"12345"), format="image/png", storage_uri="file://n", representations=[drawing]
                    )
                )
                await transport.content.put_representation(RESOURCE, drawing)

    run(scenario())
    assert [dict(span.attributes or {}) for span in of(CONTENT_PUT, exporter.get_finished_spans())] == [
        {ATTR_CONTENT_FORMAT: "image/png", ATTR_CONTENT_SIZE_BYTES: 8},
        {ATTR_CONTENT_FORMAT: "application/vnd.apple.drawing", ATTR_CONTENT_SIZE_BYTES: 3},
        {ATTR_CONTENT_FORMAT: "image/png"},
        {ATTR_CONTENT_FORMAT: "application/vnd.apple.drawing"},
    ]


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


# What a process may configure that writes no W3C Trace Context: no propagator, and one of baggage alone.
NOT_W3C: tuple[TextMapPropagator, ...] = (CompositePropagator([]), W3CBaggagePropagator())


@pytest.mark.parametrize("configured", NOT_W3C, ids=lambda propagator: type(propagator).__name__)
def test_a_carried_trace_is_read_and_written_as_w3c_whichever_propagator_is_installed(
    exported: tuple[InMemorySpanExporter, InMemoryMetricReader], configured: TextMapPropagator
) -> None:
    """A trace crosses the wire as W3C Trace Context: with no propagator, or one that writes none, it is continued and carried."""
    exporter, _ = exported
    exporter.clear()
    installed = get_global_textmap()
    set_global_textmap(configured)
    try:
        with (
            telemetry.continuing(TraceCarrier(traceparent=SENT_UNDER, tracestate=TRACESTATE)),
            trace.get_tracer("test").start_as_current_span("work") as work,
        ):
            written = f"00-{work.get_span_context().trace_id:032x}-{work.get_span_context().span_id:016x}-01"
            assert telemetry.trace_headers() == {"traceparent": written, "tracestate": TRACESTATE}
            assert telemetry.active() == TraceCarrier(traceparent=written, tracestate=TRACESTATE)
        continued = telemetry.received("beckon:focus", None, TraceCarrier(traceparent=SENT_UNDER, tracestate=None))
    finally:
        set_global_textmap(installed)
    spans = exporter.get_finished_spans()
    (started,) = [span for span in spans if span.name == "work"]
    assert started.parent is not None, "a span started continuing a carried trace has no parent"
    assert started.context is not None
    assert f"{started.context.trace_id:032x}" == SENT_UNDER.split("-")[1]
    assert f"{started.parent.span_id:016x}" == SENT_UNDER.split("-")[2], "a span started continuing a carried trace is not its child"
    (arrival,) = of(BUS_RECV, spans)
    assert arrival.parent is not None
    assert arrival.context is not None
    assert f"{arrival.parent.span_id:016x}" == SENT_UNDER.split("-")[2], "a frame's arrival is not a child of the trace it brought"
    assert continued == TraceCarrier(traceparent=f"00-{arrival.context.trace_id:032x}-{arrival.context.span_id:016x}-01")


def test_the_trace_code_runs_in_with_no_state_is_written_with_none(exported: tuple[InMemorySpanExporter, InMemoryMetricReader]) -> None:
    """A trace with no state leaves it unsaid, so it is written with none, never a null one (TraceCarrier.json)."""
    with trace.get_tracer("test").start_as_current_span("work"):
        running_in = telemetry.active()
    assert running_in is not None
    assert running_in.model_dump(mode="json", exclude_unset=True) == {"traceparent": running_in.traceparent}


async def emitted_in_a_span() -> str | None:
    """The traceparent an emit made inside a span carries to the gateway."""
    async with (
        GatewayServer() as gateway,
        HttpTransport(gateway.origin, token=Variable[str | None]("t"), channels=("beckon:sparkle",), timing=TransportTiming()) as transport,
    ):
        await soon(reached(transport.state, lambda state: state == "open"))
        with trace.get_tracer("test").start_as_current_span("work"):
            await transport.emit("beckon:sparkle", {"annotationId": "a-2"})
        return gateway.of("POST", "/bus/emit")[0].headers.get("traceparent")


@pytest.mark.parametrize("configured", NOT_W3C, ids=lambda propagator: type(propagator).__name__)
def test_an_emit_from_inside_a_span_carries_its_trace_whichever_propagator_is_installed(
    exported: tuple[InMemorySpanExporter, InMemoryMetricReader], configured: TextMapPropagator
) -> None:
    exporter, _ = exported
    exporter.clear()
    installed = get_global_textmap()
    set_global_textmap(configured)
    try:
        carried = run(emitted_in_a_span())
    finally:
        set_global_textmap(installed)
    spans = exporter.get_finished_spans()
    (work,) = [span for span in spans if span.name == "work"]
    (sent,) = of(BUS_EMIT, spans)
    assert work.context is not None
    assert sent.context is not None
    assert sent.parent is not None
    assert sent.parent.span_id == work.context.span_id, "an emit made inside a span is not its child"
    # W3C writes the span's own flags: sampled, and whatever else its tracer states (W3C's random flag).
    assert carried == f"00-{sent.context.trace_id:032x}-{sent.context.span_id:016x}-{sent.context.trace_flags:02x}", (
        "an emit carries another trace than its own"
    )


def case_steps(suite: Mapping[str, JsonValue], case: str) -> list[JsonObject]:
    """The steps of `suite`'s case `case`."""
    stated = suite[case]
    assert isinstance(stated, dict), f"{case} is no object"
    return objects(stated["steps"], f"{case}'s steps")


async def delivered_in_no_trace() -> Frame:
    """The frame of no trace Protocol's telemetry case has the gateway send, on a channel no job is claimed on, as a transport delivers it.

    The `sdk` suite's `telemetry`, its backend's `emit`.
    """
    (sent,) = objects(
        [step["with"] for step in case_steps(xynolog_protocol_data.sdk_suite(PROTOCOL), "telemetry") if step.get("backend") == "emit"],
        "what its gateway sends",
    )
    channel = text(sent["channel"], "its channel")
    async with (
        GatewayServer() as gateway,
        HttpTransport(gateway.origin, token=Variable[str | None]("t"), channels=(channel,), timing=TransportTiming()) as transport,
    ):
        await soon(reached(transport.state, lambda state: state == "open"))
        frames = transport.frames(channel)
        gateway.send(None, sent)
        frame = await soon(anext(frames))
        assert isinstance(frame, Frame), frame
        return frame


def job_trace_traceless() -> tuple[Worker, JsonValue]:
    """The worker of the `worker` suite's `job-trace-traceless`, and what its last claim is answered with, in a reply of no trace."""
    names: dict[str, JsonValue] = {**BOUND, "worker": "9b2f6c1e-5d3a-4f0b-8a57-2c1e7d94b6f3"}
    accepts: JsonValue = None
    answers: list[JsonValue] = []
    for step in case_steps(xynolog_protocol_data.worker_suite(PROTOCOL), "job-trace-traceless"):
        given = step.get("with")
        if step.get("driver") == "claim" and isinstance(given, dict):
            accepts = resolved(given["accepts"], names)
        elif step.get("backend") == "carry" and isinstance(given, dict):
            (reply,) = objects([given["frame"]], "the frame it carries")
            (payload,) = objects([reply["payload"]], "its payload")
            assert reply["channel"] == "job:claimed"
            assert "trace" not in reply
            answers.append(resolved(payload["response"], names))
    return Worker(TypeAdapter[list[JobFilter]](list[JobFilter]).validate_python(accepts)), answers[-1]


async def held_in_no_trace() -> TraceCarrier:
    """The trace a worker's job states whose claim's reply arrived in no trace, claimed through a transport.

    The `worker` suite's `job-trace-traceless`: its worker, and the job that is
    handed to it.
    """
    worker, answer = job_trace_traceless()
    async with (
        GatewayServer() as gateway,
        HttpTransport(gateway.origin, token=Variable[str | None]("t"), channels=JOB_CLAIM_CHANNELS, timing=TransportTiming()) as transport,
    ):
        await soon(reached(transport.state, lambda state: state == "open"))

        # The dispatcher: the client's list is answered, and the claim is handed the job, in a reply of no trace.
        def dispatching(emit: JsonObject) -> None:
            answers: dict[JsonValue, tuple[str, JsonValue]] = {
                "job:register-workers": ("job:register-workers-ok", {"held": []}),
                "job:claim": ("job:claimed", answer),
            }
            channel, response = answers[emit["channel"]]
            gateway.send(None, {"channel": channel, "correlationId": emit["correlationId"], "payload": {"response": response}})

        gateway.on_emit = dispatching
        client = XynologClient(transport, InMemoryContent(), StubGateway(), timing=ClientTiming())
        async with client, client.job.claim(worker) as claims:
            held = await soon(anext(claims))
            assert not isinstance(held, ClaimRefusal), held
            return held.trace


def in_its_arrivals_trace(frame: Frame, exporter: InMemorySpanExporter) -> None:
    """Hold `frame`, which arrived in no trace, to the trace its arrival began: a span of no parent, written as W3C writes it."""
    (arrival,) = of(BUS_RECV, exporter.get_finished_spans())
    assert arrival.name == f"bus.recv:{frame.channel}"
    assert arrival.parent is None, "a frame that arrived in no trace continues another"
    assert arrival.context is not None
    # The default sampler samples a span of no parent, and its flag is written as it is.
    assert arrival.context.trace_flags.sampled
    assert frame.trace == TraceCarrier(
        traceparent=f"00-{arrival.context.trace_id:032x}-{arrival.context.span_id:016x}-{arrival.context.trace_flags:02x}"
    )
    # A trace with no state leaves it unsaid, so it is written with none, never a null one (TraceCarrier.json).
    assert frame.trace is not None
    assert frame.trace.model_dump(mode="json", exclude_unset=True) == {"traceparent": frame.trace.traceparent}


def test_a_frame_of_no_trace_whose_arrival_is_recorded_is_delivered_in_the_trace_its_arrival_of_no_parent_began(
    exported: tuple[InMemorySpanExporter, InMemoryMetricReader],
) -> None:
    exporter, _ = exported
    exporter.clear()
    # Whatever span is current where the stream is read, the trace the frame begins is its own.
    with trace.get_tracer("test").start_as_current_span("the reader's"):
        frame = run(delivered_in_no_trace())
    in_its_arrivals_trace(frame, exporter)


def test_a_frame_of_no_trace_is_delivered_in_its_arrivals_trace_written_as_w3c_whatever_propagator_is_installed(
    exported: tuple[InMemorySpanExporter, InMemoryMetricReader],
) -> None:
    exporter, _ = exported
    exporter.clear()
    configured = get_global_textmap()
    set_global_textmap(CompositePropagator([]))
    try:
        frame = run(delivered_in_no_trace())
    finally:
        set_global_textmap(configured)
    in_its_arrivals_trace(frame, exporter)


async def held_over_the_test_transport() -> TraceCarrier:
    """The trace a job states that a claim over the SDK's test transport was handed, in a reply of no trace.

    A span is begun in it, as a worker begins one for the job it holds. The
    worker and the job are those of
    protocol/conformance/worker/cases/job-trace-traceless.json.
    """
    worker, answer = job_trace_traceless()

    answers: dict[str, JsonValue] = {"job:register-workers": {"held": []}, "job:claim": answer}

    def dispatching(operation: str, payload: Mapping[str, JsonValue]) -> JsonValue:
        return answers[operation]

    transport = FaultyTransport(channels=JOB_CLAIM_CHANNELS, make_response=dispatching)
    client = XynologClient(transport, InMemoryContent(), StubGateway(), timing=ClientTiming())
    async with client, client.job.claim(worker) as claims:
        held = await soon(anext(claims))
        assert not isinstance(held, ClaimRefusal), held
        with telemetry.continuing(held.trace), trace.get_tracer("test").start_as_current_span("the worker's"):
            pass
        return held.trace


def test_a_job_held_over_the_test_transport_is_in_its_replys_arrivals_trace_and_what_is_done_for_it_is_recorded(
    exported: tuple[InMemorySpanExporter, InMemoryMetricReader],
) -> None:
    """The test transport marks a reply's arrival as a transport does.

    So the installed tracer's sampler, parent-based as a deployment's is,
    records what is done for the job.
    """
    exporter, _ = exported
    exporter.clear()
    held_in = run(held_over_the_test_transport())
    spans = exporter.get_finished_spans()
    (arrival,) = [span for span in spans if span.name == "bus.recv:job:claimed"]
    assert arrival.parent is None, "a reply that arrived in no trace continues another"
    assert arrival.context is not None
    assert arrival.context.trace_flags.sampled
    assert held_in == TraceCarrier(
        traceparent=f"00-{arrival.context.trace_id:032x}-{arrival.context.span_id:016x}-{arrival.context.trace_flags:02x}"
    )
    (worked,) = [span for span in spans if span.name == "the worker's"]
    assert worked.parent is not None, "what was done for the job was recorded in no trace of its"
    assert (worked.parent.trace_id, worked.parent.span_id) == (arrival.context.trace_id, arrival.context.span_id)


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

from aio import run
from test_telemetry import delivered_in_no_trace, held_in_no_trace

print(run(delivered_in_no_trace()).trace)
print(run(held_in_no_trace()).traceparent)
"""

WITH_NO_TRACER = """
from aio import run
from test_telemetry import delivered_in_no_trace, held_in_no_trace

from xynolog import telemetry

print(run(delivered_in_no_trace()).trace)
print(run(held_in_no_trace()).traceparent)
print(telemetry.begun().traceparent)
print(telemetry.begun().traceparent)
"""


def said_in_a_process_of_its_own(program: str) -> list[str]:
    """What `program` prints, in a process of its own that imports what this suite does.

    Which tracer a process installs is its own, and is installed once only.
    """
    within_the_suite = f"import sys\nsys.path.insert(0, {str(Path(__file__).parent)!r})\n"
    ran = subprocess.run([sys.executable, "-c", within_the_suite + program], capture_output=True, text=True, check=True, timeout=60)
    return ran.stdout.split()


def begun_of_its_own(began: str) -> str:
    """Hold `began` to a trace begun for want of one recorded: unsampled, with ids W3C reads as some. Returns its trace's id."""
    assert re.fullmatch(r"00-[0-9a-f]{32}-[0-9a-f]{16}-00", began), began
    _, trace_id, span_id, _ = began.split("-")
    assert int(trace_id, 16), "a trace id W3C reads as none"
    assert int(span_id, 16), "a span id W3C reads as none"
    return trace_id


def test_under_a_sampler_that_samples_nothing_a_frame_of_no_trace_is_delivered_in_none_and_a_held_job_in_one_of_its_own() -> None:
    delivered_in, held_in = said_in_a_process_of_its_own(ARRIVED_UNDER_A_SAMPLER_THAT_SAMPLES_NOTHING)
    assert delivered_in == "None", "a frame of no trace is handed the ids of an arrival nothing recorded"
    assert begun_of_its_own(held_in) != "5" * 32, "a held job is in the trace of an arrival nothing recorded"


def test_with_no_tracer_installed_a_frame_of_no_trace_is_delivered_in_none_and_a_held_job_and_one_begun_are_in_ones_of_their_own() -> None:
    delivered_in, held_in, first, second = said_in_a_process_of_its_own(WITH_NO_TRACER)
    assert delivered_in == "None", "with no tracer installed, the arrival of a frame of no trace recorded one"
    begun = [begun_of_its_own(began) for began in (held_in, first, second)]
    assert len(set(begun)) == 3, "two jobs in one trace"
