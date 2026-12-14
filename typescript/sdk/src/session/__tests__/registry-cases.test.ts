/**
 * When a registry takes two endpoints for one place, the order it shows the
 * resources open in a knowledge base in, what activating a knowledge base
 * does, what signing out of one and removing one do, and what it does when
 * another context writes what it keeps: seven tables,
 * protocol/specs/src/session/registry-cases.json, run by every SDK.
 */

import { skip } from 'rxjs';
import { describe, it, expect, vi, inject } from 'vitest';
import {
  ACTIVE_KEY,
  AccessToken,
  DEFAULT_CLIENT_TIMING,
  DEFAULT_TRANSPORT_TIMING,
  LAST_VIEWED_RESOURCE_BY_KB_KEY,
  OPEN_RESOURCES_BY_KB_KEY,
  SESSION_KEY_PREFIX,
  STORAGE_KEY,
  kbDid,
  resourceId,
  type KbEndpoint,
  type KnowledgeBase,
  type OpenResource,
  type StoredSession,
} from '@xynolog/core';
import { createTestSession } from '../../testing';
import { UnknownKbError } from '../errors';
import { sortOpenResources } from '../open-resource';
import {
  InMemorySessionStorage,
  type SessionStorage,
} from '../session-storage';
import { XynologBrowser, samePlace } from '../xynolog-browser';
import {
  SharedStorage,
  TEST_REVOCATION_ENDPOINT,
  TEST_TOKEN_ENDPOINT,
  freshJwt,
  storageKey,
  testSession,
} from './test-storage-helpers';
import * as protocolData from '@xynolog/core/protocol-data';

const table = protocolData.sessionRegistryCases(inject('protocol'));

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
  did: kbDid(`example.org:${id}`),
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
      // Each sign-in it forgets is revoked at its issuer, by a removal as by
      // a sign-out, whether or not the registry holds an entry of it.
      await vi.waitFor(() =>
        expect(revoked).toEqual(
          stored
            .filter((id) => !storedAfter.includes(id))
            .map((id) => `refresh-${id}`),
        ),
      );
      publishing.unsubscribe();
      await browser.dispose();
    },
  );
});

describe('the revocation a sign-out or a removal asks of the issuer, in the background and as a best effort', () => {
  /** A registry of kb-a, signed in to with `session`, whose issuer answers a revocation as `issuer` does. */
  function signedIn(session: StoredSession, issuer: () => Promise<Response>) {
    const storage = new SharedStorage();
    storage.set(STORAGE_KEY, JSON.stringify([registeredKb('kb-a')]));
    storage.set(storageKey('kb-a'), JSON.stringify(session));
    storage.set(ACTIVE_KEY, 'kb-a');
    const asked: string[] = [];
    const browser = registryOver(storage, async (input) => {
      const url = input instanceof Request ? input.url : String(input);
      asked.push(url);
      return url === TEST_REVOCATION_ENDPOINT
        ? issuer()
        : new Response(null, { status: 200 });
    });
    return { storage, browser, asked };
  }

  /** What a registry over `storage` holds and keeps once it has forgotten kb-a. */
  const after = (storage: SharedStorage, browser: XynologBrowser) => ({
    registered: browser.kbs$.getValue().map((kb) => kb.id),
    stored: storage.get(storageKey('kb-a')),
    active: browser.activeKbId$.getValue(),
  });

  /** Forget kb-a `by` a sign-out or a removal, and wait for the knowledge base it then holds active. */
  const forget = async (
    by: 'signOut' | 'removal',
    browser: XynologBrowser,
  ): Promise<void> => {
    if (by === 'signOut') await browser.signOut('kb-a');
    else browser.removeKb('kb-a');
    await vi.waitFor(() =>
      expect(browser.activeKbId$.getValue()).toBe(
        by === 'signOut' ? 'kb-a' : null,
      ),
    );
  };

  it.each(['signOut', 'removal'] as const)(
    '%s: a sign-in that states no revocation endpoint is revoked nowhere',
    async (by) => {
      const unstated: StoredSession = {
        access: AccessToken(freshJwt()),
        refresh: 'refresh-a',
        clientId: 'xynolog-browser',
        tokenEndpoint: TEST_TOKEN_ENDPOINT,
      };
      const { browser, asked } = signedIn(
        unstated,
        async () => new Response(null, { status: 200 }),
      );
      await forget(by, browser);
      await new Promise((resolve) => setTimeout(resolve, 20));
      expect(asked).not.toContain(TEST_REVOCATION_ENDPOINT);
      await browser.dispose();
    },
  );

  it.each(['signOut', 'removal'] as const)(
    '%s: an issuer that refuses changes nothing the forgetting held or kept',
    async (by) => {
      const { storage, browser, asked } = signedIn(
        testSession(freshJwt(), 'refresh-a'),
        async () =>
          new Response('{"error":"invalid_request"}', { status: 400 }),
      );
      await forget(by, browser);
      const forgotten = after(storage, browser);
      await vi.waitFor(() => expect(asked).toContain(TEST_REVOCATION_ENDPOINT));
      await new Promise((resolve) => setTimeout(resolve, 20));
      expect(after(storage, browser)).toEqual(forgotten);
      expect(forgotten.stored).toBeNull();
      await browser.dispose();
    },
  );

  it.each(['signOut', 'removal'] as const)(
    '%s: an issuer that never answers delays nothing, and changes nothing',
    async (by) => {
      const { storage, browser, asked } = signedIn(
        testSession(freshJwt(), 'refresh-a'),
        () => new Promise<Response>(() => {}),
      );
      await forget(by, browser);
      // Forgotten already, while the issuer has still not answered.
      await vi.waitFor(() => expect(asked).toContain(TEST_REVOCATION_ENDPOINT));
      const forgotten = after(storage, browser);
      expect(forgotten.stored).toBeNull();
      expect(forgotten.registered).toEqual(by === 'signOut' ? ['kb-a'] : []);
      await new Promise((resolve) => setTimeout(resolve, 20));
      expect(after(storage, browser)).toEqual(forgotten);
      await browser.dispose();
    },
  );
});

