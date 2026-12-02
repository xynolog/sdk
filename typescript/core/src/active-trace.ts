/**
 * The trace work runs in, as the wire carries one: a W3C `TraceCarrier`
 * (`traceparent`, and `tracestate` when there is one), or none.
 *
 * `@xynolog/core` does not depend on `@opentelemetry/api`.
 * `@xynolog/observability` registers the provider when it loads, answering
 * with the active span written by its one W3C writer
 * (`getActiveTraceparent`). With none registered there is no trace: no
 * tracer, no trace. The bus log's `trace=` part and the testing kit's frames
 * read it.
 */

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
