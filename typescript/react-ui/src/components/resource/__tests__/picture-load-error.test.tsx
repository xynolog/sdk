/**
 * A picture that does not load, in BOTH resource views.
 *
 * The registry says which viewer a type gets, not that every browser decodes
 * every file of it: Chrome shows no TIFF, and a damaged file may decode
 * nowhere. The view then shows what it shows for a type with no viewer: the
 * type, and the download.
 *
 * The real canvas is mounted. jsdom loads no picture, so each test fires the
 * event a browser would.
 */
import { resourceId } from '@xynolog/core';
import type { IGatewayOperations } from '@xynolog/core';
import type { XynologSession } from '@xynolog/sdk';
import { createTestSession, stubGateway } from '@xynolog/sdk/testing';
import { describe, it, expect, vi, afterEach } from 'vitest';
import { fireEvent, screen } from '@testing-library/react';
import '@testing-library/jest-dom';
import type { AnnotationUIState } from '../../../types/annotation-props';
import { AnnotateView } from '../AnnotateView';
import { BrowseView } from '../BrowseView';
import { ResourceViewer } from '../ResourceViewer';
import {
  englishTranslationManager,
  renderInEnglish,
} from '../../../test-utils';
import { testTiming } from '../../../__tests__/test-timing';

const RESOURCE = resourceId('res-1');
const CHECKSUM = 'c0ffee';
const address = (token: string) =>
  `http://gateway.test/api/resources/res-1?checksum=${CHECKSUM}&token=${token}`;
/** The picture's address, the one it is renewed to, and the one its download is given. */
const FIRST = address('one');
const RENEWED = address('two');
const DOWNLOAD = address('download');

const NO_ANNOTATIONS = {
  highlights: [],
  references: [],
  assessments: [],
  comments: [],
  tags: [],
};
const UI_STATE: AnnotationUIState = {
  selectedMotivation: 'highlighting',
  selectedClick: 'detail',
  selectedShape: 'rectangle',
  hoveredAnnotationId: null,
  scrollToAnnotationId: null,
};

const cleanups: Array<() => void> = [];
afterEach(() => {
  for (const cleanup of cleanups.splice(0)) cleanup();
});

/** A session whose gateway gives each file the address `DOWNLOAD`. */
function testSession(
  getMediaUrl = vi
    .fn<IGatewayOperations['getMediaUrl']>()
    .mockResolvedValue({ url: DOWNLOAD, expiresInSeconds: 3600 }),
): XynologSession {
  const { session, client } = createTestSession({
    ...testTiming,
    gateway: { ...stubGateway(), getMediaUrl },
  });
  cleanups.push(() => client.dispose());
  return session;
}

interface Shown {
  content: string;
  session: XynologSession;
  /** The host's own renderer of a picture, where it has one. */
  image?: (props: { onLoadError: () => void }) => React.ReactNode;
}

const VIEWS = [
  {
    name: 'BrowseView',
    says: 'Preview not available for image/tiff',
    view: ({ content, session, image }: Shown) => (
      <BrowseView
        translationManager={englishTranslationManager}
        content={content}
        mimeType="image/tiff"
        checksum={CHECKSUM}
        resourceUri={RESOURCE}
        annotations={NO_ANNOTATIONS}
        annotateMode={false}
        session={session}
        {...(image && { renderers: { image } })}
      />
    ),
  },
  {
    name: 'AnnotateView',
    says: 'Annotation not supported for image/tiff',
    view: ({ content, session, image }: Shown) => (
      <AnnotateView
        translationManager={englishTranslationManager}
        content={content}
        mimeType="image/tiff"
        checksum={CHECKSUM}
        resourceUri={RESOURCE}
        annotations={NO_ANNOTATIONS}
        uiState={UI_STATE}
        annotateMode
        session={session}
        {...(image && { renderers: { image } })}
      />
    ),
  },
];

const picture = () =>
  document.querySelector('.xynolog-svg-drawing-canvas__image');
const toolbar = () => document.querySelector('.xynolog-annotate-toolbar');

describe.each(VIEWS)(
  '$name — a picture that does not load',
  ({ says, view }) => {
    it('gives way to its type and its download, with no toolbar', async () => {
      const session = testSession();
      renderInEnglish(view({ content: FIRST, session }));
      expect(toolbar()).toBeInTheDocument();

      fireEvent.error(picture()!);

      expect(screen.getByText(says)).toBeInTheDocument();
      expect(
        await screen.findByRole('link', { name: 'Download File' }),
      ).toHaveAttribute('href', DOWNLOAD);
      expect(picture()).not.toBeInTheDocument();
      expect(toolbar()).not.toBeInTheDocument();
    });

    // An address that has ended fails a load as surely as a type the browser
    // does not decode, and nothing says which it was. So the next is tried.
    it('is tried again when its address is renewed', () => {
      const session = testSession();
      const { rerender } = renderInEnglish(view({ content: FIRST, session }));
      fireEvent.error(picture()!);
      expect(screen.getByText(says)).toBeInTheDocument();

      rerender(view({ content: RENEWED, session }));

      expect(picture()).toHaveAttribute('src', RENEWED);
      expect(toolbar()).toBeInTheDocument();
      expect(screen.queryByText(says)).not.toBeInTheDocument();
    });

    it('is a failure only once the browser says so', () => {
      const session = testSession();
      renderInEnglish(view({ content: FIRST, session }));

      expect(screen.queryByText(says)).not.toBeInTheDocument();
      fireEvent.load(picture()!);
      expect(screen.queryByText(says)).not.toBeInTheDocument();
      expect(picture()).toBeInTheDocument();
    });

    it("is said by a host's own renderer in the same way", async () => {
      const session = testSession();
      renderInEnglish(
        view({
          content: FIRST,
          session,
          image: ({ onLoadError }) => (
            <button onClick={onLoadError}>cannot show it</button>
          ),
        }),
      );

      fireEvent.click(screen.getByText('cannot show it'));

      expect(screen.getByText(says)).toBeInTheDocument();
      expect(
        await screen.findByRole('link', { name: 'Download File' }),
      ).toBeInTheDocument();
    });
  },
);

// The viewer reads the checksum from its resource's display, whichever view it mounts.
it.each([false, true])(
  'the viewer offers the download of the display, with annotating on: %s',
  async (annotateMode) => {
    const getMediaUrl = vi
      .fn<IGatewayOperations['getMediaUrl']>()
      .mockResolvedValue({ url: DOWNLOAD, expiresInSeconds: 3600 });
    renderInEnglish(
      <ResourceViewer
        translationManager={englishTranslationManager}
        resource={{
          '@context': 'https://www.w3.org/ns/activitystreams',
          '@id': RESOURCE,
          name: 'A picture',
          archived: false,
          representations: [
            { mediaType: 'image/tiff', rel: 'source', checksum: 'decaf' },
            { mediaType: 'image/tiff', rel: 'display', checksum: CHECKSUM },
          ],
          content: FIRST,
        }}
        annotations={NO_ANNOTATIONS}
        session={testSession(getMediaUrl)}
        annotateMode={annotateMode}
      />,
    );
    fireEvent.error(picture()!);

    expect(
      await screen.findByRole('link', { name: 'Download File' }),
    ).toHaveAttribute('href', DOWNLOAD);
    expect(getMediaUrl.mock.calls).toEqual([[RESOURCE, CHECKSUM]]);
  },
);
