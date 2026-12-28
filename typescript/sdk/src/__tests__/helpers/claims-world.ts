/**
 * What stands on the other side of a worker's claims: the dispatcher, the
 * record, and the wire between them and the worker, as a test has them.
 *
 * What a claim is offered is held by the worker that claimed it until its end
 * is said, and each list of a client's workers is answered with what is held.
 * The record acknowledges every commit. Whether an answer arrives is the
 * wire's: a request a test left `unanswered` reached the dispatcher all the
 * same.
 *
 * It stands on a REAL `EventBus`: core's bus is typed per channel, so it needs
 * no cast and cannot be fed a payload production would reject.
 *
 * Every wait is of the test's own clock: a test that uses this holds the clock
 * with `vi.useFakeTimers()`, and `turn` lets what is ready to run, run.
 */

import { vi } from 'vitest';
import { BehaviorSubject, map } from 'rxjs';
import {
  Bus,
  DEFAULT_CLIENT_TIMING,
  EventBus,
  JobAttempt,
  Refused,
  annotationId,
  faultOf,
  jobId as makeJobId,
  resourceId,
  sendingTrace,
  userId,
} from '@xynolog/core';
import type {
  Annotation,
  BusPrimitive,
  ClaimOptions,
  ClaimRefusal,
  CommandError,
  ConnectionState,
  Envelope,
  EventMap,
  HeldJobStall,
  Instrument,
  Job,
  JobClaimReply,
  JobFilter,
  JobPending,
  JobReply,
  JobRunning,
  JobSettleCommand,
  Motivation,
  TraceCarrier,
} from '@xynolog/core';
import { withTraceparent } from '@xynolog/observability';
import { ClaimsObservable, Worker, type HeldJob } from '../../claims';
import { Roster } from '../../claims/roster';

const CREATED = '2026-01-01T00:00:00.000Z';
const STARTED = '2026-01-01T00:00:01.000Z';
const ASKED = '2026-01-01T00:00:05.000Z';
const ENDED = '2026-01-01T00:00:09.000Z';

const ASKER = userId('did:web:kb.example:users:u');
const HOLDER = userId('did:web:kb.example:users:w');

// ── What a test says of jobs ─────────────────────────────────────────────

/** A highlighting job's params, as the caller sent them. */
export const HIGHLIGHTING = { motivation: 'highlighting' };
/** A tagging job's params. */
export const TAGGING = {
  motivation: 'tagging',
  schemaId: 'legal-irac',
  categories: ['Issue'],
};
/** Params no verb has: a density is a number. */
export const MANY_DENSE = { motivation: 'highlighting', density: 'many' };
/** The params of a `yield` job that makes a resource, without the context it is made from, which stands beside the job. */
export const GENERATION = {
  yields: 'resource',
  title: 'A summary',
  storageUri: 'file://summary.md',
};

/** What a test states of a job beside its id and its params. */
export type Told = Partial<
  Omit<JobRunning, 'status' | 'metadata' | 'params'> & JobRunning['metadata']
>;

/** A job somebody holds, in its first attempt, as the queue has it. */
export function running(
  id: string,
  params: Record<string, unknown> = HIGHLIGHTING,
  told: Told = {},
): JobRunning {
  const {
    attempt = JobAttempt(1),
    holder = HOLDER,
    startedAt = STARTED,
    progress = {},
    heardAt = STARTED,
    worker,
    cancelRequested,
    lastAttempt,
    ...metadata
  } = told;
  return {
    status: 'running',
    metadata: {
      id: makeJobId(id),
      type: 'yields' in params ? 'yield' : 'mark',
      userId: ASKER,
      created: CREATED,
      revision: 2,
      retryCount: 0,
      maxRetries: 1,
      ...metadata,
    },
    params: { resourceId: resourceId('res-1'), ...params },
    attempt,
    holder,
    startedAt,
    progress,
    heardAt,
    ...(worker === undefined ? {} : { worker }),
    ...(cancelRequested === undefined ? {} : { cancelRequested }),
    ...(lastAttempt === undefined ? {} : { lastAttempt }),
  };
}

/** That somebody asked for a stop. */
export const STOP_ASKED: Told = { cancelRequested: { by: ASKER, at: ASKED } };

/**
 * A `mark` job that waits for somebody, of `motivation`. It states less than
 * the spec has a tagging job state, on purpose: an announcement is compared
 * with what a worker takes as it came, so one this SDK could not type still
 * wakes a worker that takes it.
 */
