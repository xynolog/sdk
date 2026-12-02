/**
 * The one frame relay.
 *
 * Every hop between two buses is this: subscribe a channel's frames, re-emit
 * them as they were delivered, their envelope and their trace intact. Written
 * by hand it is three correct-looking lines that typecheck whether or not the
 * envelope survives — `stream()` is payload-only, the envelope on `emit` is
 * optional, and a relay that never mentions `correlationId` drops it in
 * silence. So does one that re-emits through `emit`, whose frame is this
 * process's and carries no trace.
 *
 * `scope` deliberately does NOT cross. The transport flattens its scoped
 * fan-in into one delivery and consumers read those off the unscoped bus, so
 * re-scoping at a relay hides frames from every existing subscriber. A pump
 * that genuinely owns a scope (the Archivist's fact pump) emits directly.
 */
import type { Observable, Subscription } from 'rxjs';
import type { Refused } from './bus';
import type { BusFrame } from './event-bus';
import type { EventMap } from './bus-protocol';

/**
 * Anything that publishes a channel's frames: `EventBus`, `ITransport`. A bus
 * a transport bridged into carries a refusal in place of a payload that is not
 * its channel's, and a relay passes it on as it passes on any frame.
 */
export interface FrameSource {
  frames<K extends keyof EventMap>(
    channel: K,
  ): Observable<BusFrame<EventMap[K] | Refused>>;
}

/**
 * Anything that accepts a frame another bus delivered, whole: `EventBus`, or
 * a transport's bridge to the buses it publishes on. A sink reached through
 * this type cannot be handed a payload alone.
 */
export interface FrameSink {
  emitFrame<K extends keyof EventMap>(
    channel: K,
    frame: BusFrame<EventMap[K] | Refused>,
  ): unknown;
}

/** Per-channel so `K` is one channel's type, not the union of all of them. */
function relayChannel<K extends keyof EventMap>(
  from: FrameSource,
  to: FrameSink,
  channel: K,
  onError: (channel: K, error: unknown) => void,
): Subscription {
  return from.frames(channel).subscribe(({ scope: _scope, ...unscoped }) => {
    const delivered = to.emitFrame(channel, unscoped);
    if (delivered instanceof Promise)
      delivered.catch((error: unknown) => onError(channel, error));
  });
}

/**
 * Relay `channels` from one bus to another, envelope and trace intact.
 *
 * `onError` is REQUIRED and unconditional. An optional one, guarded by
 * `if (onError && ...)`, leaves an async sink's rejection uncaught whenever
 * a caller passes nothing — an unhandled rejection inside the one function
 * every relay goes through. A synchronous sink never calls it; that is an
 * unexercised handler, not a stub, and it is already correct if the sink later
 * becomes async. Returns one subscription per channel.
 */
export function relayFrames(
  from: FrameSource,
  to: FrameSink,
  channels: readonly (keyof EventMap)[],
  onError: (channel: keyof EventMap, error: unknown) => void,
): Subscription[] {
  return channels.map((channel) => relayChannel(from, to, channel, onError));
}
