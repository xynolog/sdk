/**
 * How a client holds a session is one table, protocol/specs/src/session/cases.json, run
 * here through the SDK's own schedule and token reader. Every SDK that holds a
 * session runs the same table: a mirror across implementations, gated by one
 * table rather than generated.
 */
import { describe, it, expect, afterEach, vi, inject } from 'vitest';
import { BehaviorSubject } from 'rxjs';

import {
  AccessToken,
  SignInError,
  DEFAULT_TRANSPORT_TIMING,
  DEFAULT_CLIENT_TIMING,
  baseUrl,
} from '@xynolog/core';
import { currentUserOf } from '@xynolog/http-transport';
import { createTestClient } from '../../testing';
import { httpKb } from '../knowledge-base';
import { XynologSession } from '../xynolog-session';
import type { SessionEndReason, UserResponse } from '@xynolog/core';
import { InMemorySessionStorage } from '../session-storage';
import {
  getStoredSession,
  keptIn,
  parseJwtExpiry,
  setStoredSession,
} from '../storage';
import { refreshDelayMs, userId } from '@xynolog/core';
import * as protocolData from '@xynolog/core/protocol-data';

const table = protocolData.sessionCases(inject('protocol'));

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
  const ALICE: UserResponse = {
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
  const thenOf = (
    c:
      | protocolData.SessionCasesStartupItem
      | protocolData.SessionCasesRefusalItem,
  ): protocolData.SessionCasesThen | undefined => {
    expect(
      c.then !== undefined,
      '`then` is stated of every case that kept what is stored with no token',
    ).toBe(c.ends === 'signed-out' && c.kept);
    return c.then;
  };

  /** Who the gateway says a token is when it accepts the `n`th ask of a case: told apart from every other answer. */
  const answering = (n: number): UserResponse => ({
    ...ALICE,
    name: `Alice ${n}`,
  });

  /**
   * The gateway a session asks who its token is, over HTTP, answering the
   * `n`th request it receives as `script` says: `accepts` with who the token
   * is (`answered`, until then `signedIn`), `refuses` with a 401, and
   * `unreachable` with a 503, an answer, so that no ask is sent again.
   * `received` counts the requests where the gateway receives them, never
   * the calls the session makes. The script's last answer repeats, so past
   * `most` requests it answers a 503, which refuses nothing, and the
   * runner's count fails the case.
   */
  const gatewayOf = (
    script: protocolData.SessionCasesGatewayItem[],
    most: number,
    signedIn: UserResponse | null,
  ) => {
    const gateway = {
      received: 0,
      answered: signedIn,
      validate: (token: AccessToken) =>
        currentUserOf(
          baseUrl('http://localhost:4000'),
          token,
          DEFAULT_TRANSPORT_TIMING,
          receive,
        ),
    };
    const json = (status: number, body: object): Response =>
      new Response(JSON.stringify(body), {
        status,
        headers: { 'content-type': 'application/json' },
      });
    async function receive(): Promise<Response> {
      gateway.received += 1;
      if (gateway.received > most)
        return json(503, { error: 'the gateway is asked too often' });
      switch (answer(script, gateway.received - 1)) {
        case 'accepts':
          gateway.answered = answering(gateway.received - 1);
          return json(200, gateway.answered);
        case 'refuses':
          return json(401, { error: 'the token is not one it accepts' });
        case 'unreachable':
          return json(503, { error: 'the gateway is unavailable' });
      }
    }
    return gateway;
  };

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

    const gateway = gatewayOf(c.gateway, (thenOf(c) ?? c).asks, null);
    let renewals = 0;
    /** The token each renewal is handed. */
    const handed: (string | null)[] = [];
    const told: SessionEndReason[] = [];
    const token$ = new BehaviorSubject<AccessToken | null>(null);
    const session = new XynologSession({
      kb: KB,
      kept: keptIn(storage, KB.id),
      client: createTestClient({ timing: DEFAULT_CLIENT_TIMING }).client,
      token$,
      validate: gateway.validate,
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

    expect({ asks: gateway.received, renewals }).toEqual({
      asks: c.asks,
      renewals: c.renewals,
    });
    const [token, user] = [token$.getValue(), session.user$.getValue()];
    expect(
      token === null
        ? 'signed-out'
        : user === null
          ? 'unconfirmed'
          : 'signed-in',
    ).toBe(c.ends);
    if (c.ends === 'signed-in') expect(user).toEqual(gateway.answered);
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
      expect({ asks: gateway.received, renewals }).toEqual({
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
      if (later.ends === 'signed-in')
        expect(signedIn).toEqual(gateway.answered);
    } else if (c.ends === 'signed-out') {
      await vi.advanceTimersByTimeAsync(2 * 60 * 60 * 1000);
      expect({ asks: gateway.received, renewals }).toEqual({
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
    const gateway = gatewayOf(c.gateway, (thenOf(c) ?? c).asks, ALICE);
    let renewals = 0;
    /** The token each renewal is handed. */
    const handed: (string | null)[] = [];
    const told: SessionEndReason[] = [];
    const token$ = new BehaviorSubject<AccessToken | null>(null);
    const session = new XynologSession({
      kb: KB,
      kept: keptIn(storage, KB.id),
      client: createTestClient({ timing: DEFAULT_CLIENT_TIMING }).client,
      token$,
      // The session starts signed in: the gateway accepts the stored token.
      validate: async (token) => (started ? gateway.validate(token) : ALICE),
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

    expect({ asks: gateway.received, renewals }).toEqual({
      asks: c.asks,
      renewals: c.renewals,
    });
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
    if (c.ends === 'signed-in') expect(user).toEqual(gateway.answered);
    expect(told).toEqual(c.told === null ? [] : [c.told]);
    expect(errors).toEqual(c.error === null ? [] : [c.error]);
    expect(getStoredSession(storage, KB.id) !== null).toBe(c.kept);

    const later = thenOf(c);
    if (later) {
      // Past the latest its renewal on the backoff falls due, and short of the earliest a second can.
      await vi.advanceTimersByTimeAsync(
        (DEFAULT_TRANSPORT_TIMING.reconnectMs * 6) / 5,
      );
      expect({ asks: gateway.received, renewals }).toEqual({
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
      if (later.ends === 'signed-in')
        expect(signedIn).toEqual(gateway.answered);
    } else if (c.ends === 'signed-out') {
      await vi.advanceTimersByTimeAsync(2 * 60 * 60 * 1000);
      expect({ asks: gateway.received, renewals }).toEqual({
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
