/**
 * DelegateProgress — the ONE display of a job, for every delegate section and
 * the resource-generate flow.
 *
 * Contract: presentational and provider-free — no XynologProvider, no session;
 * names, cancel and dismiss arrive as callbacks the caller wires. All it shows
 * is read from the job it is given.
 *
 * i18n contract: every string this component renders comes from
 * `translations`, but for what somebody wrote: the names people go by, what a
 * job was asked to go by, why it failed, what the resource it made is called.
 * Tests use key-echo strings ('tr.done') so an assertion failing means
 * "rendered something other than what was passed".
 */
import { describe, it, expect, vi } from 'vitest';
import { render, screen, waitFor } from '@testing-library/react';
import userEvent from '@testing-library/user-event';
import '@testing-library/jest-dom';
import {
  JobAttempt,
  JobError,
  TransportError,
  resourceId,
  type Job,
  type JobProgress,
  type JobReply,
  type UserId,
} from '@xynolog/core';
import { JobFailedError, type JobRequest } from '@xynolog/sdk';
import {
  DelegateProgress,
  type DelegateProgressProps,
} from '../DelegateProgress';
import { delegateProgressTranslations } from '../../lib/delegate-progress-copy';
import {
  ASKER,
  A_SUMMARY,
  GIVEN_BACK,
  HOLDER,
  STOP_ASKED,
  queuedJob,
} from '../../__tests__/queued-job';

const STATUS = 'xynolog-delegate-status';
const NOTES = 'xynolog-delegate-notes';
const SUBJECT = 'xynolog-delegate-subject';
const CONTROL = 'xynolog-delegate-control';
const BAR = 'xynolog-delegate-bar';
const PARAMS = 'xynolog-delegate-params';
const OUTCOME = 'xynolog-delegate-outcome';

/** Every string of the display as the name it is looked up by, with what is put into it. */
const echo = (key: string, params?: Record<string, unknown>): string =>
  params ? `tr.${key}(${Object.values(params).join('|')})` : `tr.${key}`;
const TR = delegateProgressTranslations(echo, {
  found: (count) => `tr.found(${count})`,
});

const NAMES: ReadonlyMap<UserId, string> = new Map([
  [ASKER, 'Alice'],
  [HOLDER, 'Bob'],
]);
const nameOf = (who: UserId): string => NAMES.get(who) ?? who;

const time = (timestamp: string): string =>
  new Date(timestamp).toLocaleString();

const LINKING: JobRequest = {
  jobType: 'mark',
  params: { motivation: 'linking', entityTypes: ['Person', 'Place'] },
};
const linking = queuedJob('job-1', LINKING);
const summary = queuedJob('job-1', A_SUMMARY);

const detecting: JobProgress = {
  percentage: 40,
  message: { code: 'detecting-entities', entityType: 'Person' },
  current: { kind: 'entity-type', value: 'Person' },
  processed: 1,
  total: 3,
};

function show(
  job: Job,
  props: Partial<Omit<DelegateProgressProps, 'job'>> = {},
) {
  const display = (
    shown: Job,
    over: Partial<Omit<DelegateProgressProps, 'job'>> = {},
  ) => (
    <DelegateProgress
      job={shown}
      failure={null}
      dataType="reference"
      nameOf={nameOf}
      translations={TR}
      {...props}
      {...over}
    />
  );
  const { container, rerender } = render(display(job));
  return {
    container,
    then: (
      shown: Job,
      over: Partial<Omit<DelegateProgressProps, 'job'>> = {},
    ) => rerender(display(shown, over)),
  };
}

const status = (): string | null => screen.getByTestId(STATUS).textContent;
const notes = (): (string | null)[] =>
  Array.from(screen.getByTestId(NOTES).children).map(
    (note) => note.textContent,
  );
const filledTo = (container: HTMLElement): string =>
  container.querySelector<HTMLElement>('.xynolog-progress-bar__fill')!.style
    .width;

/** What the queue answers a request for a stop. */
const stopping = (accepted: boolean): JobReply => ({
  accepted,
  job: linking.running({ cancelRequested: STOP_ASKED }),
});

