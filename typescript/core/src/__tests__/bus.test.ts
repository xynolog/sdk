/**
 * The bus's reads: a channel's frames, each with its envelope, who emitted it
 * and the trace it was sent under; and a channel of a resource's scope read
 * for one resource, holding that scope while it is read. Its requests are
 * bus-request.test.ts's.
 */

import { describe, it, expect, vi } from 'vitest';
import type { Observable } from 'rxjs';
import { map } from 'rxjs/operators';
import { asDeclared, Bus, heard, Refused, type Heard } from '../bus';
import type { Delivered } from '../types';
import { BRIDGED_CHANNELS } from '../bridging';
import { FaultyTransport } from '../faulty-transport';
import { EventBus } from '../event-bus';
import { TransportError } from '../errors';
import type { EventMap } from '../bus-protocol';
import type { BusFrame } from '../event-bus';
import type { TraceCarrier } from '../payload-types';
import { annotationId, jobId, resourceId, userId } from '../identifiers';
import type { EventMetadata, EventOfType, StoredEvent } from '../index';
import { DEFAULT_CLIENT_TIMING } from '../client-timing';

const RID = resourceId('res-1');
const OTHER = resourceId('res-2');
const ALICE = userId('did:web:example.org:users:alice');
const META: EventMetadata = { sequenceNumber: 1 };

function archived(of: typeof RID): StoredEvent<EventOfType<'mark:archived'>> {
  return {
    id: `evt-${of}`,
    type: 'mark:archived',
    resourceId: of,
    userId: ALICE,
    version: 1,
    timestamp: '2026-01-01T00:00:00Z',
    payload: {},
    metadata: META,
  };
}

/** Every value `observable` gives from now on. */
function collect<T>(observable: Observable<T>): {
  seen: T[];
  stop: () => void;
} {
  const seen: T[] = [];
  const subscription = observable.subscribe((value) => seen.push(value));
  return { seen, stop: () => subscription.unsubscribe() };
}

/** `heard` as the frame it is; a test that reads a refusal here fails. */
function delivered<T>(heard: Heard<T>): Delivered<T> {
  if (heard instanceof Refused)
    throw new Error(
      `refused: ${heard.refusal.channel}, its \`${heard.refusal.member}\` ${heard.refusal.reason}`,
    );
  return heard;
}

describe('Bus.frames: a channel of no scope', () => {
  it('gives each frame with its envelope and who emitted it, as the gateway stamped it', () => {
    const transport = new FaultyTransport({ channels: BRIDGED_CHANNELS });
    const wire = new Bus(transport, DEFAULT_CLIENT_TIMING);
    const { seen } = collect(wire.frames('beckon:focus'));

    const focus: EventMap['beckon:focus'] & { _userId: string } = {
      annotationId: annotationId('ann-1'),
      resourceId: RID,
      _userId: ALICE,
    };
    void transport.emit('beckon:focus', focus, { correlationId: 'c-1' });

    expect(
      seen
        .map(delivered)
        .map((frame) => [
          frame.correlationId,
          frame.userId,
          frame.scope,
          frame.payload.annotationId,
        ]),
    ).toEqual([['c-1', ALICE, undefined, 'ann-1']]);
  });

  it('leaves out of a payload a stamp its channel does not declare, and keeps one it does', () => {
    const transport = new FaultyTransport({ channels: BRIDGED_CHANNELS });
    const { seen } = collect(
      new Bus(transport, DEFAULT_CLIENT_TIMING).frames('job:fail'),
    );

    const failed = {
      resourceId: RID,
      jobId: jobId('job-1'),
      jobType: 'mark',
      error: 'the model did not answer',
    } as const;
    const stamped: EventMap['job:fail'] & { _roles: string[] } = {
      ...failed,
      _userId: ALICE,
      _roles: ['xynolog-service'],
    };
    void transport.emit('job:fail', stamped);

    expect(seen.map(delivered).map((frame) => frame.payload)).toEqual([
      { ...failed, _userId: ALICE },
    ]);
  });

  it('gives the trace a frame was sent under, when the transport received one', () => {
    const trace: TraceCarrier = {
      traceparent: '00-0af7651916cd43dd8448eb211c80319c-b7ad6b7169203331-01',
    };
    class Traced extends FaultyTransport {
      override frames<K extends keyof EventMap>(
        channel: K,
      ): Observable<BusFrame<EventMap[K] | Refused>> {
        return super
          .frames(channel)
          .pipe(map((frame) => ({ ...frame, trace })));
      }
    }
    const transport = new Traced({ channels: BRIDGED_CHANNELS });
    const { seen } = collect(
      new Bus(transport, DEFAULT_CLIENT_TIMING).frames('beckon:focus'),
    );

    void transport.emit('beckon:focus', {
      resourceId: RID,
      annotationId: annotationId('ann-1'),
    });

    expect(seen.map(delivered).map((frame) => frame.trace)).toEqual([trace]);
  });

  it("refuses a channel of a resource's scope read with no resource: it would hear nothing", () => {
    const transport = new FaultyTransport({ channels: BRIDGED_CHANNELS });
    const held = vi.spyOn(transport, 'subscribeToResource');

    const bus = new Bus(transport, DEFAULT_CLIENT_TIMING);
    // @ts-expect-error — mark:archived is delivered on its resource's scope, so a read of it names the resource
    expect(() => bus.frames('mark:archived')).toThrow(TypeError);
    expect(held).not.toHaveBeenCalled();
  });
});

