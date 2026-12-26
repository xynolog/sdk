'use client';

import type { EventMap, RenderMode, ResourceId } from '@xynolog/core';
import {
  useEffect,
  useRef,
  useCallback,
  useMemo,
  memo,
  type ComponentType,
  type MouseEvent as ReactMouseEvent,
} from 'react';
import { annotationId as toAnnotationId } from '@xynolog/core';
import { getBodySource, isResolvedReference, textOffsets } from '@xynolog/core';
import type { Annotation, ResourceDescriptor } from '@xynolog/core';
import { HOVER_DELAY_MS, createHoverDwell } from '@xynolog/sdk';
import { ANNOTATORS } from '../../lib/annotation-registry';
import { scrollAnnotationIntoView } from '../../lib/scroll-utils';
import {
  AnnotateToolbar,
  type ClickAction,
} from '../annotation/AnnotateToolbar';
import type { AnnotationsCollection } from '../../types/annotation-props';
import {
  buildSourceToRenderedMap,
  buildTextNodeIndex,
  resolveAnnotationSpans,
  applyHighlights,
  clearHighlights,
  toOverlayAnnotations,
} from '../../lib/annotation-overlay';

import type { XynologSession } from '@xynolog/sdk';
import { useLoadError } from '../../hooks/useLoadError';
import { useSessionEventSubscriptions } from '../../hooks/useSessionEventSubscriptions';
import {
  defaultBrowseRenderers,
  type BrowseMediaRenderers,
  type MediaRendererProps,
} from './browse-renderers';
import { DownloadFileLink } from './DownloadFileLink';
import {
  TranslationProvider,
  type TranslationSource,
} from '../../contexts/TranslationContext';
import { renderModeOf } from '../../lib/render-mode';
import { translationSourceOf } from '../../lib/translation-source';

interface Props {
  /** The decoded text, or the file's address; `undefined` when it could not be had, and then the view shows the type and its download. A text with nothing in it is `''`. */
  content: string | undefined;
  /** The media type of the resource's display; `undefined` when it has none, and then nothing is previewed. */
  mimeType: string | undefined;
  /** The checksum of the resource's display, the file its download link offers; `undefined` when it states none, and then the link stays disabled. */
  checksum: string | undefined;
  resourceUri: ResourceId;
  annotations: AnnotationsCollection;
  /** Zoom the rendered resource content, leaving the browse toolbar at its normal size. */
  zoom?: number;
  hoveredAnnotationId?: string | null;
  selectedClick?: ClickAction;
  annotateMode: boolean;
  hoverDelayMs?: number;
  /** Session for the shown resource — emits browse:click / beckon:hover; its bus feeds beckon events. */
  session: XynologSession | null;
  /** Recently-created annotation ids to sparkle (host-provided). */
  sparkleAnnotationIds?: Set<string>;
  /** Override the read-only media renderers (render mode → renderer); merged over the defaults. */
  renderers?: BrowseMediaRenderers;
  /** A content link (`<a href>` in the rendered content) was clicked. The viewer preventDefaults and
   *  delegates; it never navigates on its own. Omit → the click is still blocked (nothing happens). */
  onLinkClick?: (link: { href: string; event: ReactMouseEvent }) => void;
  /** A RESOLVED reference span is hovered: fires after the dwell AND the referent's cached descriptor
   *  resolves; `null` on leave (only if a hover fired — stubs stay silent). Host renders its own preview. */
  onReferenceHover?: (hover: ReferenceHover | null) => void;
  /** Inline display variant: auto-height to content, no inner scroll container, no pane chrome —
   *  drops into a chat bubble / card / list item. Default: fill-the-pane. */
  inline?: boolean;
  /** The bar's Mode control reports the chosen mode here (the owner applies it). Omit for content there is no
   *  other mode for: the bar then has no such control. */
  onModeChange?: (mode: boolean) => void;
  /** The bar's Click control reports the chosen action here (the owner applies it). */
  onClickActionChange?: (action: ClickAction) => void;
  /** Render the built-in bar (default). false → no bar; all other seams stay live. */
  showToolbar?: boolean;
}

