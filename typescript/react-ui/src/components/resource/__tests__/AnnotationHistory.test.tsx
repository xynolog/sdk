import { describe, it, expect, vi, beforeEach } from 'vitest';
import React from 'react';
import { screen } from '@testing-library/react';
import '@testing-library/jest-dom';
import type { AttributedEvent } from '@xynolog/core';
import type {
  LinkComponentProps,
  RouteBuilder,
} from '../../../contexts/RoutingContext';
import { AnnotationHistory } from '../AnnotationHistory';
import type { HistoryEvent } from '../HistoryEvent';
import { renderWithProviders } from '../../../test-utils';
import { testTiming } from '../../../__tests__/test-timing';

// Mock @xynolog/core - must use importOriginal to preserve EventBus etc.
vi.mock('@xynolog/core', async (importOriginal) => {
  const actual = await importOriginal<typeof import('@xynolog/core')>();
  return {
    ...actual,
    getAnnotationIdFromEvent: vi.fn(() => null),
  };
});

// Mock TranslationContext
vi.mock('../../../contexts/TranslationContext', () => ({
  useTranslations: vi.fn(() => (key: string) => {
    const translations: Record<string, string> = {
      history: 'History',
      loading: 'Loading...',
      failed: 'Could not load history.',
      retry: 'Try again',
    };
    return translations[key] || key;
  }),
  TranslationProvider: ({ children }: { children: React.ReactNode }) =>
    children,
}));

// Mock HistoryEvent to avoid deep rendering and mocking all its dependencies
const MockHistoryEvent = vi.fn(
  ({ event }: React.ComponentProps<typeof HistoryEvent>) => (
    <div data-testid={`history-event-${event.id}`}>{event.type}</div>
  ),
);

vi.mock('../HistoryEvent', () => ({
  HistoryEvent: (props: React.ComponentProps<typeof HistoryEvent>) =>
    MockHistoryEvent(props),
}));

import { getAnnotationIdFromEvent, resourceId, userId } from '@xynolog/core';
const mockGetAnnotationId = getAnnotationIdFromEvent as ReturnType<
  typeof vi.fn
>;

const USER = 'did:web:example.org:users:user-1';

/** An event as a history reply carries it: the stored event and its actor's agent. */
function makeStoredEvent(
  id: string,
  type: string,
  seq: number,
): AttributedEvent {
  return {
    id,
    type,
    timestamp: '2026-03-06T12:00:00Z',
    resourceId: resourceId('res-1'),
    userId: userId(USER),
    agent: { '@type': 'Person', '@id': USER },
    version: 1,
    payload: {},
    metadata: {
      sequenceNumber: seq,
    },
  };
}

const MockLink = ({ href, children, ...props }: LinkComponentProps) => (
  <a href={href} {...props}>
    {children}
  </a>
);
const mockRoutes: RouteBuilder = {
  resourceDetail: (id: string) => `/resources/${id}`,
};

