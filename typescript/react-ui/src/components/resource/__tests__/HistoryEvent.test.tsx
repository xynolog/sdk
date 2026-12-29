import { describe, it, expect, vi, beforeEach } from 'vitest';
import { screen, fireEvent, act } from '@testing-library/react';
import '@testing-library/jest-dom';
import type { Agent, AttributedEvent, UserId } from '@xynolog/core';
import type {
  LinkComponentProps,
  RouteBuilder,
} from '../../../contexts/RoutingContext';
import { HistoryEvent } from '../HistoryEvent';
import { interpolateTranslation } from '../../../lib/translation-interpolation';
import { renderWithProviders } from '../../../test-utils';
import { testTiming } from '../../../__tests__/test-timing';
import en from '../../../../translations/en.json';

// Mock @xynolog/core - must use importOriginal to preserve EventBus etc.
vi.mock('@xynolog/core', async (importOriginal) => {
  const actual = await importOriginal<typeof import('@xynolog/core')>();
  return {
    ...actual,
    getAnnotationIdFromEvent: vi.fn(() => null),
  };
});

// Stable mock return values (defined outside vi.mock to avoid re-render loops)
const mockDisplayContent = {
  exact: 'Test content',
  isTag: false,
  isQuoted: false,
};
const mockEmptyDisplayContent = null;
const mockTagContent = { exact: 'Person', isTag: true, isQuoted: false };
const mockQuotedContent = {
  exact: 'quoted text',
  isTag: false,
  isQuoted: true,
};
const mockEntityTypes: string[] = [];
const mockCreationDetails = null;

// Mock event-formatting utilities
vi.mock('../event-formatting', () => ({
  formatEventType: vi.fn((_type: string, t: (key: string) => string) =>
    t('resourceCreated'),
  ),
  getEventEmoji: vi.fn(() => '\u{1F4C4}'),
  formatRelativeTime: vi.fn(() => '2 minutes ago'),
  getEventDisplayContent: vi.fn(() => mockDisplayContent),
  getEventEntityTypes: vi.fn(() => mockEntityTypes),
  getResourceCreationDetails: vi.fn(() => mockCreationDetails),
  jobPrincipal: vi.fn(() => null),
}));

import { getAnnotationIdFromEvent, resourceId, userId } from '@xynolog/core';
import {
  formatEventType,
  getEventDisplayContent,
  getEventEntityTypes,
  getResourceCreationDetails,
  jobPrincipal,
} from '../event-formatting';

const mockGetAnnotationId = getAnnotationIdFromEvent as ReturnType<
  typeof vi.fn
>;
const mockGetEventDisplayContent = getEventDisplayContent as ReturnType<
  typeof vi.fn
>;
const mockGetEventEntityTypes = getEventEntityTypes as ReturnType<typeof vi.fn>;
const mockGetResourceCreationDetails = getResourceCreationDetails as ReturnType<
  typeof vi.fn
>;
const mockFormatEventType = formatEventType as ReturnType<typeof vi.fn>;
const mockJobPrincipal = jobPrincipal as ReturnType<typeof vi.fn>;

const KB = 'did:web:xynoplex.github.io:xynoplex-template-kb';
const PERSON = `${KB}:users:59523dd4-a0e3-4c1c-8c2d-7fcbe3d789dd`;
const WORKER = `${KB}:agents:xynolog-worker`;

/** An event as a history reply carries it: the stored event and its actor's agent. */
function makeStoredEvent(
  overrides: Partial<AttributedEvent> = {},
): AttributedEvent {
  const agent: Agent = {
    '@type': 'Person',
    '@id': PERSON,
    name: 'Adam Pingel',
  };
  return {
    id: 'evt-1',
    type: 'yield:created',
    timestamp: '2026-03-06T12:00:00Z',
    resourceId: resourceId('res-1'),
    userId: userId(PERSON),
    agent,
    version: 1,
    payload: {
      name: 'Test',
      format: 'text/plain',
      contentChecksum: 'abc',
      generator: agent,
      creator: agent,
      wasAttributedTo: agent,
    },
    ...overrides,
    metadata: {
      sequenceNumber: 1,
    },
  };
}

