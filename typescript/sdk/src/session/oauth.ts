/**
 * The session layer as an OAuth public client against the issuer a knowledge
 * base trusts: issuer discovery from the KB's resource metadata (RFC 9728),
 * the authorization-code grant with PKCE (RFC 7636) for a browser, the
 * device authorization grant (RFC 8628) for a script, the refresh grant, and
 * token revocation (RFC 7009). Plain fetch against the issuer: the caller's
 * when one is given, the runtime's otherwise. Nothing here names a vendor,
 * and no password ever passes through this module.
 */

import { APIError, HttpTransport } from '@xynolog/http-transport';
import {
  AccessToken,
  BROWSER_CLIENT_ID,
  DEVICE_POLL_FLOOR_MS,
  DEVICE_POLL_MS,
  DEVICE_SLOW_DOWN_MS,
  REFRESH_RETRY,
  PENDING_AUTHORIZATION_KEY,
  RETRY_RULES,
  SCRIPT_CLIENT_ID,
  SIGN_IN_SCOPE,
  SignInError,
  base64url,
  baseUrl,
  faultOf,
  isObject,
  isString,
  jsonOf,
  readJson,
  refuseNonFinite,
  retryWithBackoff,
  sha256,
  whyUnanswered,
  withinDeadline,
} from '@xynolog/core';
import type { SignInErrorCode, TransportTiming } from '@xynolog/core';
import type {
  BeginAuthorizationOptions,
  DeviceCode,
  HttpEndpoint,
  IssuedTokens,
  PendingAuthorization,
  StoredSession,
} from '@xynolog/core';
import { fetchOf } from '../fetch-of';
import type { SessionStorage } from './session-storage';
import type { SignInKept } from './sign-in-kept';
import { isJwtExpired, kbGatewayUrl } from './storage';

// All of `crypto` this module may use: what a browser gives every page.
// `crypto.subtle` and `crypto.randomUUID` exist only in a secure context, and
// a sign-in has to work from an origin that is not one, so reaching for either
// here does not compile.
declare const crypto: {
  getRandomValues<T extends ArrayBufferView>(array: T): T;
};

export { BROWSER_CLIENT_ID, SCRIPT_CLIENT_ID };
export type { SignInErrorCode };
const DEVICE_GRANT = 'urn:ietf:params:oauth:grant-type:device_code';

/**
 * The knowledge base names its issuer (resource metadata); the issuer names
 * its endpoints (OpenID discovery). A client that knows a gateway's address
 * knows everything — no configuration on this side. Each request has
 * `timing`'s `httpRequestTimeoutMs`.
 */
export async function discoverIssuer(
  target: HttpEndpoint,
  timing: TransportTiming,
  fetch?: typeof globalThis.fetch,
): Promise<PendingAuthorization['issuer']> {
  // It asks one HTTP question and awaits no operation's reply, so its stream names no channel.
  const transport = new HttpTransport({
    baseUrl: baseUrl(kbGatewayUrl(target)),
    channels: [],
    ...(fetch ? { fetch } : {}),
    timing,
  });
  let issuer: string;
  try {
    const metadata = await transport.getProtectedResourceMetadata();
    const [first] = metadata.authorization_servers;
    if (!first)
      throw new SignInError(
        'no-issuer',
        'The knowledge base trusts no external issuer',
      );
    issuer = first;
  } catch (err) {
    if (err instanceof SignInError) throw err;
    if (err instanceof APIError && err.status === 404) {
      throw new SignInError(
        'no-issuer',
        'The knowledge base trusts no external issuer',
      );
    }
    throw new SignInError(
      'discovery',
      `The knowledge base did not answer its resource metadata: ${err instanceof Error ? err.message : String(err)}`,
    );
  } finally {
    transport.dispose();
  }

  const unanswered = (error: unknown) =>
    new SignInError(
      'discovery',
      `Issuer ${issuer}: discovery was not answered: ${whyUnanswered(error)}`,
    );
  const doc = await withinDeadline(
    timing.httpRequestTimeoutMs,
    async (signal) => {
      const response = await fetchOf(fetch)(
        `${issuer.replace(/\/$/, '')}/.well-known/openid-configuration`,
        {
          headers: { Accept: 'application/json' },
          signal,
        },
      ).catch((error: unknown) => {
        throw unanswered(error);
      });
      if (!response.ok) {
        throw new SignInError(
          'discovery',
          `Issuer ${issuer}: discovery answered HTTP ${response.status}`,
        );
      }
      return jsonOf(response, unanswered);
    },
  );
  if (
    !isObject(doc) ||
    doc['issuer'] !== issuer ||
    !isString(doc['authorization_endpoint']) ||
    !isString(doc['token_endpoint'])
  ) {
    throw new SignInError(
      'discovery',
      `Issuer ${issuer}: its discovery document is not an OpenID configuration for it`,
    );
  }
  return {
    issuer,
    authorization: doc['authorization_endpoint'],
    token: doc['token_endpoint'],
    ...(isString(doc['device_authorization_endpoint'])
      ? { device: doc['device_authorization_endpoint'] }
      : {}),
    ...(isString(doc['revocation_endpoint'])
      ? { revocation: doc['revocation_endpoint'] }
      : {}),
  };
}

