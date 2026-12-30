/**
 * Content that could not be had, in BOTH resource views: a picture, a PDF or a
 * recording with no address, or a text that could not be read. The viewer is
 * given `undefined` for it, and shows what it shows for a type with no viewer:
 * the type, and the download.
 *
 * A text with nothing in it is no such thing. It is content, and is shown.
 *
 * The real viewer is mounted, with the real renderers.
 */
import { resourceId } from '@xynolog/core';
import type { IGatewayOperations } from '@xynolog/core';
import type { XynologSession } from '@xynolog/sdk';
import { createTestSession, stubGateway } from '@xynolog/sdk/testing';
import { afterEach, describe, expect, it, vi } from 'vitest';
import { act, screen } from '@testing-library/react';
import '@testing-library/jest-dom';
import { ResourceViewer } from '../ResourceViewer';
import {
  englishTranslationManager,
  renderInEnglish,
} from '../../../test-utils';
import { testTiming } from '../../../__tests__/test-timing';

const RESOURCE = resourceId('res-1');
const ADDRESS = 'http://gateway.test/api/resources/res-1?checksum=c&token=t';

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

/** A session over a gateway, and what that is asked for an address by. */
function testSession() {
  const getMediaUrl = vi
    .fn<IGatewayOperations['getMediaUrl']>()
    .mockResolvedValue({ url: ADDRESS, expiresInSeconds: 3600 });
  const { session, client } = createTestSession({
    ...testTiming,
    gateway: { ...stubGateway(), getMediaUrl },
  });
  cleanups.push(() => client.dispose());
  return { session, getMediaUrl };
}

/** The checksum of the resource's display. */
const CHECKSUM = 'a'.repeat(64);

/** The viewer of a resource. */
const viewer = (
  mediaType: string,
  content: string | undefined,
  session: XynologSession,
  annotateMode: boolean,
) => (
  <ResourceViewer
    translationManager={englishTranslationManager}
    resource={{
      '@context': 'https://www.w3.org/ns/activitystreams',
      '@id': RESOURCE,
      name: 'Fixture',
      archived: false,
      representations: [{ mediaType, checksum: CHECKSUM, rel: 'display' }],
      content,
    }}
    annotations={NO_ANNOTATIONS}
    session={session}
    annotateMode={annotateMode}
  />
);

const saysNotShown = (mediaType: string) =>
  screen.queryByText(
    (text) =>
      text === `Preview not available for ${mediaType}` ||
      text === `Annotation not supported for ${mediaType}`,
  );
const toolbar = () => document.querySelector('.xynolog-annotate-toolbar');

describe.each([false, true])('with annotating on: %s', (annotateMode) => {
  it.each([
    'image/png',
    'application/pdf',
    'audio/mpeg',
    'video/mp4',
    'text/plain',
  ])(
    '%s with no content gives way to its type and a download, with no toolbar',
    async (mediaType) => {
      const { session, getMediaUrl } = testSession();
      renderInEnglish(viewer(mediaType, undefined, session, annotateMode));
      await act(async () => {});

      expect(saysNotShown(mediaType)).toBeInTheDocument();
      expect(
        screen.getByRole('link', { name: 'Download File' }),
      ).toHaveAttribute('href', ADDRESS);
      expect(toolbar()).not.toBeInTheDocument();
      expect(getMediaUrl).toHaveBeenCalledWith(RESOURCE, CHECKSUM);
    },
  );

  // A first ask that failed is made again, and may be answered then.
  it('a picture is shown once it has an address', () => {
    const { session } = testSession();
    const { rerender } = renderInEnglish(
      viewer('image/png', undefined, session, annotateMode),
    );

    rerender(viewer('image/png', ADDRESS, session, annotateMode));

    expect(
      document.querySelector('.xynolog-svg-drawing-canvas__image'),
    ).toHaveAttribute('src', ADDRESS);
    expect(toolbar()).toBeInTheDocument();
    expect(saysNotShown('image/png')).not.toBeInTheDocument();
  });

  it('a text with nothing in it is shown', () => {
    const { session } = testSession();
    renderInEnglish(viewer('text/plain', '', session, annotateMode));

    expect(
      document.querySelector('[data-mime-type="text"]'),
    ).toBeInTheDocument();
    expect(toolbar()).toBeInTheDocument();
    expect(saysNotShown('text/plain')).not.toBeInTheDocument();
  });
});
