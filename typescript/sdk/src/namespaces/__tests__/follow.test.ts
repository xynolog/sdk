/**
 * Following a job (protocol/contract/JOBS.md § Following a job), through the
 * methods that delegate one: `mark.delegate`, `yield.delegate` and
 * `yield.delegateAnchoredText`.
 *
 * Each runs over a real client and the transport double, whose `job:create` is
 * answered with `job-1`. Every wait is of the test's own clock.
 */

import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest';
import {
  BusRequestError,
  DEFAULT_CLIENT_TIMING,
  JobError,
  Refused,
  errorCodeOf,
  jobId,
  resourceId,
  userId,
  type ClientTiming,
  type EventMap,
  type Job,
  type MarkJobParams,
} from '@xynolog/core';
import type { DelegationObservable } from '../../awaitable';
import {
  createTestClient,
  refuseUnscriptedOperation,
  type FaultAction,
} from '../../testing';
import { resourceContextFor } from '../../__tests__/fixtures/gathered-context';
import { queuedJob } from '../../__tests__/fixtures/queued-job';
import { JobFailedError } from '../job-status';

const RES = resourceId('res-1');
const BOB = userId('did:web:kb.example.org:users:bob');
const job = queuedJob('job-1');
const another = queuedJob('job-2');

const pass = (ms: number): Promise<unknown> => vi.advanceTimersByTimeAsync(ms);
/** Let what is ready run: replies are delivered and frames are read. */
const turn = (): Promise<unknown> => pass(0);

/** What asking for the job's status comes to while the queue cannot be asked. */
const QUEUE_AWAY = new BusRequestError(
  'the queue is not connected yet',
  'bus.peer-unavailable',
);
/** What it comes to once the queue has let go of the job. */
const NO_SUCH_JOB = new BusRequestError(
  'no such job: its record was deleted',
  'bus.not-found',
);

const opened: { dispose(): void }[] = [];

/**
 * A client, and what stands on the other side of it: the queue, which answers
 * each ask for the job's status with the next of `statuses`, and the wire,
 * which applies the next of `schedule` to each request.
 */
function world(
  statuses: readonly (Job | Error)[] = [],
  {
    schedule = [],
    timing = {},
  }: { schedule?: FaultAction[]; timing?: Partial<ClientTiming> } = {},
) {
  const answers = [...statuses];
  const { client, transport } = createTestClient({
    timing: { ...DEFAULT_CLIENT_TIMING, ...timing },
    transport: {
      schedule,
      makeResponse: (operation) => {
        switch (operation) {
          case 'job:create':
            return job.pending(1);
          case 'job:status-requested': {
            const answer = answers.shift();
            if (answer instanceof Error) throw answer;
            if (answer === undefined)
              throw new Error('its status was asked for once too often');
            return answer;
          }
          default:
            return refuseUnscriptedOperation(operation);
        }
      },
    },
  });
  opened.push(client);
  const sent = (channel: string) =>
    transport.requestLog
      .filter((request) => request.channel === channel)
      .map((request) => request.payload);
  return {
    client,
    transport,
    sent,
    /** How often the job's status was asked for. */
    asked: () => sent('job:status-requested').length,
    /** The queue announces `copy`, as it has the job. */
    announce: (copy: Job) =>
      transport.emit('job:announce', { jobId: copy.metadata.id, job: copy }),
    /** The queue lets go of the job `id`. */
    letGo: (id: string) => transport.emit('job:announce', { jobId: jobId(id) }),
    /** An announcement arrives that lacks its job's id. */
    refuseAnnouncement: () =>
      client.bus.emit(
        'job:announce',
        new Refused({
          channel: 'job:announce',
          member: 'payload.jobId',
          reason: 'lacks',
          payload: { job: job.complete(9) },
        }),
      ),
    /** A drop of the stream that is over at once. */
    reopen: () => {
      transport.state$.next('reconnecting');
      transport.state$.next('open');
    },
    highlighting: () =>
      client.mark.delegate(RES, { motivation: 'highlighting' }),
  };
}

