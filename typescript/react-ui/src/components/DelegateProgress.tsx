'use client';

import { useState } from 'react';
import type {
  Job,
  JobAttempt,
  JobComplete,
  JobError,
  JobProgress,
  JobProgressMessage,
  JobReply,
  ResourceId,
  UserId,
} from '@xynolog/core';
import type { DelegationFailure } from '@xynolog/sdk';
import type { AnnotatorKey } from '../lib/annotation-registry';
import {
  requestParamsOf,
  type RequestParam,
} from '../lib/delegate-progress-copy';
import {
  isOver,
  jobStanding,
  motivationOf,
  reportedProgress,
  type JobStanding,
} from '../lib/job-standing';
import { ItemFoundLog } from './ItemFoundLog';

/**
 * Every string this component renders. Required by default and with NO English
 * fallbacks: a `tr.x || 'X'` default turns a forgotten key into English text in
 * a Japanese UI, silently and only at runtime. Required keys make the same
 * mistake a type error at the call site.
 *
 * The wire codes collapse to ONE required function rather than a key apiece:
 * the code→copy switch belongs in one place, and threading a string per code
 * through every call site would put a copy of it at each. Build it with
 * `delegateProgressCopy(t)`.
 *
 * A `who` is somebody's name and a `time` a moment as the reader's own locale
 * writes it, each put into the sentence as it is.
 */
export interface DelegateProgressTranslations {
  /** Control label while the job goes on. */
  cancel: string;
  /** Control label once a stop was asked for, until the job is over. */
  cancelling: string;
  /** Control label once the job is over. */
  close: string;

  /** Status line of a job nobody has. */
  waiting: string;
  /** Status line of a job nobody has, an attempt at which is over. */
  waitingAgain: string;
  /**
   * Status line of a running job whose holder has said nothing yet, or reported
   * a percentage alone: `JobProgress.message` is optional for exactly that.
   */
  inProgress: string;
  /** Localized copy for a progress code. */
  message: (m: JobProgressMessage) => string;
  /** Status line of a running job a stop was asked for: it goes on until its holder stops, and is cancelled then. */
  stopping: string;
  /** Status line of a job that may be going on, of which nothing more is learnt here. */
  unfollowed: string;
  /** Status line of a complete job that says nothing of what it made. */
  done: string;
  failed: string;
  cancelled: string;

  /** Note on a job that waits: whoever wants to may take it. */
  openToAnybody: string;
  /** Note on a job that waits: the one it was asked of. */
  askedOf: (who: string) => string;
  /** Note on a job that waits: since when. */
  since: (time: string) => string;
  /** Note on a job somebody has: who. */
  heldBy: (who: string) => string;
  /** Note on a job somebody has: when they last said something of it. */
  heardAt: (time: string) => string;
  /** Note on a job a stop was asked for, and on a cancelled one: who asked, and when. */
  stopAskedBy: (who: string, time: string) => string;
  /** Note on a job tried before: that attempt failed, with its holder's own words for why. */
  attemptFailed: (attempt: JobAttempt, error: JobError) => string;
  /** Note on a job tried before: whoever had it gave it back. */
  attemptGivenBack: (who: string) => string;

  /**
   * The subject line: what is being worked on, with its position when known.
   * Takes the wire's `{ kind, value }` — the localized name for `kind` is the
   * translation layer's business, not this component's.
   */
  subject: (
    current: NonNullable<JobProgress['current']>,
    done?: number,
    total?: number,
  ) => string;
  /**
   * Localized NAME for what the job was asked to go by. The VALUE beside it is
   * the user's own words and is never translated.
   */
  paramLabel: (name: RequestParam['name']) => string;
  /** Completed entity-type log line (reference flow only). */
  found?: (count: number) => string;
  /**
   * The found-of-~expected tally (reference flow only). Rendered only
   * when the wire carries BOTH counts: `entitiesExpected` absent means the
   * provider priced nothing — no claim — and a denominator is never
   * manufactured from it. The ~ is the copy's to render: the wire calls the
   * number approximate and the words should too.
   */
  tally?: (found: number, expected: number) => string;
}

/**
 * The CSS `data-type` hook: the annotator registry's keys plus generation. A
 * closed set, so it is typed as one — a typo in a bare string produces unstyled
 * chrome, silently.
 */
export type DelegateDataType = AnnotatorKey | 'generation';

