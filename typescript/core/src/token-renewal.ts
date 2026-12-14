/**
 * When a token is renewed: the one schedule every holder of a token keeps, a
 * session's and a service account's alike.
 */

import { MIN_REFRESH_DELAY_MS, REFRESH_BEFORE_EXP_MS } from './client-timing';
import { readJson } from './read-json';
import { isObject } from './type-guards';

/**
 * JWT segments are base64**url**, and `atob` is strict base64: it throws
 * `InvalidCharacterError` on `-` and `_`, the two characters base64url
 * substitutes for `+` and `/`, and it wants the `=` padding JWTs omit.
 *
 * Pure-ASCII payloads seldom produce those characters, so a bare `atob`
 * appears to work. A non-ASCII `name` claim produces them often — 2 of 8
 * sample names, "Zoë Fauré" among them — and it is deterministic per
 * account, so an affected user hits it on every token they are ever issued.
 *
 * The consequence is not a missing refresh. `isJwtExpired` answers `true`
 * when the payload will not parse, and it gates both startup and the KB
 * panel's status — so under a bare `atob` those users' perfectly valid
 * sessions read as expired, every time. `TextDecoder` rather than a
 * charCode loop because the payload is UTF-8 by definition, and that is the
 * whole reason those bytes are there.
 */
function decodeBase64Url(segment: string): string {
  const base64 = segment.replace(/-/g, '+').replace(/_/g, '/');
  const padded = base64.padEnd(
    base64.length + ((4 - (base64.length % 4)) % 4),
    '=',
  );
  const binary = atob(padded);
  const bytes = Uint8Array.from(binary, (ch) => ch.charCodeAt(0));
  return new TextDecoder().decode(bytes);
}

/** A JWT's payload; null when the token is no JWT, or its payload no JSON. */
export function jwtPayload(token: string): unknown {
  try {
    const parts = token.split('.');
    if (parts.length !== 3 || !parts[1]) return null;
    return readJson(decodeBase64Url(parts[1]));
  } catch {
    return null;
  }
}

/** A claim of `token`'s that is a count of seconds; undefined when it states none. */
export function secondsClaim(token: string, name: string): number | undefined {
  const payload = jwtPayload(token);
  if (!isObject(payload)) return undefined;
  const claim = payload[name];
  return typeof claim === 'number' ? claim : undefined;
}

/**
 * How long to wait before renewing a token that lives `lifetimeMs` in all and
 * has `remainingMs` of it left.
 *
 * **The margin is a fraction of the token's OWN lifetime**, capped at
 * {@link REFRESH_BEFORE_EXP_MS}. That is the whole point: a constant margin can
 * equal — or exceed — the lifetime of a token some issuer mints, and when it
 * does, the subtraction yields a moment already past. Half the lifetime cannot,
 * for any lifetime, so no issuer's configuration can produce a refresh loop. This
 * matters beyond the realm Xynolog runs: for `type = "oidc"` the launcher
 * deliberately refuses to set a lifespan at all, so an external issuer's
 * lifetime is not ours to correct and the client is the only place that can be
 * right for every issuer.
 */
export function renewalDelayMs(
  lifetimeMs: number,
  remainingMs: number,
): number {
  const marginMs = Math.min(REFRESH_BEFORE_EXP_MS, Math.max(0, lifetimeMs) / 2);
  return Math.max(MIN_REFRESH_DELAY_MS, remainingMs - marginMs);
}

/**
 * How long to wait before proactively refreshing `token`, or `null` when it
 * carries no `exp` to schedule against (the caller then schedules nothing):
 * {@link renewalDelayMs} of the lifetime its claims state.
 */
export function refreshDelayMs(
  token: string,
  now: number = Date.now(),
): number | null {
  const exp = secondsClaim(token, 'exp');
  if (!exp) return null;

  const expMs = exp * 1000;
  const iat = secondsClaim(token, 'iat');
  // `exp - iat` is the lifetime the issuer chose. Without `iat` — not every
  // issuer sends one — the remaining life is the only lifetime observable,
  // and halving that is bounded too, which is the property that matters.
  const lifetimeMs = iat ? (exp - iat) * 1000 : expMs - now;
  return renewalDelayMs(lifetimeMs, expMs - now);
}