export function waiting(motivation: Motivation): JobPending {
  return {
    status: 'pending',
    metadata: {
      id: makeJobId('job-announced'),
      type: 'mark',
      userId: ASKER,
      created: CREATED,
      revision: 1,
      retryCount: 0,
      maxRetries: 1,
    },
    params: { resourceId: resourceId('res-9'), motivation },
  };
}

/** The job as the queue has it once its attempt has ended as `end` says. */
export function ended(job: JobRunning, end: JobSettleCommand): Job {
  const { params, attempt, holder, startedAt, progress, cancelRequested } = job;
  const metadata = { ...job.metadata, revision: job.metadata.revision + 1 };
  const ran = { attempt, holder, startedAt, progress };
  switch (end.outcome) {
    case 'completed':
      return {
        status: 'complete',
        metadata,
        params,
        ...ran,
        completedAt: ENDED,
        ...(end.result === undefined ? {} : { result: end.result }),
      };
    case 'failed':
      return {
        status: 'failed',
        metadata,
        params,
        ...ran,
        completedAt: ENDED,
        error: end.error,
        ...(end.failureClass === undefined
          ? {}
          : { failureClass: end.failureClass }),
      };
    case 'released':
      return cancelRequested === undefined
        ? {
            status: 'pending',
            metadata,
            params,
            lastAttempt: { attempt, holder, endedAt: ENDED },
          }
        : {
            status: 'cancelled',
            metadata,
            params,
            completedAt: ENDED,
            cancelRequested,
          };
  }
}

/** An annotation as a worker hands one to a commit: already made, with its id. */
export const annotation = (id: string): Annotation => ({
  '@context': 'http://www.w3.org/ns/anno.jsonld',
  type: 'Annotation',
  id: annotationId(id),
  motivation: 'highlighting',
  target: {
    source: resourceId('res-1'),
    selector: { type: 'TextQuoteSelector', exact: `the words of ${id}` },
  },
  created: CREATED,
});

/** What a worker states it did something with: the model `name`. */
export const used = (name: string): Instrument[] => [{ name }];

export const mark = (motivation: Motivation): JobFilter => ({
  jobType: 'mark',
  params: { motivation },
});

/** What a worker that takes every job takes: one filter for each. */
export const EVERYTHING: JobFilter[] = [
  { jobType: 'yield', params: { yields: 'resource' } },
  {
    jobType: 'yield',
    params: { yields: 'anchored-text', mediaType: 'application/pdf' },
  },
  mark('highlighting'),
  mark('commenting'),
  mark('assessing'),
  mark('linking'),
  mark('tagging'),
];

/** What the gateway says while nobody who answers is connected. */
export const NOBODY_CONNECTED: CommandError = {
  message: 'nobody answers it',
  code: 'peer-unavailable',
};

/** What the dispatcher answers a claim with when no job waits for its worker. */
const NONE_PENDING: CommandError = {
  message: 'No pending job matches',
  code: 'none-pending',
};

// ── The other side ───────────────────────────────────────────────────────

/** A message on `K` as it was sent. `trace` is the W3C `traceparent` it was sent under, if any. */
interface SentOn<K extends keyof EventMap> {
  readonly channel: K;
  readonly payload: EventMap[K];
  readonly envelope: Envelope | undefined;
  readonly trace: string | undefined;
}

/** A message on some channel: a correlated union, so `channel` narrows `payload` at every read. */
type Sent = { [K in keyof EventMap]: SentOn<K> }[keyof EventMap];

/** The requests a worker's claims make, each answered here. */
type Asked =
  | 'job:register-workers'
  | 'job:claim'
  | 'job:settle'
  | 'job:status-requested'
  | 'mark:commit';

/** The channel each is refused on. */
const REFUSALS = {
  'job:register-workers': 'job:register-workers-failed',
  'job:claim': 'job:claim-failed',
  'job:settle': 'job:settle-failed',
  'job:status-requested': 'job:status-failed',
  'mark:commit': 'mark:commit-failed',
} as const satisfies Record<Asked, keyof EventMap>;

const isAsked = (channel: keyof EventMap): channel is Asked =>
  channel in REFUSALS;

/**
 * What becomes of one request: it is answered, `after` a while where the test
 * says so; its answer never arrives, or, a commit's, cannot be read; it is
 * refused with the failure given; or the emit fails with the error given.
 */
export type Fate =
  | 'answered'
  | { readonly after: number }
  | 'unanswered'
  | 'unreadable'
  | CommandError
  | Error;

