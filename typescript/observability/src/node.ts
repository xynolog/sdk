/**
 * Node SDK initialization. Call once at the process entry point, when the
 * process has somewhere to export to: calling it is what turns telemetry on.
 *
 * Where spans and metrics go is the OTLP/HTTP exporters', which read the
 * standard `OTEL_EXPORTER_OTLP_*` variables themselves. Which spans are
 * recorded is the sampler `OTEL_TRACES_SAMPLER` and `OTEL_TRACES_SAMPLER_ARG`
 * name, read here as OpenTelemetry's specification states them, since
 * `@opentelemetry/sdk-trace`'s `TracerProvider` does not read them.
 *
 * Implementation note: this module wires `TracerProvider` (from
 * `@opentelemetry/sdk-trace`) and `MeterProvider` (from
 * `@opentelemetry/sdk-metrics`) directly, plus
 * `AsyncLocalStorageContextManager` for Node async-context propagation. It
 * installs no propagator: the SDK reads and writes a trace on the wire as W3C
 * trace context whatever propagator is installed, or none.
 */

import { context, metrics, trace } from '@opentelemetry/api';
import { AsyncLocalStorageContextManager } from '@opentelemetry/context-async-hooks';
import { OTLPMetricExporter } from '@opentelemetry/exporter-metrics-otlp-http';
import { OTLPTraceExporter } from '@opentelemetry/exporter-trace-otlp-http';
import { resourceFromAttributes } from '@opentelemetry/resources';
import {
  MeterProvider,
  PeriodicExportingMetricReader,
} from '@opentelemetry/sdk-metrics';
import {
  AlwaysOffSampler,
  AlwaysOnSampler,
  BatchSpanProcessor,
  ParentBasedSampler,
  type Sampler,
  TraceIdRatioBasedSampler,
  TracerProvider,
} from '@opentelemetry/sdk-trace';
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

/**
 * The ratio `OTEL_TRACES_SAMPLER_ARG` names for a ratio sampler: a number from
 * 0 to 1, and 1 when it is unset, as OpenTelemetry's specification states.
 */
function samplerRatio(arg: string | undefined): number {
  if (arg === undefined) return 1;
  const ratio = Number(arg);
  if (arg.trim() === '' || !(ratio >= 0 && ratio <= 1)) {
    throw new Error(
      `OTEL_TRACES_SAMPLER_ARG is ${JSON.stringify(arg)}, not a ratio from 0 to 1`,
    );
  }
  return ratio;
}

/**
 * The sampler `OTEL_TRACES_SAMPLER` names, with `OTEL_TRACES_SAMPLER_ARG`
 * for a ratio: OpenTelemetry's specification's values, and its
 * `parentbased_always_on` when the variable is unset. A value it does not
 * name is refused.
 */
function samplerFromEnvironment(
  environment: NodeJS.ProcessEnv,
): Sampler {
  const name = environment.OTEL_TRACES_SAMPLER;
  const arg = environment.OTEL_TRACES_SAMPLER_ARG;
  switch (name) {
    case 'always_on':
      return new AlwaysOnSampler();
    case 'always_off':
      return new AlwaysOffSampler();
    case 'traceidratio':
      return new TraceIdRatioBasedSampler(samplerRatio(arg));
    case undefined:
    case 'parentbased_always_on':
      return new ParentBasedSampler({ root: new AlwaysOnSampler() });
    case 'parentbased_always_off':
      return new ParentBasedSampler({ root: new AlwaysOffSampler() });
    case 'parentbased_traceidratio':
      return new ParentBasedSampler({
        root: new TraceIdRatioBasedSampler(samplerRatio(arg)),
      });
    default:
      throw new Error(
        `OTEL_TRACES_SAMPLER is ${JSON.stringify(name)}, which names no sampler this SDK has`,
      );
  }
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
    sampler: samplerFromEnvironment(process.env),
    spanProcessors: [
      new BatchSpanProcessor({ exporter: new OTLPTraceExporter() }),
    ],
  });

  // Async-context propagation across `await` boundaries.
  context.setGlobalContextManager(
    new AsyncLocalStorageContextManager().enable(),
  );
  trace.setGlobalTracerProvider(tracerProviderInstance);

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
