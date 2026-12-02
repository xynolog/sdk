'use client';

import {
  useState,
  useEffect,
  useRef,
  useCallback,
  useMemo,
  useEffectEvent,
} from 'react';
import { useTranslations } from '../../../contexts/TranslationContext';
import type {
  MarkStateUnit,
  PendingAnnotation,
  XynologSession,
} from '@xynolog/sdk';
import { useSessionEventSubscriptions } from '../../../hooks/useSessionEventSubscriptions';
import type { components, JobId, ResourceId, Selector } from '@xynolog/core';
import { getTextPositionSelector, getTargetSelector } from '@xynolog/core';
import { AssessmentEntry } from './AssessmentEntry';
import { DelegateSection } from './DelegateSection';
import { PanelHeader } from './PanelHeader';

import type { Annotation } from '@xynolog/core';
type JobProgress = components['schemas']['JobProgress'];

// Unified pending annotation type
// Helper to extract display text from selector
function getSelectorDisplayText(
  selector: Selector | Selector[],
): string | null {
  if (Array.isArray(selector)) {
    // Text selectors: array of [TextPositionSelector, TextQuoteSelector]
    const quoteSelector = selector.find((s) => s.type === 'TextQuoteSelector');
    if (quoteSelector && 'exact' in quoteSelector) {
      return quoteSelector.exact;
    }
  } else {
    // Single selector
    if (selector.type === 'TextQuoteSelector' && 'exact' in selector) {
      return selector.exact;
    }
  }
  return null;
}

interface AssessmentPanelProps {
  /** Session carrying the client and event bus; null renders inert. */
  session: XynologSession | null;
  /** The resource's mark unit, which delegations, cancels and dismissals are asked of; undefined renders inert. */
  mark: MarkStateUnit | undefined;
  /** The '@id' of the panel's resource — stamped as `source` on mark:submit (multi-viewer routing). */
  resourceId: ResourceId;
  annotations: Annotation[];
  pendingAnnotation: PendingAnnotation | null;
  isDelegating?: boolean;
  progress?: JobProgress | null;
  /**
   * The id of the delegated job (`mark.jobId$`): what the cancel control
   * names. Null until the queue has answered the job's creation and once the
   * job is over, and then there is no control.
   */
  jobId: JobId | null;
  /**
   * The delegated job ended cancelled (`mark.failure$` holds a
   * `JobCancelledError`): its display stays, in its cancelled form.
   */
  cancelled: boolean;
  locale?: string;
  /** BCP-47 tag of the resource being analyzed — forwarded to the delegated job. */
  sourceLanguage?: string;
  annotateMode?: boolean;
  scrollToAnnotationId?: string | null;
  onScrollCompleted?: () => void;
  hoveredAnnotationId?: string | null;
}

/**
 * Panel for managing assessment annotations with text input
 *
 * @emits mark:submit - Create new assessment annotation
 * @subscribes browse:click - Annotation clicked
 */
