'use client';

import type { RenderMode, ResourceId } from '@xynolog/core';
import { lazy, Suspense, useMemo, type ComponentType } from 'react';
import { textOffsets, type Annotation } from '@xynolog/core';
import { HOVER_DELAY_MS, type XynologSession } from '@xynolog/sdk';
import { SvgDrawingCanvas } from '../image-annotation/SvgDrawingCanvas';
import { CodeMirrorRenderer } from '../CodeMirrorRenderer';
import { segmentTextWithAnnotations } from '../../lib/text-segmentation';
import type { ShapeType } from '../annotation/AnnotateToolbar';
import type { Motivation } from '@xynolog/core';
import { useTranslations } from '../../contexts/TranslationContext';

// Lazy-load the PDF component to avoid SSR issues with browser PDF.js loading.
// Kept lazy here deliberately: hoisting it to a static import would make it
// eager again and reintroduce the SSR problem this indirection exists for.
/** The lazy chunk's fallback needs its own component: a hook cannot run
 *  inside a `fallback` prop expression. */
function PdfViewerLoading() {
  const t = useTranslations('PdfViewer');
  return <>{t('viewerLoading')}</>;
}

const PdfAnnotationCanvas = lazy(() =>
  import('../pdf-annotation/PdfAnnotationCanvas.client').then((mod) => ({
    default: mod.PdfAnnotationCanvas,
  })),
);

/**
 * Common props for an ANNOTATING media renderer. The read-only sibling is
 * `MediaRendererProps` in `browse-renderers.tsx`; this one additionally
 * carries the active tool, because annotating is an interaction, not a paint.
 *
 * `content` is decoded text for the text renderer, or a media URL for the
 * image / PDF renderers. `annotations` is the FLAT list — a renderer derives
 * whatever shape it needs (the text one segments it), so a custom renderer is
 * never handed a projection only one implementation can use.
 */
export interface AnnotateMediaRendererProps {
  content: string;
  mimeType: string;
  /** Resource zoom. The PDF renderer applies it to pages while keeping its page rail fixed. */
  zoom?: number;
  resourceUri: ResourceId;
  annotations: Annotation[];
  /** Session for interaction routing — the canvases emit via `session.client`. */
  session: XynologSession | null;

  /** Active drawing tool, or null when nothing is selected (read-only paint). */
  drawingMode: ShapeType | null;
  selectedMotivation: Motivation | null;
  hoveredAnnotationId?: string | null;
  hoverDelayMs?: number;

  /** Says that `content` cannot be shown, as `MediaRendererProps.onLoadError` does. */
  onLoadError: () => void;

  // Text-path extras. Optional on the shared interface: a custom image or PDF
  // renderer simply ignores them, the same way `MediaRendererProps.session` is
  // documented to be ignorable.
  sparkleAnnotationIds?: Set<string>;
  scrollToAnnotationId?: string | null;
  showLineNumbers?: boolean;
  enableWidgets?: boolean;
  getTargetResourceName?: (resourceId: string) => string | undefined;
  generatingReferenceId?: string | null;
}

/** Annotating media dispatch, keyed by the registry render mode. */
export type AnnotateMediaRenderers = Partial<
  Record<string, ComponentType<AnnotateMediaRendererProps>>
>;

export function TextAnnotateRenderer({
  content,
  annotations,
  session,
  sparkleAnnotationIds,
  hoveredAnnotationId,
  scrollToAnnotationId,
  showLineNumbers = false,
  hoverDelayMs = HOVER_DELAY_MS,
  enableWidgets = false,
  getTargetResourceName,
  generatingReferenceId,
}: AnnotateMediaRendererProps) {
  // Segmentation is a text-rendering concern, derived here rather than
  // threaded through the shared interface. The content's conversions are
  // made once for a content, not once for each render.
  const offsets = useMemo(() => textOffsets(content), [content]);
  const segments = segmentTextWithAnnotations(content, offsets, annotations);

  return (
    <CodeMirrorRenderer
      content={content}
      segments={segments}
      editable={false}
      sparkleAnnotationIds={sparkleAnnotationIds}
      {...(hoveredAnnotationId !== undefined && { hoveredAnnotationId })}
      {...(scrollToAnnotationId !== undefined && { scrollToAnnotationId })}
      sourceView={true}
      showLineNumbers={showLineNumbers}
      hoverDelayMs={hoverDelayMs}
      enableWidgets={enableWidgets}
      session={session}
      {...(getTargetResourceName && { getTargetResourceName })}
      {...(generatingReferenceId !== undefined && { generatingReferenceId })}
    />
  );
}

export function ImageAnnotateRenderer({
  content,
  resourceUri,
  annotations,
  session,
  drawingMode,
  selectedMotivation,
  hoveredAnnotationId,
  hoverDelayMs = HOVER_DELAY_MS,
  zoom = 1,
  onLoadError,
}: AnnotateMediaRendererProps) {
  if (!content) return null;
  return (
    <SvgDrawingCanvas
      imageUrl={content}
      resourceUri={resourceUri}
      existingAnnotations={annotations}
      drawingMode={drawingMode}
      selectedMotivation={selectedMotivation}
      session={session}
      hoveredAnnotationId={hoveredAnnotationId || null}
      hoverDelayMs={hoverDelayMs}
      zoom={zoom}
      onLoadError={onLoadError}
    />
  );
}

export function PdfAnnotateRenderer({
  content,
  resourceUri,
  annotations,
  session,
  drawingMode,
  selectedMotivation,
  hoveredAnnotationId,
  hoverDelayMs = HOVER_DELAY_MS,
  zoom = 1,
}: AnnotateMediaRendererProps) {
  if (!content) return null;
  return (
    <Suspense
      fallback={
        <div className="xynolog-annotate-view__loading">
          <PdfViewerLoading />
        </div>
      }
    >
      <PdfAnnotationCanvas
        pdfUrl={content}
        resourceUri={resourceUri}
        existingAnnotations={annotations}
        drawingMode={drawingMode}
        selectedMotivation={selectedMotivation}
        session={session}
        hoveredAnnotationId={hoveredAnnotationId || null}
        hoverDelayMs={hoverDelayMs}
        pageLayout="scroll"
        zoom={zoom}
      />
    </Suspense>
  );
}

/**
 * Default annotating media renderers. `AnnotateView` merges a caller's
 * `renderers` override on top of these, so a host can swap one renderer (its
 * own PDF viewer, say) or add a mode without forking the view — the same seam
 * `defaultBrowseRenderers` gives the read-only path.
 *
 * A recording has none: what marks a span of its time is a timeline, and there
 * is none here.
 */
export const defaultAnnotateRenderers: Record<
  Exclude<RenderMode, 'none' | 'audio' | 'video'>,
  ComponentType<AnnotateMediaRendererProps>
> = {
  text: TextAnnotateRenderer,
  image: ImageAnnotateRenderer,
  pdf: PdfAnnotateRenderer,
};

/**
 * What marks a render mode's content: the host's own renderer, or else the
 * default. Where there is neither, nothing here marks it, and `ResourceViewer`
 * opens it for reading.
 */
export function annotateRendererOf(
  render: RenderMode,
  renderers: AnnotateMediaRenderers | undefined,
): ComponentType<AnnotateMediaRendererProps> | undefined {
  const merged: AnnotateMediaRenderers = {
    ...defaultAnnotateRenderers,
    ...renderers,
  };
  return merged[render];
}