export interface DelegateProgressProps {
  /**
   * The job, as the queue has it: what a `mark` or a `yield` unit holds as
   * `job$`. All that is shown of it is read from it: who has it, how far they
   * are, what it was asked to go by, how it ended and what it made.
   */
  job: Job;
  /**
   * Why the job is followed no further, which the unit holds as `failure$`.
   * Nothing in a job says that nobody here learns of it any more. Required for
   * that: a default would show such a job as one that goes on.
   */
  failure: DelegationFailure | null;
  dataType: DelegateDataType;
  /** What somebody goes by, from the DID the job names them by. */
  nameOf: (who: UserId) => string;
  /** Open the resource a complete job made, which is offered as a link by its own name. */
  onOpenResource?: ((resourceId: ResourceId) => void) | undefined;
  /**
   * Ask for the job to be stopped. `DelegateShell` passes the one its
   * `controls` hold.
   *
   * Resolves with what the queue answered, and rejects when the request was
   * refused. From the click the control reads as cancelling and cannot be
   * pressed again, until the job is over; an answer that the stop was not
   * `accepted`, or a refusal, gives it back.
   */
  onCancel?: (() => Promise<JobReply>) | undefined;
  /** Dismiss the display, once the job is over. `DelegateShell` passes its `controls`' dismiss. */
  onDismiss?: (() => void) | undefined;
  translations: DelegateProgressTranslations;
}

const ICONS: Record<JobStanding['is'], string> = {
  waiting: '⏳',
  running: '✨',
  stopping: '✋',
  unfollowed: '❔',
  complete: '✅',
  failed: '❌',
  cancelled: '⏹️',
};

/** A moment on the job's record as the reader's locale writes it. No clock: what it says stays true as time passes. */
const at = (timestamp: string): string => new Date(timestamp).toLocaleString();

/** What a complete job says it did. */
function doneLine(job: JobComplete, tr: DelegateProgressTranslations): string {
  const { made, result } = job;
  const motivation = motivationOf(job);
  if (made && 'annotations' in made && motivation)
    return tr.message({
      code: 'complete-created',
      count: made.annotations,
      motivation,
    });
  if (made && 'resourceId' in made)
    return tr.message({
      code: 'complete-generated',
      truncated:
        result !== undefined && 'truncated' in result && result.truncated,
    });
  return tr.done;
}

/** How the job stands, in one line. */
function statusLine(
  standing: JobStanding,
  tr: DelegateProgressTranslations,
): string {
  switch (standing.is) {
    case 'waiting':
      return standing.job.lastAttempt ? tr.waitingAgain : tr.waiting;
    case 'running': {
      const message = reportedProgress(standing.job)?.message;
      if (message) return tr.message(message);
      return standing.job.metadata.type === 'yield'
        ? tr.message({ code: 'generating-resource' })
        : tr.inProgress;
    }
    case 'stopping':
      return tr.stopping;
    case 'unfollowed':
      return tr.unfollowed;
    case 'complete':
      return doneLine(standing.job, tr);
    case 'failed':
      return tr.failed;
    case 'cancelled':
      return tr.cancelled;
  }
}

/** Whose the job is and why it stands so, a line each. */
function notesOf(
  job: Job,
  nameOf: DelegateProgressProps['nameOf'],
  tr: DelegateProgressTranslations,
): string[] {
  const triedBefore = (): string[] => {
    if (job.status !== 'pending' && job.status !== 'running') return [];
    const { lastAttempt } = job;
    if (!lastAttempt) return [];
    return [
      lastAttempt.error === undefined
        ? tr.attemptGivenBack(nameOf(lastAttempt.holder))
        : tr.attemptFailed(lastAttempt.attempt, lastAttempt.error),
    ];
  };
  switch (job.status) {
    case 'pending': {
      const { askedOf, created } = job.metadata;
      return [
        ...triedBefore(),
        askedOf === undefined ? tr.openToAnybody : tr.askedOf(nameOf(askedOf)),
        tr.since(at(job.lastAttempt?.endedAt ?? created)),
      ];
    }
    case 'running':
      return [
        ...triedBefore(),
        tr.heldBy(nameOf(job.holder)),
        tr.heardAt(at(job.heardAt)),
        ...(job.cancelRequested
          ? [
              tr.stopAskedBy(
                nameOf(job.cancelRequested.by),
                at(job.cancelRequested.at),
              ),
            ]
          : []),
      ];
    case 'complete':
      return [];
    case 'failed':
      return [job.error];
    case 'cancelled':
      return [
        tr.stopAskedBy(
          nameOf(job.cancelRequested.by),
          at(job.cancelRequested.at),
        ),
      ];
  }
}

/**
 * The one job display, for all five motivations and for a generation.
 *
 * Presentational and provider-free: no session, no context — names, cancel and
 * dismiss arrive as callbacks, so it renders identically on the page and in
 * embeddable (bring-your-own-session) hosts.
 *
 * One shape for every flow. What varies is the JOB, not flags: a subject line
 * appears because there is a subject, a link because a resource was made.
 * Per-flow opt-in flags (a title, a percent bar) would give unrelated layouts
 * from one component, and with them duplicate renders and doubled chrome.
 */
