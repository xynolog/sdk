/**
 * Node SDK initialization. Call once at the process entry point, when the
 * process has somewhere to export to: calling it is what turns telemetry on.
 *
 * It reads no environment variable of its own. Where spans and metrics go is
 * the OTLP/HTTP exporters', which read the standard `OTEL_EXPORTER_OTLP_*`
 * variables themselves; every other `OTEL_*` variable is OpenTelemetry's
 * SDK's to read, as it is in every Xynolog SDK.
 *
 * Implementation note: this module wires `TracerProvider` (from
 * `@opentelemetry/sdk-trace`) and `MeterProvider` (from
 * `@opentelemetry/sdk-metrics`) directly, plus
 * `AsyncLocalStorageContextManager` for Node async-context propagation and
 * W3C's trace-context propagator.
 */

import { context, metrics, propagation, trace } from '@opentelemetry/api';
import { AsyncLocalStorageContextManager } from '@opentelemetry/context-async-hooks';
import { W3CTraceContextPropagator } from '@opentelemetry/core';
import { OTLPMetricExporter } from '@opentelemetry/exporter-metrics-otlp-http';
import { OTLPTraceExporter } from '@opentelemetry/exporter-trace-otlp-http';
import { resourceFromAttributes } from '@opentelemetry/resources';
import {
  MeterProvider,
  PeriodicExportingMetricReader,
} from '@opentelemetry/sdk-metrics';
import { BatchSpanProcessor, TracerProvider } from '@opentelemetry/sdk-trace';
import {
  ATTR_SERVICE_NAME,
  ATTR_SERVICE_VERSION,
} from '@opentelemetry/semantic-conventions';

export interface NodeObservabilityConfig {
  /** Service identity (e.g. `my-program`). */
  serviceName: string;
  /** Service version: the program's own, as its package names it. */
  serviceVersion: string;
}

let tracerProviderInstance: TracerProvider | undefined;
let meterProviderInstance: MeterProvider | undefined;

/**
 * Initialize OTel for the current process: spans and metrics, each exported
 * over OTLP/HTTP. Idempotent: returns `true` when it installed them, `false`
 * when they were installed already.
 */
export function initObservabilityNode(
  config: NodeObservabilityConfig,
): boolean {
  if (tracerProviderInstance) return false;

  const resource = resourceFromAttributes({
    [ATTR_SERVICE_NAME]: config.serviceName,
    [ATTR_SERVICE_VERSION]: config.serviceVersion,
  });

  tracerProviderInstance = new TracerProvider({
    resource,
    spanProcessors: [
      new BatchSpanProcessor({ exporter: new OTLPTraceExporter() }),
    ],
  });

  // Async-context propagation across `await` boundaries.
  context.setGlobalContextManager(
    new AsyncLocalStorageContextManager().enable(),
  );
  trace.setGlobalTracerProvider(tracerProviderInstance);

  // W3C trace-context propagator. Without this, `propagation.inject`
  // and `propagation.extract` walk an empty propagator chain and
  // silently do nothing — which means traceparent never makes it onto
  // outgoing HTTP headers or the trace field of SSE payloads, and cross-service
  // traces stay disconnected. A bare TracerProvider registers none.
  propagation.setGlobalPropagator(new W3CTraceContextPropagator());

  meterProviderInstance = new MeterProvider({
    resource,
    readers: [
      new PeriodicExportingMetricReader({ exporter: new OTLPMetricExporter() }),
    ],
  });
  metrics.setGlobalMeterProvider(meterProviderInstance);

  // Flush traces + metrics on shutdown so nothing is lost on SIGTERM/SIGINT.
  const shutdown = () => {
    Promise.all([
      tracerProviderInstance?.shutdown().catch(() => {}),
      meterProviderInstance?.shutdown().catch(() => {}),
    ]).finally(() => {
      tracerProviderInstance = undefined;
      meterProviderInstance = undefined;
    });
  };
  process.once('SIGTERM', shutdown);
  process.once('SIGINT', shutdown);

  return true;
}

/** Export what is left, and shut both providers down. */
export async function shutdownObservabilityNode(): Promise<void> {
  await Promise.all([
    tracerProviderInstance?.shutdown(),
    meterProviderInstance?.shutdown(),
  ]);
  tracerProviderInstance = undefined;
  meterProviderInstance = undefined;
}
