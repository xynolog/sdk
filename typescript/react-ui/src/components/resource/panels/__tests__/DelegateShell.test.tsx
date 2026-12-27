/**
 * DelegateShell — the shared delegate-section chrome: the switch between the
 * form and the job, the control's meaning by how the job stands, one display
 * per job, and the names of the people a job names.
 */
import { describe, it, expect, vi, beforeEach, afterEach } from 'vitest';
import { render, screen, waitFor } from '@testing-library/react';
import userEvent from '@testing-library/user-event';
import '@testing-library/jest-dom';
import type { JobReply } from '@xynolog/core';
import { testTiming } from '../../../../__tests__/test-timing';
import type { XynologSession } from '@xynolog/sdk';
import { createTestSession } from '@xynolog/sdk/testing';
import { DelegateShell } from '../DelegateShell';
import {
  delegatedJobControls,
  markJobControls,
} from '../../../../lib/delegated-job-controls';
import { delegateProgressTranslations } from '../../../../lib/delegate-progress-copy';
import { HOLDER, queuedJob } from '../../../../__tests__/queued-job';

const noJob = delegatedJobControls(null, null, undefined);
const job = queuedJob('job-1');

/** Every string of the job's display as the name it is looked up by, with what is put into it. */
const TR = delegateProgressTranslations((key, params) =>
  params ? `tr.${key}(${Object.values(params).join('|')})` : `tr.${key}`,
);

const sessions: XynologSession[] = [];

