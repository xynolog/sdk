'use client';

import type { AnnotationId } from '@xynolog/core';
import React, { useRef, useCallback, useEffect } from 'react';
import type {
  RouteBuilder,
  LinkComponentProps,
} from '../../contexts/RoutingContext';
import type {
  Annotation,
  AttributedEvent,
  UserId,
  components,
} from '@xynolog/core';
import { getAnnotationIdFromEvent } from '@xynolog/core';
import {
  formatEventType,
  getEventEmoji,
  formatRelativeTime,
  getEventDisplayContent,
  getEventEntityTypes,
  getResourceCreationDetails,
  jobPrincipal,
} from './event-formatting';
import { renderAgentLabel } from './panels/agent-label';
import { renderInstrumentLabel } from './panels/instrument-label';

type TranslateFn = (
  key: string,
  params?: Record<string, string | number>,
) => string;

interface Props {
  event: AttributedEvent;
  annotations: Annotation[];
  allEvents: components['schemas']['StoredEventResponse'][];
  isRelated: boolean;
  /** What somebody goes by, from the DID an event of a job names them by. */
  nameOf: (who: UserId) => string;
  t: TranslateFn;
  Link: React.ComponentType<LinkComponentProps>;
  routes: RouteBuilder;
  onEventRef?: (
    annotationId: AnnotationId | null,
    element: HTMLElement | null,
  ) => void;
  onEventClick?: (annotationId: AnnotationId | null) => void;
  onEventHover?: (annotationId: AnnotationId | null) => void;
}

export function HistoryEvent({
  event,
  annotations,
  allEvents,
  isRelated,
  nameOf,
  t,
  Link,
  routes,
  onEventRef,
  onEventClick,
  onEventHover,
}: Props) {
  const displayContent = getEventDisplayContent(event, annotations, allEvents);
  const annotationId = getAnnotationIdFromEvent(event);
  const creationDetails = getResourceCreationDetails(event);
  const entityTypes = getEventEntityTypes(event);
  const principal = jobPrincipal(event);
  const actor = principal ? nameOf(principal) : renderAgentLabel(event.agent);
  const used = renderInstrumentLabel(event.instrument);
  const hoverTimeoutRef = useRef<NodeJS.Timeout | null>(null);

  // Store callback in ref to avoid including in dependency arrays
  const onEventHoverRef = useRef(onEventHover);
  useEffect(() => {
    onEventHoverRef.current = onEventHover;
  });

  // Handle hover on emoji icon with 300ms delay
  const handleEmojiMouseEnter = useCallback(() => {
    if (!annotationId || !onEventHoverRef.current) return;

    // Clear any existing timeout
    if (hoverTimeoutRef.current) {
      clearTimeout(hoverTimeoutRef.current);
    }

    // Set new timeout for 300ms delay
    hoverTimeoutRef.current = setTimeout(() => {
      onEventHoverRef.current?.(annotationId);
    }, 300);
  }, [annotationId]);

  const handleEmojiMouseLeave = useCallback(() => {
    // Clear the timeout if mouse leaves before 500ms
    if (hoverTimeoutRef.current) {
      clearTimeout(hoverTimeoutRef.current);
      hoverTimeoutRef.current = null;
    }

    // Clear the hover state
    if (onEventHoverRef.current) {
      onEventHoverRef.current(null);
    }
  }, []);

  // Interactive events should be buttons for keyboard accessibility
  const EventWrapper = annotationId ? 'button' : 'div';
  const eventWrapperProps = annotationId
    ? {
        type: 'button' as const,
        onClick: () => onEventClick?.(annotationId),
        'aria-label': t('viewAnnotation', {
          content: displayContent?.exact || formatEventType(event.type, t),
        }),
        className: 'xynolog-history-event',
        'data-related': isRelated ? 'true' : 'false',
        'data-interactive': 'true',
      }
    : {
        className: 'xynolog-history-event',
        'data-related': isRelated ? 'true' : 'false',
      };

  return (
    <EventWrapper
      ref={(el: HTMLElement | null) => {
        if (onEventRef) {
          onEventRef(annotationId, el);
        }
      }}
      {...eventWrapperProps}
    >
      <div className="xynolog-history-event__content">
        <span
          className="xynolog-history-event__emoji"
          onMouseEnter={handleEmojiMouseEnter}
          onMouseLeave={handleEmojiMouseLeave}
        >
          {getEventEmoji(event.type, event.payload)}
        </span>
        {displayContent ? (
          displayContent.isTag ? (
            <span className="xynolog-history-event__tag">
              {displayContent.exact}
            </span>
          ) : displayContent.isQuoted ? (
            <span className="xynolog-history-event__text xynolog-history-event__text--quoted">
              &ldquo;{displayContent.exact}&rdquo;
            </span>
          ) : (
            <span className="xynolog-history-event__text">
              {displayContent.exact}
            </span>
          )
        ) : (
          <span className="xynolog-history-event__text">
            {formatEventType(event.type, t, event.payload)}
          </span>
        )}
        <span className="xynolog-history-event__user">
          {used ? t('actorWith', { actor, used }) : actor}
        </span>
        <span className="xynolog-history-event__timestamp">
          {formatRelativeTime(event.timestamp, t)}
        </span>
      </div>
      {entityTypes.length > 0 && (
        <div className="xynolog-history-event__entity-types">
          {entityTypes.map((type) => (
            <span
              key={type}
              className="xynolog-tag xynolog-tag--small"
              data-variant="blue"
            >
              {type}
            </span>
          ))}
        </div>
      )}
      {creationDetails && (
        <div className="xynolog-history-event__details">
          <span className="xynolog-history-event__detail">
            {t('user')}:{' '}
            <span className="xynolog-history-event__detail-value">{actor}</span>
          </span>
          {creationDetails.type === 'cloned' && creationDetails.sourceDocId && (
            <Link
              href={routes.resourceDetail(creationDetails.sourceDocId)}
              className="xynolog-history-event__link"
              onClick={(e) => e.stopPropagation()}
            >
              {t('viewOriginal')}
            </Link>
          )}
        </div>
      )}
    </EventWrapper>
  );
}
