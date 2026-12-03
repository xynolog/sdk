import {
  refuseNonFinite,
  type BusEnvelope,
  type EventBus,
  type EventMap,
} from '@xynolog/core';

/**
 * Emit a signal of this viewer's own on its local bus, its payload written as
 * JSON is written first: a payload that holds a NaN or an infinity is refused
 * there, as a `TypeError`, in the signal's own call, and no subscriber
 * receives it. The check is here and not in `EventBus.emit`, which carries
 * what is no JSON too (a callback, a `Refused`).
 */
export function signal<K extends keyof EventMap>(
  bus: EventBus,
  channel: K,
  payload: EventMap[K],
  envelope?: BusEnvelope,
): void {
  JSON.stringify(payload, refuseNonFinite);
  bus.emit(channel, payload, envelope);
}
