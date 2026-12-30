/**
 * The multi-mount invalidation contract.
 *
 * With N viewers mounted on one session (the embeddable "resource per chat
 * message" pattern — 40–60 concurrent in the surveyed consumer), a mark
 * event must cost ONE invalidation, of the right resource's list — not N.
 *
 * The invalidation belongs to the sdk: its browse namespace already
 * invalidates payload-keyed on mark:added/mark:removed and patches
 * mark:body-updated in place. `ResourceViewer` therefore subscribes to NO
 * mark:* channels at all — a viewer-side handler was pure duplication, and
 * unfiltered it was an O(N) refetch amplification. This suite pins the
 * system behavior over the real client with two mounted viewers:
 * exactly one list refetch per mark event, zero for body updates.
 *
 * The host that feeds each viewer its `annotations` observes each resource's
 * list, as it does here: the sdk refreshes only what its cache holds
 * (CACHE-SEMANTICS B20), so a list nothing observes is not invalidated at all.
 */
import { describe, it, expect, vi } from 'vitest';
import { act, waitFor } from '@testing-library/react';
import '@testing-library/jest-dom';
import type {
  ResourceId,
  StoredEvent,
  EventOfType,
  UserId,
  EventMetadata,
  Annotation,
  ResourceDescriptor,
} from '@xynolog/core';
import { annotationId, resourceId as makeResourceId } from '@xynolog/core';
import {
  createTestXynologWrapper,
  renderInEnglish,
  englishTranslationManager,
} from '../../../test-utils';
import { inMemoryContent } from '@xynolog/sdk/testing';
import { testTiming } from '../../../__tests__/test-timing';
import { ResourceViewer } from '../ResourceViewer';

const TEST_USER = 'did:web:test:users:test' as UserId;

function makeResource(id: string): ResourceDescriptor & { content: string } {
  return {
    '@context': 'https://www.w3.org/ns/activitystreams',
    '@id': id as ResourceId,
    name: `Doc ${id}`,
    created: '2024-01-01T00:00:00Z',
    entityTypes: [],
    archived: false,
    representations: [
      {
        mediaType: 'text/plain',
        checksum: 'a'.repeat(64),
        byteSize: 10,
        rel: 'display',
      },
    ],
    content: `Content of ${id}.`,
  };
}

function mockAnnotation(rIdStr: string): Annotation {
  return {
    '@context': 'http://www.w3.org/ns/anno.jsonld',
    type: 'Annotation',
    id: annotationId('ann-1'),
    motivation: 'commenting',
    created: '2026-01-01T00:00:00Z',
    target: { source: makeResourceId(rIdStr) },
    body: [{ type: 'TextualBody', value: 'c', purpose: 'commenting' }],
  };
}

function fakeMarkAdded(rIdStr: string): StoredEvent<EventOfType<'mark:added'>> {
  return {
    id: 'evt-1',
    type: 'mark:added',
    resourceId: makeResourceId(rIdStr),
    userId: TEST_USER,
    version: 1,
    timestamp: '2026-01-01T00:00:00Z',
    payload: { annotation: mockAnnotation(rIdStr) },
    metadata: { sequenceNumber: 1 } as EventMetadata,
  };
}

const annotations = {
  highlights: [],
  references: [],
  assessments: [],
  comments: [],
  tags: [],
};

async function mountTwoViewers() {
  // Each list answers empty, so each holds a value and an invalidation of
  // one is one refetch of it.
  const content = inMemoryContent();
  const fetches = vi
    .spyOn(content, 'getAnnotations')
    .mockResolvedValue({ annotations: [], total: 0 });
  const wrapper = createTestXynologWrapper({ ...testTiming, content });
  renderInEnglish(
    <>
      <ResourceViewer
        translationManager={englishTranslationManager}
        session={wrapper.session}
        resource={makeResource('res-A')}
        annotations={annotations}
        onOpenResource={vi.fn()}
        onOpenPanel={vi.fn()}
      />
      <ResourceViewer
        translationManager={englishTranslationManager}
        session={wrapper.session}
        resource={makeResource('res-B')}
        annotations={annotations}
        onOpenResource={vi.fn()}
        onOpenPanel={vi.fn()}
      />
    </>,
  );
  for (const id of ['res-A', 'res-B'])
    wrapper.client.browse.annotations(makeResourceId(id)).subscribe(() => {});
  await flush();
  fetches.mockClear(); // only the event-driven refetches count
  return { ...wrapper, fetches };
}

const flush = () => act(() => new Promise<void>((r) => setTimeout(r, 0)));

describe('ResourceViewer — multi-mount invalidation is per-resource and O(1), not O(N)', () => {
  it("a mark:added for res-A costs exactly ONE invalidation — res-A's, from the sdk", async () => {
    const { eventBus, fetches } = await mountTwoViewers();

    act(() => {
      eventBus.emit('mark:added', fakeMarkAdded('res-A'));
    });

    await waitFor(() => expect(fetches).toHaveBeenCalledWith('res-A'));
    expect(fetches).not.toHaveBeenCalledWith('res-B');
    expect(fetches).toHaveBeenCalledTimes(1);
  });

  it("a mark:removed for res-B costs exactly ONE invalidation — res-B's", async () => {
    const { eventBus, fetches } = await mountTwoViewers();

    act(() => {
      eventBus.emit('mark:removed', {
        id: 'evt-2',
        type: 'mark:removed',
        resourceId: makeResourceId('res-B'),
        userId: TEST_USER,
        version: 1,
        timestamp: '2026-01-01T00:00:00Z',
        payload: { annotationId: annotationId('ann-1') },
        metadata: { sequenceNumber: 2 } as EventMetadata,
      });
    });

    await waitFor(() => expect(fetches).toHaveBeenCalledWith('res-B'));
    expect(fetches).not.toHaveBeenCalledWith('res-A');
    expect(fetches).toHaveBeenCalledTimes(1);
  });

  it('a mark:body-updated costs ZERO list invalidations — the sdk patches in place', async () => {
    const { eventBus, fetches } = await mountTwoViewers();

    act(() => {
      eventBus.emit('mark:body-updated', {
        resourceId: makeResourceId('res-A'),
        annotation: mockAnnotation('res-A'),
      } as never);
    });
    await flush();

    expect(fetches).not.toHaveBeenCalled();
  });
});