describe('DelegateProgress', () => {
  it('renders provider-free — no session, no context, no providers', () => {
    // The embeddable contract: this must render standalone. If it ever reaches
    // for a provider, this throws rather than silently degrading.
    const { container } = show(linking.running({ progress: detecting }));
    expect(
      container.querySelector('.xynolog-delegate-progress'),
    ).toHaveAttribute('data-type', 'reference');
  });

  it('A1: renders the subject exactly once for one report', () => {
    // A status line and a detail line that both name the entity type produce
    // the IDENTICAL string, because the wire carries a code and not prose.
    // Singular `getByText` throws on multiple matches — that IS the assertion.
    show(linking.running({ progress: detecting }));
    expect(screen.getByText(/^tr\.subject/)).toBe(screen.getByTestId(SUBJECT));
    expect(status()).toBe('tr.codeDetectingEntities');
  });

  it('A2: renders no heading of its own — the section header is the title', () => {
    const { container } = show(linking.running({ progress: detecting }));
    expect(container.querySelector('h1,h2,h3,h4,h5,h6')).toBeNull();
  });

  it.each([
    ['a job that waits', linking.pending()],
    ['one that is held', linking.running()],
    ['one that is done', linking.complete()],
    ['one that failed', linking.failed()],
    ['one that was cancelled', linking.cancelled()],
  ])('A4: the bar is there for %s', (_, job) => {
    show(job);
    expect(screen.getByTestId(BAR)).toBeInTheDocument();
  });

  it('A5: every rendered string is traceable to translations', () => {
    const { container } = show(
      linking.running({ progress: detecting, lastAttempt: GIVEN_BACK }),
    );
    // Key-echo strings mean any text NOT starting `tr.` came from the component.
    const stray = Array.from(container.querySelectorAll('*'))
      .filter((el) => el.children.length === 0)
      .map((el) => el.textContent?.trim() ?? '')
      .filter((t) => t.length > 0 && !t.startsWith('tr.') && !/^[✨✕]$/.test(t))
      // The entity types are the asker's own words.
      .filter((t) => t !== 'Person, Place');
    expect(stray).toEqual([]);
  });

  it('renders the completed entity-type log when data + formatter are present, and none without the formatter', () => {
    const job = linking.running({
      progress: {
        ...detecting,
        completedItems: [{ value: 'Person', foundCount: 3 }],
      },
    });
    const { then } = show(job);
    expect(screen.getByText('Person:')).toBeInTheDocument();
    expect(screen.getByText('tr.found(3)')).toBeInTheDocument();

    then(job, { translations: delegateProgressTranslations(echo) });
    expect(screen.queryByText('Person:')).toBeNull();
  });

  it('a report with no position has no subject line', () => {
    show(
      linking.running({
        progress: {
          percentage: 60,
          message: { code: 'creating-tag-annotations', count: 4 },
        },
      }),
    );
    expect(screen.queryByTestId(SUBJECT)).toBeNull();
  });

  it('says what the job was asked to go by, in the words it was asked in', () => {
    show(linking.running());
    expect(screen.getByTestId(PARAMS)).toHaveTextContent('Person, Place');
  });
});

describe('DelegateProgress — whose the job is', () => {
  it('a job nobody has waits, for anybody to take, since it was made', () => {
    const job = linking.pending();
    show(job);
    expect(status()).toBe('tr.waiting');
    expect(notes()).toEqual([
      'tr.openToAnybody',
      `tr.since(${time(job.metadata.created)})`,
    ]);
  });

  it('a job that was asked of somebody waits for them, by their name', () => {
    show(
      queuedJob('job-1', LINKING, { metadata: { askedOf: HOLDER } }).pending(),
    );
    expect(notes()[0]).toBe('tr.askedOf(Bob)');
  });

  it('a held job says who has it, and when they last said something of it', () => {
    const job = linking.running({ progress: detecting });
    show(job);
    expect(notes()).toEqual([
      'tr.heldBy(Bob)',
      `tr.heardAt(${time(job.heardAt)})`,
    ]);
  });

  it('a job that failed and is to be tried again waits again, and says what went wrong', () => {
    show(
      linking.pending({
        lastAttempt: {
          ...GIVEN_BACK,
          error: JobError('the model is overloaded'),
        },
      }),
    );
    expect(status()).toBe('tr.waitingAgain');
    expect(notes()).toEqual([
      'tr.attemptFailed(1|the model is overloaded)',
      'tr.openToAnybody',
      // It waits since that attempt was over, not since it was made.
      `tr.since(${time(GIVEN_BACK.endedAt)})`,
    ]);
  });

  it('a job that was given back waits again, and says who gave it back', () => {
    show(linking.pending({ lastAttempt: GIVEN_BACK }));
    expect(status()).toBe('tr.waitingAgain');
    expect(notes()[0]).toBe('tr.attemptGivenBack(Bob)');
  });

  it('a second attempt goes on saying how the first ended', () => {
    show(linking.running({ attempt: JobAttempt(2), lastAttempt: GIVEN_BACK }));
    expect(notes()[0]).toBe('tr.attemptGivenBack(Bob)');
  });
});

