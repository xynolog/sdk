/**
 * `job.claim` — a program's workers, their claims, and the jobs they come to
 * hold.
 *
 * The rules are protocol/contract/WORKER-CONTRACT.md's, and the worker
 * conformance suite (protocol/conformance/worker) holds them on the wire.
 * These are the same rules against a dispatcher and a record the test stands
 * in for (`World`), where a moment between two frames can be chosen and a
 * transport can be made to fail.
 *
 * Every wait here is of the test's own clock.
 */

import {
  afterAll,
  afterEach,
  beforeAll,
  beforeEach,
  describe,
  expect,
  expectTypeOf,
  inject,
  it,
  vi,
} from 'vitest';
import {
  ROOT_CONTEXT,
  context,
  propagation,
  trace as otelTrace,
} from '@opentelemetry/api';
import { AsyncLocalStorageContextManager } from '@opentelemetry/context-async-hooks';
import { W3CTraceContextPropagator } from '@opentelemetry/core';
import type { Observable } from 'rxjs';
import {
  BusRequestError,
  DEFAULT_CLIENT_TIMING,
  ERRORS_KEPT_FOR_FIRST_READER_COUNT,
  JOB_CLAIM_TIMEOUT_MS,
  JobAttempt,
  JobWorkerId,
  MARK_COMMIT_AGAIN_MS,
  RETRY_RULES,
  TransportError,
  faultOf,
  isObject,
  jobId as makeJobId,
  longestOf,
  membersOf,
  replyChannelsFor,
  resourceId,
  said,
} from '@xynolog/core';
import type {
  BusRequestErrorCode,
  ClaimOptions,
  ClaimRefusal,
  Engine,
  EventMap,
  GatheredContext,
  HeldJobRecord,
  HeldJobStall,
  InferenceLimits,
  Instrument,
  JobClaimReply,
  JobReply,
  JobRunning,
  TransportErrorCode,
  components,
} from '@xynolog/core';
import { getActiveTraceparent, withTraceparent } from '@xynolog/observability';
import * as protocolData from '@xynolog/protocol-data';
import {
  ClaimsObservable,
  Worker,
  type HeldJob,
  type HeldMarkJob,
  type HeldYieldJob,
} from '../claims';
import { JOB_PARAMS_SCHEMAS } from '../job-params';
import { JOB_CLAIM_CHANNELS, JOB_COMMIT_CHANNELS } from '../worker-channels';
import {
  annotationContextFor,
  resourceContextFor,
} from './fixtures/gathered-context';
import { doneInCase, heldInCases } from './fixtures/worker-cases';
import { asSchema } from './helpers/as-schema';
import {
  EVERYTHING,
  GENERATION,
  HIGHLIGHTING,
  MANY_DENSE,
  NOBODY_CONNECTED,
  STOP_ASKED,
  TAGGING,
  World,
  annotation,
  ended,
  finish,
  holding,
  mark,
  nth,
  reading,
  running,
  traceIdOf,
  turn,
  used,
  waiting,
  type Fate,
  type Told,
} from './helpers/claims-world';

const surface = protocolData.clientSurface(inject('protocol'));
const errorCodes = protocolData.errorsCodes(inject('protocol'));

type Schemas = components['schemas'];

/** How long after a request that failed it is made again. */
const AGAIN = DEFAULT_CLIENT_TIMING.jobAskAgainMs;

const pass = (ms: number): Promise<unknown> => vi.advanceTimersByTimeAsync(ms);

/** What `work` comes to: nothing where it resolves, and what it rejects with where it does not. */
const outcomeOf = (work: Promise<unknown>): Promise<unknown> =>
  work.then(
    () => undefined,
    (error: unknown) => error,
  );

/** Commit one annotation for `job`, and say what that comes to. */
const committing = (job: HeldJob, signal?: AbortSignal): Promise<unknown> =>
  outcomeOf(
    job.commit(resourceId('res-1'), [annotation('ann-1')], undefined, signal),
  );

/** The code each of `refusals` states. */
const codes = (refusals: readonly ClaimRefusal[]) =>
  refusals.map(({ code }) => code);

/** The end of a job that was given back. */
const givenBack = (jobId: string) => ({
  jobId,
  attempt: 1,
  outcome: 'released',
});

let w: World;

beforeEach(() => {
  vi.useFakeTimers();
  w = new World();
});
afterEach(() => {
  vi.restoreAllMocks();
  vi.useRealTimers();
});

