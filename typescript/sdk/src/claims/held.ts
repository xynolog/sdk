/** A job a worker holds, from its claim until its attempt is over. */

import {
  BusRequestError,
  requestFailureCode,
  sendingTrace,
} from '@xynolog/core';
import type {
  Annotation,
  Bus,
  EventMap,
  Fault,
  HeldJobRecord,
  Instrument,
  Job,
  JobAttempt,
  JobCheckpoint,
  JobClaimReply,
  JobFailure,
  JobId,
  JobProgress,
  JobReached,
  JobReply,
  JobResult,
  JobSettleCommand,
  JobType,
  MarkJobResult,
  ResourceId,
  TraceCarrier,
  YieldJobResult,
  components,
} from '@xynolog/core';
import { beginTrace } from '@xynolog/observability';
import { doneWith } from '../instrument';
import { notItsVerbs, paramsAs } from '../job-description';
import { JOB_PARAMS_SCHEMAS } from '../job-params';
import type { JobCommitChannelsOperation } from '../worker-channels';
import { End, follows, jobError, pause, type Ended } from './ending';
import type { At, Own } from './worker';

/** The params a job of `T` takes, as its verb's schema states them. */
type JobParamsOf<T extends JobType> =
  components['schemas'][(typeof JOB_PARAMS_SCHEMAS)[T]];

const closed = (message: string): BusRequestError =>
  new BusRequestError(message, 'bus.closed');

// ── The attempt, as its worker's claims know it ──────────────────────────

/**
 * The attempt a worker has in hand: what its messages name it by, how the job
 * stands as far as it knows, and its end once it has one.
 */
export class Holding {
  readonly record: HeldJobRecord;
  /** The trace the reply that handed the job over arrived in, or the one begun for it when that reply arrived in none. */
  readonly trace: TraceCarrier;
  /** Aborted once the work should stop: a stop was asked for, or the attempt is over. */
  readonly #cancellation = new AbortController();
  /** Aborted as the attempt is given its end, which ends each commit of it that waits for the record. */
  readonly #settlement = new AbortController();
  /** Of the last copy taken of the job. */
  #revision: number;
  #end: { readonly said: End; readonly completes: boolean } | null = null;
  /** The call that waits for the answer to the end. */
  #waits: {
    resolve(reply: JobReply): void;
    reject(refusal: unknown): void;
  } | null = null;
  stallReported = false;

  constructor({ job, context }: JobClaimReply, trace: TraceCarrier) {
    const { metadata, params, attempt, cancelRequested } = job;
    this.trace = trace;
    this.#revision = metadata.revision;
    this.record = {
      jobId: metadata.id,
      jobType: metadata.type,
      resourceId: params.resourceId,
      // What a `yield` job is to make its resource from stands beside the
      // job, and is held with the rest of its parameters (R1).
      params: context === undefined ? params : { ...params, context },
      attempt,
      // Both appear on the metadata once an attempt has checkpointed. Absent, each is none.
      completedUnits: metadata.completedUnits ?? [],
      unitCursors: metadata.unitCursors ?? {},
      retryCount: metadata.retryCount,
      maxRetries: metadata.maxRetries,
    };
    if (cancelRequested !== undefined) this.signal();
  }

  get cancelled(): AbortSignal {
    return this.#cancellation.signal;
  }

  get settlement(): AbortSignal {
    return this.#settlement.signal;
  }

  /** Whether its end has been given. */
  get settled(): boolean {
    return this.#end !== null;
  }

  /** Its end, once it has one. */
  get end(): End | null {
    return this.#end?.said ?? null;
  }

  /** Whether it was ended as done. */
  get completes(): boolean {
    return this.#end?.completes ?? false;
  }

  /** Give it its end, which is said in `trace`. False where it was ended before. */
  settle(command: JobSettleCommand, trace: TraceCarrier): boolean {
    if (this.#end !== null) return false;
    this.#end = {
      said: new End(command, trace),
      completes: command.outcome === 'completed',
    };
    this.#settlement.abort(
      closed(
        `The attempt was ended while mark:commit of job ${this.record.jobId} waited for the record`,
      ),
    );
    return true;
  }

  /** End it as given back, with nothing more to say of it. */
  release(): void {
    this.settle(
      {
        jobId: this.record.jobId,
        attempt: this.record.attempt,
        outcome: 'released',
      },
      this.trace,
    );
  }

  /** What the queue answers its end. */
  answer(): Promise<JobReply> {
    return new Promise((resolve, reject) => {
      this.#waits = { resolve, reject };
    });
  }

  /** Its end was answered so. */
  answered(ended: Ended): void {
    if ('reply' in ended) this.#waits?.resolve(ended.reply);
    else this.#waits?.reject(ended.refused);
    this.#waits = null;
  }

  /** Nobody says its end any more here: the call that waits for the answer fails. */
  letGo(): void {
    this.#waits?.reject(
      closed(
        `The client closed before the end of job ${this.record.jobId} was answered: the next one its worker is given to says it`,
      ),
    );
    this.#waits = null;
  }

  /** Tell the work, once, that it should stop. An attempt that was ended is told nothing. */
  signal(): void {
    if (!this.settled) this.#cancellation.abort();
  }

  /**
   * The job as the queue has it now. The work is told when a stop was asked
   * for, and when the job no longer runs in this attempt. A copy no later than
   * the last taken says nothing.
   */
  stands(job: Job): void {
    if (job.metadata.revision <= this.#revision) return;
    this.#revision = job.metadata.revision;
    if (
      job.status !== 'running' ||
      job.attempt !== this.record.attempt ||
      job.cancelRequested !== undefined
    )
      this.signal();
  }

  isOf(jobId: JobId, attempt: JobAttempt): boolean {
    return this.record.jobId === jobId && this.record.attempt === attempt;
  }
}

