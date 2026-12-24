/**
 * The Observable subclasses namespace methods return.
 *
 * `StreamObservable` (gather, match), `DelegationObservable` (a delegated
 * job) and `UploadObservable` also implement `PromiseLike`, so a script can
 * `await` the call directly without a `lastValueFrom` wrapper; reactive
 * consumers keep using `.subscribe(...)` and `.pipe(...)`. `CacheObservable`
 * (Browse live queries) is deliberately NOT thenable: its one-shot read is
 * the explicit `.fresh()`.
 *
 * ⚠️ Pick ONE consumption per stream, delegation or upload instance. All
 * three are **cold** Observables, so `await` and `.subscribe(...)` each re-run
 * the producer — doing both on the same instance fires the underlying
 * request, job or upload *twice* (`.then` subscribes again). To get progress
 * *and* the terminal result from a single execution, use `.run(onNext)`.
 *
 * `.pipe(...)` returns a plain `Observable<T>` (RxJS doesn't propagate
 * subclasses through `pipe`). Once you compose, you've explicitly entered
 * RxJS land; `lastValueFrom` from `rxjs` is the right bridge there.
 */

import {
  Observable,
  EmptyError,
  firstValueFrom,
  lastValueFrom,
  type Subscriber,
  type TeardownLogic,
} from 'rxjs';
import { filter } from 'rxjs/operators';
import type {
  CacheState,
  JobEvent,
  JobCompleteCommand,
  UploadProgress,
} from '@xynolog/core';

/**
 * Bounded Observable stream — emits zero-or-more progress values, then a
 * final value on completion. Used by `gather.annotation`, `gather.resource`
 * and `match.search`.
 *
 * Awaiting resolves to the **last** emitted value (via `lastValueFrom`).
 * Subscribing yields every emission, ending in `complete`. **Do not do both on
 * one instance** (see the module note); use `run()` for progress + result.
 */
export class StreamObservable<T>
  extends Observable<T>
  implements PromiseLike<T>
{
  then<R1 = T, R2 = never>(
    onfulfilled?: ((v: T) => R1 | PromiseLike<R1>) | null,
    onrejected?: ((e: unknown) => R2 | PromiseLike<R2>) | null,
  ): PromiseLike<R1 | R2> {
    return lastValueFrom(this).then(onfulfilled, onrejected);
  }

  /**
   * Subscribe **once**, delivering every emission to `onNext`, and resolve to
   * the last emitted value on completion (rejects on error, or with rxjs
   * `EmptyError` if the stream completes without emitting). The
   * single-subscription way to consume progress *and* the terminal result from
   * a job-triggering stream — unlike `.subscribe(...)` + `await`, which re-runs
   * this cold Observable and fires the underlying job twice.
   */
  run(onNext: (value: T) => void): Promise<T> {
    return new Promise<T>((resolve, reject) => {
      let last!: T;
      let hasValue = false;
      this.subscribe({
        next: (v) => {
          hasValue = true;
          last = v;
          onNext(v);
        },
        error: reject,
        complete: () => {
          if (hasValue) resolve(last);
          else reject(new EmptyError());
        },
      });
    });
  }

  /** Wrap an existing Observable's subscribe behavior in a StreamObservable. */
  static from<T>(source: Observable<T>): StreamObservable<T> {
    return new StreamObservable<T>((subscriber) =>
      source.subscribe(subscriber),
    );
  }
}

/**
 * Multicast cache observable — emits the `CacheState` at a key: `pending`
 * while the value loads, then `ready` with the value or `failed` with the
 * error, re-emitting when bus events invalidate the cache entry. Used by
 * Browse live-query methods (`browse.resource`, `browse.annotations`, etc.).
 *
 * Subscribing is the stale-while-revalidate live view. The class is not
 * thenable: the one-shot read is `.fresh()`.
 *
 * `T` is the value type — what a `ready` state carries and what `.fresh()`
 * resolves to. The stream's element type is `CacheState<T>`.
 */