describe('DelegateProgress — how far a job is', () => {
  it('a job just taken says it is worked on before its holder has reported', () => {
    // The queue holds an empty object until the first report.
    const { container, then } = show(linking.running());
    expect(status()).toBe('tr.inProgress');
    expect(filledTo(container)).toBe('0%');

    then(summary.running());
    expect(status()).toBe('tr.codeGeneratingResource');
  });

  it('a report of a percentage alone keeps that sentence', () => {
    const { container } = show(
      linking.running({ progress: { percentage: 5 } }),
    );
    expect(status()).toBe('tr.inProgress');
    expect(filledTo(container)).toBe('5%');
  });
});

describe('DelegateProgress — how a job ended', () => {
  it('a complete job fills the bar and says how many it made, whatever the last report said', () => {
    const { container } = show(
      linking.complete({
        progress: { ...detecting, percentage: 95 },
        made: { annotations: 7 },
      }),
    );
    expect(filledTo(container)).toBe('100%');
    expect(status()).toBe('tr.codeCompleteCreated(7|tr.nounLinking)');
  });

  it('a complete job that states nothing made is done, and claims no number', () => {
    show(summary.complete());
    expect(status()).toBe('tr.done');
  });

  it('a resource that was cut short says so', () => {
    const made = {
      resourceId: resourceId('res-2'),
      resourceName: 'Summary of PB',
    };
    const { then } = show(summary.complete({ made }));
    expect(status()).toBe('tr.codeCompleteGenerated');

    then(
      summary.complete({
        made,
        result: { truncated: true, citations: 0, citationsDropped: 0 },
      }),
    );
    expect(status()).toBe('tr.codeCompleteGeneratedTruncated');
  });

  it('links the resource a complete job made, by its own name', async () => {
    const onOpenResource = vi.fn();
    const { then } = show(summary.running(), { onOpenResource });
    expect(screen.queryByTestId(OUTCOME)).toBeNull();

    then(
      summary.complete({
        made: {
          resourceId: resourceId('res-2'),
          resourceName: 'Summary of PB',
        },
      }),
    );
    await userEvent.click(
      screen.getByRole('button', { name: 'Summary of PB' }),
    );
    expect(onOpenResource).toHaveBeenCalledExactlyOnceWith('res-2');
  });

  it("a failed job says that it did, with its holder's own words for why", () => {
    const { container } = show(linking.failed({ progress: detecting }));
    expect(status()).toBe('tr.failed');
    expect(notes()).toEqual(['the model refused']);
    expect(filledTo(container)).toBe('40%');
  });

  it('a cancelled job says so, who asked for it, and where it stopped', () => {
    const { container } = show(linking.cancelled({ progress: detecting }));
    expect(status()).toBe('tr.cancelled');
    expect(notes()).toEqual([`tr.stopAskedBy(Alice|${time(STOP_ASKED.at)})`]);
    expect(filledTo(container)).toBe('40%');
    expect(screen.getByTestId(SUBJECT)).toHaveTextContent('Person');
  });

  it('a job of which nothing more is learnt is said to be out of sight, not to have failed', () => {
    const { container } = show(linking.running({ progress: detecting }), {
      failure: new TransportError('the connection is gone', 'unavailable'),
      onCancel: vi.fn(async () => stopping(true)),
      onDismiss: vi.fn(),
    });
    expect(status()).toBe('tr.unfollowed');
    expect(
      container.querySelector('.xynolog-delegate-progress'),
    ).toHaveAttribute('data-standing', 'unfollowed');
    expect(screen.getByTestId(CONTROL)).toHaveAccessibleName('tr.close');
  });

  it('an ended job is shown by its own state, whatever the failure beside it', () => {
    show(linking.failed(), {
      failure: new JobFailedError('the model refused', 'job-1', undefined),
    });
    expect(status()).toBe('tr.failed');
  });
});

describe('DelegateProgress — its one control', () => {
  it('offers none when the caller wires neither callback', () => {
    show(linking.running());
    expect(screen.queryByTestId(CONTROL)).toBeNull();
  });

  it.each([
    ['waits', linking.pending()],
    ['is held', linking.running()],
  ])('asks for a stop while the job %s', async (_, job) => {
    const onCancel = vi.fn(async () => stopping(true));
    const onDismiss = vi.fn();
    show(job, { onCancel, onDismiss });

    const control = screen.getByTestId(CONTROL);
    expect(control).toHaveAccessibleName('tr.cancel');
    await userEvent.click(control);
    expect(onCancel).toHaveBeenCalledTimes(1);
    expect(onDismiss).not.toHaveBeenCalled();
  });

  it.each([
    ['done', linking.complete()],
    ['failed', linking.failed()],
    ['cancelled', linking.cancelled()],
  ])('dismisses once the job is %s', async (_, job) => {
    const onCancel = vi.fn(async () => stopping(true));
    const onDismiss = vi.fn();
    show(job, { onCancel, onDismiss });

    const control = screen.getByTestId(CONTROL);
    expect(control).toHaveAccessibleName('tr.close');
    await userEvent.click(control);
    expect(onDismiss).toHaveBeenCalledTimes(1);
    expect(onCancel).not.toHaveBeenCalled();
  });
});