// ── The job, as its code holds it ────────────────────────────────────────

interface Held<T extends JobType, R extends JobResult> extends Readonly<
  Omit<HeldJobRecord, 'jobType'>
> {
  readonly jobType: T;
  /** The job as its claim handed it, whole. */
  readonly record: HeldJobRecord;
  /**
   * The job's params as its verb's schema reads them (`MarkJobParams` for
   * `mark`, `YieldJobParams` for `yield`), without the members every job's
   * have: read once, as the job was claimed (WORKER-CONTRACT R3). Read them
   * here, never by reading `params` again.
   */
  readonly description: JobParamsOf<T>;
  /**
   * The trace the job is run in: the W3C carrier of the trace its reply
   * arrived in, or, for a reply that arrived in none, of a trace of its own
   * begun as the reply was read (WORKER-CONTRACT T1), so always one. The job
   * is handed to its reader in that trace already. This is the same trace
   * as a value, for what is done for the job where that hand-over does not
   * reach.
   */
  readonly trace: TraceCarrier;
  /**
   * Aborted once the work should stop: somebody asked for a stop, or the
   * attempt is over at the queue. The work stops where it can, and the worker
   * says `release`. A stop asked for before the claim has aborted it already,
   * so read `aborted` before listening for `abort`.
   */
  readonly cancelled: AbortSignal;
  /** Whether the attempt was ended here: completed, failed or released. */
  readonly settled: boolean;

  /** `job:report-progress`. Counts as activity. */
  progress(progress: JobProgress): Promise<void>;
  /**
   * `job:checkpoint`: what a later attempt resumes from. The units finished,
   * and the furthest each unit begun got, a finished unit's cursor where it
   * ended. Counts as activity.
   */
  checkpoint(checkpoint: JobCheckpoint): Promise<void>;
  /**
   * `mark:commit` for this job: a batch of annotations on `resourceId`, each
   * recorded with `instrument`. Resolves once the record has answered that it
   * holds the batch. A batch of no annotations is no commit, and nothing is
   * sent. Counts as activity.
   *
   * While no answer comes, the batch is sent again, as it was at the call, for
   * up to twice `markCommitTimeoutMs`. After one that cannot be read, it is
   * sent again once. It may be on the record already, and is then recorded once
   * all the same: an annotation is recorded once, by its `id`. The record's
   * refusal rejects at once, with its reason. Any other failure is the last
   * sending's own, and the record may hold the batch in spite of it.
   *
   * A commit still waiting when the attempt is ended, or its worker stops,
   * rejects then, as `bus.closed`. A stop asked of the job ends none.
   *
   * `signal` lets the caller abandon the commit, as it does a request
   * (`Bus.request`): it rejects with the signal's reason, and nothing more is
   * sent.
   *
   * This, `complete`, `fail` and `release` each take what the worker did it
   * with, as an `instrument`. Each sends what that call was given, and none is
   * kept for the next (WORKER-CONTRACT L8).
   */
  commit(
    resourceId: ResourceId,
    annotations: readonly Annotation[],
    instrument?: Instrument[],
    signal?: AbortSignal,
  ): Promise<void>;
  /** End the attempt: the job is done, with the result this job's verb reports. */
  complete(result: R, instrument?: Instrument[]): Promise<JobReply>;
  /**
   * End the attempt: it could not be done, for `error`, and for the class of
   * `failure` where that is known. The queue decides whether it is tried
   * again, and the answer shows it.
   */
  fail(
    error: string,
    failure?: JobFailure,
    instrument?: Instrument[],
  ): Promise<JobReply>;
  /**
   * End the attempt: let go of the job, once the work has stopped, with what
   * it reached. The job is cancelled when a stop was asked for, and otherwise
   * waits for somebody again, with no retry spent.
   */
  release(reached?: JobReached, instrument?: Instrument[]): Promise<JobReply>;
}

