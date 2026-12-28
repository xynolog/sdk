/**
 * The delegated job goes to the panel of the motivation it was asked for,
 * whose control names that job: every motivation a person can delegate has
 * the control. No other panel shows it.
 */
import React from 'react';
import { describe, it, expect, vi, afterEach } from 'vitest';
import { screen, fireEvent } from '@testing-library/react';
import { renderInEnglish } from '../../../../test-utils';
import '@testing-library/jest-dom';
import {
  createMarkStateUnit,
  type MarkStateUnit,
  type XynologSession,
} from '@xynolog/sdk';
import { createTestSession } from '@xynolog/sdk/testing';
import type {
  LinkComponentProps,
  RouteBuilder,
} from '../../../../contexts/RoutingContext';
import { UnifiedAnnotationsPanel } from '../UnifiedAnnotationsPanel';
import {
  ANNOTATORS,
  annotatorKeyForMotivation,
  type AnnotatorKey,
} from '../../../../lib/annotation-registry';
import {
  resourceId,
  type Job,
  type MarkJobParams,
  type Motivation,
} from '@xynolog/core';
import { queuedJob } from '../../../../__tests__/queued-job';
import { testTiming } from '../../../../__tests__/test-timing';

const TestLink = ({ href, children, ...rest }: LinkComponentProps) => (
  <a href={href} {...rest}>
    {children}
  </a>
);
const testRoutes: RouteBuilder = { resourceDetail: (id) => `/r/${id}` };

type PanelProps = React.ComponentProps<typeof UnifiedAnnotationsPanel>;

const sessions: XynologSession[] = [];
const marks: MarkStateUnit[] = [];

afterEach(() => {
  vi.restoreAllMocks();
  for (const mark of marks.splice(0)) mark.dispose();
  for (const session of sessions.splice(0)) {
    session.client.dispose();
    session.dispose();
  }
  // The panel restores a resource's last tab from storage, over `initialTab`.
  localStorage.clear();
});

/** What a job of each motivation has to be asked. */
const ASKED: { [M in Motivation]: Extract<MarkJobParams, { motivation: M }> } =
  {
    highlighting: { motivation: 'highlighting' },
    commenting: { motivation: 'commenting' },
    assessing: { motivation: 'assessing' },
    linking: { motivation: 'linking', entityTypes: ['Person'] },
    tagging: { motivation: 'tagging', schemaId: 'mood', categories: ['calm'] },
  };

const jobOf = (motivation: Motivation): Job =>
  queuedJob('job-1', { jobType: 'mark', params: ASKED[motivation] }).running();

function harness() {
  const { session, client } = createTestSession({
    ...testTiming,
  });
  sessions.push(session);
  const mark = createMarkStateUnit(client, resourceId('res-1'));
  marks.push(mark);
  vi.spyOn(client.browse, 'profiles').mockResolvedValue([]);
  const cancel = vi
    .spyOn(client.job, 'cancel')
    .mockResolvedValue({ accepted: true, job: jobOf('linking') });
  return { session, mark, cancel };
}

const delegating = (
  session: XynologSession,
  mark: MarkStateUnit,
  motivation: Motivation,
  tab: AnnotatorKey,
): PanelProps => ({
  session,
  mark,
  annotations: [],
  annotators: ANNOTATORS,
  annotateMode: true,
  allEntityTypes: [],
  pendingAnnotation: null,
  delegatingMotivation: motivation,
  job: jobOf(motivation),
  failure: null,
  resourceId: resourceId('res-1'),
  initialTab: tab,
  Link: TestLink,
  routes: testRoutes,
});

// Every motivation the registry knows is one a person can delegate.
const motivations = Object.values(ANNOTATORS).map(({ motivation }) => {
  const tab = annotatorKeyForMotivation(motivation);
  if (!tab) throw new Error(`the registry names no panel for ${motivation}`);
  return { tab, motivation };
});

describe('UnifiedAnnotationsPanel: the delegated job', () => {
  it.each(motivations)(
    'gives a $motivation job to its panel, whose control asks for that job to be stopped',
    ({ tab, motivation }) => {
      const { session, mark, cancel } = harness();
      renderInEnglish(
        <UnifiedAnnotationsPanel
          {...delegating(session, mark, motivation, tab)}
        />,
      );

      fireEvent.click(screen.getByTestId('xynolog-delegate-control'));
      expect(cancel).toHaveBeenCalledExactlyOnceWith('job-1');
    },
  );

  it("shows the references panel nothing of another motivation's job", () => {
    const { session, mark } = harness();
    renderInEnglish(
      <UnifiedAnnotationsPanel
        {...delegating(session, mark, 'highlighting', 'reference')}
      />,
    );

    expect(screen.queryByTestId('xynolog-delegate-status')).toBeNull();
  });
});