describe('job.claim — a client says which workers it runs, and each claims when it is idle', () => {
  it('says nothing until its claims are read', async () => {
    new ClaimsObservable(w.roster, new Worker(EVERYTHING), {});
    await turn();

    expect(w.channels()).toEqual([]);
  });

  it('lists the worker as it is, and the worker claims by its id', async () => {
    const engine: Engine = { provider: 'anthropic', model: 'a-model' };
    const limits: InferenceLimits = {
      contextTokens: 200_000,
      maxOutputTokens: 8_000,
    };
    const worker = new Worker([mark('highlighting')], engine, limits);
    w.offer(running('job-1'));

    const { latest } = reading(w, worker);
    await turn();

    expect(w.sent('job:register-workers')).toEqual([
      {
        client: expect.stringMatching(/./),
        number: 1,
        workers: [
          { id: worker.id, accepts: [mark('highlighting')], engine, limits },
        ],
      },
    ]);
    expect(w.sent('job:claim')).toEqual([{ worker: worker.id }]);
    expect(latest().jobId).toBe('job-1');
  });

  // WORKER-CONTRACT G1, G2.
  it('says one list of every worker it was given, one at a time, and none claims before it is answered', async () => {
    w.meet('job:register-workers', 'unanswered', 'unanswered');
    const first = reading(w);
    const second = reading(w, new Worker([mark('tagging')]));
    await turn();
    expect(
      w.sent('job:register-workers'),
      'the first is unanswered, and the second worker is on the one after it',
    ).toHaveLength(1);

    await pass(2 * JOB_CLAIM_TIMEOUT_MS);
    expect(w.sent('job:claim'), 'neither claims').toEqual([]);
    const listed = w.sent('job:register-workers');
    expect(listed.map(({ number }) => number)).toEqual([1, 2]);
    expect(nth(listed, 1).client).toBe(nth(listed, 0).client);
    const both = [first.worker.id, second.worker.id];
    expect(
      nth(listed, 1).workers.map(({ id }) => id),
      'the last list is the whole of them',
    ).toEqual(both);

    // The third is answered, and each claims for itself.
    await pass(AGAIN);
    expect(w.sent('job:claim').map(({ worker }) => worker)).toEqual(both);
    for (const { refusals } of [first, second])
      expect(codes(refusals)).toEqual(['bus.timeout', 'bus.timeout']);
  });

  it("says its engine's limits in a list when they become known, and when they change", async () => {
    const { worker } = reading(w);
    await turn();

    for (const contextTokens of [200_000, 200_000, 100_000]) {
      worker.setLimits({ contextTokens, maxOutputTokens: 8_000 });
      await turn();
    }

    expect(
      w
        .sent('job:register-workers')
        .map(({ workers }) => nth(workers, 0).limits?.contextTokens),
    ).toEqual([undefined, 200_000, 100_000]);
    expect(worker.limits).toEqual({
      contextTokens: 100_000,
      maxOutputTokens: 8_000,
    });
  });

  // WORKER-CONTRACT G3. One nobody answered is said again (above); one refused
  // under a code the `follow` rule does not name waits for something to ask.
  it('a list that is refused is reported with its code, and is said again when something asks for one', async () => {
    w.meet('job:register-workers', {
      message: 'the caller may not take jobs',
    });
    const { worker, refusals } = reading(w);
    await pass(2 * AGAIN);
    expect(refusals).toEqual([
      { code: 'bus.rejected', message: 'the caller may not take jobs' },
    ]);
    expect(w.channels()).toEqual(['job:register-workers']);

    worker.setLimits({ contextTokens: 200_000, maxOutputTokens: 8_000 });
    await turn();
    expect(w.sent('job:register-workers')).toHaveLength(2);
    expect(w.sent('job:claim')).toHaveLength(1);
  });

  // WORKER-CONTRACT G4.
  it('ends what an earlier run of the program left, before anybody claims', async () => {
    w.hold(
      running('job-0', HIGHLIGHTING, {
        worker: JobWorkerId('6f1c1a52-6a2f-4a7e-9d1c-0d6c1f7c2b11'),
      }),
    );
    w.offer(running('job-1'));

    const { latest } = reading(w);
    await turn();

    expect(w.channels()).toEqual([
      'job:register-workers',
      'job:settle',
      'job:claim',
    ]);
    expect(w.sent('job:settle')).toEqual([
      {
        jobId: 'job-0',
        attempt: 1,
        outcome: 'failed',
        error:
          'The program that was doing this job ended without saying how it went.',
        failureClass: 'transient',
      },
    ]);
    expect(latest().jobId).toBe('job-1');
  });

  it('waits for the stream to open before it says anything', async () => {
    w = new World('connecting');
    w.offer(running('job-1'));
    const { held } = reading(w);
    await turn();
    expect(w.channels()).toEqual([]);

    w.state$.next('open');
    await turn();
    expect(w.channels()).toEqual(['job:register-workers', 'job:claim']);
    expect(held).toHaveLength(1);
  });

  it('claims again as soon as an end is answered, however it ended', async () => {
    w.offer(running('job-1'), running('job-2'), running('job-3'));
    const { latest } = reading(w);
    await turn();

    const completed = await finish(latest());
    expect(completed.accepted).toBe(true);
    expect(completed.job.status).toBe('complete');
    await turn();
    expect(w.sent('job:claim')).toHaveLength(2);
    expect(latest().jobId).toBe('job-2');

    const failed = await latest().fail('kaboom');
    expect(failed.job).toMatchObject({ status: 'failed', error: 'kaboom' });
    await turn();
    expect(w.sent('job:claim')).toHaveLength(3);
    expect(latest().jobId).toBe('job-3');

    const released = await latest().release();
    expect(released.job, 'it waits for somebody again').toMatchObject({
      status: 'pending',
      lastAttempt: { attempt: 1 },
    });
    await turn();
    expect(
      w.sent('job:claim'),
      'the end asks, and is told nothing is pending',
    ).toHaveLength(4);
  });

  // An end that comes too late is answered all the same, and the worker goes
  // on: it is no failure.
  it('an end the queue did not take is an answer, and counts as no completion', async () => {
    const { job, claims } = await holding(w);
    w.answerEnd({
      accepted: false,
      job: running('job-1', HIGHLIGHTING, {
        attempt: JobAttempt(2),
        revision: 5,
      }),
    });

    const reply = await finish(job);

    expect(reply).toMatchObject({ accepted: false, job: { attempt: 2 } });
    await turn();
    expect(claims.vitals().jobsCompleted).toBe(0);
    expect(w.sent('job:claim')).toHaveLength(2);
  });

  it('an announcement of a job that waits and that it takes makes an idle worker claim, and one of a job it is said to hold', async () => {
    const { worker, latest } = reading(w, new Worker([mark('tagging')]));
    await turn();
    expect(w.sent('job:claim'), 'answered: nothing pending').toHaveLength(1);

    w.announce(waiting('highlighting'));
    w.announce(running('job-5', TAGGING));
    w.announce(
      running('job-5', TAGGING, { worker: JobWorkerId('somebody-elses') }),
    );
    w.relay({ jobId: makeJobId('job-5') });
    await turn();
    expect(
      w.sent('job:claim'),
      "no round trip for a job this worker does not take, or that is somebody's",
    ).toHaveLength(1);

    w.announce(waiting('tagging'));
    await turn();
    expect(w.sent('job:claim')).toHaveLength(2);

    // It is said to hold a job it never heard of: the claim's answer was lost.
    w.offer(running('job-1', TAGGING));
    w.announce(running('job-1', TAGGING, { worker: worker.id }));
    await turn();
    expect(w.sent('job:claim')).toHaveLength(3);
    expect(latest().jobId).toBe('job-1');
  });

  it('an announcement while a job is held causes no claim, and the end does', async () => {
    const { job } = await holding(w);

    w.announce(waiting('highlighting'));
    await turn();
    expect(w.sent('job:claim')).toHaveLength(1);

    await finish(job);
    await turn();
    expect(w.sent('job:claim')).toHaveLength(2);
  });

  // No filter can be compared with one that was refused.
  it.each([
    {
      announcements: 'announcements',
      announce: () => w.announce(waiting('highlighting')),
    },
    { announcements: 'refused announcements', announce: () => w.relayUnread() },
  ])(
    'two $announcements during a claim in flight earn exactly one more',
    async ({ announce }) => {
      w.meet('job:claim', { after: 50 });
      reading(w);
      await turn();

      announce();
      announce();
      await turn();
      expect(w.sent('job:claim'), 'one claim is in flight').toHaveLength(1);

      await pass(50);
      expect(w.sent('job:claim'), 'exactly one more').toHaveLength(2);
      await pass(200);
      expect(
        w.sent('job:claim'),
        'then nothing until the next idle moment',
      ).toHaveLength(2);
    },
  );

  it('a refused announcement is stamped as heard and wakes an idle worker, and one that holds a job asks how it stands', async () => {
    const { claims, latest } = reading(w, new Worker([mark('tagging')]));
    await turn();
    expect(claims.vitals().lastQueuedEventAt).toBeNull();

    w.offer(running('job-1', TAGGING));
    w.relayUnread();
    await turn();
    expect(w.sent('job:claim')).toHaveLength(2);
    expect(latest().jobId).toBe('job-1');
    expect(claims.vitals().lastQueuedEventAt).not.toBeNull();

    w.relayUnread();
    await turn();
    expect(w.sent('job:claim'), 'no claim while it holds a job').toHaveLength(
      2,
    );
    expect(w.sent('job:status-requested')).toEqual([{ jobId: 'job-1' }]);
  });

  // WORKER-CONTRACT G2.
  it('the list is said again when the stream opens again, and the worker claims once it is answered', async () => {
    reading(w);
    await turn();
    w.meet('job:register-workers', { after: 50 });

    w.state$.next('reconnecting');
    await turn();
    expect(w.channels()).toEqual(['job:register-workers', 'job:claim']);
    w.state$.next('open');
    await turn();
    expect(w.sent('job:register-workers')).toHaveLength(2);
    expect(w.sent('job:claim'), 'it waits for the answer').toHaveLength(1);

    await pass(50);
    expect(w.sent('job:claim')).toHaveLength(2);
  });

  it('a refusal is handed out with its code, and nothing pending is not one', async () => {
    w.meet('job:claim', { message: 'the queue could not be read' });
    const { refusals, held } = reading(w);
    await turn();

    expect(refusals, 'one that states no code is a rejection').toEqual([
      { code: 'bus.rejected', message: 'the queue could not be read' },
    ]);
    await pass(2 * AGAIN);
    expect(w.sent('job:claim'), 'it does not ask again by itself').toHaveLength(
      1,
    );

    // An empty queue is told to nobody.
    w.announce(waiting('highlighting'));
    await turn();
    expect(w.sent('job:claim')).toHaveLength(2);
    expect(refusals).toHaveLength(1);
    expect(held).toEqual([]);
  });

  // WORKER-CONTRACT C7.
  it('a queue that does not know the worker is told of it again, and one that does not know it straight after says why', async () => {
    const unknown = {
      message: 'no such worker',
      code: 'not-registered',
    } as const;
    w.meet('job:claim', unknown);
    w.offer(running('job-1'));
    const { refusals, latest } = reading(w);
    await turn();
    expect(w.channels()).toEqual([
      'job:register-workers',
      'job:claim',
      'job:register-workers',
      'job:claim',
    ]);
    expect(refusals).toEqual([]);

    w.meet('job:claim', unknown, unknown);
    await finish(latest());
    await turn();

    expect(codes(refusals)).toEqual(['bus.not-registered']);
    expect(w.sent('job:register-workers')).toHaveLength(3);
    expect(w.sent('job:claim')).toHaveLength(4);
  });

  // WORKER-CONTRACT C9. A worker must not run what it cannot read, and must
  // not stop claiming because of it. A reply with a fault as its schema's (a
  // member it lacks, or a job type no verb has) is refused by the request it
  // answers, naming the member.
  const whole = running('job-1');
  const lacks = (member: string) => said({ member, reason: 'lacks' });
  const malformed = (member: string) => said({ member, reason: 'malformed' });
  it.each([
    ['nothing', {}, lacks('response.job')],
    [
      'no metadata',
      { job: { ...whole, metadata: undefined } },
      lacks('response.job.metadata'),
    ],
    [
      'no job id',
      { job: { ...whole, metadata: { ...whole.metadata, id: undefined } } },
      lacks('response.job.metadata.id'),
    ],
    [
      'a job type that is no verb',
      { job: { ...whole, metadata: { ...whole.metadata, type: 'weave' } } },
      malformed('response.job.metadata.type'),
    ],
    [
      'no parameters',
      { job: { ...whole, params: undefined } },
      lacks('response.job.params'),
    ],
    [
      'no attempt',
      { job: { ...whole, attempt: undefined } },
      lacks('response.job.attempt'),
    ],
  ])(
    'a reply that names no job (%s) is refused here, never held, and the next announcement claims',
    async (_what, reply, fault) => {
      // Read from text, as a reply is off the wire.
      const read: JobClaimReply = JSON.parse(JSON.stringify(reply));
      w.offerReply(read);
      const { refusals, held } = reading(w);
      await turn();

      expect(
        refusals,
        "a failure of this worker's own, under no bus code",
      ).toEqual([
        {
          code: null,
          message: `a payload on job:claimed is not that channel's: ${fault}`,
        },
      ]);
      expect(held).toEqual([]);

      w.offer(whole);
      w.announce(waiting('highlighting'));
      await turn();
      expect(
        w.sent('job:claim'),
        'the worker is not left with a claim in flight',
      ).toHaveLength(2);
      expect(held).toHaveLength(1);
    },
  );

  // WORKER-CONTRACT C10. The table's wait is ten seconds; a caller that must
  // not wait it out states its own.
  it('a claim nobody answers is given up after jobClaimTimeoutMs, reported, and made again', async () => {
    w.meet('job:claim', 'unanswered');
    const { refusals, held } = reading(w, undefined, { jobClaimTimeoutMs: 20 });
    await pass(19);
    expect(refusals).toEqual([]);
    await pass(1);
    expect(codes(refusals)).toEqual(['bus.timeout']);

    w.offer(running('job-1'));
    await pass(AGAIN - 1);
    expect(held).toEqual([]);
    await pass(1);
    expect(held).toHaveLength(1);
    expect(w.sent('job:claim')).toHaveLength(2);
  });

  it("JOB_CLAIM_CHANNELS is what a worker's stream names for its claims: what each of their requests is answered on, and what wakes it", () => {
    expect([...JOB_CLAIM_CHANNELS].sort()).toEqual(
      [
        'job:announce',
        ...replyChannelsFor([
          'job:register-workers',
          'job:claim',
          'job:settle',
          'job:status-requested',
        ]),
      ].sort(),
    );
  });

  it.each(JOB_CLAIM_CHANNELS)(
    "a stream that does not name %s cannot carry a worker's claims, and reading them fails at once",
    async (channel) => {
      // A worker on such a stream would never be answered, woken or told of a
      // stop, with nothing to show for it.
      w.unnamed.add(channel);
      const { failure, ended: over } = reading(w);
      await turn();

      expect(failure()).toMatchObject({ code: 'bus.unsubscribed' });
      expect(String(failure())).toContain(channel);
      expect([over.refused, over.stalled]).toEqual([true, true]);
      expect(w.channels()).toEqual([]);
    },
  );

  it('its claims are read once: a second reader is refused, and the first is not disturbed', async () => {
    w.offer(running('job-1'));
    const { claims, held } = reading(w);
    let second: unknown;
    claims.subscribe({
      error: (error) => {
        second = error;
      },
    });
    await turn();

    expect(String(second)).toContain('read once');
    expect(w.sent('job:claim'), 'one worker, one claim').toHaveLength(1);
    expect(held).toHaveLength(1);
  });

  it('a worker given to another client is taken from the first, whose claims end', async () => {
    const first = reading(w);
    await turn();
    const other = new World();
    other.offer(running('job-1'));

    const second = reading(other, first.worker);
    await turn();

    expect(first.ended).toEqual({ claims: true, refused: true, stalled: true });
    expect(other.sent('job:claim')).toEqual([{ worker: first.worker.id }]);
    expect(second.held).toHaveLength(1);
    w.announce(waiting('highlighting'));
    await turn();
    expect(w.channels(), 'the first says nothing of it').toEqual([
      'job:register-workers',
      'job:claim',
    ]);
  });
});

