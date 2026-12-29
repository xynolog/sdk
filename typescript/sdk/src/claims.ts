/**
 * A worker's side of the job queue: `job.claim`.
 *
 * A worker is any party that takes jobs and says how each one went. What it
 * promises the dispatcher, and everyone who follows a job, is
 * protocol/contract/WORKER-CONTRACT.md; this module is that contract for
 * TypeScript, and the worker conformance suite (protocol/conformance/worker)
 * holds it on the wire.
 *
 * THE MODEL. A program makes a `Worker` for each of its loops, and gives it to
 * `job.claim` of the client it has. The client says which workers it was
 * given, and each then asks the queue for a job at every moment it becomes
 * idle, and never otherwise. The dispatcher answers with a job the worker
 * takes, which it holds from then on, or declines. Queue state is the truth,
 * and no message carries correctness. The idle moments:
 *
 *   - its client's list of workers is answered, and the worker holds nothing.
 *     The client says the list as its claims are first read, and again when
 *     its stream opens again;
 *   - the end of its attempt is answered;
 *   - an announcement wakes it: of a job that waits and that it takes, or of
 *     one that it is said to hold and does not.
 *
 * An announcement (`job:announce`) is a WAKE-UP with no memory. While the
 * worker holds nothing it causes a claim; while a claim is in flight it earns
 * exactly one more, so a wake-up cannot be lost in that window; while a job is
 * held it causes none, because the end of the attempt does. The check of a
 * wake-up is a PRE-FILTER: the worker asks its own filters' question of the
 * job, `jobMatchesFilter`, the comparison the dispatcher makes, and does not
 * spend a round trip to be declined. An announcement the transport refused
 * cannot be compared, so it counts as one that matches.
 *
 * AN ATTEMPT ENDS ONCE. `complete`, `fail` and `release` each say how, and a
 * second is refused. An end is said until it is answered, and the worker holds
 * the job until then: work that is done is not lost because nobody could write
 * that it is. The call resolves to the queue's answer.
 *
 * THE JOB IN HAND IS THE WORKER'S, not its client's. An end that was not
 * answered before the client closed rejects its call as `bus.closed`, and the
 * next client the worker is given to says it, before the worker claims.
 *
 * A HELD JOB IS FOLLOWED. The dispatcher stops no job: somebody asks for a
 * stop, the job says so, and the worker stops. The claims read each
 * announcement of the job held, and ask for its status when they may have
 * missed one. The work is told of a stop, and of an attempt that is over at
 * the queue, by `cancelled`.
 *
 * A HELD JOB COMMITS FOR ITSELF. `commit` sends a batch of annotations to the
 * record, citing the job and the attempt, and resolves once the record has
 * answered that it holds them. A batch nobody answered for is sent again,
 * which records nothing twice, and nothing else is asked. So a worker says
 * neither which job a batch is for nor how its commits went.
 *
 * EACH JOB HAS A TRACE OF ITS OWN (WORKER-CONTRACT T1). A claim is made in no
 * trace, whatever span is active where the idle moment came: the job before it
 * is ended inside that job's span, and a claim made there would put every
 * later job in the first job's trace. The job a claim is answered with is
 * handed to its reader in the trace its reply arrived in, read as W3C trace
 * context whatever propagation is set up (`continuedTrace`), which is the
 * claim's own once the dispatcher has answered in it: so the span a worker
 * opens around a job, and every message the job sends, continue the trace that
 * began with its claim. A reply sent under no trace is delivered in the trace
 * of the span the transport received it in, which has no parent, when the
 * installed tracer's sampler recorded it, and its job continues that trace. A
 * reply delivered in no trace has one begun for its job as it is read, a
 * fresh, unsampled one (`beginTrace`), which is no claim's and no other job's,
 * so every message the job sends is in a trace all the same. The held job
 * states its trace too (`trace`), always one, as a value, for what is done for
 * the job where the hand-over does not reach. What the SDK says for a job on
 * its own, and what it says again, is said in the job's trace.
 */

