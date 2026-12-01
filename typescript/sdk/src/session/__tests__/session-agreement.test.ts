/**
 * How a client holds a session is one table, protocol/specs/src/session/cases.json, run
 * here through the SDK's own schedule and token reader. Every SDK that holds a
 * session runs the same table: a mirror across implementations, gated by one
 * table rather than generated.
 */
import { describe, it, expect, afterEach, vi } from 'vitest';
import { BehaviorSubject } from 'rxjs';

import {
  AccessToken,
  SignInError,
  DEFAULT_TRANSPORT_TIMING,
  DEFAULT_CLIENT_TIMING,
} from '@xynolog/core';
import { APIError } from '../../client';
import { createTestClient } from '../../testing';
import { httpKb } from '../knowledge-base';
import { XynologSession, type UserInfo } from '../xynolog-session';
import type { SessionEndReason } from '@xynolog/core';
import { InMemorySessionStorage } from '../session-storage';
import {
  getStoredSession,
  keptIn,
  parseJwtExpiry,
  setStoredSession,
} from '../storage';
import { refreshDelayMs, userId } from '@xynolog/core';
import {
  table,
  type RefusalItem,
  type StartupItem,
  type Then,
} from '../../__tests__/cases/session_cases';

const { refreshSchedule, tokenExpiry, startup, refusal } = table;