describe('job.claim — the held job', () => {
  it('is the claimed job: its id, its type, its parameters whole, its attempt, its budget and its checkpoint', async () => {
    const unitCursors = {
      Place: { next: 1200, size: 800, found: 4, emitted: 3, errors: 0 },
    };
    const { job } = await holding(
      w,
      {},
      running(
        'job-1',
        { motivation: 'highlighting', density: 3 },
        {
          attempt: JobAttempt(4),
          retryCount: 1,
          maxRetries: 3,
          completedUnits: ['Person'],
          unitCursors,
        },
      ),
    );

    const record = {
      jobId: 'job-1',
      jobType: 'mark',
      resourceId: 'res-1',
      params: { resourceId: 'res-1', motivation: 'highlighting', density: 3 },
      attempt: 4,
      completedUnits: ['Person'],
      unitCursors,
      retryCount: 1,
      maxRetries: 3,
    };
    expect(job).toMatchObject({ ...record, settled: false });
    expect(job.record).toEqual(record);
    expect(job.cancelled.aborted).toBe(false);
  });

  it('has reached nothing where no attempt checkpointed', async () => {
    const { job } = await holding(w);

    expect([job.completedUnits, job.unitCursors]).toEqual([[], {}]);
  });

  // A held job holds its `HeldJobRecord`, read from what a `job:claimed` reply
  // carries (`JobRunning`), and each of the record's members is one of its
  // own. A member cannot be typed wider here than the spec types it there: a
  // job's type is a `JobType` and not text to be recognised again, and its
  // params are the claim's params.
  it('each field has the type of the field it is read from', () => {
    type Metadata = JobRunning['metadata'];
    expectTypeOf<HeldJob['record']>().toEqualTypeOf<HeldJobRecord>();
    expectTypeOf<HeldJob['jobId']>().toEqualTypeOf<Metadata['id']>();
    expectTypeOf<HeldJob['jobType']>().toEqualTypeOf<Metadata['type']>();
    expectTypeOf<HeldJob['resourceId']>().toEqualTypeOf<
      JobRunning['params']['resourceId']
    >();
    expectTypeOf<HeldJob['params']>().toEqualTypeOf<JobRunning['params']>();
    expectTypeOf<HeldJob['attempt']>().toEqualTypeOf<JobRunning['attempt']>();
    expectTypeOf<HeldJob['retryCount']>().toEqualTypeOf<
      Metadata['retryCount']
    >();
    expectTypeOf<HeldJob['maxRetries']>().toEqualTypeOf<
      Metadata['maxRetries']
    >();
    expectTypeOf<HeldJob['completedUnits']>().toEqualTypeOf<
      NonNullable<Metadata['completedUnits']>
    >();
    expectTypeOf<HeldJob['unitCursors']>().toEqualTypeOf<
      NonNullable<Metadata['unitCursors']>
    >();
  });

  it('describes its job with the params schema of its verb', () => {
    expectTypeOf<HeldMarkJob['description']>().toEqualTypeOf<
      Schemas['MarkJobParams']
    >();
    expectTypeOf<HeldYieldJob['description']>().toEqualTypeOf<
      Schemas['YieldJobParams']
    >();
  });

  // The surface names the schema a held job's description is, by its verb,
  // and JOB_PARAMS_SCHEMAS is generated from what a job is asked for with: the
  // two say one thing.
  it("describes its job with the schema the surface names for its verb's", () => {
    const heldJob = surface.worker.find(({ handed }) => handed === 'heldJob');
    const description = heldJob?.members.find(
      ({ member }) => member === 'description',
    );

    expect(description?.takes).toEqual(JOB_PARAMS_SCHEMAS);
  });

  it.each(heldInCases)(
    '$name: $jobId is described by the params its reply carries, and what stands beside the job, without what the dispatcher adds (R1, R3)',
    async ({ jobId, reply }) => {
      const { response } = asSchema('JobClaimedResult', reply);
      w.offerReply(response);
      const { latest } = reading(w);
      await turn();
      const job = latest();

      expect(job.jobId).toBe(jobId);
      const added = membersOf('JobParams');
      const { context: stands } = response;
      expect(job.description).toEqual({
        ...Object.fromEntries(
          Object.entries(response.job.params).filter(
            ([name]) => !added.includes(name),
          ),
        ),
        ...(stands === undefined ? {} : { context: stands }),
      });
      const fault = faultOf(JOB_PARAMS_SCHEMAS[job.jobType], job.description);
      expect(fault && said(fault)).toBeUndefined();
    },
  );

  // WORKER-CONTRACT R1.
  it('a yield job is held with the context that came beside it', async () => {
    const gathered: GatheredContext = annotationContextFor('res-1', 'ann-7');
    w.offerReply({ job: running('job-1', GENERATION), context: gathered });
    const { latest } = reading(w);
    await turn();
    const job = latest();
    if (job.jobType !== 'yield') throw new Error('the record says yield');

    expect(job.params).toEqual({
      resourceId: 'res-1',
      ...GENERATION,
      context: gathered,
    });
    expect(job.description).toEqual({ ...GENERATION, context: gathered });
    await job.complete({ truncated: false, citations: 2, citationsDropped: 1 });
    expect(w.sent('job:settle')).toEqual([
      {
        jobId: 'job-1',
        attempt: 1,
        outcome: 'completed',
        result: { truncated: false, citations: 2, citationsDropped: 1 },
      },
    ]);
  });

  // WORKER-CONTRACT R3.
  it("a job whose params are not its job type's is failed at once, never handed out, and the worker goes on claiming", async () => {
    const { yields, storageUri } = GENERATION;
    w.offerReply({
      job: running('job-1', { yields, storageUri }),
      context: resourceContextFor('res-1'),
    });
    w.offer(
      running('job-2', MANY_DENSE),
      // The queue gives what it is made from, or it cannot be made.
      running('job-3', GENERATION),
      running('job-4'),
    );
    const { held } = reading(w);
    await turn();

    expect(held.map(({ jobId }) => jobId)).toEqual(['job-4']);
    expect(w.sent('job:claim')).toHaveLength(4);
    const failed = (jobId: string, error: string) => ({
      jobId,
      attempt: 1,
      outcome: 'failed',
      error,
      failureClass: 'deterministic',
    });
    expect(w.sent('job:settle')).toEqual([
      failed(
        'job-1',
        "the params of a `yield` job are not `YieldJobParams`'s: it has no `title`",
      ),
      failed(
        'job-2',
        "the params of a `mark` job are not `MarkJobParams`'s: its `density` is malformed",
      ),
      failed(
        'job-3',
        "the params of a `yield` job are not `YieldJobParams`'s: it has no `context`",
      ),
    ]);
  });

  it('says what it reached and its end by its job and its attempt', async () => {
    const { job } = await holding(
      w,
      {},
      running('job-1', HIGHLIGHTING, { attempt: JobAttempt(2), retryCount: 1 }),
    );
    if (job.jobType !== 'mark') throw new Error('the record says mark');
    const unitCursors = {
      Place: { next: 1200, size: 800, found: 4, emitted: 3, errors: 0 },
    };

    await job.progress({ percentage: 40 });
    await job.checkpoint({ completedUnits: ['Person'], unitCursors });
    await job.commit(resourceId('res-1'), [annotation('ann-1')]);
    await job.complete({ found: 9 });

    const named = { jobId: 'job-1', attempt: 2 };
    expect(w.said()).toEqual([
      {
        channel: 'job:report-progress',
        payload: { ...named, progress: { percentage: 40 } },
      },
      {
        channel: 'job:checkpoint',
        payload: { ...named, completedUnits: ['Person'], unitCursors },
      },
      {
        channel: 'job:settle',
        payload: { ...named, outcome: 'completed', result: { found: 9 } },
      },
    ]);
  });

  it('a failure and a release say what was reached', async () => {
    w.offer(running('job-1'), running('job-2'));
    const { latest } = reading(w);
    await turn();

    await latest().fail('the answer was withheld', {
      completedUnits: ['Person'],
      failureClass: 'withheld',
    });
    await turn();
    await latest().release({ completedUnits: ['Person'] });

    expect(w.sent('job:settle')).toEqual([
      {
        jobId: 'job-1',
        attempt: 1,
        outcome: 'failed',
        error: 'the answer was withheld',
        completedUnits: ['Person'],
        failureClass: 'withheld',
      },
      {
        jobId: 'job-2',
        attempt: 1,
        outcome: 'released',
        completedUnits: ['Person'],
      },
    ]);
  });

  // WORKER-CONTRACT L4. By whole characters: these take two UTF-16 units each.
  it('an error longer than its schema allows is cut to its longest', async () => {
    const { job } = await holding(w);
    const longest = longestOf('JobError');

    await job.fail('🜁'.repeat(longest + 1));

    expect(w.sent('job:settle')).toMatchObject([
      { error: '🜁'.repeat(longest) },
    ]);
  });

  // WORKER-CONTRACT L5: work that is done is not lost because nobody could
  // write that it is.
  it('its end is said until it is answered, and the job is held until then', async () => {
    const { job, claims } = await holding(w);
    w.meet('job:settle', NOBODY_CONNECTED, 'unanswered', NOBODY_CONNECTED);
    let reply: JobReply | undefined;
    void finish(job).then((answered) => {
      reply = answered;
    });

    await turn();
    expect(w.sent('job:settle')).toHaveLength(1);
    await pass(AGAIN);
    expect(w.sent('job:settle')).toHaveLength(2);
    w.announce(waiting('highlighting'));
    await pass(JOB_CLAIM_TIMEOUT_MS);
    expect(w.sent('job:claim'), 'it holds the job still').toHaveLength(1);
    expect(claims.vitals().activeJob).not.toBeNull();
    await pass(AGAIN);
    expect(w.sent('job:settle')).toHaveLength(3);
    expect(reply).toBeUndefined();
    await pass(AGAIN);

    expect(reply?.accepted).toBe(true);
    const ends = w.sent('job:settle');
    expect(ends).toHaveLength(4);
    for (const end of ends) expect(end).toEqual(nth(ends, 0));
    expect(w.sent('job:claim')).toHaveLength(2);
  });

  // WORKER-CONTRACT L6.
  it('an end the queue refuses as it was said is said once more as a failure with an error alone, and its call is told of the refusal', async () => {
    const { job } = await holding(w);
    if (job.jobType !== 'mark') throw new Error('the record says mark');
    w.meet('job:settle', { message: 'no such category' });

    const refused = await outcomeOf(job.complete({ found: 9 }, used('a')));

    expect(refused).toMatchObject({
      code: 'bus.rejected',
      message: 'no such category',
    });
    expect(nth(w.sent('job:settle'), 1)).toEqual({
      jobId: 'job-1',
      attempt: 1,
      outcome: 'failed',
      error: 'no such category',
    });
    await turn();
    expect(w.sent('job:claim'), 'the attempt is over').toHaveLength(2);
  });

  it.each<{ refused: string; fates: Fate[]; sent: number; code: string }>([
    {
      refused: 'that it does not have the job',
      fates: [{ message: 'no such job', code: 'not-found' }],
      sent: 1,
      code: 'bus.not-found',
    },
    {
      refused: 'both ways its end is said',
      fates: [{ message: 'no such category' }, { message: 'nor an error' }],
      sent: 2,
      code: 'bus.rejected',
    },
  ])(
    'the attempt is over for its worker when the queue says $refused',
    async ({ fates, sent, code }) => {
      const { job } = await holding(w);
      w.meet('job:settle', ...fates);

      expect(await outcomeOf(finish(job))).toMatchObject({ code });

      await turn();
      expect(w.sent('job:settle')).toHaveLength(sent);
      expect(w.sent('job:claim')).toHaveLength(2);
    },
  );

  it('ends once: a second end is refused and says nothing', async () => {
    const { job } = await holding(w);
    await finish(job);
    expect(job.settled).toBe(true);

    for (const again of [
      () => finish(job),
      () => job.fail('too late'),
      () => job.release(),
    ])
      await expect(again()).rejects.toThrow(
        'Job job-1 is already settled: it cannot say job:settle',
      );
    await expect(job.progress({ percentage: 99 })).rejects.toThrow(
      /already settled/,
    );
    expect(w.said()).toHaveLength(1);
  });

  it('an end nobody waits for is said all the same', async () => {
    const { job } = await holding(w);
    w.meet('job:settle', NOBODY_CONNECTED);

    void finish(job);
    await pass(AGAIN);

    expect(w.sent('job:settle')).toHaveLength(2);
    expect(w.sent('job:claim')).toHaveLength(2);
  });
});

