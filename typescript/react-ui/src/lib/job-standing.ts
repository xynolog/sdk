import type {
  Job,
  JobCancelled,
  JobComplete,
  JobFailed,
  JobPending,
  JobProgress,
  JobRunning,
  JobStoredProgress,
  Motivation,
  UserId,
} from '@xynolog/core';
import { jobDescription, type DelegationFailure } from '@xynolog/sdk';

/**
 * How a followed job stands, with the job as its state gives it:
 *
 *   waiting      nobody has it
 *   running      its holder is at it
 *   stopping     a stop was asked for, and its holder still has it
 *   unfollowed   nothing more is learnt of it here, and it may be going on
 *   complete, failed, cancelled   how it ended
 */
export type JobStanding =
  | { is: 'waiting'; job: JobPending }
  | { is: 'running' | 'stopping'; job: JobRunning }
  | { is: 'unfollowed'; job: JobPending | JobRunning }
  | { is: 'complete'; job: JobComplete }
  | { is: 'failed'; job: JobFailed }
  | { is: 'cancelled'; job: JobCancelled };

/**
 * How `job` stands, which its status says. `failure` is why it is followed no
 * further: of a job that has not ended, that is a request of the follower's
 * that failed, and says nothing of the job itself.
 */
export function jobStanding(
  job: Job,
  failure: DelegationFailure | null,
): JobStanding {
  switch (job.status) {
    case 'pending':
      return { is: failure ? 'unfollowed' : 'waiting', job };
    case 'running':
      if (failure) return { is: 'unfollowed', job };
      return { is: job.cancelRequested ? 'stopping' : 'running', job };
    case 'complete':
      return { is: job.status, job };
    case 'failed':
      return { is: job.status, job };
    case 'cancelled':
      return { is: job.status, job };
  }
}

/** Whether a job that stands so changes no more here: it has ended, or nothing more is learnt of it. */
export function isOver({ is }: JobStanding): boolean {
  return is !== 'waiting' && is !== 'running' && is !== 'stopping';
}

const isReport = (progress: JobStoredProgress): progress is JobProgress =>
  'percentage' in progress;

/**
 * How far the last attempt at `job` came, as its holder last said. Null while
 * the job waits, and where its holder has said nothing: a job that was just
 * taken holds an empty object.
 */
export function reportedProgress(job: Job): JobProgress | null {
  if (job.status === 'pending' || job.progress === undefined) return null;
  return isReport(job.progress) ? job.progress : null;
}

/** The motivation of what a `mark` job makes. Null for a job of another kind. */
export function motivationOf(job: Job): Motivation | null {
  const asked = jobDescription(job);
  return asked.jobType === 'mark' ? asked.params.motivation : null;
}

/** Everybody a job names of whom its display says something, each once. */
export function namedIn(job: Job): UserId[] {
  const { askedOf } = job.metadata;
  const holder = job.status === 'pending' ? undefined : job.holder;
  const stoppedBy =
    job.status === 'pending' ? undefined : job.cancelRequested?.by;
  const heldBefore =
    job.status === 'pending' || job.status === 'running'
      ? job.lastAttempt?.holder
      : undefined;
  return [
    ...new Set(
      [askedOf, holder, stoppedBy, heldBefore].filter(
        (who) => who !== undefined,
      ),
    ),
  ];
}
