/**
 * Acceptance for `@xynolog/sdk/testing`.
 *
 * The acceptance scenario is the one a hand-rolled mock gets wrong: a
 * two-state model of a three-outcome contract. Here it runs
 * on the REAL cache and REAL Bus.request over the scriptable transport —
 * no hand-rolled mock anywhere in this file. The cache's own breadcrumbs
 * ([cache RETRY] / [cache IDLE]) are asserted as proof the real path ran.
 */

import { describe, it, expect, vi, afterEach } from 'vitest';
import {
  BusRequestError,
  DEFAULT_CLIENT_TIMING,
  DEFAULT_TRANSPORT_TIMING,
  TransportError,
  resourceId,
  type ByteSource,
  type PutBinaryRequest,
} from '@xynolog/core';
import {
  createTestClient,
  createTestSession,
  inMemoryContent,
} from '../testing';

afterEach(() => {
  vi.restoreAllMocks();
});

describe('createTestClient', () => {
  it('acceptance: entityTypes() through B14 exhaustion surfaces the B15 `failed` state on the real cache', async () => {
    // Every reply dropped; the small busRequestTimeoutMs (threaded client → browse)
    // keeps B14's chain in test time. First fetch times out → [cache RETRY]
    // → retry times out → [cache IDLE] + B15: the observers see `failed`.
    const { client } = createTestClient({
      // The gateway ANSWERS (scripted here); the wire eats every reply. Both
      // halves matter: `drop-reply` still consumes the gateway's answer, so
      // leaving it unscripted would fail on the refusing default instead of
      // on the timeout this test is about.
      transport: {
        schedule: [{ kind: 'drop-reply' }],
        makeResponse: () => ({ entityTypes: [] }),
      },
      timing: { ...DEFAULT_CLIENT_TIMING, busRequestTimeoutMs: 40 },
    });
    const warnSpy = vi.spyOn(console, 'warn').mockImplementation(() => {});

    const states: Array<{ status: string; error?: unknown }> = [];
    const sub = client.browse.entityTypes().subscribe((s) => states.push(s));

    await vi.waitFor(
      () => expect(states[states.length - 1]!.status).toBe('failed'),
      { timeout: 2_000 },
    );

    // Three-outcome contract, third outcome: failed is an EMISSION —
    // typed, in-stream, and the subscription stays alive.
    expect(states.some((s) => s.status === 'ready')).toBe(false);
    expect(
      (states[states.length - 1] as { error: unknown }).error,
    ).toBeInstanceOf(BusRequestError);

    // The real pathway's own breadcrumbs — a hand-rolled mock cannot fake
    // these into existence.
    const warns = warnSpy.mock.calls.map((c: unknown[]) => String(c[0]));
    expect(warns.some((w) => w.includes('[cache RETRY]'))).toBe(true);
    expect(warns.some((w) => w.includes('[cache IDLE]'))).toBe(true);

    sub.unsubscribe();
    client.dispose();
  });

  it('delivers a scripted reply through the real cache when the wire is healthy', async () => {
    const { client, transport } = createTestClient({
      timing: DEFAULT_CLIENT_TIMING,
      transport: {
        makeResponse: (op) =>
          op === 'browse:entity-types-requested'
            ? { entityTypes: ['Person', 'Place'] }
            : {},
      },
    });

    const values: string[][] = [];
    const sub = client.browse.entityTypes().subscribe((s) => {
      if (s.status === 'ready') values.push(s.value);
    });

    await vi.waitFor(() => expect(values).toHaveLength(1));
    expect(values[0]).toEqual(['Person', 'Place']);

    // The transport handed back is the FaultyTransport itself — its
    // accounting surface is the test's accounting surface.
    expect(transport.requestLog).toHaveLength(1);
    expect(transport.requestLog[0]!.channel).toBe(
      'browse:entity-types-requested',
    );

    sub.unsubscribe();
    client.dispose();
  });

  it('refuses a read of an anchored text no test gave it, and asks nothing of the bus', async () => {
    const { client, transport } = createTestClient({
      timing: DEFAULT_CLIENT_TIMING,
    });

    await expect(
      client.browse.resourceAnchoredText(resourceId('res-1')),
    ).rejects.toThrow('no anchored text for res-1');
    // A read of content: the double's content transport is asked, not the bus.
    expect(transport.requestLog).toHaveLength(0);

    client.dispose();
  });
});

