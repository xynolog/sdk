/**
 * Reading a resource's anchored text (`browse.resourceAnchoredText`): one read
 * of the content transport, whose answer it gives and whose failure it fails
 * with. Which of a resource's files the text is, the knowledge base says; how
 * the HTTP transport reads what it says is that transport's tests' and
 * `sdk/live/anchored-text-read`'s to hold.
 */

import { describe, it, expect, vi } from 'vitest';
import {
  DEFAULT_CLIENT_TIMING,
  TransportError,
  resourceId,
} from '@xynolog/core';
import type { AnchoredTextAnswer, IContentTransport } from '@xynolog/core';
import { createTestClient } from '../testing';
import { contentTransportSpies } from './helpers/in-memory-transport';

const RID = resourceId('res-1');

/** A client whose content transport reads an anchored text as `getAnchoredText` does. */
function reading(getAnchoredText: IContentTransport['getAnchoredText']) {
  return createTestClient({
    timing: DEFAULT_CLIENT_TIMING,
    content: contentTransportSpies({ getAnchoredText }),
  });
}

describe('browse.resourceAnchoredText', () => {
  it.each<AnchoredTextAnswer>([
    { kind: 'extracted', text: 'Ada', items: [], method: 'transcribed' },
    { kind: 'declined', declined: 'encrypted' },
    { kind: 'not-yet' },
    { kind: 'no-map' },
  ])('gives the answer the content transport gives: $kind', async (answer) => {
    const getAnchoredText = vi
      .fn<IContentTransport['getAnchoredText']>()
      .mockResolvedValue(answer);
    const { client, transport } = reading(getAnchoredText);

    // Asked again, it asks again: it keeps no answer.
    for (const asked of [1, 2]) {
      expect(await client.browse.resourceAnchoredText(RID)).toEqual(answer);
      expect(getAnchoredText).toHaveBeenCalledTimes(asked);
      expect(getAnchoredText).toHaveBeenLastCalledWith(RID);
    }
    // The resource's description is asked for by nobody.
    expect(transport.requestLog).toHaveLength(0);
    client.dispose();
  });

  it('fails as the content transport does, and does not ask again', async () => {
    const failure = new TransportError('no such resource', 'not-found');
    const getAnchoredText = vi
      .fn<IContentTransport['getAnchoredText']>()
      .mockRejectedValue(failure);
    const { client } = reading(getAnchoredText);

    await expect(client.browse.resourceAnchoredText(RID)).rejects.toBe(failure);
    expect(getAnchoredText).toHaveBeenCalledTimes(1);
    client.dispose();
  });
});
