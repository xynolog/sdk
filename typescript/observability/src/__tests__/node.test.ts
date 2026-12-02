/**
 * Tests for `initObservabilityNode` and `shutdownObservabilityNode`.
 *
 * `node.ts` keeps module-level singletons (tracer + meter providers) and
 * registers signal handlers when it installs them. Every test re-imports the
 * module fresh (`vi.resetModules()`). Signal handlers registered against the
 * real `process` are cleaned up via the `shutdownObservabilityNode` path or
 * by removing any listeners the test added.
 *
 * The exporters read where they export from the environment; each test names
 * a port there that refuses at once, so that what a shutdown exports goes
 * nowhere, and soon.
 */

import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest';
import { propagation, trace } from '@opentelemetry/api';
import { ServiceEnvironmentVariable } from '@xynolog/core';

type NodeModule = typeof import('../node');

async function loadFresh(): Promise<NodeModule> {
  vi.resetModules();
  return import('../node');
}

const ENDPOINT = ServiceEnvironmentVariable.OTEL_EXPORTER_OTLP_ENDPOINT;

/** Every event `initObservabilityNode` attaches to the real `process`. */
const REGISTERED_EVENTS = ['SIGTERM', 'SIGINT'] as const;
type RegisteredEvent = (typeof REGISTERED_EVENTS)[number];

const CONFIG = { serviceName: 'svc', serviceVersion: '1.2.3' };

let savedEndpoint: string | undefined;
let preExistingCounts: Record<RegisteredEvent, number>;

beforeEach(() => {
  savedEndpoint = process.env[ENDPOINT];
  process.env[ENDPOINT] = 'http://127.0.0.1:9';
  preExistingCounts = {
    SIGTERM: process.listenerCount('SIGTERM'),
    SIGINT: process.listenerCount('SIGINT'),
  };
});

afterEach(async () => {
  const mod = await import('../node');
  await mod.shutdownObservabilityNode();
  // Drain every listener this test added.
  for (const event of REGISTERED_EVENTS) {
    for (const handler of process
      .listeners(event)
      .slice(preExistingCounts[event])) {
      process.off(event, handler);
    }
  }
  if (savedEndpoint === undefined) delete process.env[ENDPOINT];
  else process.env[ENDPOINT] = savedEndpoint;
});

describe('initObservabilityNode', () => {
  it('installs the providers and registers signal handlers', async () => {
    const { initObservabilityNode } = await loadFresh();
    expect(initObservabilityNode(CONFIG)).toBe(true);
    expect(process.listenerCount('SIGTERM')).toBe(
      preExistingCounts.SIGTERM + 1,
    );
    expect(process.listenerCount('SIGINT')).toBe(preExistingCounts.SIGINT + 1);
  });

  it('is idempotent — second call returns false', async () => {
    const { initObservabilityNode } = await loadFresh();
    expect(initObservabilityNode(CONFIG)).toBe(true);
    expect(initObservabilityNode(CONFIG)).toBe(false);
  });

  it('records a span started with no parent: parentbased_always_on, OTEL_TRACES_SAMPLER unset', async () => {
    // The global tracer provider is set once per process; this case installs its own.
    trace.disable();
    const { initObservabilityNode } = await loadFresh();
    expect(initObservabilityNode(CONFIG)).toBe(true);
    // Left unended, so there is nothing for the shutdown to export.
    const span = trace.getTracer('probe').startSpan('probe');
    expect(span.isRecording()).toBe(true);
  });

  it('installs no propagator: the SDK writes W3C trace context itself', async () => {
    propagation.disable();
    const { initObservabilityNode } = await loadFresh();
    expect(initObservabilityNode(CONFIG)).toBe(true);
    // No propagator, no field it reads or writes.
    expect(propagation.fields()).toEqual([]);
  });
});

