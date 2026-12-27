/**
 * A bus method's types come from the channel name.
 *
 * A loose signature — `on$<T = Record<string, unknown>>(channel: string)` —
 * lets every caller name its own payload type, checked against nothing, and
 * its default makes "nobody typed this" indistinguishable from "this is
 * typed": a consumer hand-writing `smelt:settled`'s payload can drop its
 * `contentChecksum` and compile.
 *
 * **The compiler is the test.** The probes below are never invoked: a
 * `@ts-expect-error` on a real call still *runs* the call under vitest, and
 * these calls are on a `declare`d bus that does not exist at runtime. Each
 * `it` only proves its probe is still linked in, so a deleted probe fails
 * loudly instead of silently passing.
 */

import { describe, it, expect } from 'vitest';
import type { Observable } from 'rxjs';
import type { EventMap, BusPrimitive, Refused } from '../index';

/**
 * Equality, not assignability: `Observable<Record<string, unknown>>` satisfies
 * an `extends` check against several channel payloads, so the loose signature
 * described above could pass a weaker test.
 */
type Equals<A, B> =
  (<T>() => T extends A ? 1 : 2) extends <T>() => T extends B ? 1 : 2
    ? true
    : false;

/** Payloads are INFERRED from the channel argument — no type argument given. */
function inferenceProbe(bus: BusPrimitive) {
  const _added = bus.stream('mark:added');
  const exact: Equals<
    typeof _added,
    Observable<EventMap['mark:added'] | Refused>
  > = true;

  // Guards against a signature that types every channel the same way:
  // `Observable<StoredEvent>` would satisfy the assertion above on its own.
  const _announced = bus.stream('job:announce');
  const differs: Equals<typeof _added, typeof _announced> = false;

  return [exact, differs];
}

/** Everything the loose signature allows. */
function rejectionProbe(bus: BusPrimitive) {
  // @ts-expect-error — the caller does not choose the payload type
  bus.stream<{ wrong: true }>('mark:added');
  // @ts-expect-error — not a channel the registry declares
  bus.stream('no-such-channel');
  // @ts-expect-error — `isSubscribed` takes registry keys, not strings
  bus.isSubscribed('no-such-channel');
}

describe('BusPrimitive.stream is typed by its channel', () => {
  it('infers the payload from the channel name, and differs per channel', () => {
    expect(typeof inferenceProbe).toBe('function');
  });

  it('carries the spec payload whole — the field a hand-written copy drops', () => {
    // A hand-written { resourceId, outcome } for `smelt:settled` omits
    // `contentChecksum`, which says of which bytes it was said. Derived, it
    // cannot.
    const hasChecksum: 'contentChecksum' extends keyof EventMap['smelt:settled']
      ? true
      : false = true;
    expect(hasChecksum).toBe(true);
  });
});

describe('BusPrimitive.stream refuses what a loose signature allows', () => {
  it('takes no caller-supplied type, and no channel off the registry', () => {
    expect(typeof rejectionProbe).toBe('function');
  });
});