export function DelegateProgress({
  job,
  failure,
  dataType,
  nameOf,
  onOpenResource,
  onCancel,
  onDismiss,
  translations: tr,
}: DelegateProgressProps) {
  const standing = jobStanding(job, failure);
  const over = isOver(standing);
  const progress = reportedProgress(job);
  const params = requestParamsOf(job);
  const notes = notesOf(job, nameOf, tr);
  const made =
    job.status === 'complete' && job.made && 'resourceId' in job.made
      ? job.made
      : null;

  // A running job ends when its holder stops, so it goes on on screen after the
  // click; the control says it was pressed meanwhile, and goes on saying so for
  // as long as the job says that a stop was asked for, whoever asked. A display
  // follows one job: `DelegateShell` keys it by the job's id, so the next job's
  // display starts with its control live.
  const [cancelling, setCancelling] = useState(false);
  const cancel =
    onCancel &&
    (() => {
      setCancelling(true);
      onCancel().then(
        ({ accepted }) => {
          if (!accepted) setCancelling(false);
        },
        () => setCancelling(false),
      );
    });
  const pressed = !over && (cancelling || standing.is === 'stopping');

  return (
    <div
      className="xynolog-delegate-progress"
      data-type={dataType}
      data-standing={standing.is}
    >
      {params.length > 0 && (
        <div
          className="xynolog-delegate-progress__params"
          data-testid="xynolog-delegate-params"
        >
          {/* No block heading, but every parameter keeps its label: a bare
              "5" for Density says nothing. */}
          {params.map(({ name, value }) => (
            <span key={name} className="xynolog-delegate-progress__param">
              <span className="xynolog-delegate-progress__param-label">
                {tr.paramLabel(name)}:
              </span>{' '}
              <span>{value}</span>
            </span>
          ))}
        </div>
      )}

      {/* Kept uncapped — per-item counts are small in practice. */}
      {tr.found && progress?.completedItems && (
        <ItemFoundLog
          entries={progress.completedItems}
          formatFound={tr.found}
        />
      )}

      <div className="xynolog-delegate-progress__status">
        <span className="xynolog-delegate-progress__icon" aria-hidden="true">
          {ICONS[standing.is]}
        </span>
        <span data-testid="xynolog-delegate-status">
          {statusLine(standing, tr)}
        </span>
      </div>

      {notes.length > 0 && (
        <div
          className="xynolog-delegate-progress__notes"
          data-testid="xynolog-delegate-notes"
        >
          {notes.map((note) => (
            <div key={note}>{note}</div>
          ))}
        </div>
      )}

      {/* The honest denominator. Present only when the count-verifier
          priced one — both counts from the wire, zero manufactured. */}
      {tr.tally &&
        progress?.entitiesFound !== undefined &&
        progress.entitiesExpected !== undefined && (
          <div
            className="xynolog-delegate-progress__tally"
            data-testid="xynolog-delegate-tally"
          >
            {tr.tally(progress.entitiesFound, progress.entitiesExpected)}
          </div>
        )}

      {/* Stage above, subject beneath. */}
      {progress?.current && (
        <div
          className="xynolog-delegate-progress__subject"
          data-testid="xynolog-delegate-subject"
        >
          {tr.subject(progress.current, progress.processed, progress.total)}
        </div>
      )}

      {/* The resource the job made, by the name it goes by: user content, never translated. */}
      {made && onOpenResource && (
        <button
          type="button"
          onClick={() => onOpenResource(made.resourceId)}
          className="xynolog-delegate-progress__outcome"
          data-testid="xynolog-delegate-outcome"
        >
          {made.resourceName}
        </button>
      )}

      {/* The bar is there however the job stands: a job that waits, and one
          whose holder has reported nothing, has come no way at all. A complete
          one is 100% done by definition — its last report's number is a mid-run
          fact and must not survive the ending. One that ended otherwise stopped
          where its last report says. */}
      <div className="xynolog-progress-bar" data-testid="xynolog-delegate-bar">
        <div
          className="xynolog-progress-bar__fill"
          data-type={dataType}
          style={{
            width: `${standing.is === 'complete' ? 100 : progress === null ? 0 : progress.percentage}%`,
          }}
        />
      </div>

      {/* ONE control, its meaning set by how the job stands. */}
      {(over ? onDismiss : cancel) && (
        <button
          onClick={over ? onDismiss : cancel}
          disabled={pressed}
          className="xynolog-delegate-progress__control"
          data-testid="xynolog-delegate-control"
          title={over ? tr.close : pressed ? tr.cancelling : tr.cancel}
          aria-label={over ? tr.close : pressed ? tr.cancelling : tr.cancel}
          type="button"
        >
          ✕
        </button>
      )}
    </div>
  );
}