describe('job.claim — a held job is followed', () => {
  /** How the queue says the job stands now. */
  const now = (revision: number, told: Told = {}) =>
    running('job-1', HIGHLIGHTING, { revision, ...told });
  const jobId = makeJobId('job-1');

  // WORKER-CONTRACT X2, X3, X4.
  it.each<{ when: string; said: EventMap['job:announce'] }>([
    { when: 'a stop is asked for', said: { jobId, job: now(4, STOP_ASKED) } },
    {
      when: 'the job runs in another attempt',
      said: { jobId, job: now(4, { attempt: JobAttempt(2) }) },
    },
    {
      when: 'its attempt has ended',
      said: {
        jobId,
        job: ended(now(4), {
          jobId,
          attempt: JobAttempt(1),
          outcome: 'released',
        }),
      },
    },
    { when: 'the queue has the job no more', said: { jobId } },
  ])('its work is signalled when $when', async ({ said: announced }) => {
    const { job } = await holding(w);

    // Another job's stop, a report of its own, and a copy older than one that
    // was heard already.
    w.announce(running('job-7', HIGHLIGHTING, { revision: 4, ...STOP_ASKED }));
    w.announce(now(3, { progress: { percentage: 5 } }));
    w.announce(now(3, STOP_ASKED));
    await turn();
    expect(job.cancelled.aborted).toBe(false);

    w.relay(announced);
    await turn();
    expect(job.cancelled.aborted).toBe(true);
    expect(w.said(), 'and the worker says the end').toEqual([]);
    await job.release();
  });

  it('its work is signalled from the start when a stop was asked for before it was claimed', async () => {
    const { job } = await holding(w, {}, now(3, STOP_ASKED));

    expect(job.cancelled.aborted).toBe(true);
  });

  it('what is announced of the job before its claim is read counts too', async () => {
    const { held } = reading(w, new Worker([mark('highlighting')]));
    await turn();
    // As the reply arrives, and before the claim it answers has read it.
    w.bus.frames('job:claimed').subscribe(() => w.announce(now(4, STOP_ASKED)));

    w.offer(running('job-1'));
    w.announce(waiting('highlighting'));
    await turn();

    expect(held.map(({ cancelled }) => cancelled.aborted)).toEqual([true]);
  });

  it('an attempt that was ended is signalled nothing', async () => {
    const { job } = await holding(w);
    w.meet('job:settle', { after: 50 });
    const ending = finish(job);

    w.announce(now(4, STOP_ASKED));
    await pass(50);

    await ending;
    expect(job.cancelled.aborted).toBe(false);
  });

  // WORKER-CONTRACT X1.
  it('a worker whose stream opened again asks how the job it holds stands', async () => {
    const { job, worker } = await holding(w);

    w.state$.next('reconnecting');
    await turn();
    w.hold(now(4, { ...STOP_ASKED, worker: worker.id }));
    w.state$.next('open');
    await turn();

    expect(w.sent('job:status-requested')).toEqual([{ jobId: 'job-1' }]);
    expect(job.cancelled.aborted).toBe(true);
  });

  it('it is asked for again while nobody answers, and a queue that does not have it has ended it', async () => {
    const { job } = await holding(w);
    w.meet('job:status-requested', NOBODY_CONNECTED, {
      message: 'no such job',
      code: 'not-found',
    });

    await w.reopen();
    await pass(AGAIN - 1);
    expect(w.sent('job:status-requested')).toHaveLength(1);
    expect(job.cancelled.aborted).toBe(false);
    await pass(1);
    expect(w.sent('job:status-requested')).toHaveLength(2);
    expect(job.cancelled.aborted).toBe(true);
  });
});

describe('job.claim — a worker that stops', () => {
  const listed = () =>
    w.sent('job:register-workers').map(({ number, workers }) => ({
      number,
      workers,
    }));

  // WORKER-CONTRACT Q1.
  it('is listed as taking none, and gives back the job it holds', async () => {
    w.offer(running('job-1'), running('job-2'));
    const accepts = [mark('highlighting')];
    const { claims, latest, ended: over } = reading(w, new Worker(accepts));
    await turn();
    const job = latest();

    await claims.stop();

    expect(nth(listed(), 1), 'without the id it claims by').toEqual({
      number: 2,
      workers: [{ accepts }],
    });
    expect(w.sent('job:settle')).toEqual([givenBack('job-1')]);
    expect(over).toEqual({ claims: true, refused: true, stalled: true });
    // The work went on, and learns that the attempt has been ended.
    await expect(job.fail('too late')).rejects.toThrow(/already settled/);
    w.announce(waiting('highlighting'));
    await w.reopen();
    expect(w.sent('job:settle')).toHaveLength(1);
    expect(w.sent('job:claim')).toHaveLength(1);
    expect(listed(), 'nothing is said of it again').toHaveLength(2);
  });

  it('while it claims, gives back what it was given', async () => {
    w.meet('job:claim', { after: 50 });
    w.offer(running('job-1'));
    const { claims, held } = reading(w);
    await turn();

    await claims.stop();
    await pass(50);

    expect(w.sent('job:settle')).toEqual([givenBack('job-1')]);
    expect(held).toEqual([]);
  });

  // WORKER-CONTRACT Q2.
  it('while an end is said, says it once more at once, and waits for that', async () => {
    const { job, claims } = await holding(w);
    w.meet('job:settle', NOBODY_CONNECTED);
    const ending = finish(job);
    await turn();

    await claims.stop();

    expect(w.sent('job:settle')).toHaveLength(2);
    expect((await ending).accepted).toBe(true);
    expect(listed()).toHaveLength(2);
  });

  // WORKER-CONTRACT Q3.
  it('stops all the same when nobody answers, once it has waited as long as a claim does', async () => {
    const { job, claims } = await holding(w);
    w.meet('job:register-workers', 'unanswered');
    let stopped = false;
    void claims.stop().then(() => {
      stopped = true;
    });

    await pass(JOB_CLAIM_TIMEOUT_MS - 1);
    expect(stopped).toBe(false);
    await pass(1);
    expect(stopped).toBe(true);
    expect(w.said()).toEqual([]);
    expect(await outcomeOf(job.progress({ percentage: 40 }))).toMatchObject({
      code: 'bus.closed',
    });
  });

  it('is one stop however often it is asked for, and one of claims nobody has read says nothing', async () => {
    const { claims } = await holding(w);

    await Promise.all([claims.stop(), claims.stop()]);
    await claims.stop();
    expect(listed()).toHaveLength(2);
    expect(w.sent('job:settle')).toHaveLength(1);

    const unread = new ClaimsObservable(w.roster, new Worker(EVERYTHING), {});
    await unread.stop();
    expect(listed()).toHaveLength(2);
  });

  it('claims again when it is given again', async () => {
    const { claims, worker } = reading(w);
    await turn();
    await claims.stop();

    w.offer(running('job-1'));
    const again = reading(w, worker);
    await turn();

    expect(again.latest().jobId).toBe('job-1');
    expect(nth(w.sent('job:claim'), 1)).toEqual({ worker: worker.id });
  });

  it('whose claims are read no more leaves the job in hand to its code, and takes no other', async () => {
    w.offer(running('job-1'), running('job-2'));
    const { latest, unsubscribe, ended: over } = reading(w);
    await turn();
    const job = latest();

    unsubscribe();
    await turn();
    expect(nth(nth(listed(), 1).workers, 0).id).toBeUndefined();
    expect(w.said()).toEqual([]);
    expect(over.refused, 'the claims go on until its end is answered').toBe(
      false,
    );

    expect((await finish(job)).accepted).toBe(true);
    await turn();
    expect(w.sent('job:claim'), 'and no other is claimed').toHaveLength(1);
    expect(over.refused && over.stalled).toBe(true);
  });

  it('after its claims are read no more, lets go of the job in hand', async () => {
    const { claims, unsubscribe } = await holding(w);
    unsubscribe();
    await turn();

    await claims.stop();

    expect(w.sent('job:settle')).toEqual([givenBack('job-1')]);
  });

  // WORKER-CONTRACT L7: the job in hand is its worker's, and not its client's.
  it('an end a closed client could not say is said by the next the worker is given to, before it claims', async () => {
    const { job, worker, ended: over } = await holding(w);
    if (job.jobType !== 'mark') throw new Error('the record says mark');
    w.meet('job:settle', NOBODY_CONNECTED);
    const ending = outcomeOf(job.complete({ found: 9 }));
    await turn();

    w.state$.next('closed');

    expect(await ending).toMatchObject({ code: 'bus.closed' });
    expect(over.claims).toBe(true);

    const next = new World();
    next.hold(running('job-1', HIGHLIGHTING, { worker: worker.id }));
    next.offer(running('job-2'));
    const { held } = reading(next, worker);
    await turn();

    expect(next.channels()).toEqual([
      'job:register-workers',
      'job:settle',
      'job:claim',
    ]);
    expect(next.sent('job:settle')).toMatchObject([{ result: { found: 9 } }]);
    expect(held.map(({ jobId }) => jobId)).toEqual(['job-2']);
  });

  it('a job its code goes on with while no client has its worker is ended at the next', async () => {
    const { job, worker } = await holding(w);
    w.state$.next('closed');
    expect(await outcomeOf(job.progress({ percentage: 40 }))).toMatchObject({
      code: 'bus.closed',
    });

    const next = new World();
    next.hold(running('job-1', HIGHLIGHTING, { worker: worker.id }));
    reading(next, worker);
    await turn();
    await job.progress({ percentage: 60 });
    await finish(job);

    expect(next.said().map(({ channel }) => channel)).toEqual([
      'job:report-progress',
      'job:settle',
    ]);
    await turn();
    expect(next.sent('job:claim')).toHaveLength(1);
  });
});