/**
 * A payload with a fault as its channel's is not that channel's: a typed read
 * gives, in place of its frame, a `Refused` that names the channel, the
 * way from the frame to the member the fault is at (within `payload`) and why
 * (`lacks` or `malformed`), with the payload as it came, and goes on, as
 * every SDK's typed read does. A transport's bridge publishes the refusal on
 * the bus it feeds, in place of the payload.
 */
describe("Bus.frames: a payload that is not its channel's", () => {
  const failed: EventMap['job:fail'] = {
    resourceId: RID,
    jobId: jobId('job-1'),
    jobType: 'mark',
    error: 'the model did not answer',
  };

  /** `failed` as a peer might send it, with no job id: what its type says it cannot be. */
  function withNoJobId(): EventMap['job:fail'] {
    const lacking = { ...failed };
    Reflect.deleteProperty(lacking, 'jobId');
    return lacking;
  }

  it('is told the reader in place of its frame, by the way to what it lacks; the frames after it follow', () => {
    const warned = vi.spyOn(console, 'warn');
    try {
      const transport = new FaultyTransport({ channels: BRIDGED_CHANNELS });
      const { seen } = collect(
        new Bus(transport, DEFAULT_CLIENT_TIMING).frames('job:fail'),
      );
      const lacking = withNoJobId();
      void transport.emit('job:fail', lacking);
      void transport.emit('job:fail', failed);

      const [refused, next] = seen;
      expect(seen).toHaveLength(2);
      expect(refused).toBeInstanceOf(Refused);
      expect(refused).toStrictEqual(
        new Refused({
          channel: 'job:fail',
          member: 'payload.jobId',
          reason: 'lacks',
          payload: lacking,
        }),
      );
      expect(next !== undefined && delivered(next).payload).toEqual(failed);
      // The reader is told, and nothing is said in its place.
      expect(warned).not.toHaveBeenCalled();
    } finally {
      warned.mockRestore();
    }
  });

  it('is published, in place of the payload, on the bus a transport bridges into', () => {
    const warned = vi.spyOn(console, 'warn');
    try {
      const transport = new FaultyTransport({ channels: BRIDGED_CHANNELS });
      const bridged = new EventBus();
      transport.bridgeInto(bridged);
      const { seen } = collect(bridged.on('job:fail'));
      const lacking = withNoJobId();
      void transport.emit('job:fail', lacking);
      void transport.emit('job:fail', failed);

      expect(seen).toStrictEqual([
        new Refused({
          channel: 'job:fail',
          member: 'payload.jobId',
          reason: 'lacks',
          payload: lacking,
        }),
        failed,
      ]);
      expect(warned).not.toHaveBeenCalled();
      bridged.destroy();
    } finally {
      warned.mockRestore();
    }
  });

  it('is told the reader by the way to a member of a kind its schema does not allow, and by the first of two faults', () => {
    const transport = new FaultyTransport({ channels: BRIDGED_CHANNELS });
    const { seen } = collect(
      new Bus(transport, DEFAULT_CLIENT_TIMING).frames('job:fail'),
    );
    // What a peer might send: what the payload's type says it cannot be.
    const numbered = { ...failed };
    Reflect.set(numbered, 'error', 1998);
    const twice = withNoJobId();
    Reflect.set(twice, 'error', 1998);
    void transport.emit('job:fail', numbered);
    void transport.emit('job:fail', twice);

    expect(seen).toStrictEqual([
      new Refused({
        channel: 'job:fail',
        member: 'payload.error',
        reason: 'malformed',
        payload: numbered,
      }),
      new Refused({
        channel: 'job:fail',
        member: 'payload.jobId',
        reason: 'lacks',
        payload: twice,
      }),
    ]);
  });
});

