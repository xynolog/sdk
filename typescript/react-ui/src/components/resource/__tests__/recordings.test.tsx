/**
 * A recording in the resource views: it opens in its player, whatever mode the
 * last resource was left in, and one that does not play gives way to its type
 * and its download.
 *
 * The registry says which viewer a type gets, not that every browser plays
 * every file of it: Chrome plays no QuickTime, and a type names no codec. The
 * real player is mounted. jsdom plays nothing, so a test fires the event a
 * browser would.
 */
import { MEDIA_TYPES, annotationId, resourceId } from '@xynolog/core';
import type { Annotation, ResourceDescriptor } from '@xynolog/core';
import type { XynologSession } from '@xynolog/sdk';
import { createTestSession, stubGateway } from '@xynolog/sdk/testing';
import { describe, it, expect, vi, afterEach } from 'vitest';
import { act, fireEvent, screen } from '@testing-library/react';
import '@testing-library/jest-dom';
import { ResourceViewer } from '../ResourceViewer';
import {
  englishTranslationManager,
  renderInEnglish,
} from '../../../test-utils';
import { testTiming } from '../../../__tests__/test-timing';

const RECORDINGS = Object.entries(MEDIA_TYPES)
  .filter(([, { render }]) => render === 'audio' || render === 'video')
  .map(([mediaType, { render }]) => ({ mediaType, render }));

const NO_ANNOTATIONS = {
  highlights: [],
  references: [],
  assessments: [],
  comments: [],
  tags: [],
};

const cleanups: Array<() => void> = [];
afterEach(() => {
  for (const cleanup of cleanups.splice(0)) cleanup();
});

const CHECKSUM = 'c0ffee';
const address = (id: string, token: string) =>
  `http://gateway.test/api/resources/${id}?checksum=${CHECKSUM}&token=${token}`;
/** The address a recording's download is given. */
const DOWNLOAD = address('res-1', 'download');

/** A session whose gateway gives each file the address `DOWNLOAD`. */
function testSession(): XynologSession {
  const { session, client } = createTestSession({
    ...testTiming,
    gateway: {
      ...stubGateway(),
      getMediaUrl: vi
        .fn()
        .mockResolvedValue({ url: DOWNLOAD, expiresInSeconds: 3600 }),
    },
  });
  cleanups.push(() => client.dispose());
  return session;
}

const recording = (id: string, mediaType: string, token: string) =>
  ({
    '@context': 'https://www.w3.org/ns/activitystreams',
    '@id': resourceId(id),
    name: 'A recording',
    created: '2024-01-01T00:00:00Z',
    entityTypes: [],
    archived: false,
    representations: [
      { mediaType, byteSize: 100, rel: 'display', checksum: CHECKSUM },
    ],
    content: address(id, token),
  }) as ResourceDescriptor & { content: string };

type ViewerProps = React.ComponentProps<typeof ResourceViewer>;

const viewer = (
  resource: ViewerProps['resource'],
  session: XynologSession,
  more: Partial<
    Pick<
      ViewerProps,
      | 'annotations'
      | 'annotateMode'
      | 'onAnnotateModeChange'
      | 'annotateRenderers'
      | 'clickAction'
    >
  > = {},
) => (
  <ResourceViewer
    translationManager={englishTranslationManager}
    resource={resource}
    annotations={NO_ANNOTATIONS}
    session={session}
    {...more}
  />
);

const player = () =>
  document.querySelector<HTMLMediaElement>('.xynolog-media-player');
const modeSwitch = () => screen.queryByRole('button', { name: /mode/i });

it('are thirteen types, seven of audio and six of video', () => {
  expect(RECORDINGS.filter(({ render }) => render === 'audio')).toHaveLength(7);
  expect(RECORDINGS.filter(({ render }) => render === 'video')).toHaveLength(6);
});

