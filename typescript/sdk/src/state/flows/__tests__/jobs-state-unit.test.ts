import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest';
import {
  DEFAULT_CLIENT_TIMING,
  TransportError,
  type ClientTiming,
} from '@xynolog/core';
import { assertStateUnitAxioms } from '@xynolog/core/testing/axioms';
import { createTestClient } from '../../../testing';
import { createJobsStateUnit, type JobsStateUnit } from '../jobs-state-unit';

describe('JobsStateUnit — StateUnit axioms', () => {
  it('satisfies the StateUnit axioms', async () => {
    await assertStateUnitAxioms<JobsStateUnit>({
      setup: () => {
        const { client } = createTestClient({ timing: DEFAULT_CLIENT_TIMING });
        return {
          unit: createJobsStateUnit(client),
          teardown: () => client.dispose(),
        };
      },
      surfaces: (u) => [u.state$],
      invocations: () => [],
    });
  });
});

/** A unit of every job, over a gateway whose listings `answer` answers, and how many it was asked for. */
function everyJob(answer: () => unknown, timing: Partial<ClientTiming> = {}) {
  const { client, transport } = createTestClient({
    timing: { ...DEFAULT_CLIENT_TIMING, ...timing },
    transport: { makeResponse: answer },
  });
  return {
    client,
    transport,
    listings: () =>
      transport.requestLog.filter(
        ({ channel }) => channel === 'job:list-requested',
      ).length,
  };
}

const NO_JOBS = { jobs: [], limit: 200, total: 0 };

const unavailable = () => {
  throw new TransportError('not now', 'unavailable');
};

describe('JobsStateUnit — what a case cannot state', () => {
  beforeEach(() => vi.useFakeTimers());
  afterEach(() => vi.useRealTimers());

  it('lists the jobs once the stream opens, when it was made while the stream was down', async () => {
    const { client, transport, listings } = everyJob(() => NO_JOBS);
    transport.state$.next('reconnecting');
    const unit = createJobsStateUnit(client);
    await vi.advanceTimersByTimeAsync(0);
    expect(listings()).toBe(0);

    transport.state$.next('open');
    await vi.advanceTimersByTimeAsync(0);
    expect(listings()).toBe(1);
    expect(unit.state$.getValue()).toEqual({ jobs: [], isListed: true });
    unit.dispose();
    client.dispose();
  });

  it("waits the client's own jobAskAgainMs to list again", async () => {
    const { client, listings } = everyJob(unavailable, {
      jobAskAgainMs: 17_000,
    });
    const unit = createJobsStateUnit(client);
    await vi.advanceTimersByTimeAsync(0);
    expect(listings()).toBe(1);

    await vi.advanceTimersByTimeAsync(16_999);
    expect(listings()).toBe(1);
    await vi.advanceTimersByTimeAsync(1);
    expect(listings()).toBe(2);
    unit.dispose();
    client.dispose();
  });

  it('ends the wait to list again when the stream opens again', async () => {
    let answer: () => unknown = unavailable;
    const { client, transport, listings } = everyJob(() => answer());
    const unit = createJobsStateUnit(client);
    await vi.advanceTimersByTimeAsync(1000);
    expect(listings()).toBe(1);
    expect(unit.state$.getValue().failure).toBeInstanceOf(TransportError);

    answer = () => NO_JOBS;
    transport.state$.next('reconnecting');
    transport.state$.next('open');
    await vi.advanceTimersByTimeAsync(0);
    expect(listings()).toBe(2);
    expect(unit.state$.getValue()).toEqual({ jobs: [], isListed: true });

    await vi.advanceTimersByTimeAsync(60_000);
    expect(listings()).toBe(2);
    unit.dispose();
    client.dispose();
  });
});
