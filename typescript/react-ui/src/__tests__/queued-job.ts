import {
  JobAttempt,
  JobError,
  jobId,
  resourceId,
  userId,
  type AnnotationId,
  type JobCancelled,
  type JobComplete,
  type JobFailed,
  type JobMetadata,
  type JobPending,
  type JobRunning,
} from '@xynolog/core';
import type { JobRequest } from '@xynolog/sdk';

export const ASKER = userId('did:web:kb.example.org:users:alice');
export const HOLDER = userId('did:web:kb.example.org:users:bob');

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

/** That whoever had the job before gave it back. */
export const GIVEN_BACK = {
  attempt: JobAttempt(1),
  holder: HOLDER,
  endedAt: '2026-10-01T00:00:03.000Z',
};

const HIGHLIGHTING: JobRequest = {
  jobType: 'mark',
  params: { motivation: 'highlighting' },
};

/** A request for a resource, which a `yield` job makes. */
export const A_SUMMARY: JobRequest = {
  jobType: 'yield',
  params: {
    yields: 'resource',
    title: 'Summary of PB',
    storageUri: 'file://summary-of-pb.md',
  },
};

/** A request for the text of a document with where it stands, which a `yield` job makes. */
export const ANCHORED_TEXT: JobRequest = {
  jobType: 'yield',
  params: { yields: 'anchored-text', mediaType: 'application/pdf' },
};

/**
 * The job `id` of `res-1` which does what was `asked`, as the queue has it in
 * each state a job has, with what a test says of it beside.
 */
export function queuedJob(
  id: string,
  asked: JobRequest = HIGHLIGHTING,
  beside: {
    metadata?: Partial<JobMetadata>;
    resource?: string;
    annotationId?: AnnotationId;
  } = {},
) {
  const job: Pick<JobPending, 'metadata' | 'params'> = {
    metadata: {
      id: jobId(id),
      type: asked.jobType,
      userId: ASKER,
      created: '2026-10-01T00:00:00.000Z',
      revision: 1,
      retryCount: 0,
      maxRetries: 1,
      ...beside.metadata,
    },
    params: {
      resourceId: resourceId(beside.resource ?? 'res-1'),
      ...(beside.annotationId ? { annotationId: beside.annotationId } : {}),
      ...asked.params,
    },
  };
  return {
    pending: (told: Partial<JobPending> = {}): JobPending => ({
      status: 'pending',
      ...job,
      ...told,
    }),
    running: (told: Partial<JobRunning> = {}): JobRunning => ({
      status: 'running',
      ...job,
      ...RAN,
      heardAt: '2026-10-01T00:00:02.000Z',
      ...told,
    }),
    complete: (told: Partial<JobComplete> = {}): JobComplete => ({
      status: 'complete',
      ...job,
      ...RAN,
      completedAt: COMPLETED_AT,
      ...told,
    }),
    failed: (told: Partial<JobFailed> = {}): JobFailed => ({
      status: 'failed',
      ...job,
      ...RAN,
      completedAt: COMPLETED_AT,
      error: JobError('the model refused'),
      ...told,
    }),
    cancelled: (told: Partial<JobCancelled> = {}): JobCancelled => ({
      status: 'cancelled',
      ...job,
      completedAt: COMPLETED_AT,
      cancelRequested: STOP_ASKED,
      ...told,
    }),
  };
}
