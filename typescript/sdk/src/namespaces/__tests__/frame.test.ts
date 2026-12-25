/**
 * Frame — schema-layer flow tests.
 *
 * Frame is the eighth flow's surface. Two writes:
 * `frame:add-entity-type` (vocabulary) and `frame:add-tag-schema`
 * (structural-analysis schemas — runtime-registered per KB).
 *
 * Writes are **confirmed**: each method goes through `Bus.request`, emitting the
 * command (with a generated `correlationId`) and awaiting the gateway's
 * correlation-keyed `*-add-ok` / `*-add-failed` reply. These tests pin the wire
 * shape of each write, the sequential batch behavior of `addEntityTypes`, that
 * each gives what the knowledge base says it changed, and — the reason the
 * writes are confirmed — that a gateway failure **rejects** rather than being
 * silently dropped.
 */

import { describe, it, expect, beforeEach, vi } from 'vitest';
import { Frame } from '../frame';
import { EventBus, DEFAULT_CLIENT_TIMING, Bus } from '@xynolog/core';
import type { EventMap, ITransport, TagSchema } from '@xynolog/core';
import { inMemoryTransport } from '../../__tests__/helpers/in-memory-transport';

// command channel → its confirmed-write reply channels
const REPLY_FOR: Record<string, { ok: string; failed: string }> = {
  'frame:add-entity-type': {
    ok: 'frame:entity-type-add-ok',
    failed: 'frame:entity-type-add-failed',
  },
  'frame:add-tag-schema': {
    ok: 'frame:tag-schema-add-ok',
    failed: 'frame:tag-schema-add-failed',
  },
};

/** What one request is answered: whether it changed the vocabulary, or a failure. */
type Answer = boolean | 'fails';

/**
 * Mock transport that auto-replies to each command on its reply channel,
 * echoing the `correlationId` Bus.request generated — so a `Bus.request` write
 * resolves (or, answered `'fails'`, rejects) deterministically. The requests
 * are answered with `answers`, one each, in order.
 */
function createMockTransport(answers: Answer[]): {
  transport: ITransport;
  emitSpy: ReturnType<typeof vi.fn>;
} {
  const bus = new EventBus();
  const unsaid = [...answers];

  const emitSpy = vi.fn(
    async (
      channel: string,
      _payload: Record<string, unknown>,
      envelope?: { correlationId?: string },
    ) => {
      const correlationId = envelope?.correlationId;
      const reply = REPLY_FOR[channel];
      if (reply) {
        const answer = unsaid.shift();
        if (answer === undefined)
          throw new Error(`${channel} is asked more than it is answered`);
        const target = (
          answer === 'fails' ? reply.failed : reply.ok
        ) as keyof EventMap;
        // The subscription is already live (Bus.request subscribes before emitting),
        // so a synchronous push is delivered to the awaiting take(1).
        bus.emit(
          target,
          (answer === 'fails'
            ? { message: 'gateway add failed' }
            : { response: { changed: answer } }) as EventMap[typeof target],
          { correlationId },
        );
      }
    },
  );

  const transport = inMemoryTransport({
    bus,
    onEmit: (channel, payload, envelope) => {
      void emitSpy(
        channel as string,
        payload as Record<string, unknown>,
        envelope,
      );
    },
  });

  return { transport, emitSpy };
}

/** A Frame whose requests are answered with `answers`, and what it emits. */
function answered(...answers: Answer[]) {
  const { transport, emitSpy } = createMockTransport(answers);
  return {
    frame: new Frame(new Bus(transport, DEFAULT_CLIENT_TIMING)),
    emitSpy,
  };
}

