/**
 * What a client keeps of one person, and when it is read, written and
 * deleted: one table, protocol/specs/src/session/persisted-cases.json, run by
 * every SDK.
 *
 * `keys` holds the key builders and the generated list of persisted queries,
 * and the client a registry's session makes to reading exactly those keys.
 * `forget` forgets kb-a's saved sign-in over a storage seeded as the table
 * says: by the registry's sign-out, removal or new sign-in, where a client
 * kept for jo is stood in for by one whose closing writes under jo's
 * `resource` key, as the table allows; or by the registry's own session
 * expiring or being refused, over a gateway and an issuer that answer as the
 * row says. `startup`, `crossTab`, `inProcess` and `resumeFrom` run the
 * sessions the HTTP session factory makes — what a registry's sessions are —
 * over a gateway that is `fetch` and nothing else (fake-gateway.ts); the
 * frames `resumeFrom` delivers are res-1's scope's, and where it resumes is
 * read from the next connect, made for another resource's scope. `inProcess`
 * changes kb-a's sign-in through what holds it: for a registry's session,
 * `keptIn`; for the session `XynologSession.fromKept` makes over a storage,
 * the memory sign-in it is given. Either way the sign-in is forgotten, a new
 * one kept in its place, or renewed with other tokens.
 */

import { describe, it, expect, vi, inject } from 'vitest';
import { BehaviorSubject, filter, firstValueFrom, map, take } from 'rxjs';
import {
  ACTIVE_KEY,
  PERSISTED_QUERIES,
  STORAGE_KEY,
  kbDid,
  resourceId,
  DEFAULT_CLIENT_TIMING,
  DEFAULT_TRANSPORT_TIMING,
} from '@xynolog/core';
import type {
  AccessToken,
  KnowledgeBase,
  components,
  BusSubscribeRequest,
} from '@xynolog/core';
import { isReady } from '../../cache';
import { mockAnnotation } from '../../__tests__/fixtures/annotation';
import { createTestClient } from '../../testing';
import { createHttpSessionFactory } from '../http-session-factory';
import { XynologBrowser } from '../xynolog-browser';
import { XynologSession } from '../xynolog-session';
import { createSessionSignals } from '../session-signals';
import type { SessionFactory } from '../session-factory';
import type { SessionStorage } from '../session-storage';
import { MemorySignIn, type SignInKept } from '../sign-in-kept';
import {
  cacheKey,
  getStoredSession,
  keptIn,
  lastEventIdKey,
  personKey,
  sessionKey,
} from '../storage';
import {
  fakeGateway,
  GATEWAY_ENDPOINT,
  refuses,
  renews,
  type FakeGateway,
} from './fake-gateway';
import { SharedStorage, freshJwt, testSession } from './test-storage-helpers';
import * as protocolData from '@xynolog/core/protocol-data';

const table = protocolData.sessionPersistedCases(inject('protocol'));
const stored = protocolData.sessionStored(inject('protocol'));

const personOf = (
  name: string,
): protocolData.SessionPersistedCasesPeopleValue => {
  const person = table.people[name];
  if (person === undefined) throw new Error(`the table names no ${name}`);
  return person;
};
const jo = personOf('jo');

const kbNamed = (id: string): KnowledgeBase => ({
  id,
  label: id,
  did: kbDid(`kb.example.org:${id}`),
  endpoint: GATEWAY_ENDPOINT,
});
const KB_A = kbNamed('kb-a');
const KB_B = kbNamed('kb-b');

/** Every key a person's client keeps on a knowledge base: its stream's places, and each persisted query's. */
const keysOf = (kbId: string, person: string): string[] => [
  lastEventIdKey(kbId, person),
  ...PERSISTED_QUERIES.map((query) => cacheKey(kbId, person, query)),
];

const seed = (
  storage: SessionStorage,
  kept: protocolData.SessionPersistedCasesTable['startupStorage'],
): void => {
  for (const [key, value] of Object.entries(kept)) storage.set(key, value);
};

/**
 * A knowledge base's stored sign-in as a row states it, holding `access`: one
 * naming `person`, one naming nobody, or none. Written as the JSON a
 * registry keeps.
 */
const storeSignIn = (
  storage: SessionStorage,
  kbId: string,
  signedIn: protocolData.SessionPersistedCasesSignedIn,
  person: string,
  access: string,
): void => {
  if (signedIn === 'none') return;
  const signIn = testSession(access, 'refresh-1');
  storage.set(
    sessionKey(kbId),
    JSON.stringify(
      signedIn === 'named' ? { ...signIn, personKey: person } : signIn,
    ),
  );
};