// WORKER-CONTRACT § Committing annotations (A1, A4, A5), and L9.
describe('job.claim — a held job commits for itself', () => {
  /** A commit's waits: it has 120 ms in all, and each sending 60 of them. */
  const WAITS: ClaimOptions = {
    markCommitTimeoutMs: 60,
    markCommitAgainMs: 25,
  };
  const commits = () => w.sent('mark:commit');

  /** Whether `commit` has come to anything yet. */
  function watching(commit: Promise<unknown>): { over: boolean } {
    const watched = { over: false };
    void commit.then(() => {
      watched.over = true;
    });
    return watched;
  }

  it("JOB_COMMIT_CHANNELS is what a worker's stream names for its commits: a commit's replies", () => {
    expect(JOB_COMMIT_CHANNELS).toEqual([
      'mark:commit-ok',
      'mark:commit-failed',
    ]);
    expect(JOB_COMMIT_CHANNELS).toEqual(replyChannelsFor(['mark:commit']));
  });

  it('sends the batch as a request that cites the job, its attempt and the resource it is given, and is established when the record acknowledges it, and not before', async () => {
    const { job } = await holding(w);
    w.meet('mark:commit', { after: 50 });
    const batch = [annotation('ann-1'), annotation('ann-2')];

    // A job commits on more than one resource: here, on one that is not its own.
    const commit = outcomeOf(job.commit(resourceId('res-new'), batch));
    const watched = watching(commit);
    await pass(49);
    expect(
      watched.over,
      'the gateway taking the message says nothing of the record',
    ).toBe(false);
    expect(commits()).toEqual([
      {
        resourceId: 'res-new',
        annotations: batch,
        jobId: 'job-1',
        attempt: 1,
      },
    ]);
    expect(
      nth(w.correlations('mark:commit'), 0),
      'a request, answered at its correlation id',
    ).toBeTruthy();

    await pass(1);
    expect(await commit).toBeUndefined();
    expect(commits()).toHaveLength(1);
    expect(w.said(), 'a commit is no end').toEqual([]);
  });

  it('a batch of no annotations is no commit: nothing is sent', async () => {
    const { job } = await holding(w);

    await expect(job.commit(resourceId('res-1'), [])).resolves.toBeUndefined();
    expect(commits()).toEqual([]);
  });

  it("a commit the record refuses fails at once with the record's reason, and is not sent again", async () => {
    const { job } = await holding(w, WAITS);
    w.meet('mark:commit', { message: 'the record could not append' });

    const refused = await committing(job);

    expect(refused).toBeInstanceOf(BusRequestError);
    expect(refused).toMatchObject({
      code: 'bus.rejected',
      message: 'the record could not append',
    });
    await pass(200);
    expect(commits(), 'the record has answered').toHaveLength(1);
  });

  it('a commit nobody answers is sent again as its wait ends, the same batch, as a request of its own', async () => {
    const { job } = await holding(w, WAITS);
    w.meet('mark:commit', 'unanswered');
    const batch = [annotation('ann-1'), annotation('ann-2')];

    const commit = outcomeOf(
      job.commit(resourceId('res-new'), batch, used('a')),
    );
    await pass(59);
    expect(commits()).toHaveLength(1);
    await pass(1);

    expect(await commit).toBeUndefined();
    expect(commits()).toHaveLength(2);
    expect(nth(commits(), 1)).toEqual(nth(commits(), 0));
    const [first, second] = w.correlations('mark:commit');
    expect(second).toBeTruthy();
    expect(second).not.toBe(first);
  });

  it('a commit nobody ever answers is sent twice, and fails as its second sending did', async () => {
    const { job } = await holding(w, WAITS);
    w.meet('mark:commit', 'unanswered', 'unanswered');
    const waits = vi.getTimerCount();

    const commit = committing(job);
    const watched = watching(commit);
    await pass(119);
    expect(watched.over).toBe(false);
    await pass(1);
    expect(watched.over, 'at 120 ms').toBe(true);

    expect(await commit).toMatchObject({
      code: 'bus.timeout',
      message: 'Bus request timed out after 60ms on mark:commit-ok',
      details: {
        channel: 'mark:commit',
        correlationId: nth(w.correlations('mark:commit'), 1),
      },
    });
    expect(vi.getTimerCount(), 'nothing of it is left waiting').toBe(waits);
    await pass(200);
    expect(commits()).toHaveLength(2);
  });

  it("an answer that comes after its own sending's time counts for nothing", async () => {
    const { job } = await holding(w, WAITS);
    w.meet('mark:commit', { after: 61 }, 'unanswered');

    const commit = committing(job);
    await pass(120);

    expect(commits()).toHaveLength(2);
    expect(await commit).toMatchObject({ code: 'bus.timeout' });
  });

  // An answer that cannot be read is no yes, and no refusal either.
  it('a commit answered with what cannot be read is sent again, markCommitAgainMs after', async () => {
    const { job } = await holding(w, WAITS);
    w.meet('mark:commit', 'unreadable');

    const commit = committing(job);
    await pass(24);
    expect(commits()).toHaveLength(1);
    await pass(1);

    expect(await commit).toBeUndefined();
    expect(commits()).toHaveLength(2);
  });

  it('a commit answered with what cannot be read a second time fails as `error`, and is not sent again', async () => {
    const { job } = await holding(w, WAITS);
    w.meet('mark:commit', 'unreadable', 'unreadable');

    const commit = committing(job);
    await pass(25);

    const failed = await commit;
    expect(failed).toBeInstanceOf(TransportError);
    expect(failed).toMatchObject({
      code: 'error',
      details: { correlationId: nth(w.correlations('mark:commit'), 1) },
    });
    await pass(200);
    expect(commits()).toHaveLength(2);
  });

  // The types of the two vocabularies are generated from the table these are read from.
  const isBusCode = (code: string): code is BusRequestErrorCode =>
    errorCodes.busRequest.codes.some((stated) => stated.code === code);
  const isTransportCode = (code: string): code is TransportErrorCode =>
    errorCodes.transport.codes.some((stated) => stated.code === code);
  /** Every code a request can fail with, and a failure that carries it. */
  const FAILURES = [
    ...errorCodes.busRequest.codes
      .map(({ code }) => code)
      .filter(isBusCode)
      .map((code) => ({ code, failure: new BusRequestError('failed', code) })),
    ...errorCodes.transport.codes
      .map(({ code }) => code)
      .filter(isTransportCode)
      .map((code) => ({ code, failure: new TransportError('failed', code) })),
  ];

  it.each(FAILURES)(
    'a commit whose first sending fails as $code is sent again when the follow rule names that code, or it is `error`, and not otherwise',
    async ({ code, failure }) => {
      const { job } = await holding(w, WAITS);
      w.meet('mark:commit', failure);

      const commit = committing(job);
      await pass(200);

      const again = code === 'error' || RETRY_RULES.follow.retryable({ code });
      expect(await commit).toBe(again ? undefined : failure);
      expect(commits()).toHaveLength(again ? 2 : 1);
    },
  );

  it('a failure that carries no code is thrown as it is, and the batch is not sent again', async () => {
    const { job } = await holding(w, WAITS);
    const failure = new Error('the gateway did not take it');
    w.meet('mark:commit', failure);

    expect(await committing(job)).toBe(failure);
    await pass(200);
    expect(commits()).toHaveLength(1);
  });

  // Each sending is refused at once, and the commit has 120 ms.
  it.each([
    { again: 25, sent: 5, over: 100 },
    { again: 60, sent: 2, over: 60 },
    { again: 120, sent: 1, over: 0 },
  ])(
    'a commit sent again every $again ms is sent $sent times, and is over at $over ms: the next would begin at the end of its time or later',
    async ({ again, sent, over }) => {
      const { job } = await holding(w, { ...WAITS, markCommitAgainMs: again });
      w.meet('mark:commit', ...Array<Fate>(sent + 1).fill(NOBODY_CONNECTED));
      const waits = vi.getTimerCount();

      const commit = committing(job);
      const watched = watching(commit);
      if (over > 0) {
        await pass(over - 1);
        expect(watched.over).toBe(false);
        await pass(1);
      }

      expect(await commit).toMatchObject({
        code: 'bus.peer-unavailable',
        details: { correlationId: w.correlations('mark:commit').at(-1) },
      });
      expect(commits()).toHaveLength(sent);
      expect(vi.getTimerCount(), 'it waits for nothing more').toBe(waits);
    },
  );

  it("a sending is given what is left of its commit's time, and the commit is over when it goes unanswered", async () => {
    const { job } = await holding(w, WAITS);
    w.meet(
      'mark:commit',
      NOBODY_CONNECTED,
      NOBODY_CONNECTED,
      NOBODY_CONNECTED,
      'unanswered',
    );

    const commit = committing(job);
    const watched = watching(commit);
    await pass(119);
    expect(commits(), 'the fourth at 75 ms').toHaveLength(4);
    expect(watched.over).toBe(false);
    await pass(1);

    expect(await commit).toMatchObject({
      code: 'bus.timeout',
      details: { timeoutMs: 45 },
    });
    expect(commits()).toHaveLength(4);
  });

  it("a wait that ends after its commit's time, as on a busy machine, sends nothing: the commit fails as its last sending did", async () => {
    const { job } = await holding(w, WAITS);
    w.meet('mark:commit', NOBODY_CONNECTED);

    const commit = committing(job);
    await pass(5);
    const late = performance.now() + 1_000;
    vi.spyOn(performance, 'now').mockReturnValue(late);
    await pass(20);

    expect(await commit).toMatchObject({ code: 'bus.peer-unavailable' });
    expect(commits()).toHaveLength(1);
  });

  it('what its caller does with the batch after the call changes nothing that is sent', async () => {
    const { job } = await holding(w, WAITS);
    w.meet('mark:commit', NOBODY_CONNECTED);
    const first = annotation('ann-1');
    const batch = [first, annotation('ann-2')];
    const instrument: Instrument[] = used('gemma3:27b');

    const commit = outcomeOf(
      job.commit(resourceId('res-1'), batch, instrument),
    );
    first.motivation = 'commenting';
    batch.pop();
    batch.push(annotation('ann-3'));
    instrument.push({ name: 'poppler' });
    await pass(25);

    expect(await commit).toBeUndefined();
    const asCalled = {
      resourceId: 'res-1',
      annotations: [annotation('ann-1'), annotation('ann-2')],
      jobId: 'job-1',
      attempt: 1,
      instrument: [{ name: 'gemma3:27b' }],
    };
    expect(commits()).toEqual([asCalled, asCalled]);
  });

  // Its first sending goes unanswered; or it fails at once, and 5 ms later the
  // commit is well inside its wait to be sent again.
  describe.each<{ waits: string; first: Fate }>([
    { waits: 'for an answer', first: 'unanswered' },
    { waits: 'between two sendings', first: NOBODY_CONNECTED },
  ])('while it waits $waits', ({ first }) => {
    async function begun(signal?: AbortSignal) {
      const read = await holding(w, WAITS);
      w.meet('mark:commit', first);
      const commit = committing(read.job, signal);
      await pass(5);
      expect(commits()).toHaveLength(1);
      return { ...read, commit };
    }

    // L9.
    it.each<{ end: string; say: (job: HeldJob) => Promise<JobReply> }>([
      { end: 'completed', say: (job) => finish(job) },
      { end: 'failed', say: (job) => job.fail('kaboom') },
      { end: 'released', say: (job) => job.release() },
    ])(
      'the end of its attempt, $end, does not wait for it: it fails as `bus.closed`, and is not sent again',
      async ({ end, say }) => {
        const { job, commit } = await begun();

        await say(job);

        expect(w.sent('job:settle')).toMatchObject([{ outcome: end }]);
        expect(await commit).toMatchObject({
          name: 'BusRequestError',
          code: 'bus.closed',
          message:
            'The attempt was ended while mark:commit of job job-1 waited for the record',
        });
        await pass(200);
        expect(commits(), 'it is not sent again').toHaveLength(1);
      },
    );

    it('a worker that stops does not wait for it: it fails as `bus.closed`, and is not sent again', async () => {
      const { claims, commit } = await begun();

      await claims.stop();

      expect(await commit).toMatchObject({ code: 'bus.closed' });
      await pass(200);
      expect(commits(), 'it is not sent again').toHaveLength(1);
      expect(w.sent('job:settle')).toEqual([givenBack('job-1')]);
    });

    it('a stop asked of the job does not end it', async () => {
      const { job, commit } = await begun();

      w.announce(
        running('job-1', HIGHLIGHTING, { revision: 3, ...STOP_ASKED }),
      );
      await turn();
      expect(job.cancelled.aborted).toBe(true);
      await pass(60);

      expect(await commit).toBeUndefined();
      expect(commits()).toHaveLength(2);
    });

    it("its caller abandons it by its signal: it rejects with the signal's reason, is not sent again, and the job is still held", async () => {
      const abandoning = new AbortController();
      const { job, commit } = await begun(abandoning.signal);

      const reason = new Error('the worker gave the batch up');
      abandoning.abort(reason);

      expect(await commit).toBe(reason);
      await pass(200);
      expect(commits(), 'it is not sent again').toHaveLength(1);
      expect(w.said()).toEqual([]);
      expect(
        await committing(job),
        'the job commits as before',
      ).toBeUndefined();
    });
  });

  it('a commit whose signal is aborted already sends nothing', async () => {
    const { job } = await holding(w);
    const reason = new Error('the worker gave the batch up');

    expect(await committing(job, AbortSignal.abort(reason))).toBe(reason);
    expect(commits()).toEqual([]);
  });

  it('a commit that waits as the client closes fails as `bus.closed`', async () => {
    const { job } = await holding(w);
    w.meet('mark:commit', 'unanswered');
    const commit = committing(job);
    await turn();

    w.state$.next('closed');

    expect(await commit).toMatchObject({ code: 'bus.closed' });
  });

  it('a worker whose stream does not name JOB_COMMIT_CHANNELS claims as any other, and its commit fails as a request on an unnamed reply channel does', async () => {
    for (const channel of JOB_COMMIT_CHANNELS) w.unnamed.add(channel);
    const { job, failure } = await holding(w);
    expect(
      failure(),
      'a worker that never commits names nothing more',
    ).toBeUndefined();

    expect(await committing(job)).toMatchObject({ code: 'bus.unsubscribed' });
    expect(commits()).toEqual([]);
  });

  it('a job whose attempt was ended commits nothing, an empty batch among them', async () => {
    const { job } = await holding(w);
    await finish(job);

    for (const batch of [[annotation('ann-1')], []])
      await expect(job.commit(resourceId('res-1'), batch)).rejects.toThrow(
        /already settled: it cannot say mark:commit/,
      );
    expect(commits()).toEqual([]);
  });
});