// ---------- PKCE ----------

function randomUrlSafe(bytes: number): string {
  const buffer = new Uint8Array(bytes);
  crypto.getRandomValues(buffer);
  return base64url(buffer);
}

/** RFC 7636 §4.2: BASE64URL(SHA-256(verifier)). */
export function codeChallenge(verifier: string): string {
  return base64url(sha256(new TextEncoder().encode(verifier)));
}

// ---------- Authorization code with PKCE (a browser) ----------

/**
 * What is kept of a sign-in a client made, as `clientId`, at `issuer`: the
 * tokens it was issued, and where they are renewed and revoked.
 */
export function storedSessionOf(
  clientId: string,
  issuer: Pick<PendingAuthorization['issuer'], 'token' | 'revocation'>,
  tokens: IssuedTokens,
): StoredSession {
  return {
    access: AccessToken(tokens.access),
    refresh: tokens.refresh,
    clientId,
    tokenEndpoint: issuer.token,
    ...(issuer.revocation ? { revocationEndpoint: issuer.revocation } : {}),
  };
}

/**
 * Start the authorization-code grant: discover the issuer, remember the
 * pending sign-in, and return the URL the host navigates the user to. The
 * knowledge base and its issuer are asked with `timing` and `fetch`, or the
 * runtime's own.
 */
export async function beginAuthorization(
  opts: BeginAuthorizationOptions,
  pending: SessionStorage,
  timing: TransportTiming,
  fetch?: typeof globalThis.fetch,
): Promise<string> {
  const issuer = await discoverIssuer(opts.target, timing, fetch);
  const verifier = randomUrlSafe(48);
  const state = randomUrlSafe(24);
  const record: PendingAuthorization = {
    state,
    verifier,
    redirectUri: opts.redirectUri,
    target: opts.target,
    issuer,
    ...(opts.kbId !== undefined ? { kbId: opts.kbId } : {}),
    ...(opts.expectedDid !== undefined
      ? { expectedDid: opts.expectedDid }
      : {}),
    ...(opts.expectedName !== undefined
      ? { expectedName: opts.expectedName }
      : {}),
  };
  pending.set(
    PENDING_AUTHORIZATION_KEY,
    JSON.stringify(record, refuseNonFinite),
  );
  const url = new URL(issuer.authorization);
  url.searchParams.set('response_type', 'code');
  url.searchParams.set('client_id', BROWSER_CLIENT_ID);
  url.searchParams.set('redirect_uri', opts.redirectUri);
  url.searchParams.set('scope', SIGN_IN_SCOPE);
  url.searchParams.set('state', state);
  url.searchParams.set('code_challenge', codeChallenge(verifier));
  url.searchParams.set('code_challenge_method', 'S256');
  return url.toString();
}

/**
 * Finish the authorization-code grant from the URL the issuer sent the user
 * back to. One-shot: the pending record is taken, in one step, before
 * anything else happens, because an authorization code is single-use and a
 * replayed callback must find nothing to complete. The code is exchanged
 * with `timing` and `fetch`, or the runtime's own.
 */
