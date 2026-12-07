import Foundation
import OpenTelemetryApi
import OpenTelemetryProtocolExporterHttp
import OpenTelemetrySdk
import Xynolog

/// The conformance application chooses exporters; the SDK links only the telemetry API.
@MainActor
final class DriverTelemetry {
  private let traces: TracerProviderSdk
  private let metrics: MeterProviderSdk
  init?(endpoint: String?) {
    guard let endpoint, let url = URL(string: endpoint) else { return nil }
    let exporter = OtlpHttpTraceExporter(
      endpoint: url.appendingPathComponent("v1/traces"), envVarHeaders: [])
    let tracing = TracerProviderBuilder().add(
      spanProcessor: SimpleSpanProcessor(spanExporter: exporter))
    // OpenTelemetry's Swift SDK reads no OTEL_TRACES_SAMPLER, so the driver reads it: `always_off`
    // drops every span, and unset leaves OpenTelemetry's own sampler.
    switch ProcessInfo.processInfo.environment["OTEL_TRACES_SAMPLER"] {
    case nil: traces = tracing.build()
    case "always_off": traces = tracing.with(sampler: Samplers.alwaysOff).build()
    case let named?: fatalError("OTEL_TRACES_SAMPLER is \(named), which the driver does not read")
    }
    let reader = PeriodicMetricReaderBuilder(
      exporter: OtlpHttpMetricExporter(
        endpoint: url.appendingPathComponent("v1/metrics"), envVarHeaders: [])
    )
    .setInterval(timeInterval: 0.1).build()
    metrics = MeterProviderSdk.builder().registerMetricReader(reader: reader)
      .registerView(
        selector: InstrumentSelector.builder().setInstrument(type: .counter).build(),
        view: View.builder().withAggregation(aggregation: Aggregations.sum()).build()
      ).build()
    OpenTelemetry.registerTracerProvider(tracerProvider: traces)
    OpenTelemetry.registerMeterProvider(meterProvider: metrics)
  }
  func flush() {
    traces.forceFlush()
    _ = metrics.forceFlush()
  }
  func finish() {
    traces.forceFlush()
    _ = metrics.forceFlush()
    traces.shutdown()
    _ = metrics.shutdown()
  }
}

/// A span of the driver's own named `name`, begun in the trace `trace` names.
func begun(
  _ name: String, kind: SpanKind, continuing trace: TraceCarrier,
  attributes: [String: AttributeValue] = [:]
) async -> any Span {
  let stated = await continuing(trace) {
    OpenTelemetry.instance.contextProvider.activeSpan?.context
  }
  return begun(name, kind: kind, parent: stated, attributes: attributes)
}

/// A span of the driver's own named `name`, a child of the span whose context is `parent`.
func begun(
  _ name: String, kind: SpanKind, parent: SpanContext?,
  attributes: [String: AttributeValue] = [:]
) -> any Span {
  let opened = { (tracer: any Tracer) -> any Span in
    let opening = tracer.spanBuilder(spanName: name).setSpanKind(spanKind: kind)
    for (key, value) in attributes { opening.setAttribute(key: key, value: value) }
    if let parent { opening.setParent(parent) }
    return opening.startSpan()
  }
  let span = opened(
    OpenTelemetry.instance.tracerProvider.get(instrumentationName: "xynolog-conformance-driver"))
  // A span its sampler drops is given a fresh trace whatever parent it was given
  // (SpanBuilderSdk.prepareSpan), so one not recorded is opened again, unrecorded, in its parent's.
  return span.isRecording ? span : opened(DefaultTracer.instance)
}

/// Do `work` in the span whose context is `context`. A span is not `Sendable`, so an actor hands
/// over the context, and `work` is done under a span begun here to stand for it.
func within<T>(_ context: SpanContext, _ work: () async throws -> T) async rethrows -> T {
  let inSpan = DefaultTracer.instance.spanBuilder(spanName: "").setParent(context).startSpan()
  return try await OpenTelemetry.instance.contextProvider.withActiveSpan(inSpan, work)
}
