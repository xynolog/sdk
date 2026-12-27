/**
 * The Resource Info panel says where the text layer stands.
 *
 * The row renders the wire's own vocabulary, translated: extracted → Ready,
 * not-yet → Preparing, declined → None, no-map → Not applicable. A read under
 * way and one that failed render NO row: no claim, no invented state. A text
 * that is there says who added it, with what, and when. When it is read again
 * is `useAnchoredTextReading`'s, which has tests of its own; here, a text that
 * is added changes the row in place.
 */
import { resourceId } from '@xynolog/core';
import type { AnchoredTextAnswer, ResourceDescriptor } from '@xynolog/core';
import { describe, it, expect, vi, beforeEach } from 'vitest';
import { BehaviorSubject } from 'rxjs';
import { screen, act, waitFor } from '@testing-library/react';
import '@testing-library/jest-dom';
import {
  createTestXynologWrapper,
  renderInEnglish,
} from '../../../../test-utils';
import {
  describedPicture,
  describedWith,
  textFile,
} from '../../../../__tests__/described';
import { testTiming } from '../../../../__tests__/test-timing';
import { ResourceInfoPanel } from '../ResourceInfoPanel';
import type { CacheState } from '@xynolog/sdk';

const RESOURCE = resourceId('res-tl');

const EXTRACTED: AnchoredTextAnswer = {
  kind: 'extracted',
  method: 'pdf-text-layer',
  text: '',
  items: [],
};

const NO_TEXT_YET = describedWith(RESOURCE, 'paper');
const WITH_TEXT = describedWith(RESOURCE, 'paper', textFile('paper', 'text'));

/** The panel over a resource of which `resource` is said, whose text reads as `answer`. */
function mountWithAnswer(
  resource: ResourceDescriptor,
  answer: AnchoredTextAnswer | Error = new Error('nothing is to be read'),
) {
  const { XynologWrapper, client, session } =
    createTestXynologWrapper(testTiming);
  const described = new BehaviorSubject<CacheState<ResourceDescriptor>>({
    status: 'ready',
    value: resource,
  });
  vi.spyOn(client.browse, 'resource').mockReturnValue(described as never);
  const ask = vi.spyOn(client.browse, 'resourceAnchoredText');
  if (answer instanceof Error) ask.mockRejectedValue(answer);
  else ask.mockResolvedValue(answer);
  renderInEnglish(
    <ResourceInfoPanel
      resourceId={RESOURCE}
      documentEntityTypes={[]}
      session={session}
    />,
    { wrapper: XynologWrapper },
  );
  return { described, ask };
}

describe('ResourceInfoPanel — text layer status', () => {
  beforeEach(() => vi.restoreAllMocks());

  it.each<[string, RegExp, ResourceDescriptor, AnchoredTextAnswer?]>([
    ['not-yet renders Preparing', /preparing/i, NO_TEXT_YET],
    ['extracted renders Ready', /^ready$/i, WITH_TEXT, EXTRACTED],
    [
      'declined renders None',
      /none/i,
      WITH_TEXT,
      { kind: 'declined', declined: 'no-text-layer' },
    ],
    [
      'no-map renders Not applicable',
      /not applicable/i,
      describedPicture(RESOURCE),
    ],
  ])('%s', async (_what, words, resource, answer) => {
    mountWithAnswer(resource, answer);
    expect(await screen.findByText(words)).toBeInTheDocument();
    expect(screen.getByText('Text layer')).toBeInTheDocument();
  });

  it('a read that failed renders no row: no claim, no invented state', async () => {
    const { ask } = mountWithAnswer(WITH_TEXT, new Error('no answer'));
    await waitFor(() => expect(ask).toHaveBeenCalled());
    await act(async () => {});
    expect(screen.queryByText('Text layer')).not.toBeInTheDocument();
  });

  it('says of a text who added it, what it was made with, and when', async () => {
    const created = '2026-12-27T10:00:00.000Z';
    mountWithAnswer(
      describedWith(
        RESOURCE,
        'paper',
        textFile('paper', 'text', {
          generator: {
            '@type': 'Software',
            '@id': 'did:web:kb.example:agents:worker',
            name: 'Worker',
          },
          instrument: [{ name: 'pdfium' }, { name: 'tesseract' }],
          created,
        }),
      ),
      EXTRACTED,
    );
    await screen.findByText('Ready');
    for (const [label, value] of [
      ['Attributed to', 'Worker'],
      ['Made with', 'pdfium, tesseract'],
      ['Created', new Date(created).toLocaleString()],
    ] as const)
      expect(screen.getByText(label).parentElement).toHaveTextContent(value);
  });

  it('a text that is added changes the row in place', async () => {
    const { described } = mountWithAnswer(NO_TEXT_YET, EXTRACTED);
    await screen.findByText(/preparing/i);

    act(() =>
      described.next({
        status: 'ready',
        value: WITH_TEXT,
      }),
    );

    expect(await screen.findByText('Ready')).toBeInTheDocument();
    expect(screen.queryByText(/preparing/i)).not.toBeInTheDocument();
  });
});