export async function completeAuthorization(
  callbackUrl: string,
  pending: SessionStorage,
  timing: TransportTiming,
  fetch?: typeof globalThis.fetch,
): Promise<{ pending: PendingAuthorization; tokens: IssuedTokens }> {
  let taken: string | null = null;
  pending.update(PENDING_AUTHORIZATION_KEY, (stored) => {
    taken = stored;
    return null;
  });
  const record = taken === null ? null : parsePending(taken);
  if (!record)
    throw new SignInError('no-pending', 'No sign-in is pending here');

  const url = new URL(callbackUrl);
  const error = url.searchParams.get('error');
  if (error) {
    throw new SignInError(
      error === 'access_denied' ? 'denied' : 'exchange',
      url.searchParams.get('error_description') ?? error,
    );
  }
  if (url.searchParams.get('state') !== record.state) {
    throw new SignInError(
      'state',
      'The sign-in response does not belong to the pending sign-in',
    );
  }
  const code = url.searchParams.get('code');
  if (!code)
    throw new SignInError(
      'exchange',
      'The sign-in response carries no authorization code',
    );

  const tokens = await tokenGrant(
    record.issuer.token,
    {
      grant_type: 'authorization_code',
      code,
      redirect_uri: record.redirectUri,
      client_id: BROWSER_CLIENT_ID,
      code_verifier: record.verifier,
    },
    timing,
    fetch,
  );
  if (!tokens.refresh) {
    throw new SignInError(
      'exchange',
      'The issuer returned no refresh token — the session could not outlive its first access token',
    );
  }
  return {
    pending: record,
    tokens: { access: tokens.access, refresh: tokens.refresh },
  };
}

const isPendingAuthorization = (
  value: unknown,
): value is PendingAuthorization =>
  faultOf('PendingAuthorization', value) === undefined;

function parsePending(raw: string): PendingAuthorization | null {
  let value: unknown;
  try {
    value = readJson(raw);
  } catch {
    return null;
  }
  return isPendingAuthorization(value) ? value : null;
}

// ---------- Token endpoint ----------

/**
 * One request of the issuer. It has a deadline, `timing`'s
 * `httpRequestTimeoutMs`: an issuer that accepts a connection and never
 * answers would otherwise hold a renewal, and the session waiting on it, for
 * as long as the page lives. A request that passes its deadline rejects as
 * one that got no answer, which a renewal tries again inside its budget.
 */
async function postForm(
  endpoint: string,
  form: Record<string, string>,
  timing: TransportTiming,
  fetch: typeof globalThis.fetch | undefined,
): Promise<{ status: number; body: Record<string, unknown> | null }> {
  const unanswered = (error: unknown) =>
    new SignInError(
      'exchange',
      `The issuer did not answer: ${whyUnanswered(error)}`,
    );
  return withinDeadline(timing.httpRequestTimeoutMs, async (signal) => {
    const response = await fetchOf(fetch)(endpoint, {
      method: 'POST',
      headers: {
        'Content-Type': 'application/x-www-form-urlencoded',
        Accept: 'application/json',
      },
      body: new URLSearchParams(form),
      signal,
    }).catch((error: unknown) => {
      throw unanswered(error);
    });
    const body = await jsonOf(response, unanswered);
    return { status: response.status, body: isObject(body) ? body : null };
  });
}

function oauthError(body: Record<string, unknown> | null): string | undefined {
  return body && isString(body['error']) ? body['error'] : undefined;
}

function refusal(status: number, body: Record<string, unknown> | null): string {
  const code = oauthError(body);
  if (!code) return `HTTP ${status}`;
  return body && isString(body['error_description'])
    ? `${code}: ${body['error_description']}`
    : code;
}

async function tokenGrant(
  endpoint: string,
  form: Record<string, string>,
  timing: TransportTiming,
  fetch: typeof globalThis.fetch | undefined,
): Promise<{ access: string; refresh?: string }> {
  const { status, body } = await postForm(endpoint, form, timing, fetch);
  if (status !== 200 || !body || !isString(body['access_token'])) {
    throw new SignInError(
      'exchange',
      `The issuer refused the token request (${refusal(status, body)})`,
      status,
    );
  }
  return {
    access: body['access_token'],
    ...(isString(body['refresh_token'])
      ? { refresh: body['refresh_token'] }
      : {}),
  };
}

/**
 * The refresh grant, asked with `timing` and `fetch` or the runtime's own. An
 * issuer that does not rotate refresh tokens returns none; the one held stays
 * current.
 */
export async function refreshAtIssuer(
  tokenEndpoint: string,
  clientId: string,
  refreshToken: string,
  timing: TransportTiming,
  fetch?: typeof globalThis.fetch,
): Promise<IssuedTokens> {
  const tokens = await tokenGrant(
    tokenEndpoint,
    {
      grant_type: 'refresh_token',
      refresh_token: refreshToken,
      client_id: clientId,
    },
    timing,
    fetch,
  );
  return { access: tokens.access, refresh: tokens.refresh ?? refreshToken };
}

