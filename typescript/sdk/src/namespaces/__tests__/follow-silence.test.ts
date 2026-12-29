/**
 * A generation that says nothing is followed for as long as it takes: whoever
 * holds the job may be a person, who may need days for it, and a job may wait
 * as long for somebody to take it. No silence ends a follower, or has the job
 * stopped (protocol/contract/JOBS.md § Following a job).
 */

import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest';
import {
  DEFAULT_CLIENT_TIMING,
  resourceId,
  type GenerationJobParams,
  type Job,
} from '@xynolog/core';
import { createYieldStateUnit } from '../../state/flows/yield-state-unit';
import { createTestClient } from '../../testing';
import { resourceContextFor } from '../../__tests__/fixtures/gathered-context';
import { queuedJob } from '../../__tests__/fixtures/queued-job';

const A_MONTH = 30 * 24 * 3_600_000;
const job = queuedJob('job-1');
const GENERATION: GenerationJobParams = {
  yields: 'resource',
  title: 'T',
  storageUri: 'file://t.md',
  maxTokens: 100,
  context: resourceContextFor('res-1'),
};

function world() {
  const { client, transport } = createTestClient({
    timing: DEFAULT_CLIENT_TIMING,
    transport: { makeResponse: () => job.pending(1) },
  });
  return {
    client,
    announce: (copy: Job) =>
      transport.emit('job:announce', { jobId: copy.metadata.id, job: copy }),
    sent: () => transport.requestLog.map(({ channel }) => channel),
  };
}

let w: ReturnType<typeof world>;

beforeEach(() => {
  vi.useFakeTimers();
  w = world();
});

afterEach(() => {
  w.client.dispose();
  vi.useRealTimers();
});

describe('a job of which nothing is said', () => {
  it.each([
    {
      what: 'a generation',
      delegate: () => w.client.yield.delegate(GENERATION),
    },
    {
      what: "the reading of a resource's text",
      delegate: () =>
        w.client.yield.delegateAnchoredText(resourceId('res-1'), {
          yields: 'anchored-text',
          mediaType: 'application/pdf',
        }),
    },
    {
      what: 'an annotating',
      delegate: () =>
        w.client.mark.delegate(resourceId('res-1'), {
          motivation: 'highlighting',
        }),
    },
  ])(
    'is waited for while it waits and while it runs, and nothing is asked: $what',
    async ({ delegate }) => {
      const seen: string[] = [];
      const done = delegate().run(({ status }) => seen.push(status));

      await vi.advanceTimersByTimeAsync(A_MONTH);
      await w.announce(job.running(2));
      await vi.advanceTimersByTimeAsync(A_MONTH);
      expect(seen).toEqual(['pending', 'running']);
      expect(w.sent()).toEqual(['job:create']);

      const complete = job.complete(3);
      await w.announce(complete);
      await expect(done).resolves.toEqual(complete);
    },
  );

  it('is still shown as under way by the unit that asked for it', async () => {
    const unit = createYieldStateUnit(w.client, 'en');
    unit.generate(GENERATION);
    await vi.advanceTimersByTimeAsync(0);
    await w.announce(job.running(2));
    await vi.advanceTimersByTimeAsync(A_MONTH);

    expect(unit.isGenerating$.getValue()).toBe(true);
    expect(unit.job$.getValue()).toEqual(job.running(2));
    expect(unit.failure$.getValue()).toBeNull();
    expect(w.sent()).toEqual(['job:create']);
    unit.dispose();
  });
});
