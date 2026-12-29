/**
 * What the history says of a resource's jobs, with the package's own copy and
 * lines: what became of each, and whose it was. A log can hold events of types
 * this package does not know, which an earlier version of the knowledge base
 * wrote: each is a line all the same, by its type's own name.
 */
import { describe, it, expect, vi, afterEach } from 'vitest';
import { screen, within } from '@testing-library/react';
import '@testing-library/jest-dom';
import {
  JobAttempt,
  jobId,
  resourceId,
  userId,
  type AttributedEvent,
  type EventOfType,
  type PersistedEventType,
} from '@xynolog/core';
import type { XynologSession } from '@xynolog/sdk';
import { createTestSession } from '@xynolog/sdk/testing';
import type {
  LinkComponentProps,
  RouteBuilder,
} from '../../../contexts/RoutingContext';
import { AnnotationHistory } from '../AnnotationHistory';
import { renderInEnglish } from '../../../test-utils';
import { ASKER, HOLDER } from '../../../__tests__/queued-job';
import { testTiming } from '../../../__tests__/test-timing';

const DISPATCHER = 'did:web:kb.example.org:agents:dispatcher';

const TestLink = ({ href, children, ...rest }: LinkComponentProps) => (
  <a href={href} {...rest}>
    {children}
  </a>
);
const routes: RouteBuilder = { resourceDetail: (id) => `/r/${id}` };

type Line = [type: string, payload: AttributedEvent['payload']];

/** An event of a type this package knows, whose payload is held to that type's own. */
const known = <T extends PersistedEventType>(
  type: T,
  payload: EventOfType<T>['payload'],
): Line => [type, { ...payload }];

const held = (attempt: number) => ({
  jobId: jobId('job-1'),
  jobType: 'mark' as const,
  attempt: JobAttempt(attempt),
  holder: HOLDER,
});
const taken = (attempt: number): Line =>
  known('job:assigned', { ...held(attempt), requester: ASKER });

/** Events of a resource as its history carries them, in the order given. */
const history = (...events: Line[]): AttributedEvent[] =>
  events.map(([type, payload], at) => ({
    id: `event-${at}`,
    type,
    timestamp: '2026-10-01T00:00:00.000Z',
    resourceId: resourceId('res-1'),
    userId: userId(DISPATCHER),
    agent: { '@type': 'Software', '@id': DISPATCHER, name: 'Dispatcher' },
    version: 1,
    payload,
    metadata: { sequenceNumber: at + 1 },
  }));

const lines = (container: HTMLElement): HTMLElement[] =>
  Array.from(container.querySelectorAll<HTMLElement>('.xynolog-history-event'));
const said = (container: HTMLElement): (string | null | undefined)[] =>
  lines(container).map(
    (line) => line.querySelector('.xynolog-history-event__text')?.textContent,
  );

const sessions: XynologSession[] = [];

afterEach(() => {
  vi.restoreAllMocks();
  for (const session of sessions.splice(0)) {
    session.client.dispose();
    session.dispose();
  }
});

describe('AnnotationHistory: the events of a job', () => {
  it('says what became of a job, and by whom, by their name', async () => {
    const { session, client } = createTestSession({ ...testTiming });
    sessions.push(session);
    vi.spyOn(client.browse, 'profiles').mockResolvedValue([
      { '@type': 'Person', '@id': HOLDER, name: 'Bob' },
      { '@type': 'Person', '@id': ASKER, name: 'Alice' },
    ]);
    const { container } = renderInEnglish(
      <AnnotationHistory
        session={session}
        events={history(
          taken(1),
          known('job:failed', { ...held(1), error: 'busy', willRetry: true }),
          taken(2),
          known('job:released', held(2)),
          taken(3),
          known('job:cancel-accepted', {
            ...held(3),
            cancelRequestedBy: ASKER,
          }),
          known('job:cancelled', {
            ...held(3),
            requester: ASKER,
            cancelRequestedBy: ASKER,
          }),
        )}
        Link={TestLink}
        routes={routes}
      />,
    );

    expect(said(container)).toEqual([
      'Job Taken',
      'Try Failed, Job Waits Again',
      'Job Taken',
      'Job Given Back',
      'Job Taken',
      'Stop Asked For',
      'Job Cancelled',
    ]);
    expect(await screen.findAllByText('Bob')).toHaveLength(5);
    expect(screen.getAllByText('Alice')).toHaveLength(2);
    expect(screen.queryByText('Dispatcher')).toBeNull();
  });

  it('shows an event of a type it does not know by that name and its time, whatever it carries', () => {
    const unknown: Line[] = [
      ['job:started', { jobId: 'job-1', jobType: 'mark' }],
      ['job:progress', { annotation: null, annotationId: 7, holder: 7 }],
      ['mark:something', { annotation: { id: 7, target: 'nowhere' } }],
      ['yield:something', { name: ['not', 'a', 'name'], entityType: {} }],
      ['nothing-like-a-type', {}],
    ];
    const { container } = renderInEnglish(
      <AnnotationHistory
        session={null}
        events={history(taken(1), ...unknown)}
        Link={TestLink}
        routes={routes}
      />,
    );

    expect(said(container)).toEqual([
      'Job Taken',
      ...unknown.map(([type]) => type),
    ]);
    for (const line of lines(container).slice(1)) {
      expect(within(line).getByText('Dispatcher')).toBeInTheDocument();
      expect(
        line.querySelector('.xynolog-history-event__timestamp'),
      ).toHaveTextContent(
        new Date('2026-10-01T00:00:00.000Z').toLocaleDateString(),
      );
    }
  });
});