/** A `mark` job this worker holds. */
export type HeldMarkJob = Held<'mark', MarkJobResult>;
/** A `yield` job this worker holds. */
export type HeldYieldJob = Held<'yield', YieldJobResult>;
/**
 * A job this worker holds, from its claim until its attempt is over. It is
 * ended once: `complete`, `fail` and `release` each say how, and a second is
 * refused. An end is said until the queue answers it, and the call resolves to
 * the answer: `accepted`, and the job as it is then. The worker holds the job
 * until then, and claims no other. An end waits for no commit of the job: one
 * that still waits ends.
 */
export type HeldJob = HeldMarkJob | HeldYieldJob;

class HeldJobOf<T extends JobType, R extends JobResult> implements Held<T, R> {
  readonly #own: Own;
  readonly #holding: Holding;

  constructor(
    readonly jobType: T,
    readonly description: JobParamsOf<T>,
    own: Own,
    holding: Holding,
  ) {
    this.#own = own;
    this.#holding = holding;
  }

  get record(): HeldJobRecord {
    return this.#holding.record;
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

  get attempt(): HeldJobRecord['attempt'] {
    return this.record.attempt;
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

  get trace(): TraceCarrier {
    return this.#holding.trace;
  }

  get cancelled(): AbortSignal {
    return this.#holding.cancelled;
  }

  get settled(): boolean {
    return this.#holding.settled;
  }

  /** What each of the job's messages names it by. */
  get #named(): { jobId: JobId; attempt: JobAttempt } {
    return { jobId: this.jobId, attempt: this.attempt };
  }

  async progress(progress: JobProgress): Promise<void> {
    await this.#emit('job:report-progress', { ...this.#named, progress });
  }

  async checkpoint(checkpoint: JobCheckpoint): Promise<void> {
    await this.#emit('job:checkpoint', { ...this.#named, ...checkpoint });
  }

  /**
   * The gateway taking the message says nothing of the record: a record that
   * is down discards a batch the gateway accepted, and a job that counted the
   * batch as done would report work that never landed. So a commit waits for
   * the record's own answer.
   */
  async commit(
    resourceId: ResourceId,
    annotations: readonly Annotation[],
    instrument?: Instrument[],
    signal?: AbortSignal,
  ): Promise<void> {
    const at = this.#at('mark:commit');
    // A batch of no annotations is no commit: there is nothing to establish.
    if (annotations.length === 0) return;
    this.#own.active();
    // Copied whole at the call: each sending is of what it was called with.
    const batch = structuredClone({
      ...this.#named,
      resourceId,
      annotations: [...annotations],
      ...doneWith(instrument),
    });
    await establish(
      at,
      batch,
      this.trace,
      AbortSignal.any([
        this.#holding.settlement,
        at.over,
        ...(signal === undefined ? [] : [signal]),
      ]),
    );
  }

  complete(result: R, instrument?: Instrument[]): Promise<JobReply> {
    return this.#settle({
      ...this.#named,
      outcome: 'completed',
      result,
      ...doneWith(instrument),
    });
  }

  fail(
    error: string,
    failure: JobFailure = {},
    instrument?: Instrument[],
  ): Promise<JobReply> {
    return this.#settle({
      ...this.#named,
      outcome: 'failed',
      error: jobError(error),
      ...failure,
      ...doneWith(instrument),
    });
  }

  release(
    reached: JobReached = {},
    instrument?: Instrument[],
  ): Promise<JobReply> {
    return this.#settle({
      ...this.#named,
      outcome: 'released',
      ...reached,
      ...doneWith(instrument),
    });
  }

  /** The claims its messages go by: the client its worker is given to now. */
  #at(saying: keyof EventMap): At {
    if (this.settled) throw this.#alreadySettled(saying);
    const { at } = this.#own;
    if (at === null)
      throw closed(
        `Job ${this.jobId} is held by a worker that no client has: it cannot say ${saying}`,
      );
    return at;
  }

  #alreadySettled(saying: keyof EventMap): Error {
    return new Error(
      `Job ${this.jobId} is already settled: it cannot say ${saying}`,
    );
  }

  async #emit<K extends 'job:report-progress' | 'job:checkpoint'>(
    channel: K,
    payload: EventMap[K],
  ): Promise<void> {
    const at = this.#at(channel);
    this.#own.active();
    await at.bus.emit(channel, payload, undefined, undefined, this.trace);
  }

  /**
   * End the attempt. The worker's claims say it until it is answered, whether
   * or not the caller waits. It is said in the trace it was called in, where
   * that is the job's.
   */
  async #settle(command: JobSettleCommand): Promise<JobReply> {
    // Its worker may have stopped, and given it back, while the work went on.
    if (!this.#holding.settle(command, sendingTrace(this.trace)))
      throw this.#alreadySettled('job:settle');
    const answer = this.#holding.answer();
    const { at } = this.#own;
    if (at === null) this.#holding.letGo();
    else at.ended();
    return answer;
  }
}