// WORKER-CONTRACT L8.
describe('job.claim — what a held job says it was done with', () => {
  it('is what each call was given, an empty list too, and is kept from none for the next', async () => {
    w.offer(...['job-1', 'job-2', 'job-3', 'job-4'].map((id) => running(id)));
    const { latest } = reading(w);
    await turn();
    const on = resourceId('res-1');
    const extractor: Instrument[] = [
      { name: 'poppler', version: '24.02', settings: { layout: true } },
    ];

    const first = latest();
    await first.progress({ percentage: 40 });
    await first.checkpoint({ completedUnits: ['Person'] });
    await first.commit(on, [annotation('ann-1')], extractor);
    await first.commit(on, [annotation('ann-2')]);
    await first.commit(on, [annotation('ann-3')], []);
    await finish(first);
    await turn();
    const second = latest();
    if (second.jobType !== 'mark') throw new Error('the record says mark');
    await second.complete({ found: 0 }, used('b'));
    await turn();
    await latest().fail('the model timed out', {}, used('c'));
    await turn();
    await latest().release({}, used('d'));

    const NONE = 'none';
    const told = [
      ...w.said(),
      ...w
        .sent('mark:commit')
        .map((payload) => ({ channel: 'mark:commit', payload })),
    ].map(({ channel, payload }) => [
      channel,
      isObject(payload) && 'instrument' in payload ? payload.instrument : NONE,
    ]);
    expect(told).toEqual([
      ['job:report-progress', NONE],
      ['job:checkpoint', NONE],
      ['job:settle', NONE],
      ['job:settle', used('b')],
      ['job:settle', used('c')],
      ['job:settle', used('d')],
      ['mark:commit', extractor],
      ['mark:commit', NONE],
      ['mark:commit', []],
    ]);
  });

  it("is said of no end a worker says of itself: a stop's, and that of a job whose params are not its job type's", async () => {
    w.offer(running('job-1', MANY_DENSE), running('job-2'));
    const { claims, latest } = reading(w);
    await turn();
    await latest().commit(
      resourceId('res-1'),
      [annotation('ann-1')],
      used('a'),
    );

    await claims.stop();

    const ends = w.sent('job:settle');
    expect(ends).toHaveLength(2);
    for (const end of ends) expect(end).not.toHaveProperty('instrument');
  });
});