describe('createTestSession', () => {
  it('wires a REAL XynologSession over the same scriptable transport', async () => {
    const { session, client, transport, storage } = createTestSession({
      timing: DEFAULT_CLIENT_TIMING,
      transportTiming: DEFAULT_TRANSPORT_TIMING,
    });

    // Real session, real client, same transport instance — one scripting
    // surface end to end.
    expect(session.client).toBe(client);
    expect(client.transport).toBe(transport);
    expect(typeof session.id).toBe('string');
    expect(session.kb.id).toBeTruthy();

    // No stored token was seeded → the initial validation settles cleanly.
    await session.ready;
    expect(storage.get(`xynolog.session.${session.kb.id}`)).toBeNull();

    client.dispose();
    session.dispose();
  });
});

describe('inMemoryContent', () => {
  const upload = (file: ByteSource): PutBinaryRequest => ({
    name: 'Every byte',
    file,
    format: 'image/png',
    storageUri: 'file://uploads/every-byte.png',
    language: 'en',
  });

  /**
   * A source the double opens, of `size` bytes, stating `length`: `tally`
   * counts its openings and how many of them were released, read through or
   * cancelled.
   */
  const counted = (
    size: number,
    length: number,
  ): { source: ByteSource; tally: { opened: number; released: number } } => {
    const tally = { opened: 0, released: 0 };
    const open = (): ReadableStream<Uint8Array> => {
      tally.opened += 1;
      let given = false;
      return new ReadableStream<Uint8Array>({
        pull(controller) {
          if (given) {
            tally.released += 1;
            controller.close();
            return;
          }
          given = true;
          controller.enqueue(new Uint8Array(size));
        },
        cancel() {
          tally.released += 1;
        },
      });
    };
    return { source: { open, length }, tally };
  };

  /** A source the double opens that fails as `fails` says. */
  const failing = (
    fails: 'opened' | 'read',
  ): { source: ByteSource; opened: () => number } => {
    let opened = 0;
    return {
      source: {
        open: () => {
          opened += 1;
          if (fails === 'opened') throw new Error('the disk went away');
          let given = false;
          return new ReadableStream<Uint8Array>({
            pull(controller) {
              if (given) {
                controller.error(new Error('the disk went away'));
                return;
              }
              given = true;
              controller.enqueue(new Uint8Array(1024));
            },
          });
        },
        length: 2048,
      },
      opened: () => opened,
    };
  };

  for (const fails of ['opened', 'read'] as const) {
    it(`fails a source that cannot be ${fails} with a TransportError coded error, its cause the source's own`, async () => {
      const { source, opened } = failing(fails);

      const failure = await inMemoryContent()
        .putBinary(upload(source))
        .catch((error: unknown) => error);

      expect(failure).toBeInstanceOf(TransportError);
      expect(failure).toMatchObject({
        code: 'error',
        message: "the upload's source could not be read: the disk went away",
      });
      expect((failure as Error).cause).toEqual(new Error('the disk went away'));
      expect(opened()).toBe(1);
    });
  }

  for (const [gives, states, cause] of [
    [1024, 1025, 'it gave 1024 bytes, and states 1025'],
    [1024, 1023, 'it gave more bytes than the 1023 it states'],
  ] as const) {
    it(`fails a source that gives ${gives} bytes and states ${states} with a TransportError coded error, and releases its opening`, async () => {
      const { source, tally } = counted(gives, states);

      const failure = await inMemoryContent()
        .putBinary(upload(source))
        .catch((error: unknown) => error);

      expect(failure).toBeInstanceOf(TransportError);
      expect(failure).toMatchObject({
        code: 'error',
        message: `the upload's source could not be read: ${cause}`,
      });
      expect((failure as Error).cause).toEqual(new Error(cause));
      expect(tally).toEqual({ opened: 1, released: 1 });
    });
  }

  it('stores a source read through to the length it states, and releases its opening', async () => {
    const { source, tally } = counted(1024, 1024);
    const content = inMemoryContent();

    const { resourceId: stored } = await content.putBinary(upload(source));

    expect((await content.getBinary(stored)).data.length).toBe(1024);
    expect(tally).toEqual({ opened: 1, released: 1 });
  });
});
