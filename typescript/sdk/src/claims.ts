/**
 * A worker's side of the job queue: `job.claim`.
 *
 * A worker is any party that takes jobs and says how each one went. What it
 * promises the dispatcher, and everyone who follows a job, is
 * protocol/contract/WORKER-CONTRACT.md; this file is that contract for
 * TypeScript, and the worker conformance suite (protocol/conformance/worker)
 * holds it on the wire.
 *
 * THE MODEL. A worker asks the queue at every moment it becomes idle, and
 * never otherwise. `job:claim` carries the jobs it takes; the dispatcher
 * answers with the next pending job that matches one of them, or declines.
 * Queue state is the truth, and no message carries correctness. The idle
 * moments:
 *
 *   - its claims are first read, once the stream is open;
 *   - it settles the job it holds, immediately, with no timer;
 *   - a matching `job:queued` arrives while it holds nothing;
 *   - the stream opens again: every edge into `open` after the first.
 *
 * `job:queued` is a WAKE-UP with no memory. While the worker holds nothing it
 * causes a claim; while a claim is in flight it sets a bit that earns exactly
 * one more claim, so a wake-up cannot be lost in that window; while a job is
 * held it is ignored, because the settle claims. The check of a wake-up is a
 * PRE-FILTER: an announcement carries the job description less its input, so
 * the worker asks its own claim's question of it, `jobMatchesFilter`, the
 * comparison the dispatcher makes, and does not spend a round trip to be
 * declined.
 *
 * A HELD JOB owns its lifecycle. It says its own start, progress and
 * checkpoints, and it settles once: `complete`, `fail` and `cancel` each say
 * the outcome and release the job in one call, so a worker cannot say one
 * and forget the other.
 *
 * A HELD JOB COMMITS FOR ITSELF. `commit` sends a batch of annotations to the
 * record, citing the job, and resolves once the batch is established: the
 * record acknowledged it, or, when no acknowledgement came, answered that
 * the batch's last annotation is on the resource. The job remembers the
 * weakest of what its commits observed and states it when it settles, so a
 * worker says neither which job a batch is for nor how its commits went.
 *
 * EACH JOB HAS A TRACE OF ITS OWN (WORKER-CONTRACT T1). A claim is made in no
 * trace, whatever span is active where the idle moment came: the settle of
 * the job before it runs inside that job's span, and a claim made there would
 * put every later job in the first job's trace. The job a claim is answered
 * with is handed to its reader in the trace its reply arrived in, read as
 * W3C trace context whatever propagation is set up (`continuedTrace`), which
 * is the claim's own once the dispatcher has answered in it: so the span a
 * worker opens around a job, and every message the job sends, continue the
 * trace that began with its claim. A reply sent under no trace is delivered
 * in the trace of the span the transport received it in, which has no
 * parent, when the installed tracer's sampler recorded it, and its job
 * continues that trace. A reply delivered in no trace has one begun for its
 * job as it is read, a fresh, unsampled one (`beginTrace`), which is no
 * claim's and no other job's, so every message the job sends is in a trace
 * all the same. The held job states its trace too (`trace`), always one, as
 * a value, for what is done for the job where the hand-over does not reach.
 */

import { Observable, type Subscriber, type Subscription } from 'rxjs';
import {
  BusRequestError,
  HELD_JOB_STALL_CHECK_MS,
  HELD_JOB_STALL_MS,
  JOB_CLAIM_TIMEOUT_MS,
  MARK_COMMIT_TIMEOUT_MS,
  Bus,
  Refused,
  busRequestCodeByWireCode,
  isObject,
  isString,
  jobMatchesFilter,
  KeptForFirstReader,
  membersOf,
  readOfShape,
  said,
  unrecognizedFailureCode,
} from '@xynolog/core';
import type {
  Annotation,
  AnnotationId,
  BusPrimitive,
  ClaimOptions,
  ClaimRefusal,
  EventMap,
  Fault,
  HeldJobRecord,
  HeldJobStall,
  Instrument,
  JobCheckpoint,
  JobFailure,
  JobFilter,
  JobId,
  JobReached,
  JobType,
  ResourceId,
  TraceCarrier,
  WorkerVitals,
  components,
  MarkJobResult,
  YieldJobResult,
  JobProgress,
  DurabilityEvidence,
  FailureClass,
} from '@xynolog/core';
import {
  beginTrace,
  continuedTrace,
  withTraceparent,
  withoutTrace,
} from '@xynolog/observability';
import { doneWith } from './instrument';
import { JOB_PARAMS_SCHEMAS } from './job-params';
import {
  JOB_CLAIM_CHANNELS,
  type JobCommitChannelsOperation,
} from './worker-channels';

/** The job a `job:claimed` reply carries, running under this worker: the spec's `JobRunning`. */
type ClaimedJob = EventMap['job:claimed']['response'];

/**
 * How weak each observation of a commit is, as evidence that the batch is on
 * the record. The two a commit is not established by are equally weak: one
 * says the question was refused, the other that nobody answered it, and
 * neither says more than the other.
 */
