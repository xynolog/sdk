import { useEffect, useState } from 'react';
import { MIN_REFRESH_DELAY_MS, renewalDelayMs } from '@xynolog/core';
import type { ResourceId } from '@xynolog/core';
import type { XynologClient } from '@xynolog/sdk';

export interface UseMediaUrlResult {
  url: string | undefined;
  loading: boolean;
}

/** What asking came to, held with the inputs it was asked for. No `url`: no ask has succeeded. */
interface Held {
  client: XynologClient;
  id: ResourceId;
  checksum: string;
  url: string | undefined;
}

/**
 * The address that opens one file of a resource by itself, for what is given
 * an address and nothing else: an `<img>`, PDF.js, a media player, a download
 * link. `checksum` is that of the file's representation. The address is renewed
 * before it ends, and each renewal gives another `url`.
 *
 * Takes the client explicitly (not `useXynolog()`), so a bring-your-own-session
 * host can use it with a bare session; the batteries-included page passes
 * `session.client`.
 */
export function useMediaUrl(
  client: XynologClient | null,
  id: ResourceId,
  checksum: string | undefined,
): UseMediaUrlResult {
  const [held, setHeld] = useState<Held | null>(null);
  // `auth` is only constructed when the client was given an IGatewayOperations:
  // a host on a bare transport has none, and nobody to ask.
  const auth = client?.auth;

  useEffect(() => {
    if (!client || !auth || checksum === undefined) return;
    let stopped = false;
    let asking = false;
    // The wait is counted on two clocks, and is over when either says so: the
    // system's can be set back, and the page's may stop while the machine
    // sleeps.
    let dueOnSystemClock = 0;
    let dueOnPageClock = 0;

    const ask = async () => {
      asking = true;
      const askedOnSystemClock = Date.now();
      const askedOnPageClock = performance.now();
      try {
        const { url, expiresInSeconds } = await auth.mediaUrl(id, checksum);
        if (stopped) return;
        const lifetimeMs = expiresInSeconds * 1000;
        const waitMs = renewalDelayMs(lifetimeMs, lifetimeMs);
        dueOnSystemClock = askedOnSystemClock + waitMs;
        dueOnPageClock = askedOnPageClock + waitMs;
        setHeld({ client, id, checksum, url });
      } catch {
        if (stopped) return;
        setHeld((kept) => kept ?? { client, id, checksum, url: undefined });
      } finally {
        asking = false;
      }
    };

    void ask();
    // The clocks are looked at often, where one timer would wait the whole
    // time: a machine that sleeps may count no time for a timer, and would wake
    // with an address that has ended. An ask that failed is due at the next
    // look.
    const looking = setInterval(() => {
      const due =
        Date.now() >= dueOnSystemClock || performance.now() >= dueOnPageClock;
      if (due && !asking) void ask();
    }, MIN_REFRESH_DELAY_MS);

    return () => {
      stopped = true;
      clearInterval(looking);
      // The interval is what keeps the address good. When it stops the address
      // goes with it: if these same inputs come back later, one from before
      // the gap may have ended.
      setHeld(null);
    };
  }, [client, auth, id, checksum]);

  if (!client || !auth || checksum === undefined)
    return { url: undefined, loading: false };

  // An address answers only for the client and the file it was made for, and
  // that is checked HERE, during render. State cleared in the effect arrives
  // one render late, and for that frame a caller would show the last file as
  // this one.
  if (
    held === null ||
    held.client !== client ||
    held.id !== id ||
    held.checksum !== checksum
  )
    return { url: undefined, loading: true };

  return { url: held.url, loading: false };
}
