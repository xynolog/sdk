/**
 * The rendering half of detection's denominator: the progress surface shows
 * found-of-~expected when the count-verifier has priced a denominator. (The
 * jobs half puts `entitiesExpected`, the verifier's cumulative priced total,
 * on progress frames beside `entitiesFound`.)
 *
 * The wire's absence discipline carries through to the render, in both
 * directions: `entitiesExpected` ABSENT means "no claim" (no verifying
 * provider, or nothing priced yet) — no tally renders and no denominator is
 * ever manufactured. `entitiesFound: 0` PRESENT is a real count — "0 of ~37"
 * is information, not an error state. And like every string this widget
 * renders, the copy comes from a caller-supplied translator: no translator,
 * no line, no English fallback.
 */
import { describe, it, expect } from 'vitest';
import { render, screen } from '@testing-library/react';
import '@testing-library/jest-dom';
import type { JobProgress } from '@xynolog/core';
import { DelegateProgress } from '../DelegateProgress';
import { delegateProgressTranslations } from '../../lib/delegate-progress-copy';
import { queuedJob } from '../../__tests__/queued-job';

const TALLY = 'xynolog-delegate-tally';

const echo = (key: string): string => `tr.${key}`;

/** The display of a linking job whose last report counts so. */
const display = (
  counts: Pick<JobProgress, 'entitiesFound' | 'entitiesExpected'>,
  tally: ((found: number, expected: number) => string) | undefined,
) => (
  <DelegateProgress
    job={queuedJob('job-1', {
      jobType: 'mark',
      params: { motivation: 'linking', entityTypes: ['Person'] },
    }).running({
      progress: {
        percentage: 40,
        message: { code: 'detecting-entities', entityType: 'Person' },
        ...counts,
      },
    })}
    failure={null}
    dataType="reference"
    nameOf={(who) => who}
    translations={delegateProgressTranslations(echo, { tally })}
  />
);

const tally = (found: number, expected: number): string =>
  `tr.tally(${found}/${expected})`;

describe('DelegateProgress — the denominator tally', () => {
  it('renders found of ~expected when the wire prices both', () => {
    render(display({ entitiesFound: 7, entitiesExpected: 37 }, tally));
    expect(screen.getByTestId(TALLY)).toHaveTextContent('tr.tally(7/37)');
  });

  it('renders NO tally when entitiesExpected is absent — a denominator is never manufactured', () => {
    render(display({ entitiesFound: 7 }, tally));
    expect(screen.queryByTestId(TALLY)).not.toBeInTheDocument();
  });

  it('zero found is a real count, not absence: renders 0 of ~expected', () => {
    render(display({ entitiesFound: 0, entitiesExpected: 37 }, tally));
    expect(screen.getByTestId(TALLY)).toHaveTextContent('tr.tally(0/37)');
  });

  it('no tally translator, no line — flows without the copy render nothing', () => {
    render(display({ entitiesFound: 7, entitiesExpected: 37 }, undefined));
    expect(screen.queryByTestId(TALLY)).not.toBeInTheDocument();
  });
});