const WEAKNESS: Record<DurabilityEvidence, number> = {
  acknowledged: 0,
  'probe-confirmed': 1,
  'probe-refused': 2,
  'probe-unreachable': 2,
};

/**
 * The codes of a request its service refused: every one a failure reply gives
 * but `peer-unavailable`'s, the gateway's word that no service is connected to
 * answer.
 */
const REFUSALS: ReadonlySet<string> = new Set(
  [unrecognizedFailureCode, ...Object.values(busRequestCodeByWireCode)].filter(
    (code) => code !== busRequestCodeByWireCode['peer-unavailable'],
  ),
);

/**
 * Whether the queue runs a failure of each class again while its job has
 * retries left. `deterministic`: the same request cannot succeed on a second
 * attempt. `withheld`: the provider withholds its answer to the same request
 * again. Every class the spec names is answered here, and one it comes to
 * name does not compile until it is.
 */
const RETRIED: Record<FailureClass, boolean> = {
  transient: true,
  deterministic: false,
  withheld: false,
};

/**
 * Will this failure be put back in the queue for another attempt?
 *
 * Two places need the answer and they must never disagree: the dispatcher's
 * queue acts on it, and the worker reports it on `job:fail` as `willRetry`,
 * so a follower of the job knows whether the failure it just saw is the end.
 * Each language has one implementation, and protocol/specs/src/jobs/retry-cases.json
 * is the table all of them answer alike. The worker reads the budget off the
 * record it claimed, and `retryCount` changes only when the dispatcher fails
 * the attempt, so the two evaluations see the same numbers.
 *
 * A failure known to be deterministic and an answer the provider withheld
 * are not retried, whatever budget is left (`RETRIED`). A failure of no
 * stated class is retried as a transient one is.
 */
export function willRetryAfter(
  budget: Pick<
    components['schemas']['JobMetadata'],
    'retryCount' | 'maxRetries'
  >,
  failureClass?: FailureClass,
): boolean {
  return (
    (failureClass === undefined || RETRIED[failureClass]) &&
    budget.retryCount < budget.maxRetries
  );
}

/** Which attempt a claimed job's is, 1-based. */
const attemptOf = (
  metadata: Pick<components['schemas']['JobMetadata'], 'retryCount'>,
): number => metadata.retryCount + 1;

/** The params a job of `T` takes, as its verb's schema states them. */
type JobParamsOf<T extends JobType> =
  components['schemas'][(typeof JOB_PARAMS_SCHEMAS)[T]];

interface Held<T extends JobType, R> extends Readonly<
  Omit<HeldJobRecord, 'jobType'>
> {
  readonly jobType: T;
  /** The job as its claim hands it, whole. */
  readonly record: HeldJobRecord;
  /**
   * The job's params as the worker read them: its verb's schema
   * (`MarkJobParams` for `mark`, `GenerationJobParams` for `yield`), without
   * what the dispatcher adds (WORKER-CONTRACT R3). Read them here, never by
   * reading `params` again.
   */
  readonly description: JobParamsOf<T>;
  /** Which attempt this is, 1-based. Every lifecycle message states it. */
  readonly attempt: number;
  /** The annotation the job is anchored to: the one a `yield` job's context is focused on. */
  readonly annotationId: AnnotationId | undefined;
  /**
   * The trace the job is run in: the W3C carrier of the trace its reply
   * arrived in, or, for a reply that arrived in none, of a trace of its own
   * begun as the reply was read (WORKER-CONTRACT T1), so always one. The job
   * is handed to its reader in that trace already. This is the same trace
   * as a value, for what is done for the job where that hand-over does not
   * reach.
   */
  readonly trace: TraceCarrier;
  /** Aborted when a cancellation names this job. The work stops where it can, and the worker says `cancel`. */
  readonly cancelled: AbortSignal;
  /** Whether the job has been settled: completed, failed or cancelled. */
  readonly settled: boolean;

  /**
   * `job:start`: the job's first message, said once.
   *
   * This, `commit`, `complete` and `fail` each take what the worker did it
   * with, as an `instrument`. Each sends what that call was given, and none is
   * kept for the next (WORKER-CONTRACT L9).
   */
  start(instrument?: Instrument[]): Promise<void>;
  /** `job:report-progress`. Counts as activity. */
  progress(progress: JobProgress): Promise<void>;
  /** `job:checkpoint`: what a later attempt resumes from. Counts as activity. */
  checkpoint(checkpoint: JobCheckpoint): Promise<void>;
  /** `mark:commit` for this job: resolves once the batch is established. */
  commit(
    resourceId: ResourceId,
    annotations: readonly Annotation[],
    instrument?: Instrument[],
  ): Promise<void>;
  /** Settle: `job:complete`, with the result this job's verb reports, and how its commits were established. */
  complete(result: R, instrument?: Instrument[]): Promise<void>;
  /**
   * Settle: `job:fail`. It says whether the queue will retry, from the
   * record's budget and the failure's class, and what a commit that was not
   * established observed.
   */
  fail(
    error: string,
    failure?: JobFailure,
    instrument?: Instrument[],
  ): Promise<void>;
  /** Settle: `job:cancel`, once the work has stopped for a cancellation. */
  cancel(reached?: JobReached): Promise<void>;
}

