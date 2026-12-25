import type { Observable } from 'rxjs';
import type {
  Bus,
  ClientTiming,
  EventBus,
  EventMap,
  Job as QueuedJob,
  JobId,
  JobListRequest,
  JobListResponse,
  Refused,
} from '@xynolog/core';
import type { ClaimOptions, ITransport, JobPollOptions } from '@xynolog/core';
import {
  BusRequestError,
  JOB_POLL_MS,
  JOB_POLL_TIMEOUT_MS,
} from '@xynolog/core';
import { ClaimsObservable } from '../claims';
import type { JobNamespace } from './surface';

export class Job implements JobNamespace {
  constructor(
    private readonly transport: ITransport,
    private readonly wire: Bus,
    private readonly bus: EventBus,
    private readonly timing: ClientTiming,
  ) {}

  /**
   * Live stream of `job:queued` events. Surfaces a typed view onto the
   * underlying bus channel for consumers (CLIs, MCP handlers, widgets)
   * that orchestrate jobs and need to react to lifecycle transitions. Each
   * stream here gives, in place of an event whose payload is not its
   * channel's, its `Refused`.
   */
  get queued$(): Observable<EventMap['job:queued'] | Refused> {
    return this.bus.on('job:queued');
  }

  /** Live stream of `job:report-progress` events. */
  get progress$(): Observable<EventMap['job:report-progress'] | Refused> {
    return this.bus.on('job:report-progress');
  }

  /** Live stream of `job:complete` events (global; filter by `jobId`). */
  get complete$(): Observable<EventMap['job:complete'] | Refused> {
    return this.bus.on('job:complete');
  }

  /** Live stream of `job:fail` events (global; filter by `jobId`). */
  get fail$(): Observable<EventMap['job:fail'] | Refused> {
    return this.bus.on('job:fail');
  }

  /**
   * Live stream of `job:conclude` events (global; filter by `jobId`): a
   * cancellation, or the dispatcher's conclusion of a job whose worker went
   * silent.
   */
  get conclude$(): Observable<EventMap['job:conclude'] | Refused> {
    return this.bus.on('job:conclude');
  }

  /**
   * Live stream of `job:announce` events: a job as the queue has it after a
   * change, or, with no `job`, the queue's letting go of one.
   */
  get announce$(): Observable<EventMap['job:announce'] | Refused> {
    return this.bus.on('job:announce');
  }

  /** The job as the queue holds it. */
  async status(jobId: JobId): Promise<QueuedJob> {
    return (await this.wire.request('job:status-requested', { jobId }))
      .response;
  }

  async pollUntilComplete(
    jobId: JobId,
    options?: JobPollOptions,
    onStatus?: (job: QueuedJob) => void,
  ): Promise<QueuedJob> {
    const interval = options?.everyMs ?? JOB_POLL_MS;
    const timeout = options?.withinMs ?? JOB_POLL_TIMEOUT_MS;
    const due = Date.now() + timeout;
    const timedOut = () =>
      new BusRequestError(
        `Job polling timed out after ${timeout}ms`,
        'bus.timeout',
        { jobId },
      );

    while (true) {
      const left = due - Date.now();
      if (left <= 0) throw timedOut();
      // The limit counts the asks too: one still unanswered at it fails there.
      const { response: job } = await this.wire.request(
        'job:status-requested',
        { jobId },
        Math.min(left, this.timing.busRequestTimeoutMs),
      );
      onStatus?.(job);
      if (
        job.status === 'complete' ||
        job.status === 'failed' ||
        job.status === 'cancelled'
      ) {
        return job;
      }
      const waitLeft = due - Date.now();
      if (waitLeft <= 0) throw timedOut();
      await new Promise((resolve) =>
        setTimeout(resolve, Math.min(interval, waitLeft)),
      );
    }
  }

  /**
   * One page of the jobs the queue has, or of one resource's, oldest first:
   * the open ones, and each that ended, for as long as the queue keeps it. A
   * page begins `after` the `next` of the one before; an answer with no `next`
   * is the last page, however many jobs it has.
   */
  async list(page: JobListRequest): Promise<JobListResponse> {
    return (await this.wire.request('job:list-requested', page)).response;
  }

  /**
   * Cancel ONE job by id. Resolves with whether the queue acted on it: a
   * PENDING job is cancelled outright; a RUNNING one is left to its worker,
   * which stops its work and settles the job with `job:cancel`, so `true`
   * means "accepted", not "already stopped". `false` is
   * a job the queue does not know, or one already over. Rejects on a queue
   * failure.
   */
  async cancel(jobId: JobId): Promise<boolean> {
    const {
      response: { cancelled },
    } = await this.wire.request('job:cancel-requested', { jobId });
    return cancelled;
  }

  claim(options: ClaimOptions): ClaimsObservable {
    return new ClaimsObservable(this.transport, this.wire, options);
  }
}
