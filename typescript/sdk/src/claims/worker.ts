/**
 * A worker, which is its program's and outlives a client: what it takes, the
 * engine it does it with, and the job it has in hand.
 *
 * The job in hand is the worker's, and not its client's. A client can close
 * while the worker's code is busy with the job, or before the end of its
 * attempt is answered. The next client the worker is given to says that end,
 * before the worker claims again.
 */

import { JobWorkerId, uuidV4 } from '@xynolog/core';
import type {
  Bus,
  BusPrimitive,
  ClaimOptions,
  ClaimRefusal,
  Engine,
  HeldJobStall,
  InferenceLimits,
  JobFilter,
  JobWorker,
  WorkerVitals,
} from '@xynolog/core';
import type { Holding } from './held';
import type { Roster } from './roster';

/** The own part of a worker, which its claims and its held job share. */
export let ownOf: (worker: Worker) => Own;

/**
 * One of the things a program runs that take jobs: what it takes, and the
 * engine it does them with. A program makes one for each of its loops when it
 * starts, and gives it to `job.claim` of whatever client it has. So a client
 * made after a new sign-in finds that the job in hand is its worker's, and
 * says the end that is still to be said before it claims.
 *
 * It is given to one client at a time: given to another, it is taken from the
 * first, whose claims end.
 */
export class Worker {
  readonly #own: Own;

  static {
    ownOf = (worker) => worker.#own;
  }

  /**
   * A worker that takes the jobs `accepts` describes, with an id made here,
   * which is never another's. `engine` is what it does them with, and
   * `limits` that engine's, where they are known.
   */
  constructor(accepts: JobFilter[], engine?: Engine, limits?: InferenceLimits) {
    this.#own = new Own(accepts, engine, limits);
  }

  get id(): JobWorkerId {
    return this.#own.id;
  }

  /** The jobs it takes. */
  get accepts(): JobFilter[] {
    return this.#own.accepts;
  }

  /** What it does them with. One that reads files for their text has none. */
  get engine(): Engine | undefined {
    return this.#own.engine;
  }

  /** Its engine's limits, where they are known. */
  get limits(): InferenceLimits | undefined {
    return this.#own.limits;
  }

  /**
   * Its engine's limits are `limits` from now on. The client it is given to
   * says so to the queue.
   */
  setLimits(limits: InferenceLimits): void {
    this.#own.setLimits(limits);
  }
}

/** The waits a worker keeps, each the value of protocol/specs/src/client/timing.json unless its `ClaimOptions` state another. */
export type ClaimTiming = Readonly<Required<ClaimOptions>>;

/** The claims a worker is given to: one client's. */
export interface At {
  readonly bus: BusPrimitive;
  readonly wire: Bus;
  readonly timing: ClaimTiming;
  readonly roster: Roster;
  /** Aborted when the worker stops, or its client closes, which ends each commit that waits for the record. */
  readonly over: AbortSignal;
  /** The stream dropped, or opened again: the list is to be said again before the worker claims. */
  dropped(): void;
  /** The client's list was answered. */
  listed(): void;
  /** The client's list was not taken. */
  notListed(refusal: ClaimRefusal): void;
  /** The client's stream has ended. */
  closed(): void;
  /** The worker was given to another client. */
  displaced(): void;
  /** The attempt in hand was given its end. */
  ended(): void;
}

const sameLimits = (
  one: InferenceLimits | undefined,
  other: InferenceLimits,
): boolean => {
  const names = [
    ...new Set([...Object.keys(one ?? {}), ...Object.keys(other)]),
  ];
  const stated: Record<string, unknown> = { ...one };
  const now: Record<string, unknown> = { ...other };
  return names.every((name) => stated[name] === now[name]);
};

const iso = (at: number | null): string | null =>
  at === null ? null : new Date(at).toISOString();

/** What a worker is, and what its claims and its held job share. */
export class Own {
  readonly id = JobWorkerId(uuidV4());
  #limits: InferenceLimits | undefined;
  #at: At | null = null;
  #held: Holding | null = null;

