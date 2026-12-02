package xynolog.conformance

import io.opentelemetry.api.common.AttributeKey
import io.opentelemetry.api.common.Attributes
import io.opentelemetry.exporter.otlp.http.metrics.OtlpHttpMetricExporter
import io.opentelemetry.exporter.otlp.http.trace.OtlpHttpSpanExporter
import io.opentelemetry.sdk.OpenTelemetrySdk
import io.opentelemetry.sdk.metrics.SdkMeterProvider
import io.opentelemetry.sdk.metrics.export.PeriodicMetricReader
import io.opentelemetry.sdk.resources.Resource
import io.opentelemetry.sdk.trace.SdkTracerProvider
import io.opentelemetry.sdk.trace.export.BatchSpanProcessor
import io.opentelemetry.sdk.trace.samplers.Sampler

/**
 * Export the SDK's telemetry over OTLP/HTTP when the suite says where
 * (protocol/conformance/sdk/README.md): the global OpenTelemetry the SDK tells.
 * It names no propagator: the SDK and the drivers read and write a trace as W3C
 * trace context whatever it names. Closing it sends the last of it. Its
 * sampler is OpenTelemetry's own, or drops every span where
 * OTEL_TRACES_SAMPLER is `always_off`, a variable OpenTelemetry's builder does
 * not read. With no endpoint it installs no tracer.
 */
public fun exporting(): OpenTelemetrySdk? {
    val endpoint = System.getenv("OTEL_EXPORTER_OTLP_ENDPOINT")?.trimEnd('/') ?: return null
    val resource = Resource.getDefault().merge(Resource.create(Attributes.of(AttributeKey.stringKey("service.name"), "xynolog-conformance-driver")))
    val spans = SdkTracerProvider.builder()
        .setResource(resource)
        .addSpanProcessor(BatchSpanProcessor.builder(OtlpHttpSpanExporter.builder().setEndpoint("$endpoint/v1/traces").build()).build())
        .apply { droppingAll()?.let { setSampler(it) } }
        .build()
    val meters = SdkMeterProvider.builder()
        .setResource(resource)
        .registerMetricReader(PeriodicMetricReader.builder(OtlpHttpMetricExporter.builder().setEndpoint("$endpoint/v1/metrics").build()).build())
        .build()
    return OpenTelemetrySdk.builder()
        .setTracerProvider(spans)
        .setMeterProvider(meters)
        .buildAndRegisterGlobal()
}

/** The sampler OTEL_TRACES_SAMPLER names in place of OpenTelemetry's own: none when it is unset. */
private fun droppingAll(): Sampler? = when (val named = System.getenv("OTEL_TRACES_SAMPLER")) {
    null -> null
    "always_off" -> Sampler.alwaysOff()
    else -> error("OTEL_TRACES_SAMPLER is `$named`, which the driver does not read")
}
