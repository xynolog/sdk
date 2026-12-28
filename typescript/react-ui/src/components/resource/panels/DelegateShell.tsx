'use client';

import { useState, useEffect, type ReactNode } from 'react';
import type { Job } from '@xynolog/core';
import type { DelegationFailure, XynologSession } from '@xynolog/sdk';
import {
  DelegateProgress,
  type DelegateProgressProps,
  type DelegateDataType,
} from '../../DelegateProgress';
import { useNames } from '../../../hooks/useNames';
import type { DelegatedJobControls } from '../../../lib/delegated-job-controls';
import { isOver, jobStanding, namedIn } from '../../../lib/job-standing';

export interface DelegateShellProps {
  /** localStorage persist-key suffix and CSS `data-type`. */
  delegateType: DelegateDataType;
  /** Collapsible section title (already translated). */
  title: string;
  /** Session whose knowledge base says what the people a job names go by; null leaves them their DIDs. */
  session: XynologSession | null;
  /**
   * The job this section asked for, as its unit holds it (`job$`): shown from
   * when the queue has it until it is dismissed. Null shows the form.
   */
  job: Job | null;
  /** Why the job is followed no further, as its unit holds it (`failure$`). */
  failure: DelegationFailure | null;
  /** The per-motivation form (fields + submit) — shown when no job is. */
  form: ReactNode;
  /**
   * What the display's one control does: ask for `job` to be stopped while it
   * goes on, dismiss it once it is over. Made by `delegatedJobControls` or
   * `markJobControls` from the job, never written in place, so no display can
   * be composed that leaves out how its job is stopped.
   */
  controls: DelegatedJobControls;
  /**
   * Pass-through config for the job's display (translations, what opens the
   * resource it made). It carries no cancel and no dismiss: those are
   * `controls`.
   *
   * Required because `translations` is: the shell renders the job's display
   * itself, so a caller that omitted this would render untranslated chrome —
   * the failure the widget's required translations exist to make impossible.
   */
  progressProps: Omit<
    DelegateProgressProps,
    'job' | 'failure' | 'dataType' | 'nameOf' | 'onCancel' | 'onDismiss'
  >;
}

/**
 * The one delegate-section chrome: collapsible header with persisted expand
 * state, the delegating wrapper, and the form-vs-job switch. Every
 * motivation's panel composes this shell with its own fields — the fields
 * differ per motivation by design (instructions/tone/density vs entity chips
 * vs schema+categories), so the shell owns only what is genuinely shared.
 */
export function DelegateShell({
  delegateType,
  title,
  session,
  job,
  failure,
  form,
  controls,
  progressProps,
}: DelegateShellProps) {
  const nameOf = useNames(session?.client ?? null, job ? namedIn(job) : []);
  const [isExpanded, setIsExpanded] = useState(() => {
    if (typeof window === 'undefined') return true;
    const stored = localStorage.getItem(
      `delegate-section-expanded-${delegateType}`,
    );
    return stored ? stored === 'true' : true;
  });

  useEffect(() => {
    if (typeof window === 'undefined') return;
    localStorage.setItem(
      `delegate-section-expanded-${delegateType}`,
      String(isExpanded),
    );
  }, [isExpanded, delegateType]);

  return (
    <div className="xynolog-panel__section">
      <button
        onClick={() => setIsExpanded(!isExpanded)}
        className="xynolog-panel__section-title xynolog-panel__section-title--collapsible"
        aria-expanded={isExpanded}
        type="button"
      >
        <span>{title}</span>
        <span
          className="xynolog-panel__section-chevron"
          data-expanded={isExpanded}
        >
          ›
        </span>
      </button>
      {isExpanded && (
        <div
          className="xynolog-delegate-widget"
          data-delegating={
            job !== null && !isOver(jobStanding(job, failure))
              ? 'true'
              : 'false'
          }
          data-type={delegateType}
        >
          {!job && form}
          {job && (
            <DelegateProgress
              // One display per job: what it holds of its own, such as a
              // pressed cancel, does not carry over to the next job.
              key={job.metadata.id}
              job={job}
              failure={failure}
              dataType={delegateType}
              nameOf={nameOf}
              {...progressProps}
              onCancel={controls.onCancel}
              onDismiss={controls.onDismiss}
            />
          )}
        </div>
      )}
    </div>
  );
}