import { Observable } from 'rxjs';
import {
  HELD_JOB_STALL_CHECK_MS,
  HELD_JOB_STALL_MS,
  JOB_CLAIM_TIMEOUT_MS,
  MARK_COMMIT_AGAIN_MS,
  MARK_COMMIT_TIMEOUT_MS,
} from '@xynolog/core';
import type {
  ClaimOptions,
  ClaimRefusal,
  HeldJobStall,
  WorkerVitals,
} from '@xynolog/core';
import { Claiming } from './claims/claiming';
import type { HeldJob } from './claims/held';
import type { Roster } from './claims/roster';
import {
  ownOf,
  type ClaimTiming,
  type Own,
  type Worker,
} from './claims/worker';

export type { HeldJob, HeldMarkJob, HeldYieldJob } from './claims/held';
export { Worker } from './claims/worker';

const timingOf = (options: ClaimOptions): ClaimTiming => ({
  jobClaimTimeoutMs: options.jobClaimTimeoutMs ?? JOB_CLAIM_TIMEOUT_MS,
  heldJobStallMs: options.heldJobStallMs ?? HELD_JOB_STALL_MS,
  heldJobStallCheckMs: options.heldJobStallCheckMs ?? HELD_JOB_STALL_CHECK_MS,
  markCommitTimeoutMs: options.markCommitTimeoutMs ?? MARK_COMMIT_TIMEOUT_MS,
  markCommitAgainMs: options.markCommitAgainMs ?? MARK_COMMIT_AGAIN_MS,
});

/**
 * A worker's claims, from `job.claim`: each job the worker comes to hold, one
 * at a time. The next is claimed when the end of the one held is answered.
 *
 * Claiming begins when the claims are first read (subscribed to), and they are
 * read once. It ends when `stop()` is called, when the worker is given to
 * another client, or when the client closes, and the claims complete then. A
 * reader that stops reading takes no more jobs: one it was handed already is
 * its own still, and the claims go on until the end of that is answered.
 */
export class ClaimsObservable extends Observable<HeldJob> {
  readonly #own: Own;
  readonly #claiming: Claiming;

  constructor(roster: Roster, worker: Worker, options: ClaimOptions) {
    const own = ownOf(worker);
    const claiming = new Claiming(own, roster, timingOf(options));
    super((reader) => claiming.read(reader));
    this.#own = own;
    this.#claiming = claiming;
  }

  /**
   * Each claim, or list of its client's workers, that was refused. See
   * `ClaimRefusal`. A refusal does not end the claiming: the worker waits for
   * its next idle moment, and what the refusal means is its host's to judge.
   * Its first reader is given the latest `ERRORS_KEPT_FOR_FIRST_READER_COUNT`
   * refused before it came, in order; it ends when the claiming does, and what
   * is still kept then is dropped.
   */
  get refused$(): Observable<ClaimRefusal> {
    return this.#claiming.refused.said$;
  }

  /**
   * Each held job that has shown no activity for `heldJobStallMs`, reported
   * once. A job whose end waits for its answer is none. Its first reader is
   * given the latest `ERRORS_KEPT_FOR_FIRST_READER_COUNT` reported before it
   * came, in order; it ends when the claiming does, and what is still kept
   * then is dropped.
   */
  get stalled$(): Observable<HeldJobStall> {
    return this.#claiming.stalled.said$;
  }

  /** What this worker can say of itself now. */
  vitals(): WorkerVitals {
    return this.#own.vitals();
  }

  /**
   * Take no more jobs, and let go of the one in hand. The client says so, and
   * gives back what the answer shows the worker to hold. An end that is being
   * said is waited for instead. This resolves once each has been answered, or
   * has waited as long as a claim does. It waits for no commit of the job: one
   * that still waits for the record ends, as `bus.closed`.
   */
  stop(): Promise<void> {
    return this.#claiming.stop();
  }
}