/** What a claim is answered with, and the trace the answer arrives in, if any. */
interface Offer {
  readonly reply: JobClaimReply;
  readonly arrivedIn: TraceCarrier | undefined;
}

/** The dispatcher, the record, and the wire to them, with nothing on it yet. */
export class World {
  readonly #eventBus = new EventBus();
  readonly state$: BehaviorSubject<ConnectionState>;
  /** Everything sent so far, in order. */
  readonly #sent: Sent[] = [];
  /** What the next claims are answered with. */
  readonly #offered: Offer[] = [];
  /** The jobs that run, by id. */
  readonly #held = new Map<string, JobRunning>();
  /** How each attempt's end was answered, by its job: an end that was answered already is answered alike. */
  readonly #over = new Map<string, JobReply>();
  /** What the next ends are answered with, in place of what would be. */
  readonly #endAnswers: JobReply[] = [];
  /** What becomes of the next requests on a channel, each of one. */
  readonly #fates = new Map<Asked, Fate[]>();
  /** Channels the worker's stream does not name. */
  readonly unnamed = new Set<keyof EventMap>();

  readonly bus: BusPrimitive;
  readonly roster: Roster;

  constructor(state: ConnectionState = 'open') {
    this.state$ = new BehaviorSubject<ConnectionState>(state);
    this.bus = {
      stream: (channel) =>
        this.#eventBus.frames(channel).pipe(map((frame) => frame.payload)),
      frames: (channel) => this.#eventBus.frames(channel),
      isSubscribed: (channel) => !this.unnamed.has(channel),
      trackReply: () => () => {},
      subscribeToResource: () => () => {},
      state$: this.state$,
      emit: async <K extends keyof EventMap>(
        channel: K,
        payload: EventMap[K],
        envelope?: Envelope,
        _signal?: AbortSignal,
        held?: TraceCarrier,
      ) => {
        // The pair is this call's own two arguments; the assertion is what
        // buys narrowing at every read. It is sent in the trace a transport
        // sends it in.
        const sent = {
          channel,
          payload,
          envelope,
          trace: sendingTrace(held)?.traceparent,
        } as Sent;
        this.#sent.push(sent);
        this.#meet(sent);
        return undefined;
      },
    };
    this.roster = new Roster(
      this.bus,
      new Bus(this.bus, DEFAULT_CLIENT_TIMING),
      DEFAULT_CLIENT_TIMING.jobAskAgainMs,
    );
  }

  // ── What a test sets up ────────────────────────────────────────────────

  /** The next claims are answered with `jobs`, each with one. */
  offer(...jobs: JobRunning[]): void {
    for (const job of jobs) this.offerReply({ job });
  }

  /** The next claim is answered with `reply`, in the trace `arrivedIn` or in none. */
  offerReply(reply: JobClaimReply, arrivedIn?: TraceCarrier): void {
    this.#offered.push({ reply, arrivedIn });
  }

  /** The queue has `job` running. */
  hold(job: JobRunning): void {
    this.#held.set(job.metadata.id, job);
  }

  /** Each of `fates` is one of the next requests' on `channel`. */
  meet(channel: Asked, ...fates: Fate[]): void {
    this.#fates.set(channel, [...(this.#fates.get(channel) ?? []), ...fates]);
  }

  /** The next end is answered with `reply`. */
  answerEnd(reply: JobReply): void {
    this.#endAnswers.push(reply);
  }

  // ── What the queue says of itself ──────────────────────────────────────

  /** The queue says how `job` stands, to everyone, in the trace `arrivedIn` or in none. */
  announce(job: Job, arrivedIn?: TraceCarrier): void {
    this.relay({ jobId: job.metadata.id, job }, arrivedIn);
  }

  relay(
    announcement: EventMap['job:announce'],
    arrivedIn?: TraceCarrier,
  ): void {
    this.#deliver('job:announce', announcement, undefined, arrivedIn);
  }

