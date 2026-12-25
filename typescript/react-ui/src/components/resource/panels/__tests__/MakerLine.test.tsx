import { describe, it, expect } from 'vitest';
import type { ReactElement } from 'react';
import { screen } from '@testing-library/react';
import type {
  Agent,
  Annotation,
  AnnotationId,
  Instrument,
} from '@xynolog/core';
import { resourceId } from '@xynolog/core';
import { renderWithProviders } from '../../../../test-utils';
import { testTiming } from '../../../../__tests__/test-timing';
import { AssessmentEntry } from '../AssessmentEntry';
import { CommentEntry } from '../CommentEntry';
import { HighlightEntry } from '../HighlightEntry';
import { ReferenceEntry } from '../ReferenceEntry';
import { TagEntry } from '../TagEntry';

const ANN: Agent = {
  '@type': 'Person',
  '@id': 'did:web:example.com:users:ann%40example.com',
  name: 'Ann',
};
const HIGHLIGHTER: Agent = {
  '@type': 'Software',
  '@id': 'did:web:example.com:agents:my-highlighter',
  name: 'my-highlighter',
};
const GEMMA: Instrument = {
  name: 'gemma3:27b',
  provider: 'ollama',
  settings: { temperature: 0.2 },
};

const annotationOf = (
  motivation: Annotation['motivation'],
  said: Partial<Annotation>,
): Annotation => ({
  '@context': 'http://www.w3.org/ns/anno.jsonld',
  id: 'annotation-1' as AnnotationId,
  type: 'Annotation',
  motivation,
  created: '2024-06-15T12:00:00Z',
  target: {
    source: resourceId('resource-1'),
    selector: { type: 'TextQuoteSelector', exact: 'the words it is on' },
  },
  ...said,
});

/** The entry of each kind of annotation, for one of which this much is said. */
const ENTRIES: [string, (said: Partial<Annotation>) => ReactElement][] = [
  [
    'highlight',
    (said) => (
      <HighlightEntry
        session={null}
        highlight={annotationOf('highlighting', said)}
        isFocused={false}
      />
    ),
  ],
  [
    'comment',
    (said) => (
      <CommentEntry
        session={null}
        comment={annotationOf('commenting', said)}
        isFocused={false}
      />
    ),
  ],
  [
    'assessment',
    (said) => (
      <AssessmentEntry
        session={null}
        assessment={annotationOf('assessing', said)}
        isFocused={false}
      />
    ),
  ],
  [
    'tag',
    (said) => (
      <TagEntry
        session={null}
        tag={annotationOf('tagging', said)}
        isFocused={false}
      />
    ),
  ],
  [
    'reference',
    (said) => (
      <ReferenceEntry
        session={null}
        reference={annotationOf('linking', said)}
        isFocused={false}
      />
    ),
  ],
];

describe.each(ENTRIES)("a %s's entry", (_kind, entry) => {
  /** What the entry says of who made the annotation and what with: its one line, or none. */
  const lineOf = (said: Partial<Annotation>): string | null => {
    renderWithProviders(entry(said), testTiming);
    return screen.queryByText(/^(Via|With) /)?.textContent ?? null;
  };

  it('names the maker where that is not the author', () => {
    expect(lineOf({ creator: ANN, generator: HIGHLIGHTER })).toBe(
      'Via my-highlighter',
    );
  });

  it('names what another maker used beside them', () => {
    expect(
      lineOf({ creator: ANN, generator: HIGHLIGHTER, instrument: [GEMMA] }),
    ).toBe('Via my-highlighter, with gemma3:27b');
  });

  it('names what its author used, and not the author again', () => {
    expect(
      lineOf({
        creator: HIGHLIGHTER,
        generator: HIGHLIGHTER,
        instrument: [GEMMA, { name: 'Tesseract', version: '5.4.1' }],
      }),
    ).toBe('With gemma3:27b, Tesseract');
    expect(screen.getByText(/^By my-highlighter/)).toBeInTheDocument();
  });

  it('names an author whose name is not known by its DID', () => {
    const nameless: Agent = {
      '@type': 'Software',
      '@id': HIGHLIGHTER['@id'],
    };
    expect(lineOf({ creator: nameless, generator: nameless })).toBeNull();
    expect(
      screen.getByText(new RegExp(`^By ${HIGHLIGHTER['@id']}`)),
    ).toBeInTheDocument();
  });

  it('tells the maker from the author by who they are, not by what they are called', () => {
    expect(
      lineOf({
        creator: { ...ANN, name: 'my-highlighter' },
        generator: HIGHLIGHTER,
      }),
    ).toBe('Via my-highlighter');
  });

  it('says nothing of an annotation its author made with nothing they named', () => {
    expect(lineOf({ creator: ANN, generator: ANN })).toBeNull();
    expect(lineOf({ creator: ANN, generator: ANN, instrument: [] })).toBeNull();
  });
});
