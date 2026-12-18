/**
 * The client-credentials grant, for a process authenticating as ITSELF.
 *
 * A service or a worker holds its own account at the knowledge base's
 * issuer and exchanges that credential for a short-lived token. That token is
 * its bearer at the gateway, which names it by that account: an agent is an
 * account, as a person is. The account proves itself with its client secret,
 * or with a key: each grant then carries an assertion signed for it alone
 * (`client-assertion.ts`), and no secret is sent.
 *
 * This replaced a single shared secret that every sidecar carried and that the
 * gateway compared by string equality. That secret granted any agent identity
 * to anyone holding it, and could only be rotated by restarting the stack.
 *
 * The token endpoint is discovered rather than constructed. Every issuer
 * publishes it; guessing a vendor's path would put that vendor's layout in
 * code that has no other reason to know it.
 */

import { clientAssertion } from './client-assertion';
import { JWT_BEARER } from './client-assertion-facts';
import { withinDeadline } from './deadline';
import type { TransportTiming } from './client-timing';
import { uuidV4 } from './id-generation';
import { SignInError } from './sign-in-error';
import { refreshDelayMs, renewalDelayMs } from './token-renewal';
import { isObject, isString } from './type-guards';
import type { ClientSecretForm } from './types';
import { UnansweredError, jsonOf } from './unanswered';

/** A service account at an issuer, which proves itself with its client secret. */
export interface SecretCredential {
  /** The issuer URL, exactly as it appears in tokens' `iss`. */
  issuer: string;
  clientId: string;
  clientSecret: string;
}

/**
 * A service account at an issuer, which proves itself with a key: each grant
 * carries an assertion signed with `privateKey`, which the issuer checks with
 * the public half registered on the client. The key never leaves the process.
 */
export interface KeyCredential {
  /** The issuer URL, exactly as it appears in tokens' `iss`. */
  issuer: string;
  clientId: string;
  /** An RSA key that signs RS256, as `privateKeyFromPem` reads one. */
  privateKey: CryptoKey;
}

/** A service account at an issuer, by how it proves itself. */
export type ServiceAccountCredential = SecretCredential | KeyCredential;

/**
 * The fetch a request is sent with: the one its caller gave, or the runtime's
 * own, looked up as each request is made. Either is called as a plain
 * function, never as a method of something else, which a browser refuses.
 */
function fetchOf(given: typeof fetch | undefined): typeof fetch {
  return (...request: Parameters<typeof fetch>) =>
    (given ?? globalThis.fetch)(...request);
}

/** The client-credentials grant's form: the secret itself, or an assertion signed for this grant alone. */
async function proof(
  credential: ServiceAccountCredential,
  endpoint: string,
): Promise<URLSearchParams> {
  if ('clientSecret' in credential) {
    return new URLSearchParams({
      grant_type: 'client_credentials',
      client_id: credential.clientId,
      client_secret: credential.clientSecret,
    } satisfies ClientSecretForm);
  }
  const assertion = await clientAssertion(
    credential.privateKey,
    credential.clientId,
    endpoint,
    {
      issuedAt: Math.floor(Date.now() / 1000),
      jti: uuidV4(),
    },
  );
  return new URLSearchParams({
    grant_type: 'client_credentials' satisfies ClientSecretForm['grant_type'],
    client_assertion_type: JWT_BEARER,
    client_assertion: assertion,
  });
}

/**
 * A service account's token, fetched on first use and held until it is due
 * for renewal. A process makes one for its account, with its transport's
 * `timing` and the `fetch` its issuer is asked with, and asks it for the
 * token whenever it needs one.
 *
 * The issuer's token endpoint is discovered by the first ask, and kept for as
 * long as the holder is. A discovery that failed, because the issuer was still
 * booting, is not kept: the next ask discovers again.
 *
 * An account has one in a process: its agent is made with it, and its other
 * clients ask it, so all of them hold one token, which whoever is refused it
 * names to have it renewed (`renew`).
 *
 * One grant is made at a time: whoever asks while one is under way is
 * answered in its turn, once it has ended, by what it brought, so a token it
 * renewed is not renewed again.
 *
 * It is due for renewal by the schedule a session keeps (`refreshDelayMs`):
 * half its lifetime before it expires, at most `REFRESH_BEFORE_EXP_MS`. Its
 * own `exp` and `iat` say how long it lives, or failing those the grant's
 * `expires_in`, since a client-credentials access token need not be a JWT;
 * a token that says neither is not held.
 */
export class ServiceToken {
  private endpoint: string | null = null;
  private held: { token: string; renewAt: number } | null = null;
  /** The ask whose turn it is; the next waits for it to settle, however it does. */
  private asking: Promise<unknown> = Promise.resolve();

  constructor(
    private readonly credential: ServiceAccountCredential,
    private readonly timing: TransportTiming,
    private readonly fetch?: typeof globalThis.fetch,
  ) {}

  private async tokenEndpoint(): Promise<string> {
    if (this.endpoint === null) this.endpoint = await this.discover();
    return this.endpoint;
  }

