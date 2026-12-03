/**
 * @xynolog/observability — public API.
 *
 * Universal surface (works in Node + browser). A Node process initializes
 * the SDK from `@xynolog/observability/node` at its entry point; the Browser
 * initializes its own tracer (`images/browser/src/lib/tracing.ts`). Everything
 * else uses this module.
 *
 * Traces and their propagation, and the one metric a client's transport
 * exports. The public surface:
 *
 *   - `withSpan(name, fn, options?)` — wrap an async block in a span;
 *     `options` carries `kind` and `attrs`.
 *   - `extractTraceparent(payload)` — W3C trace-context propagation across
 *     the SSE channel (a bus frame the gateway relays carries its trace in
 *     the payload field `TRACE_FIELD` names, from `@xynolog/core`).
 *   - `withTraceparent(carrier, fn)` — run `fn` with the incoming
 *     traceparent as the parent context, read as W3C trace context.
 *   - `withoutTrace(fn)` — run `fn` in no trace, so that what it starts
 *     begins a trace of its own.
 *   - `recordedTrace(received)` — the trace a frame that arrived in none is
 *     delivered in: that of the span it was received in when the installed
 *     tracer records it, written as W3C trace context, and none otherwise.
 *   - `receivedFrame(channel, scope, carrier, deliver)` — mark a frame's
 *     arrival in its `bus.recv:{channel}` span, and deliver it inside that
 *     span in the trace it is delivered in.
 *   - `beginTrace()` — a fresh, unsampled trace, written as W3C trace
 *     context, for a held job whose reply arrived in no trace a tracer
 *     recorded.
 *   - `continuedTrace(carried)` — the trace of work a frame that arrived in
 *     `carried` hands over: the recorded span it was received in when that
 *     span is of `carried`'s trace, or `carried` as it was written.
 *   - `getActiveTraceparent()` — read the active span's traceparent, for
 *     an outbound request's `traceparent` header, written as W3C trace
 *     context.
 *   - `recordBusSent(channel, scope?)` — count an emit a client sent.
 *   - `SpanKind`, re-exported from `@opentelemetry/api`. The type of the
 *     trace field, `TraceCarrier`, is `@xynolog/core`'s.
 *
 * A trace is read off the wire and written onto it as W3C trace context,
 * which is what the gateway speaks (EVENT-BUS.md, Trace context on a relayed
 * frame), whatever OpenTelemetry propagator the process has installed, or
 * none: the installed propagator decides nothing here.
 *
 * No-op when no exporter is configured: `@opentelemetry/api`'s default
 * tracer and meter are no-ops, so `withSpan` and the recorder are
 * essentially free until the process initializes an SDK.
 */

import {
  context,
  defaultTextMapGetter,
  defaultTextMapSetter,
  metrics,
  ROOT_CONTEXT,
  SpanKind,
  SpanStatusCode,
  trace,
  TraceFlags,
  type Attributes,
  type Context,
  type Counter,
  type Span,
  type SpanContext,
} from '@opentelemetry/api';
import { W3CTraceContextPropagator } from '@opentelemetry/core';
import {
  faultOf,
  setActiveTraceProvider,
  setArrivalMarker,
  setTraceContinuation,
  TRACE_FIELD,
  type TraceCarrier,
} from '@xynolog/core';
import { ATTR_BUS_CHANNEL, ATTR_BUS_SCOPE } from './telemetry-keys';
import {
  METRIC_XYNOLOG_BUS_SENT,
  SPAN_BUS_RECV,
  TELEMETRY_CHANNEL,
} from './telemetry-names';

const TRACER_NAME = 'xynolog';

const tracer = () => trace.getTracer(TRACER_NAME);

// ── withSpan ───────────────────────────────────────────────────────────

/**
 * Wrap an async block in a span. The span is started before `fn` runs and
 * ended after it resolves or rejects; exceptions are recorded and the span
 * status is set to ERROR. `kind` defaults to INTERNAL.
 */
export async function withSpan<T>(
  name: string,
  fn: (span: Span) => Promise<T> | T,
  options?: { kind?: SpanKind; attrs?: Attributes },
): Promise<T> {
  const span = tracer().startSpan(name, {
    kind: options?.kind ?? SpanKind.INTERNAL,
    ...(options?.attrs ? { attributes: options.attrs } : {}),
  });
  try {
    return await context.with(trace.setSpan(context.active(), span), () =>
      fn(span),
    );
  } catch (err) {
    span.recordException(err as Error);
    span.setStatus({
      code: SpanStatusCode.ERROR,
      message: err instanceof Error ? err.message : String(err),
    });
    throw err;
  } finally {
    span.end();
  }
}

