# Rendering Architecture

## Overview

The `@xynolog/react-ui` package provides **two rendering pipelines** for displaying documents with annotations (highlights, references, comments, assessments, tags):

- **AnnotateView** (curation mode): CodeMirror-based editor with decorations and widgets
- **BrowseView** (browse mode): ReactMarkdown with DOM Range overlay for annotations

Both show text, images and PDFs. Audio and video are played in BrowseView alone, since nothing here marks a span of a recording. Which viewer a type gets is the media-type registry's `render` (`@xynolog/core`), never its name.

What has no annotate renderer, the host's or the default, opens in BrowseView whatever mode the last resource was left in, and its toolbar has no Mode control (`annotateRendererOf`).

## Dual Rendering Architecture

### AnnotateView (CodeMirror)

- **Use case**: Curation mode — creating/editing annotations
- **Renderer**: CodeMirror 6 editor via `CodeMirrorRenderer`
- **Styling**: Monospace font, source view with line numbers
- **Features**: Inline widgets (🔗, ❓, ✨), hover effects, event delegation, text selection for annotation creation
- **See**: [CODEMIRROR-INTEGRATION.md](./CODEMIRROR-INTEGRATION.md)

### BrowseView (ReactMarkdown + DOM Overlay)

- **Use case**: Browse mode — read-only document viewing
- **Renderer**: ReactMarkdown with remark-gfm, annotations applied as DOM Range overlays after paint
- **Styling**: Variable-width font, prose reading experience
- **Features**: Click-to-navigate, hover highlighting, annotation overlay via `annotation-overlay.ts`

## Component Hierarchy

```text
ResourceViewer
├── AnnotateView (curation mode)
│   ├── AnnotateToolbar (motivation/click/shape selection)
│   └── Content area (routed by the registry's `render`):
│       ├── CodeMirrorRenderer (`text`)
│       ├── PdfAnnotationCanvas (`pdf`)
│       └── SvgDrawingCanvas (`image`)
└── BrowseView (browse mode)
    ├── AnnotateToolbar (click action only)
    └── Content area (routed by the registry's `render`):
        ├── MemoizedMarkdown + DOM overlay (`text`)
        ├── PdfAnnotationCanvas (`pdf`)
        ├── SvgDrawingCanvas, read-only (`image`)
        ├── AudioPlayer (`audio`)
        └── VideoPlayer (`video`)
```

## Key Components

### AnnotateView

**Location**: `src/components/resource/AnnotateView.tsx`

**Responsibilities**:

- Mounts the viewer the registry's `render` names (`text`, `image`, `pdf`)
- Manages text selection for annotation creation: CodeMirror's `posAtDOM()` gives each end's position in the editor's document, and `documentPositions()` its offset into the content
- Emits `mark:requested` events with dual selectors (`TextPositionSelector` + `TextQuoteSelector`)
- Subscribes to toolbar events and hover events via `useEventSubscriptions`
- Pre-computes text segments via `segmentTextWithAnnotations()` (render-time anchoring)

**Render-Time Anchoring**: `segmentTextWithAnnotations()` calls `anchorAnnotation()` from `@xynolog/core`. Anchoring is **verbatim-only**: a `fast-path` when the stored offset already lands on the quote, otherwise an exact `indexOf(exact)` search disambiguated by prefix/suffix and (for repeated text) by position. When `exact` is not found verbatim, the renderer keeps the stored offset and flags the anchor low-confidence — it does **not** fuzzy-match. The fallback chain (normalized → case-insensitive → Levenshtein) lives at *write* time in `reconcile`, which produces records whose two selectors already agree.

### BrowseView

**Location**: `src/components/resource/BrowseView.tsx`

**Responsibilities**:

- Renders markdown via `MemoizedMarkdown` (memo'd to avoid re-renders on annotation changes)
- Applies annotations as DOM overlays after paint using `annotation-overlay.ts`
- Builds source→rendered position map, text node index, resolves annotation ranges, and applies highlights
- Handles hover via delegated events and a `createHoverDwell` with configurable delay
- Emits `browse:click` and `beckon:hover` events

### What cannot be shown

A type with no viewer, one the registry does not have, content that could not be had, and content that does not load get the same from both views: the type and its download, and no toolbar.

Content that could not be had is `undefined`: that of a file with no address, or of a text that could not be read. A display that states no `checksum` has no address, and its download is disabled. A text with nothing in it is `''`, and is shown. While content is on its way `ResourceViewerPage` mounts no viewer, and a host that mounts one itself has to wait too.

The registry says which viewer a type gets, not that every browser decodes every file of it: Chrome shows no TIFF, and no browser plays every video. So both views give their renderer an `onLoadError`, which it calls when its content does not load. The failure is that content's alone (`useLoadError`): a file's address is another each time it is renewed, and the new one is tried, since one that has ended fails a load too. `PdfAnnotationCanvas` shows its own error, and does not call it.

A view that failed to load tries again when it is opened again, or when its address is renewed: for one good for an hour, 55 minutes after it was asked for.

### SvgDrawingCanvas

**Location**: `src/components/image-annotation/SvgDrawingCanvas.tsx`

Shows a picture at the size the browser says it has (`naturalWidth` and `naturalHeight`), shrunk to its pane where that is narrower, and counts a shape drawn on it in the browser's size. It works out no size itself.

Protocol's `contract/W3C-SELECTORS.md` says which pixels a region of a picture counts. A browser's size is another in these cases, so a region drawn there lies elsewhere in a reader that follows the contract:

| Picture | The contract | The browser |
|---|---|---|
| An SVG with a `viewBox` and no size, less than twice as wide as it is high | 150 high: a square one is 150 by 150 | Firefox makes it 300 wide: 300 by 300 ([bug 2007965](https://bugzilla.mozilla.org/show_bug.cgi?id=2007965)) |
| A WebP with an orientation tag | Turned as the tag says | Chrome does not turn it |
| A JPEG whose EXIF size and resolution agree | The pixels it holds | Chrome and Safari scale it by the resolution |

### AudioPlayer and VideoPlayer

**Location**: `src/components/media-player/MediaPlayer.tsx`

The browser's own `<audio>` or `<video>`, with its controls. A recording's address is another each time it is renewed, which can be while it plays, and an element that is given a URL begins again: paused, at the start, at its default speed. So the player sets the URL on the element itself, and gives it back its place, its speed and whether it was playing. It loads again to do so, which can be heard as a short gap.

Each resource has a player of its own (`key`), so one recording's place is never another's. New content of the same resource has one too on the viewer page, which takes the viewer down while the new file's address is asked for. A recording that did not load is tried again from the start.

### CodeMirrorRenderer

**Location**: `src/components/CodeMirrorRenderer.tsx`

Used by **AnnotateView only**. Renders source markdown with CodeMirror 6.

**Key design decisions**:

- **Source positions = display positions**: No position mapping needed
- **Incremental decoration updates**: StateField + StateEffect system updates decorations without recreating the view
- **CRLF → LF conversion**: Binary search over pre-computed CRLF positions (O(log n) per segment)
- **Event delegation**: Single container-level listeners for annotation clicks, hovers, and widget interactions
- **Annotation ID index**: `Map<string, TextSegment>` for O(1) click lookups

**Props**:

- `content`, `segments`, `editable`, `sourceView`, `showLineNumbers`
- `hoveredAnnotationId`, `scrollToAnnotationId`, `newAnnotationIds`
- `enableWidgets`, `eventBus`, `getTargetDocumentName`, `generatingReferenceId`
- `hoverDelayMs` — configurable hover delay for accessibility

## Data Flow

### Rendering Pipeline

**AnnotateView (text)**:

```text
content + annotations
→ segmentTextWithAnnotations() (verbatim render-time anchoring)
→ CodeMirrorRenderer
→ convertSegmentPositions() (offsets into the content → positions in the editor's document)
→ StateField with incremental decoration updates
→ Widget decorations (reference resolution indicators)
→ Delegated event handlers (click, hover, widget interactions)
```

**BrowseView (text)**:

```text
content + annotations
→ MemoizedMarkdown (renders once, memo'd)
→ DOM paint completes
→ buildSourceToRenderedMap() + buildTextNodeIndex()
→ toOverlayAnnotations() + resolveAnnotationSpans() (offsets into the source → stretches of the rendered text)
→ applyHighlights() (span overlay with data attributes)
→ Delegated event handlers (click, hover)
```

### Annotation Creation

```text
User selects text in AnnotateView
→ mouseup handler
→ CodeMirror posAtDOM() for each end's position in the editor's document
→ documentPositions().offsetAt() for its offset into the content
→ extractContext() for prefix/suffix
→ session.client.mark.request(
    resourceId,
    [TextPositionSelector, TextQuoteSelector],
    motivation
  )
```

### Bi-directional Focusing

```text
History → Document:
  beckon:hover event → hoveredAnnotationId prop
  → CodeMirrorRenderer scrolls to annotation + pulse animation

Document → History:
  mouseover delegation → beckon:hover event
  → History panel scrolls to corresponding event
```

## Position Mapping

### The Problem

Annotations store offsets into the source markdown: counts of Unicode code points from its start, exactly as decoded. What is displayed is counted differently. Rendered HTML has none of the syntax characters (`#`, `**`, etc.). And a JavaScript string, a DOM text node and CodeMirror's document are all indexed in UTF-16 code units, where a character outside the Basic Multilingual Plane is two.

### Solutions

- **AnnotateView**: Displays the source itself, so no character an offset counts is missing. `documentPositions()` converts between an offset and a position in the editor's document (below).
- **BrowseView**: `buildSourceToRenderedMap()` aligns the source string with the rendered text, code unit by code unit, into a monotonic source→rendered position map. `resolveAnnotationSpans()` takes each annotation's two offsets into the source string, through the content's `textOffsets`, and looks them up in that map; `applyHighlights()` wraps those stretches of the rendered text in spans.

### Offsets and the Editor's Document

CodeMirror indexes its document in UTF-16 code units and holds every line break as one unit, where the content's CRLF is two code points. `documentPositions()` converts both ways, by binary search among the content's CRLFs and its characters outside the basic plane: `convertSegmentPositions()` places segments for display, and selection capture takes the editor's positions back to offsets.

## Performance

- **Incremental decorations**: View created once, decorations updated via transactions
- **Position-hint fast path**: `anchorAnnotation()` short-circuits when the stored `TextPositionSelector.start` already points at the exact quote text
- **Binary search position conversion**: O(log n) per segment end, among the content's CRLFs and its characters outside the basic plane
- **Annotation ID index**: O(1) click lookups via `Map<string, TextSegment>`
- **Event delegation**: Container-level listeners instead of per-annotation/per-widget handlers
- **Memoized markdown**: BrowseView's `MemoizedMarkdown` only re-renders when content changes

## Testing

- Property-based tests verifying rendering axioms (see [ANNOTATION-RENDERING-PRINCIPLES.md](./ANNOTATION-RENDERING-PRINCIPLES.md))
- `codemirror-logic.test.ts` — segment placement in the editor's document, decoration and widget metadata
- `code-point-offsets.test.ts`, `AnnotateView.code-point-offsets.test.tsx`, `BrowseView.code-point-offsets.test.tsx` — what an offset counts: selection capture and highlight placement after characters outside the basic plane, in CRLF documents, and across markdown syntax
- `anchor-annotation.test.ts` — render-time anchoring strategies/confidence (verbatim-only)
- `text-segmentation.test.ts` — strategy/confidence threading and the low-confidence affordance
- `annotation-overlay.test.ts` — source→rendered mapping, overlay application, hover/click behavior
- `BrowseView.test.tsx` — event delegation, annotation rendering, MIME routing
- `fuzzy-anchor.test.ts` — write-time fuzzy matching used by `reconcile` (normalized/case-insensitive/Levenshtein)

## Related Documentation

- [W3C-WEB-ANNOTATION.md](https://github.com/xynolog/protocol/blob/main/contract/W3C-WEB-ANNOTATION.md) - W3C Web Annotation implementation
- [ANNOTATIONS.md](https://github.com/xynolog/docs/blob/main/builder/react-ui/ANNOTATIONS.md) - Annotation UI/UX and workflows
- [CODEMIRROR-INTEGRATION.md](./CODEMIRROR-INTEGRATION.md) - AnnotateView rendering implementation
- [CODEMIRROR-WIDGETS.md](./CODEMIRROR-WIDGETS.md) - Inline widget system
- [ANNOTATION-RENDERING-PRINCIPLES.md](./ANNOTATION-RENDERING-PRINCIPLES.md) - Rendering axioms and correctness properties
- [ARCHITECTURE.md](./ARCHITECTURE.md) - Overall react-ui architecture