/** Read `delegation`: each copy given, as its state and its revision, and how the reading ended. */
function reading(delegation: DelegationObservable) {
  const said: string[] = [];
  const given: Job[] = [];
  const failures: unknown[] = [];
  const subscription = delegation.subscribe({
    next: (copy) => {
      given.push(copy);
      said.push(`${copy.status} ${copy.metadata.revision}`);
    },
    error: (failure: unknown) => {
      failures.push(failure);
      said.push(errorCodeOf(failure) ?? 'no code');
    },
    complete: () => said.push('ended'),
  });
  return { said, given, failures, subscription };
}

beforeEach(() => {
  vi.useFakeTimers();
});

afterEach(() => {
  for (const client of opened.splice(0)) client.dispose();
  vi.useRealTimers();
});

describe('a follower', () => {
  it('gives the job at each change, as the queue announced it, and ends with it', async () => {
    const { highlighting, announce } = world();
    const { said, given } = reading(highlighting());
    await turn();
    const held = job.running(3, { progress: { percentage: 40 } });
    const done = job.complete(4, {
      made: { annotations: 2 },
      result: { found: 3 },
    });

    await announce(job.running(2));
    await announce(held);
    await announce(done);
    // Once it has ended, nothing more is given.
    await announce(job.running(5));

    expect(said).toEqual([
      'pending 1',
      'running 2',
      'running 3',
      'complete 4',
      'ended',
    ]);
    expect(given.slice(2)).toEqual([held, done]);
  });

  it('awaited, gives the job once it is complete', async () => {
    const { highlighting, announce, sent } = world();
    const done = Promise.resolve(highlighting());
    await turn();
    const complete = job.complete(3, { result: { found: 3 } });
    await announce(job.running(2));
    await announce(complete);

    await expect(done).resolves.toEqual(complete);
    expect(sent('job:create'), 'one job was asked for').toHaveLength(1);
  });

  it('each delegation asks for a job of its own, and of whom it is told', async () => {
    const { client, sent } = world();
    const linking: MarkJobParams = {
      motivation: 'linking',
      entityTypes: ['Person'],
      includeDescriptiveReferences: true,
    };
    const reads = {
      yields: 'anchored-text',
      mediaType: 'application/pdf',
    } as const;
    const generation = {
      yields: 'resource',
      title: 'A summary',
      storageUri: 'file://a-summary.md',
      context: resourceContextFor('res-1'),
    } as const;

    for (const delegation of [
      client.mark.delegate(RES, linking),
      client.mark.delegate(RES, linking),
      client.mark.delegate(RES, linking, BOB),
      client.yield.delegateAnchoredText(resourceId('res-2'), reads, BOB),
      client.yield.delegate(generation),
      client.yield.delegate(generation, BOB),
    ])
      reading(delegation);
    await turn();

    const created = sent('job:create');
    const keys = created.map(({ key }) => key);
    expect(new Set(keys).size, 'a key each').toBe(created.length);
    const marking = {
      jobType: 'mark',
      resourceId: 'res-1',
      params: linking,
    };
    const writing = { jobType: 'yield', params: generation };
    expect(created.map(({ key: _key, ...asked }) => asked)).toEqual([
      { job: marking },
      { job: marking },
      { job: marking, askedOf: BOB },
      {
        job: { jobType: 'yield', resourceId: 'res-2', params: reads },
        askedOf: BOB,
      },
      { job: writing },
      { job: writing, askedOf: BOB },
    ]);
  });

  it('gives what was announced before the reply that names the job after that reply, in order', async () => {
    // The reply that names the job is a second behind what is said of it.
    const { highlighting, announce } = world([], {
      schedule: [{ kind: 'delay', ms: 1_000 }],
    });
    const { said } = reading(highlighting());
    await turn();
    await announce(another.complete(9));
    await announce(job.running(2));
    await announce(job.complete(3));
    expect(said).toEqual([]);

    await pass(1_000);
    expect(said).toEqual(['pending 1', 'running 2', 'complete 3', 'ended']);
  });

  it('gives no copy that is no later than the last it gave, and none of another job', async () => {
    const { highlighting, announce } = world();
    const { said } = reading(highlighting());
    await turn();
    await announce(job.running(3));
    await announce(job.running(3));
    await announce(job.running(2));
    await announce(job.cancelled(3));
    await announce(another.failed(9));
    await announce(job.complete(4));

    expect(said).toEqual(['pending 1', 'running 3', 'complete 4', 'ended']);
  });

  it("gives a job that failed, and then fails with the job's error", async () => {
    const { highlighting, announce } = world();
    const { said, failures } = reading(highlighting());
    await turn();
    await announce(
      job.failed(3, {
        error: JobError('the worker gave up'),
        failureClass: 'transient',
      }),
    );

    expect(said).toEqual(['pending 1', 'failed 3', 'job.failed']);
    const [failure] = failures;
    expect(failure).toBeInstanceOf(JobFailedError);
    expect(failure).toMatchObject({
      message: 'the worker gave up',
      jobId: 'job-1',
      failureClass: 'transient',
    });
  });

  it('gives a job that was cancelled, and then fails', async () => {
    const { highlighting, announce } = world();
    const { said } = reading(highlighting());
    await turn();
    await announce(job.cancelled(2));

    expect(said).toEqual(['pending 1', 'cancelled 2', 'job.cancelled']);
  });

  it('follows past an attempt that failed and is tried again: the job waits again', async () => {
    const { highlighting, announce } = world();
    const { said, given } = reading(highlighting());
    await turn();
    const lastAttempt = {
      attempt: job.running(2).attempt,
      holder: BOB,
      endedAt: '2026-10-01T00:00:20.000Z',
      error: JobError('busy'),
      failureClass: 'transient',
    } as const;
    await announce(job.running(2));
    await announce(job.pending(3, { lastAttempt }));
    await announce(job.running(4));
    await announce(job.complete(5));

    expect(said).toEqual([
      'pending 1',
      'running 2',
      'pending 3',
      'running 4',
      'complete 5',
      'ended',
    ]);
    expect(given[2], 'what became of the attempt is in the job').toMatchObject({
      lastAttempt: { error: 'busy' },
    });
  });

  it('asks for the status once the job is named, when an announcement was refused before', async () => {
    // Each reply takes a second.
    const { highlighting, refuseAnnouncement, asked } = world(
      [job.running(2), job.complete(3)],
      { schedule: [{ kind: 'delay', ms: 1_000 }] },
    );
    const { said } = reading(highlighting());
    await turn();
    refuseAnnouncement();
    refuseAnnouncement();
    await turn();
    expect(asked()).toBe(0);
    await pass(5_000);
    expect(asked(), 'one ask for what may have been missed').toBe(1);

    refuseAnnouncement();
    await pass(1_000);
    expect(said).toEqual(['pending 1', 'running 2', 'complete 3', 'ended']);
    expect(asked()).toBe(2);
  });

  it('asks once more for what it may have missed while an ask was unanswered', async () => {
    const { highlighting, refuseAnnouncement, asked } = world(
      [job.running(2), job.running(2)],
      { schedule: [{ kind: 'delay', ms: 1_000 }] },
    );
    reading(highlighting());
    await pass(1_000);

    refuseAnnouncement();
    refuseAnnouncement();
    refuseAnnouncement();
    await turn();
    expect(asked()).toBe(1);
    await pass(10_000);
    expect(asked()).toBe(2);
  });

  it("asks again after the client's own wait, when an ask fails with a code the follow rule names", async () => {
    const wait = 17_000;
    const { highlighting, reopen, asked } = world(
      [QUEUE_AWAY, job.complete(3)],
      { timing: { jobAskAgainMs: wait } },
    );
    const { said } = reading(highlighting());
    await turn();
    reopen();
    await pass(wait - 1);
    expect(asked()).toBe(1);
    await pass(1);

    expect(asked()).toBe(2);
    expect(said).toEqual(['pending 1', 'complete 3', 'ended']);
  });

  it('ends with what an ask failed with, when the follow rule does not name its code, and asks for no stop', async () => {
    const { highlighting, reopen, sent } = world([NO_SUCH_JOB]);
    const { said, failures } = reading(highlighting());
    await turn();
    reopen();
    await pass(60_000);

    expect(said).toEqual(['pending 1', 'bus.not-found']);
    expect(failures).toEqual([NO_SUCH_JOB]);
    expect(sent('job:status-requested')).toHaveLength(1);
    expect(sent('job:cancel-requested')).toEqual([]);
  });

  it('asks for the status when the queue lets go of the job, which ends it, and not when it lets go of another', async () => {
    const { highlighting, letGo, asked } = world([NO_SUCH_JOB]);
    const { said } = reading(highlighting());
    await turn();
    await letGo('job-2');
    await turn();
    expect(asked()).toBe(0);
    await letGo('job-1');
    await turn();

    expect(said).toEqual(['pending 1', 'bus.not-found']);
  });

  // A stream that was not open as the delegation began waits to ask for the
  // job, so nothing can have been said of it before the first opening.
  it.each(['open', 'connecting'] as const)(
    'that began with its stream %s asks for the status after a drop, over at once though it was, and not at the first opening',
    async (began) => {
      const { transport, highlighting, reopen, sent, asked } = world([
        job.running(2),
        job.complete(3),
      ]);
      transport.state$.next(began);
      const { said } = reading(highlighting());
      await turn();
      if (began !== 'open') {
        expect(sent('job:create')).toEqual([]);
        transport.state$.next('open');
        await turn();
      }
      expect(sent('job:create')).toHaveLength(1);
      expect(asked()).toBe(0);

      reopen();
      await turn();
      expect(sent('job:status-requested')).toEqual([{ jobId: 'job-1' }]);
      reopen();
      await turn();
      expect(said).toEqual(['pending 1', 'running 2', 'complete 3', 'ended']);
    },
  );

  // The answer to the ask is lost; or it arrives, a refusal, and the follower
  // waits to ask again.
  it.each<{ ask: string; wire: FaultAction; awaited: number }>([
    { ask: 'is unanswered', wire: { kind: 'drop-reply' }, awaited: 1 },
    {
      ask: 'is to be made again',
      wire: { kind: 'deliver' },
      awaited: 0,
    },
  ])(
    'that is unsubscribed while an ask $ask asks nothing more, whatever comes, and awaits no reply',
    async ({ wire, awaited }) => {
      const { highlighting, reopen, transport, sent } = world(
        [awaited === 1 ? job.running(2) : QUEUE_AWAY],
        { schedule: [{ kind: 'deliver' }, wire] },
      );
      const { said, subscription } = reading(highlighting());
      await turn();
      reopen();
      await turn();
      expect(sent('job:status-requested')).toHaveLength(1);
      expect(transport.pendingReplies.size).toBe(awaited);

      subscription.unsubscribe();
      await turn();
      expect(transport.pendingReplies.size).toBe(0);
      reopen();
      await pass(3_600_000);
      expect(sent('job:status-requested')).toHaveLength(1);
      expect(sent('job:cancel-requested')).toEqual([]);
      expect(said).toEqual(['pending 1']);
    },
  );

  it('ends as `bus.closed` when its client closes', async () => {
    const { client, highlighting } = world();
    const { said } = reading(highlighting());
    await turn();
    client.dispose();

    expect(said).toEqual(['pending 1', 'bus.closed']);
  });

  it('fails with what `job:create` failed with', async () => {
    const { client, transport } = world([], {
      schedule: [{ kind: 'drop-reply' }],
    });
    const { said } = reading(
      client.mark.delegate(RES, { motivation: 'highlighting' }),
    );
    await turn();
    const [asked] = transport.requestLog;
    const refusal: EventMap['job:create-failed'] = {
      message: 'nobody by that name takes jobs',
    };
    await transport.emit('job:create-failed', refusal, {
      correlationId: asked?.correlationId,
    });
    await turn();

    expect(said).toEqual(['bus.rejected']);
  });
});
