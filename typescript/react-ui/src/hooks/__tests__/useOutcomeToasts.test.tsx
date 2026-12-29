import { renderHook, act } from '@testing-library/react';
import { describe, it, expect, vi, beforeEach } from 'vitest';
import type { Job } from '@xynolog/core';
import { JobAttempt, JobError, resourceId } from '@xynolog/core';
import { useOutcomeToasts } from '../useOutcomeToasts';
import { createTestXynologWrapper } from '../../test-utils';
import {
  ANCHORED_TEXT,
  A_SUMMARY,
  GIVEN_BACK,
  STOP_ASKED,
  queuedJob,
} from '../../__tests__/queued-job';
import { testTiming } from '../../__tests__/test-timing';
import type { ReactNode } from 'react';

// The hook's only dependencies are the toast surface and the bus — spy on the
// former, drive the latter through the real subscription path (the wiring:
// channel registration, resourceId filter, severity choice).
// Every string is localized. Echo keys + params so an assertion names
// the KEY that fired, not the sentence — the sentence is copy, and copy moves.
vi.mock('../../contexts/TranslationContext', () => ({
  useTranslations: () => (key: string, params?: Record<string, unknown>) =>
    params && Object.keys(params).length
      ? `${key}(${Object.entries(params)
          .map(([k, v]) => `${k}=${v}`)
          .join(',')})`
      : key,
  TranslationProvider: ({ children }: { children: ReactNode }) => children,
}));

const { showError, showSuccess, showInfo } = vi.hoisted(() => ({
  showError: vi.fn(),
  showSuccess: vi.fn(),
  showInfo: vi.fn(),
}));
vi.mock('../../components/Toast', () => ({
  useToast: () => ({ showError, showSuccess, showInfo }),
}));

const RID = 'res-1';

function setup() {
  const { XynologWrapper, eventBus } = createTestXynologWrapper(testTiming);
  const wrapper = ({ children }: { children: ReactNode }) => (
    <XynologWrapper>{children}</XynologWrapper>
  );
  renderHook(() => useOutcomeToasts(RID), { wrapper });
  return {
    eventBus,
    /** Say how each of these jobs stands, one after the other, as the queue does. */
    announce: (...jobs: Job[]) =>
      act(() => {
        for (const job of jobs)
          eventBus.emit('job:announce', { jobId: job.metadata.id, job });
      }),
  };
}

const highlighting = queuedJob('job-1');
const summary = queuedJob('job-1', A_SUMMARY);
const anchoredText = queuedJob('job-1', ANCHORED_TEXT);
const MADE = {
  resourceId: resourceId('res-gen'),
  resourceName: 'Cell Biology Notes',
};

const nothingToasted = () => {
  expect(showSuccess).not.toHaveBeenCalled();
  expect(showInfo).not.toHaveBeenCalled();
  expect(showError).not.toHaveBeenCalled();
};

