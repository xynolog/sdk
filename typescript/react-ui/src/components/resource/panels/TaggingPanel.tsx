'use client';

import {
  useState,
  useEffect,
  useRef,
  useCallback,
  useMemo,
  useEffectEvent,
} from 'react';
import { delegateProgressTranslations } from '../../../lib/delegate-progress-copy';
import { isReady } from '@xynolog/sdk';
import { useTranslations } from '../../../contexts/TranslationContext';
import { useObservable } from '../../../hooks/useObservable';
import type {
  MarkStateUnit,
  PendingAnnotation,
  XynologSession,
} from '@xynolog/sdk';
import { markJobControls } from '../../../lib/delegated-job-controls';
import { DelegateShell } from './DelegateShell';
import { useSessionEventSubscriptions } from '../../../hooks/useSessionEventSubscriptions';
import type { components, JobId, ResourceId, Selector } from '@xynolog/core';
import { getTextPositionSelector, getTargetSelector } from '@xynolog/core';
import { TagEntry } from './TagEntry';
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

interface TaggingPanelProps {
  /** Session carrying the client and event bus; null renders inert. */
  session: XynologSession | null;
  /** The resource's mark unit, which delegations, cancels and dismissals are asked of; undefined renders inert. */
  mark: MarkStateUnit | undefined;
  /** The '@id' of the panel's resource — stamped as `source` on mark:submit (multi-viewer routing). */
  resourceId: ResourceId;
  annotations: Annotation[];
  annotateMode?: boolean;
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
  pendingAnnotation: PendingAnnotation | null;
  scrollToAnnotationId?: string | null;
  onScrollCompleted?: () => void;
  hoveredAnnotationId?: string | null;
  /** User UI locale — stamped on the tagging body's `language` field. */
  locale?: string;
  /** BCP-47 tag of the resource being analyzed — fed into the prompt for source-aware analysis. */
  sourceLanguage?: string;
}

/**
 * Panel for managing tag annotations with schema-based annotation
 *
 * @emits mark:submit - Create new tag annotation
 * @subscribes browse:click - Annotation clicked
 */
