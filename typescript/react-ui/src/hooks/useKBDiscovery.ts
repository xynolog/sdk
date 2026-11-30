'use client';

/**
 * Browser ↔ launcher KB discovery — the react-ui binding.
 *
 * Thin by design: the sdk's `subscribeDiscovery` owns every discovery
 * semantic (validation, version gate, absent taxonomy, diffing); this hook
 * owns only React lifecycle — `enabled` (pause-when-closed), document
 * visibility (pause-when-hidden), and unmount teardown — and holds the last
 * emitted `DiscoveryState`. The transport lives for the hook's lifetime, so
 * a pause/resume cycle reuses it and its remembered ETag can 304 on resume.
 * No merge policy here: react-ui owns no KB registry.
 */

import { useEffect, useMemo, useState } from 'react';
import { httpDiscovery, subscribeDiscovery } from '@xynolog/sdk';
import type {
  DiscoveryState,
  DiscoveryTransport,
  TransportTiming,
} from '@xynolog/sdk';
import type { DiscoveredKB } from '@xynolog/core';

export type KBDiscoveryOptions = {
  /** Pause entirely (e.g. the KB panel is closed). Default true. */
  enabled?: boolean;
  /** Poll interval, forwarded to the sdk subscription (sdk default applies when omitted). */
  intervalMs?: number;
} & (
  | {
      /** What the document is read with (tests, non-default URL). */
      transport: DiscoveryTransport;
    }
  | {
      /** The timing of the same-origin `httpDiscovery` the document is read with: one record for the hook's life, as a new one starts a new transport. */
      timing: TransportTiming;
    }
);

export interface KBDiscoveryResult {
  /**
   * Last known discovery state; `null` before the first emission. While
   * paused (disabled or hidden) the last known state is retained — a resumed
   * subscription's immediate poll replaces it promptly.
   */
  state: DiscoveryState | null;
  /** Convenience projection: the managed list, `[]` otherwise. */
  kbs: DiscoveredKB[];
}

export function useKBDiscovery(options: KBDiscoveryOptions): KBDiscoveryResult {
  const enabled = options.enabled ?? true;
  const intervalMs = options.intervalMs;
  const source = 'transport' in options ? options.transport : options.timing;

  // One transport per hook life (or per transport or timing change):
  // httpDiscovery holds the last good ETag, which must survive pause/resume
  // to 304 on resume.
  const transport = useMemo(
    () => ('read' in source ? source : httpDiscovery(source)),
    [source],
  );

  const [visible, setVisible] = useState(
    () => typeof document === 'undefined' || !document.hidden,
  );
  const [state, setState] = useState<DiscoveryState | null>(null);

  useEffect(() => {
    const onVisibilityChange = () => setVisible(!document.hidden);
    document.addEventListener('visibilitychange', onVisibilityChange);
    return () =>
      document.removeEventListener('visibilitychange', onVisibilityChange);
  }, []);

  useEffect(() => {
    if (!enabled || !visible) return;
    const subscription = subscribeDiscovery(
      transport,
      intervalMs !== undefined ? { intervalMs } : undefined,
    ).subscribe((diff) => setState(diff.state));
    return () => subscription.unsubscribe();
  }, [enabled, visible, transport, intervalMs]);

  return {
    state,
    kbs: state?.kind === 'managed' ? state.kbs : [],
  };
}
