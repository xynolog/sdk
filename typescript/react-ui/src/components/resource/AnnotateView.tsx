'use client';

import type { EventMap, RenderMode, ResourceId } from '@xynolog/core';
import {
  useRef,
  useEffect,
  useCallback,
  useMemo,
  type ComponentType,
} from 'react';
import { textOffsets } from '@xynolog/core';
import { ANNOTATORS } from '../../lib/annotation-registry';
import { documentPositions } from '../../lib/codemirror-logic';
import { renderModeOf } from '../../lib/render-mode';
import {
  buildTextSelectors,
  fallbackTextPosition,
} from '../../lib/text-selection-handler';
import {
  annotateRendererOf,
  type AnnotateMediaRendererProps,
  type AnnotateMediaRenderers,
} from './annotate-renderers';
import { DownloadFileLink } from './DownloadFileLink';
import {
  TranslationProvider,
  type TranslationSource,
} from '../../contexts/TranslationContext';
import { translationSourceOf } from '../../lib/translation-source';
import { EditorView } from '@codemirror/view';
import { HOVER_DELAY_MS, type XynologSession } from '@xynolog/sdk';
import { useLoadError } from '../../hooks/useLoadError';
import { useSessionEventSubscriptions } from '../../hooks/useSessionEventSubscriptions';
import { scrollAnnotationIntoView } from '../../lib/scroll-utils';
import {
  AnnotateToolbar,
  type ClickAction,
  type ShapeType,
} from '../annotation/AnnotateToolbar';
import type { Motivation } from '@xynolog/core';
import type {
  AnnotationsCollection,
  AnnotationUIState,
} from '../../types/annotation-props';

// Re-export for convenience
export type { ClickAction, ShapeType };

interface Props {
  /** The decoded text, or the file's address; `undefined` when it could not be had, and then the view shows the type and its download. A text with nothing in it is `''`. */
  content: string | undefined;
  /** The media type of the resource's display; `undefined` when it has none, and then there is nothing to annotate. */
  mimeType: string | undefined;
  /** The checksum of the resource's display, the file its download link offers; `undefined` when it states none, and then the link stays disabled. */
  checksum: string | undefined;
  /** The '@id' of the shown resource — stamped as `source` on mark:requested (multi-viewer routing). */
  resourceUri: ResourceId;
  annotations: AnnotationsCollection;
  /** Zoom the rendered resource content, leaving the annotation toolbar at its normal size. */
  zoom?: number;
  uiState: AnnotationUIState;
  onUIStateChange?: (state: Partial<AnnotationUIState>) => void;
  editable?: boolean;
  enableWidgets?: boolean;
  getTargetResourceName?: (resourceId: string) => string | undefined;
  generatingReferenceId?: string | null;
  showLineNumbers?: boolean;
  hoverDelayMs?: number;
  annotateMode: boolean;
  /** Session for the shown resource — its client emits mark:* / mark.request; its bus feeds toolbar + beckon events. */
  session: XynologSession | null;
  /** Recently-created annotation ids to sparkle (host-provided). */
  sparkleAnnotationIds?: Set<string>;
  /** The bar's Mode control reports the chosen mode here (the owner applies it). */
  onModeChange?: (mode: boolean) => void;
  /** Render the built-in bar (default). false → no bar; selection capture and drawing stay live. */
  showToolbar?: boolean;
  /** Override the annotating media renderers (render mode → renderer); merged over the defaults. */
  renderers?: AnnotateMediaRenderers;
}

/**
 * The annotating view, given its language: it mounts the translation provider
 * its subtree reads. Inside `ResourceViewer` it is handed the viewer's own.
 */
export function AnnotateView(props: Props & TranslationSource) {
  return (
    <TranslationProvider {...translationSourceOf(props)}>
      <AnnotateViewBody {...props} />
    </TranslationProvider>
  );
}

/**
 * Whether there is something to annotate, and what shows it.
 *
 * A mode with no renderer, in neither the defaults nor the override, gets no
 * annotating surface. That is every type with no preview and every registry
 * miss (both read as 'none'), and the browse side answers them the same way,
 * with its own no-preview fallback. Annotating a type nothing here can render
 * is not harmless, so the fallback deliberately has no toolbar. Content that
 * cannot be shown gets the fallback too, and so does a resource with no
 * display, of which there is nothing to download.
 */
