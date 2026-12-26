import { Observable, Subject, share } from 'rxjs';
import {
  RETRY_RULES,
  Refused,
  XynologError,
  requestFailureCode,
} from '@xynolog/core';
import type {
  Bus,
  ClientTiming,
  EventBus,
  EventMap,
  Job,
  JobErrorCode,
  JobId,
  FailureClass,
} from '@xynolog/core';

/**
 * A job its follower was following failed and will not be tried again: what
 * its worker reported on `job:fail`, what the dispatcher concluded of a silent
 * worker's job on `job:conclude`, or what the job as the queue has it states,
 * announced or asked for. A failure
 * the queue will retry is not this; the follower is told of it and keeps going.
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

/**
 * A job its follower was following was cancelled: what the dispatcher
 * announced on `job:conclude`, or the job as the queue has it, announced or
 * asked for.
 */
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
  private stopped = false;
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
    if (this.stopped) return;
    if (this.jobId === null || this.asking) {
      this.wanted = true;
      return;
    }
    this.giveUpWaiting();
    this.wanted = false;
    this.asking = true;
    this.wire
      .request('job:status-requested', { jobId: this.jobId })
      .then(({ response: job }) => this.onStatus(job), this.failed)
      .finally(() => {
        this.asking = false;
        if (this.wanted) this.ask();
      });
  }

  stop(): void {
    this.stopped = true;
    this.giveUpWaiting();
  }

  private readonly failed = (error: unknown): void => {
    const code = requestFailureCode(error);
    if (!RETRY_RULES.follow.retryable({ code })) this.onFailure(error);
    else if (!this.stopped && !this.wanted)
      this.waiting = setTimeout(() => this.ask(), this.timing.jobAskAgainMs);
  };

  private giveUpWaiting(): void {
    if (this.waiting) clearTimeout(this.waiting);
    this.waiting = null;
  }
}

type JobFrameChannel =
  | 'job:report-progress'
  | 'job:complete'
  | 'job:fail'
  | 'job:conclude'
  | 'job:announce';

/**
 * One job's frames, picked out of every job's, and the frames refused on
 * their channels. A follower subscribes before it creates its job, and learns
 * the job's id only when the reply to `job:create` settles, which is a few
 * turns after the reply's frame was handled: a frame of the job read from the
 * stream alongside that reply is handled first. Frames that arrive before the
 * id is known are therefore held, and those of the job, and the refusals,
 * delivered in the order they came, once it is.
 */
export class JobFrames {
  private jobId: string | null = null;
  private held: Array<() => void> = [];
  private readonly refusals = new Subject<Refused>();
  private readonly channels: {
    readonly [K in JobFrameChannel]: Observable<EventMap[K]>;
  };

  /** The frames refused, by their transport or as their channel's, on the job's channels while they are read: each names no job, so any may be this job's. */
  readonly refused$: Observable<Refused> = this.refusals.asObservable();

  constructor(private readonly bus: EventBus) {
    this.channels = {
      'job:report-progress': this.read('job:report-progress'),
      'job:complete': this.read('job:complete'),
      'job:fail': this.read('job:fail'),
      'job:conclude': this.read('job:conclude'),
      'job:announce': this.read('job:announce'),
    };
  }

  /** The job's frames on `channel`. */
  of<K extends JobFrameChannel>(channel: K): Observable<EventMap[K]> {
    return this.channels[channel];
  }

  /** `channel` read once, however many read it: each frame of the job is given, and each frame refused on it is told to `refused$`. */
  private read<K extends JobFrameChannel>(channel: K): Observable<EventMap[K]> {
    return new Observable<EventMap[K]>((subscriber) =>
      this.bus.on(channel).subscribe((frame) =>
        this.inTurn(() => {
          if (frame instanceof Refused) this.refusals.next(frame);
          else if (frame.jobId === this.jobId) subscriber.next(frame);
        }),
      ),
    ).pipe(share());
  }

  private inTurn(deliver: () => void): void {
    if (this.jobId === null) this.held.push(deliver);
    else deliver();
  }

  /** The job has its id: what was held is delivered, and frames pass as they come. */
  started(jobId: string): void {
    this.jobId = jobId;
    const held = this.held;
    this.held = [];
    for (const deliver of held) deliver();
  }
}
