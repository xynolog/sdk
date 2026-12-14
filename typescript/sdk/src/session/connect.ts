/**
 * What a completed sign-in learns about the knowledge base it reached: what
 * the KB says of itself, read from the KB with the fresh token, never assumed
 * from the address the user typed or the row they clicked.
 */

import { BehaviorSubject } from 'rxjs';
import { HttpContentTransport, HttpTransport } from '@xynolog/http-transport';
import {
  AccessToken,
  baseUrl,
  BusRequestError,
  kbDid,
  replyChannelsFor,
  type ClientTiming,
  type ConnectionIdentity,
  type IdentityUnverifiableReason,
  type KbDescription,
  type KbDid,
  type TransportTiming,
} from '@xynolog/core';
import { XynologClient } from '../client';
import type { HttpEndpoint } from '@xynolog/core';
import { kbGatewayUrl } from './storage';

/**
 * Thrown when the sign-in succeeded but the KB's identity cannot be
 * established. A registered KB REQUIRES a did, and there is nothing
 * legitimate to fall back to: an address says which running copy answers,
 * not which knowledge base it is, so inventing a did from one is a category
 * error. The two reasons stay apart deliberately — one message for both
 * once hid a live auth bug from the UI.
 */
export class IdentityUnverifiableError extends Error {
  constructor(
    readonly reason: IdentityUnverifiableReason,
    detail: string,
  ) {
    super(detail);
    this.name = 'IdentityUnverifiableError';
  }
}

/**
 * What the knowledge base at `target` says it is, asked with `access` by a
 * client of `clientTiming` over a transport of `transportTiming`.
 */
export async function describeConnection(
  target: HttpEndpoint,
  access: string,
  clientTiming: ClientTiming,
  transportTiming: TransportTiming,
  fetch?: typeof globalThis.fetch,
): Promise<ConnectionIdentity> {
  // The KB describes itself only to a signed-in caller, so the throwaway
  // client carries the token from birth. It subscribes to this one
  // operation's replies and nothing else, and sends with `fetch` when it is
  // given one. Everything it opens is torn down on every exit.
  const token$ = new BehaviorSubject<AccessToken | null>(AccessToken(access));
  const transport = new HttpTransport({
    baseUrl: baseUrl(kbGatewayUrl(target)),
    token$,
    channels: replyChannelsFor(['browse:kb-requested']),
    ...(fetch ? { fetch } : {}),
    timing: transportTiming,
  });
  const client = new XynologClient(
    transport,
    new HttpContentTransport(transport),
    transport,
    { timing: clientTiming },
  );
  try {
    let description: KbDescription;
    try {
      description = await client.browse.kb();
    } catch (e) {
      // A refusal is the KB answering that it cannot say what it is; any
      // other failure is not having reached it.
      const reason: IdentityUnverifiableReason =
        e instanceof BusRequestError && e.code === 'bus.rejected'
          ? 'not-reported'
          : 'unreachable';
      throw new IdentityUnverifiableError(
        reason,
        e instanceof Error ? e.message : String(e),
      );
    }
    let did: KbDid;
    try {
      did = kbDid(description.domain);
    } catch (e) {
      // A domain no did can hold says nothing of who this is.
      throw new IdentityUnverifiableError(
        'not-reported',
        e instanceof Error ? e.message : String(e),
      );
    }
    return { did, description };
  } finally {
    client.dispose();
    token$.complete();
  }
}