/**
 * Renew the sign-in `kept` holds at its issuer, and keep the rotation there.
 *
 * **Null means only that nothing is kept** — an absence, not a failure. A
 * renewal that FAILS throws, carrying the issuer's own words, its last
 * status when it answered one, and, when the retry budget ran out, how many
 * attempts it took to give up.
 *
 * `null` is deliberately that narrow: a failure throws specifically to keep
 * the cause, which a bare `null` cannot carry, and the session reads it — at
 * its start, only the issuer's refusal forgets the kept sign-in. Without
 * the attempt count, an operator reading `Token refresh failed: HTTP 503`
 * cannot tell whether that was tried once or four times, and the difference
 * decides whether they look at the network or at the issuer.
 *
 * **A refusal and an outage are not the same event.** A bare
 * `catch { return null }` would let one lost packet end a session exactly
 * like a revocation. `RETRY_RULES.refresh` draws the line — the issuer's answer
 * is the verdict, its absence never is — and the retry lives here rather than
 * in the session because retry belongs in the callback, which owns the HTTP
 * call.
 *
 * The budget is bounded, which is the answer to the objection to retrying
 * before terminating — an invisible zombie session would be worse than a
 * visible re-login, so this only ever delays the re-login, never replaces it.
 *
 * `holding` is the access token the renewer holds: the one the gateway
 * refused, or the one due; null for none. A kept one that is another and
 * has not expired was renewed elsewhere meanwhile, by another context or
 * another program: it is given as it is, and the refresh token, which the
 * issuer may have replaced, is not spent
 * (protocol/definitions/schemas/sign_in_store/README.md, Renewing it).
 *
 * The issuer is asked with `timing` and `fetch`, or the runtime's own.
 */
export async function renewKept(
  kept: SignInKept,
  holding: string | null,
  timing: TransportTiming,
  fetch?: typeof globalThis.fetch,
): Promise<string | null> {
  const held = kept.held();
  if (!held) return null;
  if (held.access !== holding && !isJwtExpired(held.access)) return held.access;

  let attempts = 0;
  try {
    const { access, refresh } = await retryWithBackoff(
      () => {
        attempts += 1;
        return refreshAtIssuer(
          held.tokenEndpoint,
          held.clientId,
          held.refresh,
          timing,
          fetch,
        );
      },
      // `status` absent means `fetch` threw before a response existed, which
      // the rule reads as transient — the one place absence means "try again".
      (error) =>
        RETRY_RULES.refresh.retryable(
          error instanceof SignInError && error.status !== undefined
            ? { status: error.status }
            : {},
        ),
      REFRESH_RETRY,
    );
    // Kept against what is kept NOW, as one step, not what was read before
    // the grant: a sign-in signed out, or ended, while it was being renewed
    // is gone. Writing it back would undo that with a refresh token nobody
    // revoked, and handing its token to the caller would give a session that
    // is over a credential again. A sign-in that no longer holds the tokens
    // read was renewed some other way meanwhile: that stands, and its access
    // token is the one given.
    return kept.renewed(held, access, refresh);
  } catch (error) {
    // One attempt means the issuer answered and the answer was final; more
    // means the budget ran out. Saying which is the whole point of counting.
    // What is not the issuer's, a place that would not keep the renewal, is
    // its own error.
    if (attempts <= 1 || !(error instanceof SignInError)) throw error;
    throw new SignInError(
      'exchange',
      `The session could not be renewed after ${attempts} attempts: ${error.message}`,
      error.status,
    );
  }
}

/**
 * RFC 7009, asked with `timing` and `fetch` or the runtime's own. The issuer
 * answers 200 for a token it already forgot, so this is idempotent.
 */
export async function revokeAtIssuer(
  revocationEndpoint: string,
  clientId: string,
  refreshToken: string,
  timing: TransportTiming,
  fetch?: typeof globalThis.fetch,
): Promise<void> {
  const { status } = await postForm(
    revocationEndpoint,
    {
      token: refreshToken,
      token_type_hint: 'refresh_token',
      client_id: clientId,
    },
    timing,
    fetch,
  );
  if (status !== 200)
    throw new SignInError(
      'exchange',
      `The issuer refused the revocation (HTTP ${status})`,
    );
}