/** A `mark` job this worker holds. */
export type HeldMarkJob = Held<'mark', MarkJobResult>;
/** A `yield` job this worker holds. */
export type HeldYieldJob = Held<'yield', YieldJobResult>;
/**
 * A job this worker holds, from its claim until it settles it. Each settle
 * call says the outcome and releases the job together; a second is refused.
 * A settle the gateway did not take still releases the job, and rejects.
 */
export type HeldJob = HeldMarkJob | HeldYieldJob;

/** What the dispatcher adds to the params a job's caller sent: the members `JobParams` states. */
const DISPATCHER_ADDS = membersOf('JobParams');

/** `value` as the job params schema `schema` reads it, or its first fault there. */
function readAs<S extends (typeof JOB_PARAMS_SCHEMAS)[JobType]>(
  schema: S,
  value: unknown,
): { read: components['schemas'][S] } | { fault: Fault } {
  const reading = readOfShape({ ref: schema }, value);
  // With no fault, what is read holds every member `schema` requires, each as it states.
  return 'fault' in reading
    ? reading
    : { read: reading.read as components['schemas'][S] };
}

/** A claimed job's params, read as its verb's, and the annotation the job is anchored to. */
type ParamsRead =
  | {
      jobType: 'mark';
      description: JobParamsOf<'mark'>;
      annotationId: undefined;
    }
  | {
      jobType: 'yield';
      description: JobParamsOf<'yield'>;
      annotationId: AnnotationId | undefined;
    };

/**
 * A claimed job's params read as its job type's schema, with what the
 * dispatcher adds left out (WORKER-CONTRACT R3): the held job's
 * `description`, and the annotation the job is anchored to, the one a
 * `yield` job's context is focused on; or what its `job:fail` says of the
 * first fault. A `yield` job focused on a resource is anchored to none, and
 * so is a `mark` job.
 */
function paramsRead(
  jobType: JobType,
  params: ClaimedJob['params'],
): ParamsRead | { error: string } {
  const sent = Object.fromEntries(
    Object.entries(params).filter(([name]) => !DISPATCHER_ADDS.includes(name)),
  );
  const refused = (fault: Fault) => ({
    error: `the params of a \`${jobType}\` job are not \`${JOB_PARAMS_SCHEMAS[jobType]}\`'s: ${said(fault)}`,
  });
  if (jobType === 'mark') {
    const reading = readAs(JOB_PARAMS_SCHEMAS.mark, sent);
    return 'fault' in reading
      ? refused(reading.fault)
      : { jobType, description: reading.read, annotationId: undefined };
  }
  const reading = readAs(JOB_PARAMS_SCHEMAS.yield, sent);
  if ('fault' in reading) return refused(reading.fault);
  const { focus } = reading.read.context;
  return {
    jobType,
    description: reading.read,
    annotationId: focus.kind === 'annotation' ? focus.annotation.id : undefined,
  };
}

/** What a held job's messages name it by. `job:cancel` carries this and no more. */
interface Named<T extends JobType> {
  resourceId: ResourceId;
  jobId: JobId;
  jobType: T;
  annotationId?: AnnotationId;
}

/** What a held job asks of the loop that claimed it. */
interface Holder {
  /** One of the job's messages, sent in `trace`, the job's, unless the active span is of that trace (WORKER-CONTRACT T1). */
  emit<K extends keyof EventMap>(
    channel: K,
    payload: EventMap[K],
    trace: TraceCarrier,
  ): Promise<unknown>;
  /**
   * One of a commit's requests, sent in `trace`, the job's, unless the active
   * span is of that trace (WORKER-CONTRACT T1), and awaited for
   * `markCommitTimeoutMs`. It fails as `Bus.request` fails.
   */
  request<Op extends JobCommitChannelsOperation>(
    operation: Op,
    payload: EventMap[Op],
    trace: TraceCarrier,
  ): Promise<unknown>;
  /** The work showed it is alive. */
  active(): void;
  /** `job` is settled, and no longer held. */
  released(job: { readonly jobId: JobId }, completed: boolean): void;
}

class HeldJobOf<T extends JobType, R> implements Held<T, R> {
  readonly record: HeldJobRecord;
  readonly attempt: number;
  readonly annotationId: AnnotationId | undefined;
  readonly trace: TraceCarrier;
  readonly cancelled: AbortSignal;
  private readonly cancellation = new AbortController();
  private state: 'claimed' | 'begun' | 'settled' = 'claimed';
  /**
   * The weakest of what this job's commits observed, across every batch and
   * every resource it committed on: the strongest thing still true of the
   * job as a whole. None until a batch is committed, and never a default: a
   * job that commits nothing states nothing.
   */
  private durability: DurabilityEvidence | undefined;