/**
 * Send `batch` until the record answers for it, or until twice
 * `markCommitTimeoutMs` from the call is spent (WORKER-CONTRACT A5). Each
 * sending is a request of its own, sent in `trace`, the job's, unless the
 * active span is of that trace (T1). A commit that is over rejects as its last
 * sending did. Once `ended` aborts it rejects with its reason, and nothing
 * more is sent.
 */
async function establish(
  { wire, timing }: At,
  batch: EventMap[JobCommitChannelsOperation],
  trace: TraceCarrier,
  ended: AbortSignal,
): Promise<void> {
  const each = timing.markCommitTimeoutMs;
  const ends = performance.now() + 2 * each;
  /** What is left of the commit's time, in whole milliseconds. */
  const left = () => Math.ceil(ends - performance.now());
  let timedOut = false;
  let unread = false;
  for (;;) {
    const within = Math.min(each, left());
    try {
      await wire.request('mark:commit', batch, within, ended, trace);
      return;
    } catch (failed) {
      ended.throwIfAborted();
      const code = requestFailureCode(failed);
      let again = timing.markCommitAgainMs;
      if (code === 'bus.timeout') {
        if (timedOut || within < each) throw failed;
        timedOut = true;
        again = 0;
      } else if (code === 'error' && !unread) unread = true;
      else if (!follows(failed)) throw failed;
      if (again >= left()) throw failed;
      if (again > 0) await pause(again, ended);
      ended.throwIfAborted();
      // A wait can run past its end, and then past the commit's.
      if (left() <= 0) throw failed;
    }
  }
}

// ── A claim's answer, read ───────────────────────────────────────────────

/**
 * The attempt a claim of `own` was answered with, in `trace`, the one its
 * answer arrived in; and the job, for its code. No job where the params are
 * not its job type's: the attempt is ended here, and never run
 * (WORKER-CONTRACT R3). Parameters that are wrong are wrong at every attempt.
 */
export function held(
  own: Own,
  claimed: JobClaimReply,
  trace: TraceCarrier,
): { holding: Holding; job: HeldJob | null } {
  const holding = new Holding(claimed, trace);
  const { jobType, params, jobId, attempt } = holding.record;
  const notIts = (fault: Fault) => {
    holding.settle(
      {
        jobId,
        attempt,
        outcome: 'failed',
        error: jobError(
          notItsVerbs(jobType, JOB_PARAMS_SCHEMAS[jobType], fault),
        ),
        failureClass: 'deterministic',
      },
      trace,
    );
    return { holding, job: null };
  };
  switch (jobType) {
    case 'mark': {
      const reading = paramsAs(JOB_PARAMS_SCHEMAS.mark, params);
      if ('fault' in reading) return notIts(reading.fault);
      const job: HeldMarkJob = new HeldJobOf(
        jobType,
        reading.read,
        own,
        holding,
      );
      return { holding, job };
    }
    case 'yield': {
      const reading = paramsAs(JOB_PARAMS_SCHEMAS.yield, params);
      if ('fault' in reading) return notIts(reading.fault);
      const job: HeldYieldJob = new HeldJobOf(
        jobType,
        reading.read,
        own,
        holding,
      );
      return { holding, job };
    }
  }
}

const AT_ONCE = AbortSignal.abort();
const NEVER = new AbortController().signal;

/** Give back an attempt nobody here has the job of. It is said once, in a trace of its own. */
export async function giveBack(
  wire: Bus,
  answerMs: number,
  jobId: JobId,
  attempt: JobAttempt,
): Promise<void> {
  await new End({ jobId, attempt, outcome: 'released' }, beginTrace()).say(
    wire,
    { answer: answerMs, again: 0 },
    AT_ONCE,
    NEVER,
  );
}
