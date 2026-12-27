'use client';

import {
  useEffect,
  useState,
  useRef,
  useCallback,
  useMemo,
  useEffectEvent,
} from 'react';
import { useTranslations } from '../../../contexts/TranslationContext';
import type {
  DelegationFailure,
  MarkStateUnit,
  PendingAnnotation,
  XynologSession,
} from '@xynolog/sdk';
import { useSessionEventSubscriptions } from '../../../hooks/useSessionEventSubscriptions';
import type { Annotation, Job, ResourceId } from '@xynolog/core';
import { getTextPositionSelector, getTargetSelector } from '@xynolog/core';
import { HighlightEntry } from './HighlightEntry';
import { DelegateSection } from './DelegateSection';
import { PanelHeader } from './PanelHeader';

// Unified pending annotation type
interface HighlightPanelProps {
  /** Session carrying the client and event bus; null renders inert. */
  session: XynologSession | null;
  /** The resource's mark unit, which delegations, cancels and dismissals are asked of; undefined renders inert. */
  mark: MarkStateUnit | undefined;
  /** The '@id' of the panel's resource — stamped as `source` on mark:submit (multi-viewer routing). */
  resourceId: ResourceId;
  annotations: Annotation[];
  pendingAnnotation: PendingAnnotation | null;
  /**
   * The delegated job, as the queue has it and then as it ended (`mark.job$`):
   * its display takes the form's place. Null before the queue has the job, and
   * once it is dismissed.
   */
  job: Job | null;
  /** Why the job is followed no further (`mark.failure$`): it failed, it was cancelled, or a request about it did not go through. */
  failure: DelegationFailure | null;
  annotateMode?: boolean;
  scrollToAnnotationId?: string | null;
  onScrollCompleted?: () => void;
  hoveredAnnotationId?: string | null;
  /** BCP-47 tag of the resource being analyzed — forwarded to the delegated job so the LLM analyzes non-English source correctly. */
  sourceLanguage?: string;
}

/**
 * Panel for managing highlight annotations with auto-creation
 *
 * @emits mark:submit - Create new highlight annotation (auto-triggered)
 * @subscribes browse:click - Annotation clicked
 */
export function HighlightPanel({
  session,
  mark,
  resourceId,
  annotations,
  pendingAnnotation,
  job,
  failure,
  annotateMode = true,
  scrollToAnnotationId,
  onScrollCompleted,
  hoveredAnnotationId,
  sourceLanguage,
}: HighlightPanelProps) {
  const t = useTranslations('HighlightPanel');
  const [focusedAnnotationId, setFocusedAnnotationId] = useState<string | null>(
    null,
  );
  const containerRef = useRef<HTMLDivElement>(null);

  // Direct ref management
  const entryRefs = useRef<Map<string, HTMLDivElement>>(new Map());

  // Sort annotations by their position in the resource
  const sortedAnnotations = useMemo(() => {
    return [...annotations].sort((a, b) => {
      const aSelector = getTextPositionSelector(getTargetSelector(a.target));
      const bSelector = getTextPositionSelector(getTargetSelector(b.target));
      if (!aSelector || !bSelector) return 0;
      return aSelector.start - bSelector.start;
    });
  }, [annotations]);

  // Ref callback for entry components
  const setEntryRef = useCallback(
    (id: string, element: HTMLDivElement | null) => {
      if (element) {
        entryRefs.current.set(id, element);
      } else {
        entryRefs.current.delete(id);
      }
    },
    [],
  );

  // Handle scrollToAnnotationId (click scroll)
  const scrollCompleted = useEffectEvent(() => onScrollCompleted?.());

  useEffect(() => {
    if (!scrollToAnnotationId) return;
    const element = entryRefs.current.get(scrollToAnnotationId);
    if (element && containerRef.current) {
      const elementTop = element.offsetTop;
      const containerHeight = containerRef.current.clientHeight;
      const elementHeight = element.offsetHeight;
      const scrollTo = elementTop - containerHeight / 2 + elementHeight / 2;
      containerRef.current.scrollTo({ top: scrollTo, behavior: 'smooth' });
      element.classList.remove('xynolog-annotation-pulse');
      void element.offsetWidth;
      element.classList.add('xynolog-annotation-pulse');
      scrollCompleted();
    }
  }, [scrollToAnnotationId]);

  // Handle hoveredAnnotationId (hover scroll only - pulse is handled by isHovered prop)
  useEffect(() => {
    if (!hoveredAnnotationId) return;
    const element = entryRefs.current.get(hoveredAnnotationId);
    if (!element || !containerRef.current) return;

    const container = containerRef.current;
    const elementRect = element.getBoundingClientRect();
    const containerRect = container.getBoundingClientRect();
    const isVisible =
      elementRect.top >= containerRect.top &&
      elementRect.bottom <= containerRect.bottom;
    if (!isVisible) {
      const elementTop = element.offsetTop;
      const containerHeight = container.clientHeight;
      const elementHeight = element.offsetHeight;
      const scrollTo = elementTop - containerHeight / 2 + elementHeight / 2;
      container.scrollTo({ top: scrollTo, behavior: 'smooth' });
    }

    // Pulse effect is handled by isHovered prop on HighlightEntry
  }, [hoveredAnnotationId]);

  // Subscribe to click events - update focused state
  // Event handler for annotation clicks (a named callback rather than an inline arrow function)
  const handleAnnotationClick = useCallback(
    ({ annotationId }: { annotationId: string }) => {
      setFocusedAnnotationId(annotationId);
      setTimeout(() => setFocusedAnnotationId(null), 3000);
    },
    [],
  );

  useSessionEventSubscriptions(session, {
    'browse:click': handleAnnotationClick,
  });

  // Highlights auto-create: when pendingAnnotation arrives with highlighting motivation,
  // immediately emit mark:submit event. Highlights carry no body —
  // motivation:'highlighting' on a target is a complete annotation
  // per the W3C Web Annotation Model.
  const submitHighlight = useEffectEvent((annotation: PendingAnnotation) =>
    session?.client.mark.submit({
      source: resourceId,
      motivation: 'highlighting',
      selector: annotation.selector,
    }),
  );
  useEffect(() => {
    if (pendingAnnotation && pendingAnnotation.motivation === 'highlighting') {
      submitHighlight(pendingAnnotation);
    }
  }, [pendingAnnotation]);

  return (
    <div className="xynolog-panel">
      <PanelHeader count={annotations.length} title={t('title')} />

      {/* Scrollable content area */}
      <div ref={containerRef} className="xynolog-panel__content">
        {/* Delegate section - only in Annotate mode; shown for any media type (AI detection is media-agnostic — text is resolved via the media-type registry, incl. PDF text layers) */}
        {annotateMode && (
          <DelegateSection
            session={session}
            mark={mark}
            annotationType="highlight"
            job={job}
            failure={failure}
            sourceLanguage={sourceLanguage}
          />
        )}

        {/* Highlights list */}
        <div className="xynolog-panel__list">
          {sortedAnnotations.length === 0 ? (
            <p className="xynolog-panel__empty">{t('noHighlights')}</p>
          ) : (
            sortedAnnotations.map((highlight) => (
              <HighlightEntry
                session={session}
                key={highlight.id}
                highlight={highlight}
                isFocused={highlight.id === focusedAnnotationId}
                isHovered={highlight.id === hoveredAnnotationId}
                ref={(el) => setEntryRef(highlight.id, el)}
              />
            ))
          )}
        </div>
      </div>
    </div>
  );
}