describe('DelegateShell', () => {
  beforeEach(() => {
    localStorage.clear();
  });

  afterEach(() => {
    vi.restoreAllMocks();
    for (const session of sessions.splice(0)) {
      session.client.dispose();
      session.dispose();
    }
  });

  it('renders the form when there is no job, the job when there is', () => {
    const shell = (shown: ReturnType<typeof job.running> | null) => (
      <DelegateShell
        delegateType="tag"
        title="Annotate Tags"
        session={null}
        job={shown}
        failure={null}
        form={<button type="button">the form</button>}
        controls={noJob}
        progressProps={{ translations: TR }}
      />
    );
    const { rerender } = render(shell(null));
    expect(screen.getByText('the form')).toBeInTheDocument();

    rerender(shell(job.running()));
    expect(screen.queryByText('the form')).not.toBeInTheDocument();
    expect(screen.getByText('tr.inProgress')).toBeInTheDocument();
  });

  it('says a job is under way until it is over, one a stop was asked for included', () => {
    const shell = (shown: Parameters<typeof DelegateShell>[0]['job']) => (
      <DelegateShell
        delegateType="tag"
        title="t"
        session={null}
        job={shown}
        failure={null}
        form={null}
        controls={noJob}
        progressProps={{ translations: TR }}
      />
    );
    const { container, rerender } = render(shell(job.pending()));
    const widget = container.querySelector('.xynolog-delegate-widget');
    expect(widget).toHaveAttribute('data-delegating', 'true');

    const { cancelRequested } = job.cancelled();
    rerender(shell(job.running({ cancelRequested })));
    expect(widget).toHaveAttribute('data-delegating', 'true');

    rerender(shell(job.cancelled()));
    expect(widget).toHaveAttribute('data-delegating', 'false');
  });

  it('withholds dismiss while the job goes on, offers it once it is over', async () => {
    const onDismiss = vi.fn();
    const props = {
      delegateType: 'highlight' as const,
      title: 'Annotate Highlights',
      session: null,
      failure: null,
      form: <span>form</span>,
      controls: delegatedJobControls(null, null, onDismiss),
      progressProps: { translations: TR },
    };
    const { rerender } = render(
      <DelegateShell {...props} job={job.running()} />,
    );
    expect(screen.queryByLabelText('tr.close')).not.toBeInTheDocument();

    rerender(<DelegateShell {...props} job={job.cancelled()} />);
    expect(screen.queryByText('form')).not.toBeInTheDocument();
    await userEvent.click(screen.getByLabelText('tr.close'));
    expect(onDismiss).toHaveBeenCalledOnce();
  });

  it('says who has the job by the name in the knowledge base, and by their DID until that is known', async () => {
    const { session, client } = createTestSession({ ...testTiming });
    sessions.push(session);
    const profiles = vi
      .spyOn(client.browse, 'profiles')
      .mockResolvedValue([{ '@type': 'Person', '@id': HOLDER, name: 'Bob' }]);
    const shell = (shown: ReturnType<typeof job.running>) => (
      <DelegateShell
        delegateType="tag"
        title="t"
        session={session}
        job={shown}
        failure={null}
        form={null}
        controls={noJob}
        progressProps={{ translations: TR }}
      />
    );
    const { rerender } = render(shell(job.running()));
    expect(screen.getByText(`tr.heldBy(${HOLDER})`)).toBeInTheDocument();
    expect(await screen.findByText('tr.heldBy(Bob)')).toBeInTheDocument();

    // A report changes the job and not who has it: nobody is asked about twice.
    rerender(shell(job.running({ progress: { percentage: 50 } })));
    await waitFor(() =>
      expect(screen.getByText('tr.heldBy(Bob)')).toBeInTheDocument(),
    );
    expect(profiles).toHaveBeenCalledExactlyOnceWith([HOLDER]);
  });

  it("starts a second job's display live, though the first job's cancel was never answered", async () => {
    const { session, client } = createTestSession({ ...testTiming });
    sessions.push(session);
    vi.spyOn(client.browse, 'profiles').mockResolvedValue([]);
    vi.spyOn(client.job, 'cancel').mockReturnValue(
      new Promise<JobReply>(() => {}),
    );
    const running = (shown: ReturnType<typeof job.running>) => (
      <DelegateShell
        delegateType="reference"
        title="t"
        session={session}
        job={shown}
        failure={null}
        form={null}
        controls={markJobControls(session, undefined, shown)}
        progressProps={{ translations: TR }}
      />
    );
    const { rerender } = render(running(job.running()));
    await userEvent.click(screen.getByTestId('xynolog-delegate-control'));
    expect(screen.getByTestId('xynolog-delegate-control')).toBeDisabled();

    rerender(running(queuedJob('job-2').running()));
    expect(screen.getByTestId('xynolog-delegate-control')).toBeEnabled();
    expect(screen.getByTestId('xynolog-delegate-control')).toHaveAccessibleName(
      'tr.cancel',
    );
  });

  it('does not compile when it is given no controls of its job: a panel cannot leave the control out', () => {
    const elements = [
      // @ts-expect-error no controls: the display would show no cancel
      <DelegateShell
        delegateType="tag"
        title="t"
        session={null}
        job={job.running()}
        failure={null}
        form={null}
        progressProps={{ translations: TR }}
      />,
      <DelegateShell
        // @ts-expect-error controls written in place, not made from a job
        controls={{ onCancel: undefined, onDismiss: () => {} }}
        delegateType="tag"
        title="t"
        session={null}
        job={job.running()}
        failure={null}
        form={null}
        progressProps={{ translations: TR }}
      />,
      <DelegateShell
        // @ts-expect-error a cancel handed to the display around the job's controls
        progressProps={{ translations: TR, onCancel: () => {} }}
        delegateType="tag"
        title="t"
        session={null}
        job={job.running()}
        failure={null}
        form={null}
        controls={noJob}
      />,
    ];
    expect(elements).toHaveLength(3);
  });

  it('persists the expand state per delegate type', async () => {
    render(
      <DelegateShell
        delegateType="reference"
        title="Annotate References"
        session={null}
        job={null}
        failure={null}
        form={<span>form</span>}
        controls={noJob}
        progressProps={{ translations: TR }}
      />,
    );
    await userEvent.click(
      screen.getByRole('button', { name: /Annotate References/ }),
    );
    expect(screen.queryByText('form')).not.toBeInTheDocument();
    expect(localStorage.getItem('delegate-section-expanded-reference')).toBe(
      'false',
    );
  });
});