  constructor(
    readonly jobType: T,
    claimed: ClaimedJob,
    /** Its params, read as its verb's. */
    readonly description: JobParamsOf<T>,
    /** The annotation the job is anchored to, read from its params. */
    annotationId: AnnotationId | undefined,
    private readonly holder: Holder,
    /** The trace the reply that carried `claimed` arrived in, or the one begun for it. */
    trace: TraceCarrier,
    /** The completion this job's verb states, from what every lifecycle message carries and its result. */
    private readonly completion: (
      said: Named<T> & { attempt: number },
      result: R,
    ) => EventMap['job:complete'],
  ) {
    const { metadata, params } = claimed;
    this.record = {
      jobId: metadata.id,
      jobType,
      resourceId: params.resourceId,
      params,
      // Both appear on the claimed record once an attempt has checkpointed. Absent, each reads as none.
      completedUnits: metadata.completedUnits ?? [],
      unitCursors: metadata.unitCursors ?? {},
      retryCount: metadata.retryCount,
      maxRetries: metadata.maxRetries,
    };
    this.attempt = attemptOf(metadata);
    this.annotationId = annotationId;
    this.trace = trace;
    this.cancelled = this.cancellation.signal;
  }

  get jobId(): HeldJobRecord['jobId'] {
    return this.record.jobId;
  }

  get resourceId(): HeldJobRecord['resourceId'] {
    return this.record.resourceId;
  }

  get params(): HeldJobRecord['params'] {
    return this.record.params;
  }

  get completedUnits(): HeldJobRecord['completedUnits'] {
    return this.record.completedUnits;
  }

  get unitCursors(): HeldJobRecord['unitCursors'] {
    return this.record.unitCursors;
  }

  get retryCount(): HeldJobRecord['retryCount'] {
    return this.record.retryCount;
  }

  get maxRetries(): HeldJobRecord['maxRetries'] {
    return this.record.maxRetries;
  }

  get settled(): boolean {
    return this.state === 'settled';
  }

  /** A cancellation named this job. One that arrives after the settle signals nothing. */
  signalCancellation(): void {
    if (this.state !== 'settled') this.cancellation.abort();
  }

  private get named(): Named<T> {
    return {
      resourceId: this.resourceId,
      jobId: this.jobId,
      jobType: this.jobType,
      ...(this.annotationId ? { annotationId: this.annotationId } : {}),
    };
  }

  /** What every lifecycle message but a cancel carries. */
  private get identity(): Named<T> & { attempt: number } {
    return { ...this.named, attempt: this.attempt };
  }

  private unsettled(saying: string): void {
    if (this.state === 'settled')
      throw new Error(
        `Job ${this.jobId} is already settled: it cannot say ${saying}`,
      );
  }

  async start(instrument?: Instrument[]): Promise<void> {
    this.unsettled('job:start');
    if (this.state !== 'claimed')
      throw new Error(
        `job:start is a held job's first message, said once: job ${this.jobId} has already said more`,
      );
    this.state = 'begun';
    await this.holder.emit(
      'job:start',
      { ...this.identity, ...doneWith(instrument) },
      this.trace,
    );
  }

  async progress(progress: JobProgress): Promise<void> {
    this.unsettled('job:report-progress');
    this.state = 'begun';
    this.holder.active();
    await this.holder.emit(
      'job:report-progress',
      {
        ...this.identity,
        percentage: progress.percentage,
        progress: {
          ...progress,
          ...(this.annotationId ? { annotationId: this.annotationId } : {}),
        },
      },
      this.trace,
    );
  }

  async checkpoint(checkpoint: JobCheckpoint): Promise<void> {
    this.unsettled('job:checkpoint');
    this.state = 'begun';
    this.holder.active();
    await this.holder.emit(
      'job:checkpoint',
      {
        jobId: this.jobId,
        ...checkpoint,
      },
      this.trace,
    );
  }

  /**
   * Send a batch to the record and WAIT for the record to say it has it. The
   * gateway taking the message says nothing of the record: a record that is
   * down discards a batch the gateway accepted, and a job that counted the
   * batch as done would report work that never landed.
   *
   * A commit the record does not acknowledge in time is not thereby lost. If
   * the gateway goes down after the record appended the batch, the
   * acknowledgement cannot be routed, and a job failed on that would be
   * failed over annotations that are on the record. So the outcome follows
   * what the record holds, and not the arrival of a message: the record is
   * asked. A batch is never sent a second time to find out. That would double
   * the work, and where the acknowledgement was lost because the gateway is
   * down, the second commit would only time out as the first did.
   *
   * A commit that was not established fails as its unanswered request did,
   * with that request's own failure. What was observed leaves by the job's
   * settle, the one place it can still be told.
   */
  async commit(
    resourceId: ResourceId,
    annotations: readonly Annotation[],
    instrument?: Instrument[],
  ): Promise<void> {
    this.unsettled('mark:commit');
    const last = annotations.at(-1);
    // A batch of no annotations is no commit: there is nothing to establish.
    if (last === undefined) return;
    try {
      await this.holder.request(
        'mark:commit',
        {
          resourceId,
          annotations: [...annotations],
          jobId: this.jobId,
          ...doneWith(instrument),
        },
        this.trace,
      );
    } catch (error) {
      // The record's refusal, and every other failure of the request, is the
      // commit's failure as it is. Only an acknowledgement that did not
      // arrive leaves what the record holds unknown.
      if (!(error instanceof BusRequestError) || error.code !== 'bus.timeout')
        throw error;
      const observed = await this.askWhetherRecorded(resourceId, last.id);
      this.observe(observed);
      if (observed !== 'probe-confirmed') throw error;
      return;
    }
    this.observe('acknowledged');
  }

