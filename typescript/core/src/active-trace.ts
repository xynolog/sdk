/**
 * The trace work runs in, as the wire carries one: a W3C `TraceCarrier`
 * (`traceparent`, and `tracestate` when there is one), or none. The arrival
 * of a frame a transport receives, which a trace may begin with. And work
 * that continues the trace a frame was delivered in.
 *
 * `@xynolog/core` does not depend on `@opentelemetry/api`.
 * `@xynolog/observability` registers all three when it loads: the active
 * trace, the active span written by its one W3C writer
 * (`getActiveTraceparent`); the arrival, the `bus.recv:{channel}` span a
 * transport receives a frame in (`receivedFrame`); and the continuation,
 * work run with a carried trace as its parent (`withTraceparent`). With none
 * registered there is no trace: no tracer, no trace. The bus log's `trace=` part and the testing kit's frames read the
 * active trace, and the testing kit marks each frame's arrival.
 */

import type { TraceCarrier, ResourceId } from './types';

let activeTraceProvider: (() => TraceCarrier | undefined) | undefined;

/** Register what answers the active trace; `undefined` registers none. */
export function setActiveTraceProvider(
  provider: (() => TraceCarrier | undefined) | undefined,
): void {
  activeTraceProvider = provider;
}

/** The active trace, as the registered provider answers it: none when none is registered. */
function activeTrace(): TraceCarrier | undefined {
  return activeTraceProvider?.();
}

/**
 * The trace's id a W3C `traceparent` names: its second field
 * (`00-<traceId>-<spanId>-<flags>`).
 */
export const traceIdOf = (trace: TraceCarrier): string | undefined =>
  trace.traceparent.split('-')[1];

/**
 * The trace a message given `given`, the trace of the held job it is one of,
 * is sent in (WORKER-CONTRACT T1): the active trace when it is `given`'s own
 * (the same trace id), so the worker's span for the job it is sent from is
 * kept; `given` when a span of another trace is active, or none is. A message
 * given no trace is sent in the active trace.
 */
export function sendingTrace(given: TraceCarrier): TraceCarrier;
export function sendingTrace(
  given: TraceCarrier | undefined,
): TraceCarrier | undefined;
export function sendingTrace(
  given: TraceCarrier | undefined,
): TraceCarrier | undefined {
  const active = activeTrace();
  if (given === undefined) return active;
  return active !== undefined && traceIdOf(active) === traceIdOf(given)
    ? active
    : given;
}

/**
 * What marks a frame's arrival: it marks the arrival of a frame on `channel`,
 * on `scope`, sent under `sentUnder`, and runs `deliver` in it with the trace
 * the frame is delivered in.
 */
export type ArrivalMarker = (
  channel: string,
  scope: ResourceId | undefined,
  sentUnder: TraceCarrier | undefined,
  deliver: (deliveredIn: TraceCarrier | undefined) => void,
) => void;

let arrivalMarker: ArrivalMarker | undefined;

/** Register what marks a frame's arrival; `undefined` registers none. */
export function setArrivalMarker(marker: ArrivalMarker | undefined): void {
  arrivalMarker = marker;
}

/**
 * Mark the arrival of a frame on `channel`, on `scope`, sent under
 * `sentUnder`, as the registered marker marks it, and deliver it in the trace
 * that gives. With none registered, nothing is marked, and the frame is
 * delivered in the trace it was sent under.
 */
export function arrived(
  channel: string,
  scope: ResourceId | undefined,
  sentUnder: TraceCarrier | undefined,
  deliver: (deliveredIn: TraceCarrier | undefined) => void,
): void {
  if (arrivalMarker === undefined) deliver(sentUnder);
  else arrivalMarker(channel, scope, sentUnder, deliver);
}

/**
 * What runs work in the trace a frame was delivered in: it runs `work` with
 * `deliveredIn` as its parent, or as it is when there is none, and gives what
 * `work` gives.
 */
export type TraceContinuation = <T>(
  deliveredIn: TraceCarrier | undefined,
  work: () => T,
) => T;

let traceContinuation: TraceContinuation | undefined;

/** Register what runs work in a delivered frame's trace; `undefined` registers none. */
export function setTraceContinuation(
  continuation: TraceContinuation | undefined,
): void {
  traceContinuation = continuation;
}

/**
 * Run `work` in `deliveredIn`, the trace a frame was delivered in, as the
 * registered continuation runs it. With none registered there is no trace to
 * continue, and `work` runs as it is.
 */
export function continuing<T>(
  deliveredIn: TraceCarrier | undefined,
  work: () => T,
): T {
  return traceContinuation === undefined
    ? work()
    : traceContinuation(deliveredIn, work);
}
