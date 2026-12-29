import { describe, it, expect } from 'vitest';
import { TransportError, type Job } from '@xynolog/core';
import {
  isOver,
  jobStanding,
  namedIn,
  reportedProgress,
} from '../job-standing';
import {
  ASKER,
  GIVEN_BACK,
  HOLDER,
  STOP_ASKED,
  queuedJob,
} from '../../__tests__/queued-job';

const job = queuedJob('job-1');
const lost = new TransportError('the connection is gone', 'unavailable');

describe('jobStanding', () => {
  it.each<[string, Job, string]>([
    ['nobody has', job.pending(), 'waiting'],
    ['somebody has', job.running(), 'running'],
    [
      'a stop was asked for',
      job.running({ cancelRequested: STOP_ASKED }),
      'stopping',
    ],
    ['is done', job.complete(), 'complete'],
    [
      'was done although a stop was asked for',
      job.complete({ cancelRequested: STOP_ASKED }),
      'complete',
    ],
    ['failed', job.failed(), 'failed'],
    ['was cancelled', job.cancelled(), 'cancelled'],
  ])('a job that %s', (_, shown, is) => {
    expect(jobStanding(shown, null).is).toBe(is);
  });

  it('a request that failed says nothing of the job: one that goes on is out of sight, an ended one is as it ended', () => {
    expect(jobStanding(job.pending(), lost).is).toBe('unfollowed');
    expect(
      jobStanding(job.running({ cancelRequested: STOP_ASKED }), lost).is,
    ).toBe('unfollowed');
    expect(jobStanding(job.complete(), lost).is).toBe('complete');
  });

  it('a stop that was asked for is no end', () => {
    expect(
      isOver(jobStanding(job.running({ cancelRequested: STOP_ASKED }), null)),
    ).toBe(false);
    expect(isOver(jobStanding(job.cancelled(), null))).toBe(true);
  });
});

describe('reportedProgress', () => {
  it('is null until the holder has reported', () => {
    expect(reportedProgress(job.pending())).toBeNull();
    expect(reportedProgress(job.running())).toBeNull();
    expect(
      reportedProgress(job.running({ progress: { percentage: 0 } })),
    ).toEqual({ percentage: 0 });
  });

  it('is null of a job that was cancelled before anybody took it', () => {
    expect(reportedProgress(job.cancelled())).toBeNull();
  });
});

describe('namedIn', () => {
  it('names each person a job names once', () => {
    expect(
      namedIn(
        queuedJob('job-1', undefined, {
          metadata: { askedOf: HOLDER },
        }).running({ lastAttempt: GIVEN_BACK, cancelRequested: STOP_ASKED }),
      ),
    ).toEqual([HOLDER, ASKER]);
  });

  it('names nobody in a job that waits for anybody', () => {
    expect(namedIn(job.pending())).toEqual([]);
  });
});
