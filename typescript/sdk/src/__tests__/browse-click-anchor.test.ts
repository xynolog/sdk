/**
 * The click's anchor rectangle — the `browse.click` payload contract.
 *
 * The anchorRect is a runtime-only enrichment: present exactly when the
 * emitter passed geometry, and never present as an `undefined`-valued key
 * (equality matchers ignore those, so this pins the key itself). A rectangle
 * that holds a NaN or an infinity, which JSON has no text for, is refused in
 * the click's own call, and no subscriber receives it.
 */
import { describe, it, expect } from 'vitest';
import {
  EventBus,
  annotationId,
  DEFAULT_CLIENT_TIMING,
  Bus,
} from '@xynolog/core';
import type { AnchorRect, IContentTransport, ITransport } from '@xynolog/core';
import { Browse } from '../namespaces/browse';
import { inMemoryTransport } from './helpers/in-memory-transport';

function inertTransport(): ITransport {
  return inMemoryTransport();
}

describe('browse.click anchorRect payload contract', () => {
  it('omits the anchorRect key entirely when no geometry is passed', () => {
    const bus = new EventBus();
    const browseTransport = inertTransport();
    const browse = new Browse(
      browseTransport,
      new Bus(browseTransport, DEFAULT_CLIENT_TIMING),
      bus,
      {} as unknown as IContentTransport,
      { timing: DEFAULT_CLIENT_TIMING },
    );

    const payloads: object[] = [];
    bus.on('browse:click').subscribe((p) => payloads.push(p));

    browse.click(annotationId('a1'));

    expect(payloads).toHaveLength(1);
    expect(payloads[0]).toEqual({ annotationId: 'a1' });
    expect('anchorRect' in payloads[0]!).toBe(false);
  });

  it('carries the anchorRect verbatim when geometry is passed', () => {
    const bus = new EventBus();
    const browseTransport = inertTransport();
    const browse = new Browse(
      browseTransport,
      new Bus(browseTransport, DEFAULT_CLIENT_TIMING),
      bus,
      {} as unknown as IContentTransport,
      { timing: DEFAULT_CLIENT_TIMING },
    );

    const payloads: object[] = [];
    bus.on('browse:click').subscribe((p) => payloads.push(p));

    const anchorRect: AnchorRect = {
      x: 1,
      y: 2,
      width: 3,
      height: 4,
      top: 2,
      right: 4,
      bottom: 6,
      left: 1,
    };
    browse.click(annotationId('a1'), anchorRect);

    expect(payloads).toHaveLength(1);
    expect(payloads[0]).toEqual({
      annotationId: 'a1',
      anchorRect,
    });
  });

  it.each([NaN, Infinity, -Infinity])(
    'refuses an anchorRect that holds %s, and no subscriber receives the click',
    (held) => {
      const bus = new EventBus();
      const browseTransport = inertTransport();
      const browse = new Browse(
        browseTransport,
        new Bus(browseTransport, DEFAULT_CLIENT_TIMING),
        bus,
        {} as unknown as IContentTransport,
        { timing: DEFAULT_CLIENT_TIMING },
      );

      const payloads: object[] = [];
      bus.on('browse:click').subscribe((p) => payloads.push(p));

      const anchorRect: AnchorRect = {
        x: held,
        y: 2,
        width: 3,
        height: 4,
        top: 2,
        right: 4,
        bottom: 6,
        left: 1,
      };
      expect(() => browse.click(annotationId('a1'), anchorRect)).toThrow(
        new TypeError(
          `The member x is ${String(held)}, which is no number JSON writes`,
        ),
      );
      expect(payloads).toEqual([]);
    },
  );
});
