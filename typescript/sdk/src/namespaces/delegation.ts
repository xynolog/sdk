import type {
  Bus,
  ClientTiming,
  EventBus,
  ITransport,
  Job,
  JobAnnouncement,
  JobCreateCommand,
  JobDescription,
  JobId,
  UserId,
} from '@xynolog/core';
import {
  BusRequestError,
  Refused,
  TransportError,
  uuidV4,
} from '@xynolog/core';
import { DelegationObservable } from '../awaitable';
import { JobCancelledError, JobFailedError, JobStatusAsk } from './job-status';

/**
 * Why a delegated job's follower ended without its result: how the job ended
 * (a `JobFailedError` or a `JobCancelledError`), or why a request of the
 * follower failed (a `BusRequestError` or a `TransportError`). Each carries
 * its code as a `DelegationFailureCode`.
 */
export type DelegationFailure =
  JobFailedError | JobCancelledError | BusRequestError | TransportError;

/**
 * The failure a delegation's stream errored with. It errors with nothing
 * else, and an error that is none of them is thrown: it is no follower's.
 */
export function delegationFailure(error: unknown): DelegationFailure {
  if (
    error instanceof JobFailedError ||
    error instanceof JobCancelledError ||
    error instanceof BusRequestError ||
    error instanceof TransportError
  ) {
    return error;
  }
  throw error;
}

/**
 * The asking for `job`, of `askedOf` where somebody is asked by name. Its key
 * is made here, a new one for each: asked twice, two jobs are.
 */
export const asking = (
  job: JobDescription,
  askedOf: UserId | undefined,
): JobCreateCommand => ({
  key: uuidV4(),
  ...(askedOf === undefined ? {} : { askedOf }),
  job,
});

/**
 * Asks for a job and follows it to its end: the one driver behind
 * `mark.delegate`, `yield.delegate` and `yield.delegateAnchoredText`
 * (contract/JOBS.md § Following a job).
 *
 * It gives the job, each time it learns of a change of it. The first is what
 * the queue answered `job:create` with. It is told how its job goes, and never
 * asks because time has passed: it reads the job as the queue has it after
 * each change (`job:announce`), and gives each copy later than the last it
 * gave, by `metadata.revision`. What there is to say of a job is all in it:
 * who holds it, how far they are, that an attempt is over and why, that a stop
 * was asked for, and how it ended.
 *
 * An announcement is a passing frame: a stream that is down when one is
 * published does not carry it later. So the follower asks for the job's status
 * when it may have missed something: its stream opened again after a drop, an
 * announcement was refused, or the queue let go of the job (`JobStatusAsk`).
 *
 * It listens before it asks for the job: an announcement of the job can be
 * read from the stream beside the reply that names it. Those that arrive
 * before the job's id is known are held, and the job's are given after the
 * reply.
 *
 * It ends with its job. One that is complete is given last, and the stream
 * completes. One that failed, or was cancelled, is given, and then the stream
 * errors, as `JobFailedError` with the job's error or as `JobCancelledError`.
 * An attempt that failed and is to be tried again is no end: the job waits
 * again. A follower gives up on no job by itself, however long nothing is said
 * of it: whoever has it may be a person, who may need days for it. One that
 * stops following asks for nothing to be stopped.
 *
 * The announcements reach the client on the always-on global bridge: they are
 * emitted to every client. Nothing here joins the resource's scope
 * (`transport.subscribeToResource`): a resource's scope carries none of them,
 * and when nothing else holds that scope, joining and leaving it each change
 * the SSE channel set, which the HTTP transport applies by handing the stream
 * over to a second connection.
 */
export function delegated(
  transport: ITransport,
  wire: Bus,
  bus: EventBus,
  timing: ClientTiming,
  job: JobDescription,
  askedOf: UserId | undefined,
): DelegationObservable {
  return new DelegationObservable((subscriber) => {
    let done = false;
    let jobId: JobId | null = null;
    /** Of the last copy of the job given. */
    let revision = 0;
    /** The announcements read before the job's id is known. */
    let held: JobAnnouncement[] = [];

    const failed = (error: unknown) => {
      if (done) return;
      done = true;
      subscriber.error(error);
    };

    const give = (copy: Job) => {
      if (done || copy.metadata.revision <= revision) return;
      revision = copy.metadata.revision;
      subscriber.next(copy);
      switch (copy.status) {
        case 'pending':
        case 'running':
          return;
        case 'complete':
          done = true;
          subscriber.complete();
          return;
        case 'failed':
          failed(
            new JobFailedError(copy.error, copy.metadata.id, copy.failureClass),
          );
          return;
        case 'cancelled':
          failed(new JobCancelledError(copy.metadata.id));
      }
    };

    const status = new JobStatusAsk(wire, give, failed, timing);

    const announced = (said: JobAnnouncement) => {
      if (said.jobId !== jobId) return;
      if (said.job) give(said.job);
      // The queue let go of the job: an ask for its status fails, which ends
      // the follower.
      else status.ask();
    };

    const announcements = bus.on('job:announce').subscribe({
      next: (said) => {
        // What was refused may have been of the job.
        if (said instanceof Refused) status.ask();
        else if (jobId === null) held.push(said);
        else announced(said);
      },
      complete: () =>
        failed(
          new BusRequestError(
            'The client closed while it was following a job',
            'bus.closed',
          ),
        ),
    });

    // An opening after a drop, not a first one, which `job:create` waits for,
    // so that nothing was said of the job before it.
    let wasOpen = false;
    let isOpen = false;
    const connection = transport.state$.subscribe((state) => {
      const opened = state === 'open' && !isOpen;
      isOpen = state === 'open';
      if (opened && wasOpen) status.ask();
      wasOpen ||= isOpen;
    });

    wire.request('job:create', asking(job, askedOf)).then(
      ({ response: created }) => {
        if (done) return;
        jobId = created.metadata.id;
        give(created);
        const before = held;
        held = [];
        for (const said of before) announced(said);
        status.started(jobId);
      },
      (error: unknown) => failed(error),
    );

    return () => {
      done = true;
      status.stop();
      announcements.unsubscribe();
      connection.unsubscribe();
    };
  });
}