  // Epoch milliseconds here; ISO in what is told.
  #lastQueuedEventAt: number | null = null;
  #lastClaimAt: number | null = null;
  #lastFinishedAt: number | null = null;
  #heldSince: number | null = null;
  /** When the work was last active, by the clock a silence is measured on and by the one it is told in. */
  #lastActivity: { readonly on: number; readonly at: number } | null = null;
  #jobsCompleted = 0;

  constructor(
    readonly accepts: JobFilter[],
    readonly engine: Engine | undefined,
    limits: InferenceLimits | undefined,
  ) {
    this.#limits = limits;
  }

  get limits(): InferenceLimits | undefined {
    return this.#limits;
  }

  setLimits(limits: InferenceLimits): void {
    if (sameLimits(this.#limits, limits)) return;
    this.#limits = limits;
    this.#at?.roster.ask();
  }

  /** The claims the worker is given to now. */
  get at(): At | null {
    return this.#at;
  }

  /** The attempt in hand: one its code works on, or one whose end is still to be said. */
  get held(): Holding | null {
    return this.#held;
  }

  /** Give the worker to `at`, and take it from where it was. */
  attach(at: At): void {
    const before = this.#at;
    this.#at = at;
    before?.displaced();
  }

  /**
   * The claims it was given to have ended. A call that waits for the answer to an end
   * fails as `bus.closed`, and the end stays the worker's to say.
   */
  detach(): void {
    this.#at = null;
    this.#held?.letGo();
  }

  /** `holding` is the attempt in hand, from now. */
  hold(holding: Holding): void {
    this.#held = holding;
    this.#lastClaimAt = Date.now();
    this.#heldSince = this.#lastClaimAt;
    this.active();
  }

  /** The end of the attempt in hand was answered. `completed` when that is how it ended. */
  finished(completed: boolean): void {
    this.#held = null;
    this.#heldSince = null;
    this.#lastFinishedAt = Date.now();
    this.active();
    if (completed) this.#jobsCompleted += 1;
  }

  /** The work showed it is alive. */
  active(): void {
    this.#lastActivity = { on: performance.now(), at: Date.now() };
  }

  /** A job that waits was heard of. */
  heard(): void {
    this.#lastQueuedEventAt = Date.now();
  }

  /**
   * The attempt in hand, when it has shown no activity for longer than
   * `heldJobStallMs`. One is reported once. One whose end waits for its answer
   * is never stalled.
   */
  stalled(heldJobStallMs: number): HeldJobStall | null {
    const holding = this.#held;
    const active = this.#lastActivity;
    if (holding === null || active === null || this.#heldSince === null)
      return null;
    const silentForMs = Math.floor(performance.now() - active.on);
    if (
      holding.settled ||
      silentForMs <= heldJobStallMs ||
      holding.stallReported
    )
      return null;
    holding.stallReported = true;
    return {
      jobId: holding.record.jobId,
      jobType: holding.record.jobType,
      heldSince: new Date(this.#heldSince).toISOString(),
      lastActivityAt: new Date(active.at).toISOString(),
      silentForMs,
      thresholdMs: heldJobStallMs,
    };
  }

  vitals(): WorkerVitals {
    return {
      lastQueuedEventAt: iso(this.#lastQueuedEventAt),
      lastClaimAt: iso(this.#lastClaimAt),
      lastFinishedAt: iso(this.#lastFinishedAt),
      lastActivityAt: iso(this.#lastActivity?.at ?? null),
      activeJob:
        this.#held !== null && this.#heldSince !== null
          ? {
              jobId: this.#held.record.jobId,
              type: this.#held.record.jobType,
              since: new Date(this.#heldSince).toISOString(),
            }
          : null,
      jobsCompleted: this.#jobsCompleted,
    };
  }

  /** The worker as its client lists it: with its id when it takes jobs, and without when it takes none. */
  listed(takes: boolean): JobWorker {
    return {
      ...(takes ? { id: this.id } : {}),
      accepts: this.accepts,
      ...(this.engine === undefined ? {} : { engine: this.engine }),
      ...(this.#limits === undefined ? {} : { limits: this.#limits }),
    };
  }
}
