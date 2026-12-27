/**
 * The Resource Info panel says where the text layer stands.
 *
 * The row renders the wire's own vocabulary, translated: extracted → Ready,
 * not-yet → Preparing, declined → None, no-map → Not applicable. `unknown`,
 * a read under way and one that failed render NO row: no claim, no invented
 * state. When it is read again is `useAnchoredTextReading`'s, which has tests
 * of its own; here, a text that is added changes the row in place.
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
import { describedWith } from '../../../../__tests__/described';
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

function mountWithAnswer(answer: AnchoredTextAnswer | Error) {
  const { XynologWrapper, client, session } =
    createTestXynologWrapper(testTiming);
  const described = new BehaviorSubject<CacheState<ResourceDescriptor>>({
    status: 'ready',
    value: describedWith(RESOURCE, 'paper'),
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

  it.each<[string, AnchoredTextAnswer, RegExp]>([
    ['not-yet renders Preparing', { kind: 'not-yet' }, /preparing/i],
    ['extracted renders Ready', EXTRACTED, /^ready$/i],
    [
      'declined renders None',
      { kind: 'declined', declined: 'no-text-layer' },
      /none/i,
    ],
    ['no-map renders Not applicable', { kind: 'no-map' }, /not applicable/i],
  ])('%s', async (_what, answer, words) => {
    mountWithAnswer(answer);
    expect(await screen.findByText(words)).toBeInTheDocument();
    expect(screen.getByText('Text layer')).toBeInTheDocument();
  });

  it.each<[string, AnchoredTextAnswer | Error]>([
    ['unknown', { kind: 'unknown' }],
    ['a read that failed', new Error('no answer')],
  ])(
    '%s renders no row: no claim, no invented state',
    async (_what, answer) => {
      const { ask } = mountWithAnswer(answer);
      await waitFor(() => expect(ask).toHaveBeenCalled());
      await act(async () => {});
      expect(screen.queryByText('Text layer')).not.toBeInTheDocument();
    },
  );

  it('a text that is added changes the row in place', async () => {
    const { described, ask } = mountWithAnswer({ kind: 'not-yet' });
    await screen.findByText(/preparing/i);
    ask.mockResolvedValue(EXTRACTED);

    act(() =>
      described.next({
        status: 'ready',
        value: describedWith(RESOURCE, 'paper', {
          mediaType: 'application/vnd.xynolog.anchored-text+json',
          rel: 'anchored-text',
          checksum: 'text',
        }),
      }),
    );

    expect(await screen.findByText('Ready')).toBeInTheDocument();
    expect(screen.queryByText(/preparing/i)).not.toBeInTheDocument();
  });
});