describe('useOutcomeToasts', () => {
  beforeEach(() => {
    vi.clearAllMocks();
  });

  it('a clean decline (scanned-PDF no-text-layer) surfaces as info, not success', () => {
    const { announce } = setup();
    announce(
      highlighting.complete({
        made: { annotations: 0 },
        result: { declined: true, reason: 'no-text-layer' },
      }),
    );
    expect(showInfo).toHaveBeenCalledWith('decline_no-text-layer');
    expect(showSuccess).not.toHaveBeenCalled();
    expect(showError).not.toHaveBeenCalled();
  });

  it('a normal annotation completion surfaces as success', () => {
    const { announce } = setup();
    announce(
      highlighting.complete({ made: { annotations: 3 }, result: { found: 3 } }),
    );
    expect(showSuccess).toHaveBeenCalledWith('annotationComplete');
    expect(showInfo).not.toHaveBeenCalled();
  });

  it('a job whose holder gives no account of it is done all the same', () => {
    const { announce } = setup();
    announce(highlighting.complete({ made: { annotations: 3 } }));
    expect(showSuccess).toHaveBeenCalledWith('annotationComplete');
  });

  it('a generation completion surfaces the created resource name', () => {
    const { announce } = setup();
    announce(summary.complete({ made: MADE }));
    expect(showSuccess).toHaveBeenCalledWith(
      'resourceCreatedNamed(name=Cell Biology Notes)',
    );
  });

  it('a generation that is said to be done and made no resource says that', () => {
    const { announce } = setup();
    announce(summary.complete());
    expect(showInfo).toHaveBeenCalledWith('noResourceCreated');
    expect(showSuccess).not.toHaveBeenCalled();
  });

  it('a job for the anchored text toasts nothing, done or failed', () => {
    const { announce } = setup();
    announce(anchoredText.complete({ made: { anchoredText: 'added' } }));
    announce(queuedJob('job-2', ANCHORED_TEXT).failed());
    nothingToasted();
  });

  it('a generation that failed surfaces as an error, whatever other jobs the resource has', () => {
    const { announce } = setup();
    announce(
      anchoredText.running(),
      queuedJob('job-2', A_SUMMARY).failed({ error: JobError('boom') }),
    );
    expect(showError).toHaveBeenCalledExactlyOnceWith(
      'generationFailed(detail=boom)',
    );
  });

  it('jobs of a different resource are ignored (resourceId filter)', () => {
    const { announce } = setup();
    const elsewhere = (id: string) =>
      queuedJob(id, undefined, { resource: 'other-res' });
    announce(elsewhere('job-1').complete(), elsewhere('job-2').failed());
    nothingToasted();
  });

  it("a job failure surfaces as error with its holder's words", () => {
    const { announce } = setup();
    announce(highlighting.failed({ error: JobError('inference timed out') }));
    expect(showError).toHaveBeenCalledWith('inference timed out');
  });

  it('a job that goes on toasts nothing, however often it changes', () => {
    const { announce } = setup();
    announce(
      highlighting.pending(),
      highlighting.running(),
      highlighting.running({ progress: { percentage: 50 } }),
      highlighting.running({ cancelRequested: STOP_ASKED }),
    );
    nothingToasted();
  });

  it('a job that was cancelled toasts nothing: it ended as somebody asked', () => {
    const { announce } = setup();
    announce(highlighting.cancelled());
    nothingToasted();
  });

  it('a job the queue has let go of toasts nothing', () => {
    const { eventBus } = setup();
    act(() => {
      eventBus.emit('job:announce', {
        jobId: highlighting.pending().metadata.id,
      });
    });
    nothingToasted();
  });

  it('the end of a job toasts once, however often it is announced', () => {
    const { announce } = setup();
    announce(
      highlighting.failed(),
      // An older copy that arrives after the end does not undo it.
      highlighting.running(),
      highlighting.failed(),
    );
    expect(showError).toHaveBeenCalledTimes(1);

    announce(queuedJob('job-2').failed());
    expect(showError).toHaveBeenCalledTimes(2);
  });

  it('a local create error toasts once, filtered to this resource', () => {
    const { eventBus } = setup();
    act(() => {
      eventBus.emit('mark:create-error', {
        resourceId: resourceId(RID),
        message: 'nope',
      });
    });
    expect(showError).toHaveBeenCalledWith('createFailed(detail=nope)');
    expect(showError).toHaveBeenCalledTimes(1);
  });

  it('a local delete error toasts, filtered to this resource', () => {
    const { eventBus } = setup();
    act(() => {
      eventBus.emit('mark:delete-error', {
        resourceId: resourceId(RID),
        message: 'gone wrong',
      });
      eventBus.emit('mark:delete-error', {
        resourceId: resourceId('other-res'),
        message: 'not mine',
      });
    });
    expect(showError).toHaveBeenCalledWith('deleteFailed(detail=gone wrong)');
    expect(showError).toHaveBeenCalledTimes(1);
  });

  it('raw wire replies (CommandError) do NOT toast — they are Bus.request plumbing', () => {
    // A *-failed reply reaches only the client that made the request and is
    // matched by correlationId in Bus.request. Toasting it raw as well would
    // toast the requester twice.
    const { eventBus } = setup();
    act(() => {
      eventBus.emit('mark:create-failed', { message: 'nope' } as never, {
        correlationId: 'c-1',
      });
      eventBus.emit('mark:delete-failed', { message: 'nope' } as never, {
        correlationId: 'c-2',
      });
    });
    expect(showError).not.toHaveBeenCalled();
  });

  it('bind:body-update-failed (raw wire reply) does NOT toast', () => {
    const { eventBus } = setup();
    act(() => {
      eventBus.emit('bind:body-update-failed', { message: 'nope' } as never, {
        correlationId: 'c-3',
      });
    });
    expect(showError).not.toHaveBeenCalled();
  });

  it('a local bind error toasts, filtered to this resource (unlink path)', () => {
    // ReferenceEntry's unlink catch cannot toast directly — it emits the
    // client-local sibling instead.
    const { eventBus } = setup();
    act(() => {
      eventBus.emit('bind:body-error', {
        resourceId: resourceId(RID),
        message: 'nope',
      });
      eventBus.emit('bind:body-error', {
        resourceId: resourceId('other-res'),
        message: 'not mine',
      });
    });
    expect(showError).toHaveBeenCalledWith(
      'referenceUpdateFailed(detail=nope)',
    );
    expect(showError).toHaveBeenCalledTimes(1);
  });
});

/**
 * Partiality reporting (a detection's partial results stand, and the job that
 * ended says how complete it was) lives HERE, on the ephemeral surface — a
 * toast makes no claim of durable resource state, which is all the system can
 * back until the verdict has a schema-named, projected home on the resource
 * (a persistent badge would claim exactly that durable state).
 *
 * The rows mirror the wire's absence discipline: absent underReportedPieces
 * IS the claim of cleanliness (mutation-proven on the emitter) — success copy,
 * never a re-derived count. And a failure that is tried again toasts NOTHING:
 * the job waits again, so an error toast would report a job that may yet be
 * done as a failed one.
 */
describe('useOutcomeToasts — partiality on the ephemeral surface', () => {
  beforeEach(() => vi.clearAllMocks());

  it('complete with under-reported pieces → info naming the shortfall, not success', () => {
    const { announce } = setup();
    announce(
      highlighting.complete({
        made: { annotations: 6 },
        result: { found: 9, underReportedPieces: 3 },
      }),
    );
    expect(showInfo).toHaveBeenCalledWith(
      'annotationCompletePartial(pieces=3)',
    );
    expect(showSuccess).not.toHaveBeenCalled();
  });

  it('a failure that is tried again toasts nothing, and the end of the job after it does', () => {
    const { announce } = setup();
    const lastAttempt = { ...GIVEN_BACK, error: JobError('transient') };
    announce(
      highlighting.pending({ lastAttempt }),
      highlighting.running({ attempt: JobAttempt(2), lastAttempt }),
    );
    nothingToasted();

    announce(
      highlighting.complete({
        attempt: JobAttempt(2),
        made: { annotations: 3 },
      }),
    );
    expect(showSuccess).toHaveBeenCalledExactlyOnceWith('annotationComplete');
  });

  it('a failure with completed units → error that says the finds were kept', () => {
    const { announce } = setup();
    announce(
      queuedJob('job-1', undefined, {
        metadata: { completedUnits: ['Person', 'Place'] },
      }).failed(),
    );
    expect(showError).toHaveBeenCalledWith('annotationFailedPartial(kept=2)');
  });
});
