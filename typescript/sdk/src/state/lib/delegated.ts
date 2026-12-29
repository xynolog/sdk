import { BehaviorSubject, type Subscription } from 'rxjs';
import { watched, type Job, type Watched } from '@xynolog/core';
import type { DelegationObservable } from '../../awaitable';
import {
  delegationFailure,
  type DelegationFailure,
} from '../../namespaces/delegation';

/**
 * The job a unit delegated last, as state: whether it is under way, the job as
 * it stands and then as it ended, and why it ended without completing.
 *
 * The job is held from the queue's answer to its creation, and stays once it
 * has ended, until it is dismissed or the next is asked for. A job asked for
 * before the last goes on, and is shown no more.
 *
 * `T` is what the unit says of the job that is under way, and `idle` what it
 * says when none is.
 */
export class Delegated<T> {
  readonly underWay$: Watched<T>;
  readonly job$: Watched<Job | null>;
  readonly failure$: Watched<DelegationFailure | null>;
  readonly #underWay: BehaviorSubject<T>;
  readonly #job = new BehaviorSubject<Job | null>(null);
  readonly #failure = new BehaviorSubject<DelegationFailure | null>(null);
  /** The follower of the job that is shown. */
  #following: Subscription | null = null;
  // A completed BehaviorSubject still takes a value from `next`, which its
  // `getValue` then gives: once disposed, nothing here may set one.
  #disposed = false;

  constructor(private readonly idle: T) {
    this.#underWay = new BehaviorSubject(idle);
    this.underWay$ = watched(this.#underWay);
    this.job$ = watched(this.#job);
    this.failure$ = watched(this.#failure);
  }

  /**
   * Show the job `delegation` asks for from now on, as `underWay` until it
   * ends. The delegation is subscribed to once, here: it is cold, and a
   * subscription of a caller's own would ask for another job.
   */
  show(underWay: T, delegation: DelegationObservable): void {
    if (this.#disposed) return;
    this.#following?.unsubscribe();
    this.#job.next(null);
    this.#failure.next(null);
    this.#underWay.next(underWay);
    this.#following = delegation.subscribe({
      next: (job) => this.#job.next(job),
      complete: () => this.#underWay.next(this.idle),
      error: (error: unknown) => {
        // Why it ended is said before the end itself, so no reader sees an
        // ended job that has no reason yet. An error that is no follower's is
        // thrown on, and the job is over here all the same.
        try {
          this.#failure.next(delegationFailure(error));
        } finally {
          this.#underWay.next(this.idle);
        }
      },
    });
  }

  /** Show the job no more, nor why it ended. */
  dismiss(): void {
    if (this.#disposed) return;
    this.#job.next(null);
    this.#failure.next(null);
  }

  /** Follow the job no more. It is left as it was seen last, with nothing under way here. */
  dispose(): void {
    if (this.#disposed) return;
    this.#disposed = true;
    this.#following?.unsubscribe();
    this.#underWay.next(this.idle);
    this.#underWay.complete();
    this.#job.complete();
    this.#failure.complete();
  }
}
