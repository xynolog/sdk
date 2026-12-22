# Observability API Reference

How to start telemetry in a process, and each helper with an example. What the package is for, and what a change to it must keep, is in its [README](../README.md).

## The three tiers

Xynolog's observability is layered:

- **Tier 1 — `busLog`** (in [`@xynolog/core`](../../core/README.md)): a grep-friendly timeline at the `ITransport` contract layer (`EMIT`, `RECV`, `SSE`, `PUT`, `GET`, and `LINGER` for a frame a retired connection delivered). Off until switched on (`XYNOLOG_BUS_LOG=1` in Node, `window.__XYNOLOG_BUS_LOG__ = true` in the browser); one property read per call while off.
- **Tier 2 — OpenTelemetry traces** (this package): spans, with W3C trace-context propagation across the bus's HTTP and SSE legs so a single user action produces one trace spanning Browser → gateway → Librarian.
- **Tier 3 — metrics**: each service's own, and in this package the count of the emits a client sent.

This package does not implement any platform domain logic; it provides the spanning helpers and the recorder the TypeScript transport calls.

## Starting it in a Node process

Initialize once at the process entry point, before any spanning code runs, in a process that has somewhere to export to. Calling it is what turns telemetry on; this package reads no environment variable to decide.

```ts
// main.ts
import { initObservabilityNode } from '@xynolog/observability/node';

initObservabilityNode({ serviceName: 'my-program', serviceVersion: '1.0.0' });

// ...rest of process startup
```

Then use the universal API anywhere:

```ts
import { withSpan } from '@xynolog/observability';

await withSpan('handle-request', async (span) => {
  span.setAttribute('user.id', userId);
  return await doWork();
});
```

Spans and metrics are exported over OTLP/HTTP. Where to is the exporters' to read, from the standard `OTEL_EXPORTER_OTLP_*` variables; every other `OTEL_*` variable is OpenTelemetry's SDK's, as it is in every Xynolog SDK. Where a stack sends its telemetry is in [Observability](https://github.com/xynolog/docs/blob/main/operator/administration/OBSERVABILITY.md).

## In the browser

The universal API below runs in the Browser as it does in Node: the Browser bundles it through `@xynolog/http-transport`, which is why `index.ts` imports no Node builtins. The Browser's tracer itself — the web SDK and its exporter — is the Browser's own (`images/browser/src/lib/tracing.ts`), so no server that traces carries a browser SDK. Spans created in the SPA propagate to the gateway in the `traceparent` header of each bus emit; the gateway hands trace context back to subscribers in the trace field of each SSE payload.

## Universal API

Everything below is from the main `@xynolog/observability` import — works identically in Node and the browser.

### Spans

```ts
import { withSpan, SpanKind } from '@xynolog/observability';

// Generic async wrapper
await withSpan('parse-document', () => parser.parse(buf));

// With kind + attributes
await withSpan(
  `job:${job.type}`,
  () => runJob(job),
  { kind: SpanKind.CONSUMER, attrs: { 'job.id': job.id } },
);
```

### Trace-context propagation

Trace context crosses the bus in two forms. An outbound request (a bus emit, a content read or write) carries the active span in its W3C `traceparent` header, read with `getActiveTraceparent`. A frame the gateway relays over SSE has no headers of its own, so the gateway puts the context in the payload's trace field, which the bus registry names and `@xynolog/core` exports as `TRACE_FIELD`: the receiver takes it off with `extractTraceparent` and runs its handlers under it with `withTraceparent`. Both forms are W3C trace context, which the gateway speaks, so `getActiveTraceparent` writes and `withTraceparent` reads W3C trace context whatever OpenTelemetry propagator the process installed, or none: a B3, baggage or composite propagator changes nothing the gateway is sent or a handler runs under. `@xynolog/http-transport` does both, so code that goes through a transport calls none of these:

```ts
import {
  extractTraceparent,
  withTraceparent,
  getActiveTraceparent,
  withSpan,
} from '@xynolog/observability';

// Receiving: take the trace field off the payload and continue its trace.
const carrier = extractTraceparent(incoming);
await withTraceparent(carrier, () =>
  withSpan('handle-incoming', () => process(incoming)),
);

// Sending: put the active span on the outbound request's headers.
const headers: Record<string, string> = {};
const trace = getActiveTraceparent();
if (trace) {
  headers['traceparent'] = trace.traceparent;
  if (trace.tracestate) headers['tracestate'] = trace.tracestate;
}
```

Work that is nobody's to continue runs under `withoutTrace`: a span started inside it, and every continuation it registers, has no parent, whatever span is active where it is called. A worker's claim is made so, because it belongs to no job, and the code that settled the job before it is inside that job's span:

```ts
import { withoutTrace, withSpan } from '@xynolog/observability';

await withSpan('job', async () => {
  // A child of `job`.
  await withSpan('work', () => doTheWork());
  // A trace of its own.
  withoutTrace(() => void claimTheNextJob());
});
```

### Metrics

Each service emits its own metrics: the gateway, the dispatcher, the Archivist, the Smelter, the Weaver, the Librarian and the Worker, each in Rust. The one recorder here is the transport's, `xynolog.bus.sent`:

```ts
import { recordBusSent } from '@xynolog/observability';

recordBusSent('mark:create-request', resourceId);  // channel, and the scope it was sent in
```

## Implementation notes

This package wires `TracerProvider` (from `@opentelemetry/sdk-trace`) and `MeterProvider` (from `@opentelemetry/sdk-metrics`) directly, each exporting over OTLP/HTTP, plus `AsyncLocalStorageContextManager` for Node async-context propagation. It installs no propagator, since the transport reads and writes W3C trace context itself: a program whose own code or other instrumentation calls `propagation.inject` or `propagation.extract` installs the propagator it wants (`propagation.setGlobalPropagator(new W3CTraceContextPropagator())`). It reads no `OTEL_*` variable itself: the sampler is `sdk-trace`'s default (parent-based, always on), and metrics export at `sdk-metrics`' default interval. A program that wants every `OTEL_*` variable read sets up `@opentelemetry/sdk-node` itself instead of calling `initObservabilityNode`.

`initObservabilityNode` is idempotent — calling twice is a no-op and returns `false` on the second call. Both providers shut down cleanly on `SIGTERM` / `SIGINT`, and `shutdownObservabilityNode` exports what is left before a process exits.