export function TaggingPanel({
  session,
  mark,
  resourceId,
  annotations,
  annotateMode = true,
  isDelegating = false,
  progress,
  jobId,
  cancelled,
  pendingAnnotation,
  scrollToAnnotationId,
  onScrollCompleted,
  hoveredAnnotationId,
  locale,
  sourceLanguage,
}: TaggingPanelProps) {
  const t = useTranslations('TaggingPanel');
  const ta = useTranslations('DelegateProgress');

  // Subscribe to the per-KB tag-schema registry. Schemas are runtime-
  // registered by the KB at session start (see frame.addTagSchema).
  // During the initial load the observable yields `undefined` — render an
  // empty schemas list and let the picker render no options until the
  // first emission lands.
  const tagSchemas$ = useMemo(
    () => session?.client.browse.tagSchemas() ?? null,
    [session],
  );
  const schemasState = useObservable(tagSchemas$);
  // The cache state unwrapped to value-or-undefined, with the third outcome
  // explicit — a failed registry read renders like still-loading here: this
  // panel has no failure state for it.
  const schemasObserved =
    schemasState && isReady(schemasState) ? schemasState.value : undefined;
  const schemas = useMemo(() => schemasObserved ?? [], [schemasObserved]);
  // True only AFTER the registry has resolved AND it's empty — distinct
  // from the initial-loading state (`schemasObserved === undefined`),
  // which renders nothing rather than an empty-state message.
  const noSchemasRegistered =
    schemasObserved !== undefined && schemasObserved.length === 0;

  const [selectedSchemaId, setSelectedSchemaId] = useState<string>('');
  const [selectedCategories, setSelectedCategories] = useState<Set<string>>(
    new Set(),
  );

  // Default the schema selection to the first registered schema once
  // the registry resolves. We don't reset on schemas changing to avoid
  // clobbering an explicit user choice.
  useEffect(() => {
    if (!selectedSchemaId && schemas.length > 0) {
      setSelectedSchemaId(schemas[0]!.id);
    }
  }, [schemas, selectedSchemaId]);
  const [focusedAnnotationId, setFocusedAnnotationId] = useState<string | null>(
    null,
  );
  const containerRef = useRef<HTMLDivElement>(null);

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

    // Pulse effect is handled by isHovered prop on TagEntry
  }, [hoveredAnnotationId]);

  const selectedSchema = schemas.find((s) => s.id === selectedSchemaId);

  const handleSchemaChange = (schemaId: string) => {
    setSelectedSchemaId(schemaId);
    setSelectedCategories(new Set()); // Reset categories when schema changes
  };

  const handleCategoryToggle = (category: string) => {
    const newCategories = new Set(selectedCategories);
    if (newCategories.has(category)) {
      newCategories.delete(category);
    } else {
      newCategories.add(category);
    }
    setSelectedCategories(newCategories);
  };

  const handleSelectAll = () => {
    if (selectedSchema) {
      setSelectedCategories(new Set(selectedSchema.tags.map((t) => t.name)));
    }
  };

  const handleDeselectAll = () => {
    setSelectedCategories(new Set());
  };

  const handleDelegate = () => {
    if (selectedCategories.size > 0) {
      mark?.requestDelegate({
        motivation: 'tagging',
        schemaId: selectedSchemaId,
        categories: Array.from(selectedCategories),
        // Body locale stamps the tagging body's `language`; sourceLanguage
        // tunes the prompt for non-English source content.
        language: locale,
        sourceLanguage,
      });
      setSelectedCategories(new Set()); // Reset after annotation
    }
  };

  // Escape key handler for cancelling pending annotation
  useEffect(() => {
    if (!pendingAnnotation) return;

    const handleEscape = (e: KeyboardEvent) => {
      if (e.key === 'Escape') {
        mark?.cancelPending();
      }
    };

    document.addEventListener('keydown', handleEscape);
    return () => document.removeEventListener('keydown', handleEscape);
  }, [pendingAnnotation, mark]);

  return (
    <div className="xynolog-panel">
      <PanelHeader count={annotations.length} title={t('title')} />

      {/* Scrollable content area */}
      <div ref={containerRef} className="xynolog-panel__content">
        {/* Pending Manual Tag Creation - shown when there's a pending annotation with tagging motivation */}
        {pendingAnnotation && pendingAnnotation.motivation === 'tagging' && (
          <div className="xynolog-annotation-prompt" data-type="tag">
            <h3 className="xynolog-annotation-prompt__title">
              {t('createTagForSelection')}
            </h3>
            <div className="xynolog-annotation-prompt__quote">
              <p className="xynolog-annotation-prompt__text">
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
              </p>
            </div>

            {/* Empty-state — registry has resolved with no schemas. */}
            {noSchemasRegistered && (
              <p className="xynolog-form__help" data-type="tag-no-schemas">
                {t('noSchemas')}
              </p>
            )}

            {/* Schema and Category Selection for Manual Tag */}
            {!noSchemasRegistered && (
              <div className="xynolog-form-field">
                <label className="xynolog-form-field__label">
                  {t('selectSchema')}
                </label>
                <select
                  value={selectedSchemaId}
                  onChange={(e) => handleSchemaChange(e.target.value)}
                  className="xynolog-select"
                >
                  {schemas.map((schema) => (
                    <option key={schema.id} value={schema.id}>
                      {schema.name}
                    </option>
                  ))}
                </select>
              </div>
            )}

            {selectedSchema && (
              <div className="xynolog-form-field">
                <label className="xynolog-form-field__label">
                  {t('selectCategory')}
                </label>
                <select
                  className="xynolog-select"
                  onChange={(e) => {
                    if (e.target.value && pendingAnnotation) {
                      session?.client.mark.submit({
                        source: resourceId,
                        motivation: 'tagging',
                        selector: pendingAnnotation.selector,
                        body: [
                          {
                            type: 'TextualBody' as const,
                            value: e.target.value,
                            purpose: 'tagging' as const,
                          },
                          {
                            type: 'TextualBody' as const,
                            value: selectedSchemaId,
                            purpose: 'classifying' as const,
                          },
                        ],
                      });
                    }
                  }}
                  defaultValue=""
                >
                  <option value="">{t('chooseCategory')}</option>
                  {selectedSchema.tags.map((tag) => (
                    <option key={tag.name} value={tag.name}>
                      {tag.name}
                    </option>
                  ))}
                </select>
              </div>
            )}

            {/* Cancel button */}
            <div className="xynolog-annotation-prompt__footer">
              <button
                onClick={() => mark?.cancelPending()}
                className="xynolog-button xynolog-button--secondary"
                data-type="tag"
              >
                {t('cancel')}
              </button>
            </div>
          </div>
        )}

        {/* Delegate section - only in Annotate mode */}
        {annotateMode && (
          <DelegateShell
            delegateType="tag"
            title={t('annotateTags')}
            isDelegating={isDelegating}
            progress={progress}
            cancelled={cancelled}
            controls={markJobControls(session, mark, jobId)}
            progressProps={{
              translations: delegateProgressTranslations(ta),
            }}
            form={
              <>
                {/* Empty-state — registry has resolved with no schemas. */}
                {noSchemasRegistered && (
                  <p className="xynolog-form__help" data-type="tag-no-schemas">
                    {t('noSchemas')}
                  </p>
                )}

                {/* Schema Selector */}
                {!noSchemasRegistered && (
                  <div className="xynolog-form-field">
                    <label className="xynolog-form-field__label">
                      {t('selectSchema')}
                    </label>
                    <select
                      value={selectedSchemaId}
                      onChange={(e) => handleSchemaChange(e.target.value)}
                      className="xynolog-select"
                    >
                      {schemas.map((schema) => (
                        <option key={schema.id} value={schema.id}>
                          {schema.name}
                        </option>
                      ))}
                    </select>
                    {selectedSchema && (
                      <p className="xynolog-form__help">
                        {selectedSchema.description}
                      </p>
                    )}
                  </div>
                )}

                {/* Category Selector */}
                {selectedSchema && (
                  <div className="xynolog-form-field">
                    <label className="xynolog-form-field__label">
                      {t('selectCategories')}
                    </label>
                    <div
                      style={{
                        display: 'flex',
                        gap: '0.5rem',
                        marginBottom: '0.75rem',
                      }}
                    >
                      <button
                        onClick={handleSelectAll}
                        type="button"
                        className="xynolog-button--secondary"
                        style={{
                          fontSize: 'var(--xynolog-text-xs)',
                          padding: '0.25rem 0.5rem',
                        }}
                      >
                        {t('selectAll')}
                      </button>
                      <button
                        onClick={handleDeselectAll}
                        type="button"
                        className="xynolog-button--secondary"
                        style={{
                          fontSize: 'var(--xynolog-text-xs)',
                          padding: '0.25rem 0.5rem',
                        }}
                      >
                        {t('deselectAll')}
                      </button>
                    </div>

                    <div
                      style={{
                        display: 'flex',
                        flexDirection: 'column',
                        gap: '0.75rem',
                      }}
                    >
                      {selectedSchema.tags.map((category) => (
                        <div
                          key={category.name}
                          className="xynolog-form__checkbox-field"
                        >
                          <input
                            type="checkbox"
                            id={`category-${category.name.replace(/\s+/g, '-')}`}
                            checked={selectedCategories.has(category.name)}
                            onChange={() => handleCategoryToggle(category.name)}
                            className="xynolog-checkbox"
                          />
                          <label
                            htmlFor={`category-${category.name.replace(/\s+/g, '-')}`}
                            className="xynolog-form__checkbox-label"
                            style={{
                              display: 'flex',
                              flexDirection: 'column',
                              gap: '0.25rem',
                            }}
                          >
                            <span style={{ fontWeight: 500 }}>
                              {category.name}
                            </span>
                            <span
                              style={{
                                fontSize: 'var(--xynolog-text-xs)',
                                color: 'var(--xynolog-text-secondary)',
                              }}
                            >
                              {category.description}
                            </span>
                          </label>
                        </div>
                      ))}
                    </div>

                    <p className="xynolog-form__help">
                      {t('categoriesSelected', {
                        count: selectedCategories.size,
                      })}
                    </p>
                  </div>
                )}
                {/* Delegate button */}
                <button
                  onClick={handleDelegate}
                  disabled={selectedCategories.size === 0 || isDelegating}
                  className="xynolog-button"
                  data-variant="delegate"
                  data-type="tag"
                >
                  <span className="xynolog-button-icon">✨</span>
                  <span>{t('annotate')}</span>
                </button>
              </>
            }
          />
        )}

        {/* Tags list */}
        <div className="xynolog-panel__list">
          {sortedAnnotations.length === 0 ? (
            <p className="xynolog-panel__empty">{t('noTags')}</p>
          ) : (
            sortedAnnotations.map((tag) => (
              <TagEntry
                session={session}
                key={tag.id}
                tag={tag}
                isFocused={tag.id === focusedAnnotationId}
                isHovered={tag.id === hoveredAnnotationId}
                ref={(el) => setEntryRef(tag.id, el)}
              />
            ))
          )}
        </div>
      </div>
    </div>
  );
}
