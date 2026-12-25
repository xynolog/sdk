import { describe, it, expect, beforeEach, vi } from 'vitest';
import { screen } from '@testing-library/react';
import '@testing-library/jest-dom';
import {
  renderWithProviders,
  createTestXynologWrapper,
} from '../../../../test-utils';
import { testTiming } from '../../../../__tests__/test-timing';
import userEvent from '@testing-library/user-event';

import type { Annotation, AnnotationId, EventBus } from '@xynolog/core';
import type { XynologSession } from '@xynolog/sdk';

// Mock @xynolog/http-transport
vi.mock('@xynolog/core', async () => {
  const actual = await vi.importActual('@xynolog/core');
  return {
    ...actual,
    getAnnotationExactText: vi.fn(),
  };
});

import { getAnnotationExactText, resourceId } from '@xynolog/core';
import type { MockedFunction } from 'vitest';
import { AssessmentEntry } from '../AssessmentEntry';

const mockGetAnnotationExactText = getAnnotationExactText as MockedFunction<
  typeof getAnnotationExactText
>;

const createMockAssessment = (overrides?: Partial<Annotation>): Annotation => ({
  '@context': 'http://www.w3.org/ns/anno.jsonld',
  id: 'assessment-1' as AnnotationId,
  type: 'Annotation',
  motivation: 'assessing',
  creator: {
    '@type': 'Person',
    '@id': 'did:web:example.com:users:reviewer%40example.com',
    name: 'reviewer@example.com',
  },
  created: '2024-06-15T12:00:00Z',
  modified: '2024-06-15T12:00:00Z',
  target: {
    source: resourceId('resource-1'),
    selector: {
      type: 'TextPositionSelector',
      start: 0,
      end: 50,
    },
  },
  body: {
    type: 'TextualBody',
    value: 'This passage needs clarification',
  },
  ...overrides,
});