  /**
   * Is the annotation on the resource? Asked of the LAST annotation of a
   * batch nobody acknowledged, and that is enough: the record appends a batch
   * in order and stops at the first annotation it cannot append
   * (WORKER-CONTRACT A5), so the last being there says every one before it
   * is. One question, where asking of each would be a round trip for each
   * annotation.
   *
   * Every answer but the annotation fails the commit, and the asymmetry is
   * deliberate. The record appends only the annotations it does not hold, so
   * a job retried over a batch that had landed costs one more run of the
   * batch's unit; a wrong "it is there" loses the batch silently, which is
   * what the acknowledgement exists to prevent. A question nobody answered is
   * neither yes nor no. It is said as its own observation, and it does not
   * establish the commit.
   */
  private async askWhetherRecorded(
    resourceId: ResourceId,
    annotationId: AnnotationId,
  ): Promise<Exclude<DurabilityEvidence, 'acknowledged'>> {
    try {
      await this.holder.request(
        'browse:annotation-requested',
        { resourceId, annotationId },
        this.trace,
      );
      return 'probe-confirmed';
    } catch (error) {
      // A refusal is an answer, and not the annotation, so it does not
      // establish the commit: the job says what was observed, and its reader
      // judges. Read from the code the error carries, never by its class: a
      // second copy of @xynolog/core anywhere in the tree makes a class check
      // fail, and silently, so that a refusal is said as "nobody answered",
      // the one distinction this observation exists to make.
      return isObject(error) && isString(error.code) && REFUSALS.has(error.code)
        ? 'probe-refused'
        : 'probe-unreachable';
    }
  }

  /** Remember `evidence` if it is weaker than what is remembered. Of two equally weak, the first seen is kept. */
  private observe(evidence: DurabilityEvidence): void {
    if (
      this.durability === undefined ||
      WEAKNESS[evidence] > WEAKNESS[this.durability]
    )
      this.durability = evidence;
  }

  complete(result: R, instrument?: Instrument[]): Promise<void> {
    return this.settle('job:complete', true, () => ({
      ...this.completion(this.identity, result),
      ...doneWith(instrument),
      ...(this.durability === undefined ? {} : { durability: this.durability }),
    }));
  }

  fail(
    error: string,
    failure: JobFailure = {},
    instrument?: Instrument[],
  ): Promise<void> {
    return this.settle('job:fail', false, () => ({
      ...this.identity,
      error,
      ...failure,
      ...doneWith(instrument),
      // Stated only when a commit was not established: what is weaker than
      // any observation that establishes one. Otherwise the failure says
      // nothing of the job's commits.
      ...(this.durability !== undefined &&
      WEAKNESS[this.durability] > WEAKNESS['probe-confirmed']
        ? { durability: this.durability }
        : {}),
      willRetry: willRetryAfter(this, failure.failureClass),
    }));
  }

  cancel(reached: JobReached = {}): Promise<void> {
    return this.settle('job:cancel', false, () => ({
      ...this.named,
      ...reached,
    }));
  }

  /**
   * Say the outcome and release the job, together. The job is settled from
   * the moment it is asked to, so a second settle is refused while the first
   * is on its way; and it is released whether or not the gateway took the
   * message, because a worker that could not say its outcome must still go on
   * claiming. The dispatcher's sweep concludes a job whose outcome never
   * arrived.
   */
  private async settle<K extends 'job:complete' | 'job:fail' | 'job:cancel'>(
    channel: K,
    completed: boolean,
    payload: () => EventMap[K],
  ): Promise<void> {
    this.unsettled(channel);
    this.state = 'settled';
    try {
      await this.holder.emit(channel, payload(), this.trace);
    } finally {
      this.holder.released(this, completed);
    }
  }
}

/**
 * Hold the job a claim was answered with, as its verb's, with its params as
 * `read` reads them, in `trace`, the trace its reply arrived in. A reply that
 * lacks a member its schema requires never reaches here, refused by its
 * request (WORKER-CONTRACT C9), and neither does one whose params are not
 * its job type's (R3).
 */
function heldJob(
  claimed: ClaimedJob,
  read: ParamsRead,
  holder: Holder,
  trace: TraceCarrier,
): HeldJobOf<'mark', MarkJobResult> | HeldJobOf<'yield', YieldJobResult> {
  switch (read.jobType) {
    case 'mark':
      return new HeldJobOf(
        'mark',
        claimed,
        read.description,
        read.annotationId,
        holder,
        trace,
        (said, result: MarkJobResult) => ({ ...said, result }),
      );
    case 'yield':
      return new HeldJobOf(
        'yield',
        claimed,
        read.description,
        read.annotationId,
        holder,
        trace,
        (said, result: YieldJobResult) => ({ ...said, result }),
      );
  }
}

type AnyHeldJob = ReturnType<typeof heldJob>;

