/**
 * `ServiceToken` — a process's own sign-in at the issuer.
 *
 * Two requests: the issuer's discovery, then the client-credentials grant.
 * `fetch` is stubbed.
 */
import { describe, it, expect, afterEach, vi } from 'vitest';
import { DEFAULT_TRANSPORT_TIMING } from '../client-timing';
import { ServiceToken } from '../service-account';
import { SignInError } from '../sign-in-error';
import { UnansweredError } from '../unanswered';

const ACCOUNT = {
  issuer: 'https://issuer.test/realms/kb',
  clientId: 'xynolog-worker',
  clientSecret: 'client-secret',
};

interface Asked {
  url: string;
  init: RequestInit | undefined;
}

/** A `fetch` that answers the issuer's discovery itself and the grant with `grant`, and the requests it was sent. */
function issuerFetch(grant: () => Response) {
  const asked: Asked[] = [];
  const fetch = vi.fn(
    async (input: string | URL | Request, init?: RequestInit) => {
      const url = String(input instanceof Request ? input.url : input);
      asked.push({ url, init });
      return url.includes('/.well-known/openid-configuration')
        ? Response.json({ token_endpoint: `${new URL(url).origin}/token` })
        : grant();
    },
  );
  return { fetch, asked };
}

function stubFetch(grant: () => Response) {
  const { fetch, asked } = issuerFetch(grant);
  vi.stubGlobal('fetch', fetch);
  return asked;
}

const discoveries = (asked: Asked[]) =>
  asked.filter(({ url }) => url.endsWith('/.well-known/openid-configuration'));
const grants = (asked: Asked[]) =>
  asked.filter(({ url }) => url.endsWith('/token'));