describe('AnnotationHistory', () => {
  beforeEach(() => {
    vi.clearAllMocks();
    mockGetAnnotationId.mockReturnValue(null);
  });

  it('renders loading state', () => {
    renderWithProviders(
      <AnnotationHistory
        session={null}
        events={[]}
        eventsLoading
        Link={MockLink}
        routes={mockRoutes}
      />,
      testTiming,
    );

    expect(screen.getByText('History')).toBeInTheDocument();
    expect(screen.getByText('Loading...')).toBeInTheDocument();
  });

  describe('terminal load failure', () => {
    // A panel that derives `loading` from `eventsData === undefined` and has
    // no error input leaves a failed load on "Loading..." for ever.

    it('reports the failure instead of staying on the loading text', () => {
      renderWithProviders(
        <AnnotationHistory
          session={null}
          events={[]}
          eventsLoading={false}
          eventsError={new Error('Resource not found')}
          Link={MockLink}
          routes={mockRoutes}
        />,
        testTiming,
      );

      expect(screen.queryByText('Loading...')).not.toBeInTheDocument();
      expect(screen.getByText('Could not load history.')).toBeInTheDocument();
    });

    it('offers a retry that calls back', async () => {
      const onRetryEvents = vi.fn();
      const { default: userEvent } =
        await import('@testing-library/user-event');

      renderWithProviders(
        <AnnotationHistory
          session={null}
          events={[]}
          eventsError={new Error('boom')}
          onRetryEvents={onRetryEvents}
          Link={MockLink}
          routes={mockRoutes}
        />,
        testTiming,
      );

      await userEvent.click(screen.getByRole('button', { name: 'Try again' }));
      expect(onRetryEvents).toHaveBeenCalledTimes(1);
    });

    it('the failure beats the loading state — a dead request is not still loading', () => {
      renderWithProviders(
        <AnnotationHistory
          session={null}
          events={[]}
          eventsLoading
          eventsError={new Error('boom')}
          Link={MockLink}
          routes={mockRoutes}
        />,
        testTiming,
      );

      expect(screen.getByText('Could not load history.')).toBeInTheDocument();
    });
  });

  it('renders null when no events', () => {
    const { container } = renderWithProviders(
      <AnnotationHistory
        session={null}
        events={[]}
        Link={MockLink}
        routes={mockRoutes}
      />,
      testTiming,
    );

    expect(container.innerHTML).toBe('');
  });

  it('renders events sorted by sequence number', () => {
    const events = [
      makeStoredEvent('e3', 'mark:added', 3),
      makeStoredEvent('e1', 'mark:added', 1),
      makeStoredEvent('e2', 'mark:added', 2),
    ];

    renderWithProviders(
      <AnnotationHistory
        session={null}
        events={events}
        Link={MockLink}
        routes={mockRoutes}
      />,
      testTiming,
    );

    const renderedEvents = screen.getAllByTestId(/^history-event-/);
    expect(renderedEvents).toHaveLength(3);
    expect(renderedEvents[0]).toHaveAttribute(
      'data-testid',
      'history-event-e1',
    );
    expect(renderedEvents[1]).toHaveAttribute(
      'data-testid',
      'history-event-e2',
    );
    expect(renderedEvents[2]).toHaveAttribute(
      'data-testid',
      'history-event-e3',
    );
  });

  it('leaves out that a job is done, whose results have lines of their own', () => {
    const events = [
      makeStoredEvent('e1', 'mark:added', 1),
      makeStoredEvent('e2', 'job:assigned', 2),
      makeStoredEvent('e3', 'job:completed', 3),
      makeStoredEvent('e4', 'mark:body-updated', 4),
    ];

    renderWithProviders(
      <AnnotationHistory
        session={null}
        events={events}
        Link={MockLink}
        routes={mockRoutes}
      />,
      testTiming,
    );

    expect(
      screen.getAllByTestId(/^history-event-/).map((line) => line.textContent),
    ).toEqual(['mark:added', 'job:assigned', 'mark:body-updated']);
  });

  it('passes isRelated when hovered annotation matches event', () => {
    const events = [makeStoredEvent('e1', 'mark:added', 1)];
    mockGetAnnotationId.mockReturnValue('ann-1');

    renderWithProviders(
      <AnnotationHistory
        session={null}
        events={events}
        hoveredAnnotationId="ann-1"
        Link={MockLink}
        routes={mockRoutes}
      />,
      testTiming,
    );

    expect(MockHistoryEvent).toHaveBeenCalledWith(
      expect.objectContaining({ isRelated: true }),
    );
  });

  it('renders history panel structure with title and list', () => {
    const events = [makeStoredEvent('e1', 'mark:added', 1)];

    const { container } = renderWithProviders(
      <AnnotationHistory
        session={null}
        events={events}
        Link={MockLink}
        routes={mockRoutes}
      />,
      testTiming,
    );

    expect(
      container.querySelector('.xynolog-history-panel'),
    ).toBeInTheDocument();
    expect(
      container.querySelector('.xynolog-history-panel__title'),
    ).toBeInTheDocument();
    expect(
      container.querySelector('.xynolog-history-panel__list'),
    ).toBeInTheDocument();
  });
});