  /** Another worker's claim is answered with `job`, in the trace `arrivedIn`: every reply reaches a stream that names its channel. */
  answerAnother(job: JobRunning, arrivedIn: TraceCarrier): void {
    this.#deliver(
      'job:claimed',
      { response: { job } },
      'another-workers-claim',
      arrivedIn,
    );
  }

  /** What the worker's transport delivers in place of an announcement it could not read: one whose payload is no object. */
  relayUnread(): void {
    this.#eventBus.emit(
      'job:announce',
      new Refused({
        channel: 'job:announce',
        member: 'payload',
        reason: 'malformed',
        payload: 'job-8',
      }),
    );
  }

  /** The stream drops, and opens again. */
  async reopen(): Promise<void> {
    this.state$.next('reconnecting');
    await turn();
    this.state$.next('open');
    await turn();
  }

  // ── What was sent ──────────────────────────────────────────────────────

  /** The channel of everything sent so far, in order. */
  channels(): (keyof EventMap)[] {
    return this.#sent.map(({ channel }) => channel);
  }

  /** What was sent on `channel` so far, in order. */
  sent<K extends keyof EventMap>(channel: K): EventMap[K][] {
    return this.#sentOn(channel).map(({ payload }) => payload);
  }

  /** The correlation id each request on `channel` was sent under, in order. */
  correlations(channel: Asked): (string | undefined)[] {
    return this.#sentOn(channel).map(({ envelope }) => envelope?.correlationId);
  }

  /** The `traceparent` each message on `channel` was sent under, in order: none for one sent in no trace. */
  sentUnder(channel: keyof EventMap): (string | undefined)[] {
    return this.#sentOn(channel).map(({ trace }) => trace);
  }

  /** The id of the trace each message on `channel` was sent in, in order. */
  madeIn(channel: keyof EventMap): (string | undefined)[] {
    return this.sentUnder(channel).map(traceIdOf);
  }

  /** Everything said of a job, in order: what it reached, and its end. */
  said(): { channel: keyof EventMap; payload: unknown }[] {
    return this.#sent.flatMap(({ channel, payload, envelope }) => {
      if (
        channel !== 'job:report-progress' &&
        channel !== 'job:checkpoint' &&
        channel !== 'job:settle'
      )
        return [];
      if (envelope?.scope !== undefined)
        throw new Error(`${channel} is global, and was sent in a scope`);
      return [{ channel, payload }];
    });
  }

  #sentOn<K extends keyof EventMap>(channel: K): SentOn<K>[] {
    const on = (sent: Sent): sent is Sent & SentOn<K> =>
      sent.channel === channel;
    return this.#sent.filter(on);
  }

  // ── The dispatcher, the record and the wire ────────────────────────────

  #deliver<K extends keyof EventMap>(
    channel: K,
    payload: EventMap[K],
    correlationId?: string,
    arrivedIn?: TraceCarrier,
  ): void {
    // As a transport delivers a frame: inside the trace it was sent under,
    // which the frame states.
    withTraceparent(arrivedIn, () =>
      this.#eventBus.emitFrame(channel, {
        ...(correlationId === undefined ? {} : { correlationId }),
        payload,
        ...(arrivedIn === undefined ? {} : { trace: arrivedIn }),
      }),
    );
  }

  /** What becomes of `sent`, if it asks for an answer. */
  #meet(sent: Sent): void {
    const { channel, envelope } = sent;
    if (!isAsked(channel)) return;
    const correlationId = envelope?.correlationId;
    const refusing = (failure: CommandError) => () =>
      this.#deliver(REFUSALS[channel], failure, correlationId);
    const fate = this.#fates.get(channel)?.shift() ?? 'answered';
    if (fate instanceof Error) throw fate;
    if (typeof fate === 'object' && 'message' in fate) {
      queueMicrotask(refusing(fate));
      return;
    }
    const answer =
      channel === 'job:claim' && this.#offered.length === 0
        ? refusing(NONE_PENDING)
        : this.#answer(sent, fate === 'unreadable', correlationId);
    if (fate === 'unanswered') return;
    if (typeof fate === 'object') setTimeout(answer, fate.after);
    else queueMicrotask(answer);
  }

  /** The answer to `sent`, which changes what is held at once, and is delivered when it is called. */
  #answer(
    sent: Sent,
    unreadable: boolean,
    correlationId: string | undefined,
  ): () => void {
    switch (sent.channel) {
      case 'job:register-workers': {
        const held = [...this.#held.values()].flatMap(
          ({ metadata, attempt, worker }) =>
            worker === undefined
              ? []
              : [{ jobId: metadata.id, worker, attempt }],
        );
        return () =>
          this.#deliver(
            'job:register-workers-ok',
            { response: { held } },
            correlationId,
          );
      }
      case 'job:claim': {
        const offer = this.#offered.shift();
        if (offer === undefined) throw new Error('no job waits');
        const { reply, arrivedIn } = offer;
        const deliver = (response: JobClaimReply) => () =>
          this.#deliver('job:claimed', { response }, correlationId, arrivedIn);
        // One that is no claimed job is of none that anybody holds.
        if (faultOf('JobClaimReply', reply) !== undefined)
          return deliver(reply);
        const job = { ...reply.job, worker: sent.payload.worker };
        this.hold(job);
        return deliver({ ...reply, job });
      }
      case 'job:settle': {
        const { jobId } = sent.payload;
        const job = this.#held.get(jobId);
        if (job !== undefined) {
          this.#held.delete(jobId);
          this.#over.set(jobId, {
            accepted: true,
            job: ended(job, sent.payload),
          });
        }
        const response = this.#endAnswers.shift() ?? this.#over.get(jobId);
        if (response === undefined) throw new Error(`nobody holds ${jobId}`);
        return () =>
          this.#deliver('job:settle-ok', { response }, correlationId);
      }
      case 'job:status-requested': {
        const response = this.#held.get(sent.payload.jobId);
        if (response === undefined)
          throw new Error(`nobody holds ${sent.payload.jobId}`);
        return () =>
          this.#deliver('job:status-result', { response }, correlationId);
      }
      case 'mark:commit': {
        const annotationIds = sent.payload.annotations.map(({ id }) => id);
        // Fewer than none is no count.
        const persisted = unreadable ? -1 : annotationIds.length;
        return () =>
          this.#deliver(
            'mark:commit-ok',
            { response: { persisted, annotationIds } },
            correlationId,
          );
      }
      default:
        throw new Error(`nothing here answers ${sent.channel}`);
    }
  }
}

