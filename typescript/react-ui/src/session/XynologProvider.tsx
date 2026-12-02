'use client';

/**
 * XynologProvider — the single React provider for session state.
 * Puts the module-scoped XynologBrowser singleton into context so
 * `useXynolog()` can hand it back. Does not own the browser's lifetime
 * — the browser lives outside React, constructed lazily by `getBrowser()`
 * and disposed only via `__resetForTests` (never in production).
 *
 * Defaults to `WebBrowserStorage` + `createHttpSessionFactory(...)` over the
 * host's `clientTiming` and `transportTiming` (the canonical web setup).
 * Hosts that need a different shape — Electron / Tauri with a
 * filesystem-backed storage, a session factory for a non-HTTP transport,
 * etc. — pass `storage` and/or `sessionFactory` to override the defaults.
 * Tests typically construct a `XynologBrowser` directly and inject it via
 * `browser`.
 */

import { createContext, useContext, useMemo, type ReactNode } from 'react';
import {
  XynologBrowser,
  createHttpSessionFactory,
  getBrowser,
  type ClientTiming,
  type SessionFactory,
  type SessionStorage,
  type TransportTiming,
} from '@xynolog/sdk';
import { WebBrowserStorage } from './web-browser-storage';

const XynologContext = createContext<XynologBrowser | null>(null);

/** The browser the provider builds: the host's timing, and what it overrides of the defaults. */
export interface XynologProviderBuilds {
  /** Override the default `WebBrowserStorage`. Useful for non-browser hosts (Electron/Tauri filesystem-backed adapters). */
  storage?: SessionStorage;
  /** Override the default HTTP session factory. Useful for non-HTTP transports. */
  sessionFactory?: SessionFactory;
  /** The timing of every client the browser and its default session factory make. */
  clientTiming: ClientTiming;
  /** The timing of every transport the browser and its default session factory make, and of a sign-in's requests. */
  transportTiming: TransportTiming;
}

export type XynologProviderProps = { children: ReactNode } & (
  | {
      /** Inject a fully-constructed browser (tests, embedded hosts that build their own). */
      browser: XynologBrowser;
    }
  | XynologProviderBuilds
);

/** The module's browser, built on the first call from what the host gives. */
function builtBrowser({
  storage,
  sessionFactory,
  clientTiming,
  transportTiming,
}: XynologProviderBuilds): XynologBrowser {
  return getBrowser({
    storage: storage ?? new WebBrowserStorage(),
    sessionFactory:
      sessionFactory ??
      createHttpSessionFactory({ clientTiming, transportTiming }),
    clientTiming,
    transportTiming,
  });
}

export function XynologProvider(props: XynologProviderProps) {
  if ('browser' in props) {
    return (
      <XynologContext.Provider value={props.browser}>
        {props.children}
      </XynologContext.Provider>
    );
  }
  return <BuildingProvider {...props} />;
}

function BuildingProvider({
  children,
  storage,
  sessionFactory,
  clientTiming,
  transportTiming,
}: XynologProviderBuilds & { children: ReactNode }) {
  // `useMemo` here is a stable read, not a factory: `getBrowser()` returns
  // the module singleton, so re-renders observe the same instance. The
  // first call to `getBrowser` wins; subsequent renders see the same
  // instance regardless of prop changes.
  const value = useMemo(
    () =>
      builtBrowser({ storage, sessionFactory, clientTiming, transportTiming }),
    [storage, sessionFactory, clientTiming, transportTiming],
  );
  return (
    <XynologContext.Provider value={value}>{children}</XynologContext.Provider>
  );
}

export function useXynolog(): XynologBrowser {
  const ctx = useContext(XynologContext);
  if (!ctx) {
    throw new Error('useXynolog must be used within a <XynologProvider>');
  }
  return ctx;
}