/** A gateway that names whom the table's `whoAmI` names once `release` is called, or cannot be asked. */
const heldGateway = (
  says: protocolData.SessionPersistedCasesStartupItem['gateway'],
): { gateway: FakeGateway; release: () => void } => {
  let release!: () => void;
  const released = new Promise<void>((resolve) => {
    release = resolve;
  });
  const gateway = fakeGateway({
    whoIs: async () => {
      await released;
      if (says === 'unreachable') throw new TypeError('fetch failed');
      return Response.json(table.whoAmI);
    },
    issuer: renews,
    resourceName: 'fresh',
  });
  return { gateway, release };
};

/** A session of `kb` the HTTP session factory makes over `storage`, as a registry has it made. */
const sessionOver = (
  gateway: FakeGateway,
  kb: KnowledgeBase,
  storage: SessionStorage,
): XynologSession =>
  createHttpSessionFactory({
    clientTiming: DEFAULT_CLIENT_TIMING,
    transportTiming: DEFAULT_TRANSPORT_TIMING,
    fetch: gateway.fetch,
  })({
    kb,
    storage,
    signals: createSessionSignals(),
  });

/** End `session` as a registry does, the client it was made with and then the session, and then the gateway. */
const end = (session: XynologSession, gateway: FakeGateway): void => {
  session.client.dispose();
  session.dispose();
  gateway.close();
};

/** The name of the first value the client gives for `id`. */
const firstName = (session: XynologSession, id: string): Promise<string> =>
  firstValueFrom(
    session.client.browse.resource(resourceId(id)).pipe(
      filter(isReady),
      map((state) => state.value.name),
      take(1),
    ),
  );

type ScopeEntry = NonNullable<BusSubscribeRequest['scoped']>[number];

/** The entry for `scope` of the first connect that subscribes to it. */
const scopeEntry = (
  connects: readonly BusSubscribeRequest[],
  scope: string,
): ScopeEntry | undefined =>
  connects
    .flatMap((connect) => (connect.scoped === undefined ? [] : connect.scoped))
    .find((entry) => entry.scope === scope);

/** A storage that remembers every key it was asked for. */
class ReadStorage extends SharedStorage {
  readonly reads: string[] = [];

  override get(key: string): string | null {
    this.reads.push(key);
    return super.get(key);
  }
}