describe.each(RECORDINGS)(
  'a recording — $mediaType',
  ({ mediaType, render }) => {
    it.each([false, true])(
      'opens in its player, with annotating left on: %s',
      (annotateMode) => {
        const resource = recording('res-1', mediaType, 'one');
        renderInEnglish(viewer(resource, testSession(), { annotateMode }));

        expect(player()?.tagName.toLowerCase()).toBe(render);
        expect(player()).toHaveAttribute('src', resource.content);
      },
    );

    it('that does not play gives way to its type and its download', async () => {
      const session = testSession();
      renderInEnglish(viewer(recording('res-1', mediaType, 'one'), session));

      fireEvent.error(player()!);

      expect(
        screen.getByText(`Preview not available for ${mediaType}`),
      ).toBeInTheDocument();
      expect(
        await screen.findByRole('link', { name: 'Download File' }),
      ).toHaveAttribute('href', DOWNLOAD);
      expect(player()).not.toBeInTheDocument();
    });
  },
);

describe('a recording in the viewer', () => {
  it('keeps its player when its address is renewed', () => {
    const session = testSession();
    const { rerender } = renderInEnglish(
      viewer(recording('res-1', 'video/mp4', 'one'), session),
    );
    const before = player();

    rerender(viewer(recording('res-1', 'video/mp4', 'two'), session));

    expect(player()).toBe(before);
    expect(player()?.getAttribute('src')).toMatch(/token=two$/);
  });

  // A player keeps its place across a new address, and the place is its own
  // recording's: the next one opened begins at its start.
  it('gives the next recording a player of its own', () => {
    const session = testSession();
    const { rerender } = renderInEnglish(
      viewer(recording('res-1', 'video/mp4', 'one'), session),
    );
    const before = player();

    rerender(viewer(recording('res-2', 'video/mp4', 'one'), session));

    expect(player()).not.toBe(before);
    expect(player()?.getAttribute('src')).toMatch(/res-2/);
  });
});

describe('a type that nothing here marks', () => {
  const text = recording('res-1', 'text/plain', 'one');
  const film = recording('res-1', 'video/mp4', 'one');

  it('has no switch between reading and annotating, where text has', () => {
    const { unmount } = renderInEnglish(viewer(text, testSession()));
    expect(modeSwitch()).toBeInTheDocument();
    unmount();

    renderInEnglish(viewer(film, testSession()));
    expect(modeSwitch()).not.toBeInTheDocument();
  });

  // Deleting by a click is for the view that annotates. A click of an
  // annotation in the panel reaches the viewer whichever view it shows.
  it('is read, so a click deletes nothing, though annotating was left on', async () => {
    const session = testSession();
    const highlight: Annotation = {
      '@context': 'http://www.w3.org/ns/anno.jsonld',
      type: 'Annotation',
      id: annotationId('ann-1'),
      motivation: 'highlighting',
      created: '2026-01-01T00:00:00.000Z',
      target: { source: resourceId('res-1') },
    };
    const annotated = (resource: ViewerProps['resource']) =>
      viewer(resource, session, {
        annotateMode: true,
        clickAction: 'deleting',
        annotations: { ...NO_ANNOTATIONS, highlights: [highlight] },
      });
    const asks = () => screen.queryByText('Delete Annotation');
    const click = () =>
      act(async () => session.client.browse.click(highlight.id));

    const { rerender } = renderInEnglish(annotated(film));
    await click();
    expect(asks()).not.toBeInTheDocument();

    rerender(annotated(text));
    await click();
    expect(asks()).toBeInTheDocument();
  });

  it('leaves the mode as it was for the next resource', () => {
    const onAnnotateModeChange = vi.fn();
    renderInEnglish(
      viewer(film, testSession(), { annotateMode: true, onAnnotateModeChange }),
    );
    expect(player()).toBeInTheDocument();
    expect(onAnnotateModeChange).not.toHaveBeenCalled();
  });

  it('is annotated by a host that gives a renderer to mark it with', () => {
    renderInEnglish(
      viewer(film, testSession(), {
        annotateMode: true,
        annotateRenderers: { video: () => <p>a timeline to mark</p> },
      }),
    );

    expect(screen.getByText('a timeline to mark')).toBeInTheDocument();
    expect(player()).not.toBeInTheDocument();
    expect(modeSwitch()).toBeInTheDocument();
  });
});
