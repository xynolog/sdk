'use client';

import type { AnnotationId } from '@xynolog/core';
import React, { useEffect, useRef } from 'react';
import { useTranslations } from '../../contexts/TranslationContext';
import type {
  RouteBuilder,
  LinkComponentProps,
} from '../../contexts/RoutingContext';
import type { Annotation } from '@xynolog/core';
import { getAnnotationIdFromEvent, type AttributedEvent } from '@xynolog/core';
import type { XynologSession } from '@xynolog/sdk';
import { useNames } from '../../hooks/useNames';
import { jobPrincipal } from './event-formatting';
import { HistoryEvent } from './HistoryEvent';

interface Props {
  /** Session whose knowledge base says what the people a job's events name go by; null leaves them their DIDs. */
  session: XynologSession | null;
  /**
   * The resource's stored events, and how their load is going. Supplied by the
   * owner (which already holds them on its state unit) rather than fetched
   * here: a self-fetching panel can only model (value | not-yet), so a
   * terminal failure (B15) is indistinguishable from a request still in
   * flight and the panel says "Loading..." for ever.
   */
  events: AttributedEvent[];
  eventsLoading?: boolean;
  eventsError?: Error | null;
  onRetryEvents?: () => void;
  /** Annotations for the same resource — used to resolve event → annotation. */
  annotations?: Annotation[];
  hoveredAnnotationId?: string | null;
  onEventHover?: (annotationId: AnnotationId | null) => void;
  onEventClick?: (annotationId: AnnotationId | null) => void;
  Link: React.ComponentType<LinkComponentProps>;
  routes: RouteBuilder;
}

export function AnnotationHistory({
  session,
  events: eventsData,
  eventsLoading = false,
  eventsError = null,
  onRetryEvents,
  annotations = [],
  hoveredAnnotationId,
  onEventHover,
  onEventClick,
  Link,
  routes,
}: Props) {
  const t = useTranslations('AnnotationHistory');
  const loading = eventsLoading;
  const error = eventsError;

  // Refs to track event elements for scrolling
  const eventRefs = useRef<Map<string, HTMLElement>>(new Map());
  const containerRef = useRef<HTMLDivElement>(null);

  // Sort events by oldest first (most recent at bottom)
  // What a job made has its own lines, so the line of its completion is left out
  const events: AttributedEvent[] = eventsData
    .filter((e) => e.type !== 'job:completed')
    .sort((a, b) => a.metadata.sequenceNumber - b.metadata.sequenceNumber);

  const nameOf = useNames(
    session?.client ?? null,
    events.map(jobPrincipal).filter((who) => who !== null),
  );

  // Scroll to bottom when History is first shown or when events change
  useEffect(() => {
    if (containerRef.current && events.length > 0) {
      // Use requestAnimationFrame to ensure DOM has updated before scrolling
      requestAnimationFrame(() => {
        if (containerRef.current) {
          containerRef.current.scrollTop = containerRef.current.scrollHeight;
        }
      });
    }
  }, [events.length]); // Only trigger when number of events changes

  // Add visual pulse and scroll to hovered annotation's event
  useEffect(() => {
    if (!hoveredAnnotationId) return;

    const eventElement = eventRefs.current.get(hoveredAnnotationId);

    if (eventElement && containerRef.current) {
      // Scroll the event into view
      eventElement.scrollIntoView({ behavior: 'smooth', block: 'nearest' });

      // Add a visual pulse to the history event
      eventElement.classList.add('bg-blue-100', 'dark:bg-blue-900/30');
      setTimeout(() => {
        eventElement.classList.remove('bg-blue-100', 'dark:bg-blue-900/30');
      }, 1500);
    }
  }, [hoveredAnnotationId]);

  if (error) {
    return (
      <div className="xynolog-history-panel">
        <h3 className="xynolog-history-panel__title">{t('history')}</h3>
        <p className="xynolog-history-panel__error">
          {t('failed')}
          {onRetryEvents && (
            <>
              {' '}
              <button
                type="button"
                onClick={onRetryEvents}
                className="xynolog-panel__inline-action"
              >
                {t('retry')}
              </button>
            </>
          )}
        </p>
      </div>
    );
  }

  if (loading) {
    return (
      <div className="xynolog-history-panel">
        <h3 className="xynolog-history-panel__title">{t('history')}</h3>
        <div className="xynolog-history-panel__loading">{t('loading')}</div>
      </div>
    );
  }

  if (events.length === 0) {
    return null; // No history to show
  }

  return (
    <div className="xynolog-history-panel">
      <h3 className="xynolog-history-panel__title">{t('history')}</h3>
      <div ref={containerRef} className="xynolog-history-panel__list">
        {events.map((stored) => {
          const isRelated =
            Boolean(hoveredAnnotationId) &&
            getAnnotationIdFromEvent(stored) === hoveredAnnotationId;

          return (
            <HistoryEvent
              key={stored.id}
              event={stored}
              annotations={annotations}
              allEvents={events}
              isRelated={isRelated}
              nameOf={nameOf}
              t={t}
              Link={Link}
              routes={routes}
              onEventRef={(annotationId, el) => {
                if (el && annotationId) {
                  eventRefs.current.set(annotationId, el);
                } else if (!el && annotationId) {
                  eventRefs.current.delete(annotationId);
                }
              }}
              {...(onEventClick && { onEventClick })}
              {...(onEventHover && { onEventHover })}
            />
          );
        })}
      </div>
    </div>
  );
}