describe('ServiceToken', () => {
  afterEach(() => {
    vi.restoreAllMocks();
    vi.unstubAllGlobals();
    vi.useRealTimers();
  });

  it('discovers the token endpoint, then presents the credential for the grant', async () => {
    const asked = stubFetch(() =>
      Response.json({ access_token: 'service-account-token' }),
    );

    await expect(
      new ServiceToken(ACCOUNT, DEFAULT_TRANSPORT_TIMING).token(),
    ).resolves.toBe('service-account-token');

    expect(asked.map(({ url }) => url)).toEqual([
      `${ACCOUNT.issuer}/.well-known/openid-configuration`,
      'https://issuer.test/token',
    ]);
    expect(String(asked[1]!.init?.body)).toBe(
      'grant_type=client_credentials&client_id=xynolog-worker&client_secret=client-secret',
    );
  });

  it.each([
    [
      'the discovery',
      '/.well-known/openid-configuration',
      `OIDC discovery for ${ACCOUNT.issuer} got no answer: TimeoutError`,
    ],
    [
      'the grant',
      '/token',
      `Client-credentials grant for xynolog-worker at ${ACCOUNT.issuer} got no answer: TimeoutError`,
    ],
  ])(
    'bounds %s by the request deadline: one never answered has failed at it, and not before',
    async (_what, path, message) => {
      // An issuer that accepts a connection and never answers would otherwise
      // hold a process's start, and every renewal after it, for as long as the
      // process lives. The double never answers and, as fetch does, rejects
      // with its signal's reason when that signal is aborted.
      vi.useFakeTimers({ toFake: ['setTimeout', 'clearTimeout'] });
      vi.stubGlobal(
        'fetch',
        vi.fn(async (input: string | URL | Request, init?: RequestInit) => {
          const url = String(input instanceof Request ? input.url : input);
          if (!url.endsWith(path))
            return Response.json({
              token_endpoint: `${new URL(url).origin}/token`,
            });
          return new Promise<Response>((_answer, fail) => {
            init?.signal?.addEventListener(
              'abort',
              () => fail(init.signal?.reason),
              { once: true },
            );
          });
        }),
      );
      let outcome: unknown = 'unsettled';
      void new ServiceToken(ACCOUNT, DEFAULT_TRANSPORT_TIMING).token().then(
        (token) => {
          outcome = token;
        },
        (error: unknown) => {
          outcome = error;
        },
      );

      await vi.advanceTimersByTimeAsync(
        DEFAULT_TRANSPORT_TIMING.httpRequestTimeoutMs - 1,
      );
      expect(outcome).toBe('unsettled');
      await vi.advanceTimersByTimeAsync(1);
      expect(outcome).toBeInstanceOf(UnansweredError);
      expect(outcome).toHaveProperty('message', message);
    },
  );

  it('a refusal names the client and the issuer, with the status and never the body', async () => {
    stubFetch(() =>
      Response.json(
        { error: 'invalid_client', echoed: 'client-secret' },
        { status: 401 },
      ),
    );

    const refused = await new ServiceToken(ACCOUNT, DEFAULT_TRANSPORT_TIMING)
      .token()
      .catch((e: unknown) => e);

    expect(String(refused)).toContain(
      `Client-credentials grant for xynolog-worker at ${ACCOUNT.issuer} failed (HTTP 401)`,
    );
    expect(String(refused)).not.toContain('client-secret');
    // The status rides as a field: a refused account and a lost packet are told apart by it, not by the message.
    expect(refused).toBeInstanceOf(SignInError);
    expect(refused).toMatchObject({ code: 'exchange', status: 401 });
  });

  it("gives the `Authorization` header's value: the token held, renewed when it is due", async () => {
    let granted = 0;
    const asked = stubFetch(() =>
      Response.json({
        access_token: `service-account-token-${++granted}`,
        expires_in: 300,
      }),
    );
    const service = new ServiceToken(ACCOUNT, DEFAULT_TRANSPORT_TIMING);

    await expect(service.authorization()).resolves.toBe(
      'Bearer service-account-token-1',
    );
    await expect(service.authorization(), 'the token held').resolves.toBe(
      'Bearer service-account-token-1',
    );
    expect(grants(asked)).toHaveLength(1);
  });

  it('makes one grant at a time: those who ask while one is under way are given what it brings', async () => {
    let granted = 0;
    const asked = stubFetch(() =>
      Response.json({
        access_token: `service-account-token-${++granted}`,
        expires_in: 300,
      }),
    );
    const service = new ServiceToken(ACCOUNT, DEFAULT_TRANSPORT_TIMING);

    const tokens = await Promise.all([
      service.token(),
      service.token(),
      service.token(),
    ]);

    expect(tokens).toEqual([
      'service-account-token-1',
      'service-account-token-1',
      'service-account-token-1',
    ]);
    expect(grants(asked)).toHaveLength(1);
  });

  it("a grant that fails is its own asker's failure, and the next ask makes another", async () => {
    let granted = 0;
    const asked = stubFetch(() =>
      ++granted === 1
        ? Response.json({ error: 'temporarily_unavailable' }, { status: 503 })
        : Response.json({
            access_token: 'service-account-token',
            expires_in: 300,
          }),
    );
    const service = new ServiceToken(ACCOUNT, DEFAULT_TRANSPORT_TIMING);

    const [failed, next] = await Promise.allSettled([
      service.token(),
      service.token(),
    ]);

    expect(failed).toMatchObject({
      status: 'rejected',
      reason: { code: 'exchange', status: 503 },
    });
    expect(next).toEqual({
      status: 'fulfilled',
      value: 'service-account-token',
    });
    expect(grants(asked)).toHaveLength(2);
  });

  it('holds the token until it is due, and asks for another when the one it holds is renewed', async () => {
    let granted = 0;
    const asked = stubFetch(() =>
      Response.json({
        access_token: `service-account-token-${++granted}`,
        expires_in: 300,
      }),
    );
    const service = new ServiceToken(ACCOUNT, DEFAULT_TRANSPORT_TIMING);

    await expect(service.token()).resolves.toBe('service-account-token-1');
    await expect(service.token(), 'the token held').resolves.toBe(
      'service-account-token-1',
    );
    await expect(
      service.renew('service-account-token-1'),
      'a new grant',
    ).resolves.toBe('service-account-token-2');
    await expect(
      service.renew('service-account-token-1'),
      'a token renewed already: the one held, and no grant',
    ).resolves.toBe('service-account-token-2');
    await expect(
      service.token(),
      'the new token, held in place of the old',
    ).resolves.toBe('service-account-token-2');

    expect(grants(asked)).toHaveLength(2);
  });

  it('renews a token once, however many name it at once: each waits for the grant under way, and is given what it brought', async () => {
    let granted = 0;
    const asked = stubFetch(() =>
      Response.json({
        access_token: `service-account-token-${++granted}`,
        expires_in: 300,
      }),
    );
    const service = new ServiceToken(ACCOUNT, DEFAULT_TRANSPORT_TIMING);
    const refused = await service.token();

    const renewed = await Promise.all([
      service.renew(refused),
      service.renew(refused),
      service.token(),
    ]);

    expect(renewed).toEqual([
      'service-account-token-2',
      'service-account-token-2',
      'service-account-token-2',
    ]);
    expect(grants(asked)).toHaveLength(2);
  });

  describe('is due for renewal by the schedule a session keeps', () => {
    const NOW = 1_800_000_000_000;
    const segment = (value: object) =>
      btoa(JSON.stringify(value))
        .replace(/\+/g, '-')
        .replace(/\//g, '_')
        .replace(/=+$/, '');
    /** A JWT issued now that lives `lifetimeSec`. */
    const jwt = (lifetimeSec: number) =>
      `${segment({ alg: 'none' })}.${segment({ iat: NOW / 1000, exp: NOW / 1000 + lifetimeSec })}.sig`;

    /** The grants a service token asks for, answered with `answer`'s, as the clock is moved to each of `at` in turn (ms after it first asks). */
    async function grantsAsked(
      answer: (n: number) => object,
      at: readonly number[],
    ): Promise<number> {
      vi.useFakeTimers({ toFake: ['Date'] });
      vi.setSystemTime(NOW);
      let granted = 0;
      const asked = stubFetch(() => Response.json(answer(++granted)));
      const service = new ServiceToken(ACCOUNT, DEFAULT_TRANSPORT_TIMING);
      await service.token();
      for (const ms of at) {
        vi.setSystemTime(NOW + ms);
        await service.token();
      }
      return grants(asked).length;
    }

    it('half its lifetime before it expires', async () => {
      const answer = (n: number) => ({
        access_token: `t${n}`,
        expires_in: 300,
      });
      expect(await grantsAsked(answer, [149_999])).toBe(1);
      expect(await grantsAsked(answer, [150_000])).toBe(2);
    });

    it('at most refreshBeforeExpMs before it expires', async () => {
      const answer = (n: number) => ({
        access_token: `t${n}`,
        expires_in: 3600,
      });
      expect(await grantsAsked(answer, [3_299_999])).toBe(1);
      expect(await grantsAsked(answer, [3_300_000])).toBe(2);
    });

    it('by the lifetime its own claims state, when its grant states none', async () => {
      const answer = () => ({ access_token: jwt(600) });
      expect(await grantsAsked(answer, [299_999])).toBe(1);
      expect(await grantsAsked(answer, [300_000])).toBe(2);
    });

    it('and never past the expiry its grant states', async () => {
      const answer = () => ({ access_token: jwt(3600), expires_in: 60 });
      expect(await grantsAsked(answer, [59_999])).toBe(1);
      expect(await grantsAsked(answer, [60_000])).toBe(2);
    });
  });

  it('a token whose grant reports no lifetime is not held, and neither is the one it replaced', async () => {
    let granted = 0;
    const asked = stubFetch(() => {
      granted += 1;
      return Response.json(
        granted === 1
          ? { access_token: 'service-account-token-1', expires_in: 300 }
          : { access_token: `service-account-token-${granted}` },
      );
    });
    const service = new ServiceToken(ACCOUNT, DEFAULT_TRANSPORT_TIMING);

    await service.token();
    await expect(service.renew('service-account-token-1')).resolves.toBe(
      'service-account-token-2',
    );
    await expect(
      service.token(),
      'a new grant, and never the token replaced',
    ).resolves.toBe('service-account-token-3');

    expect(grants(asked)).toHaveLength(3);
  });

  it('discovers its issuer once, however many grants it asks for', async () => {
    let granted = 0;
    const asked = stubFetch(() =>
      Response.json({ access_token: `service-account-token-${++granted}` }),
    );
    const service = new ServiceToken(ACCOUNT, DEFAULT_TRANSPORT_TIMING);

    await service.token();
    await service.token();
    await service.token();

    expect(discoveries(asked)).toHaveLength(1);
    expect(grants(asked)).toHaveLength(3);
  });

  it('each service token discovers its issuer through its own fetch, and asks for its grants through it', async () => {
    // Two holders of one account at one issuer: what one learned is not the other's.
    const first = issuerFetch(() =>
      Response.json({ access_token: 'first-token', expires_in: 300 }),
    );
    const second = issuerFetch(() =>
      Response.json({ access_token: 'second-token', expires_in: 300 }),
    );

    await expect(
      new ServiceToken(ACCOUNT, DEFAULT_TRANSPORT_TIMING, first.fetch).token(),
    ).resolves.toBe('first-token');
    await expect(
      new ServiceToken(ACCOUNT, DEFAULT_TRANSPORT_TIMING, second.fetch).token(),
    ).resolves.toBe('second-token');

    for (const { asked } of [first, second]) {
      expect(asked.map(({ url }) => url)).toEqual([
        `${ACCOUNT.issuer}/.well-known/openid-configuration`,
        'https://issuer.test/token',
      ]);
    }
  });

  it('a discovery that failed is not held: the next ask discovers again', async () => {
    // An issuer still booting when the process starts must be asked again, not remembered as down.
    let discovered = 0;
    const asked: string[] = [];
    vi.stubGlobal(
      'fetch',
      vi.fn(async (input: string | URL | Request) => {
        const url = String(input instanceof Request ? input.url : input);
        asked.push(url);
        if (url.endsWith('/token'))
          return Response.json({ access_token: 'service-account-token' });
        discovered += 1;
        return discovered === 1
          ? new Response('', { status: 503 })
          : Response.json({ token_endpoint: `${new URL(url).origin}/token` });
      }),
    );
    const service = new ServiceToken(ACCOUNT, DEFAULT_TRANSPORT_TIMING);

    await expect(service.token()).rejects.toMatchObject({
      code: 'discovery',
      status: 503,
    });
    await expect(service.token()).resolves.toBe('service-account-token');

    expect(asked).toEqual([
      `${ACCOUNT.issuer}/.well-known/openid-configuration`,
      `${ACCOUNT.issuer}/.well-known/openid-configuration`,
      'https://issuer.test/token',
    ]);
  });
});