function AnnotateViewBody(props: Props) {
  const { content, mimeType, checksum, resourceUri, session, renderers } =
    props;
  const { shown, onLoadError } = useLoadError(content);

  const render = renderModeOf(mimeType);
  const Renderer = annotateRendererOf(render, renderers);

  if (mimeType === undefined || !Renderer || shown === undefined) {
    return (
      <div
        className="xynolog-annotate-view xynolog-annotate-view--unsupported"
        data-mime-type="unsupported"
      >
        <div className="xynolog-annotate-view__empty">
          <p className="xynolog-annotate-view__empty-message">
            {mimeType === undefined
              ? 'Annotation not supported: the resource has no display'
              : `Annotation not supported for ${mimeType}`}
          </p>
          {mimeType !== undefined && (
            <DownloadFileLink
              resourceUri={resourceUri}
              checksum={checksum}
              session={session}
            />
          )}
        </div>
      </div>
    );
  }

  return (
    <AnnotateViewContent
      {...props}
      content={shown}
      mimeType={mimeType}
      render={render}
      Renderer={Renderer}
      onLoadError={onLoadError}
    />
  );
}

interface ContentProps extends Props {
  content: string;
  mimeType: string;
  render: RenderMode;
  Renderer: ComponentType<AnnotateMediaRendererProps>;
  onLoadError: () => void;
}

/**
 * View component for annotating resources with text selection and drawing.
 *
 * One shell for every render mode; the registry supplies the content. A
 * `switch` per mode would repeat this wrapper, the toolbar block and the
 * content div in each branch, so any toolbar prop change would have to be made
 * in every one and stay correct only by vigilance.
 *
 * @emits mark:requested - User requested to create annotation
 * @subscribes beckon:hover - Annotation hovered
 * @subscribes beckon:focus - Scroll to and highlight the annotation, or to the top when it names none, unless `resourceId` names a different resource
 */
