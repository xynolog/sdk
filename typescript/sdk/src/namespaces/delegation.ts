import { merge } from 'rxjs';
import { filter, map, takeUntil } from 'rxjs/operators';
import type {
  Bus,
  ClientTiming,
  DelegationFailureCode,
  EventBus,
  EventMap,
  FailedJobConclusion,
  JobComplete,
  JobCompleteCommand,
  JobFailCommand,
  JobId,
} from '@xynolog/core';
import { BusRequestError, TransportError } from '@xynolog/core';
import { DelegationObservable } from '../awaitable';
import { GenerationStallError } from './generation-stall';
import {
  JobCancelledError,
  JobFailedError,
  JobFrames,
  JobStatusPoll,
} from './job-status-poll';

/**
 * Why a delegated job's follower ended without its result: how the job ended
 * (a `JobFailedError`, `JobCancelledError` or `GenerationStallError`), or why
 * a request of the follower failed (a `BusRequestError` or a
 * `TransportError`). Each carries its code as a `DelegationFailureCode`.
 */
export type DelegationFailure =
  | JobFailedError
  | JobCancelledError
  | GenerationStallError
  | BusRequestError
  | TransportError;

/**
 * The failure a delegation's stream errored with. It errors with nothing
 * else, and an error that is none of them is thrown: it is no follower's.
 */
export function delegationFailure(error: unknown): DelegationFailure {
  if (
    error instanceof JobFailedError ||
    error instanceof JobCancelledError ||
    error instanceof GenerationStallError ||
    error instanceof BusRequestError ||
    error instanceof TransportError
  ) {
    return error;
  }
  throw error;
}

/**
 * How a follower reads its job's completion as its verb's. A completion is
 * heard as a `job:complete` frame, or learned from the job's status when the
 * stream did not carry the frame. Each verb reads its own, and answers nothing
 * for another's.
 */
export interface DelegatedVerb<C extends JobCompleteCommand> {
  /** What `mark` or `yield` this is, for an error's words. */
  readonly jobType: C['jobType'];
  /** A `job:complete` frame as this verb's, or nothing when it is another's. */
  heard(frame: JobCompleteCommand): C | undefined;
  /** The completion a complete job stands for, or nothing when its type or its result is another verb's. */
  learned(job: JobComplete): C | undefined;
}

/**
 * The `job:fail` a silent worker's conclusion stands for: all it states but
 * its outcome and its requester, which a `job:fail` does not name.
 */
function failureOf({
  outcome: _outcome,
  requester: _requester,
  ...failure
}: FailedJobConclusion): JobFailCommand {
  return failure;
}

/**
 * Creates a job and follows it to its end: the one driver behind
 * `mark.delegate` and `yield.delegate`. A follower that ends without its
 * result errors with an error whose code is a `DelegationFailureCode`: how
 * the job ended, or why a request of the follower failed.
 *
 * It sends `job:create` with the description given, gives the queue's answer
 * as the `created` event, then gives the job's `job:report-progress` /
 * `job:complete` / `job:fail` / `job:conclude` frames as `JobEvent`s, the
 * status poll standing in for a frame the stream did not carry. A
 * `job:conclude` is the dispatcher's word of an end no worker says: a
 * cancellation, which ends the follow, or a silent worker's failure, which is
 * read as the `job:fail` it stands for. A frame refused on one of the
 * channels names no job: it is given as a `refused` event, and the follow
 * goes on.
 *
 * The frames reach the client on the always-on global bridge: they are
 * emitted to every client. Nothing here joins the resource's scope
 * (`transport.subscribeToResource`): a resource's scope carries none of
 * them, and when nothing else holds that scope, joining and leaving it each
 * change the SSE channel set, which the HTTP transport applies by handing the
 * stream over to a second connection.
 *
 * `verb` reads the job's completion as its verb's. One that is another
 * verb's is not the job that was delegated. It is not a failed job either,
 * so the stream errors under the transport's code for a failure no other
 * names (`error`), as every SDK's follower does.
 *
 * `stallMs`, when given, is the ONE stall guard: armed at subscribe, armed
 * again on every frame of the job, cleared by any ending. A refusal is no
 * frame of the job, and arms nothing. It lives in this producer so
 * `await`, `.run()` and a state unit's drive all share it. Firing asks for
 * the job to be cancelled: a pending job is cancelled outright; a running one
 * is left to its worker. A job whose creation was never answered has no id,
 * and there is nothing to cancel. Then the stream errors with
 * `GenerationStallError`.
 */
