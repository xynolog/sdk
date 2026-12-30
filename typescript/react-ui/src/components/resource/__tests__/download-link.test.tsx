/**
 * The "Download File" affordance on the unsupported-media fallback, in BOTH
 * resource views.
 *
 * A plain `<a download href>` sends no Authorization header, so its href is
 * the address the client makes, which opens the one file by itself. While
 * there is none, the link is a disabled button.
 */
import { resourceId, EventBus } from '@xynolog/core';
import { describe, it, expect, vi } from 'vitest';
import { act, render, screen } from '@testing-library/react';
import '@testing-library/jest-dom';
import type { AuthNamespace, XynologSession } from '@xynolog/sdk';
import type { AnnotationUIState } from '../../../types/annotation-props';
import { AnnotateView } from '../AnnotateView';
import { BrowseView } from '../BrowseView';
import { englishTranslationManager } from '../../../test-utils';

vi.mock('../../annotation/AnnotateToolbar', () => ({
  AnnotateToolbar: () => null,
}));
vi.mock('../../CodeMirrorRenderer', () => ({ CodeMirrorRenderer: () => null }));
vi.mock('../../image-annotation/SvgDrawingCanvas', () => ({
  SvgDrawingCanvas: () => null,
}));
vi.mock('react-markdown', () => ({
  default: ({ children }: { children: string }) => <div>{children}</div>,
}));
vi.mock('remark-gfm', () => ({ default: () => ({}) }));

const UNSUPPORTED = 'application/octet-stream';
const CHECKSUM = 'c0ffee';
const ADDRESS =
  'http://gateway.test:4000/api/resources/res-1?checksum=c0ffee&token=tok-abc';

const emptyAnnotations = {
  highlights: [],
  references: [],
  assessments: [],
  comments: [],
  tags: [],
};
const uiState: AnnotationUIState = {
  selectedMotivation: null,
  selectedClick: 'detail',
  selectedShape: 'rectangle',
  hoveredAnnotationId: null,
  scrollToAnnotationId: null,
};

/** A session whose client is asked for an address by `mediaUrl`. */
function sessionAsking(mediaUrl: AuthNamespace['mediaUrl']): XynologSession {
  return fakeSession({ auth: { mediaUrl } });
}

/** An ask that is answered with the file's address. */
const answered = () =>
  vi
    .fn<AuthNamespace['mediaUrl']>()
    .mockResolvedValue({ url: ADDRESS, expiresInSeconds: 3600 });

/**
 * A transport-only client: `XynologClient.auth` is `AuthNamespace | undefined`,
 * and a host wiring a bare transport (no `IGatewayOperations`) has no `auth`.
 */
function sessionWithoutAuth(): XynologSession {
  return fakeSession({});
}

function fakeSession(clientExtras: Record<string, unknown>): XynologSession {
  return {
    client: {
      bus: new EventBus(),
      mark: { request: vi.fn() },
      browse: { click: vi.fn() },
      beckon: { hover: vi.fn() },
      ...clientExtras,
    },
  } as unknown as XynologSession;
}

const annotateProps = (
  session: XynologSession,
  checksum: string | undefined,
) => ({
  content: '',
  mimeType: UNSUPPORTED,
  checksum,
  resourceUri: resourceId('res-1'),
  annotations: emptyAnnotations,
  uiState,
  annotateMode: false,
  session,
});

const browseProps = (
  session: XynologSession,
  checksum: string | undefined,
) => ({
  content: '',
  mimeType: UNSUPPORTED,
  checksum,
  resourceUri: resourceId('res-1'),
  annotations: emptyAnnotations,
  annotateMode: false,
  session,
});

const VIEWS = [
  {
    name: 'AnnotateView',
    render: (s: XynologSession, checksum: string | undefined) =>
      render(
        <AnnotateView
          translationManager={englishTranslationManager}
          {...annotateProps(s, checksum)}
        />,
      ),
  },
  {
    name: 'BrowseView',
    render: (s: XynologSession, checksum: string | undefined) =>
      render(
        <BrowseView
          translationManager={englishTranslationManager}
          {...browseProps(s, checksum)}
        />,
      ),
  },
] as const;

describe.each(VIEWS)(
  '$name — unsupported-media download link',
  ({ render: renderView }) => {
    it('points at the address the client makes for the file of the checksum', async () => {
      const mediaUrl = answered();
      renderView(sessionAsking(mediaUrl), CHECKSUM);

      const link = await screen.findByRole('link', { name: 'Download File' });
      expect(link).toHaveAttribute('href', ADDRESS);
      expect(link).toHaveAttribute('download');
      expect(mediaUrl.mock.calls).toEqual([['res-1', CHECKSUM]]);
    });

    it('is a disabled button while the address is asked for', () => {
      renderView(
        sessionAsking(vi.fn(() => new Promise<never>(() => {}))),
        CHECKSUM,
      );

      expect(
        screen.getByRole('button', { name: 'Download File' }),
      ).toBeDisabled();
      expect(
        screen.queryByRole('link', { name: 'Download File' }),
      ).not.toBeInTheDocument();
    });

    it('stays a disabled button when the client has no auth namespace', () => {
      renderView(sessionWithoutAuth(), CHECKSUM);

      expect(
        screen.getByRole('button', { name: 'Download File' }),
      ).toBeDisabled();
    });

    it('stays a disabled button for a resource with no display, and asks nothing', async () => {
      const mediaUrl = answered();
      renderView(sessionAsking(mediaUrl), undefined);
      await act(async () => {});

      expect(
        screen.getByRole('button', { name: 'Download File' }),
      ).toBeDisabled();
      expect(mediaUrl).not.toHaveBeenCalled();
    });
  },
);