describe('initObservabilityNode — the sampler', () => {
  const VARIABLES = ['OTEL_TRACES_SAMPLER', 'OTEL_TRACES_SAMPLER_ARG'] as const;
  let saved: Partial<Record<(typeof VARIABLES)[number], string>>;

  beforeEach(() => {
    saved = {};
    for (const name of VARIABLES) {
      const value = process.env[name];
      if (value !== undefined) saved[name] = value;
      delete process.env[name];
    }
  });

  afterEach(() => {
    for (const name of VARIABLES) {
      const value = saved[name];
      if (value === undefined) delete process.env[name];
      else process.env[name] = value;
    }
  });

  /** Whether a root span records, under the sampler the variables name. */
  async function recordsARoot(
    sampler: string,
    arg?: string,
  ): Promise<boolean> {
    process.env.OTEL_TRACES_SAMPLER = sampler;
    if (arg !== undefined) process.env.OTEL_TRACES_SAMPLER_ARG = arg;
    trace.disable();
    const mod = await loadFresh();
    expect(mod.initObservabilityNode(CONFIG)).toBe(true);
    // Left unended, so there is nothing for the shutdown to export.
    const recording = trace
      .getTracer('probe')
      .startSpan('probe')
      .isRecording();
    await mod.shutdownObservabilityNode();
    return recording;
  }

  it.each([
    ['always_on', undefined, true],
    ['always_off', undefined, false],
    ['traceidratio', undefined, true],
    ['traceidratio', '1', true],
    ['traceidratio', '0', false],
    ['parentbased_always_on', undefined, true],
    ['parentbased_always_off', undefined, false],
    ['parentbased_traceidratio', '0', false],
  ] as const)(
    'OTEL_TRACES_SAMPLER=%s, OTEL_TRACES_SAMPLER_ARG=%s: a root span records is %s',
    async (sampler, arg, records) => {
      expect(await recordsARoot(sampler, arg)).toBe(records);
    },
  );

  it.each([
    ['jaeger_remote', undefined, 'OTEL_TRACES_SAMPLER is "jaeger_remote"'],
    ['traceidratio', '1.5', 'OTEL_TRACES_SAMPLER_ARG is "1.5"'],
    ['parentbased_traceidratio', 'half', 'OTEL_TRACES_SAMPLER_ARG is "half"'],
  ] as const)(
    'refuses OTEL_TRACES_SAMPLER=%s, OTEL_TRACES_SAMPLER_ARG=%s',
    async (sampler, arg, refusal) => {
      process.env.OTEL_TRACES_SAMPLER = sampler;
      if (arg !== undefined) process.env.OTEL_TRACES_SAMPLER_ARG = arg;
      const { initObservabilityNode } = await loadFresh();
      expect(() => initObservabilityNode(CONFIG)).toThrow(refusal);
    },
  );
});

describe('shutdownObservabilityNode', () => {
  it('is safe to call without a prior init', async () => {
    const { shutdownObservabilityNode } = await loadFresh();
    await expect(shutdownObservabilityNode()).resolves.toBeUndefined();
  });

  it('resets internal state so a subsequent init succeeds again', async () => {
    const mod = await loadFresh();
    expect(mod.initObservabilityNode(CONFIG)).toBe(true);
    await mod.shutdownObservabilityNode();
    expect(mod.initObservabilityNode(CONFIG)).toBe(true);
  });
});

describe('initObservabilityNode — shutdown on signal', () => {
  it('the registered SIGTERM handler tears both providers down', async () => {
    const mod = await loadFresh();
    expect(mod.initObservabilityNode(CONFIG)).toBe(true);

    // Invoke the handler this init added rather than raising a real signal,
    // which would take the test runner down with it.
    const added = process.listeners('SIGTERM').slice(preExistingCounts.SIGTERM);
    expect(added).toHaveLength(1);
    (added[0] as NodeJS.SignalsListener)('SIGTERM');

    // The handler's shutdown is fire-and-forget. Once it has run, state is
    // cleared and a fresh init is accepted again: the observable consequence
    // of the teardown. Until then an init is refused, and changes nothing.
    await vi.waitFor(() =>
      expect(mod.initObservabilityNode(CONFIG)).toBe(true),
    );
  });
});