export class CacheObservable<T> extends Observable<CacheState<T>> {
  /**
   * Optional one-shot fresh-fetch action backing `.fresh()`. When present,
   * `fresh()` resolves to a freshly fetched value and rejects on fetch
   * failure — so a re-read reflects writes. `.subscribe(...)` never
   * uses it: it keeps the stale-while-revalidate cached view over `source`.
   */
  private fetchFresh?: () => Promise<T>;

  /** What `.invalidate()` does: the cache's own invalidation of this key. */
  private invalidateKey?: () => void;

  /**
   * Explicit one-shot read: a FRESH network fetch that updates the store
   * (subscribers see it too), resolves with the value, and REJECTS on
   * failure — the caller owns retry policy (B14 boundary 1). The class is
   * deliberately not `PromiseLike`: `await client.browse.x(...)` does not
   * compile, so a refactor that wraps a call site in `async` cannot
   * silently convert a cache read into a network round trip.
   */
  fresh(): Promise<T> {
    if (this.fetchFresh) {
      return this.fetchFresh();
    }
    // Non-cache wrapper: settle on the first SETTLED state — ready resolves,
    // failed rejects (a pending-only stream keeps waiting; L2's budget lives
    // in the underlying request machinery, not here).
    return firstValueFrom(
      this.pipe(
        filter(
          (s): s is Exclude<CacheState<T>, { status: 'pending' }> =>
            s.status !== 'pending',
        ),
      ),
    ).then((s) => {
      if (s.status === 'failed') throw s.error;
      return s.value;
    });
  }

  /**
   * The caller says this query's key is out of date: the cache asks the
   * service again at once, whatever it holds, and its observers see the
   * answer. A query no cache keeps has no key to invalidate, and refuses.
   */
  invalidate(): void {
    if (!this.invalidateKey) {
      throw new Error(
        'This query is kept by no cache: it has no key to invalidate',
      );
    }
    this.invalidateKey();
  }

  /**
   * Wrap an existing Observable's subscribe behavior in a `CacheObservable`.
   *
   * `fetchFresh`, when supplied, backs `.fresh()`: it resolves to a freshly
   * fetched value (rejecting on failure), so a one-shot read reflects writes
   * without a scoped subscription. `.subscribe(...)` consumers keep
   * the SWR view over `source`. `invalidateKey`, when supplied, backs
   * `.invalidate()`.
   *
   * Memoizes on source identity: passing the same `source` returns the same
   * wrapper instance. The Browse cache primitive already returns a stable
   * Observable per key (its B4 contract), so this preserves that contract
   * through the wrapping. Without the memo, every public-method
   * call would produce a fresh wrapper and break referential-equality
   * guarantees that hook-style reactive consumers depend on.
   *
   * Backed by a `WeakMap`, so wrappers are GC'd when their source is.
   */
  static from<T>(
    source: Observable<CacheState<T>>,
    fetchFresh?: () => Promise<T>,
    invalidateKey?: () => void,
  ): CacheObservable<T> {
    let wrapper = wrapperCache.get(source) as CacheObservable<T> | undefined;
    if (!wrapper) {
      wrapper = new CacheObservable<T>((subscriber) =>
        source.subscribe(subscriber),
      );
      wrapper.fetchFresh = fetchFresh;
      wrapper.invalidateKey = invalidateKey;
      wrapperCache.set(source, wrapper);
    }
    return wrapper;
  }
}

const wrapperCache = new WeakMap<
  Observable<unknown>,
  CacheObservable<unknown>
>();