/** The error of a job failed because its worker stopped, and not because the work failed. */
const STOPPED_WHILE_HELD = 'The worker stopped while it held the job';
type ClaimOutcome =
  | { job: AnyHeldJob }
  // A job whose params are not its job type's, failed at once and never run (WORKER-CONTRACT R3).
  | { failed: true }
  | { declined: true }
  | { refused: ClaimRefusal };

/** One worker's claiming, from the first read of its claims until it stops. */
class ClaimLoop implements Holder {
  readonly refused = new KeptForFirstReader<ClaimRefusal>();
  readonly stalled = new KeptForFirstReader<HeldJobStall>();

  private phase: 'unread' | 'claiming' | 'stopped' = 'unread';
  private reader: Subscriber<HeldJob> | undefined;
  private subscriptions: Subscription[] = [];
  /**
   * The reading of each `job:claimed` that arrives, for the trace it arrived
   * in. It outlives a stop while a claim is in flight, so a job its answer
   * carries is failed in that trace too.
   */
  private arrivals: Subscription | null = null;
  private stallCheck: ReturnType<typeof setInterval> | undefined;
  private stopping: Promise<void> | undefined;
  private held: AnyHeldJob | null = null;
  /** The held job a stall has been reported for: a stall is reported once. */
  private stallReported: AnyHeldJob | null = null;
  // The loop's two bits: one claim in flight at a time, and a wake-up that
  // arrived during it, honoured with exactly one more claim.
  private claimInFlight = false;
  private wakePending = false;
  /**
   * The trace each `job:claimed` that arrived during the claim in flight
   * arrived in, by the job it names, or one begun for it there when it
   * arrived in none. A frame is delivered inside the span of its arrival,
   * and the claim's answer is read after it, where that span is no longer
   * active: so the trace is kept here, at the delivery, for the job that is
   * held from the answer. By the job, because every worker's
   * reply reaches a stream that names the channel, and a job is claimed by
   * one.
   */
  private readonly arrivedIn = new Map<string, TraceCarrier>();

  // Epoch milliseconds here; ISO in a snapshot.
  private lastQueuedEventAt: number | null = null;
  private lastClaimAt: number | null = null;
  private lastFinishedAt: number | null = null;
  private lastActivityAt: number | null = null;
  private heldSince: number | null = null;
  private jobsCompleted = 0;

  private readonly accepts: JobFilter[];
  private readonly jobClaimTimeoutMs: number;
  private readonly heldJobStallMs: number;
  private readonly heldJobStallCheckMs: number;
  private readonly markCommitTimeoutMs: number;

  constructor(
    private readonly bus: BusPrimitive,
    private readonly wire: Bus,
    options: ClaimOptions,
  ) {
    this.accepts = options.accepts;
    this.jobClaimTimeoutMs = options.jobClaimTimeoutMs ?? JOB_CLAIM_TIMEOUT_MS;
    this.heldJobStallMs = options.heldJobStallMs ?? HELD_JOB_STALL_MS;
    this.heldJobStallCheckMs =
      options.heldJobStallCheckMs ?? HELD_JOB_STALL_CHECK_MS;
    this.markCommitTimeoutMs =
      options.markCommitTimeoutMs ?? MARK_COMMIT_TIMEOUT_MS;
  }

  // ── what a held job asks ─────────────────────────────────────────────────

  emit<K extends keyof EventMap>(
    channel: K,
    payload: EventMap[K],
    trace: TraceCarrier,
  ): Promise<unknown> {
    return this.bus.emit(channel, payload, undefined, undefined, trace);
  }

  request<Op extends JobCommitChannelsOperation>(
    operation: Op,
    payload: EventMap[Op],
    trace: TraceCarrier,
  ): Promise<unknown> {
    return this.wire.request(
      operation,
      payload,
      this.markCommitTimeoutMs,
      undefined,
      trace,
    );
  }

  active(): void {
    this.lastActivityAt = Date.now();
  }

  released(job: { readonly jobId: JobId }, completed: boolean): void {
    if (this.held !== job) return;
    const now = Date.now();
    this.lastFinishedAt = now;
    this.lastActivityAt = now;
    this.heldSince = null;
    this.held = null;
    if (completed) this.jobsCompleted += 1;
    this.pull();
  }

  // ── the loop ─────────────────────────────────────────────────────────────

