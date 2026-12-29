import { RETRY_RULES, XynologError, requestFailureCode } from '@xynolog/core';
import type {
  Bus,
  ClientTiming,
  Job,
  JobErrorCode,
  JobId,
  FailureClass,
} from '@xynolog/core';

/**
 * A job its follower was following failed, and is not tried again: the error
 * the job states. An attempt that failed and is tried again is not this: the
 * job waits again, and its follower goes on.
 *
 * `failureClass` is the failure's class where it has one, so that a caller
 * tells "the provider would not answer" (`withheld`) from "the job broke"
 * (`deterministic`) without reading the message.
 */
export class JobFailedError extends XynologError {
  readonly code: JobErrorCode = 'job.failed';

  constructor(
    message: string,
    public readonly jobId: string,
    public readonly failureClass: FailureClass | undefined,
  ) {
    super(message, { jobId });
    this.name = 'JobFailedError';
  }
}

/** A job its follower was following stopped before it was done, as somebody asked. */
export class JobCancelledError extends XynologError {
  readonly code: JobErrorCode = 'job.cancelled';

  constructor(public readonly jobId: string) {
    super('The job was cancelled', { jobId });
    this.name = 'JobCancelledError';
  }
}

/**
 * A follower's asks for its job's status, each for a reason the follower
 * gives and none because time has passed (contract/JOBS.md § Following a
 * job). It has one ask unanswered at a time: what gives it reason meanwhile,
 * or before the job has its id, is asked about once, when that one is over or
 * the job has its id. An ask that fails is made again after `jobAskAgainMs`
 * when the code its error carries is one the follow rule names
 * (`RETRY_RULES.follow`); any other failure is given to `onFailure`, which
 * ends the follower with it, its code a `DelegationFailureCode`. The job is
 * not cancelled.
 */
export class JobStatusAsk {
  private jobId: JobId | null = null;
  private asking = false;
  private wanted = false;
  /** That the follower stopped, which nobody then awaits an answer for. */
  private readonly stopping = new AbortController();
  private waiting: ReturnType<typeof setTimeout> | null = null;

  constructor(
    private readonly wire: Bus,
    private readonly onStatus: (job: Job) => void,
    private readonly onFailure: (error: unknown) => void,
    private readonly timing: ClientTiming,
  ) {}

  /** The job has its id. */
  started(jobId: JobId): void {
    this.jobId = jobId;
    if (this.wanted) this.ask();
  }

  /** The follower may have missed something. */
  ask(): void {
    if (this.stopping.signal.aborted) return;
    if (this.jobId === null || this.asking) {
      this.wanted = true;
      return;
    }
    this.giveUpWaiting();
    this.wanted = false;
    this.asking = true;
    this.wire
      .request(
        'job:status-requested',
        { jobId: this.jobId },
        undefined,
        this.stopping.signal,
      )
      .then(({ response: job }) => this.onStatus(job), this.failed)
      .finally(() => {
        this.asking = false;
        if (this.wanted) this.ask();
      });
  }

  stop(): void {
    this.stopping.abort();
    this.giveUpWaiting();
  }

  private readonly failed = (error: unknown): void => {
    if (this.stopping.signal.aborted) return;
    const code = requestFailureCode(error);
    if (!RETRY_RULES.follow.retryable({ code })) this.onFailure(error);
    else if (!this.wanted)
      this.waiting = setTimeout(() => this.ask(), this.timing.jobAskAgainMs);
  };

  private giveUpWaiting(): void {
    if (this.waiting) clearTimeout(this.waiting);
    this.waiting = null;
  }
}
