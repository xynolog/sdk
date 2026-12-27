/**
 * `job.claim` — a worker's claims and the jobs it comes to hold.
 *
 * The rules are protocol/contract/WORKER-CONTRACT.md's, and the worker
 * conformance suite (protocol/conformance/worker) holds them on the wire. These
 * are the same rules against a bus the test answers by hand, where a moment
 * between two frames can be chosen and a transport can be made to fail.
 *
 * The fake is built over a REAL `EventBus`: core's bus is typed per channel,
 * so the fake needs no cast and cannot be fed a payload production would
 * reject. A claim is answered by pushing `job:claimed` / `job:claim-failed`
 * at the correlationId the claim was sent under, and a commit the same way,
 * by hand or by the record the fake plays.
 */

import {
  afterAll,
  afterEach,
  beforeAll,
  describe,
  it,
  expect,
  expectTypeOf,
  beforeEach,
  vi,
  inject,
} from 'vitest';
import { BehaviorSubject, map } from 'rxjs';
import {
  ROOT_CONTEXT,
  context,
  propagation,
  trace as otelTrace,
} from '@opentelemetry/api';
import { AsyncLocalStorageContextManager } from '@opentelemetry/context-async-hooks';
import { W3CTraceContextPropagator } from '@opentelemetry/core';
import { getActiveTraceparent, withTraceparent } from '@xynolog/observability';
import type {
  Annotation,
  BusPrimitive,
  components,
  ClaimOptions,
  ClaimRefusal,
  HeldJobRecord,
  HeldJobStall,
  Instrument,
  TraceCarrier,
} from '@xynolog/core';
import {
  BusRequestError,
  ERRORS_KEPT_FOR_FIRST_READER_COUNT,
  EventBus,
  RETRY_RULES,
  Refused,
  TransportError,
  type BusRequestErrorCode,
  type Envelope,
  type ConnectionState,
  type EventMap,
  type TransportErrorCode,
  annotationId,
  jobId as makeJobId,
  userId,
  resourceId,
  DEFAULT_CLIENT_TIMING,
  Bus,
  faultOf,
  isObject,
  membersOf,
  replyChannelsFor,
  said,
  sendingTrace,
} from '@xynolog/core';
import {
  ClaimsObservable,
  willRetryAfter,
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
import { heldInCases } from './fixtures/worker-cases';
import * as protocolData from '@xynolog/protocol-data';

const surface = protocolData.clientSurface(inject('protocol'));
const retryCases = protocolData.jobsRetryCases(inject('protocol'));
const errorCodes = protocolData.errorsCodes(inject('protocol'));

/** The job a `job:claimed` reply carries: running, under the claimant. */
type ClaimedJob = EventMap['job:claimed']['response'];
/**
 * What becomes of one sending of a commit: the record acknowledges it, answers
 * what cannot be read as an acknowledgement, says nothing, or refuses it with
 * the failure given; or the emit fails with the error given.
 */
type CommitAnswer =
  | 'acknowledged'
  | 'unreadable'
  | 'unanswered'
  | EventMap['mark:commit-failed']
  | BusRequestError
  | TransportError;

/** What the gateway says while nobody who records annotations is connected. */
const NOBODY_CONNECTED: EventMap['mark:commit-failed'] = {
  message: 'nobody answers mark:commit',
  code: 'peer-unavailable',
};

/** An annotation as a worker hands one to a commit: already made, with its id. */
const annotation = (id: string): Annotation => ({
  '@context': 'http://www.w3.org/ns/anno.jsonld',
  type: 'Annotation',
  id: annotationId(id),
  motivation: 'highlighting',
  target: {
    source: resourceId('res-1'),
    selector: { type: 'TextQuoteSelector', exact: `the words of ${id}` },
  },
  created: '2026-01-01T00:00:00.000Z',
});

/** A highlighting job's params, as the caller sent them. */
const HIGHLIGHTING = { motivation: 'highlighting' };

/** The params of a yield job that yields a resource: what it makes, and from `context`. */
const generation = (context: unknown): Record<string, unknown> => ({
  yields: 'resource',
  title: 'A summary',
  storageUri: 'file://summary.md',
  context,
});

/** A running job as the dispatcher returns one from a claim, its metadata overridden by `metadata`. */
function runningJob(
  id: string,
  metadata: Partial<ClaimedJob['metadata']> = {},
  params: Record<string, unknown> = HIGHLIGHTING,
): ClaimedJob {
  return {
    status: 'running',
    metadata: {
      id: makeJobId(id),
      type: 'mark',
      userId: userId('did:web:kb.example:users:u'),
      created: '2026-01-01T00:00:00.000Z',
      revision: 2,
      retryCount: 0,
      maxRetries: 1,
      ...metadata,
    },
    params: { resourceId: resourceId('res-1'), ...params },
    startedAt: '2026-01-01T00:00:01.000Z',
    progress: {},
  };
}

function fakeBus(initialState: ConnectionState = 'open') {
  // A correlated union, so `channel` narrows `payload` at every read site.
  // `trace` is the W3C `traceparent` of the span the emit was made in, when it was made in one.
  type Emitted = {
    [K in keyof EventMap]: {
      channel: K;
      payload: EventMap[K];
      envelope: Envelope | undefined;
      trace: string | undefined;
    };
  }[keyof EventMap];
  const emits: Emitted[] = [];
  const eventBus = new EventBus();
  const state$ = new BehaviorSubject<ConnectionState>(initialState);
  /** Channels whose emit fails, as a transport that could not reach the gateway fails one. */
  const failing = new Set<keyof EventMap>();
  /** Channels this bus says its stream does not name. */
  const unnamed = new Set<keyof EventMap>();
  /**
   * The record, as a case has it played: what becomes of each commit sent, in
   * order, and of every one after those. It answers on the next tick, at the
   * request's correlation id. As it starts it answers none, and a case answers
   * by hand.
   */
  const record: { next: CommitAnswer[]; otherwise: CommitAnswer } = {
    next: [],
    otherwise: 'unanswered',
  };

  const bus: BusPrimitive = {
    stream: <K extends keyof EventMap>(channel: K) =>
      eventBus.frames(channel).pipe(map((frame) => frame.payload)),
    // As a transport delivers a frame: in the trace it was sent under, which
    // the frame states; a frame pushed in no trace was sent under none.
    frames: <K extends keyof EventMap>(channel: K) =>
      eventBus.frames(channel).pipe(
        map((frame) => {
          const sentUnder = getActiveTraceparent();
          return sentUnder === undefined
            ? frame
            : { ...frame, trace: sentUnder };
        }),
      ),
    isSubscribed: (channel) => !unnamed.has(channel),
    trackReply: () => () => {},
    subscribeToResource: () => () => {},
    state$,
    emit: vi.fn(
      async <K extends keyof EventMap>(
        channel: K,
        payload: EventMap[K],
        envelope?: Envelope,
        _signal?: AbortSignal,
        held?: TraceCarrier,
      ) => {
        // The pair is this call's own two arguments; the assertion is what buys
        // narrowing at every read site. It is sent in the trace a transport
        // sends it in.
        const emitted = {
          channel,
          payload,
          envelope,
          trace: sendingTrace(held)?.traceparent,
        } as Emitted;
        emits.push(emitted);
        if (failing.has(channel))
          throw new Error(`the gateway did not take ${channel}`);
        const correlationId = envelope?.correlationId;
        if (emitted.channel === 'mark:commit') {
          const ids = emitted.payload.annotations.map(
            (committed) => committed.id,
          );
          const answer = record.next.shift() ?? record.otherwise;
          if (answer instanceof Error) throw answer;
          queueMicrotask(() => {
            if (answer === 'unanswered') return;
            if (answer === 'acknowledged' || answer === 'unreadable')
              eventBus.emit(
                'mark:commit-ok',
                {
                  response: {
                    // Fewer than none is no count.
                    persisted: answer === 'acknowledged' ? ids.length : -1,
                    annotationIds: ids,
                  },
                },
                { correlationId },
              );
            else eventBus.emit('mark:commit-failed', answer, { correlationId });
          });
        }
        return undefined;
      },
    ),
  };

  const claims = () => emits.filter((e) => e.channel === 'job:claim');
  const cid = (i: number) => claims()[i]!.envelope?.correlationId;
  const commits = () =>
    emits.flatMap((e) => (e.channel === 'mark:commit' ? [e] : []));

  return {
    bus,
    state$,
    failing,
    unnamed,
    record,
    pushEvent: <K extends keyof EventMap>(
      channel: K,
      payload: EventMap[K],
      correlationId?: string,
    ) => eventBus.emit(channel, payload, { correlationId }),
    /** A frame on `channel` its transport refused, its payload no object, in its place. */
    pushRefused: (channel: keyof EventMap) =>
      eventBus.emit(
        channel,
        new Refused({
          channel,
          member: 'payload',
          reason: 'malformed',
          payload: 'j',
        }),
      ),
    /** Every `job:claim` emitted so far, in order. */
    claims,
    claimAt: (i: number): EventMap['job:claim'] => {
      const e = claims()[i];
      if (!e)
        throw new Error(
          `no job:claim at index ${i} (${claims().length} emitted)`,
        );
      return e.payload as EventMap['job:claim'];
    },
    claimCidAt: cid,
    /** The trace claim `i` was made in: undefined for one made in none. */
    claimTraceAt: (i: number): string | undefined => {
      const e = claims()[i];
      if (!e)
        throw new Error(
          `no job:claim at index ${i} (${claims().length} emitted)`,
        );
      return e.trace;
    },
    /** Every `mark:commit` sent so far, in order. */
    commits,
    /** Everything said that is not a request: the lifecycle, in order. */
    said: () =>
      emits.filter(
        (e) => e.channel !== 'job:claim' && e.channel !== 'mark:commit',
      ),
    /** Everything sent but the claims, in order: each message's channel, and what it says it was done with, `none` where it says nothing. */
    doneWith: () =>
      emits.flatMap(({ channel, payload }) =>
        channel === 'job:claim'
          ? []
          : [
              [
                channel,
                isObject(payload) && 'instrument' in payload
                  ? payload.instrument
                  : 'none',
              ],
            ],
      ),
    /** Answer claim `i` with a running job. */
    grant: (
      i: number,
      id: string,
      metadata: Partial<ClaimedJob['metadata']> = {},
      params: Record<string, unknown> = HIGHLIGHTING,
    ) =>
      eventBus.emit(
        'job:claimed',
        { response: runningJob(id, metadata, params) },
        { correlationId: cid(i) },
      ),
    /** Answer claim `i` with the dispatcher's decline: nothing pending. */
    decline: (i: number) =>
      eventBus.emit(
        'job:claim-failed',
        {
          message: 'No pending job of the requested types',
          code: 'none-pending',
        },
        { correlationId: cid(i) },
      ),
    /** Answer claim `i` with a refusal carrying `code` (or none). */
    refuse: (
      i: number,
      code?: EventMap['job:claim-failed']['code'],
      message = 'refused',
    ) =>
      eventBus.emit(
        'job:claim-failed',
        code ? { message, code } : { message },
        { correlationId: cid(i) },
      ),
    /**
     * Answer claim `i` with a `job:claimed` that is not a claimed job. The
     * channel's type forbids exactly this, which is the point of the case, so
     * this is the one place a reply is asserted to be what it is not.
     */
    grantMalformed: (i: number, response: unknown) =>
      eventBus.emit(
        'job:claimed',
        { response: response as ClaimedJob },
        { correlationId: cid(i) },
      ),
  };
}

const tick = () => new Promise((r) => setTimeout(r, 0));
const after = (ms: number) => new Promise((r) => setTimeout(r, ms));

type JobFilter = EventMap['job:claim']['accepts'][number];
type Motivation = Extract<
  JobFilter,
  { jobType: 'mark' }
>['params']['motivation'];
const YIELD: JobFilter = {
  jobType: 'yield',
  params: { yields: 'resource' },
};
/** The params of a yield job that yields the anchored text of a PDF, which are its filter's too. */
const A_TEXT = {
  yields: 'anchored-text',
  mediaType: 'application/pdf',
} as const;
const mark = (motivation: Motivation): JobFilter => ({
  jobType: 'mark',
  params: { motivation },
});
/** A worker that takes every job: one filter for each. */
const EVERYTHING: JobFilter[] = [
  YIELD,
  { jobType: 'yield', params: A_TEXT },
  mark('highlighting'),
  mark('commenting'),
  mark('assessing'),
  mark('linking'),
  mark('tagging'),
];

/** An announcement: the job description less its input, as the dispatcher sends one. */
const queued = (
  what: 'yield' | Motivation,
  jobId = 'j',
): EventMap['job:queued'] => {
  const about = {
    jobId: makeJobId(jobId),
    resourceId: resourceId('r1'),
    userId: userId('did:u1'),
  };
  return what === 'yield'
    ? {
        ...about,
        jobType: 'yield',
        params: {
          yields: 'resource',
          title: 'Ouranos',
          storageUri: 'file://generated/ouranos.md',
        },
      }
    : {
        ...about,
        jobType: 'mark',
        params:
          what === 'tagging'
            ? { motivation: what, schemaId: 'irac', categories: ['Issue'] }
            : what === 'linking'
              ? { motivation: what, entityTypes: ['Person'] }
              : { motivation: what },
      };
};

/** Read a worker's claims, keeping what it comes to hold and what it is told beside that. */
function reading(
  h: ReturnType<typeof fakeBus>,
  options: Partial<ClaimOptions> = {},
) {
  const claims = new ClaimsObservable(
    h.bus,
    new Bus(h.bus, DEFAULT_CLIENT_TIMING),
    {
      accepts: EVERYTHING,
      ...options,
    },
  );
  const held: HeldJob[] = [];
  const refusals: ClaimRefusal[] = [];
  const stalls: HeldJobStall[] = [];
  const ended = { claims: false, refused: false, stalled: false };
  let failure: unknown;
  claims.refused$.subscribe({
    next: (r) => refusals.push(r),
    complete: () => {
      ended.refused = true;
    },
  });
  claims.stalled$.subscribe({
    next: (s) => stalls.push(s),
    complete: () => {
      ended.stalled = true;
    },
  });
  const subscription = claims.subscribe({
    next: (job) => held.push(job),
    error: (e) => {
      failure = e;
    },
    complete: () => {
      ended.claims = true;
    },
  });
  return {
    claims,
    held,
    refusals,
    stalls,
    ended,
    subscription,
    failure: () => failure,
  };
}

/** Complete a held `mark` job that found nothing. A completion is its verb's, so the verb is narrowed first. */
function finish(job: HeldJob): Promise<void> {
  if (job.jobType !== 'mark') throw new Error(`${job.jobId} is not a mark job`);
  return job.complete({ found: 0, persisted: 0 });
}

/** What `commit` comes to: nothing once it is established, and what it rejects with when it is not. */
const outcomeOf = (commit: Promise<void>): Promise<unknown> =>
  commit.then(
    () => undefined,
    (error: unknown) => error,
  );

/** Commit one annotation for `job`, and say what that comes to. */
const committing = (job: HeldJob, signal?: AbortSignal): Promise<unknown> =>
  outcomeOf(
    job.commit(resourceId('res-1'), [annotation('ann-1')], undefined, signal),
  );

/** A commit's wait to be sent again, for a case on the machine's own clock. */
const AGAIN_SOON = { markCommitAgainMs: 1 };

/** Read, and be granted the first claim: the worker holds `id`. */
async function holding(
  h: ReturnType<typeof fakeBus>,
  id = 'j1',
  metadata: Partial<ClaimedJob['metadata']> = {},
  params: Record<string, unknown> = HIGHLIGHTING,
  options: Partial<ClaimOptions> = {},
) {
  const r = reading(h, options);
  h.grant(0, id, metadata, params);
  await tick();
  const job = r.held[0];
  if (!job) throw new Error('the worker holds nothing');
  return { ...r, job };
}

const isClaimedReply = (value: unknown): value is EventMap['job:claimed'] =>
  faultOf('JobClaimedResult', value) === undefined;

describe('job.claim — a worker claims when it becomes idle, and at no other time', () => {
  let h: ReturnType<typeof fakeBus>;

  beforeEach(() => {
    h = fakeBus();
  });

  it('claims nothing until its claims are read', () => {
    new ClaimsObservable(h.bus, new Bus(h.bus, DEFAULT_CLIENT_TIMING), {
      accepts: [YIELD],
    });
    expect(h.claims()).toHaveLength(0);
  });

  it('claims once read, with no announcement, carrying what it accepts', () => {
    const r = reading(h, { accepts: [YIELD] });

    expect(h.claims()).toHaveLength(1);
    expect(h.claimAt(0)).toEqual({ accepts: [YIELD] });
    expect(typeof h.claimCidAt(0)).toBe('string');

    r.subscription.unsubscribe();
  });

  it('waits for the stream to open before the first claim', () => {
    const closed = fakeBus('connecting');
    const r = reading(closed);
    expect(
      closed.claims(),
      'a claim on a closed stream would only be refused here',
    ).toHaveLength(0);

    closed.state$.next('open');
    expect(closed.claims()).toHaveLength(1);

    r.subscription.unsubscribe();
  });

  it('claims again as soon as a job is completed, with no timer and no announcement', async () => {
    const r = await holding(h);
    expect(h.claims()).toHaveLength(1);

    await finish(r.job);
    expect(h.claims()).toHaveLength(2);

    h.grant(1, 'j2');
    await tick();
    expect(r.held.map((job) => job.jobId)).toEqual(['j1', 'j2']);

    r.subscription.unsubscribe();
  });

  it('claims again as soon as a job is failed, and as soon as one is cancelled', async () => {
    const r = await holding(h);
    await r.job.fail('kaboom');
    expect(h.claims()).toHaveLength(2);

    h.grant(1, 'j2');
    await tick();
    await r.held[1]!.cancel();
    expect(h.claims()).toHaveLength(3);

    r.subscription.unsubscribe();
  });

  it('a matching job:queued while it holds nothing claims; one that matches no filter does not', async () => {
    const r = reading(h, { accepts: [mark('tagging')] });
    h.decline(0);
    await tick();

    h.pushEvent('job:queued', queued('yield'));
    expect(
      h.claims(),
      'no round trip for a job type this worker does not take',
    ).toHaveLength(1);
    h.pushEvent('job:queued', queued('highlighting'));
    expect(h.claims(), 'nor for a mark job of another motivation').toHaveLength(
      1,
    );

    h.pushEvent('job:queued', queued('tagging'));
    expect(h.claims()).toHaveLength(2);
    expect(h.claimAt(1).accepts).toEqual([mark('tagging')]);

    r.subscription.unsubscribe();
  });

  it('a job:queued while a job is held is ignored; the settle claims', async () => {
    const r = await holding(h);

    h.pushEvent('job:queued', queued('yield', 'j2'));
    expect(h.claims(), 'no claim while holding a job').toHaveLength(1);

    await finish(r.job);
    expect(
      h.claims(),
      'the settle asks; the announcement needed no memory',
    ).toHaveLength(2);

    r.subscription.unsubscribe();
  });

  it('a job:queued during a claim in flight earns exactly one more claim', async () => {
    const r = reading(h);
    expect(h.claims()).toHaveLength(1);

    // Two announcements land while claim 0 is in flight: one bit, not a counter.
    h.pushEvent('job:queued', queued('yield', 'a'));
    h.pushEvent('job:queued', queued('yield', 'b'));
    expect(h.claims()).toHaveLength(1);

    h.decline(0);
    await tick();
    expect(h.claims(), 'exactly one more').toHaveLength(2);

    h.decline(1);
    await tick();
    expect(h.claims(), 'then nothing until the next idle moment').toHaveLength(
      2,
    );

    r.subscription.unsubscribe();
  });

  it('a job:queued its transport refused wakes the worker as a matching one would, since no filter can be compared with it', async () => {
    const r = reading(h, { accepts: [mark('tagging')] });
    expect(h.claims()).toHaveLength(1);

    h.pushRefused('job:queued');
    expect(h.claims(), 'a claim is in flight: one more is owed').toHaveLength(
      1,
    );
    h.decline(0);
    await tick();
    expect(h.claims(), 'exactly one more').toHaveLength(2);
    h.decline(1);
    await tick();
    expect(h.claims()).toHaveLength(2);

    h.pushRefused('job:queued');
    expect(h.claims(), 'holding nothing: a claim').toHaveLength(3);
    h.grant(2, 'j1');
    await tick();

    h.pushRefused('job:queued');
    expect(h.claims(), 'holding a job: nothing').toHaveLength(3);

    r.subscription.unsubscribe();
  });

  it('none-pending is not a fault: nothing is reported, and nothing is held', async () => {
    const r = reading(h);
    h.decline(0);
    await tick();

    expect(r.refusals, 'an empty queue is not a fault').toEqual([]);
    expect(r.held).toEqual([]);
    expect(h.claims()).toHaveLength(1);

    r.subscription.unsubscribe();
  });

  it('claims on every edge into open: the stream opened again', async () => {
    const r = reading(h);
    h.decline(0);
    await tick();

    h.state$.next('reconnecting');
    expect(h.claims(), 'losing the stream claims nothing').toHaveLength(1);
    h.state$.next('open');
    expect(
      h.claims(),
      'regaining it asks: whatever was queued in the gap is claimable now',
    ).toHaveLength(2);

    h.state$.next('open');
    expect(h.claims(), 'open to open is not an edge').toHaveLength(2);

    r.subscription.unsubscribe();
  });

  it('an unauthorized claim is reported as such; the worker holds nothing and does not ask again by itself', async () => {
    const r = reading(h);
    h.refuse(
      0,
      'unauthorized',
      'job:claim refused: the caller is not a worker for this knowledge base',
    );
    await tick();

    expect(r.refusals).toEqual([
      {
        code: 'bus.unauthorized',
        message:
          'job:claim refused: the caller is not a worker for this knowledge base',
      },
    ]);
    expect(r.held).toEqual([]);
    expect(h.claims()).toHaveLength(1);

    r.subscription.unsubscribe();
  });

  it('a refusal with no code is reported as bus.rejected', async () => {
    const r = reading(h);
    h.refuse(
      0,
      undefined,
      'job:claim: job j9 names no resource to record its assignment under',
    );
    await tick();

    expect(r.refusals).toEqual([
      {
        code: 'bus.rejected',
        message:
          'job:claim: job j9 names no resource to record its assignment under',
      },
    ]);

    r.subscription.unsubscribe();
  });

  // WORKER-CONTRACT C9. A worker must not run what it cannot read, and must
  // not stop claiming because of it. A reply with a fault as its schema's
  // (a member it lacks, or a job type no verb has) is refused by the request
  // it answers, naming the member.
  const whole = runningJob('j1');
  const lacking = (way: string) =>
    `a payload on job:claimed is not that channel's: ${said({ member: way, reason: 'lacks' })}`;
  const malformed = (way: string) =>
    `a payload on job:claimed is not that channel's: ${said({ member: way, reason: 'malformed' })}`;
  it.each([
    ['nothing', undefined, lacking('response')],
    [
      'no metadata',
      { ...whole, metadata: undefined },
      lacking('response.metadata'),
    ],
    [
      'no job id',
      { ...whole, metadata: { ...whole.metadata, id: undefined } },
      lacking('response.metadata.id'),
    ],
    [
      'no job type',
      { ...whole, metadata: { ...whole.metadata, type: undefined } },
      lacking('response.metadata.type'),
    ],
    [
      'a job type that is no verb',
      { ...whole, metadata: { ...whole.metadata, type: 'weave' } },
      malformed('response.metadata.type'),
    ],
    [
      'no parameters',
      { ...whole, params: undefined },
      lacking('response.params'),
    ],
  ])(
    'a reply that names no job (%s) is refused here, never held, and the next announcement claims',
    async (_what, response, message) => {
      const r = reading(h);
      h.grantMalformed(0, response);
      await tick();

      expect(
        r.refusals,
        "reported, as a failure of this worker's own and under no bus code",
      ).toEqual([{ code: null, message }]);
      expect(r.held, 'never held, so never run').toEqual([]);

      h.pushEvent('job:queued', queued('yield'));
      await tick();
      expect(
        h.claims(),
        'the worker is not left with a claim in flight',
      ).toHaveLength(2);

      r.subscription.unsubscribe();
    },
  );

  // WORKER-CONTRACT C10. The table's wait is ten seconds; a caller that must
  // not wait it out states its own, as the transport's callers do.
  it('a claim nobody answers is given up after jobClaimTimeoutMs, reported, and the next announcement claims', async () => {
    const r = reading(h, { jobClaimTimeoutMs: 20 });

    await after(80);
    expect(r.refusals.map((refusal) => refusal.code)).toEqual(['bus.timeout']);

    h.pushEvent('job:queued', queued('yield'));
    await tick();
    expect(h.claims()).toHaveLength(2);

    r.subscription.unsubscribe();
  });

  it("JOB_CLAIM_CHANNELS is what a worker's stream names for its claims", () => {
    expect([...JOB_CLAIM_CHANNELS].sort()).toEqual([
      'job:cancel-requested',
      'job:claim-failed',
      'job:claimed',
      'job:queued',
    ]);
  });

  it.each([
    'job:queued',
    'job:cancel-requested',
    'job:claimed',
    'job:claim-failed',
  ] as const)(
    "a stream that does not name %s cannot carry a worker's claims, and reading them fails at once",
    (channel) => {
      // A worker on such a stream would claim once and never be woken, or
      // never hear a cancellation, with nothing thrown and nothing logged.
      h.unnamed.add(channel);
      const r = reading(h);

      expect(r.failure()).toMatchObject({ code: 'bus.unsubscribed' });
      expect(String(r.failure())).toContain(channel);
      expect(h.claims()).toHaveLength(0);
    },
  );

  it('its claims are read once: a second reader is refused, and the first is not disturbed', async () => {
    const r = reading(h);
    let second: unknown;
    r.claims.subscribe({
      error: (e) => {
        second = e;
      },
    });

    expect(String(second)).toContain('read once');
    expect(h.claims(), 'one worker, one claim').toHaveLength(1);

    h.grant(0, 'j1');
    await tick();
    expect(r.held.map((job) => job.jobId)).toEqual(['j1']);

    r.subscription.unsubscribe();
  });

  it('stopping ends the claiming: a later announcement, or the stream opening again, asks nothing', async () => {
    const r = reading(h);
    h.decline(0);
    await tick();

    await r.claims.stop();
    h.pushEvent('job:queued', queued('yield'));
    h.state$.next('reconnecting');
    h.state$.next('open');

    expect(h.claims()).toHaveLength(1);
    expect(r.ended, 'everything it was read by is told it has ended').toEqual({
      claims: true,
      refused: true,
      stalled: true,
    });
  });

  it('a claim answered after the worker stopped is failed, and not left held by nobody', async () => {
    // The job is this worker's at the dispatcher from the moment the claim is
    // granted, whether or not anybody here is left to run it.
    const r = reading(h);
    await r.claims.stop();

    h.grant(0, 'j1');
    await tick();

    expect(r.held).toEqual([]);
    expect(
      h.said().map(({ channel, payload }) => ({ channel, payload })),
    ).toEqual([
      {
        channel: 'job:fail',
        payload: {
          resourceId: 'res-1',
          jobId: 'j1',
          jobType: 'mark',
          attempt: 1,
          error: 'The worker stopped while it held the job',
          willRetry: true,
        },
      },
    ]);
  });

  it('a reader that stops reading stops the claiming', async () => {
    const r = reading(h);
    h.decline(0);
    await tick();

    r.subscription.unsubscribe();
    h.pushEvent('job:queued', queued('yield'));

    expect(h.claims()).toHaveLength(1);
    expect(r.ended.refused && r.ended.stalled).toBe(true);
  });
});

describe('job.claim — the held job', () => {
  let h: ReturnType<typeof fakeBus>;

  beforeEach(() => {
    h = fakeBus();
  });

  it('is the claimed record: its id, its type, its parameters whole, its budget, and no checkpoint on a first attempt', async () => {
    const { job, subscription } = await holding(
      h,
      'j1',
      { retryCount: 1, maxRetries: 3 },
      { motivation: 'highlighting', instructions: 'the claims' },
    );

    expect(job).toMatchObject({
      jobId: 'j1',
      jobType: 'mark',
      resourceId: 'res-1',
      params: {
        resourceId: 'res-1',
        motivation: 'highlighting',
        instructions: 'the claims',
      },
      completedUnits: [],
      unitCursors: {},
      retryCount: 1,
      maxRetries: 3,
      attempt: 2,
      annotationId: undefined,
      settled: false,
    });
    expect(job.record).toEqual({
      jobId: 'j1',
      jobType: 'mark',
      resourceId: 'res-1',
      params: {
        resourceId: 'res-1',
        motivation: 'highlighting',
        instructions: 'the claims',
      },
      completedUnits: [],
      unitCursors: {},
      retryCount: 1,
      maxRetries: 3,
    });
    expect(job.cancelled.aborted).toBe(false);

    subscription.unsubscribe();
  });

  // A held job holds its `HeldJobRecord`, read from what a `job:claimed` reply
  // carries (`JobRunning`), and each of the record's members is one of its
  // own. A member cannot be typed wider here than the spec types it there: a
  // job's type is a `JobType` and not text to be recognised again, and its
  // params are the claim's params.
  it('each field has the type of the field it is read from', () => {
    expectTypeOf<HeldJob['record']>().toEqualTypeOf<HeldJobRecord>();
    expectTypeOf<HeldJob['jobId']>().toEqualTypeOf<
      ClaimedJob['metadata']['id']
    >();
    expectTypeOf<HeldJob['jobType']>().toEqualTypeOf<
      ClaimedJob['metadata']['type']
    >();
    expectTypeOf<HeldJob['resourceId']>().toEqualTypeOf<
      ClaimedJob['params']['resourceId']
    >();
    expectTypeOf<HeldJob['params']>().toEqualTypeOf<ClaimedJob['params']>();
    expectTypeOf<HeldJob['retryCount']>().toEqualTypeOf<
      ClaimedJob['metadata']['retryCount']
    >();
    expectTypeOf<HeldJob['maxRetries']>().toEqualTypeOf<
      ClaimedJob['metadata']['maxRetries']
    >();
    expectTypeOf<HeldJob['completedUnits']>().toEqualTypeOf<
      NonNullable<ClaimedJob['metadata']['completedUnits']>
    >();
    expectTypeOf<HeldJob['unitCursors']>().toEqualTypeOf<
      NonNullable<ClaimedJob['metadata']['unitCursors']>
    >();
  });

  it('carries the checkpoint earlier attempts left, as the record states it', async () => {
    const cursor = {
      next: 12_400,
      size: 560,
      found: 20,
      emitted: 18,
      errors: 0,
    };
    const { job, subscription } = await holding(h, 'j1', {
      completedUnits: ['Person', 'Date'],
      unitCursors: { Place: cursor },
    });

    expect(job.completedUnits).toEqual(['Person', 'Date']);
    expect(job.unitCursors).toEqual({ Place: cursor });

    subscription.unsubscribe();
  });

  it('a yield job focused on an annotation is anchored to it; one focused on a resource is anchored to none', async () => {
    const onAnnotation = await holding(
      h,
      'j1',
      { type: 'yield' },
      generation(annotationContextFor('res-1', 'ann-7')),
    );
    expect(onAnnotation.job.annotationId).toBe(annotationId('ann-7'));
    onAnnotation.subscription.unsubscribe();

    const other = fakeBus();
    const onResource = await holding(
      other,
      'j2',
      { type: 'yield' },
      generation(resourceContextFor('res-1')),
    );
    expect(onResource.job.annotationId).toBeUndefined();
    onResource.subscription.unsubscribe();
  });

  it('describes its job with the params schema of its verb', () => {
    expectTypeOf<HeldMarkJob['description']>().toEqualTypeOf<
      components['schemas']['MarkJobParams']
    >();
    expectTypeOf<HeldYieldJob['description']>().toEqualTypeOf<
      components['schemas']['YieldJobParams']
    >();
  });

  // The surface names the schema a held job's description is, by its verb,
  // and JOB_PARAMS_SCHEMAS is generated from the job's create command: the
  // two say one thing.
  it("describes its job with the schema the surface names for its verb's", () => {
    const heldJob = surface.worker.find(({ handed }) => handed === 'heldJob');
    const description = heldJob?.members.find(
      ({ member }) => member === 'description',
    );

    expect(description?.takes).toEqual(JOB_PARAMS_SCHEMAS);
  });

  it.each(heldInCases)(
    '$name: $jobId is described by the params its reply carries, without what the dispatcher adds, read as its verb reads them (R3)',
    async ({ jobId, reply: stated }) => {
      const reply: unknown = stated;
      if (!isClaimedReply(reply))
        throw new Error(
          `the reply that carries ${jobId} is no \`JobClaimedResult\``,
        );
      const dispatcherAdds = membersOf('JobParams');
      const r = reading(h);
      h.pushEvent('job:claimed', reply, h.claimCidAt(0));
      await tick();
      const job = r.held[0];
      if (!job) throw new Error('the worker holds nothing');

      expect(job.jobId).toBe(jobId);
      expect(job.description).toEqual(
        Object.fromEntries(
          Object.entries(reply.response.params).filter(
            ([name]) => !dispatcherAdds.includes(name),
          ),
        ),
      );
      const fault = faultOf(JOB_PARAMS_SCHEMAS[job.jobType], job.description);
      expect(fault && said(fault)).toBeUndefined();
      r.subscription.unsubscribe();
    },
  );

  // WORKER-CONTRACT R3. Params that are wrong are wrong at every attempt: the
  // job is failed at once, as deterministic, and never handed out.
  it("a job whose params are not its job type's is failed at once, never handed out, and the worker claims again", async () => {
    const r = reading(h);
    const { title: _untitled, ...untitled } = generation(
      resourceContextFor('res-1'),
    );
    // A null where the context allows none is a fault, not an absence.
    const nullSemantics = {
      ...annotationContextFor('res-1', 'ann-7'),
      semanticContext: null,
    };
    h.grant(0, 'job-1', { type: 'yield', maxRetries: 3 }, untitled);
    await tick();
    h.grant(
      1,
      'job-2',
      { retryCount: 1, maxRetries: 3 },
      { motivation: 'highlighting', density: 'many' },
    );
    await tick();
    h.grant(2, 'job-3', { type: 'yield' }, generation(nullSemantics));
    await tick();
    h.grant(3, 'job-4');
    await tick();

    expect(r.held.map((job) => job.jobId)).toEqual(['job-4']);
    expect(h.claims(), 'it goes on claiming after each').toHaveLength(4);
    const failed = (
      jobId: string,
      jobType: 'mark' | 'yield',
      attempt: number,
      error: string,
    ) => ({
      channel: 'job:fail',
      payload: {
        resourceId: 'res-1',
        jobId,
        jobType,
        attempt,
        error,
        failureClass: 'deterministic',
        willRetry: false,
      },
    });
    expect(
      h.said().map(({ channel, payload }) => ({ channel, payload })),
      'no job:start for any',
    ).toEqual([
      failed(
        'job-1',
        'yield',
        1,
        "the params of a `yield` job are not `YieldJobParams`'s: it has no `title`",
      ),
      failed(
        'job-2',
        'mark',
        2,
        "the params of a `mark` job are not `MarkJobParams`'s: its `density` is malformed",
      ),
      failed(
        'job-3',
        'yield',
        1,
        "the params of a `yield` job are not `YieldJobParams`'s: its `context.semanticContext` is malformed",
      ),
    ]);
    expect(r.refusals, 'none is a refusal of the claim').toEqual([]);

    r.subscription.unsubscribe();
  });

  it("a job whose params are not its job type's is settled here even when the gateway does not take its failure", async () => {
    h.failing.add('job:fail');
    const r = reading(h);
    h.grant(0, 'j1', {}, { motivation: 'highlighting', density: 'many' });
    await tick();

    expect(h.said().map(({ channel }) => channel)).toEqual(['job:fail']);
    expect(r.held).toEqual([]);
    expect(h.claims(), 'the worker goes on claiming').toHaveLength(2);

    r.subscription.unsubscribe();
  });

  it("says its whole lifecycle itself: a start, progress and checkpoints, and one completion that is its verb's", async () => {
    const { job, subscription } = await holding(h, 'j1', { retryCount: 1 });
    const cursor = { next: 1200, size: 800, found: 4, emitted: 3, errors: 0 };

    await job.start();
    await job.progress({ percentage: 40 });
    await job.checkpoint({
      completedUnits: ['Person'],
      unitCursors: { Place: cursor },
    });
    h.record.otherwise = 'acknowledged';
    expect(await committing(job)).toBeUndefined();
    if (job.jobType !== 'mark') throw new Error('the record says mark');
    await job.complete({ found: 9, persisted: 7 });

    const identity = {
      resourceId: 'res-1',
      jobId: 'j1',
      jobType: 'mark',
      attempt: 2,
    };
    expect(
      h.said().map(({ channel, payload }) => ({ channel, payload })),
    ).toEqual([
      { channel: 'job:start', payload: identity },
      {
        channel: 'job:report-progress',
        payload: { ...identity, percentage: 40, progress: { percentage: 40 } },
      },
      {
        channel: 'job:checkpoint',
        payload: {
          jobId: 'j1',
          completedUnits: ['Person'],
          unitCursors: { Place: cursor },
        },
      },
      {
        channel: 'job:complete',
        payload: {
          ...identity,
          result: { found: 9, persisted: 7 },
        },
      },
    ]);
    expect(
      h.said().every((e) => e.envelope === undefined),
      "every lifecycle message is global and nobody's reply",
    ).toBe(true);
    expect(job.settled).toBe(true);

    subscription.unsubscribe();
  });

  it('a job anchored to an annotation says so on every message a follower routes by it', async () => {
    const { job, subscription } = await holding(
      h,
      'j1',
      { type: 'yield', maxRetries: 0 },
      generation(annotationContextFor('res-1', 'ann-7')),
    );

    await job.start();
    await job.progress({ percentage: 5 });
    if (job.jobType !== 'yield') throw new Error('the record says yield');
    await job.complete({
      resourceId: resourceId('res-new'),
      resourceName: 'Ouranos',
      truncated: false,
      citations: 2,
      citationsDropped: 1,
    });

    const identity = {
      resourceId: 'res-1',
      jobId: 'j1',
      jobType: 'yield',
      attempt: 1,
      annotationId: 'ann-7',
    };
    expect(h.said().map(({ payload }) => payload)).toEqual([
      // What it yields is said as it starts, and by no message after.
      { ...identity, yields: 'resource' },
      {
        ...identity,
        percentage: 5,
        progress: { percentage: 5, annotationId: 'ann-7' },
      },
      {
        ...identity,
        result: {
          resourceId: 'res-new',
          resourceName: 'Ouranos',
          truncated: false,
          citations: 2,
          citationsDropped: 1,
        },
      },
    ]);

    subscription.unsubscribe();
  });

  it('a job that yields an anchored text says so as it starts, is anchored to no annotation, and completes with what became of the text', async () => {
    const { job, subscription } = await holding(
      h,
      'j1',
      { type: 'yield' },
      A_TEXT,
    );
    expect(job.annotationId).toBeUndefined();
    expect(job.description).toEqual(A_TEXT);

    await job.start();
    await job.progress({ percentage: 40 });
    if (job.jobType !== 'yield') throw new Error('the record says yield');
    await job.complete({ anchoredText: 'added', contentChecksum: 'c0ffee' });

    const identity = {
      resourceId: 'res-1',
      jobId: 'j1',
      jobType: 'yield',
      attempt: 1,
    };
    expect(h.said().map(({ payload }) => payload)).toEqual([
      { ...identity, yields: 'anchored-text' },
      { ...identity, percentage: 40, progress: { percentage: 40 } },
      {
        ...identity,
        result: { anchoredText: 'added', contentChecksum: 'c0ffee' },
      },
    ]);

    subscription.unsubscribe();
  });

  it("job:start is a held job's first message, said once", async () => {
    const { job, subscription } = await holding(h);

    await job.start();
    await expect(job.start()).rejects.toThrow(/first message/);

    const late = fakeBus();
    const other = await holding(late);
    await other.job.progress({ percentage: 1 });
    await expect(other.job.start()).rejects.toThrow(/first message/);
    expect(late.said().map((e) => e.channel)).toEqual(['job:report-progress']);

    subscription.unsubscribe();
    other.subscription.unsubscribe();
  });

  it("a failure says whether it will be retried, from the record's budget and the failure's class", async () => {
    const retried = await holding(h, 'j1', { retryCount: 0, maxRetries: 1 });
    await retried.job.fail('the model timed out', {
      completedUnits: ['Person'],
      unitCursors: {
        Place: { next: 1, size: 2, found: 3, emitted: 3, errors: 0 },
      },
    });
    expect(h.said()[0]).toMatchObject({
      channel: 'job:fail',
      payload: {
        resourceId: 'res-1',
        jobId: 'j1',
        jobType: 'mark',
        attempt: 1,
        error: 'the model timed out',
        willRetry: true,
        completedUnits: ['Person'],
        unitCursors: {
          Place: { next: 1, size: 2, found: 3, emitted: 3, errors: 0 },
        },
      },
    });
    expect(
      h.said()[0]!.payload,
      'a class the worker does not know is not stated',
    ).not.toHaveProperty('failureClass');

    const known = fakeBus();
    const deterministic = await holding(known, 'j2', {
      retryCount: 0,
      maxRetries: 1,
    });
    await deterministic.job.fail('the resource has no text', {
      failureClass: 'deterministic',
    });
    expect(known.said()[0]!.payload).toEqual({
      resourceId: 'res-1',
      jobId: 'j2',
      jobType: 'mark',
      attempt: 1,
      error: 'the resource has no text',
      failureClass: 'deterministic',
      willRetry: false,
    });

    const spentBus = fakeBus();
    const spent = await holding(spentBus, 'j3', {
      retryCount: 1,
      maxRetries: 1,
    });
    await spent.job.fail('the model timed out');
    expect(spentBus.said()[0]!.payload).toMatchObject({
      attempt: 2,
      willRetry: false,
    });

    retried.subscription.unsubscribe();
    deterministic.subscription.unsubscribe();
    spent.subscription.unsubscribe();
  });

  it('a cancel says the units finished, and nothing the command does not name', async () => {
    const { job, subscription } = await holding(h);
    await job.cancel({ completedUnits: ['Person'] });

    expect(
      h.said().map(({ channel, payload }) => ({ channel, payload })),
    ).toEqual([
      {
        channel: 'job:cancel',
        payload: {
          resourceId: 'res-1',
          jobId: 'j1',
          jobType: 'mark',
          completedUnits: ['Person'],
        },
      },
    ]);

    subscription.unsubscribe();
  });

  it('settles once: a second settle is refused and says nothing', async () => {
    const { job, subscription } = await holding(h);
    await finish(job);

    await expect(job.fail('too late')).rejects.toThrow(/already settled/);
    await expect(job.cancel()).rejects.toThrow(/already settled/);
    await expect(finish(job)).rejects.toThrow(/already settled/);
    await expect(job.progress({ percentage: 99 })).rejects.toThrow(
      /already settled/,
    );

    expect(h.said().map((e) => e.channel)).toEqual(['job:complete']);
    expect(h.claims(), 'one settle, one claim after it').toHaveLength(2);

    subscription.unsubscribe();
  });

  it('a settle the gateway did not take still releases the job: the caller is told, and the worker claims', async () => {
    // Otherwise a worker whose completion could not be sent holds the job
    // forever, and claims nothing again.
    const { job, subscription } = await holding(h);
    h.failing.add('job:complete');

    await expect(finish(job)).rejects.toThrow(/did not take job:complete/);

    expect(job.settled).toBe(true);
    expect(h.claims()).toHaveLength(2);

    subscription.unsubscribe();
  });

  it('a cancellation that names the held job is signalled to the work; one that names another job is not', async () => {
    const { job, subscription } = await holding(h);

    h.pushEvent('job:cancel-requested', { jobId: makeJobId('j7') });
    expect(job.cancelled.aborted).toBe(false);

    h.pushEvent('job:cancel-requested', { jobId: makeJobId('j1') });
    expect(job.cancelled.aborted).toBe(true);

    subscription.unsubscribe();
  });

  it('a cancellation that arrives after the job settled signals nothing', async () => {
    const { job, subscription } = await holding(h);
    await finish(job);

    h.pushEvent('job:cancel-requested', { jobId: makeJobId('j1') });
    expect(job.cancelled.aborted).toBe(false);

    subscription.unsubscribe();
  });

  it('a worker that stops while it holds a job fails it, saying so, and leaves it to its retry budget', async () => {
    const { job, claims } = await holding(h, 'j1', {
      retryCount: 0,
      maxRetries: 1,
    });

    await claims.stop();

    expect(job.settled).toBe(true);
    expect(
      h.said().map(({ channel, payload }) => ({ channel, payload })),
    ).toEqual([
      {
        channel: 'job:fail',
        payload: {
          resourceId: 'res-1',
          jobId: 'j1',
          jobType: 'mark',
          attempt: 1,
          error: 'The worker stopped while it held the job',
          willRetry: true,
        },
      },
    ]);
    expect(h.claims(), 'and claims nothing more').toHaveLength(1);
  });

  it('a reader that stops reading while a job is held fails it the same way', async () => {
    const { subscription } = await holding(h);

    subscription.unsubscribe();
    await tick();

    expect(h.said().map((e) => e.channel)).toEqual(['job:fail']);
  });

  it('a worker that stops after settling says nothing more, and stopping twice is one stop', async () => {
    const { job, claims } = await holding(h);
    await finish(job);
    h.decline(1);
    await tick();

    await claims.stop();
    await claims.stop();

    expect(h.said().map((e) => e.channel)).toEqual(['job:complete']);
  });

  it('a stop whose failure the gateway did not take still stops', async () => {
    const { claims } = await holding(h);
    h.failing.add('job:fail');

    await expect(claims.stop()).resolves.toBeUndefined();
  });
});

// WORKER-CONTRACT § Committing annotations (A1, A4, A5), and L10.
describe('job.claim — a held job commits for itself', () => {
  let h: ReturnType<typeof fakeBus>;

  beforeEach(() => {
    h = fakeBus();
  });
  afterEach(() => {
    vi.useRealTimers();
  });

  /** A commit's waits: it has 120 ms in all, and each sending 60 of them. */
  const WAITS = { markCommitTimeoutMs: 60, markCommitAgainMs: 25 };

  /**
   * Hold a job, its commits given `waits`, and then hold the clock: a commit's
   * waits are setTimeout's, and its time is read off `performance`, so from
   * here each ends at the instant it is due, however slowly the machine runs
   * it. The bus's own turns stay real.
   */
  async function holdingInTestTime(waits: Partial<ClaimOptions> = WAITS) {
    const r = await holding(h, 'j1', {}, HIGHLIGHTING, waits);
    vi.useFakeTimers({ toFake: ['setTimeout', 'clearTimeout', 'performance'] });
    return r;
  }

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

  it('sends the batch as a request that cites the job and names the resource it is given, and is established when the record acknowledges it, and not before', async () => {
    const { job, subscription } = await holding(h);
    const batch = [annotation('ann-1'), annotation('ann-2')];

    let established = false;
    // A job commits on more than one resource: here, on one that is not its own.
    const commit = job.commit(resourceId('res-new'), batch).then(() => {
      established = true;
    });

    expect(h.commits().map(({ payload }) => payload)).toEqual([
      { resourceId: 'res-new', annotations: batch, jobId: 'j1' },
    ]);
    expect(
      typeof h.commits()[0]!.envelope?.correlationId,
      'a request, answered at its correlation id',
    ).toBe('string');

    await after(30);
    expect(
      established,
      'the gateway taking the message says nothing of the record',
    ).toBe(false);

    h.pushEvent(
      'mark:commit-ok',
      { response: { persisted: 2, annotationIds: batch.map((a) => a.id) } },
      h.commits()[0]!.envelope?.correlationId,
    );
    await commit;

    expect(established).toBe(true);
    expect(h.commits()).toHaveLength(1);
    expect(h.said(), 'a commit is no lifecycle message').toEqual([]);

    await finish(job);
    subscription.unsubscribe();
  });

  it('a batch of no annotations is no commit: nothing is sent', async () => {
    const { job, subscription } = await holding(h);

    await expect(job.commit(resourceId('res-1'), [])).resolves.toBeUndefined();
    expect(h.commits()).toEqual([]);

    subscription.unsubscribe();
  });

  it("a commit the record refuses fails at once with the record's reason, and is not sent again", async () => {
    const { job, subscription } = await holdingInTestTime();
    h.record.next = [{ message: 'the record could not append' }];
    h.record.otherwise = 'acknowledged';

    const refused = await committing(job);

    expect(refused).toBeInstanceOf(BusRequestError);
    expect(refused).toMatchObject({
      code: 'bus.rejected',
      message: 'the record could not append',
    });
    await vi.advanceTimersByTimeAsync(200);
    expect(h.commits(), 'the record has answered').toHaveLength(1);

    await job.fail('the record could not append');
    expect(h.said().map(({ payload }) => payload)).toEqual([
      {
        resourceId: 'res-1',
        jobId: 'j1',
        jobType: 'mark',
        attempt: 1,
        error: 'the record could not append',
        willRetry: true,
      },
    ]);

    subscription.unsubscribe();
  });

  it('a commit nobody answers is sent again as its wait ends, the same batch, as a request of its own', async () => {
    const { job, subscription } = await holdingInTestTime();
    h.record.next = ['unanswered'];
    h.record.otherwise = 'acknowledged';
    const batch = [annotation('ann-1'), annotation('ann-2')];

    const commit = outcomeOf(job.commit(resourceId('res-new'), batch));
    await vi.advanceTimersByTimeAsync(59);
    expect(h.commits()).toHaveLength(1);
    await vi.advanceTimersByTimeAsync(1);

    expect(await commit).toBeUndefined();
    const sent = { resourceId: 'res-new', annotations: batch, jobId: 'j1' };
    expect(h.commits().map(({ payload }) => payload)).toEqual([sent, sent]);
    const [first, second] = h
      .commits()
      .map(({ envelope }) => envelope?.correlationId);
    expect(typeof second).toBe('string');
    expect(second).not.toBe(first);

    subscription.unsubscribe();
  });

  it('a commit nobody ever answers is sent twice, and fails as its second sending did', async () => {
    const { job, subscription } = await holdingInTestTime();

    const commit = committing(job);
    const watched = watching(commit);
    await vi.advanceTimersByTimeAsync(119);
    expect(watched.over).toBe(false);
    await vi.advanceTimersByTimeAsync(1);
    expect(watched.over, 'at 120 ms').toBe(true);

    const failed = await commit;
    expect(failed).toBeInstanceOf(BusRequestError);
    expect(failed).toMatchObject({
      code: 'bus.timeout',
      message: 'Bus request timed out after 60ms on mark:commit-ok',
      details: {
        channel: 'mark:commit',
        correlationId: h.commits()[1]!.envelope?.correlationId,
      },
    });
    expect(vi.getTimerCount(), 'nothing of it is left waiting').toBe(0);
    await vi.advanceTimersByTimeAsync(200);
    expect(h.commits()).toHaveLength(2);

    subscription.unsubscribe();
  });

  it("an answer that comes after its own sending's time counts for nothing", async () => {
    const { job, subscription } = await holdingInTestTime();

    const commit = committing(job);
    await vi.advanceTimersByTimeAsync(60);
    expect(h.commits()).toHaveLength(2);
    h.pushEvent(
      'mark:commit-ok',
      { response: { persisted: 1, annotationIds: [annotationId('ann-1')] } },
      h.commits()[0]!.envelope?.correlationId,
    );
    await vi.advanceTimersByTimeAsync(60);

    expect(await commit).toMatchObject({ code: 'bus.timeout' });

    subscription.unsubscribe();
  });

  it('a commit answered with what cannot be read is sent again, markCommitAgainMs after', async () => {
    const { job, subscription } = await holdingInTestTime();
    h.record.next = ['unreadable'];
    h.record.otherwise = 'acknowledged';

    const commit = committing(job);
    await vi.advanceTimersByTimeAsync(24);
    expect(h.commits()).toHaveLength(1);
    await vi.advanceTimersByTimeAsync(1);

    expect(await commit).toBeUndefined();
    expect(h.commits()).toHaveLength(2);

    subscription.unsubscribe();
  });

  it('a commit answered with what cannot be read a second time fails as `error`, and is not sent again', async () => {
    const { job, subscription } = await holdingInTestTime();
    h.record.next = ['unreadable', 'unreadable'];
    h.record.otherwise = 'acknowledged';

    const commit = committing(job);
    await vi.advanceTimersByTimeAsync(25);

    const failed = await commit;
    expect(failed).toBeInstanceOf(TransportError);
    expect(failed).toMatchObject({
      code: 'error',
      details: { correlationId: h.commits()[1]!.envelope?.correlationId },
    });
    await vi.advanceTimersByTimeAsync(200);
    expect(h.commits()).toHaveLength(2);

    subscription.unsubscribe();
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
      const { job, subscription } = await holdingInTestTime();
      h.record.next = [failure];
      h.record.otherwise = 'acknowledged';

      const commit = committing(job);
      await vi.advanceTimersByTimeAsync(200);

      const again = code === 'error' || RETRY_RULES.follow.retryable({ code });
      expect(await commit).toBe(again ? undefined : failure);
      expect(h.commits()).toHaveLength(again ? 2 : 1);

      subscription.unsubscribe();
    },
  );

  it('a failure that carries no code is thrown as it is, and the batch is not sent again', async () => {
    const { job, subscription } = await holdingInTestTime();
    h.failing.add('mark:commit');

    await expect(
      job.commit(resourceId('res-1'), [annotation('ann-1')]),
    ).rejects.toThrow(/did not take mark:commit/);
    await vi.advanceTimersByTimeAsync(200);
    expect(h.commits()).toHaveLength(1);

    subscription.unsubscribe();
  });

  // Each sending is refused at once, and the commit has 120 ms.
  it.each([
    { again: 25, sent: 5, over: 100 },
    { again: 60, sent: 2, over: 60 },
    { again: 120, sent: 1, over: 0 },
  ])(
    'a commit sent again every $again ms is sent $sent times, and is over at $over ms: the next would begin at the end of its time or later',
    async ({ again, sent, over }) => {
      const { job, subscription } = await holdingInTestTime({
        markCommitTimeoutMs: 60,
        markCommitAgainMs: again,
      });
      h.record.otherwise = NOBODY_CONNECTED;

      const commit = committing(job);
      const watched = watching(commit);
      if (over > 0) {
        await vi.advanceTimersByTimeAsync(over - 1);
        expect(watched.over).toBe(false);
        await vi.advanceTimersByTimeAsync(1);
      }

      expect(await commit).toMatchObject({
        code: 'bus.peer-unavailable',
        details: {
          correlationId: h.commits().at(-1)?.envelope?.correlationId,
        },
      });
      expect(h.commits()).toHaveLength(sent);
      expect(vi.getTimerCount(), 'it waits for nothing more').toBe(0);

      subscription.unsubscribe();
    },
  );

  it("a sending is given what is left of its commit's time, and the commit is over when it goes unanswered", async () => {
    const { job, subscription } = await holdingInTestTime();
    h.record.next = [NOBODY_CONNECTED, NOBODY_CONNECTED, NOBODY_CONNECTED];

    const commit = committing(job);
    const watched = watching(commit);
    await vi.advanceTimersByTimeAsync(119);
    expect(h.commits(), 'the fourth at 75 ms').toHaveLength(4);
    expect(watched.over).toBe(false);
    await vi.advanceTimersByTimeAsync(1);

    expect(await commit).toMatchObject({
      code: 'bus.timeout',
      details: { timeoutMs: 45 },
    });
    expect(h.commits()).toHaveLength(4);

    subscription.unsubscribe();
  });

  it("a wait that ends after its commit's time, as on a busy machine, sends nothing: the commit fails as its last sending did", async () => {
    const { job, subscription } = await holdingInTestTime();
    h.record.next = [NOBODY_CONNECTED];
    h.record.otherwise = 'acknowledged';

    const commit = committing(job);
    await vi.advanceTimersByTimeAsync(5);
    const late = performance.now() + 1_000;
    vi.spyOn(performance, 'now').mockReturnValue(late);
    await vi.advanceTimersByTimeAsync(20);

    expect(await commit).toMatchObject({ code: 'bus.peer-unavailable' });
    expect(h.commits()).toHaveLength(1);

    subscription.unsubscribe();
  });

  it('what its caller does with the batch after the call changes nothing that is sent', async () => {
    const { job, subscription } = await holdingInTestTime();
    h.record.next = [NOBODY_CONNECTED];
    h.record.otherwise = 'acknowledged';
    const batch = [annotation('ann-1'), annotation('ann-2')];
    const instrument: Instrument[] = [{ name: 'gemma3:27b' }];

    const commit = outcomeOf(
      job.commit(resourceId('res-1'), batch, instrument),
    );
    batch[0]!.motivation = 'commenting';
    batch.pop();
    batch.push(annotation('ann-3'));
    instrument.push({ name: 'poppler' });
    await vi.advanceTimersByTimeAsync(25);

    expect(await commit).toBeUndefined();
    const asCalled = {
      resourceId: 'res-1',
      annotations: [annotation('ann-1'), annotation('ann-2')],
      jobId: 'j1',
      instrument: [{ name: 'gemma3:27b' }],
    };
    expect(h.commits().map(({ payload }) => payload)).toEqual([
      asCalled,
      asCalled,
    ]);

    subscription.unsubscribe();
  });

  // Its first sending goes unanswered; or it fails at once, and 5 ms later the
  // commit is well inside its wait to be sent again.
  describe.each<{ waiting: string; first: CommitAnswer }>([
    { waiting: 'for an answer', first: 'unanswered' },
    { waiting: 'between two sendings', first: NOBODY_CONNECTED },
  ])('while it waits $waiting', ({ first }) => {
    async function waiting(signal?: AbortSignal) {
      const r = await holdingInTestTime();
      h.record.next = [first];
      h.record.otherwise = 'acknowledged';
      const commit = committing(r.job, signal);
      await vi.advanceTimersByTimeAsync(5);
      expect(h.commits()).toHaveLength(1);
      expect(vi.getTimerCount(), 'it waits').toBe(1);
      return { ...r, commit };
    }

    /** Nothing of the commit is left waiting, and nothing more of it is sent. */
    async function nothingFollows() {
      await vi.advanceTimersByTimeAsync(0);
      expect(vi.getTimerCount(), 'nothing of it is left waiting').toBe(0);
      await vi.advanceTimersByTimeAsync(200);
      expect(h.commits(), 'it is not sent again').toHaveLength(1);
    }

    const CLOSED = {
      name: 'BusRequestError',
      code: 'bus.closed',
      message: 'Job j1 was settled while mark:commit waited for the record',
    };

    // L10.
    it.each<{ settle: string; settled: (job: HeldJob) => Promise<void> }>([
      { settle: 'job:complete', settled: (job) => finish(job) },
      { settle: 'job:fail', settled: (job) => job.fail('kaboom') },
      { settle: 'job:cancel', settled: (job) => job.cancel() },
    ])(
      '$settle does not wait for it: it fails as `bus.closed`, and is not sent again',
      async ({ settle, settled }) => {
        const { job, commit, subscription } = await waiting();

        const settling = settled(job);
        expect(
          h.said().map((e) => e.channel),
          'the outcome is sent at once',
        ).toEqual([settle]);
        await settling;

        expect(await commit).toMatchObject(CLOSED);
        // The claim the settle made waits for its own answer.
        h.decline(1);
        await nothingFollows();

        subscription.unsubscribe();
      },
    );

    it('a worker that stops does not wait for it: it fails as `bus.closed`, and is not sent again', async () => {
      const { claims, commit } = await waiting();

      const stopping = claims.stop();
      expect(
        h.said().map((e) => e.channel),
        'the failure is sent at once',
      ).toEqual(['job:fail']);
      await stopping;

      expect(await commit).toMatchObject(CLOSED);
      await nothingFollows();
    });

    it('a cancellation asked of the job does not end it', async () => {
      const { job, commit, subscription } = await waiting();

      h.pushEvent('job:cancel-requested', { jobId: makeJobId('j1') });
      expect(job.cancelled.aborted).toBe(true);
      await vi.advanceTimersByTimeAsync(60);

      expect(await commit).toBeUndefined();
      expect(h.commits()).toHaveLength(2);

      subscription.unsubscribe();
    });

    it("its caller abandons it by its signal: it rejects with the signal's reason, is not sent again, and the job is still held", async () => {
      const abandoning = new AbortController();
      const { job, commit, subscription } = await waiting(abandoning.signal);

      const reason = new Error('the worker gave the batch up');
      abandoning.abort(reason);

      expect(await commit).toBe(reason);
      await nothingFollows();
      expect(h.said()).toEqual([]);
      expect(
        await committing(job),
        'the job commits as before',
      ).toBeUndefined();

      subscription.unsubscribe();
    });
  });

  it('a commit whose signal is aborted already sends nothing', async () => {
    const { job, subscription } = await holding(h);
    const reason = new Error('the worker gave the batch up');

    expect(await committing(job, AbortSignal.abort(reason))).toBe(reason);
    expect(h.commits()).toEqual([]);

    subscription.unsubscribe();
  });

  it('a worker whose stream does not name JOB_COMMIT_CHANNELS claims as any other, and its commit fails as a request on an unnamed reply channel does', async () => {
    for (const channel of JOB_COMMIT_CHANNELS) h.unnamed.add(channel);
    const { job, failure, subscription } = await holding(h);
    expect(
      failure(),
      'a worker that never commits names nothing more',
    ).toBeUndefined();

    await expect(
      job.commit(resourceId('res-1'), [annotation('ann-1')]),
    ).rejects.toMatchObject({ code: 'bus.unsubscribed' });
    expect(h.commits()).toEqual([]);

    subscription.unsubscribe();
  });

  it('a settled job commits nothing', async () => {
    const { job, subscription } = await holding(h);
    await finish(job);

    await expect(
      job.commit(resourceId('res-1'), [annotation('ann-1')]),
    ).rejects.toThrow(/already settled/);
    expect(h.commits()).toEqual([]);

    subscription.unsubscribe();
  });
});

// WORKER-CONTRACT L9.
describe('job.claim — what a held job says it was done with', () => {
  const MODEL: Instrument[] = [
    { name: 'gemma3:27b', provider: 'ollama', settings: { temperature: 0.2 } },
  ];
  const EXTRACTOR: Instrument[] = [{ name: 'poppler', version: '24.02' }];

  let h: ReturnType<typeof fakeBus>;

  beforeEach(() => {
    h = fakeBus();
    h.record.otherwise = 'acknowledged';
  });

  /** Hold a `mark` job: a completion is its verb's, so the verb is narrowed here. */
  async function holdingMark(options: Partial<ClaimOptions> = {}) {
    const { job, claims, subscription } = await holding(
      h,
      'j1',
      {},
      HIGHLIGHTING,
      options,
    );
    if (job.jobType !== 'mark') throw new Error('the record says mark');
    return { job, claims, subscription };
  }

  it('is what each call was given, as it was given, an empty list too', async () => {
    const { job, subscription } = await holdingMark();

    await job.start(MODEL);
    await job.progress({ percentage: 40 });
    await job.checkpoint({ completedUnits: ['Person'] });
    await job.commit(resourceId('res-1'), [annotation('ann-1')], EXTRACTOR);
    await job.commit(resourceId('res-1'), [annotation('ann-2')], []);
    await job.complete({ found: 2, persisted: 2 }, MODEL);

    expect(h.doneWith()).toEqual([
      ['job:start', MODEL],
      ['job:report-progress', 'none'],
      ['job:checkpoint', 'none'],
      ['mark:commit', EXTRACTOR],
      ['mark:commit', []],
      ['job:complete', MODEL],
    ]);

    subscription.unsubscribe();
  });

  it('is kept from no call for the next: a call given none says nothing', async () => {
    const { job, subscription } = await holdingMark();

    await job.start(MODEL);
    await job.commit(resourceId('res-1'), [annotation('ann-1')]);
    await job.commit(resourceId('res-1'), [annotation('ann-2')], MODEL);
    await job.commit(resourceId('res-1'), [annotation('ann-3')]);
    await job.complete({ found: 3, persisted: 3 });

    expect(h.doneWith()).toEqual([
      ['job:start', MODEL],
      ['mark:commit', 'none'],
      ['mark:commit', MODEL],
      ['mark:commit', 'none'],
      ['job:complete', 'none'],
    ]);

    subscription.unsubscribe();
  });

  it('is said by a failure that was given one, beside its class, and by no failure that was not', async () => {
    const given = await holdingMark();
    await given.job.start();
    await given.job.fail(
      'the model timed out',
      { failureClass: 'transient' },
      MODEL,
    );
    expect(h.said().at(-1)?.payload).toEqual({
      resourceId: 'res-1',
      jobId: 'j1',
      jobType: 'mark',
      attempt: 1,
      error: 'the model timed out',
      failureClass: 'transient',
      instrument: MODEL,
      willRetry: true,
    });
    given.subscription.unsubscribe();

    h = fakeBus();
    const { job, subscription } = await holdingMark();
    await job.start(MODEL);
    await job.fail('the model timed out');
    expect(h.doneWith()).toEqual([
      ['job:start', MODEL],
      ['job:fail', 'none'],
    ]);

    subscription.unsubscribe();
  });

  it('is said by no cancel, whatever the start said', async () => {
    const { job, subscription } = await holdingMark();

    await job.start(MODEL);
    await job.cancel();

    expect(h.doneWith()).toEqual([
      ['job:start', MODEL],
      ['job:cancel', 'none'],
    ]);

    subscription.unsubscribe();
  });

  it('is said by each sending of a commit that is sent again', async () => {
    h.record.next = [NOBODY_CONNECTED];
    const { job, subscription } = await holdingMark(AGAIN_SOON);

    await job.commit(resourceId('res-1'), [annotation('ann-1')], MODEL);

    expect(h.doneWith()).toEqual([
      ['mark:commit', MODEL],
      ['mark:commit', MODEL],
    ]);

    subscription.unsubscribe();
  });

  it("is said by neither failure a worker sends of itself: a stop while it holds a job, and params that are not the job type's", async () => {
    const { job, claims } = await holdingMark();
    await job.start(MODEL);
    await job.commit(resourceId('res-1'), [annotation('ann-1')], MODEL);
    await claims.stop();
    expect(h.doneWith()).toEqual([
      ['job:start', MODEL],
      ['mark:commit', MODEL],
      ['job:fail', 'none'],
    ]);

    h = fakeBus();
    const r = reading(h);
    h.grant(0, 'j2', {}, { motivation: 'highlighting', density: 'many' });
    await tick();
    expect(h.doneWith()).toEqual([['job:fail', 'none']]);

    r.subscription.unsubscribe();
  });
});

describe('job.claim — vitals', () => {
  let h: ReturnType<typeof fakeBus>;

  beforeEach(() => {
    h = fakeBus();
  });

  it('start empty', () => {
    expect(
      new ClaimsObservable(h.bus, new Bus(h.bus, DEFAULT_CLIENT_TIMING), {
        accepts: EVERYTHING,
      }).vitals(),
    ).toEqual({
      lastQueuedEventAt: null,
      lastClaimAt: null,
      lastFinishedAt: null,
      lastActivityAt: null,
      activeJob: null,
      jobsCompleted: 0,
    });
  });

  it('record the claim, the activity and the completion', async () => {
    const { job, claims, subscription } = await holding(h, 'jv1');

    const claimed = claims.vitals();
    expect(
      claimed.lastQueuedEventAt,
      'no announcement was needed to claim',
    ).toBeNull();
    expect(claimed.lastClaimAt).not.toBeNull();
    expect(claimed.lastActivityAt).toBe(claimed.lastClaimAt);
    expect(claimed.activeJob).toEqual({
      jobId: 'jv1',
      type: 'mark',
      since: claimed.lastClaimAt,
    });
    expect(claimed.lastFinishedAt).toBeNull();

    await finish(job);

    const done = claims.vitals();
    expect(done.activeJob).toBeNull();
    expect(done.jobsCompleted).toBe(1);
    expect(done.lastFinishedAt).not.toBeNull();

    subscription.unsubscribe();
  });

  it('stamp a job:queued its transport refused, which was received all the same', async () => {
    const r = reading(h, { accepts: [YIELD] });

    h.pushRefused('job:queued');

    expect(r.claims.vitals().lastQueuedEventAt).not.toBeNull();

    r.subscription.unsubscribe();
  });

  it('stamp every job:queued received, matching or not', async () => {
    const r = reading(h, { accepts: [YIELD] });

    h.pushEvent('job:queued', queued('commenting', 'jx'));

    expect(r.claims.vitals().lastQueuedEventAt).not.toBeNull();
    expect(h.claims(), 'still filtered: only the first claim').toHaveLength(1);

    r.subscription.unsubscribe();
  });

  it('count a progress report and a checkpoint as activity', async () => {
    // A stamp reads Date. Held, it moves only as the test moves it, so each
    // stamp is the instant the test says, however slowly the machine runs it.
    // The bus's own turns stay real.
    vi.useFakeTimers({ toFake: ['Date'] });
    try {
      const { job, claims, subscription } = await holding(h);
      const claimedAt = Date.parse(claims.vitals().lastActivityAt!);

      vi.advanceTimersByTime(5);
      await job.progress({ percentage: 10 });
      expect(Date.parse(claims.vitals().lastActivityAt!)).toBe(claimedAt + 5);

      vi.advanceTimersByTime(5);
      await job.checkpoint({ completedUnits: [] });
      expect(Date.parse(claims.vitals().lastActivityAt!)).toBe(claimedAt + 10);

      subscription.unsubscribe();
    } finally {
      vi.useRealTimers();
    }
  });

  it('a failure and a cancel stamp the finish and count no completion', async () => {
    const r = await holding(h);
    await r.job.fail('kaboom');
    h.grant(1, 'j2');
    await tick();
    await r.held[1]!.cancel();

    const v = r.claims.vitals();
    expect(v.activeJob).toBeNull();
    expect(v.lastFinishedAt).not.toBeNull();
    expect(v.jobsCompleted).toBe(0);

    r.subscription.unsubscribe();
  });
});

describe('job.claim — a held job that shows no activity is stalled', () => {
  const QUICK = { heldJobStallMs: 40, heldJobStallCheckMs: 10 };
  let h: ReturnType<typeof fakeBus>;

  // The stall check reads Date and runs on setInterval: both are held, and move
  // only as a test moves them, so how long a job has been silent is what the
  // test says, however slowly the machine runs it. The bus's own turns stay real.
  beforeEach(() => {
    h = fakeBus();
    vi.useFakeTimers({ toFake: ['setInterval', 'clearInterval', 'Date'] });
  });
  afterEach(() => {
    vi.useRealTimers();
  });

  it('is reported once, with the job and how long it has been silent', async () => {
    const { stalls, claims, subscription } = await holding(
      h,
      'j1',
      {},
      HIGHLIGHTING,
      QUICK,
    );
    const { lastActivityAt, activeJob } = claims.vitals();

    await vi.advanceTimersByTimeAsync(150);

    expect(stalls).toHaveLength(1);
    expect(stalls[0]).toMatchObject({
      jobId: 'j1',
      jobType: 'mark',
      heldSince: activeJob!.since,
      lastActivityAt,
      thresholdMs: 40,
    });
    expect(stalls[0]!.silentForMs).toBeGreaterThan(40);

    subscription.unsubscribe();
  });

  it('a job that keeps reporting is never stalled, however long it runs', async () => {
    const { job, stalls, subscription } = await holding(
      h,
      'j1',
      {},
      HIGHLIGHTING,
      QUICK,
    );

    for (let i = 0; i < 8; i++) {
      await vi.advanceTimersByTimeAsync(15);
      await job.progress({ percentage: i });
    }

    expect(stalls).toEqual([]);
    subscription.unsubscribe();
  });

  it('an idle worker is never stalled', async () => {
    const r = reading(h, QUICK);
    h.decline(0);
    await vi.advanceTimersByTimeAsync(120);

    expect(r.stalls).toEqual([]);
    r.subscription.unsubscribe();
  });

  it('a job settled before the threshold is never reported', async () => {
    const { job, stalls, subscription } = await holding(
      h,
      'j1',
      {},
      HIGHLIGHTING,
      QUICK,
    );
    await finish(job);
    h.decline(1);

    await vi.advanceTimersByTimeAsync(120);

    expect(stalls).toEqual([]);
    subscription.unsubscribe();
  });
});

describe('job.claim — what refused$ and stalled$ keep for a first reader', () => {
  /** A stall within a few milliseconds of silence, checked often. */
  const QUICKLY = { heldJobStallMs: 4, heldJobStallCheckMs: 2 };
  const beyond = 3;
  let h: ReturnType<typeof fakeBus>;

  // The stall check reads Date and runs on setInterval: both are held, and move
  // only as a test moves them, so how long a job has been silent is what the
  // test says, however slowly the machine runs it. The bus's own turns stay real.
  beforeEach(() => {
    h = fakeBus();
    vi.useFakeTimers({ toFake: ['setInterval', 'clearInterval', 'Date'] });
  });
  afterEach(() => {
    vi.useRealTimers();
  });

  it('refused$ gives its first reader the latest ERRORS_KEPT_FOR_FIRST_READER_COUNT refused before it read, in order, the oldest dropped', async () => {
    const claims = new ClaimsObservable(
      h.bus,
      new Bus(h.bus, DEFAULT_CLIENT_TIMING),
      { accepts: EVERYTHING },
    );
    const subscription = claims.subscribe(() => {});
    const messages = Array.from(
      { length: ERRORS_KEPT_FOR_FIRST_READER_COUNT + beyond },
      (_, n) => `claim ${n} refused`,
    );
    for (const [n, message] of messages.entries()) {
      h.refuse(n, 'unauthorized', message);
      await tick();
      // The next idle moment: the worker claims again.
      h.pushEvent('job:queued', queued('yield'));
      await tick();
    }

    const refused: string[] = [];
    claims.refused$.subscribe((refusal) => refused.push(refusal.message));
    expect(refused).toEqual(messages.slice(beyond));

    subscription.unsubscribe();
  });

  it('refused$ gives a reader who comes once the claiming has ended nothing of what it kept', async () => {
    const claims = new ClaimsObservable(
      h.bus,
      new Bus(h.bus, DEFAULT_CLIENT_TIMING),
      { accepts: EVERYTHING },
    );
    const subscription = claims.subscribe(() => {});
    h.refuse(0, 'unauthorized', 'refused before anyone read');
    await tick();
    await claims.stop();

    const refused: string[] = [];
    let ended = false;
    claims.refused$.subscribe({
      next: (refusal) => refused.push(refusal.message),
      complete: () => {
        ended = true;
      },
    });
    expect(refused).toEqual([]);
    expect(ended).toBe(true);

    subscription.unsubscribe();
  });

  it('stalled$ gives its first reader the latest ERRORS_KEPT_FOR_FIRST_READER_COUNT reported before it read, in order, the oldest dropped', async () => {
    const claims = new ClaimsObservable(
      h.bus,
      new Bus(h.bus, DEFAULT_CLIENT_TIMING),
      {
        accepts: EVERYTHING,
        ...QUICKLY,
      },
    );
    const held: HeldJob[] = [];
    const subscription = claims.subscribe((job) => held.push(job));
    const jobIds = Array.from(
      { length: ERRORS_KEPT_FOR_FIRST_READER_COUNT + beyond },
      (_, n) => `j${n}`,
    );
    for (const [n, id] of jobIds.entries()) {
      h.grant(n, id);
      await tick();
      const job = held[n];
      if (job === undefined) throw new Error(`the worker does not hold ${id}`);
      // Silent past the threshold, and checked since: the job is reported stalled. Its settle claims the next.
      await vi.advanceTimersByTimeAsync(15);
      await finish(job);
    }

    const stalled: string[] = [];
    claims.stalled$.subscribe((stall) => stalled.push(stall.jobId));
    expect(stalled).toEqual(jobIds.slice(beyond));

    subscription.unsubscribe();
  }, 20_000);

  it('stalled$ gives a reader who comes once the claiming has ended nothing of what it kept', async () => {
    const claims = new ClaimsObservable(
      h.bus,
      new Bus(h.bus, DEFAULT_CLIENT_TIMING),
      {
        accepts: EVERYTHING,
        ...QUICKLY,
      },
    );
    const subscription = claims.subscribe(() => {});
    h.grant(0, 'j1');
    await tick();
    await vi.advanceTimersByTimeAsync(15);
    await claims.stop();

    const stalled: string[] = [];
    let ended = false;
    claims.stalled$.subscribe({
      next: (stall) => stalled.push(stall.jobId),
      complete: () => {
        ended = true;
      },
    });
    expect(stalled).toEqual([]);
    expect(ended).toBe(true);

    subscription.unsubscribe();
  });
});

// WORKER-CONTRACT T1. A trace crosses an await only where a context manager
// is installed: a process that exports installs one, and so does this block,
// for as long as it runs. It installs no propagator: the SDK reads and writes
// a trace as W3C trace context whatever propagator is installed, or none. A
// frame is delivered inside the span of its arrival, which is what `inTrace`
// stands in for; so is a span of the worker's own code.
describe('job.claim — each job has a trace of its own', () => {
  const trace = (digit: number) =>
    `00-${String(digit).repeat(32)}-${String(digit).repeat(16)}-01`;
  const inTrace = <T>(traceparent: string, work: () => T): T =>
    withTraceparent({ traceparent }, work);
  /** The id of the trace a `traceparent` names. */
  const traceIdOf = (traceparent: string | undefined) =>
    traceparent?.split('-')[1];
  let h: ReturnType<typeof fakeBus>;

  beforeAll(() => {
    context.setGlobalContextManager(
      new AsyncLocalStorageContextManager().enable(),
    );
  });
  afterAll(() => context.disable());
  beforeEach(() => {
    h = fakeBus();
  });

  /** Read a worker's claims, keeping each job it is handed and the trace it was handed over in. */
  function readingTraces() {
    const claims = new ClaimsObservable(
      h.bus,
      new Bus(h.bus, DEFAULT_CLIENT_TIMING),
      { accepts: EVERYTHING },
    );
    const held: HeldJob[] = [];
    const handedIn: Array<string | undefined> = [];
    const subscription = claims.subscribe((job) => {
      held.push(job);
      handedIn.push(getActiveTraceparent()?.traceparent);
    });
    return { claims, held, handedIn, subscription };
  }

  it('makes its first claim in no trace, whatever span its claims are first read in', () => {
    const r = inTrace(trace(9), () => readingTraces());

    expect(h.claims()).toHaveLength(1);
    expect(h.claimTraceAt(0)).toBeUndefined();

    r.subscription.unsubscribe();
  });

  it('hands a job over in the trace of the reply that carried it', async () => {
    const r = readingTraces();

    inTrace(trace(1), () => h.grant(0, 'j1'));
    await tick();

    expect(r.handedIn).toEqual([trace(1)]);
    r.subscription.unsubscribe();
  });

  it('a held job states the trace its reply arrived in, and for a reply that arrived in none a trace of its own', async () => {
    const r = readingTraces();
    inTrace(trace(1), () => h.grant(0, 'j1'));
    await tick();
    expect(r.held[0]!.trace).toEqual({ traceparent: trace(1) });

    await inTrace(trace(7), () => finish(r.held[0]!));
    h.grant(1, 'j2');
    await tick();
    const own = traceIdOf(r.held[1]!.trace.traceparent);
    expect(own, 'a trace all the same').toMatch(/^[0-9a-f]{32}$/);
    expect(own, 'not that of the job settled before it').not.toBe(
      '1'.repeat(32),
    );
    expect(own, "nor that of the worker's code").not.toBe('7'.repeat(32));

    r.subscription.unsubscribe();
  });

  // This file installs no tracer: no sampler says the trace is sampled, so it
  // is written unsampled.
  it('a trace begun for a reply that arrived in none is unsampled where no tracer is installed', async () => {
    const r = readingTraces();
    h.grant(0, 'j1');
    await tick();

    expect(r.held[0]!.trace.traceparent).toMatch(
      /^00-[0-9a-f]{32}-[0-9a-f]{16}-00$/,
    );
    r.subscription.unsubscribe();
  });

  it("the trace a held job states is a carrier OpenTelemetry's W3C trace-context propagation takes as it is", async () => {
    const r = readingTraces();
    inTrace(trace(1), () => h.grant(0, 'j1'));
    await tick();

    propagation.setGlobalPropagator(new W3CTraceContextPropagator());
    try {
      const continued = propagation.extract(ROOT_CONTEXT, r.held[0]!.trace);

      expect(otelTrace.getSpanContext(continued)?.traceId).toBe('1'.repeat(32));
    } finally {
      propagation.disable();
    }
    r.subscription.unsubscribe();
  });

  it("claims from no span of the job it settled, and hands the next job over in its own reply's trace", async () => {
    const r = readingTraces();
    inTrace(trace(1), () => h.grant(0, 'j1'));
    await tick();

    // The worker's code settles the job inside a span of its own for it.
    await inTrace(trace(7), () => finish(r.held[0]!));
    expect(h.claims()).toHaveLength(2);
    expect(h.claimTraceAt(1)).toBeUndefined();

    inTrace(trace(2), () => h.grant(1, 'j2'));
    await tick();
    expect(r.held.map((job) => job.jobId)).toEqual(['j1', 'j2']);
    expect(r.handedIn).toEqual([trace(1), trace(2)]);

    r.subscription.unsubscribe();
  });

  it("fails a job whose params are not its job type's in the trace of the reply that carried it, and claims again in none", async () => {
    const r = readingTraces();
    inTrace(trace(1), () =>
      h.grant(0, 'j1', {}, { motivation: 'highlighting', density: 'many' }),
    );
    await tick();

    expect(
      h.said().map((said) => ({ channel: said.channel, trace: said.trace })),
    ).toEqual([{ channel: 'job:fail', trace: trace(1) }]);
    expect(h.claims()).toHaveLength(2);
    expect(h.claimTraceAt(1)).toBeUndefined();

    r.subscription.unsubscribe();
  });

  it("fails a job it holds when it stops in the job's trace, not in that of whoever stopped it", async () => {
    const r = readingTraces();
    inTrace(trace(1), () => h.grant(0, 'j1'));
    await tick();

    await inTrace(trace(7), () => r.claims.stop());

    expect(
      h.said().map((said) => ({ channel: said.channel, trace: said.trace })),
    ).toEqual([{ channel: 'job:fail', trace: trace(1) }]);
    r.subscription.unsubscribe();
  });

  it('fails a job a claim is answered with after it stopped in the trace of the reply that carried it', async () => {
    const r = readingTraces();
    expect(h.claims()).toHaveLength(1);
    await inTrace(trace(7), () => r.claims.stop());

    inTrace(trace(1), () => h.grant(0, 'j1'));
    await tick();

    expect(
      h.said().map((said) => ({ channel: said.channel, trace: said.trace })),
    ).toEqual([{ channel: 'job:fail', trace: trace(1) }]);
    r.subscription.unsubscribe();
  });

  it('claims from no span of a job it failed, or cancelled', async () => {
    const r = readingTraces();
    h.grant(0, 'j1');
    await tick();

    await inTrace(trace(7), () => r.held[0]!.fail('kaboom'));
    expect(h.claimTraceAt(1)).toBeUndefined();

    h.grant(1, 'j2');
    await tick();
    await inTrace(trace(8), () => r.held[1]!.cancel());
    expect(h.claimTraceAt(2)).toBeUndefined();

    r.subscription.unsubscribe();
  });

  it('hands a job whose reply arrived in no trace over in the trace it states, of its own: not in that of the job settled before it', async () => {
    const r = readingTraces();
    inTrace(trace(1), () => h.grant(0, 'j1'));
    await tick();
    await inTrace(trace(7), () => finish(r.held[0]!));

    h.grant(1, 'j2');
    await tick();

    expect(r.handedIn[0]).toBe(trace(1));
    expect(traceIdOf(r.handedIn[1])).toBe(
      traceIdOf(r.held[1]!.trace.traceparent),
    );
    expect(traceIdOf(r.handedIn[1])).not.toBe('1'.repeat(32));
    r.subscription.unsubscribe();
  });

  it('sends the messages of a job whose reply arrived in no trace in one trace of its own, and two such jobs each in its own', async () => {
    const r = readingTraces();
    h.grant(0, 'j1');
    await tick();
    // The worker's code does the job's work in the trace the job states.
    await withTraceparent(r.held[0]!.trace, async () => {
      await r.held[0]!.start();
      await finish(r.held[0]!);
    });
    h.grant(1, 'j2');
    await tick();
    // The stop's failure is the SDK's own.
    await inTrace(trace(8), () => r.claims.stop());

    const tracesOf = (job: string) => [
      ...new Set(
        h
          .said()
          .filter(
            (said) =>
              typeof said.payload === 'object' &&
              'jobId' in said.payload &&
              said.payload.jobId === job,
          )
          .map((said) => traceIdOf(said.trace)),
      ),
    ];
    const [j1, j2] = r.held.map((job) => traceIdOf(job.trace.traceparent));
    expect(j1).toMatch(/^[0-9a-f]{32}$/);
    expect(j2).toMatch(/^[0-9a-f]{32}$/);
    expect(j1).not.toBe(j2);
    expect(tracesOf('j1')).toEqual([j1]);
    expect(tracesOf('j2')).toEqual([j2]);
    r.subscription.unsubscribe();
  });

  it("fails a job whose params are not its job type's, whose reply arrived in no trace, in a trace of its own", async () => {
    const r = readingTraces();
    h.grant(0, 'j1', {}, { motivation: 'highlighting', density: 'many' });
    await tick();

    const [failed] = h.said();
    expect(failed?.channel).toBe('job:fail');
    expect(traceIdOf(failed?.trace)).toMatch(/^[0-9a-f]{32}$/);
    expect(h.claimTraceAt(1)).toBeUndefined();
    r.subscription.unsubscribe();
  });

  it("fails a job it holds, whose reply arrived in no trace, in the job's own trace when it stops, not in that of whoever stopped it", async () => {
    const r = readingTraces();
    h.grant(0, 'j1');
    await tick();
    const own = traceIdOf(r.held[0]!.trace.traceparent);

    await inTrace(trace(7), () => r.claims.stop());

    expect(own).toMatch(/^[0-9a-f]{32}$/);
    expect(own).not.toBe('7'.repeat(32));
    expect(
      h.said().map((said) => ({
        channel: said.channel,
        trace: traceIdOf(said.trace),
      })),
    ).toEqual([{ channel: 'job:fail', trace: own }]);
    r.subscription.unsubscribe();
  });

  it("hands a job over in its own reply's trace when another worker's reply arrives beside it", async () => {
    const r = readingTraces();

    inTrace(trace(3), () =>
      h.pushEvent(
        'job:claimed',
        { response: runningJob('theirs') },
        'another-workers-claim',
      ),
    );
    inTrace(trace(1), () => h.grant(0, 'j1'));
    inTrace(trace(4), () =>
      h.pushEvent(
        'job:claimed',
        { response: runningJob('theirs-too') },
        'another-workers-claim',
      ),
    );
    await tick();

    expect(r.held.map((job) => job.jobId)).toEqual(['j1']);
    expect(r.handedIn).toEqual([trace(1)]);
    r.subscription.unsubscribe();
  });

  it('makes the claim an announcement wakes in no trace: not in that of the announcement', async () => {
    const r = readingTraces();
    h.decline(0);
    await tick();

    inTrace(trace(5), () => h.pushEvent('job:queued', queued('yield')));

    expect(h.claims()).toHaveLength(2);
    expect(h.claimTraceAt(1)).toBeUndefined();
    r.subscription.unsubscribe();
  });

  it('makes the claim a reopened stream causes in no trace', async () => {
    const r = readingTraces();
    h.decline(0);
    await tick();

    h.state$.next('reconnecting');
    inTrace(trace(6), () => h.state$.next('open'));

    expect(h.claims()).toHaveLength(2);
    expect(h.claimTraceAt(1)).toBeUndefined();
    r.subscription.unsubscribe();
  });

  /** What the held job sent, by channel and the `traceparent` it was sent in. */
  const sentByJob = () =>
    [...h.said(), ...h.commits()].map(({ channel, trace }) => ({
      channel,
      trace,
    }));

  it("sends a held job's message, and each sending of its commit, in the job's trace, from code in a span of another trace", async () => {
    const { job, subscription } = await holding(
      h,
      'j1',
      {},
      HIGHLIGHTING,
      AGAIN_SOON,
    );
    h.record.next = [NOBODY_CONNECTED];
    h.record.otherwise = 'acknowledged';

    await inTrace(trace(7), async () => {
      await job.start();
      expect(await committing(job)).toBeUndefined();
    });

    const own = job.trace.traceparent;
    expect(sentByJob()).toEqual([
      { channel: 'job:start', trace: own },
      { channel: 'mark:commit', trace: own },
      { channel: 'mark:commit', trace: own },
    ]);
    subscription.unsubscribe();
  });

  it("sends a held job's message, and each sending of its commit, in the span of the job's trace they are sent from", async () => {
    const { job, subscription } = await holding(
      h,
      'j1',
      {},
      HIGHLIGHTING,
      AGAIN_SOON,
    );
    h.record.next = [NOBODY_CONNECTED];
    h.record.otherwise = 'acknowledged';
    const workersForTheJob = `00-${traceIdOf(job.trace.traceparent)}-${'5'.repeat(16)}-01`;

    await inTrace(workersForTheJob, async () => {
      await job.start();
      expect(await committing(job)).toBeUndefined();
    });

    expect(sentByJob()).toEqual([
      { channel: 'job:start', trace: workersForTheJob },
      { channel: 'mark:commit', trace: workersForTheJob },
      { channel: 'mark:commit', trace: workersForTheJob },
    ]);
    subscription.unsubscribe();
  });
});

// Two consumers must never disagree about whether a failure is the end: the
// queue ACTS on the answer, and the worker REPORTS it on `job:fail` as
// `willRetry`. Every implementation runs protocol/specs/src/jobs/retry-cases.json.
describe('willRetryAfter', () => {
  const { cases } = retryCases;

  it('has cases to run', () => {
    expect(cases.length).toBeGreaterThan(0);
  });

  it.each(cases.map((c) => [c.why, c] as const))('%s', (_why, c) => {
    expect(
      willRetryAfter(
        { retryCount: c.retryCount, maxRetries: c.maxRetries },
        c.failureClass,
      ),
    ).toBe(c.retries);
  });

  it.each(cases.map((c) => [c.why, c] as const))(
    "a held job's failure says the same: %s",
    async (_why, c) => {
      const h = fakeBus();
      const { job, subscription } = await holding(h, 'j1', {
        retryCount: c.retryCount,
        maxRetries: c.maxRetries,
      });
      await job.fail(
        'it failed',
        c.failureClass === undefined ? {} : { failureClass: c.failureClass },
      );

      expect(h.said()[0]!.payload).toMatchObject({ willRetry: c.retries });
      subscription.unsubscribe();
    },
  );
});

// No context manager is registered here, as none is in a process with no
// tracer installed: an active trace does not reach a job's messages, so each
// is sent in the job's own trace by the job (WORKER-CONTRACT T1).
describe('job.claim — with no tracer installed, each job sends in a trace of its own', () => {
  it("sends every message of a job handed over in no trace in the trace it states, which is no other job's", async () => {
    const somewhere = `00-${'1'.repeat(32)}-${'1'.repeat(16)}-01`;
    expect(
      withTraceparent({ traceparent: somewhere }, () => getActiveTraceparent()),
      'no context manager carries a trace here',
    ).toBeUndefined();
    const h = fakeBus();
    const r = reading(h);

    for (const [i, id] of ['j1', 'j2'].entries()) {
      h.grant(i, id);
      await tick();
      const job = r.held[i];
      if (!job) throw new Error(`the worker does not hold ${id}`);
      await job.start();
      await finish(job);
      await tick();
    }

    const [first, second] = r.held.map((job) => job.trace.traceparent);
    expect(first).not.toBe(second);
    expect(h.said().map(({ channel, trace }) => ({ channel, trace }))).toEqual([
      { channel: 'job:start', trace: first },
      { channel: 'job:complete', trace: first },
      { channel: 'job:start', trace: second },
      { channel: 'job:complete', trace: second },
    ]);
    r.subscription.unsubscribe();
  });

  it('sends each sending of a commit in the trace the job states', async () => {
    const h = fakeBus();
    const { job, subscription } = await holding(
      h,
      'j1',
      {},
      HIGHLIGHTING,
      AGAIN_SOON,
    );
    h.record.next = [NOBODY_CONNECTED];
    h.record.otherwise = 'acknowledged';

    expect(await committing(job)).toBeUndefined();

    const own = job.trace.traceparent;
    expect(h.commits().map(({ trace }) => trace)).toEqual([own, own]);
    subscription.unsubscribe();
  });
});