describe('Frame', () => {
  let frame: Frame;
  let emitSpy: ReturnType<typeof vi.fn>;

  beforeEach(() => {
    ({ frame, emitSpy } = answered(true, true, true));
  });

  it('addEntityType() emits frame:add-entity-type with the tag (+ a correlationId) and resolves on the ok reply', async () => {
    await frame.addEntityType('Person');
    expect(emitSpy).toHaveBeenCalledTimes(1);
    expect(emitSpy).toHaveBeenCalledWith(
      'frame:add-entity-type',
      expect.objectContaining({ tag: 'Person' }),
      expect.objectContaining({ correlationId: expect.any(String) }),
    );
  });

  it('addEntityTypes() emits one event per type, preserving order', async () => {
    await frame.addEntityTypes(['Person', 'Organization', 'Location']);
    expect(emitSpy).toHaveBeenCalledTimes(3);
    expect(emitSpy).toHaveBeenNthCalledWith(
      1,
      'frame:add-entity-type',
      expect.objectContaining({ tag: 'Person' }),
      expect.objectContaining({ correlationId: expect.any(String) }),
    );
    expect(emitSpy).toHaveBeenNthCalledWith(
      2,
      'frame:add-entity-type',
      expect.objectContaining({ tag: 'Organization' }),
      expect.objectContaining({ correlationId: expect.any(String) }),
    );
    expect(emitSpy).toHaveBeenNthCalledWith(
      3,
      'frame:add-entity-type',
      expect.objectContaining({ tag: 'Location' }),
      expect.objectContaining({ correlationId: expect.any(String) }),
    );
  });

  it('addEntityTypes([]) is a no-op', async () => {
    expect(await frame.addEntityTypes([])).toEqual([]);
    expect(emitSpy).not.toHaveBeenCalled();
  });

  it('REJECTS when the gateway replies *-add-failed — a remote add-failure is not silently dropped', async () => {
    const failing = answered('fails').frame;
    await expect(failing.addEntityType('Person')).rejects.toThrow(
      /gateway add failed/,
    );
  });

  it.each([true, false])(
    'addEntityType() gives whether the vocabulary changed: %s',
    async (changed) => {
      expect(await answered(changed).frame.addEntityType('Person')).toBe(
        changed,
      );
    },
  );

  it('addEntityTypes() gives the types that were new, in the order they were given', async () => {
    const added = await answered(
      true,
      false,
      true,
      false,
    ).frame.addEntityTypes(['Place', 'Person', 'Event', 'Place']);
    expect(added).toEqual(['Place', 'Event']);
  });

  it('addEntityTypes() asks for none after the first that fails', async () => {
    const failing = answered(true, 'fails', true);
    await expect(
      failing.frame.addEntityTypes(['Place', 'Person', 'Event']),
    ).rejects.toThrow(/gateway add failed/);
    expect(failing.emitSpy).toHaveBeenCalledTimes(2);
  });

  describe('addTagSchema()', () => {
    const TEST_SCHEMA: TagSchema = {
      id: 'test-schema',
      name: 'Test Schema',
      description: 'A schema for unit tests.',
      domain: 'test',
      tags: [
        { name: 'A', description: 'cat A', examples: ['ex1'] },
        { name: 'B', description: 'cat B', examples: ['ex2'] },
      ],
    };

    it('emits frame:add-tag-schema with the schema payload verbatim', async () => {
      await frame.addTagSchema(TEST_SCHEMA);
      expect(emitSpy).toHaveBeenCalledTimes(1);
      // The wire shape is `{ schema: TagSchema }` (+ correlationId) — `_userId`
      // is injected by the gateway, never set by the SDK.
      expect(emitSpy).toHaveBeenCalledWith(
        'frame:add-tag-schema',
        expect.objectContaining({ schema: TEST_SCHEMA }),
        expect.objectContaining({ correlationId: expect.any(String) }),
      );
    });

    it.each([true, false])(
      'gives whether the vocabulary changed: %s',
      async (changed) => {
        expect(await answered(changed).frame.addTagSchema(TEST_SCHEMA)).toBe(
          changed,
        );
      },
    );

    it('does not deep-copy or mutate the schema before emission', async () => {
      const before = JSON.stringify(TEST_SCHEMA);
      await frame.addTagSchema(TEST_SCHEMA);
      expect(JSON.stringify(TEST_SCHEMA)).toBe(before);
      // Same reference reaches the transport — Bus.request spreads the payload
      // shallowly, so `schema` is not cloned.
      const [, payload] = emitSpy.mock.calls[0];
      expect((payload as { schema: TagSchema }).schema).toBe(TEST_SCHEMA);
    });
  });
});
