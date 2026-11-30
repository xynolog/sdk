/**
 * When a registry takes two endpoints for one place, the order it shows the
 * resources open in a knowledge base in, and what activating a knowledge base
 * does: three tables, protocol/specs/src/session/registry-cases.json, run by
 * every SDK.
 */

import { describe, it, expect } from 'vitest';
import {
  ACTIVE_KEY,
  DEFAULT_CLIENT_TIMING,
  DEFAULT_TRANSPORT_TIMING,
  STORAGE_KEY,
  resourceId,
  type KbEndpoint,
  type KnowledgeBase,
  type OpenResource,
} from '@xynolog/core';
import { createTestSession } from '../../testing';
import { UnknownKbError } from '../errors';
import { sortOpenResources } from '../open-resource';
import { InMemorySessionStorage } from '../session-storage';
import { XynologBrowser, samePlace } from '../xynolog-browser';
import { table } from '../../__tests__/cases/session_registry_cases';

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
      const browser = new XynologBrowser({
        storage,
        sessionFactory: ({ kb }) =>
          createTestSession({
            kb,
            timing: DEFAULT_CLIENT_TIMING,
            transportTiming: DEFAULT_TRANSPORT_TIMING,
          }).session,
        clientTiming: DEFAULT_CLIENT_TIMING,
        transportTiming: DEFAULT_TRANSPORT_TIMING,
      });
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