describe('job.claim — vitals', () => {
  const now = () => new Date().toISOString();

  it('say what the worker heard, holds and has done', async () => {
    const { claims, latest } = reading(w);
    expect(claims.vitals()).toEqual({
      lastQueuedEventAt: null,
      lastClaimAt: null,
      lastFinishedAt: null,
      lastActivityAt: null,
      activeJob: null,
      jobsCompleted: 0,
    });

    await turn();
    await pass(1_000);
    w.offer(running('job-1'));
    w.announce(waiting('highlighting'));
    await turn();
    const claimed = now();
    expect(claims.vitals()).toEqual({
      lastQueuedEventAt: claimed,
      lastClaimAt: claimed,
      lastFinishedAt: null,
      lastActivityAt: claimed,
      activeJob: { jobId: 'job-1', type: 'mark', since: claimed },
      jobsCompleted: 0,
    });

    // Every announcement of a job that waits is stamped, matching or not, and
    // no other is.
    await pass(1_000);
    w.announce(running('job-1', HIGHLIGHTING, { revision: 3 }));
    expect(claims.vitals().lastQueuedEventAt).toBe(claimed);
    w.announce(waiting('linking'));
    const heard = now();
    expect(claims.vitals().lastQueuedEventAt).toBe(heard);

    await pass(1_000);
    await finish(latest());
    const finished = now();
    expect(claims.vitals()).toEqual({
      lastQueuedEventAt: heard,
      lastClaimAt: claimed,
      lastFinishedAt: finished,
      lastActivityAt: finished,
      activeJob: null,
      jobsCompleted: 1,
    });
  });

  it.each<{ what: string; act: (job: HeldJob) => Promise<unknown> }>([
    { what: 'a report', act: (job) => job.progress({ percentage: 40 }) },
    {
      what: 'a checkpoint',
      act: (job) => job.checkpoint({ completedUnits: ['Person'] }),
    },
    { what: 'a commit', act: (job) => committing(job) },
  ])('$what counts as activity', async ({ act }) => {
    const { job, claims } = await holding(w);
    await pass(1_000);

    await act(job);

    expect(claims.vitals().lastActivityAt).toBe(now());
  });

  it('a failure and a release stamp the finish and count no completion', async () => {
    w.offer(running('job-1'), running('job-2'));
    const { claims, latest } = reading(w);
    await turn();

    for (const end of [
      () => latest().fail('kaboom'),
      () => latest().release(),
    ]) {
      await pass(1_000);
      await end();
      expect(claims.vitals()).toMatchObject({
        lastFinishedAt: now(),
        jobsCompleted: 0,
      });
      await turn();
    }
  });
});

describe('job.claim — a held job that shows no activity is stalled', () => {
  const QUICK: ClaimOptions = {
    heldJobStallMs: 400,
    heldJobStallCheckMs: 100,
  };

  it('is reported once, with the job and how long it has been silent', async () => {
    const { stalls } = await holding(w, QUICK);
    const since = new Date().toISOString();

    await pass(400);
    expect(stalls).toEqual([]);
    await pass(100);
    const stall: HeldJobStall = {
      jobId: makeJobId('job-1'),
      jobType: 'mark',
      heldSince: since,
      lastActivityAt: since,
      silentForMs: 500,
      thresholdMs: 400,
    };
    expect(stalls).toEqual([stall]);

    await pass(2_000);
    expect(stalls).toHaveLength(1);
  });

  // WORKER-CONTRACT V2: a job that keeps committing shows that it is worked on.
  it.each<{ does: string; act: (job: HeldJob) => Promise<unknown> }>([
    { does: 'reporting', act: (job) => job.progress({ percentage: 40 }) },
    { does: 'committing', act: (job) => committing(job) },
  ])(
    'a job that keeps $does is never stalled, however long it runs',
    async ({ act }) => {
      const { job, stalls } = await holding(w, QUICK);

      for (let step = 0; step < 20; step += 1) {
        await pass(100);
        await act(job);
      }

      expect(stalls).toEqual([]);
    },
  );

  it('a job whose end waits for its answer is never stalled', async () => {
    const { job, stalls } = await holding(w, QUICK);
    w.meet('job:settle', 'unanswered');

    const ending = finish(job);
    await pass(JOB_CLAIM_TIMEOUT_MS + AGAIN);
    await ending;

    expect(stalls).toEqual([]);
  });

  it('an idle worker is never stalled', async () => {
    const { stalls } = reading(w, undefined, QUICK);

    await pass(10_000);

    expect(stalls).toEqual([]);
  });
});

describe('job.claim — what refused$ and stalled$ keep for a first reader', () => {
  const BEYOND = 5;
  const BEFORE = ERRORS_KEPT_FOR_FIRST_READER_COUNT + BEYOND;

  /** The claims of a worker read for its jobs alone. */
  function unwatched() {
    const claims = new ClaimsObservable(w.roster, new Worker(EVERYTHING), {
      heldJobStallMs: 400,
      heldJobStallCheckMs: 100,
    });
    const held: HeldJob[] = [];
    claims.subscribe((job) => held.push(job));
    return { claims, latest: () => nth(held, held.length - 1) };
  }

  /** Have the claims refused `count` times, each naming which it is, from `first` on. */
  async function refusing(first: number, count: number): Promise<void> {
    for (let n = first; n < first + count; n += 1) {
      w.meet('job:claim', { message: `refusal ${n}` });
      w.announce(waiting('highlighting'));
      await turn();
    }
  }

  /** Hold `count` jobs past the stall threshold, from `job-first` on. */
  async function stalling(
    latest: () => HeldJob,
    first: number,
    count: number,
  ): Promise<void> {
    for (let n = first; n < first + count; n += 1) {
      w.offer(running(`job-${n}`));
      w.announce(waiting('highlighting'));
      await pass(600);
      await finish(latest());
      await turn();
    }
  }

  const numbered = (what: string, first: number) =>
    Array.from(
      { length: ERRORS_KEPT_FOR_FIRST_READER_COUNT + 1 },
      (_, n) => `${what}${n + first}`,
    );

  it('refused$ gives its first reader the latest refused before it read, in order, the oldest dropped, and a later one only what follows', async () => {
    const { claims } = unwatched();
    await turn();
    await refusing(0, BEFORE);

    const first: string[] = [];
    const later: string[] = [];
    claims.refused$.subscribe(({ message }) => first.push(message));
    claims.refused$.subscribe(({ message }) => later.push(message));
    await refusing(BEFORE, 1);

    expect(first).toEqual(numbered('refusal ', BEYOND));
    expect(later).toEqual([`refusal ${BEFORE}`]);
  });

  it('stalled$ gives its first reader the latest reported before it read, in order, the oldest dropped, and a later one only what follows', async () => {
    const { claims, latest } = unwatched();
    await turn();
    await stalling(latest, 0, BEFORE);

    const first: string[] = [];
    const later: string[] = [];
    claims.stalled$.subscribe(({ jobId }) => first.push(jobId));
    claims.stalled$.subscribe(({ jobId }) => later.push(jobId));
    await stalling(latest, BEFORE, 1);

    expect(first).toEqual(numbered('job-', BEYOND));
    expect(later).toEqual([`job-${BEFORE}`]);
  });

  it('each gives a reader who comes once the claiming has ended nothing of what it kept', async () => {
    const { claims, latest } = unwatched();
    await turn();
    await refusing(0, 1);
    await stalling(latest, 0, 1);
    await claims.stop();

    const readLate = (told$: Observable<unknown>) => {
      const told: unknown[] = [];
      let over = false;
      told$.subscribe({
        next: (each) => told.push(each),
        complete: () => {
          over = true;
        },
      });
      return { told, over };
    };
    expect(readLate(claims.refused$)).toEqual({ told: [], over: true });
    expect(readLate(claims.stalled$)).toEqual({ told: [], over: true });
  });
});