function AnnotateViewContent({
  content,
  mimeType,
  render,
  Renderer,
  onLoadError,
  zoom = 1,
  resourceUri,
  annotations,
  uiState,
  onUIStateChange,
  enableWidgets = false,
  getTargetResourceName,
  generatingReferenceId,
  showLineNumbers = false,
  hoverDelayMs = HOVER_DELAY_MS,
  annotateMode,
  session,
  sparkleAnnotationIds,
  onModeChange,
  showToolbar = true,
}: ContentProps) {
  const containerRef = useRef<HTMLDivElement>(null);
  const contentRef = useRef<HTMLDivElement>(null);

  // The content's conversions, made once for a content: an offset counts its
  // code points, and a selection is found at a position in the editor's
  // document, which counts UTF-16 code units and each line break as one.
  const offsets = useMemo(() => textOffsets(content), [content]);
  const positions = useMemo(
    () => documentPositions(content, offsets),
    [content, offsets],
  );

  const { highlights, references, assessments, comments, tags } = annotations;

  const allAnnotations = [
    ...highlights,
    ...references,
    ...assessments,
    ...comments,
    ...tags,
  ];

  // Extract UI state
  const {
    selectedMotivation,
    selectedClick,
    selectedShape,
    hoveredAnnotationId,
    scrollToAnnotationId,
  } = uiState;

  // Store onUIStateChange in ref to avoid dependency issues
  const onUIStateChangeRef = useRef(onUIStateChange);
  onUIStateChangeRef.current = onUIStateChange;

  // Toolbar callbacks: the presentational bar reports chosen values; route them up
  // through the existing onUIStateChange path (the owner applies them).
  const handleToolbarSelectionChange = useCallback(
    (motivation: Motivation | null) => {
      onUIStateChangeRef.current?.({ selectedMotivation: motivation });
    },
    [],
  );

  const handleToolbarClickActionChange = useCallback((action: ClickAction) => {
    onUIStateChangeRef.current?.({ selectedClick: action });
  }, []);

  const handleToolbarShapeChange = useCallback((shape: ShapeType) => {
    onUIStateChangeRef.current?.({ selectedShape: shape });
  }, []);

  const handleAnnotationHover = useCallback(
    ({ annotationId }: { annotationId: string | null }) => {
      onUIStateChangeRef.current?.({ hoveredAnnotationId: annotationId });
    },
    [],
  );

  // "Scroll to and highlight this annotation" — the same contract BrowseView
  // serves, so the behaviour does not depend on which view mode is active.
  // The `scrollToAnnotationId` prop path (uiState → renderer) stays as the
  // host-facing capability it is; this is the in-app producer's route.
  // A focus on another resource is not this view's: one on an annotation
  // there is ignored, and one on the resource alone is the host's to bring
  // forward. A focus on this resource and no annotation scrolls to its top.
  const handleFocus = useCallback(
    ({ annotationId, resourceId }: EventMap['beckon:focus']) => {
      if (resourceId !== resourceUri) return;
      if (annotationId === undefined) {
        if (!contentRef.current) return;
        contentRef.current.scrollTo({ top: 0, behavior: 'smooth' });
        return;
      }
      if (!containerRef.current) return;
      scrollAnnotationIntoView(annotationId, containerRef.current, {
        pulse: true,
      });
    },
    [resourceUri],
  );

  // Annotation hover (session-scoped). Toolbar preference changes flow through
  // props/callbacks, not the bus.
  useSessionEventSubscriptions(session, {
    'beckon:hover': handleAnnotationHover,
    'beckon:focus': handleFocus,
  });

  // Handle text annotation with sparkle or immediate creation
  useEffect(() => {
    const container = containerRef.current;
    if (!container) return;

    let clickedOnAnnotation = false;

    const handleMouseDown = (e: MouseEvent) => {
      // Check if mousedown was on an existing annotation
      const target = e.target as Element;
      clickedOnAnnotation = !!target.closest('[data-annotation-id]');
    };

    const handleMouseUp = (e: MouseEvent) => {
      // Skip if the mouseUp came from PDF or image canvas
      // (those components handle their own mark:requested events)
      const target = e.target as Element;
      if (
        target.closest('.xynolog-pdf-annotation-canvas') ||
        target.closest('.xynolog-svg-drawing-canvas')
      ) {
        return;
      }

      const selection = window.getSelection();
      if (!selection || selection.isCollapsed || !selection.toString()) {
        clickedOnAnnotation = false;
        return;
      }

      // If mousedown was on an existing annotation, don't trigger creation
      // The annotation's click handler will take care of it
      if (clickedOnAnnotation) {
        clickedOnAnnotation = false;
        return;
      }
      clickedOnAnnotation = false;

      if (!selectedMotivation) return;

      const range = selection.getRangeAt(0);
      const view = EditorView.findFromDOM(container);

      let selected: { start: number; end: number } | null;

      if (view) {
        // A selection that begins or ends outside the editor's text is not a
        // selection of the content.
        if (
          !view.contentDOM.contains(range.startContainer) ||
          !view.contentDOM.contains(range.endContainer)
        )
          return;
        // CodeMirror's posAtDOM gives the position in its document of a DOM
        // node/offset; both ends are asked, since the selection's own string
        // is not the content's text between them (a line break of the
        // document is the content's CRLF, and a widget's text is not content).
        selected = {
          start: positions.offsetAt(
            view.posAtDOM(range.startContainer, range.startOffset),
          ),
          end: positions.offsetAt(
            view.posAtDOM(range.endContainer, range.endOffset),
          ),
        };
      } else {
        // No editor (a host's own text renderer): where the content first has
        // the selected text. For text the content has more than once, that
        // may not be the place selected.
        selected = fallbackTextPosition(content, offsets, selection.toString());
      }

      if (!selected) return;

      const selectors = buildTextSelectors(
        content,
        offsets,
        selected.start,
        selected.end,
      );
      if (!selectors) return;

      session?.client.mark.request(resourceUri, selectors, selectedMotivation);

      // Clear selection after creating annotation
      selection.removeAllRanges();
    };

    container.addEventListener('mouseup', handleMouseUp);
    container.addEventListener('mousedown', handleMouseDown);

    return () => {
      container.removeEventListener('mouseup', handleMouseUp);
      container.removeEventListener('mousedown', handleMouseDown);
    };
  }, [selectedMotivation, content, offsets, positions, resourceUri, session]);

  return (
    <div
      className="xynolog-annotate-view"
      data-mime-type={render}
      ref={containerRef}
    >
      {showToolbar && (
        <AnnotateToolbar
          selectedMotivation={selectedMotivation}
          selectedClick={selectedClick}
          selectedShape={selectedShape}
          mediaType={mimeType}
          annotateMode={annotateMode}
          annotators={ANNOTATORS}
          onModeChange={onModeChange}
          onClickActionChange={handleToolbarClickActionChange}
          onSelectionChange={handleToolbarSelectionChange}
          onShapeChange={handleToolbarShapeChange}
        />
      )}
      <div className="xynolog-annotate-view__content" ref={contentRef}>
        <div style={render === 'pdf' ? undefined : { zoom }}>
          <Renderer
            content={content}
            mimeType={mimeType}
            zoom={zoom}
            resourceUri={resourceUri}
            annotations={allAnnotations}
            session={session}
            drawingMode={selectedMotivation ? selectedShape : null}
            selectedMotivation={selectedMotivation}
            hoveredAnnotationId={hoveredAnnotationId}
            hoverDelayMs={hoverDelayMs}
            onLoadError={onLoadError}
            sparkleAnnotationIds={sparkleAnnotationIds}
            scrollToAnnotationId={scrollToAnnotationId}
            showLineNumbers={showLineNumbers}
            enableWidgets={enableWidgets}
            {...(getTargetResourceName && { getTargetResourceName })}
            generatingReferenceId={generatingReferenceId}
          />
        </div>
      </div>
    </div>
  );
}