// ───────────────────────────────────────────────────────────────────────────
// Between the click and the end. A held job ends when its holder stops, so it
// goes on on screen after the click. The control says it was pressed until the
// job is over, and takes that back when no stop was taken: the request refused,
// or answered as not accepted.
// ───────────────────────────────────────────────────────────────────────────
describe('DelegateProgress — between the click and the end', () => {
  /** A request for a stop which the test answers when it chooses. */
  function heldCancel() {
    let answer!: (reply: JobReply) => void;
    let refuse!: (error: Error) => void;
    const onCancel = vi.fn(
      () =>
        new Promise<JobReply>((resolve, reject) => {
          answer = resolve;
          refuse = reject;
        }),
    );
    return {
      onCancel,
      answer: (reply: JobReply) => answer(reply),
      refuse: (error: Error) => refuse(error),
    };
  }

  it('after a click the control is disabled and reads as cancelling', async () => {
    const held = heldCancel();
    show(linking.running(), { onCancel: held.onCancel });

    await userEvent.click(screen.getByTestId(CONTROL));

    expect(held.onCancel).toHaveBeenCalledTimes(1);
    expect(screen.getByTestId(CONTROL)).toBeDisabled();
    expect(screen.getByTestId(CONTROL)).toHaveAccessibleName('tr.cancelling');
  });

  it('a job a stop was asked for goes on, says who asked, and is cancelled only when it is', async () => {
    const onDismiss = vi.fn();
    const asked = linking.running({
      progress: detecting,
      cancelRequested: STOP_ASKED,
    });
    const { container, then } = show(asked, {
      onCancel: vi.fn(async () => stopping(true)),
      onDismiss,
    });

    expect(status()).toBe('tr.stopping');
    expect(notes()).toContain(`tr.stopAskedBy(Alice|${time(STOP_ASKED.at)})`);
    expect(filledTo(container)).toBe('40%');
    // Whoever asked, this display's control reads as pressed.
    expect(screen.getByTestId(CONTROL)).toBeDisabled();
    expect(screen.getByTestId(CONTROL)).toHaveAccessibleName('tr.cancelling');

    then(linking.cancelled({ progress: detecting }));
    expect(status()).toBe('tr.cancelled');
    expect(screen.getByTestId(CONTROL)).toBeEnabled();
    await userEvent.click(screen.getByTestId(CONTROL));
    expect(onDismiss).toHaveBeenCalledTimes(1);
  });

  it('a job whose holder was done before they stopped is done, and dismisses', async () => {
    const onDismiss = vi.fn();
    const onCancel = vi.fn(async () => stopping(true));
    const { then } = show(linking.running(), { onCancel, onDismiss });
    await userEvent.click(screen.getByTestId(CONTROL));
    await waitFor(() => expect(onCancel).toHaveBeenCalledTimes(1));

    then(
      linking.complete({
        made: { annotations: 7 },
        cancelRequested: STOP_ASKED,
      }),
    );
    expect(status()).toBe('tr.codeCompleteCreated(7|tr.nounLinking)');
    await userEvent.click(screen.getByTestId(CONTROL));
    expect(onDismiss).toHaveBeenCalledTimes(1);
  });

  it('a refused request puts the control back', async () => {
    const held = heldCancel();
    show(linking.running(), { onCancel: held.onCancel });

    await userEvent.click(screen.getByTestId(CONTROL));
    expect(screen.getByTestId(CONTROL)).toBeDisabled();
    held.refuse(new Error('the queue refused'));

    await waitFor(() => expect(screen.getByTestId(CONTROL)).toBeEnabled());
    expect(screen.getByTestId(CONTROL)).toHaveAccessibleName('tr.cancel');
  });

  it('a stop that was not accepted puts the control back', async () => {
    const held = heldCancel();
    show(linking.running(), { onCancel: held.onCancel });

    await userEvent.click(screen.getByTestId(CONTROL));
    expect(screen.getByTestId(CONTROL)).toBeDisabled();
    held.answer({ accepted: false, job: linking.running() });

    await waitFor(() => expect(screen.getByTestId(CONTROL)).toBeEnabled());
    expect(screen.getByTestId(CONTROL)).toHaveAccessibleName('tr.cancel');
  });
});
