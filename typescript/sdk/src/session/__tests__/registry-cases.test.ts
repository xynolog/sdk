/**
 * When a registry takes two endpoints for one place, the order it shows the
 * resources open in a knowledge base in, what activating a knowledge base
 * does, and what signing out of one and removing one do: four tables,
 * protocol/specs/src/session/registry-cases.json, run by every SDK.
 */

import { skip } from 'rxjs';
import { describe, it, expect, vi } from 'vitest';
import {
  ACTIVE_KEY,
  DEFAULT_CLIENT_TIMING,
  DEFAULT_TRANSPORT_TIMING,
  SESSION_KEY_PREFIX,
  STORAGE_KEY,
  resourceId,
  type KbEndpoint,
  type KnowledgeBase,
  type OpenResource,
} from '@xynolog/core';
import { createTestSession } from '../../testing';
import { UnknownKbError } from '../errors';
import { sortOpenResources } from '../open-resource';
import {
  InMemorySessionStorage,
  type SessionStorage,
} from '../session-storage';
import { XynologBrowser, samePlace } from '../xynolog-browser';
import { table } from '../../__tests__/cases/session_registry_cases';
import {
  SharedStorage,
  TEST_REVOCATION_ENDPOINT,
  freshJwt,
  storageKey,
  testSession,
} from './test-storage-helpers';

/** The registry over `storage`, whose sessions reach no gateway. */
const registryOver = (
  storage: SessionStorage,
  fetch?: typeof globalThis.fetch,
): XynologBrowser =>
  new XynologBrowser({
    storage,
    sessionFactory: ({ kb }) =>
      createTestSession({
        kb,
        timing: DEFAULT_CLIENT_TIMING,
        transportTiming: DEFAULT_TRANSPORT_TIMING,
      }).session,
    ...(fetch === undefined ? {} : { fetch }),
    clientTiming: DEFAULT_CLIENT_TIMING,
    transportTiming: DEFAULT_TRANSPORT_TIMING,
  });

/** A knowledge base the registry holds an entry of, by its id. */
const registeredKb = (id: string): KnowledgeBase => ({
  id,
  label: id,
  did: `did:web:example.org:${id}`,
  endpoint: { kind: 'http', host: 'localhost', port: 4000, protocol: 'http' },
});

describe('one place, as the shared table states it', () => {
  it.each(table.cases)('$why', ({ one, other, samePlace: same }) => {
    const a = one as KbEndpoint;
    const b = other as KbEndpoint;
    expect(samePlace(a, b)).toBe(same);
    expect(samePlace(b, a)).toBe(same);
  });
});

describe('the order open resources are shown in, as the shared table states it', () => {
  it.each(table.openResourceOrder)('$why', ({ open, shown }) => {
    const kept = open.map((entry) => {
      const stated = entry as Omit<OpenResource, 'id'> & { id: string };
      return { ...stated, id: resourceId(stated.id) };
    });
    expect(sortOpenResources(kept).map((entry) => entry.id)).toEqual(shown);
  });
});

describe('what activating a knowledge base does, as the shared table states it', () => {
  it.each(table.activations)(
    '$why',
    async ({ registered, active, activates, refused, activeAfter }) => {
      const storage = new InMemorySessionStorage();
      storage.set(STORAGE_KEY, JSON.stringify(registered.map(registeredKb)));
      if (active !== null) storage.set(ACTIVE_KEY, active);
      const browser = registryOver(storage);
      // A registry that holds entries activates one as it starts: none is
      // active once it is told so.
      if (active === null) await browser.setActiveKb(null);
      expect(browser.activeKbId$.getValue()).toBe(active);

      const activation = browser.setActiveKb(activates);
      if (refused) {
        const refusal = await activation.then(
          () => undefined,
          (error: unknown) => error,
        );
        expect(refusal).toBeInstanceOf(UnknownKbError);
        expect(refusal).toMatchObject({ kbId: activates });
      } else {
        await activation;
      }

      expect(browser.activeKbId$.getValue()).toBe(activeAfter);
      expect(storage.get(ACTIVE_KEY)).toBe(activeAfter);
      expect(browser.kbs$.getValue().map((kb) => kb.id)).toEqual(registered);
      await browser.dispose();
    },
  );
});

describe('what signing out of a knowledge base and removing one do, as the shared table states it', () => {
  /** The ids a sign-in is stored for, in name order. */
  const storedIn = (storage: SharedStorage): string[] =>
    storage
      .keys()
      .filter((key) => key.startsWith(SESSION_KEY_PREFIX))
      .map((key) => key.slice(SESSION_KEY_PREFIX.length))
      .sort();

  it.each(table.forgets)(
    '$by: $why',
    async ({
      by,
      registered,
      stored,
      active,
      forgets,
      refused,
      registeredAfter,
      storedAfter,
      activeAfter,
    }) => {
      const storage = new SharedStorage();
      storage.set(STORAGE_KEY, JSON.stringify(registered.map(registeredKb)));
      for (const id of stored)
        storage.set(
          storageKey(id),
          JSON.stringify(testSession(freshJwt(), `refresh-${id}`)),
        );
      if (active !== null) storage.set(ACTIVE_KEY, active);
      // Each revocation the registry asks of the issuer, by the token it revokes.
      const revoked: string[] = [];
      const browser = registryOver(storage, async (input, init) => {
        const url = input instanceof Request ? input.url : String(input);
        if (url === TEST_REVOCATION_ENDPOINT)
          revoked.push(new URLSearchParams(String(init?.body)).get('token')!);
        return new Response(null, { status: 200 });
      });
      if (active === null) await browser.setActiveKb(null);
      expect(browser.activeKbId$.getValue()).toBe(active);
      let published = 0;
      const publishing = browser.kbs$
        .pipe(skip(1))
        .subscribe(() => (published += 1));
      const kept = new Map(
        storage.keys().map((key) => [key, storage.get(key)]),
      );

      const forgetting =
        by === 'signOut'
          ? browser.signOut(forgets)
          : Promise.resolve().then(() => browser.removeKb(forgets));
      if (refused) {
        const refusal = await forgetting.then(
          () => undefined,
          (error: unknown) => error,
        );
        expect(refusal).toBeInstanceOf(UnknownKbError);
        expect(refusal).toMatchObject({ kbId: forgets });
        expect(
          new Map(storage.keys().map((key) => [key, storage.get(key)])),
          'nothing it keeps changes',
        ).toEqual(kept);
        expect(published, 'nothing is published').toBe(0);
      } else {
        await forgetting;
      }

      expect(browser.kbs$.getValue().map((kb) => kb.id)).toEqual(
        registeredAfter,
      );
      expect(
        (JSON.parse(storage.get(STORAGE_KEY)!) as KnowledgeBase[]).map(
          (kb) => kb.id,
        ),
      ).toEqual(registeredAfter);
      expect(storedIn(storage)).toEqual([...storedAfter].sort());
      await vi.waitFor(() =>
        expect(browser.activeKbId$.getValue()).toBe(activeAfter),
      );
      expect(storage.get(ACTIVE_KEY)).toBe(activeAfter);
      // A sign-out revokes the sign-in it forgets, whether or not the
      // registry holds an entry of it.
      await vi.waitFor(() =>
        expect(revoked).toEqual(
          by === 'signOut' && !refused && stored.includes(forgets)
            ? [`refresh-${forgets}`]
            : [],
        ),
      );
      publishing.unsubscribe();
      await browser.dispose();
    },
  );
});