describe('what a registry persists of its sessions', () => {
  describe('keys', () => {
    it.each(table.keys)('$why', (row) => {
      expect(personKey(row.did)).toBe(row.personKey);
      expect(lastEventIdKey(row.kbId, row.personKey)).toBe(row.lastEventIdKey);
      expect([...PERSISTED_QUERIES]).toEqual(Object.keys(row.cacheKeys));
      for (const query of PERSISTED_QUERIES) {
        expect(cacheKey(row.kbId, row.personKey, query)).toBe(
          row.cacheKeys[query],
        );
      }
    });

    it.each(Object.entries(table.people))(
      "%s's key is the one their did makes",
      (_, person) => {
        expect(personKey(person.did)).toBe(person.personKey);
      },
    );

    it.each(table.keys)(
      "a client kept for the person reads every persisted query's key and the stream's places as it is made, and no other kept key: $why",
      async (row) => {
        const storage = new ReadStorage();
        storeSignIn(storage, row.kbId, 'named', row.personKey, freshJwt());
        const gateway = fakeGateway({
          whoIs: async () =>
            Response.json({
              ...(table.whoAmI as components['schemas']['UserResponse']),
              did: row.did,
            }),
          issuer: renews,
          resourceName: 'fresh',
        });

        const session = sessionOver(gateway, kbNamed(row.kbId), storage);
        const read = [...storage.reads];
        await session.ready;
        end(session, gateway);

        expect(
          read.filter((key) => key.startsWith(stored.cacheKeyPrefix.prefix)),
        ).toEqual(Object.values(row.cacheKeys));
        expect(
          read.filter((key) =>
            key.startsWith(stored.lastEventIdKeyPrefix.prefix),
          ),
        ).toEqual([row.lastEventIdKey]);
      },
    );
  });

  describe('forget', () => {
    const CLOSING = 'written as the client closed';

    /**
     * Sessions over a client of no gateway; a client of kb-a made while its
     * stored sign-in names jo, so kept for jo, writes under jo's `resource`
     * key as it closes. A client made for a new sign-in, which names nobody,
     * keeps nothing.
     */
    const closingWrites: SessionFactory = ({ kb, storage }) => {
      const { client } = createTestClient({
        timing: { ...DEFAULT_CLIENT_TIMING, busRequestTimeoutMs: 40 },
      });
      if (
        kb.id === KB_A.id &&
        getStoredSession(storage, kb.id)?.personKey === jo.personKey
      ) {
        const close = client.dispose.bind(client);
        client.dispose = () => {
          close();
          storage.set(cacheKey(KB_A.id, jo.personKey, 'resource'), CLOSING);
        };
      }
      return new XynologSession({
        kb,
        kept: keptIn(storage, kb.id),
        client,
        token$: new BehaviorSubject<AccessToken | null>(null),
        transportTiming: DEFAULT_TRANSPORT_TIMING,
      });
    };

    /** The sign-in the registry signs in to kb-a with: new, so naming nobody. */
    const newSignIn = testSession(freshJwt(), 'refresh-new');

    /** The registry forgets kb-a's sign-in as it is asked to, with the stand-in for an open client. */
    const forgetByRegistry = async (
      storage: SessionStorage,
      row: protocolData.SessionPersistedCasesForgetItem,
    ): Promise<void> => {
      const browser = new XynologBrowser({
        storage,
        sessionFactory: closingWrites,
        fetch: async () => new Response(null, { status: 200 }),
        clientTiming: DEFAULT_CLIENT_TIMING,
        transportTiming: DEFAULT_TRANSPORT_TIMING,
      });
      await firstValueFrom(
        browser.activeSession$.pipe(filter((session) => session !== null)),
      );
      expect(browser.activeKbId$.getValue()).toBe(row.open ? KB_A.id : KB_B.id);
      if (row.by === 'signOut') await browser.signOut(KB_A.id);
      else if (row.by === 'signIn') await browser.signIn(KB_A.id, newSignIn);
      else browser.removeKb(KB_A.id);
      await browser.dispose();
    };

    /**
     * kb-a's own session, as the registry makes it, ends: the gateway refuses
     * every token it is asked about, and the issuer refuses the renewal
     * (expiry) or makes it (refusal: the renewed token is refused too).
     */
    const forgetBySession = async (
      storage: SessionStorage,
      row: protocolData.SessionPersistedCasesForgetItem,
    ): Promise<void> => {
      const gateway = fakeGateway({
        whoIs: async () => new Response(null, { status: 401 }),
        issuer: row.by === 'refusal' ? renews : refuses,
        resourceName: 'fresh',
      });
      const browser = new XynologBrowser({
        storage,
        sessionFactory: createHttpSessionFactory({
          clientTiming: DEFAULT_CLIENT_TIMING,
          transportTiming: DEFAULT_TRANSPORT_TIMING,
          fetch: gateway.fetch,
        }),
        fetch: gateway.fetch,
        clientTiming: DEFAULT_CLIENT_TIMING,
        transportTiming: DEFAULT_TRANSPORT_TIMING,
      });
      try {
        await vi.waitFor(() =>
          expect(getStoredSession(storage, KB_A.id)).toBeNull(),
        );
      } finally {
        await browser.dispose();
        gateway.close();
      }
    };

    it.each(table.forget)('$by: $why', async (row) => {
      const storage = new SharedStorage();
      seed(storage, table.forgetStorage);
      storeSignIn(
        storage,
        KB_A.id,
        row.signedIn,
        jo.personKey,
        row.stored === 'expired' ? freshJwt(-60) : freshJwt(),
      );
      storage.set(STORAGE_KEY, JSON.stringify([KB_A, KB_B]));
      storage.set(ACTIVE_KEY, row.open ? KB_A.id : KB_B.id);

      if (row.by === 'signOut' || row.by === 'removal' || row.by === 'signIn')
        await forgetByRegistry(storage, row);
      else await forgetBySession(storage, row);

      const removed =
        row.removes === 'person' ? keysOf(KB_A.id, jo.personKey) : [];
      for (const key of removed) expect(storage.get(key), key).toBeNull();
      for (const [key, value] of Object.entries(table.forgetStorage)) {
        if (!removed.includes(key)) expect(storage.get(key), key).toBe(value);
      }
      if (row.by === 'signIn')
        expect(getStoredSession(storage, KB_A.id)).toEqual(newSignIn);
      else expect(getStoredSession(storage, KB_A.id)).toBeNull();
    });
  });

  describe('startup', () => {
    it.each(table.startup)('$why', async (row) => {
      const storage = new SharedStorage();
      seed(storage, table.startupStorage);
      storeSignIn(storage, KB_A.id, row.signedIn, jo.personKey, freshJwt());
      const { gateway, release } = heldGateway(row.gateway);
      const session = sessionOver(gateway, KB_A, storage);
      let first: string | undefined;
      const then: string[] = [];
      let place: string | undefined;
      try {
        first = await firstName(session, 'res-2');

        release();
        await session.ready;
        if (row.recorded === null) {
          expect(getStoredSession(storage, KB_A.id)?.personKey).toBeUndefined();
        } else {
          const recorded = row.recorded;
          await vi.waitFor(() =>
            expect(getStoredSession(storage, KB_A.id)?.personKey).toBe(
              recorded,
            ),
          );
        }

        const holding = session.client.browse
          .resource(resourceId('res-1'))
          .subscribe((state) => {
            if (isReady(state)) then.push(state.value.name);
          });
        await vi.waitFor(() => {
          expect(then.length).toBeGreaterThan(0);
          expect(scopeEntry(gateway.connects, 'res-1')).toBeDefined();
        });
        place = scopeEntry(gateway.connects, 'res-1')?.lastEventId;
        holding.unsubscribe();
      } finally {
        end(session, gateway);
      }

      expect(first).toBe(row.first);
      expect(then[0]).toBe(row.then);
      expect(place === undefined ? null : place).toBe(row.place);
      if (row.untouched === true) {
        for (const [key, value] of Object.entries(table.startupStorage))
          expect(storage.get(key), key).toBe(value);
        const keptKeys = storage
          .keys()
          .filter(
            (key) =>
              key.startsWith(stored.cacheKeyPrefix.prefix) ||
              key.startsWith(stored.lastEventIdKeyPrefix.prefix),
          );
        expect(keptKeys.sort()).toEqual(
          Object.keys(table.startupStorage).sort(),
        );
      }
    });

    it('a session over a kept sign-in told not to ask keeps for the person the sign-in names: what was kept for them is shown, and the gateway is never asked who', async () => {
      const storage = new SharedStorage();
      seed(storage, table.startupStorage);
      storeSignIn(storage, KB_A.id, 'named', jo.personKey, freshJwt());
      let asked = 0;
      const gateway = fakeGateway({
        whoIs: async () => {
          asked += 1;
          return Response.json(table.whoAmI);
        },
        issuer: renews,
        resourceName: 'fresh',
      });
      const opened = await XynologSession.fromKept({
        kb: KB_A,
        kept: keptIn(storage, KB_A.id),
        storage,
        fetch: gateway.fetch,
        validate: false,
        clientTiming: DEFAULT_CLIENT_TIMING,
        transportTiming: DEFAULT_TRANSPORT_TIMING,
      });
      try {
        expect(await firstName(opened.session, 'res-2')).toBe('kept');
      } finally {
        opened.dispose();
        gateway.close();
      }

      expect(asked).toBe(0);
    });
  });

  /** Whether jo's `resource` key holds res-1 as the gateway answered it. */
  const savedRes1 = (storage: SessionStorage): boolean => {
    const raw = storage.get(cacheKey(KB_A.id, jo.personKey, 'resource'));
    if (raw === null) return false;
    const document = JSON.parse(raw) as {
      entries: Array<[unknown, { name: string }, number]>;
    };
    return document.entries.some(
      ([key, value]) => key === 'res-1' && value.name === 'fresh',
    );
  };

  describe('crossTab', () => {
    /** What another context writes as kb-a's stored sign-in: nothing, or one with other tokens naming whom the row says. */
    const writeElsewhere = (
      elsewhere: SessionStorage,
      written: protocolData.SessionPersistedCasesCrossTabItem['stored'],
    ): void => {
      if (written === null) {
        elsewhere.delete(sessionKey(KB_A.id));
        return;
      }
      const signIn = testSession(freshJwt(), 'refresh-elsewhere');
      elsewhere.set(
        sessionKey(KB_A.id),
        JSON.stringify(
          written.personKey === null
            ? signIn
            : { ...signIn, personKey: written.personKey },
        ),
      );
    };

    it.each(table.crossTab)('$why', async (row) => {
      const here = new SharedStorage();
      const elsewhere = here.context();
      storeSignIn(here, KB_A.id, 'named', jo.personKey, freshJwt());
      const { gateway, release } = heldGateway('names');
      release();
      const session = sessionOver(gateway, KB_A, here);
      try {
        await session.ready;
        // The gateway's answer, which reaches the cache now and is written
        // only once the save's wait is over: the write elsewhere comes first.
        expect(await firstName(session, 'res-1')).toBe('fresh');
        writeElsewhere(elsewhere, row.stored);
      } finally {
        end(session, gateway);
      }

      expect(savedRes1(here)).toBe(row.saved);
    });
  });

  describe('inProcess', () => {
    /**
     * kb-a's sign-in changed in this process, through what holds it (`kept`):
     * forgotten; a new sign-in kept in its place, naming whom the row says;
     * or, when the row names jo, renewed with other tokens.
     */
    const changeHeld = (
      kept: SignInKept,
      held: protocolData.SessionPersistedCasesInProcessItem['stored'],
    ): void => {
      if (held === null) {
        kept.forget();
        return;
      }
      const read = kept.held();
      if (read === null) throw new Error("kb-a's sign-in was not kept");
      if (held.personKey === jo.personKey) {
        const renewed = freshJwt();
        expect(kept.renewed(read, renewed, 'refresh-held')).toBe(renewed);
        return;
      }
      const signIn = testSession(freshJwt(), 'refresh-held');
      kept.keep(
        held.personKey === null
          ? signIn
          : { ...signIn, personKey: held.personKey },
      );
    };

    it.each(table.inProcess)('$why', async (row) => {
      const here = new SharedStorage();
      storeSignIn(here, KB_A.id, 'named', jo.personKey, freshJwt());
      const { gateway, release } = heldGateway('names');
      release();
      const session = sessionOver(gateway, KB_A, here);
      try {
        await session.ready;
        // The gateway's answer, which reaches the cache now and is written
        // only once the save's wait is over: the change comes first.
        expect(await firstName(session, 'res-1')).toBe('fresh');
        changeHeld(keptIn(here, KB_A.id), row.stored);
      } finally {
        end(session, gateway);
      }

      expect(savedRes1(here)).toBe(row.saved);
    });

    it.each(table.inProcess)(
      'a session made from a memory sign-in over a storage: $why',
      async (row) => {
        const here = new SharedStorage();
        const kept = new MemorySignIn({
          ...testSession(freshJwt(), 'refresh-1'),
          personKey: jo.personKey,
        });
        const { gateway, release } = heldGateway('names');
        release();
        const opened = await XynologSession.fromKept({
          kb: KB_A,
          kept,
          storage: here,
          fetch: gateway.fetch,
          clientTiming: DEFAULT_CLIENT_TIMING,
          transportTiming: DEFAULT_TRANSPORT_TIMING,
        });
        try {
          // The gateway's answer, which reaches the cache now and is written
          // only once the save's wait is over: the change comes first.
          expect(await firstName(opened.session, 'res-1')).toBe('fresh');
          changeHeld(kept, row.stored);
        } finally {
          opened.dispose();
          gateway.close();
        }

        expect(savedRes1(here)).toBe(row.saved);
      },
    );
  });

  describe('resumeFrom', () => {
    const RES_1 = resourceId('res-1');

    /** An annotation added to res-1, as its scope delivers it. */
    const markAdded = {
      channel: 'mark:added',
      scope: RES_1,
      payload: {
        id: 'evt-ann-1',
        type: 'mark:added',
        timestamp: '2026-01-01T00:00:00Z',
        userId: jo.did,
        resourceId: RES_1,
        version: 1,
        payload: { annotation: mockAnnotation('ann-1') },
        metadata: { sequenceNumber: 2 },
      },
    };

    it.each(table.resumeFrom)('$why', async (row) => {
      const storage = new SharedStorage();
      storeSignIn(storage, KB_A.id, 'named', jo.personKey, freshJwt());
      const { gateway, release } = heldGateway('names');
      release();
      const session = sessionOver(gateway, KB_A, storage);
      let resumes: string | undefined;
      try {
        await session.ready;
        const { client } = session;
        let heard = 0;
        const held = [
          client.browse.resource(RES_1).subscribe(() => {}),
          client.wire.frames('mark:added', RES_1).subscribe(() => {
            heard += 1;
          }),
        ];
        await vi.waitFor(() =>
          expect(scopeEntry(gateway.connects, RES_1)).toBeDefined(),
        );

        for (const id of row.frames) gateway.deliver(markAdded, id);
        await vi.waitFor(() => expect(heard).toBe(row.frames.length));

        // The next subscription: another resource's scope, so the stream connects again naming res-1's.
        held.push(
          client.browse.resource(resourceId('res-2')).subscribe(() => {}),
        );
        await vi.waitFor(() =>
          expect(scopeEntry(gateway.connects, 'res-2')).toBeDefined(),
        );
        const next = gateway.connects.find((connect) =>
          connect.scoped?.some((entry) => entry.scope === 'res-2'),
        );
        const res1 = next?.scoped?.find((entry) => entry.scope === RES_1);
        expect(res1, "the next connect names res-1's scope").toBeDefined();
        resumes = res1?.lastEventId;
        for (const holding of held) holding.unsubscribe();
      } finally {
        end(session, gateway);
      }

      expect(resumes === undefined ? null : resumes).toBe(row.resumes);
    });
  });
});