  read(reader: Subscriber<HeldJob>): () => void {
    if (this.phase !== 'unread') {
      reader.error(
        new Error(
          "A worker's claims are read once: this worker is already claiming, or has stopped",
        ),
      );
      return () => {};
    }
    const unnamed = JOB_CLAIM_CHANNELS.filter(
      (channel) => !this.bus.isSubscribed(channel),
    );
    if (unnamed.length > 0) {
      this.phase = 'stopped';
      this.refused.end();
      this.stalled.end();
      reader.error(
        new BusRequestError(
          `This transport's stream does not name ${unnamed.join(', ')}: a worker on it would never be answered, woken or told of a cancellation. Give the transport JOB_CLAIM_CHANNELS.`,
          'bus.unsubscribed',
          { channels: unnamed },
        ),
      );
      return () => {};
    }
    this.phase = 'claiming';
    this.reader = reader;

    // All three are read as they come, and not as their channels type them, as
    // every SDK's worker reads them: the comparison of an announcement with a
    // filter knows no field by name, so a job this SDK cannot type still wakes
    // a worker whose claim it matches. An announcement the transport refused
    // may have been of any job, so the worker asks the queue (C11); a refused
    // cancellation or reply cancels and answers nothing.
    this.subscriptions.push(
      this.bus.frames('job:queued').subscribe(({ payload: announced }) => {
        // Every announcement received is stamped, before any filtering.
        this.lastQueuedEventAt = Date.now();
        if (
          announced instanceof Refused ||
          this.accepts.some((filter) => jobMatchesFilter(filter, announced))
        )
          this.pull();
      }),
      // A cancellation is the held job's only when it names it.
      this.bus
        .frames('job:cancel-requested')
        .subscribe(({ payload: request }) => {
          if (request instanceof Refused) return;
          if (this.held !== null && request.jobId === this.held.jobId)
            this.held.signalCancellation();
        }),
    );
    // A reply that names no job is refused where the claim's answer is read (C9).
    this.arrivals = this.bus
      .frames('job:claimed')
      .subscribe(({ payload: reply, trace: deliveredIn }) => {
        if (reply instanceof Refused) return;
        const response: unknown = reply.response;
        const metadata = isObject(response) ? response['metadata'] : undefined;
        if (
          this.claimInFlight &&
          isObject(metadata) &&
          isString(metadata['id'])
        )
          this.arrivedIn.set(
            metadata['id'],
            deliveredIn === undefined
              ? beginTrace()
              : continuedTrace(deliveredIn),
          );
      });

    // The stream opening again is an edge into `open` after the first
    // observation. The first observation decides whether the first claim is
    // made now or waits for the stream to open: a claim on a closed stream
    // would only be refused here.
    let observed = false;
    let wasOpen = false;
    this.subscriptions.push(
      this.bus.state$.subscribe((state) => {
        const open = state === 'open';
        if (observed && open && !wasOpen) this.pull();
        observed = true;
        wasOpen = open;
      }),
    );

    this.stallCheck = setInterval(
      () => this.lookForStall(),
      this.heldJobStallCheckMs,
    );

    if (wasOpen) this.pull();
    return () => void this.stop();
  }

  /** One idle moment: ask once, or remember that we were asked to. */
  private pull(): void {
    if (this.phase !== 'claiming') return;
    // Holding a job: the settle claims. Nothing to remember.
    if (this.held !== null) return;
    if (this.claimInFlight) {
      this.wakePending = true;
      return;
    }
    this.claimInFlight = true;
    this.wakePending = false;
    // In no trace: the claim, and the reading of its answer.
    withoutTrace(
      () =>
        void this.claimNext().then((outcome) => {
          this.claimInFlight = false;
          this.arrivedIn.clear();
          if (this.phase !== 'claiming') {
            this.endArrivals();
            // Answered after the worker stopped: the job is this worker's at the
            // dispatcher, and nobody here will run it.
            // In the trace its reply arrived in, as every message a job sends (T1).
            if ('job' in outcome)
              void outcome.job.fail(STOPPED_WHILE_HELD).catch(() => {});
            return;
          }
          if ('job' in outcome) {
            const now = Date.now();
            this.lastClaimAt = now;
            this.lastActivityAt = now;
            this.heldSince = now;
            // A wake-up that arrived during the claim is moot: the settle claims.
            this.wakePending = false;
            this.held = outcome.job;
            // In the trace its reply arrived in.
            withTraceparent(outcome.job.trace, () =>
              this.reader?.next(outcome.job),
            );
            return;
          }
          // Failed at once, the job is settled: the worker goes on claiming.
          if ('failed' in outcome) {
            this.pull();
            return;
          }
          if ('refused' in outcome) this.refused.say(outcome.refused);
          if (this.wakePending) {
            this.wakePending = false;
            this.pull();
          }
        }),
    );
  }

  private async claimNext(): Promise<ClaimOutcome> {
    // A claim names fields of the job description, never a job id. A reply
    // with a fault as its schema's (no job id, no parameters, a job type that
    // is neither verb) is refused by the request (WORKER-CONTRACT C9), as
    // every SDK refuses it. One whose params are not its job type's is failed
    // here and never run (R3): params that are wrong are wrong at every attempt.
    let claimed: ClaimedJob;
    try {
      claimed = (
        await this.wire.request(
          'job:claim',
          { accepts: this.accepts },
          this.jobClaimTimeoutMs,
        )
      ).response;
    } catch (error) {
      if (error instanceof BusRequestError) {
        if (error.code === 'bus.none-pending') return { declined: true };
        return { refused: { code: error.code, message: error.message } };
      }
      return {
        refused: {
          code: null,
          message: error instanceof Error ? error.message : String(error),
        },
      };
    }
    const { metadata, params } = claimed;
    // The trace its reply arrived in, as the arrivals recorded it at its
    // delivery: a frame reaches every reader as it is delivered, the
    // arrivals among them, and the request resolves after.
    const trace = this.arrivedIn.get(metadata.id);
    if (trace === undefined)
      throw new Error(
        `the reply that carries job ${metadata.id} was never seen to arrive: the arrivals read every job:claimed before the claim's request resolves`,
      );
    const read = paramsRead(metadata.type, params);
    if ('error' in read) {
      const failureClass = 'deterministic';
      try {
        // In the trace its reply arrived in, as every message a job sends
        // (T1), whatever trace is active here.
        await this.emit(
          'job:fail',
          {
            resourceId: params.resourceId,
            jobId: metadata.id,
            jobType: metadata.type,
            attempt: attemptOf(metadata),
            error: read.error,
            failureClass,
            willRetry: willRetryAfter(metadata, failureClass),
          },
          trace,
        );
      } catch {
        // A failure the gateway did not take still settles the job here: the
        // worker goes on claiming, and the dispatcher's sweep concludes it.
      }
      return { failed: true };
    }
    return { job: heldJob(claimed, read, this, trace) };
  }