// ── Traceparent on bus payloads ────────────────────────────────────────

/** W3C trace context: what the wire carries a trace as, whatever propagation the process has installed. */
const W3C_TRACE_CONTEXT = new W3CTraceContextPropagator();

/**
 * What W3C trace context writes of the span `traced` holds: none for no span,
 * an invalid one, or one whose tracing is suppressed.
 */
function writtenOf(traced: Context): TraceCarrier | undefined {
  const carrier: Record<string, string> = {};
  W3C_TRACE_CONTEXT.inject(traced, carrier, defaultTextMapSetter);
  const traceparent = carrier['traceparent'];
  if (traceparent === undefined) return undefined;
  const tracestate = carrier['tracestate'];
  return tracestate ? { traceparent, tracestate } : { traceparent };
}

/**
 * Read the active span's traceparent (and tracestate), written as W3C trace
 * context whatever propagator the process has installed, or none. Returns
 * `undefined` if no span is active.
 */
export function getActiveTraceparent(): TraceCarrier | undefined {
  return writtenOf(context.active());
}

// `@xynolog/core`'s active trace, which the testing kit's frames read, is
// this one, from the moment this module loads.
setActiveTraceProvider(getActiveTraceparent);

const isTraceCarrier = (value: unknown): value is TraceCarrier =>
  faultOf('TraceCarrier', value) === undefined;

/**
 * Strip and return the trace field (`TRACE_FIELD`) from a payload. Mutates `payload`.
 * The field is internal plumbing and should not be visible to subscribers.
 * A field the required table refuses as a `TraceCarrier` carries no trace.
 */
export function extractTraceparent<T extends Record<string, unknown>>(
  payload: T,
): TraceCarrier | undefined {
  const carrier: unknown = (payload as Record<string, unknown>)[TRACE_FIELD];
  if (carrier !== undefined) {
    delete (payload as Record<string, unknown>)[TRACE_FIELD];
  }
  return isTraceCarrier(carrier) ? carrier : undefined;
}

/**
 * Run `fn` with the given traceparent set as the parent context, read as W3C
 * trace context whatever propagator the process has installed, or none.
 * Any spans started inside `fn` will be children of the incoming trace.
 * No-op if `carrier` is undefined.
 */
export function withTraceparent<T>(
  carrier: TraceCarrier | undefined,
  fn: () => T,
): T {
  if (!carrier) return fn();
  return context.with(
    W3C_TRACE_CONTEXT.extract(context.active(), carrier, defaultTextMapGetter),
    fn,
  );
}

// `@xynolog/core`'s continuation, which `Bus.answer` handles a request in,
// is this one, from the moment this module loads.
setTraceContinuation(withTraceparent);

/**
 * Run `fn` in no trace: a span started inside it, and every continuation it
 * registers, has no parent, whatever span is active where this is called. For
 * work that is nobody's: a worker's claim, which belongs to no job, is made
 * here even when the code that settled the job before it is inside that job's
 * span.
 */
export function withoutTrace<T>(fn: () => T): T {
  return context.with(ROOT_CONTEXT, fn);
}

/** `count` random bytes, as lower-case hex. */
const randomHex = (count: number): string =>
  Array.from(crypto.getRandomValues(new Uint8Array(count)), (byte) =>
    byte.toString(16).padStart(2, '0'),
  ).join('');

/** `begun` as the wire carries a trace, W3C trace context. */
function writtenW3C(begun: SpanContext): TraceCarrier {
  const written = writtenOf(trace.setSpanContext(ROOT_CONTEXT, begun));
  if (written === undefined)
    throw new Error(
      `W3C trace context writes no traceparent of trace ${begun.traceId}, span ${begun.spanId}`,
    );
  return written;
}

/** The context of `span` when the installed tracer records it. */
function recorded(span: Span | undefined): SpanContext | undefined {
  return span?.isRecording() ? span.spanContext() : undefined;
}

/**
 * The trace a frame that arrived in no trace is delivered in, and the work
 * done for it continues by `withTraceparent`: that of `received`, the span
 * its transport received it in (`bus.recv:{channel}`, begun with no parent
 * through the installed tracer, so the tracer's sampler says whether it is
 * recorded), when that span is recorded, written as W3C trace context
 * whatever propagation the process has installed, or none. With no tracer
 * installed, or under a sampler that drops the span, the frame is delivered
 * in no trace: a trace nothing recorded has nothing to join, so an unrecorded
 * span's ids are never handed on.
 */