describe('heard: one thing a transport carried, read as its channel\'s', () => {
  it('gives what a typed read of the channel gives for it', () => {
    const transport = new FaultyTransport({ channels: BRIDGED_CHANNELS });
    const carried = collect(transport.frames('beckon:focus'));
    const typed = collect(
      new Bus(transport, DEFAULT_CLIENT_TIMING).frames('beckon:focus'),
    );
    void transport.emit(
      'beckon:focus',
      { resourceId: RID, annotationId: annotationId('ann-1') },
      { correlationId: 'c-1' },
    );
    // What a peer might send: what the payload's type says it cannot be.
    const numbered = { resourceId: RID, annotationId: annotationId('ann-1') };
    Reflect.set(numbered, 'resourceId', 1998);
    void transport.emit('beckon:focus', numbered);

    expect(typed.seen).toHaveLength(2);
    expect(
      carried.seen.map((frame) => heard('beckon:focus', frame)),
    ).toStrictEqual(typed.seen);
  });

  it('throws for a refusal that names another channel: it is never read as this one\'s', () => {
    const refusal = new Refused({
      channel: 'job:fail',
      member: 'payload',
      reason: 'malformed',
      payload: null,
    });
    expect(() => heard('beckon:focus', { payload: refusal })).toThrow(
      new TransportError(
        'a frame on job:fail read as one on beckon:focus',
        'error',
      ),
    );
    expect(heard('job:fail', { payload: refusal })).toBe(refusal);
  });
});

describe("Bus.frames: a channel of a resource's scope", () => {
  it("holds the resource's scope for as long as it is read, and gives that resource's frames only", () => {
    const transport = new FaultyTransport({ channels: BRIDGED_CHANNELS });
    // A stream carries every scope it holds on the one channel: another
    // reader holds another resource's, so its events are there too.
    transport.subscribeToResource(OTHER);
    const stream = collect(transport.frames('mark:archived'));
    const holding = transport.subscribeToResource.bind(transport);
    const leave = vi.fn();
    const held = vi
      .spyOn(transport, 'subscribeToResource')
      .mockImplementation((resource) => {
        const release = holding(resource);
        return () => {
          leave();
          release();
        };
      });
    const reading = collect(
      new Bus(transport, DEFAULT_CLIENT_TIMING).frames('mark:archived', RID),
    );
    expect(held).toHaveBeenCalledExactlyOnceWith(RID);

    void transport.emit('mark:archived', archived(RID), { scope: RID });
    void transport.emit('mark:archived', archived(OTHER), { scope: OTHER });
    expect(stream.seen.map((frame) => frame.scope)).toEqual([RID, OTHER]);
    expect(
      reading.seen
        .map(delivered)
        .map((frame) => [frame.payload.id, frame.scope]),
    ).toEqual([['evt-res-1', RID]]);
    expect(leave).not.toHaveBeenCalled();

    reading.stop();
    expect(leave).toHaveBeenCalledOnce();
    // Its scope is let go, so the stream carries that resource's events no more.
    void transport.emit('mark:archived', archived(RID), { scope: RID });
    expect(stream.seen).toHaveLength(2);
    expect(reading.seen).toHaveLength(1);
  });

  it('holds no scope until it is read', () => {
    const transport = new FaultyTransport({ channels: BRIDGED_CHANNELS });
    const held = vi.spyOn(transport, 'subscribeToResource');

    new Bus(transport, DEFAULT_CLIENT_TIMING).frames('mark:archived', RID);

    expect(held).not.toHaveBeenCalled();
  });

  it('refuses a channel of no scope read for a resource: it would hold a scope and hear nothing', () => {
    const transport = new FaultyTransport({ channels: BRIDGED_CHANNELS });
    const held = vi.spyOn(transport, 'subscribeToResource');

    const bus = new Bus(transport, DEFAULT_CLIENT_TIMING);
    // @ts-expect-error — beckon:hover is no resource's channel
    expect(() => bus.frames('beckon:hover', RID)).toThrow(TypeError);
    expect(held).not.toHaveBeenCalled();
  });
});

describe('Bus.emit', () => {
  it('sends on the transport, envelope and all, and gives what the transport counted', async () => {
    const transport = new FaultyTransport({ channels: BRIDGED_CHANNELS });
    const { seen } = collect(transport.frames('beckon:sparkle'));

    const count = await new Bus(transport, DEFAULT_CLIENT_TIMING).emit(
      'beckon:sparkle',
      { annotationId: annotationId('ann-1') },
      { correlationId: 'c-2' },
    );

    expect(count).toBe(1);
    expect(seen.map((frame) => frame.correlationId)).toEqual(['c-2']);
  });
});

describe('asDeclared', () => {
  it('holds a payload to its shape without the stamps its type does not declare, which a closed object does not name', () => {
    const gap = {
      scope: resourceId('res-1'),
      lastSeenId: 'e-1',
      reason: 'scope-mismatch' as const,
    };
    const stamped = {
      ...gap,
      _userId: 'did:web:example.org:users:a',
      _roles: ['admin'],
    };
    expect(asDeclared('bus:resume-gap', stamped, {})).toStrictEqual(gap);
    const more = { ...gap, more: 1 };
    expect(
      asDeclared('bus:resume-gap', more, {
        scope: resourceId('res-2'),
        correlationId: 'c-1',
      }),
    ).toStrictEqual(
      new Refused({
        channel: 'bus:resume-gap',
        member: 'payload.more',
        reason: 'malformed',
        payload: more,
        scope: resourceId('res-2'),
        correlationId: 'c-1',
      }),
    );
  });
});
