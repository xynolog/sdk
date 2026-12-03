/**
 * The trace work runs in, as the wire carries one: a W3C `TraceCarrier`
 * (`traceparent`, and `tracestate` when there is one), or none. And the
 * arrival of a frame a transport receives, which a trace may begin with.
 *
 * `@xynolog/core` does not depend on `@opentelemetry/api`.
 * `@xynolog/observability` registers both when it loads: the active trace,
 * the active span written by its one W3C writer (`getActiveTraceparent`), and
 * the arrival, the `bus.recv:{channel}` span a transport receives a frame in
 * (`receivedFrame`). With none registered there is no trace: no tracer, no
 * trace. The bus log's `trace=` part and the testing kit's frames read the
 * active trace, and the testing kit marks each frame's arrival.
 */

import type { ResourceId } from './identifiers';
import type { TraceCarrier } from './payload-types';

let activeTraceProvider: (() => TraceCarrier | undefined) | undefined;

/** Register what answers the active trace; `undefined` registers none. */
export function setActiveTraceProvider(
  provider: (() => TraceCarrier | undefined) | undefined,
): void {
  activeTraceProvider = provider;
}

/** The active trace, as the registered provider answers it: none when none is registered. */
export function activeTrace(): TraceCarrier | undefined {
  return activeTraceProvider?.();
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