describe('AssessmentEntry', () => {
  const defaultProps = {
    assessment: createMockAssessment(),
    isFocused: false,
  };

  // Per-test session/bus — created in beforeEach (a module-scope factory
  // call would hand tests a client that test-utils disposes after the
  // first test). The `session` prop and the `eventBus` the interaction
  // test subscribes come from the SAME factory call.
  let session: XynologSession;
  let eventBus: EventBus;

  beforeEach(() => {
    vi.clearAllMocks();
    ({ session, eventBus } = createTestXynologWrapper(testTiming));
    mockGetAnnotationExactText.mockReturnValue('Selected passage text');
  });

  describe('Rendering', () => {
    it('should render the selected text in quotes', () => {
      renderWithProviders(
        <AssessmentEntry {...defaultProps} session={session} />,
        testTiming,
      );

      expect(screen.getByText(/Selected passage text/)).toBeInTheDocument();
    });

    it('should render the assessment body text', () => {
      renderWithProviders(
        <AssessmentEntry {...defaultProps} session={session} />,
        testTiming,
      );

      expect(
        screen.getByText('This passage needs clarification'),
      ).toBeInTheDocument();
    });

    it('should handle a TextualBody directly on body', () => {
      const assessment = createMockAssessment({
        body: {
          type: 'TextualBody',
          value: 'Direct body assessment',
        },
      });

      renderWithProviders(
        <AssessmentEntry
          assessment={assessment}
          isFocused={false}
          session={session}
        />,
        testTiming,
      );

      expect(screen.getByText('Direct body assessment')).toBeInTheDocument();
    });

    it('should handle an array of bodies and find TextualBody', () => {
      const assessment = createMockAssessment({
        body: [
          { type: 'TextualBody', value: 'Array body assessment' },
          { type: 'TextualBody', value: 'Second body', purpose: 'tagging' },
        ],
      });

      renderWithProviders(
        <AssessmentEntry
          assessment={assessment}
          isFocused={false}
          session={session}
        />,
        testTiming,
      );

      expect(screen.getByText('Array body assessment')).toBeInTheDocument();
    });

    it('should truncate selected text at 100 characters', () => {
      const longText = 'X'.repeat(150);
      mockGetAnnotationExactText.mockReturnValue(longText);

      renderWithProviders(
        <AssessmentEntry {...defaultProps} session={session} />,
        testTiming,
      );

      expect(
        screen.getByText(new RegExp(`"${'X'.repeat(100)}`)),
      ).toBeInTheDocument();
      expect(screen.getByText(/\.\.\./)).toBeInTheDocument();
    });

    it('should show creator name', () => {
      renderWithProviders(
        <AssessmentEntry {...defaultProps} session={session} />,
        testTiming,
      );

      expect(screen.getByText(/reviewer@example.com/)).toBeInTheDocument();
    });

    it('names no creator when the assessment has none', () => {
      const assessment = createMockAssessment();
      delete (assessment as Record<string, unknown>).creator;

      const { container } = renderWithProviders(
        <AssessmentEntry
          assessment={assessment}
          isFocused={false}
          session={session}
        />,
        testTiming,
      );

      const metadata = container.querySelector(
        '.xynolog-annotation-entry__metadata',
      );
      expect(metadata).toBeInTheDocument();
      expect(metadata?.textContent).not.toMatch(/By|Unknown/);
    });

    it('should handle missing body gracefully', () => {
      const assessment = createMockAssessment();
      delete (assessment as Record<string, unknown>).body;

      const { container } = renderWithProviders(
        <AssessmentEntry
          assessment={assessment}
          isFocused={false}
          session={session}
        />,
        testTiming,
      );

      // Body section should not render
      expect(
        container.querySelector('.xynolog-annotation-entry__body'),
      ).not.toBeInTheDocument();
    });

    it('should not render quote section when selectedText is empty', () => {
      mockGetAnnotationExactText.mockReturnValue('');

      const { container } = renderWithProviders(
        <AssessmentEntry {...defaultProps} session={session} />,
        testTiming,
      );

      expect(
        container.querySelector('.xynolog-annotation-entry__quote'),
      ).not.toBeInTheDocument();
    });

    it('should format relative time for recent assessments', () => {
      const recentAssessment = createMockAssessment({
        created: new Date(Date.now() - 30000).toISOString(),
      });

      renderWithProviders(
        <AssessmentEntry
          assessment={recentAssessment}
          isFocused={false}
          session={session}
        />,
        testTiming,
      );

      expect(screen.getByText(/just now/)).toBeInTheDocument();
    });
  });

  describe('Interactions', () => {
    it('should emit browse:click on click', async () => {
      const clickHandler = vi.fn();

      const { container } = renderWithProviders(
        <AssessmentEntry {...defaultProps} session={session} />,
        testTiming,
      );

      const subscription = eventBus.on('browse:click').subscribe(clickHandler);

      const entry = container.firstChild as HTMLElement;
      await userEvent.click(entry);

      expect(clickHandler).toHaveBeenCalledWith({
        annotationId: 'assessment-1',
      });

      subscription.unsubscribe();
    });
  });

  describe('Hover state', () => {
    it('should apply pulse class when isHovered is true', () => {
      const { container } = renderWithProviders(
        <AssessmentEntry
          {...defaultProps}
          session={session}
          isHovered={true}
        />,
        testTiming,
      );

      const entry = container.firstChild as HTMLElement;
      expect(entry).toHaveClass('xynolog-annotation-pulse');
    });

    it('should not apply pulse class when isHovered is false', () => {
      const { container } = renderWithProviders(
        <AssessmentEntry
          {...defaultProps}
          session={session}
          isHovered={false}
        />,
        testTiming,
      );

      const entry = container.firstChild as HTMLElement;
      expect(entry).not.toHaveClass('xynolog-annotation-pulse');
    });
  });

  describe('Focus state', () => {
    it('should set data-focused to true when focused', () => {
      const { container } = renderWithProviders(
        <AssessmentEntry
          {...defaultProps}
          session={session}
          isFocused={true}
        />,
        testTiming,
      );

      const entry = container.firstChild as HTMLElement;
      expect(entry).toHaveAttribute('data-focused', 'true');
    });

    it('should set data-type to assessment', () => {
      const { container } = renderWithProviders(
        <AssessmentEntry {...defaultProps} session={session} />,
        testTiming,
      );

      const entry = container.firstChild as HTMLElement;
      expect(entry).toHaveAttribute('data-type', 'assessment');
    });
  });
});