// ---------- Device authorization grant (a script) ----------

export interface DeviceGrantOptions {
  target: HttpEndpoint;
  /** Where to send the person, once the issuer has minted a code. */
  onCode: (code: DeviceCode) => void;
  signal?: AbortSignal;
  /** The timing the knowledge base and its issuer are asked with: each request has its `httpRequestTimeoutMs`. */
  timing: TransportTiming;
  /** What the knowledge base and its issuer are asked with. Absent, the runtime's own `fetch`. */
  fetch?: typeof fetch;
}

/**
 * Sign in as a person from a process with no browser: the issuer mints a
 * code, the person approves it wherever they have one, and this polls the
 * token endpoint at the issuer's interval until the tokens arrive.
 */
export async function signInWithDeviceGrant(
  opts: DeviceGrantOptions,
): Promise<{ issuer: PendingAuthorization['issuer']; tokens: IssuedTokens }> {
  const issuer = await discoverIssuer(opts.target, opts.timing, opts.fetch);
  if (!issuer.device) {
    throw new SignInError(
      'discovery',
      `Issuer ${issuer.issuer} offers no device authorization endpoint — the device grant needs one enabled for client ${SCRIPT_CLIENT_ID}`,
    );
  }
  const { status, body } = await postForm(
    issuer.device,
    { client_id: SCRIPT_CLIENT_ID, scope: SIGN_IN_SCOPE },
    opts.timing,
    opts.fetch,
  );
  const expiresIn = body?.['expires_in'];
  if (
    status !== 200 ||
    !body ||
    !isString(body['device_code']) ||
    !isString(body['user_code']) ||
    !isString(body['verification_uri']) ||
    typeof expiresIn !== 'number' ||
    expiresIn < 0
  ) {
    throw new SignInError(
      'exchange',
      `The issuer refused the device authorization request (${refusal(status, body)})`,
    );
  }
  opts.onCode({
    userCode: body['user_code'],
    verificationUri: body['verification_uri'],
    ...(isString(body['verification_uri_complete'])
      ? { verificationUriComplete: body['verification_uri_complete'] }
      : {}),
    expiresIn,
  });

  let interval = Math.max(
    typeof body['interval'] === 'number'
      ? body['interval'] * 1000
      : DEVICE_POLL_MS,
    DEVICE_POLL_FLOOR_MS,
  );
  const deadline = Date.now() + expiresIn * 1000;
  for (;;) {
    await sleep(interval, opts.signal);
    if (Date.now() > deadline)
      throw new SignInError(
        'expired',
        'The code expired before it was approved',
      );
    const poll = await postForm(
      issuer.token,
      {
        grant_type: DEVICE_GRANT,
        device_code: body['device_code'],
        client_id: SCRIPT_CLIENT_ID,
      },
      opts.timing,
      opts.fetch,
    );
    if (
      poll.status === 200 &&
      poll.body &&
      isString(poll.body['access_token'])
    ) {
      const refresh = poll.body['refresh_token'];
      if (!isString(refresh)) {
        throw new SignInError(
          'exchange',
          'The issuer returned no refresh token — the session could not outlive its first access token',
        );
      }
      return { issuer, tokens: { access: poll.body['access_token'], refresh } };
    }
    switch (oauthError(poll.body)) {
      case 'authorization_pending':
        break;
      case 'slow_down':
        interval += DEVICE_SLOW_DOWN_MS;
        break;
      case 'access_denied':
        throw new SignInError('denied', 'The sign-in was denied at the issuer');
      case 'expired_token':
        throw new SignInError(
          'expired',
          'The code expired before it was approved',
        );
      default:
        throw new SignInError(
          'exchange',
          `The issuer refused the token request (${refusal(poll.status, poll.body)})`,
        );
    }
  }
}

function sleep(ms: number, signal?: AbortSignal): Promise<void> {
  return new Promise((resolve, reject) => {
    if (signal?.aborted) {
      reject(new SignInError('aborted', 'The sign-in was abandoned'));
      return;
    }
    const onAbort = () => {
      clearTimeout(timer);
      reject(new SignInError('aborted', 'The sign-in was abandoned'));
    };
    const timer = setTimeout(() => {
      signal?.removeEventListener('abort', onAbort);
      resolve();
    }, ms);
    signal?.addEventListener('abort', onAbort, { once: true });
  });
}
