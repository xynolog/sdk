import type { Observable } from 'rxjs';
import type {
  Bus,
  ClaimOptions,
  ClientTiming,
  EventBus,
  EventMap,
  ITransport,
  Instrument,
  JobDescription,
  JobId,
  JobListRequest,
  JobListResponse,
  JobReached,
  JobReply,
  JobResult,
  JobRunning,
  JobSettleCommand,
  JobTakeReply,
  JobWorkersOfAccount,
  Job as QueuedJob,
  Refused,
  UserId,
} from '@xynolog/core';
import { ClaimsObservable, type Worker } from '../claims';
import { Roster } from '../claims/roster';
import { doneWith } from '../instrument';
import { asking } from './delegation';
import type { JobNamespace } from './surface';

/**
 * The attempt of `job` that is over last: 0 when none is. Whoever takes a job
 * says which they saw, so that one taken since is not taken twice. A job that
 * has ended says none, and is nobody's to take.
 */
const lastAttemptOf = (job: QueuedJob): number =>
  (job.status === 'pending' || job.status === 'running') &&
  job.lastAttempt !== undefined
    ? job.lastAttempt.attempt
    : 0;

/**
 * A job has somebody who asked for it, and, while it runs, somebody who holds
 * it. The queue alone says who that is and how the job ended. So a call that
 * comes too late is answered and does not reject: `accepted` says whether the
 * queue did it, and `job` is the job as the queue has it now.
 */
export class Job implements JobNamespace {
  /** The client's workers, whose list the queue is told. */
  private readonly roster: Roster;

  constructor(
    transport: ITransport,
    private readonly wire: Bus,
    private readonly bus: EventBus,
    timing: ClientTiming,
  ) {
    this.roster = new Roster(transport, wire, timing.jobAskAgainMs);
  }

  /**
   * Every `job:announce`, of every job: each a job as the queue has it after a
   * change, or, with no `job`, the queue's letting go of one. In place of an
   * announcement whose payload is not its channel's, its `Refused`.
   */
  get announce$(): Observable<EventMap['job:announce'] | Refused> {
    return this.bus.on('job:announce');
  }

  /**
   * The job as the queue holds it, in the state it is in. A `yield` job's
   * params are given without their `context`.
   */
  async status(jobId: JobId): Promise<QueuedJob> {
    return (await this.wire.request('job:status-requested', { jobId }))
      .response;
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
   * Ask for `job`, of `askedOf` alone where somebody is named, and follow it
   * no further: the job as the queue has it. Asked twice, two jobs are.
   */
  async create(job: JobDescription, askedOf?: UserId): Promise<QueuedJob> {
    return (await this.wire.request('job:create', asking(job, askedOf)))
      .response;
  }

  /**
   * Take `job`, as the caller saw it: they hold it from then on, when the
   * answer is that it was accepted, with the context a resource is made from
   * and what an earlier attempt made. Whoever holds a job already takes it
   * again, and is answered the same.
   */
  async take(job: QueuedJob, instrument?: Instrument[]): Promise<JobTakeReply> {
    return (
      await this.wire.request('job:take', {
        jobId: job.metadata.id,
        lastAttempt: lastAttemptOf(job),
        ...doneWith(instrument),
      })
    ).response;
  }

  /** Say that `job`, which the caller holds, is done, with its result where there is one to give. */
  complete(
    job: JobRunning,
    result?: JobResult,
    instrument?: Instrument[],
  ): Promise<JobReply> {
    return this.settle({
      jobId: job.metadata.id,
      attempt: job.attempt,
      outcome: 'completed',
      ...(result === undefined ? {} : { result }),
      ...doneWith(instrument),
    });
  }

  /**
   * Give back `job`, which the caller holds, for somebody else to take, and
   * say how far they came. It counts as no failure.
   */
  release(
    job: JobRunning,
    reached: JobReached = {},
    instrument?: Instrument[],
  ): Promise<JobReply> {
    return this.settle({
      jobId: job.metadata.id,
      attempt: job.attempt,
      outcome: 'released',
      ...reached,
      ...doneWith(instrument),
    });
  }

  private async settle(end: JobSettleCommand): Promise<JobReply> {
    return (await this.wire.request('job:settle', end)).response;
  }

  /**
   * Ask for a job to be stopped. One nobody holds is cancelled at once; of one
   * that runs its holder is told, who ends it.
   */
  async cancel(jobId: JobId, instrument?: Instrument[]): Promise<JobReply> {
    return (
      await this.wire.request('job:cancel-requested', {
        jobId,
        ...doneWith(instrument),
      })
    ).response;
  }

  /**
   * Who takes jobs here, by account: the workers each said last that it runs,
   * what each takes and with which engine, and when that was said. It does not
   * say that they are there now.
   */
  async workers(): Promise<JobWorkersOfAccount[]> {
    return (await this.wire.request('job:workers-requested', {})).response
      .accounts;
  }

  /**
   * A worker's side: claim the jobs `worker` accepts, and hold one at a time.
   * Claiming begins when the claims are first read, and each job they hand out
   * says how it goes, commits its own annotations and ends once
   * (protocol/contract/WORKER-CONTRACT.md). The transport's stream must name
   * `JOB_CLAIM_CHANNELS`, and `JOB_COMMIT_CHANNELS` for a worker that commits.
   * The worker is the caller's: given to another client's claims later, it
   * brings the job it holds.
   */
  claim(worker: Worker, options: ClaimOptions = {}): ClaimsObservable {
    return new ClaimsObservable(this.roster, worker, options);
  }
}
