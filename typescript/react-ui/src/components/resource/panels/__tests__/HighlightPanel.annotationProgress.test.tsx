/**
 * Layer 2 Integration Test: HighlightPanel + DelegateSection
 *
 * Tests the integration between HighlightPanel and DelegateSection components.
 * Verifies that the job is correctly passed down the component tree.
 *
 * This is a Layer 2 test because it:
 * - Tests multiple real React components together (HighlightPanel + DelegateSection)
 * - Uses real EventBus for browse:click events
 * - Mocks API and external dependencies
 * - Tests the data flow between parent and child components
 */

import { describe, it, expect, vi, beforeEach, afterEach } from 'vitest';
import React from 'react';
import { screen } from '@testing-library/react';
import {
  renderWithProviders,
  createTestXynologWrapper,
} from '../../../../test-utils';
import { queuedJob } from '../../../../__tests__/queued-job';
import { testTiming } from '../../../../__tests__/test-timing';
import { HighlightPanel } from '../HighlightPanel';
import {
  createMarkStateUnit,
  type MarkStateUnit,
  type XynologSession,
} from '@xynolog/sdk';

import type { Annotation, AnnotationId } from '@xynolog/core';
import { resourceId } from '@xynolog/core';

// Mock translations - simulates useTranslations('HighlightPanel')
// The mock receives keys like 'title', 'noHighlights', etc. and returns translated strings
const mockT = vi.fn((key: string, params?: Record<string, unknown>) => {
  const translations: Record<string, string> = {
    title: 'Highlights',
    noHighlights: 'No highlights yet',
    annotateHighlights: 'Annotate Highlights',
    instructions: 'Instructions',
    optional: '(optional)',
    instructionsPlaceholder: 'Enter custom instructions...',
    densityLabel: 'Density',
    densitySparse: 'Sparse',
    densityDense: 'Dense',
    annotate: 'Annotate',
    annotating: 'Annotating...',
  };
  // The coded status line. Interpolates `{{var}}` like production —
  // a mock that ignored params would let copy that cannot interpolate in the
  // app still pass here.
  Object.assign(translations, {
    codeLoading: 'Loading…',
    codeAnalyzing: 'Marking…',
    codeDetectingEntities: 'Marking…',
    codeCompleteCreated: 'Created {{count}} {{noun}}',
    nounHighlighting: 'highlights',
    subject: '{{kind}}: {{label}}',
    subjectWithPosition: '{{kind}}: {{label}} ({{done}} of {{total}})',
    subjectKindEntityType: 'Entity type',
    subjectKindCategory: 'Category',
    // The widget's own strings come from the
    // DelegateProgress namespace, not from each panel's.
    cancel: 'Cancel',
    inProgress: 'Annotating...',
  });
  let out = translations[key] || key;
  for (const [k, v] of Object.entries(
    (params ?? {}) as Record<string, unknown>,
  )) {
    out = out.replace(`{{${k}}}`, String(v));
  }
  return out;
});

vi.mock('../../../../contexts/TranslationContext', () => ({
  useTranslations: () => mockT,
  TranslationProvider: ({ children }: { children: React.ReactNode }) =>
    children,
}));

vi.mock('../../../../contexts/useEventSubscription', () => ({
  useEventSubscriptions: vi.fn(),
}));

/** A highlighting job, and one that was asked to go by something. */
const job = queuedJob('job-1');
const asked = queuedJob('job-1', {
  jobType: 'mark',
  params: {
    motivation: 'highlighting',
    instructions: 'Find important points',
    density: 5,
  },
});