const base64Url = (text: string): string =>
  btoa(text).replace(/\+/g, '-').replace(/\//g, '_').replace(/=+$/, '');

/** A JWT carrying `claims`. Unsigned: nothing here verifies one. */
const tokenOf = (claims: object): string =>
  `${base64Url('{"alg":"none"}')}.${base64Url(JSON.stringify(claims))}.signature`;

describe('session — the SDK agrees with the shared table', () => {
  it('the table has cases of both kinds: a gate that runs nothing passes on silence', () => {
    expect(refreshSchedule.length).toBeGreaterThan(0);
    expect(tokenExpiry.length).toBeGreaterThan(0);
    expect(startup.length).toBeGreaterThan(0);
    expect(refusal.length).toBeGreaterThan(0);
  });

  it.each(refreshSchedule)('refresh schedule: $why', (c) => {
    const token = c.token ?? tokenOf(c.claims ?? {});
    expect(refreshDelayMs(token, c.now * 1000)).toBe(
      c.delay === null ? null : c.delay * 1000,
    );
  });

  it.each(tokenExpiry)('token expiry: $why', (c) => {
    expect(parseJwtExpiry(c.token)?.getTime() ?? null).toBe(
      c.exp === null ? null : c.exp * 1000,
    );
  });

  const KB = httpKb({
    id: 'kb-alpha',
    label: 'Alpha',
    host: 'localhost',
    port: 4000,
    protocol: 'http',
  });
  const ALICE: UserInfo = {
    did: userId('did:web:example.org:users:alice'),
    email: 'alice@example.org',
    name: 'Alice',
    image: null,
    domain: 'example.org',
  };

  /** The `n`th answer of a script whose last answer repeats. */
  const answer = <T>(script: T[], n: number): T =>
    script[Math.min(n, script.length - 1)]!;

  /** A case's `then`, stated of every case that kept what is stored with no token, and of no other. */
  const thenOf = (c: StartupItem | RefusalItem): Then | undefined => {
    expect(
      c.then !== undefined,
      '`then` is stated of every case that kept what is stored with no token',
    ).toBe(c.ends === 'signed-out' && c.kept);
    return c.then;
  };

  /** Who the gateway says a token is when it accepts the `n`th ask of a case: told apart from every other answer. */
  const answering = (n: number): UserInfo => ({ ...ALICE, name: `Alice ${n}` });

  /** What a renewal the issuer does not make throws: its refusal, with its status, or no answer, with none. */
  const notRenewed = (said: 'refuses' | 'unreachable'): SignInError =>
    said === 'refuses'
      ? new SignInError(
          'exchange',
          'The issuer refused the token request (invalid_grant: Token is not active)',
          400,
        )
      : new SignInError('exchange', 'The issuer did not answer: TypeError');

  afterEach(() => {
    vi.useRealTimers();
  });

  it.each(startup)('startup: $why', async (c) => {
    vi.useFakeTimers();
    const now = Math.floor(Date.now() / 1000);
    const issued = (n: number): string =>
      tokenOf({ iat: now, exp: now + 3600, n });
    const storage = new InMemorySessionStorage();
    const stored =
      c.stored === 'none'
        ? null
        : c.stored === 'expired'
          ? tokenOf({ iat: now - 600, exp: now - 300 })
          : issued(0);
    if (stored !== null) {
      setStoredSession(storage, KB.id, {
        access: AccessToken(stored),
        refresh: 'a-refresh-token',
        clientId: 'xynolog-browser',
        tokenEndpoint: 'https://issuer.test/token',
      });
    }

    let asks = 0;
    let renewals = 0;
    /** The token each renewal is handed. */
    const handed: (string | null)[] = [];
    let answered: UserInfo | null = null;
    const told: SessionEndReason[] = [];
    const token$ = new BehaviorSubject<AccessToken | null>(null);
    const session = new XynologSession({
      kb: KB,
      kept: keptIn(storage, KB.id),
      client: createTestClient({ timing: DEFAULT_CLIENT_TIMING }).client,
      token$,
      validate: async () => {
        asks += 1;
        // The script's last answer repeats, so a session that asks without
        // end is stopped here, by an answer that is no refusal.
        if (asks > (thenOf(c) ?? c).asks)
          throw new Error(`the gateway was asked ${asks} times`);
        switch (answer(c.gateway, asks - 1)) {
          case 'accepts':
            answered = answering(asks - 1);
            return answered;
          case 'refuses':
            throw APIError.fromStatus(
              'HTTP 401',
              401,
              'Unauthorized',
              undefined,
              undefined,
            );
          case 'unreachable':
            // No usable answer, given as the table says a runner gives it: a
            // 503, an answer, so that no ask is sent again.
            throw APIError.fromStatus(
              'HTTP 503',
              503,
              'Service Unavailable',
              undefined,
              undefined,
            );
        }
      },
      refresh: async (holding) => {
        handed.push(holding);
        renewals += 1;
        if (renewals > (thenOf(c) ?? c).renewals)
          throw new Error(`the issuer was asked ${renewals} times`);
        const said = answer(c.issuer, renewals - 1);
        if (said !== 'renews') throw notRenewed(said);
        return issued(renewals);
      },
      onAuthFailed: (reason) => told.push(reason),
      transportTiming: DEFAULT_TRANSPORT_TIMING,
    });
    // What the session says, it says on its errors stream.
    const errors: string[] = [];
    session.errors$.subscribe((error) => errors.push(error.code));
    await session.ready;

    expect({ asks, renewals }).toEqual({ asks: c.asks, renewals: c.renewals });
    const [token, user] = [token$.getValue(), session.user$.getValue()];
    expect(
      token === null
        ? 'signed-out'
        : user === null
          ? 'unconfirmed'
          : 'signed-in',
    ).toBe(c.ends);
    if (c.ends === 'signed-in') expect(user).toEqual(answered);
    expect(told).toEqual(c.told === null ? [] : [c.told]);
    expect(errors).toEqual(c.error === null ? [] : [c.error]);
    expect(getStoredSession(storage, KB.id) !== null).toBe(c.kept);

    // A session that ended signed out asks nobody anything afterwards,
    // however long it is held.
    const later = thenOf(c);
    if (later) {
      // Past the latest its renewal on the backoff falls due, and short of the earliest a second can.
      await vi.advanceTimersByTimeAsync(
        (DEFAULT_TRANSPORT_TIMING.reconnectMs * 6) / 5,
      );
      expect({ asks, renewals }).toEqual({
        asks: later.asks,
        renewals: later.renewals,
      });
      const [held, signedIn] = [token$.getValue(), session.user$.getValue()];
      expect(
        held === null
          ? 'signed-out'
          : signedIn === null
            ? 'unconfirmed'
            : 'signed-in',
      ).toBe(later.ends);
      if (later.ends === 'signed-in') expect(signedIn).toEqual(answered);
    } else if (c.ends === 'signed-out') {
      await vi.advanceTimersByTimeAsync(2 * 60 * 60 * 1000);
      expect({ asks, renewals }).toEqual({
        asks: c.asks,
        renewals: c.renewals,
      });
    }
    // Every renewal is handed the token it renews: here, the one the row stored, expired or not.
    expect(handed, 'what each renewal is handed').toEqual(
      handed.map(() => stored),
    );
    session.dispose();
  });

  it.each(refusal)('refusal: $why', async (c) => {
    vi.useFakeTimers();
    const now = Math.floor(Date.now() / 1000);
    const issued = (n: number): string =>
      tokenOf({ iat: now, exp: now + 3600, n });
    const storage = new InMemorySessionStorage();
    setStoredSession(storage, KB.id, {
      access: AccessToken(issued(0)),
      refresh: 'a-refresh-token',
      clientId: 'xynolog-browser',
      tokenEndpoint: 'https://issuer.test/token',
    });

    let started = false;
    let asks = 0;
    let renewals = 0;
    /** The token each renewal is handed. */
    const handed: (string | null)[] = [];
    let answered: UserInfo = ALICE;
    const told: SessionEndReason[] = [];
    const token$ = new BehaviorSubject<AccessToken | null>(null);
    const session = new XynologSession({
      kb: KB,
      kept: keptIn(storage, KB.id),
      client: createTestClient({ timing: DEFAULT_CLIENT_TIMING }).client,
      token$,
      validate: async () => {
        // The session starts signed in: the gateway accepts the stored token.
        if (!started) return ALICE;
        asks += 1;
        if (asks > (thenOf(c) ?? c).asks)
          throw new Error(`the gateway was asked ${asks} times`);
        switch (answer(c.gateway, asks - 1)) {
          case 'accepts':
            answered = answering(asks - 1);
            return answered;
          case 'refuses':
            throw APIError.fromStatus(
              'HTTP 401',
              401,
              'Unauthorized',
              undefined,
              undefined,
            );
          case 'unreachable':
            // No usable answer, given as the table says a runner gives it: a
            // 503, an answer, so that no ask is sent again.
            throw APIError.fromStatus(
              'HTTP 503',
              503,
              'Service Unavailable',
              undefined,
              undefined,
            );
        }
      },
      refresh: async (holding) => {
        handed.push(holding);
        renewals += 1;
        if (renewals > (thenOf(c) ?? c).renewals)
          throw new Error(`the issuer was asked ${renewals} times`);
        const said = answer(c.issuer, renewals - 1);
        if (said !== 'renews') throw notRenewed(said);
        const renewed = issued(renewals);
        setStoredSession(storage, KB.id, {
          ...getStoredSession(storage, KB.id)!,
          access: AccessToken(renewed),
        });
        return renewed;
      },
      onAuthFailed: (reason) => told.push(reason),
      transportTiming: DEFAULT_TRANSPORT_TIMING,
    });
    // What the session says, it says on its errors stream.
    const errors: string[] = [];
    session.errors$.subscribe((error) => errors.push(error.code));
    await session.ready;
    expect(session.user$.getValue()).toEqual(ALICE);
    started = true;

    // The gateway refused a token: its transport asks the session to refresh, and tells it which.
    expect(['held', 'replaced']).toContain(c.refused);
    const given = await session.refresh(
      c.refused === 'held' ? token$.getValue() : issued(-1),
    );

    expect({ asks, renewals }).toEqual({ asks: c.asks, renewals: c.renewals });
    expect(given !== null).toBe(c.given);
    if (c.given) expect(given).toBe(token$.getValue());
    const [token, user] = [token$.getValue(), session.user$.getValue()];
    expect(
      token === null
        ? 'signed-out'
        : user === null
          ? 'unconfirmed'
          : 'signed-in',
    ).toBe(c.ends);
    if (c.ends === 'signed-in') expect(user).toEqual(answered);
    expect(told).toEqual(c.told === null ? [] : [c.told]);
    expect(errors).toEqual(c.error === null ? [] : [c.error]);
    expect(getStoredSession(storage, KB.id) !== null).toBe(c.kept);

    const later = thenOf(c);
    if (later) {
      // Past the latest its renewal on the backoff falls due, and short of the earliest a second can.
      await vi.advanceTimersByTimeAsync(
        (DEFAULT_TRANSPORT_TIMING.reconnectMs * 6) / 5,
      );
      expect({ asks, renewals }).toEqual({
        asks: later.asks,
        renewals: later.renewals,
      });
      const [held, signedIn] = [token$.getValue(), session.user$.getValue()];
      expect(
        held === null
          ? 'signed-out'
          : signedIn === null
            ? 'unconfirmed'
            : 'signed-in',
      ).toBe(later.ends);
      if (later.ends === 'signed-in') expect(signedIn).toEqual(answered);
    } else if (c.ends === 'signed-out') {
      await vi.advanceTimersByTimeAsync(2 * 60 * 60 * 1000);
      expect({ asks, renewals }).toEqual({
        asks: c.asks,
        renewals: c.renewals,
      });
    }
    // Every renewal is handed the token it renews: here, the one the session started on.
    expect(handed, 'what each renewal is handed').toEqual(
      handed.map(() => issued(0)),
    );
    session.dispose();
  });

  it("a renewal on the session's own schedule follows no refusal, and asks nobody", async () => {
    vi.useFakeTimers();
    const now = Math.floor(Date.now() / 1000);
    const issued = (n: number): string =>
      tokenOf({ iat: now, exp: now + 3600, n });
    const storage = new InMemorySessionStorage();
    setStoredSession(storage, KB.id, {
      access: AccessToken(issued(0)),
      refresh: 'a-refresh-token',
      clientId: 'xynolog-browser',
      tokenEndpoint: 'https://issuer.test/token',
    });
    let asks = 0;
    let renewals = 0;
    const session = new XynologSession({
      kb: KB,
      kept: keptIn(storage, KB.id),
      client: createTestClient({ timing: DEFAULT_CLIENT_TIMING }).client,
      token$: new BehaviorSubject<AccessToken | null>(null),
      validate: async () => {
        asks += 1;
        return ALICE;
      },
      refresh: async () => {
        renewals += 1;
        return issued(renewals);
      },
      transportTiming: DEFAULT_TRANSPORT_TIMING,
    });
    await session.ready;
    expect({ asks, renewals }).toEqual({ asks: 1, renewals: 0 });

    // An hour-long token is renewed 300 seconds before it expires.
    await vi.advanceTimersByTimeAsync(3300 * 1000);

    expect({ asks, renewals }).toEqual({ asks: 1, renewals: 1 });
    session.dispose();
  });
});