/**
 * An upload in flight, from `yield.resource` and `yield.representation`.
 * Subscribers see the full `UploadProgress` event sequence (started → optional
 * progress → finished). Awaiting resolves to `T`, what the gateway answered
 * the upload with: the new resource's id, or the representation as the
 * resource holds it. No event carries it.
 *
 * `started` is emitted on the call, before any bytes flow. `progress` is
 * emitted as the bytes of the upload's files are sent, one count of them all,
 * the last of them all of its bytes, none for an upload of no bytes.
 * `totalBytes` is the sum of its sources' lengths, and absent where one states
 * none, which a UI renders as indeterminate. `finished` is emitted on the
 * gateway's acknowledgement, with the resource's id. Failures surface as
 * `Observable.error(...)`, not as an event. Unsubscribing before `finished`
 * cancels the upload, and over HTTP closes its connection.
 */
export class UploadObservable<T>
  extends Observable<UploadProgress>
  implements PromiseLike<T>
{
  /**
   * `upload` sends the upload for one subscriber: it emits the upload's
   * events, gives `answered` what it was answered with, and completes.
   */
  constructor(
    private readonly upload: (
      subscriber: Subscriber<UploadProgress>,
      answered: (answer: T) => void,
    ) => TeardownLogic,
  ) {
    super((subscriber) => upload(subscriber, () => {}));
  }

  then<R1 = T, R2 = never>(
    onfulfilled?: ((v: T) => R1 | PromiseLike<R1>) | null,
    onrejected?: ((e: unknown) => R2 | PromiseLike<R2>) | null,
  ): PromiseLike<R1 | R2> {
    return this.run(() => {}).then(onfulfilled, onrejected);
  }

  /**
   * Subscribe **once**, delivering every `UploadProgress` event to `onNext`,
   * and resolve to the upload's answer (rejects on error, or if the upload
   * completes with none). The single-subscription way to track upload progress
   * *and* get the answer — unlike `.subscribe(...)` + `await`, which re-runs
   * this cold Observable and uploads twice.
   */
  run(onNext: (event: UploadProgress) => void): Promise<T> {
    return new Promise<T>((resolve, reject) => {
      new Observable<UploadProgress>((subscriber) =>
        this.upload(subscriber, resolve),
      ).subscribe({
        next: onNext,
        error: reject,
        complete: () =>
          reject(new Error('The upload completed with no answer')),
      });
    });
  }
}

/** The completion a delegated job's last event carries. */
function completionOf<C extends JobCompleteCommand>(
  last: JobEvent<C> | undefined,
): C {
  if (last?.kind !== 'complete') {
    throw new Error(
      `A delegated job ended on ${last ? `a ${last.kind} event` : 'no event'}, not on its completion`,
    );
  }
  return last.data;
}

/**
 * A delegated job, from `mark.delegate` and `yield.delegate`. Subscribers see
 * the job's events as it goes (`JobEvent`), the queue's naming of it the
 * first of them and its completion the last. Awaiting resolves to the
 * completion itself, so `(await ...).result` is read without narrowing an
 * event, and is the result its verb reports.
 */
export class DelegationObservable<
  C extends JobCompleteCommand = JobCompleteCommand,
>
  extends Observable<JobEvent<C>>
  implements PromiseLike<C>
{
  then<R1 = C, R2 = never>(
    onfulfilled?: ((v: C) => R1 | PromiseLike<R1>) | null,
    onrejected?: ((e: unknown) => R2 | PromiseLike<R2>) | null,
  ): PromiseLike<R1 | R2> {
    return lastValueFrom(this).then(completionOf).then(onfulfilled, onrejected);
  }

  /**
   * Subscribe **once**, delivering every `JobEvent` to `onNext`, and resolve
   * to the job's completion (rejects on error). The single-subscription way
   * to follow a job's progress *and* get how it ended — unlike
   * `.subscribe(...)` + `await`, which re-runs this cold Observable and
   * creates the job twice.
   */
  run(onNext: (event: JobEvent<C>) => void): Promise<C> {
    return new Promise<C>((resolve, reject) => {
      let last: JobEvent<C> | undefined;
      this.subscribe({
        next: (event) => {
          last = event;
          onNext(event);
        },
        error: reject,
        complete: () => {
          try {
            resolve(completionOf(last));
          } catch (error) {
            reject(error);
          }
        },
      });
    });
  }
}
