/**
 * Layer 1 Unit Test: DelegateSection Component
 *
 * Tests the DelegateSection component in isolation with mocked dependencies.
 *
 * This test verifies:
 * - Detection progress rendering when progress prop is provided
 * - Progress message display
 * - Request parameters display
 * - Form visibility toggling based on progress state
 * - Delegation asked of the mark unit when Annotate is clicked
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
import userEvent from '@testing-library/user-event';
import { resourceId } from '@xynolog/core';
import {
  createMarkStateUnit,
  type MarkStateUnit,
  type XynologSession,
} from '@xynolog/sdk';
import { DelegateSection } from '../DelegateSection';

// Mock translations
const mockT = vi.fn((key: string, params?: Record<string, unknown>) => {
  const translations: Record<string, string> = {
    annotateHighlights: 'Annotate Highlights',
    annotateAssessments: 'Annotate Assessments',
    annotateComments: 'Annotate Comments',
    instructions: 'Instructions',
    optional: '(optional)',
    instructionsPlaceholder: 'Enter custom instructions...',
    toneLabel: 'Tone',
    toneOptional: '(optional)',
    toneScholarly: 'Scholarly',
    toneExplanatory: 'Explanatory',
    toneConversational: 'Conversational',
    toneTechnical: 'Technical',
    toneAnalytical: 'Analytical',
    toneCritical: 'Critical',
    toneBalanced: 'Balanced',
    toneConstructive: 'Constructive',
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

describe('DelegateSection', () => {
  // Per-test session and mark unit — created in beforeEach (a module-scope
  // factory call would hand tests a client that test-utils disposes after
  // the first test).
  let session: XynologSession;
  let mark: MarkStateUnit;

  beforeEach(() => {
    vi.clearAllMocks();
    ({ session } = createTestXynologWrapper(testTiming));
    mark = createMarkStateUnit(session.client, resourceId('res-1'));
    // Clear localStorage
    if (typeof window !== 'undefined') {
      localStorage.clear();
    }
  });

  afterEach(() => {
    mark.dispose();
  });

  describe('The job', () => {
    it('should render the translated status line of the job', () => {
      renderWithProviders(
        <DelegateSection
          session={session}
          mark={mark}
          failure={null}
          annotationType="highlight"
          job={job.running({ progress: { percentage: 30 } })}
        />,
        testTiming,
      );

      expect(screen.getByText('Annotating...')).toBeInTheDocument();
    });

    it('should render the status line with sparkle icon', () => {
      renderWithProviders(
        <DelegateSection
          session={session}
          mark={mark}
          failure={null}
          annotationType="highlight"
          job={job.running({ progress: { percentage: 0 } })}
        />,
        testTiming,
      );

      // Check for icon and status text
      const progressDiv = screen
        .getByText('Annotating...')
        .closest('.xynolog-delegate-progress__status');
      expect(progressDiv).toBeInTheDocument();
      expect(
        progressDiv?.querySelector('.xynolog-delegate-progress__icon'),
      ).toBeInTheDocument();
    });

    it('should render what the job was asked to go by', () => {
      renderWithProviders(
        <DelegateSection
          session={session}
          mark={mark}
          failure={null}
          annotationType="highlight"
          job={asked.running()}
        />,
        testTiming,
      );

      expect(screen.getByTestId('xynolog-delegate-params')).toBeInTheDocument();
      expect(screen.getByText('Find important points')).toBeInTheDocument();
      expect(screen.getByText('5')).toBeInTheDocument();
      // The wire carries a CODE; the label the user reads is LOOKED UP. Under
      // the test translator that lookup echoes the key, so seeing the key is
      // the assertion that the label went through translation — and that the
      // raw wire code ('instructions') never reaches the screen.
      expect(screen.getByText(/paramInstructions:/)).toBeInTheDocument();
      expect(screen.getByText(/paramDensity:/)).toBeInTheDocument();
      expect(screen.queryByText(/^instructions:/)).toBeNull();
    });

    it('should hide form when there is a job', () => {
      renderWithProviders(
        <DelegateSection
          session={session}
          mark={mark}
          failure={null}
          annotationType="highlight"
          job={job.running({ progress: { percentage: 0 } })}
        />,
        testTiming,
      );

      // Form should not be visible
      expect(
        screen.queryByPlaceholderText('Enter custom instructions...'),
      ).not.toBeInTheDocument();
      expect(
        screen.queryByRole('button', { name: /✨\s*Annotate/ }),
      ).not.toBeInTheDocument();
    });

    it('should show form when there is no job', () => {
      renderWithProviders(
        <DelegateSection
          session={session}
          mark={mark}
          failure={null}
          annotationType="highlight"
          job={null}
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
        <DelegateSection
          session={session}
          mark={mark}
          failure={null}
          annotationType="highlight"
          job={job.complete({ made: { annotations: 3 } })}
        />,
        testTiming,
      );

      // The job should still be visible, with the translated terminal copy
      expect(screen.getByText('Created 3 highlights')).toBeInTheDocument();
      // Form should NOT be visible
      expect(
        screen.queryByPlaceholderText('Enter custom instructions...'),
      ).not.toBeInTheDocument();
    });
  });

  describe('Annotation Type Variations', () => {
    it('should render for highlight type', () => {
      renderWithProviders(
        <DelegateSection
          session={session}
          mark={mark}
          failure={null}
          annotationType="highlight"
          job={null}
        />,
        testTiming,
      );

      expect(screen.getByText('Annotate Highlights')).toBeInTheDocument();
    });

    it('should render for assessment type', () => {
      renderWithProviders(
        <DelegateSection
          session={session}
          mark={mark}
          failure={null}
          annotationType="assessment"
          job={null}
        />,
        testTiming,
      );

      expect(screen.getByText('Annotate Assessments')).toBeInTheDocument();
    });

    it('should render for comment type', () => {
      renderWithProviders(
        <DelegateSection
          session={session}
          mark={mark}
          failure={null}
          annotationType="comment"
          job={null}
        />,
        testTiming,
      );

      expect(screen.getByText('Annotate Comments')).toBeInTheDocument();
    });

    it('should show tone selector for comments', () => {
      renderWithProviders(
        <DelegateSection
          session={session}
          mark={mark}
          failure={null}
          annotationType="comment"
          job={null}
        />,
        testTiming,
      );

      expect(screen.getByText('Scholarly')).toBeInTheDocument();
      expect(screen.getByText('Explanatory')).toBeInTheDocument();
    });

    it('should show tone selector for assessments', () => {
      renderWithProviders(
        <DelegateSection
          session={session}
          mark={mark}
          failure={null}
          annotationType="assessment"
          job={null}
        />,
        testTiming,
      );

      expect(screen.getByText('Analytical')).toBeInTheDocument();
      expect(screen.getByText('Critical')).toBeInTheDocument();
    });

    it('should not show tone selector for highlights', () => {
      renderWithProviders(
        <DelegateSection
          session={session}
          mark={mark}
          failure={null}
          annotationType="highlight"
          job={null}
        />,
        testTiming,
      );

      expect(screen.queryByText('Scholarly')).not.toBeInTheDocument();
      expect(screen.queryByText('Analytical')).not.toBeInTheDocument();
    });
  });

  describe('Delegation', () => {
    it('asks the mark unit to delegate a highlighting job when Annotate is clicked', async () => {
      const user = userEvent.setup();
      const requestDelegate = vi
        .spyOn(mark, 'requestDelegate')
        .mockImplementation(() => {});

      renderWithProviders(
        <DelegateSection
          session={session}
          mark={mark}
          failure={null}
          annotationType="highlight"
          job={null}
        />,
        testTiming,
      );

      const annotateButton = screen.getByRole('button', {
        name: /✨\s*Annotate/,
      });
      await user.click(annotateButton);

      expect(requestDelegate).toHaveBeenCalledExactlyOnceWith(
        expect.objectContaining({ motivation: 'highlighting' }),
      );
    });

    it('delegates an assessing job from the assessment form', async () => {
      const user = userEvent.setup();
      const requestDelegate = vi
        .spyOn(mark, 'requestDelegate')
        .mockImplementation(() => {});

      renderWithProviders(
        <DelegateSection
          session={session}
          mark={mark}
          failure={null}
          annotationType="assessment"
          job={null}
        />,
        testTiming,
      );

      const annotateButton = screen.getByRole('button', {
        name: /✨\s*Annotate/,
      });
      await user.click(annotateButton);

      expect(requestDelegate).toHaveBeenCalledExactlyOnceWith(
        expect.objectContaining({ motivation: 'assessing' }),
      );
    });

    it('delegates a commenting job from the comment form', async () => {
      const user = userEvent.setup();
      const requestDelegate = vi
        .spyOn(mark, 'requestDelegate')
        .mockImplementation(() => {});

      renderWithProviders(
        <DelegateSection
          session={session}
          mark={mark}
          failure={null}
          annotationType="comment"
          job={null}
        />,
        testTiming,
      );

      const annotateButton = screen.getByRole('button', {
        name: /✨\s*Annotate/,
      });
      await user.click(annotateButton);

      expect(requestDelegate).toHaveBeenCalledExactlyOnceWith(
        expect.objectContaining({ motivation: 'commenting' }),
      );
    });

    it('includes the instructions when they are given', async () => {
      const user = userEvent.setup();
      const requestDelegate = vi
        .spyOn(mark, 'requestDelegate')
        .mockImplementation(() => {});

      renderWithProviders(
        <DelegateSection
          session={session}
          mark={mark}
          failure={null}
          annotationType="highlight"
          job={null}
        />,
        testTiming,
      );

      const textarea = screen.getByPlaceholderText(
        'Enter custom instructions...',
      );
      await user.type(textarea, 'Find key concepts');

      const annotateButton = screen.getByRole('button', {
        name: /✨\s*Annotate/,
      });
      await user.click(annotateButton);

      expect(requestDelegate).toHaveBeenCalledExactlyOnceWith({
        motivation: 'highlighting',
        instructions: 'Find key concepts',
        density: expect.any(Number),
      });
    });
  });

  describe('Collapsible Behavior', () => {
    it('should be expanded by default', () => {
      renderWithProviders(
        <DelegateSection
          session={session}
          mark={mark}
          failure={null}
          annotationType="highlight"
          job={null}
        />,
        testTiming,
      );

      const collapseButton = screen.getByRole('button', {
        name: /Annotate Highlights/,
      });
      expect(collapseButton).toHaveAttribute('aria-expanded', 'true');
      expect(
        screen.getByPlaceholderText('Enter custom instructions...'),
      ).toBeInTheDocument();
    });

    it('should collapse when title clicked', async () => {
      const user = userEvent.setup();

      renderWithProviders(
        <DelegateSection
          session={session}
          mark={mark}
          failure={null}
          annotationType="highlight"
          job={null}
        />,
        testTiming,
      );

      const collapseButton = screen.getByRole('button', {
        name: /Annotate Highlights/,
      });
      await user.click(collapseButton);

      expect(collapseButton).toHaveAttribute('aria-expanded', 'false');
      expect(
        screen.queryByPlaceholderText('Enter custom instructions...'),
      ).not.toBeInTheDocument();
    });

    it('should expand when title clicked again', async () => {
      const user = userEvent.setup();

      renderWithProviders(
        <DelegateSection
          session={session}
          mark={mark}
          failure={null}
          annotationType="highlight"
          job={null}
        />,
        testTiming,
      );

      const collapseButton = screen.getByRole('button', {
        name: /Annotate Highlights/,
      });
      await user.click(collapseButton); // Collapse
      await user.click(collapseButton); // Expand

      expect(collapseButton).toHaveAttribute('aria-expanded', 'true');
      expect(
        screen.getByPlaceholderText('Enter custom instructions...'),
      ).toBeInTheDocument();
    });
  });

  it('shows no line for what a job was asked to go by when it was asked for nothing', () => {
    renderWithProviders(
      <DelegateSection
        session={session}
        mark={mark}
        job={job.running()}
        failure={null}
        annotationType="highlight"
      />,
      testTiming,
    );

    expect(
      screen.queryByTestId('xynolog-delegate-params'),
    ).not.toBeInTheDocument();
  });
});