  private async discover(): Promise<string> {
    const { issuer } = this.credential;
    const url = new URL(
      '.well-known/openid-configuration',
      issuer.endsWith('/') ? issuer : `${issuer}/`,
    );
    const unanswered = (error: unknown) =>
      new UnansweredError(`OIDC discovery for ${issuer}`, error);
    const document = await withinDeadline(
      this.timing.httpRequestTimeoutMs,
      async (signal) => {
        const response = await fetchOf(this.fetch)(url, { signal }).catch(
          (error: unknown) => {
            throw unanswered(error);
          },
        );
        if (!response.ok) {
          throw new SignInError(
            'discovery',
            `OIDC discovery for ${issuer} failed: HTTP ${response.status} from ${url}`,
            response.status,
          );
        }
        return jsonOf(response, unanswered);
      },
    );
    if (!isObject(document) || !isString(document['token_endpoint'])) {
      throw new SignInError(
        'discovery',
        `OIDC discovery for ${issuer} returned no \`token_endpoint\``,
      );
    }
    return document['token_endpoint'];
  }

  /** The `Authorization` header's value: the account's token, renewed when it is due. */
  async authorization(): Promise<string> {
    return `Bearer ${await this.token()}`;
  }

  /**
   * The account's access token: the one held until it is due for renewal,
   * and a new grant after it.
   *
   * Throws on refusal rather than returning null: a sidecar that cannot prove
   * who it is has nothing useful to do, and the caller's retry policy decides
   * whether this is worth attempting again. A refusal is a `SignInError`
   * carrying the status the issuer answered with; a request that got no
   * answer is an `UnansweredError`.
   *
   * Both requests, the issuer's discovery and the grant, are bounded by the
   * `httpRequestTimeoutMs` of the timing this was made with
   * (protocol/specs/src/client/timing.json): an issuer that
   * accepts a connection and never answers would otherwise hold a process's
   * start, and every renewal after it, for as long as the process lives. Both
   * are sent with the `fetch` this was made with, or the runtime's own.
   */
  token(): Promise<string> {
    return this.inTurn(null);
  }

  /**
   * The account's access token in place of `refused`, which was refused or
   * fell due: the token held when it is not `refused` and not due, and a new
   * grant otherwise. Each of the account's clients names the token it was
   * refused, so one that waited on the grant that renewed it is given what
   * that brought, and makes no grant of its own. It fails as `token` does.
   */
  renew(refused: string): Promise<string> {
    return this.inTurn(refused);
  }

  private inTurn(refused: string | null): Promise<string> {
    const turn = this.asking.then(() => this.granted(refused));
    // The next ask waits for this one whether it brought a token or failed:
    // its failure is its own asker's, who is handed `turn`.
    this.asking = turn.then(
      () => undefined,
      () => undefined,
    );
    return turn;
  }

  /** `token` or `renew`, in its turn: the token held, unless it is due or is `refused`, and a new grant otherwise. */
  private async granted(refused: string | null): Promise<string> {
    const { issuer, clientId } = this.credential;

    if (
      this.held &&
      this.held.renewAt > Date.now() &&
      this.held.token !== refused
    ) {
      return this.held.token;
    }

    const endpoint = await this.tokenEndpoint();
    const form = await proof(this.credential, endpoint);

    const unanswered = (error: unknown) =>
      new UnansweredError(
        `Client-credentials grant for ${clientId} at ${issuer}`,
        error,
      );
    const body = await withinDeadline(
      this.timing.httpRequestTimeoutMs,
      async (signal) => {
        const response = await fetchOf(this.fetch)(endpoint, {
          method: 'POST',
          headers: { 'content-type': 'application/x-www-form-urlencoded' },
          body: form,
          signal,
        }).catch((error: unknown) => {
          throw unanswered(error);
        });

        if (!response.ok) {
          // The status, not the body: a token endpoint's error body can echo the
          // request, and this one carried the secret or the assertion.
          throw new SignInError(
            'exchange',
            `Client-credentials grant for ${clientId} at ${issuer} failed (HTTP ${response.status})`,
            response.status,
          );
        }

        return jsonOf(response, unanswered);
      },
    );
    if (!isObject(body) || !isString(body['access_token'])) {
      throw new SignInError(
        'exchange',
        `Token endpoint for ${issuer} returned no \`access_token\``,
      );
    }

    const token = body['access_token'];
    const expiresIn = body['expires_in'];
    const now = Date.now();
    const lifetimeMs =
      typeof expiresIn === 'number' && expiresIn >= 0
        ? expiresIn * 1000
        : undefined;
    const renewInMs =
      refreshDelayMs(token, now) ??
      (lifetimeMs === undefined
        ? null
        : renewalDelayMs(lifetimeMs, lifetimeMs));
    // A token that states no lifetime is not held, and neither is the one it
    // replaces, rather than either living by a guess: serving a token past
    // its expiry fails at the far end, where the cause is hardest to see. One
    // is used until it is due, and never past its expiry: the schedule's
    // floor is for a timer, which a token already expired must not turn into
    // a loop, and nothing here loops.
    this.held =
      renewInMs === null
        ? null
        : {
            token,
            renewAt:
              now +
              (lifetimeMs === undefined
                ? renewInMs
                : Math.min(renewInMs, lifetimeMs)),
          };
    return token;
  }
}