export function recordedTrace(received: Span): TraceCarrier | undefined {
  const recordedAs = recorded(received);
  return recordedAs === undefined ? undefined : writtenW3C(recordedAs);
}

/**
 * Mark the arrival of a frame a transport received on `channel`, on `scope`,
 * sent under `carrier` (the trace the wire carried, `extractTraceparent`), in
 * its `bus.recv:{channel}` span, and run `deliver` inside that span with the
 * trace the frame is delivered in: `carrier`, or for a frame sent under none,
 * `recordedTrace` of the span. So a synchronous fan-out to subscribers
 * happens inside the span, and handlers see the parent trace. A frame sent
 * under no trace is received in none: its span has no parent, whatever span
 * was active where the stream was opened, so a trace it begins is its own.
 *
 * A wire transport marks each frame it reads with it, and `@xynolog/core`'s
 * testing kit each frame it carries, through `setArrivalMarker`.
 */
export function receivedFrame<T>(
  channel: string,
  scope: string | undefined,
  carrier: TraceCarrier | undefined,
  deliver: (deliveredIn: TraceCarrier | undefined) => T,
): Promise<T> {
  const received = () =>
    withSpan(
      SPAN_BUS_RECV.replace(TELEMETRY_CHANNEL, channel),
      (span) => deliver(carrier ?? recordedTrace(span)),
      {
        kind: SpanKind.CONSUMER,
        attrs: {
          [ATTR_BUS_CHANNEL]: channel,
          ...(scope ? { [ATTR_BUS_SCOPE]: scope } : {}),
        },
      },
    );
  return carrier ? withTraceparent(carrier, received) : withoutTrace(received);
}

// `@xynolog/core`'s arrival, which its testing kit marks each frame it
// carries with, is this one, from the moment this module loads.
setArrivalMarker((channel, scope, sentUnder, deliver) => {
  void receivedFrame(channel, scope, sentUnder, deliver);
});

/**
 * The trace of a held job whose claim reply arrived in no trace a tracer
 * recorded (WORKER-CONTRACT T1), which work continues by `withTraceparent`: a
 * fresh trace of its own, never that of whatever span is active. Its ids are
 * drawn from a cryptographic random source, and it is unsampled (`-00`),
 * since W3C's flag says only that the caller may have recorded it. It begins
 * no span, and is written as W3C trace context whatever propagation the
 * process has installed, or none.
 */
export function beginTrace(): TraceCarrier {
  return writtenW3C({
    traceId: randomHex(16),
    spanId: randomHex(8),
    traceFlags: TraceFlags.NONE,
  });
}

/**
 * The trace of work a frame that arrived in `carried` hands over, which work
 * continues by `withTraceparent`. It is the trace of the span its transport
 * received the frame in when that span is the active one, is recorded, and
 * is of `carried`'s trace, as it is when the transport received the frame
 * under `withTraceparent(carried, …)`: so the work is a child of the span
 * that received it.
 * Otherwise it is `carried` as it was written, the trace the wire carried in
 * W3C trace context whatever propagation the process has installed, or none.
 */
export function continuedTrace(carried: TraceCarrier): TraceCarrier {
  const received = recorded(trace.getActiveSpan());
  const sent = trace.getSpanContext(
    W3C_TRACE_CONTEXT.extract(ROOT_CONTEXT, carried, defaultTextMapGetter),
  );
  return received !== undefined && received.traceId === sent?.traceId
    ? writtenW3C(received)
    : carried;
}

// ── Metrics ────────────────────────────────────────────────────────────

const METER_NAME = 'xynolog';

const meter = () => metrics.getMeter(METER_NAME);

let _busSentCounter: Counter | undefined;

function busSentCounter(): Counter {
  if (!_busSentCounter) {
    _busSentCounter = meter().createCounter(METRIC_XYNOLOG_BUS_SENT, {
      description: 'Emits a client sent, by channel and scope',
    });
  }
  return _busSentCounter;
}

/**
 * Count an emit a client sent (`xynolog.bus.sent`,
 * protocol/specs/src/sdk-telemetry/telemetry.json). Called at every transport `emit`
 * site. Its own name, apart from `xynolog.bus.emit`, the gateway's count of
 * the emits it accepted.
 */
export function recordBusSent(channel: string, scope?: string): void {
  busSentCounter().add(1, {
    [ATTR_BUS_CHANNEL]: channel,
    ...(scope ? { [ATTR_BUS_SCOPE]: scope } : {}),
  });
}

export * from './telemetry-keys';
export * from './telemetry-names';

// ── Re-export from @opentelemetry/api ──────────────────────────────────

export { SpanKind } from '@opentelemetry/api';