// WORKER-CONTRACT T1. A frame is delivered inside the span of its arrival,
// which is what an `arrivedIn` stands in for; `inTrace` stands in for a span
// of the worker's own code.
describe('job.claim — each job has a trace of its own', () => {
  const trace = (digit: number) =>
    `00-${String(digit).repeat(32)}-${String(digit).repeat(16)}-01`;
  const inTrace = <T>(traceparent: string, work: () => T): T =>
    withTraceparent({ traceparent }, work);
  const traceId = (digit: number) => String(digit).repeat(32);
  /** The span a worker's code opened for `job`, in the job's trace. */
  const workersSpanFor = (job: HeldJob) =>
    `00-${traceIdOf(job.trace.traceparent)}-${'5'.repeat(16)}-01`;
  /** Everything a held job sends up to its completion. */
  const A_JOBS_SENDING = [
    'job:report-progress',
    'job:checkpoint',
    'mark:commit',
    'job:settle',
  ] as const;

  beforeAll(() => {
    context.setGlobalContextManager(
      new AsyncLocalStorageContextManager().enable(),
    );
  });
  afterAll(() => context.disable());

  /** Read a worker's claims, keeping each job it is handed and the trace it was handed over in. */
  function handing(worker = new Worker(EVERYTHING)) {
    const claims = new ClaimsObservable(w.roster, worker, {});
    const held: HeldJob[] = [];
    const handedIn: (string | undefined)[] = [];
    claims.subscribe((job) => {
      held.push(job);
      handedIn.push(getActiveTraceparent()?.traceparent);
    });
    return { claims, held, handedIn, latest: () => nth(held, held.length - 1) };
  }

  /** Report, checkpoint, commit once unanswered and once more, and complete. */
  async function sendEverything(job: HeldJob): Promise<void> {
    w.meet('mark:commit', NOBODY_CONNECTED);
    await job.progress({ percentage: 40 });
    await job.checkpoint({ completedUnits: ['Person'] });
    const commit = committing(job);
    await pass(MARK_COMMIT_AGAIN_MS);
    expect(await commit).toBeUndefined();
    await finish(job);
  }

  it('its list and its first claim are made in no trace, whatever span its claims are first read in', async () => {
    inTrace(trace(9), () => handing());
    await turn();

    expect(w.sentUnder('job:register-workers')).toEqual([undefined]);
    expect(w.sentUnder('job:claim')).toEqual([undefined]);
  });

  it('a claim an announcement wakes, and one a reopened stream causes, are made in no trace', async () => {
    handing();
    await turn();

    w.announce(waiting('highlighting'), { traceparent: trace(5) });
    await turn();
    w.state$.next('reconnecting');
    inTrace(trace(6), () => w.state$.next('open'));
    await turn();

    expect(w.sentUnder('job:claim')).toEqual([undefined, undefined, undefined]);
    expect(w.sentUnder('job:register-workers')).toEqual([undefined, undefined]);
  });

  it('a claim is made in no span of the job before it, however that ended', async () => {
    w.offer(running('job-1'), running('job-2'), running('job-3'));
    const { latest } = handing();
    await turn();

    await inTrace(trace(7), () => finish(latest()));
    await turn();
    await inTrace(trace(8), () => latest().fail('kaboom'));
    await turn();
    await inTrace(trace(9), () => latest().release());
    await turn();

    expect(w.sentUnder('job:claim')).toEqual(Array(4).fill(undefined));
  });

  it('a job is handed over in the trace its reply arrived in, which it states', async () => {
    for (const digit of [1, 2])
      w.offerReply(
        { job: running(`job-${digit}`) },
        { traceparent: trace(digit) },
      );
    const { held, handedIn, latest } = handing();
    await turn();
    await inTrace(trace(7), () => finish(latest()));
    await turn();

    expect(handedIn).toEqual([trace(1), trace(2)]);
    expect(held.map((job) => job.trace)).toEqual([
      { traceparent: trace(1) },
      { traceparent: trace(2) },
    ]);
  });

  it("another worker's reply that arrives beside its own gives the job no trace", async () => {
    w.meet('job:claim', { after: 50 });
    w.offerReply({ job: running('job-1') }, { traceparent: trace(1) });
    w.bus.frames('job:claimed').subscribe(({ correlationId }) => {
      if (correlationId !== 'another-workers-claim')
        w.answerAnother(running('theirs-too'), { traceparent: trace(4) });
    });
    const { held, handedIn } = handing();
    await turn();
    w.answerAnother(running('theirs'), { traceparent: trace(3) });
    await pass(50);

    expect(held.map(({ jobId }) => jobId)).toEqual(['job-1']);
    expect(handedIn).toEqual([trace(1)]);
  });

  // This file installs no tracer: no sampler says the trace is sampled, so it
  // is written unsampled.
  it('a job whose reply arrived in none is handed over in a fresh one of its own, unsampled where no tracer is installed', async () => {
    w.offerReply({ job: running('job-1') }, { traceparent: trace(1) });
    w.offer(running('job-2'), running('job-3'));
    const { held, handedIn, latest } = handing();
    await turn();
    await inTrace(trace(7), () => finish(latest()));
    await turn();
    await inTrace(trace(7), () => finish(latest()));
    await turn();

    const own = held.map((job) => job.trace.traceparent);
    for (const traceparent of own.slice(1))
      expect(traceparent).toMatch(/^00-[0-9a-f]{32}-[0-9a-f]{16}-00$/);
    expect(
      new Set([...own.map(traceIdOf), traceId(7)]).size,
      "each job's own, and not that of the worker's code",
    ).toBe(4);
    expect(handedIn.map(traceIdOf)).toEqual(own.map(traceIdOf));
  });

  it("the trace a held job states is a carrier OpenTelemetry's W3C trace-context propagation takes as it is", async () => {
    w.offerReply({ job: running('job-1') }, { traceparent: trace(1) });
    const { latest } = handing();
    await turn();

    propagation.setGlobalPropagator(new W3CTraceContextPropagator());
    try {
      const continued = propagation.extract(ROOT_CONTEXT, latest().trace);

      expect(otelTrace.getSpanContext(continued)?.traceId).toBe(traceId(1));
    } finally {
      propagation.disable();
    }
  });

  it("everything a job sends, each time it is sent, is sent in the job's trace, from code in a span of another", async () => {
    const { job } = await holding(w);

    await inTrace(trace(9), () => sendEverything(job));

    const own = job.trace.traceparent;
    expect(w.sentUnder('mark:commit')).toEqual([own, own]);
    for (const channel of A_JOBS_SENDING)
      expect(new Set(w.sentUnder(channel)), channel).toEqual(new Set([own]));
  });

  it("everything a job sends from inside a span of its own trace is sent in that span: the worker's own spans for the job still nest", async () => {
    const { job } = await holding(w);
    const span = workersSpanFor(job);

    await inTrace(span, () => sendEverything(job));

    expect(w.sentUnder('mark:commit')).toEqual([span, span]);
    for (const channel of A_JOBS_SENDING)
      expect(new Set(w.sentUnder(channel)), channel).toEqual(new Set([span]));
  });

  it("an end said again is said in the job's trace, as it was first", async () => {
    const { job } = await holding(w);
    w.meet('job:settle', NOBODY_CONNECTED, { message: 'no such category' });

    const ending = inTrace(trace(9), () => outcomeOf(finish(job)));
    await pass(AGAIN);
    await ending;

    const own = job.trace.traceparent;
    expect(w.sentUnder('job:settle')).toEqual([own, own, own]);
  });

  it("a job whose params are not its job type's is failed in the trace its reply arrived in, or in one of its own", async () => {
    w.offerReply(
      { job: running('job-1', MANY_DENSE) },
      { traceparent: trace(1) },
    );
    w.offer(running('job-2', MANY_DENSE), running('job-3'));
    const { latest } = handing();
    await turn();

    const [first, second] = w.madeIn('job:settle');
    expect(first).toBe(traceId(1));
    expect(second).toMatch(/^[0-9a-f]{32}$/);
    expect([traceId(1), traceIdOf(latest().trace.traceparent)]).not.toContain(
      second,
    );
    expect(w.sentUnder('job:claim')).toEqual(Array(3).fill(undefined));
  });

  it("a job its worker stops holding is given back in the job's trace, and not in that of whoever stopped it", async () => {
    const { job, claims } = await holding(w);

    await inTrace(trace(9), () => claims.stop());

    expect(w.sentUnder('job:settle')).toEqual([job.trace.traceparent]);
    expect(w.sentUnder('job:register-workers')).toEqual([undefined, undefined]);
  });

  it('a job nobody here holds is given back in a trace of its own', async () => {
    w.meet('job:claim', { after: 50 });
    w.offer(running('job-1'));
    const { claims } = handing();
    await turn();

    await inTrace(trace(9), () => claims.stop());

    const [given] = w.madeIn('job:settle');
    expect(given).toMatch(/^[0-9a-f]{32}$/);
    expect(given).not.toBe(traceId(9));
  });

  it("how a held job stands is asked in the job's trace", async () => {
    const { job } = await holding(w);

    w.state$.next('reconnecting');
    inTrace(trace(9), () => w.state$.next('open'));
    await turn();

    expect(w.sentUnder('job:status-requested')).toEqual([
      job.trace.traceparent,
    ]);
  });
});

// No context manager is registered here, as none is in a process with no
// tracer installed: an active trace does not reach a job's messages, so each
// is sent in the job's own trace by the job (WORKER-CONTRACT T1).
describe('job.claim — with no tracer installed, each job sends in a trace of its own', () => {
  it("everything a job sends is sent in the trace it states, which is no other job's", async () => {
    const somewhere = `00-${'1'.repeat(32)}-${'1'.repeat(16)}-01`;
    expect(
      withTraceparent({ traceparent: somewhere }, () => getActiveTraceparent()),
      'no context manager carries a trace here',
    ).toBeUndefined();
    w.offer(running('job-1'), running('job-2'));
    const { held, latest } = reading(w);
    await turn();

    for (let done = 0; done < 2; done += 1) {
      const job = latest();
      w.meet('mark:commit', NOBODY_CONNECTED);
      await job.progress({ percentage: 40 });
      const commit = committing(job);
      await pass(MARK_COMMIT_AGAIN_MS);
      expect(await commit).toBeUndefined();
      await finish(job);
      await turn();
    }

    const [first, second] = held.map((job) => job.trace.traceparent);
    expect(first).not.toBe(second);
    for (const channel of ['job:report-progress', 'job:settle'] as const)
      expect(w.sentUnder(channel), channel).toEqual([first, second]);
    expect(w.sentUnder('mark:commit')).toEqual([first, first, second, second]);
  });
});

// Each is read here and run as the worker driver runs it, over a stand-in that
// keeps the answers: what the held job says on the wire is what the case
// states. The other cases are the suite's alone.
describe('job.claim — a job of each kind is done as its case states', () => {
  it.each(['lifecycle', 'resource-job', 'text-job'] as const)(
    '%s',
    async (name) => {
      const { reply, does, says } = doneInCase(name);
      w.offerReply(asSchema('JobClaimedResult', reply).response);
      const { latest } = reading(w);
      await turn();
      const job = latest();

      for (const { operation, given } of does) {
        const { instrument: stated } = given;
        const instrument = Array.isArray(stated)
          ? stated.map((each) => asSchema('Instrument', each))
          : undefined;
        switch (operation) {
          case 'progress':
            await job.progress(asSchema('JobProgress', given));
            break;
          case 'checkpoint': {
            const { completedUnits, unitCursors } = asSchema(
              'JobCheckpointCommand',
              {
                jobId: job.jobId,
                attempt: job.attempt,
                ...given,
              },
            );
            await job.checkpoint({
              completedUnits,
              ...(unitCursors === undefined ? {} : { unitCursors }),
            });
            break;
          }
          case 'complete':
            if (job.jobType === 'mark')
              await job.complete(
                asSchema('MarkJobResult', given['result']),
                instrument,
              );
            else
              await job.complete(
                asSchema('YieldJobResult', given['result']),
                instrument,
              );
            break;
          case 'fail': {
            const { error, failureClass } = asSchema('FailedJobSettleCommand', {
              jobId: job.jobId,
              attempt: job.attempt,
              outcome: 'failed',
              ...given,
            });
            await job.fail(
              error,
              failureClass === undefined ? {} : { failureClass },
              instrument,
            );
            break;
          }
          default:
            throw new Error(`${name} has its worker ${operation} the job`);
        }
      }

      expect(says.length, 'it says how its job goes and ends').toBeGreaterThan(
        1,
      );
      expect(w.said()).toEqual(says);
    },
  );
});