/** A sign-in stored for `id`, as a sign-in to it writes one. */
const signInOf = (id: string): string =>
  JSON.stringify(testSession(freshJwt(), `refresh-${id}`));

describe('what a registry does when another context writes what it keeps, as the shared table states it', () => {
  it.each(table.writtenElsewhere)(
    '$why',
    async ({
      registered,
      stored,
      active,
      registeredThen,
      storedThen,
      activeThen,
      rewritten,
      registeredAfter,
      activeAfter,
      sessionAfter,
    }) => {
      const here = new SharedStorage();
      const there = here.context();
      here.set(STORAGE_KEY, JSON.stringify(registered.map(registeredKb)));
      for (const id of stored) here.set(storageKey(id), signInOf(id));
      if (active !== null) here.set(ACTIVE_KEY, active);
      const browser = registryOver(here);
      await vi.waitFor(() =>
        expect(browser.sessionActivating$.getValue()).toBe(false),
      );
      // Its session of `active` is open when a sign-in is stored for it: a
      // registry opens one at its start whether or not, and its own sign-out
      // leaves it active with none.
      if (active !== null && !stored.includes(active))
        await browser.signOut(active);
      expect(browser.activeKbId$.getValue()).toBe(active);
      expect(browser.activeSession$.getValue() !== null).toBe(
        active !== null && stored.includes(active),
      );

      for (const id of stored)
        if (!storedThen.includes(id)) there.delete(storageKey(id));
      for (const id of storedThen)
        if (!stored.includes(id)) there.set(storageKey(id), signInOf(id));
      if (registeredThen.join() !== registered.join())
        there.set(
          STORAGE_KEY,
          JSON.stringify(registeredThen.map(registeredKb)),
        );
      if (activeThen !== active) {
        if (activeThen === null) there.delete(ACTIVE_KEY);
        else there.set(ACTIVE_KEY, activeThen);
      }
      for (const id of rewritten) there.set(storageKey(id), signInOf(id));

      await vi.waitFor(() => {
        expect(browser.sessionActivating$.getValue()).toBe(false);
        expect(browser.kbs$.getValue().map((kb) => kb.id)).toEqual(
          registeredAfter,
        );
        expect(browser.activeKbId$.getValue()).toBe(activeAfter);
        expect(browser.activeSession$.getValue() !== null).toBe(sessionAfter);
      });
      // It keeps under `activeKey` only an activation of its own: another
      // context's write of it stays.
      expect(here.get(ACTIVE_KEY)).toBe(
        activeAfter !== active ? activeAfter : activeThen,
      );
      await browser.dispose();
    },
  );
});

/** Storage holding kb-a registered, signed in to and active, and `key` holding `kept` for it; and the registry over it, once its session is open. */
const signedInTo = async (
  key: string,
  kept: unknown,
): Promise<{ browser: XynologBrowser; there: SharedStorage }> => {
  const here = new SharedStorage();
  const there = here.context();
  here.set(STORAGE_KEY, JSON.stringify([registeredKb('kb-a')]));
  here.set(storageKey('kb-a'), signInOf('kb-a'));
  here.set(ACTIVE_KEY, 'kb-a');
  here.set(key, JSON.stringify({ 'kb-a': kept }));
  const browser = registryOver(here);
  await vi.waitFor(() => {
    expect(browser.sessionActivating$.getValue()).toBe(false);
    expect(browser.activeSession$.getValue()).not.toBeNull();
  });
  return { browser, there };
};

/** Another context writing `written` under `key`, or deleting it for null. */
const writeElsewhere = (
  there: SharedStorage,
  key: string,
  written: string | null,
): void => {
  if (written === null) there.delete(key);
  else there.set(key, written);
};

describe('what a registry shows open when another context writes it, as the shared table states it', () => {
  it.each(table.openWrittenElsewhere)(
    '$why',
    async ({ open, written, shown }) => {
      const { browser, there } = await signedInTo(
        OPEN_RESOURCES_BY_KB_KEY,
        open,
      );
      expect(browser.openResources$.getValue().map((r) => r.id)).toEqual(
        (open as { id: string }[]).map((r) => r.id),
      );

      writeElsewhere(there, OPEN_RESOURCES_BY_KB_KEY, written);

      expect(browser.openResources$.getValue().map((r) => r.id)).toEqual(shown);
      await browser.dispose();
    },
  );
});

describe('what a registry holds as last viewed when another context writes it, as the shared table states it', () => {
  it.each(table.viewedWrittenElsewhere)(
    '$why',
    async ({ viewed, written, viewedAfter }) => {
      const { browser, there } = await signedInTo(
        LAST_VIEWED_RESOURCE_BY_KB_KEY,
        viewed,
      );
      expect(browser.lastViewedResource$.getValue()).toBe(viewed);

      writeElsewhere(there, LAST_VIEWED_RESOURCE_BY_KB_KEY, written);

      expect(browser.lastViewedResource$.getValue()).toBe(viewedAfter);
      await browser.dispose();
    },
  );
});