  private lookForStall(): void {
    const { held } = this;
    if (
      held === null ||
      held === this.stallReported ||
      this.lastActivityAt === null ||
      this.heldSince === null
    )
      return;
    const silentForMs = Date.now() - this.lastActivityAt;
    if (silentForMs <= this.heldJobStallMs) return;
    this.stallReported = held;
    this.stalled.say({
      jobId: held.jobId,
      jobType: held.jobType,
      heldSince: new Date(this.heldSince).toISOString(),
      lastActivityAt: new Date(this.lastActivityAt).toISOString(),
      silentForMs,
      thresholdMs: this.heldJobStallMs,
    });
  }

  stop(): Promise<void> {
    this.stopping ??= this.stopNow();
    return this.stopping;
  }

  private async stopNow(): Promise<void> {
    const { held } = this;
    this.phase = 'stopped';
    for (const subscription of this.subscriptions) subscription.unsubscribe();
    this.subscriptions = [];
    if (!this.claimInFlight) this.endArrivals();
    if (this.stallCheck !== undefined) clearInterval(this.stallCheck);
    // A job held and not settled is failed, on a best-effort basis, and not
    // left for the dispatcher's sweep of running jobs. The failure states no
    // class, so the record's retry budget decides what becomes of the job. It
    // is said in the job's trace (T1), not in that of whoever stopped.
    if (held !== null && !held.settled)
      await held.fail(STOPPED_WHILE_HELD).catch(() => {});
    this.refused.end();
    this.stalled.end();
    this.reader?.complete();
  }

  private endArrivals(): void {
    this.arrivals?.unsubscribe();
    this.arrivals = null;
  }

  vitals(): WorkerVitals {
    const iso = (at: number | null): string | null =>
      at === null ? null : new Date(at).toISOString();
    return {
      lastQueuedEventAt: iso(this.lastQueuedEventAt),
      lastClaimAt: iso(this.lastClaimAt),
      lastFinishedAt: iso(this.lastFinishedAt),
      lastActivityAt: iso(this.lastActivityAt),
      activeJob:
        this.held !== null && this.heldSince !== null
          ? {
              jobId: this.held.jobId,
              type: this.held.jobType,
              since: new Date(this.heldSince).toISOString(),
            }
          : null,
      jobsCompleted: this.jobsCompleted,
    };
  }
}

/**
 * A worker's claims, from `job.claim`: each job the worker comes to hold,
 * one at a time. The next is claimed when the one held is settled.
 *
 * Claiming begins when the claims are first read (subscribed to), and they
 * are read once: one worker holds one job at a time. It ends when the reader
 * stops reading or `stop()` is called, and a job still held then is failed.
 *
 * `bus` is the transport whose frames wake the worker, and `wire` the typed
 * bus over it that its claims and a held job's requests are asked through.
 */
export class ClaimsObservable extends Observable<HeldJob> {
  private readonly loop: ClaimLoop;

  constructor(bus: BusPrimitive, wire: Bus, options: ClaimOptions) {
    const loop = new ClaimLoop(bus, wire, options);
    super((reader) => loop.read(reader));
    this.loop = loop;
  }

  /**
   * Claims refused for a reason the worker's host must judge. See
   * `ClaimRefusal`. Its first reader is given the latest
   * `ERRORS_KEPT_FOR_FIRST_READER_COUNT` refused before it came, in order;
   * it ends when the claiming does, and what is still kept then is dropped.
   */
  get refused$(): Observable<ClaimRefusal> {
    return this.loop.refused.said$;
  }

  /**
   * A held job that has shown no activity for `heldJobStallMs`, reported
   * once. Its first reader is given the latest
   * `ERRORS_KEPT_FOR_FIRST_READER_COUNT` reported before it came, in order;
   * it ends when the claiming does, and what is still kept then is dropped.
   */
  get stalled$(): Observable<HeldJobStall> {
    return this.loop.stalled.said$;
  }

  /** What this worker can say of itself now. */
  vitals(): WorkerVitals {
    return this.loop.vitals();
  }

  /**
   * Stop claiming. A job still held is failed, and this resolves once that
   * has been said, or could not be. A reader that stops reading stops the
   * claiming the same way, without waiting.
   */
  stop(): Promise<void> {
    return this.loop.stop();
  }
}