// ── A worker's claims, read ──────────────────────────────────────────────

/** Let what is ready to run, run. The clock is held, so this takes no time. */
export const turn = (): Promise<unknown> => vi.advanceTimersByTimeAsync(0);

/** The one at `index` of `items`, which a test has come to know is there. */
export function nth<T>(items: readonly T[], index: number): T {
  const item = items[index];
  if (item === undefined)
    throw new Error(`there is none at ${index}, of ${items.length}`);
  return item;
}

/** The id of the trace a `traceparent` names. */
export const traceIdOf = (
  traceparent: string | undefined,
): string | undefined => traceparent?.split('-')[1];

/** A worker's claims and all they have handed out. */
export interface Reading {
  readonly worker: Worker;
  readonly claims: ClaimsObservable;
  readonly held: HeldJob[];
  readonly refusals: ClaimRefusal[];
  readonly stalls: HeldJobStall[];
  /** Whether each that the claims are read by was told that they have ended. */
  readonly ended: { claims: boolean; refused: boolean; stalled: boolean };
  readonly failure: () => unknown;
  readonly unsubscribe: () => void;
  /** The job the claims handed out last. */
  readonly latest: () => HeldJob;
}

/** Read the claims of `worker`, keeping what it comes to hold and what it is told beside that. */
export function reading(
  world: World,
  worker = new Worker(EVERYTHING),
  options: ClaimOptions = {},
): Reading {
  const claims = new ClaimsObservable(world.roster, worker, options);
  const held: HeldJob[] = [];
  const refusals: ClaimRefusal[] = [];
  const stalls: HeldJobStall[] = [];
  const over = { claims: false, refused: false, stalled: false };
  let failure: unknown;
  claims.refused$.subscribe({
    next: (refusal) => refusals.push(refusal),
    complete: () => {
      over.refused = true;
    },
  });
  claims.stalled$.subscribe({
    next: (stall) => stalls.push(stall),
    complete: () => {
      over.stalled = true;
    },
  });
  const subscription = claims.subscribe({
    next: (job) => held.push(job),
    error: (error) => {
      failure = error;
    },
    complete: () => {
      over.claims = true;
    },
  });
  return {
    worker,
    claims,
    held,
    refusals,
    stalls,
    ended: over,
    failure: () => failure,
    unsubscribe: () => subscription.unsubscribe(),
    latest: () => nth(held, held.length - 1),
  };
}

/** Read a worker's claims, and hold the one job `world` offers it. */
export async function holding(
  world: World,
  options: ClaimOptions = {},
  job = running('job-1'),
): Promise<Reading & { readonly job: HeldJob }> {
  world.offer(job);
  const read = reading(world, undefined, options);
  await turn();
  return { ...read, job: read.latest() };
}

/** Complete a held `mark` job that found nothing. A completion is its verb's, so the verb is narrowed first. */
export function finish(job: HeldJob): Promise<JobReply> {
  if (job.jobType !== 'mark') throw new Error(`${job.jobId} is not a mark job`);
  return job.complete({ found: 0 });
}