/** Payload for `onReferenceHover` — the hovered linking annotation, its resolved referent, and where the span is. */
export interface ReferenceHover {
  annotation: Annotation;
  referent: ResourceDescriptor;
  anchorRect: DOMRect;
}

/**
 * The read-only view, given its language: it mounts the translation provider
 * its subtree reads. Inside `ResourceViewer` it is handed the viewer's own.
 */
export const BrowseView = memo(function BrowseView(
  props: Props & TranslationSource,
) {
  return (
    <TranslationProvider {...translationSourceOf(props)}>
      <BrowseViewBody {...props} />
    </TranslationProvider>
  );
});

/**
 * Whether there is something to show, and what shows it.
 *
 * `text`/`image`/`pdf`/`audio`/`video` share one shell (toolbar +
 * annotation-overlay container). `none` (no preview, or an unknown type) has
 * its own metadata+download structure, which content that cannot be shown has
 * too, and a resource with no display the same with nothing to download.
 * Callers can override any renderer via `renderers`.
 */
function BrowseViewBody(props: Props) {
  const {
    content,
    mimeType,
    checksum,
    resourceUri,
    session,
    renderers,
    inline = false,
  } = props;
  const { shown, onLoadError } = useLoadError(content);

  const render = renderModeOf(mimeType);
  const mediaRenderers: BrowseMediaRenderers = {
    ...defaultBrowseRenderers,
    ...renderers,
  };
  const Renderer = render === 'none' ? undefined : mediaRenderers[render];

  if (mimeType === undefined || !Renderer || shown === undefined) {
    return (
      <div
        className={`xynolog-browse-view xynolog-browse-view--unsupported${inline ? ' xynolog-browse-view--inline' : ''}`}
        data-mime-type="unsupported"
      >
        <div className="xynolog-browse-view__empty">
          <p className="xynolog-browse-view__empty-message">
            {mimeType === undefined
              ? 'Preview not available: the resource has no display'
              : `Preview not available for ${mimeType}`}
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
    <BrowseViewContent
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
  Renderer: ComponentType<MediaRendererProps>;
  onLoadError: () => void;
}

/**
 * View component for browsing annotated resources in read-only mode.
 *
 * Two-layer rendering:
 * - Layer 1: Markdown renders once (MemoizedMarkdown, cached by content)
 * - Layer 2: Annotation overlay applied via DOM Range API after paint
 *
 * @emits browse:click - User clicked on annotation
 * @emits beckon:hover - User hovered over annotation
 *
 * @subscribes beckon:hover - Highlight annotation on hover
 * @subscribes beckon:focus - Scroll to and highlight the annotation, or to the top when it names none, unless `resourceId` names a different resource
 */
function BrowseViewContent({
  content,
  mimeType,
  render,
  Renderer,
  onLoadError,
  zoom = 1,
  resourceUri,
  annotations,
  selectedClick = 'detail',
  onModeChange,
  onClickActionChange,
  showToolbar = true,
  annotateMode,
  hoverDelayMs = HOVER_DELAY_MS,
  session,
  sparkleAnnotationIds,
  onLinkClick,
  onReferenceHover,
  inline = false,
}: ContentProps) {
  const containerRef = useRef<HTMLDivElement>(null);
  const inlineMod = inline ? ' xynolog-browse-view--inline' : '';

  const { highlights, references, assessments, comments, tags } = annotations;

  const allAnnotations = useMemo(
    () => [...highlights, ...references, ...assessments, ...comments, ...tags],
    [highlights, references, assessments, comments, tags],
  );

  const overlayAnnotations = useMemo(
    () => toOverlayAnnotations(allAnnotations),
    [allAnnotations],
  );

  // The content's conversions, made once for a content: an annotation's
  // offsets count its code points, and the overlay's map is of the string.
  const offsets = useMemo(() => textOffsets(content), [content]);

  // The two-layer overlay in ONE effect, keyed on everything it reads: the
  // rendered content DOM (`content` re-renders it) AND the annotations.
  // Splitting these across two effects with a ref-passed map silently
  // drops the `content` dependency — content arriving after annotations
  // (any async-content host) paints ZERO spans until a remount. The
  // length===0 early-return is safe: the prior run's cleanup already cleared.
  useEffect(() => {
    if (!containerRef.current || overlayAnnotations.length === 0) return;

    const container = containerRef.current;
    const sourceToRendered = buildSourceToRenderedMap(content, container);
    const textNodeIndex = buildTextNodeIndex(container);
    const spans = resolveAnnotationSpans(
      overlayAnnotations,
      offsets,
      sourceToRendered,
    );
    applyHighlights(spans, textNodeIndex);

    return () => clearHighlights(container);
  }, [content, offsets, overlayAnnotations]);

  // Attach click handler, hover handler, and animations after render
  useEffect(() => {
    if (!containerRef.current) return;
    if (!session) return;

    const container = containerRef.current;

    // Single click handler for the container — emits browse:click for whatever
    // annotation the click resolves, any motivation (parity with the image/PDF
    // and annotate-mode emitters; ResourceViewer routes by click action).
    const handleClick = (e: MouseEvent) => {
      const target = e.target as HTMLElement;
      const annotationElement = target.closest('[data-annotation-id]');
      if (!annotationElement) return;

      // Browse mode is the reading surface: a drag-select that starts and ends
      // inside one annotated span fires click on it — suppress emission so
      // copying text never opens or navigates.
      const selection = window.getSelection();
      if (selection && !selection.isCollapsed) return;

      const annotationId = annotationElement.getAttribute('data-annotation-id');
      if (annotationId) {
        const annotation = allAnnotations.find((a) => a.id === annotationId);
        if (annotation) {
          // The emission site owns the geometry: the clicked span's viewport
          // rect rides the event so hosts can anchor popovers.
          session.client.browse.click(
            annotation.id,
            annotationElement.getBoundingClientRect(),
          );
        }
      }
    };

    // Reference-hover delegation (host-facing event surface): after the dwell,
    // resolve the referent's cached descriptor and hand the host
    // { annotation, referent, anchorRect }; `null` on leave — but only if a hover
    // fired, so stubs stay silent. Rides the SAME dwell emitter as beckon:hover —
    // one state machine, two consumers.
    let hoveredElement: HTMLElement | null = null;
    let referentSub: { unsubscribe(): void } | null = null;
    let referenceHoverFired = false;

    const startReferenceHover = (id: string) => {
      if (!onReferenceHover) return; // no handler → no referent load
      const annotation = allAnnotations.find((a) => a.id === id);
      if (!annotation || !isResolvedReference(annotation)) return; // stub / non-reference: fires nothing
      const referentId = getBodySource(annotation.body);
      const element = hoveredElement;
      if (!referentId || !element) return;
      referentSub?.unsubscribe();
      referentSub = session.client.browse.resource(referentId).subscribe({
        next: (st) => {
          if (st.status !== 'ready') return; // pending/failed: never fires
          const referent = st.value;
          referentSub?.unsubscribe();
          referentSub = null;
          referenceHoverFired = true;
          // anchorRect taken at fire time so it reflects current layout.
          onReferenceHover({
            annotation,
            referent,
            anchorRect: element.getBoundingClientRect(),
          });
        },
        error: () => {
          referentSub = null;
        }, // failed load: never fires
      });
    };

    const endReferenceHover = () => {
      referentSub?.unsubscribe(); // leave-before-resolve: cancel, no fire
      referentSub = null;
      if (referenceHoverFired) {
        referenceHoverFired = false;
        onReferenceHover?.(null);
      }
    };

    const dwell = createHoverDwell((id) => {
      session.client.beckon.hover(id);
      if (id) startReferenceHover(id);
      else endReferenceHover();
    }, hoverDelayMs);

    // Single mouseover handler for the container - fires once on enter
    const handleMouseOver = (e: MouseEvent) => {
      const target = e.target as HTMLElement;
      const annotationElement = target.closest('[data-annotation-id]');
      const annotationId =
        annotationElement?.getAttribute('data-annotation-id');
      if (annotationId) {
        hoveredElement = annotationElement as HTMLElement; // anchor for onReferenceHover
        dwell.enter(toAnnotationId(annotationId));
      }
    };

    // Single mouseout handler for the container - fires once on exit
    const handleMouseOut = (e: MouseEvent) => {
      const target = e.target as HTMLElement;
      const annotationElement = target.closest('[data-annotation-id]');
      if (annotationElement) dwell.leave();
    };

    // Apply animation classes to new annotations
    if (sparkleAnnotationIds) {
      const annotationSpans = container.querySelectorAll(
        '[data-annotation-id]',
      );
      annotationSpans.forEach((span) => {
        const annotationId = span.getAttribute('data-annotation-id');
        if (annotationId && sparkleAnnotationIds.has(annotationId)) {
          span.classList.add('annotation-sparkle');
        }
      });
    }

    container.addEventListener('click', handleClick);
    container.addEventListener('mouseover', handleMouseOver);
    container.addEventListener('mouseout', handleMouseOut);

    return () => {
      container.removeEventListener('click', handleClick);
      container.removeEventListener('mouseover', handleMouseOver);
      container.removeEventListener('mouseout', handleMouseOut);
      dwell.dispose();
      referentSub?.unsubscribe(); // in-flight referent load dies with the effect
    };
  }, [
    content,
    allAnnotations,
    sparkleAnnotationIds,
    hoverDelayMs,
    session,
    onReferenceHover,
  ]);

  // Helper to scroll annotation into view with pulse effect
  const scrollToAnnotation = useCallback(
    (annotationId: string | null, removePulse = false) => {
      if (!containerRef.current) return;
      // removePulse = true means "add pulse and auto-remove after 2s"
      scrollAnnotationIntoView(annotationId, containerRef.current, {
        pulse: removePulse,
      });
    },
    [],
  );

  // Handle hover events for scrolling
  // Event handlers (named callbacks rather than inline arrow functions)
  const handleAnnotationHover = useCallback(
    ({ annotationId }: { annotationId: string | null }) => {
      scrollToAnnotation(annotationId);
    },
    [scrollToAnnotation],
  );

  // A focus on another resource is not this view's: one on an annotation
  // there is ignored, and one on the resource alone is the host's to bring
  // forward. A focus on this resource and no annotation scrolls to its top.
  const handleFocus = useCallback(
    ({ annotationId, resourceId }: EventMap['beckon:focus']) => {
      if (resourceId !== resourceUri) return;
      if (annotationId === undefined) {
        if (!containerRef.current) return;
        const scrollport =
          containerRef.current.querySelector<HTMLElement>(
            '[data-resource-scrollport]',
          ) ?? containerRef.current;
        scrollport.scrollTo({ top: 0, behavior: 'smooth' });
        return;
      }
      scrollToAnnotation(annotationId, true);
    },
    [scrollToAnnotation, resourceUri],
  );

  useSessionEventSubscriptions(session, {
    'beckon:hover': handleAnnotationHover,
    'beckon:focus': handleFocus,
  });

  // A content link inside the rendered output (react-markdown / HTML `<a href>`) must never navigate
  // on its own (embedded/Electron security): always preventDefault, then delegate to the host if it cares.
  const handleContentClick = useCallback(
    (e: ReactMouseEvent) => {
      const anchor = (e.target as HTMLElement).closest('a[href]');
      if (!anchor) return;
      e.preventDefault();
      const href = anchor.getAttribute('href');
      if (href) onLinkClick?.({ href, event: e });
    },
    [onLinkClick],
  );

  return (
    <div className={`xynolog-browse-view${inlineMod}`} data-mime-type={render}>
      {showToolbar && (
        <AnnotateToolbar
          selectedMotivation={null}
          selectedClick={selectedClick}
          parts={onModeChange ? ['clickAction', 'mode'] : ['clickAction']}
          showDeleteButton={false}
          annotateMode={annotateMode}
          annotators={ANNOTATORS}
          onModeChange={onModeChange}
          onClickActionChange={onClickActionChange}
          compact={inline}
        />
      )}
      <div
        ref={containerRef}
        className="xynolog-browse-view__content"
        data-scroll-owner={render === 'pdf' && !inline ? 'renderer' : undefined}
        onClick={handleContentClick}
      >
        <div style={render === 'pdf' ? undefined : { zoom }}>
          <Renderer
            content={content}
            mimeType={mimeType}
            resourceUri={resourceUri}
            annotations={allAnnotations}
            session={session}
            zoom={zoom}
            ownsScrollport={!inline}
            onLoadError={onLoadError}
          />
        </div>
      </div>
    </div>
  );
}