export function delegated<C extends JobCompleteCommand>(
  wire: Bus,
  bus: EventBus,
  timing: ClientTiming,
  job: EventMap['job:create'],
  verb: DelegatedVerb<C>,
  stallMs?: number,
): DelegationObservable<C> {
  return new DelegationObservable<C>((subscriber) => {
    let done = false;
    // The end: the job's completion, read as the verb's.
    const completed = (completion: C | undefined, from: string) => {
      if (completion === undefined) {
        subscriber.error(
          new TransportError(
            `${from} is not a completed ${verb.jobType} job's`,
            'error' satisfies DelegationFailureCode,
          ),
        );
        return;
      }
      subscriber.next({ kind: 'complete', data: completion });
      subscriber.complete();
    };
    let stallTimer: ReturnType<typeof setTimeout> | null = null;

    const poll = new JobStatusPoll(
      wire,
      (answered) => {
        if (done) return;
        const { id } = answered.metadata;
        if (answered.status === 'complete') {
          cleanup();
          // The `complete` event the stream did not carry, from the status.
          completed(verb.learned(answered), `The status of job ${id}`);
        } else if (answered.status === 'failed') {
          cleanup();
          subscriber.error(
            new JobFailedError(answered.error, id, answered.failureClass),
          );
        } else if (answered.status === 'cancelled') {
          cleanup();
          subscriber.error(new JobCancelledError(id));
        }
      },
      (error) => {
        if (done) return;
        cleanup();
        subscriber.error(error);
      },
      timing,
    );

    const cleanup = () => {
      done = true;
      poll.stop();
      if (stallTimer) {
        clearTimeout(stallTimer);
        stallTimer = null;
      }
    };

    // Subscribe to the job lifecycle before the job exists: `JobFrames` holds
    // what arrives until the job's id is known, and delivers only this job's.
    let activeJobId: JobId | null = null;
    const frames = new JobFrames(bus);
    const progress$ = frames.of('job:report-progress');
    const complete$ = frames.of('job:complete');
    const conclude$ = frames.of('job:conclude');
    const fail$ = merge(
      frames.of('job:fail'),
      conclude$.pipe(
        filter((e) => e.outcome === 'failed'),
        map(failureOf),
      ),
    );

    // Only a failure the queue will not try again is an end. `takeUntil(fail$)`
    // would silence progress on a retryable failure too, so a run that
    // recovers would go quiet while the stream itself survives.
    const terminalFail$ = fail$.pipe(filter((e) => e.willRetry !== true));

    const armStall = () => {
      if (stallMs === undefined) return;
      if (stallTimer) clearTimeout(stallTimer);
      stallTimer = setTimeout(() => {
        if (done) return;
        const stalledJobId = activeJobId;
        cleanup();
        if (stalledJobId !== null) {
          void wire
            .request('job:cancel-requested', { jobId: stalledJobId })
            .catch(() => {});
        }
        // subscriber.error runs the producer teardown, which unsubscribes
        // the lifecycle subs — no manual unsubscribe needed here.
        subscriber.error(new GenerationStallError(stallMs, stalledJobId));
      }, stallMs);
    };

    const progressSub = progress$
      .pipe(takeUntil(merge(complete$, terminalFail$)))
      .subscribe((e) => {
        if (e.progress) subscriber.next({ kind: 'progress', data: e.progress });
        if (activeJobId) poll.heard(activeJobId);
        armStall();
      });

    const completeSub = complete$.subscribe((e) => {
      cleanup();
      completed(verb.heard(e), `A job:complete of job ${e.jobId}`);
    });

    const failSub = fail$.subscribe((e) => {
      // A retryable failure is an EVENT: the queue re-queues the job and a
      // fresh worker continues it, so ending the stream here would report a
      // recovering run as a failed one. `willRetry` is the worker's report of
      // what the queue will do, from the queue's own predicate. Absent reads
      // as final — the safe direction: a stream that ends early is visible,
      // one that never ends is not.
      if (e.willRetry === true) {
        subscriber.next({ kind: 'failed', data: e });
        // The attempt that died is not asked about: the next attempt's first
        // frame starts the poll again. The setback was heard, so the stall
        // deadline starts again too: one left running would cancel the
        // attempt that is coming.
        poll.stop();
        armStall();
        return;
      }
      cleanup();
      subscriber.error(new JobFailedError(e.error, e.jobId, e.failureClass));
    });

    const cancelledSub = conclude$
      .pipe(filter((e) => e.outcome === 'cancelled'))
      .subscribe((e) => {
        cleanup();
        subscriber.error(new JobCancelledError(e.jobId));
      });

    // A refusal is no word of the job: neither the silence nor the stall
    // deadline starts again.
    const refusedSub = frames.refused$.subscribe(
      ({ refusal: { channel, member, reason } }) => {
        if (done) return;
        subscriber.next({ kind: 'refused', data: { channel, member, reason } });
      },
    );

    armStall();

    wire
      .request('job:create', job)
      .then(({ response: created }) => {
        const { jobId } = created;
        if (jobId && !done) {
          activeJobId = jobId;
          // Before the frames held for it are let go: the job's id is the
          // first thing its follower says.
          subscriber.next({ kind: 'created', data: created });
          poll.heard(jobId);
          frames.started(jobId);
        }
      })
      .catch((error) => {
        // If the stream has already ended (job:complete arrived before the
        // creation was answered, or the consumer disposed the client
        // mid-flight), there is no live subscriber to receive the error, and
        // RxJS would host it as an uncaught exception.
        if (done) return;
        cleanup();
        subscriber.error(error);
      });

    return () => {
      cleanup();
      progressSub.unsubscribe();
      completeSub.unsubscribe();
      failSub.unsubscribe();
      cancelledSub.unsubscribe();
      refusedSub.unsubscribe();
    };
  });
}
