import Foundation
import OpenTelemetryApi
import OpenTelemetryProtocolExporterHttp
import OpenTelemetrySdk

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
