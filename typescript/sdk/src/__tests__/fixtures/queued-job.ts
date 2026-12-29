import {
  JobAttempt,
  JobError,
  jobId,
  resourceId,
  userId,
  type JobCancelled,
  type JobComplete,
  type JobFailed,
  type JobPending,
  type JobRunning,
} from '@xynolog/core';

const ASKER = userId('did:web:kb.example.org:users:alice');
const HOLDER = userId('did:web:kb.example.org:users:bob');

/** What the queue says of the first attempt once somebody holds the job. */
const RAN = {
  attempt: JobAttempt(1),
  holder: HOLDER,
  startedAt: '2026-10-01T00:00:01.000Z',
  progress: {},
};
const COMPLETED_AT = '2026-10-01T00:00:05.000Z';

/** That somebody asked for the job to be stopped. */
export const STOP_ASKED = {
  by: ASKER,
  at: '2026-10-01T00:00:04.000Z',
};

/**
 * The highlighting job `id` of `res-1`, as the queue has it at a `revision`,
 * in each state a job has, with what a test says of it beside.
 */
export function queuedJob(id: string) {
  const job = (revision: number): Pick<JobPending, 'metadata' | 'params'> => ({
    metadata: {
      id: jobId(id),
      type: 'mark',
      userId: ASKER,
      created: '2026-10-01T00:00:00.000Z',
      revision,
      retryCount: 0,
      maxRetries: 1,
    },
    params: { resourceId: resourceId('res-1'), motivation: 'highlighting' },
  });
  return {
    pending: (
      revision: number,
      told: Partial<JobPending> = {},
    ): JobPending => ({ status: 'pending', ...job(revision), ...told }),
    running: (
      revision: number,
      told: Partial<JobRunning> = {},
    ): JobRunning => ({
      status: 'running',
      ...job(revision),
      ...RAN,
      heardAt: '2026-10-01T00:00:02.000Z',
      ...told,
    }),
    complete: (
      revision: number,
      told: Partial<JobComplete> = {},
    ): JobComplete => ({
      status: 'complete',
      ...job(revision),
      ...RAN,
      completedAt: COMPLETED_AT,
      ...told,
    }),
    failed: (revision: number, told: Partial<JobFailed> = {}): JobFailed => ({
      status: 'failed',
      ...job(revision),
      ...RAN,
      completedAt: COMPLETED_AT,
      error: JobError('the model refused'),
      ...told,
    }),
    cancelled: (
      revision: number,
      told: Partial<JobCancelled> = {},
    ): JobCancelled => ({
      status: 'cancelled',
      ...job(revision),
      completedAt: COMPLETED_AT,
      cancelRequested: STOP_ASKED,
      ...told,
    }),
  };
}