const mockT = (key: string) => key;
const mockNameOf = (who: UserId): string => `the name of ${who}`;
const MockLink = ({ href, children, ...props }: LinkComponentProps) => (
  <a href={href} {...props}>
    {children}
  </a>
);
const mockRoutes: RouteBuilder = {
  resourceDetail: (id: string) => `/resources/${id}`,
};

describe('HistoryEvent', () => {
  beforeEach(() => {
    vi.clearAllMocks();
    mockGetAnnotationId.mockReturnValue(null);
    mockGetEventDisplayContent.mockReturnValue(mockDisplayContent);
    mockGetEventEntityTypes.mockReturnValue(mockEntityTypes);
    mockGetResourceCreationDetails.mockReturnValue(mockCreationDetails);
    mockJobPrincipal.mockReturnValue(null);
  });

  it('renders basic event with display content', () => {
    const event = makeStoredEvent();
    renderWithProviders(
      <HistoryEvent
        event={event}
        annotations={[]}
        allEvents={[event]}
        isRelated={false}
        nameOf={mockNameOf}
        t={mockT}
        Link={MockLink}
        routes={mockRoutes}
      />,
      testTiming,
    );

    expect(screen.getByText('Test content')).toBeInTheDocument();
    expect(screen.getByText('2 minutes ago')).toBeInTheDocument();
  });

  it('renders emoji from getEventEmoji', () => {
    const event = makeStoredEvent();
    renderWithProviders(
      <HistoryEvent
        event={event}
        annotations={[]}
        allEvents={[event]}
        isRelated={false}
        nameOf={mockNameOf}
        t={mockT}
        Link={MockLink}
        routes={mockRoutes}
      />,
      testTiming,
    );

    expect(screen.getByText('\u{1F4C4}')).toBeInTheDocument();
  });

  it('renders as div when no annotationUri', () => {
    mockGetAnnotationId.mockReturnValue(null);
    const event = makeStoredEvent();
    const { container } = renderWithProviders(
      <HistoryEvent
        event={event}
        annotations={[]}
        allEvents={[event]}
        isRelated={false}
        nameOf={mockNameOf}
        t={mockT}
        Link={MockLink}
        routes={mockRoutes}
      />,
      testTiming,
    );

    const wrapper = container.querySelector('.xynolog-history-event');
    expect(wrapper?.tagName).toBe('DIV');
  });

  it('renders as button when annotationUri exists', () => {
    mockGetAnnotationId.mockReturnValue('http://localhost/annotations/ann-1');
    const event = makeStoredEvent({ type: 'mark:added' });
    const { container } = renderWithProviders(
      <HistoryEvent
        event={event}
        annotations={[]}
        allEvents={[event]}
        isRelated={false}
        nameOf={mockNameOf}
        t={mockT}
        Link={MockLink}
        routes={mockRoutes}
      />,
      testTiming,
    );

    const wrapper = container.querySelector('.xynolog-history-event');
    expect(wrapper?.tagName).toBe('BUTTON');
  });

  it('calls onEventClick when button is clicked', () => {
    const annotationUri = 'http://localhost/annotations/ann-1';
    mockGetAnnotationId.mockReturnValue(annotationUri);
    const onEventClick = vi.fn();
    const event = makeStoredEvent({ type: 'mark:added' });

    renderWithProviders(
      <HistoryEvent
        event={event}
        annotations={[]}
        allEvents={[event]}
        isRelated={false}
        nameOf={mockNameOf}
        t={mockT}
        Link={MockLink}
        routes={mockRoutes}
        onEventClick={onEventClick}
      />,
      testTiming,
    );

    const button = screen.getByRole('button');
    fireEvent.click(button);
    expect(onEventClick).toHaveBeenCalledWith(annotationUri);
  });

  it('sets data-related attribute based on isRelated prop', () => {
    const event = makeStoredEvent();
    const { container } = renderWithProviders(
      <HistoryEvent
        event={event}
        annotations={[]}
        allEvents={[event]}
        isRelated={true}
        nameOf={mockNameOf}
        t={mockT}
        Link={MockLink}
        routes={mockRoutes}
      />,
      testTiming,
    );

    const wrapper = container.querySelector('.xynolog-history-event');
    expect(wrapper).toHaveAttribute('data-related', 'true');
  });

  it('sets data-related=false when not related', () => {
    const event = makeStoredEvent();
    const { container } = renderWithProviders(
      <HistoryEvent
        event={event}
        annotations={[]}
        allEvents={[event]}
        isRelated={false}
        nameOf={mockNameOf}
        t={mockT}
        Link={MockLink}
        routes={mockRoutes}
      />,
      testTiming,
    );

    const wrapper = container.querySelector('.xynolog-history-event');
    expect(wrapper).toHaveAttribute('data-related', 'false');
  });

  it('names the actor the reply names', () => {
    const event = makeStoredEvent();
    renderWithProviders(
      <HistoryEvent
        event={event}
        annotations={[]}
        allEvents={[event]}
        isRelated={false}
        nameOf={mockNameOf}
        t={mockT}
        Link={MockLink}
        routes={mockRoutes}
      />,
      testTiming,
    );

    expect(screen.getByText('Adam Pingel')).toBeInTheDocument();
  });

  it('shows a person the reply does not name by their DID', () => {
    const event = makeStoredEvent({
      agent: { '@type': 'Person', '@id': PERSON },
    });
    renderWithProviders(
      <HistoryEvent
        event={event}
        annotations={[]}
        allEvents={[event]}
        isRelated={false}
        nameOf={mockNameOf}
        t={mockT}
        Link={MockLink}
        routes={mockRoutes}
      />,
      testTiming,
    );

    expect(screen.getByText(PERSON)).toBeInTheDocument();
  });

  it('names what the actor used beside them, each thing by its name', () => {
    const event = makeStoredEvent({
      userId: userId(WORKER),
      agent: {
        '@type': 'Software',
        '@id': WORKER,
        name: 'xynolog-worker',
      },
      instrument: [
        { name: 'google/gemma-3-27b', provider: 'openrouter' },
        { name: 'Tesseract', version: '5.4.1' },
      ],
    });
    const words: Record<string, string> = en.AnnotationHistory;
    renderWithProviders(
      <HistoryEvent
        event={event}
        annotations={[]}
        allEvents={[event]}
        isRelated={false}
        nameOf={mockNameOf}
        t={(key, params = {}) =>
          interpolateTranslation(words[key], params, 'en')
        }
        Link={MockLink}
        routes={mockRoutes}
      />,
      testTiming,
    );

    expect(
      screen.getByText('xynolog-worker, with google/gemma-3-27b, Tesseract'),
    ).toBeInTheDocument();
  });

  it('names whom an event of a job is about, not the queue that records it', () => {
    mockJobPrincipal.mockReturnValue(PERSON);
    const event = makeStoredEvent({
      type: 'job:assigned',
      userId: userId(WORKER),
      agent: { '@type': 'Software', '@id': WORKER },
    });
    renderWithProviders(
      <HistoryEvent
        event={event}
        annotations={[]}
        allEvents={[event]}
        isRelated={false}
        nameOf={mockNameOf}
        t={mockT}
        Link={MockLink}
        routes={mockRoutes}
      />,
      testTiming,
    );

    expect(screen.getByText(`the name of ${PERSON}`)).toBeInTheDocument();
  });

  it('renders tag content with tag class', () => {
    mockGetEventDisplayContent.mockReturnValue(mockTagContent);
    const event = makeStoredEvent();
    const { container } = renderWithProviders(
      <HistoryEvent
        event={event}
        annotations={[]}
        allEvents={[event]}
        isRelated={false}
        nameOf={mockNameOf}
        t={mockT}
        Link={MockLink}
        routes={mockRoutes}
      />,
      testTiming,
    );

    const tagEl = container.querySelector('.xynolog-history-event__tag');
    expect(tagEl).toBeInTheDocument();
    expect(tagEl).toHaveTextContent('Person');
  });

  it('renders quoted content with quoted class', () => {
    mockGetEventDisplayContent.mockReturnValue(mockQuotedContent);
    const event = makeStoredEvent();
    const { container } = renderWithProviders(
      <HistoryEvent
        event={event}
        annotations={[]}
        allEvents={[event]}
        isRelated={false}
        nameOf={mockNameOf}
        t={mockT}
        Link={MockLink}
        routes={mockRoutes}
      />,
      testTiming,
    );

    const quotedEl = container.querySelector(
      '.xynolog-history-event__text--quoted',
    );
    expect(quotedEl).toBeInTheDocument();
  });

  it('falls back to formatEventType when displayContent is null', () => {
    mockGetEventDisplayContent.mockReturnValue(mockEmptyDisplayContent);
    mockFormatEventType.mockReturnValue('Resource Created');
    const event = makeStoredEvent();
    renderWithProviders(
      <HistoryEvent
        event={event}
        annotations={[]}
        allEvents={[event]}
        isRelated={false}
        nameOf={mockNameOf}
        t={mockT}
        Link={MockLink}
        routes={mockRoutes}
      />,
      testTiming,
    );

    expect(screen.getByText('Resource Created')).toBeInTheDocument();
  });

  it('renders entity type tags when present', () => {
    mockGetEventEntityTypes.mockReturnValue(['Person', 'Organization']);
    const event = makeStoredEvent();
    const { container } = renderWithProviders(
      <HistoryEvent
        event={event}
        annotations={[]}
        allEvents={[event]}
        isRelated={false}
        nameOf={mockNameOf}
        t={mockT}
        Link={MockLink}
        routes={mockRoutes}
      />,
      testTiming,
    );

    expect(screen.getByText('Person')).toBeInTheDocument();
    expect(screen.getByText('Organization')).toBeInTheDocument();
    const tags = container.querySelectorAll('.xynolog-tag--small');
    expect(tags).toHaveLength(2);
  });

  it("renders creation details when present, naming the event's actor", () => {
    mockGetResourceCreationDetails.mockReturnValue({ type: 'created' });
    const event = makeStoredEvent({ instrument: [{ name: 'gemma3:27b' }] });
    const { container } = renderWithProviders(
      <HistoryEvent
        event={event}
        annotations={[]}
        allEvents={[event]}
        isRelated={false}
        nameOf={mockNameOf}
        t={mockT}
        Link={MockLink}
        routes={mockRoutes}
      />,
      testTiming,
    );

    expect(
      container.querySelector('.xynolog-history-event__detail-value'),
    ).toHaveTextContent(/^Adam Pingel$/);
  });

  it('renders "View Original" link for cloned resources', () => {
    mockGetResourceCreationDetails.mockReturnValue({
      type: 'cloned',
      sourceDocId: 'doc-source-123',
    });
    const event = makeStoredEvent();
    renderWithProviders(
      <HistoryEvent
        event={event}
        annotations={[]}
        allEvents={[event]}
        isRelated={false}
        nameOf={mockNameOf}
        t={mockT}
        Link={MockLink}
        routes={mockRoutes}
      />,
      testTiming,
    );

    const link = screen.getByText('viewOriginal');
    expect(link).toBeInTheDocument();
    expect(link).toHaveAttribute('href', '/resources/doc-source-123');
  });

  it('calls onEventRef with annotationUri and element', () => {
    const annotationUri = 'http://localhost/annotations/ann-1';
    mockGetAnnotationId.mockReturnValue(annotationUri);
    const onEventRef = vi.fn();
    const event = makeStoredEvent({ type: 'mark:added' });

    renderWithProviders(
      <HistoryEvent
        event={event}
        annotations={[]}
        allEvents={[event]}
        isRelated={false}
        nameOf={mockNameOf}
        t={mockT}
        Link={MockLink}
        routes={mockRoutes}
        onEventRef={onEventRef}
      />,
      testTiming,
    );

    expect(onEventRef).toHaveBeenCalledWith(
      annotationUri,
      expect.any(HTMLElement),
    );
  });

  it('handles emoji hover with delayed callback', () => {
    vi.useFakeTimers();
    const annotationUri = 'http://localhost/annotations/ann-1';
    mockGetAnnotationId.mockReturnValue(annotationUri);
    const onEventHover = vi.fn();
    const event = makeStoredEvent({ type: 'mark:added' });

    const { container } = renderWithProviders(
      <HistoryEvent
        event={event}
        annotations={[]}
        allEvents={[event]}
        isRelated={false}
        nameOf={mockNameOf}
        t={mockT}
        Link={MockLink}
        routes={mockRoutes}
        onEventHover={onEventHover}
      />,
      testTiming,
    );

    const emoji = container.querySelector('.xynolog-history-event__emoji')!;
    fireEvent.mouseEnter(emoji);

    // Should not fire immediately
    expect(onEventHover).not.toHaveBeenCalled();

    // Should fire after 300ms delay
    act(() => {
      vi.advanceTimersByTime(300);
    });
    expect(onEventHover).toHaveBeenCalledWith(annotationUri);

    vi.useRealTimers();
  });

  it('clears hover on mouse leave and calls with null', () => {
    vi.useFakeTimers();
    const annotationUri = 'http://localhost/annotations/ann-1';
    mockGetAnnotationId.mockReturnValue(annotationUri);
    const onEventHover = vi.fn();
    const event = makeStoredEvent({ type: 'mark:added' });

    const { container } = renderWithProviders(
      <HistoryEvent
        event={event}
        annotations={[]}
        allEvents={[event]}
        isRelated={false}
        nameOf={mockNameOf}
        t={mockT}
        Link={MockLink}
        routes={mockRoutes}
        onEventHover={onEventHover}
      />,
      testTiming,
    );

    const emoji = container.querySelector('.xynolog-history-event__emoji')!;
    fireEvent.mouseEnter(emoji);

    // Leave before 300ms timeout fires
    act(() => {
      vi.advanceTimersByTime(100);
    });
    fireEvent.mouseLeave(emoji);

    // The timeout should have been cleared, and hover state cleared
    expect(onEventHover).toHaveBeenCalledWith(null);

    // After full timeout, the delayed hover should NOT have fired
    act(() => {
      vi.advanceTimersByTime(300);
    });
    expect(onEventHover).toHaveBeenCalledTimes(1); // Only the null call

    vi.useRealTimers();
  });

  it('sets data-interactive on button wrapper', () => {
    mockGetAnnotationId.mockReturnValue('http://localhost/annotations/ann-1');
    const event = makeStoredEvent({ type: 'mark:added' });
    const { container } = renderWithProviders(
      <HistoryEvent
        event={event}
        annotations={[]}
        allEvents={[event]}
        isRelated={false}
        nameOf={mockNameOf}
        t={mockT}
        Link={MockLink}
        routes={mockRoutes}
      />,
      testTiming,
    );

    const wrapper = container.querySelector('.xynolog-history-event');
    expect(wrapper).toHaveAttribute('data-interactive', 'true');
  });

  it('does not set data-interactive on div wrapper', () => {
    mockGetAnnotationId.mockReturnValue(null);
    const event = makeStoredEvent();
    const { container } = renderWithProviders(
      <HistoryEvent
        event={event}
        annotations={[]}
        allEvents={[event]}
        isRelated={false}
        nameOf={mockNameOf}
        t={mockT}
        Link={MockLink}
        routes={mockRoutes}
      />,
      testTiming,
    );

    const wrapper = container.querySelector('.xynolog-history-event');
    expect(wrapper).not.toHaveAttribute('data-interactive');
  });
});