describe('HighlightPanel + DelegateSection Integration', () => {
  let mockAnnotations: Annotation[];
  // Created per-test: test-utils disposes every created client in a
  // module-scope afterEach, so a module-scope session would be dead
  // after the first test.
  let session: XynologSession;
  let mark: MarkStateUnit;

  beforeEach(() => {
    vi.clearAllMocks();
    ({ session } = createTestXynologWrapper(testTiming));
    mark = createMarkStateUnit(session.client, resourceId('res-1'));

    mockAnnotations = [
      {
        '@context': 'http://www.w3.org/ns/anno.jsonld',
        type: 'Annotation',
        id: 'highlight-1' as AnnotationId,
        motivation: 'highlighting',
        target: {
          source: resourceId('resource-1'),
          selector: {
            type: 'TextPositionSelector',
            start: 0,
            end: 10,
          },
        },
        created: '2024-01-01T00:00:00Z',
      },
    ];
  });

  afterEach(() => {
    mark.dispose();
  });

  describe('The job', () => {
    it('should pass the job to DelegateSection', () => {
      renderWithProviders(
        <HighlightPanel
          session={session}
          mark={mark}
          resourceId={resourceId('res-1')}
          failure={null}
          annotations={mockAnnotations}
          pendingAnnotation={null}
          job={job.running({ progress: { percentage: 30 } })}
          annotateMode={true}
        />,
        testTiming,
      );

      // Verify DelegateSection received and rendered the job
      expect(screen.getByText('Annotating...')).toBeInTheDocument();
    });

    it('should show the form when there is no job', () => {
      renderWithProviders(
        <HighlightPanel
          session={session}
          mark={mark}
          resourceId={resourceId('res-1')}
          failure={null}
          annotations={mockAnnotations}
          pendingAnnotation={null}
          job={null}
          annotateMode={true}
        />,
        testTiming,
      );

      // Form should be visible
      expect(
        screen.getByPlaceholderText('Enter custom instructions...'),
      ).toBeInTheDocument();
      expect(
        screen.getByRole('button', { name: /✨\s*Annotate/ }),
      ).toBeInTheDocument();
    });

    it('should keep the job visible after it is done', () => {
      renderWithProviders(
        <HighlightPanel
          session={session}
          mark={mark}
          resourceId={resourceId('res-1')}
          failure={null}
          annotations={mockAnnotations}
          pendingAnnotation={null}
          job={job.complete({ made: { annotations: 3 } })}
          annotateMode={true}
        />,
        testTiming,
      );

      // The job should still be visible
      expect(screen.getByText('Created 3 highlights')).toBeInTheDocument();
      // Form should NOT be visible
      expect(
        screen.queryByPlaceholderText('Enter custom instructions...'),
      ).not.toBeInTheDocument();
    });

    it('should show what the job was asked to go by', () => {
      renderWithProviders(
        <HighlightPanel
          session={session}
          mark={mark}
          resourceId={resourceId('res-1')}
          failure={null}
          annotations={mockAnnotations}
          pendingAnnotation={null}
          job={asked.running()}
          annotateMode={true}
        />,
        testTiming,
      );

      expect(screen.getByTestId('xynolog-delegate-params')).toBeInTheDocument();
      expect(screen.getByText('Find important points')).toBeInTheDocument();
      expect(screen.getByText('5')).toBeInTheDocument();
    });
  });

  describe('Annotate Mode Toggling', () => {
    it('should render DelegateSection when annotateMode is true', () => {
      renderWithProviders(
        <HighlightPanel
          session={session}
          mark={mark}
          resourceId={resourceId('res-1')}
          failure={null}
          annotations={mockAnnotations}
          pendingAnnotation={null}
          job={null}
          annotateMode={true}
        />,
        testTiming,
      );

      expect(screen.getByText('Annotate Highlights')).toBeInTheDocument();
    });

    it('should NOT render DelegateSection when annotateMode is false', () => {
      renderWithProviders(
        <HighlightPanel
          session={session}
          mark={mark}
          resourceId={resourceId('res-1')}
          failure={null}
          annotations={mockAnnotations}
          pendingAnnotation={null}
          job={null}
          annotateMode={false}
        />,
        testTiming,
      );

      expect(screen.queryByText('Annotate Highlights')).not.toBeInTheDocument();
    });

    it('should hide the job when switching to browse mode (annotateMode=false)', () => {
      const { rerender } = renderWithProviders(
        <HighlightPanel
          session={session}
          mark={mark}
          resourceId={resourceId('res-1')}
          failure={null}
          annotations={mockAnnotations}
          pendingAnnotation={null}
          job={job.running({ progress: { percentage: 0 } })}
          annotateMode={true}
        />,
        testTiming,
      );

      expect(screen.getByText('Annotating...')).toBeInTheDocument();

      // Switch to browse mode
      rerender(
        <HighlightPanel
          session={session}
          mark={mark}
          resourceId={resourceId('res-1')}
          failure={null}
          annotations={mockAnnotations}
          pendingAnnotation={null}
          job={job.running({ progress: { percentage: 0 } })}
          annotateMode={false}
        />,
      );

      // The job should be hidden
      expect(screen.queryByText('Annotating...')).not.toBeInTheDocument();
    });
  });

  describe('Reports', () => {
    it('should follow the job from report to report to its end', () => {
      const { rerender } = renderWithProviders(
        <HighlightPanel
          session={session}
          mark={mark}
          resourceId={resourceId('res-1')}
          failure={null}
          annotations={mockAnnotations}
          pendingAnnotation={null}
          job={job.running({ progress: { percentage: 0 } })}
          annotateMode={true}
        />,
        testTiming,
      );

      // Stage is the observable across non-terminal updates: the status text
      // is a single translated string (the wire carries codes).
      expect(
        document.querySelector('.xynolog-delegate-progress'),
      ).toHaveAttribute('data-standing', 'running');

      // Update to analyzing
      rerender(
        <HighlightPanel
          session={session}
          mark={mark}
          resourceId={resourceId('res-1')}
          failure={null}
          annotations={mockAnnotations}
          pendingAnnotation={null}
          job={job.running({ progress: { percentage: 50 } })}
          annotateMode={true}
        />,
      );

      expect(
        document.querySelector('.xynolog-delegate-progress'),
      ).toHaveAttribute('data-standing', 'running');
      expect(screen.getByText('Annotating...')).toBeInTheDocument();

      // Update to complete
      rerender(
        <HighlightPanel
          session={session}
          mark={mark}
          resourceId={resourceId('res-1')}
          failure={null}
          annotations={mockAnnotations}
          pendingAnnotation={null}
          job={job.complete({ made: { annotations: 3 } })}
          annotateMode={true}
        />,
      );

      expect(screen.queryByText('Annotating...')).not.toBeInTheDocument();
      expect(screen.getByText('Created 3 highlights')).toBeInTheDocument();
    });
  });

  describe('Highlights List Rendering', () => {
    it('should render highlights list alongside the job', () => {
      renderWithProviders(
        <HighlightPanel
          session={session}
          mark={mark}
          resourceId={resourceId('res-1')}
          failure={null}
          annotations={mockAnnotations}
          pendingAnnotation={null}
          job={job.running({ progress: { percentage: 0 } })}
          annotateMode={true}
        />,
        testTiming,
      );

      // Both the job and the highlights should be visible
      expect(screen.getByText('Annotating...')).toBeInTheDocument();
      expect(screen.getByText('Highlights')).toBeInTheDocument();
    });

    it('should show empty state when no highlights', () => {
      renderWithProviders(
        <HighlightPanel
          session={session}
          mark={mark}
          resourceId={resourceId('res-1')}
          failure={null}
          annotations={[]}
          pendingAnnotation={null}
          job={null}
          annotateMode={true}
        />,
        testTiming,
      );

      expect(screen.getByText('No highlights yet')).toBeInTheDocument();
    });
  });
});