export function AssessmentPanel({
  session,
  mark,
  resourceId,
  annotations,
  pendingAnnotation,
  isDelegating = false,
  progress,
  jobId,
  cancelled,
  locale,
  sourceLanguage,
  annotateMode = true,
  scrollToAnnotationId,
  onScrollCompleted,
  hoveredAnnotationId,
}: AssessmentPanelProps) {
  const t = useTranslations('AssessmentPanel');
  const [newAssessmentText, setNewAssessmentText] = useState('');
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

    // Pulse effect is handled by isHovered prop on AssessmentEntry
  }, [hoveredAnnotationId]);

  const handleSaveNewAssessment = () => {
    if (pendingAnnotation) {
      // Body is optional for assessments. When the user typed text,
      // emit a single TextualBody (matching the worker's output and
      // the majority of persisted assessments). When they
      // didn't, omit body entirely — motivation:'assessing' on a
      // target is a valid empty-content assessment.
      const trimmed = newAssessmentText.trim();
      const body: components['schemas']['AnnotationBody'] | undefined = trimmed
        ? { type: 'TextualBody', value: trimmed, purpose: 'assessing' }
        : undefined;

      session?.client.mark.submit({
        source: resourceId,
        motivation: 'assessing',
        selector: pendingAnnotation.selector,
        ...(body !== undefined ? { body } : {}),
      });
      setNewAssessmentText('');
    }
  };

  // Escape key handler for cancelling pending annotation
  useEffect(() => {
    if (!pendingAnnotation) return;

    const handleEscape = (e: KeyboardEvent) => {
      if (e.key === 'Escape') {
        mark?.cancelPending();
        setNewAssessmentText('');
      }
    };

    document.addEventListener('keydown', handleEscape);
    return () => document.removeEventListener('keydown', handleEscape);
  }, [pendingAnnotation, mark]);

  // Event handler for annotation clicks (a named callback rather than an inline arrow function)
  const handleAnnotationClick = useCallback(
    ({ annotationId }: { annotationId: string }) => {
      setFocusedAnnotationId(annotationId);
      setTimeout(() => setFocusedAnnotationId(null), 3000);
    },
    [],
  );

  // Subscribe to click events - update focused state
  useSessionEventSubscriptions(session, {
    'browse:click': handleAnnotationClick,
  });

  return (
    <div className="xynolog-panel">
      <PanelHeader count={annotations.length} title={t('title')} />

      {/* New assessment input - shown when there's a pending annotation with assessing motivation */}
      {pendingAnnotation && pendingAnnotation.motivation === 'assessing' && (
        <div className="xynolog-annotation-prompt" data-type="assessment">
          <div className="xynolog-annotation-prompt__quote">
            {(() => {
              const displayText = getSelectorDisplayText(
                pendingAnnotation.selector,
              );
              if (displayText) {
                return `"${displayText.substring(0, 100)}${displayText.length > 100 ? '...' : ''}"`;
              }
              // Generic labels for PDF/image annotations without text
              return t('fragmentSelected');
            })()}
          </div>
          <textarea
            value={newAssessmentText}
            onChange={(e) => setNewAssessmentText(e.target.value)}
            className="xynolog-textarea"
            rows={3}
            placeholder={t('assessmentPlaceholder')}
            autoFocus
            maxLength={2000}
          />
          <div className="xynolog-annotation-prompt__footer">
            <span className="xynolog-annotation-prompt__char-count">
              {newAssessmentText.length}/2000
            </span>
            <div className="xynolog-annotation-prompt__actions">
              <button
                onClick={() => {
                  mark?.cancelPending();
                  setNewAssessmentText('');
                }}
                className="xynolog-button xynolog-button--secondary"
                data-type="assessment"
              >
                {t('cancel')}
              </button>
              <button
                onClick={handleSaveNewAssessment}
                className="xynolog-button xynolog-button--primary"
                data-type="assessment"
              >
                {t('save')}
              </button>
            </div>
          </div>
        </div>
      )}

      {/* Scrollable content area */}
      <div ref={containerRef} className="xynolog-panel__content">
        {/* Delegate section - only in Annotate mode; shown for any media type (AI detection is media-agnostic — text is resolved via the media-type registry, incl. PDF text layers) */}
        {annotateMode && (
          <DelegateSection
            session={session}
            mark={mark}
            annotationType="assessment"
            isDelegating={isDelegating}
            locale={locale}
            sourceLanguage={sourceLanguage}
            progress={progress}
            jobId={jobId}
            cancelled={cancelled}
          />
        )}

        {/* Assessments list */}
        <div className="xynolog-panel__list">
          {sortedAnnotations.length === 0 ? (
            <p className="xynolog-panel__empty">{t('noAssessments')}</p>
          ) : (
            sortedAnnotations.map((assessment) => (
              <AssessmentEntry
                session={session}
                key={assessment.id}
                assessment={assessment}
                isFocused={assessment.id === focusedAnnotationId}
                isHovered={assessment.id === hoveredAnnotationId}
                ref={(el) => setEntryRef(assessment.id, el)}
              />
            ))
          )}
        </div>
      </div>
    </div>
  );
}
