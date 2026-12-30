/**
 * ResourceViewerPage — content loading has ONE owner, and loads only what the
 * viewer mounts.
 *
 * The page reads its content through `useResourceContent` (a text view) and
 * `useMediaUrl` (a view that loads by address). Anything else that loads
 * content on mount is a download nobody reads — a second owner, or bytes for a
 * type the viewer has no preview for. These specs mount the real page over the
 * SDK's in-memory doubles and count what reaches the content transport and the
 * gateway — the wire, not a mocked hook.
 */

import { describe, it, expect, vi, afterEach } from 'vitest';
import { act, screen, waitFor } from '@testing-library/react';
import type {
  IGatewayOperations,
  Representation,
  ResourceDescriptor,
} from '@xynolog/core';
import { XynologBrowser, createSessionSignals } from '@xynolog/sdk';
import {
  createTestSession,
  inMemoryContent,
  stubGateway,
} from '@xynolog/sdk/testing';
import { ResourceViewerPage } from '../components/ResourceViewerPage';
import { ThemeProvider } from '../../../contexts/ThemeContext';
import { renderWithProviders } from '../../../test-utils';
import type { LinkComponentProps } from '../../../contexts/RoutingContext';
import { testTiming } from '../../../__tests__/test-timing';

// jsdom doesn't implement window.matchMedia — mock it for useTheme
Object.defineProperty(window, 'matchMedia', {
  writable: true,
  value: vi.fn().mockImplementation((query: string) => ({
    matches: false,
    media: query,
    onchange: null,
    addListener: vi.fn(),
    removeListener: vi.fn(),
    addEventListener: vi.fn(),
    removeEventListener: vi.fn(),
    dispatchEvent: vi.fn(),
  })),
});

// Shared, assertable spies: a per-call `vi.fn()` would be unobservable.
const announcements = vi.hoisted(() => ({
  announceResourceLoading: vi.fn(),
  announceResourceLoaded: vi.fn(),
}));

// Every content the viewer was rendered with, in order.
const viewerRenders = vi.hoisted(() => [] as Array<string | undefined>);

// The viewer is stood in so the content it is HANDED is observable without
// mounting CodeMirror or PDF.js; everything that loads content stays real.
vi.mock('@xynolog/react-ui', async () => {
  const actual = await vi.importActual('@xynolog/react-ui');
  return {
    ...actual,
    ResourceViewer: ({
      resource,
    }: {
      resource: { content: string | undefined };
    }) => {
      viewerRenders.push(resource.content);
      return <div data-testid="resource-viewer">{resource.content}</div>;
    },
    Toolbar: () => <div data-testid="toolbar">Toolbar</div>,
    useResourceLoadingAnnouncements: () => announcements,
  };
});

vi.mock('../../../contexts/ResourceAnnotationsContext', () => ({
  useResourceAnnotations: () => ({
    clearSparkle: vi.fn(),
    sparkleAnnotationIds: new Set<string>(),
    triggerSparkleAnimation: vi.fn(),
  }),
}));

const cleanups: Array<() => Promise<void>> = [];
afterEach(async () => {
  for (const cleanup of cleanups.splice(0)) await cleanup();
  announcements.announceResourceLoading.mockClear();
  announcements.announceResourceLoaded.mockClear();
  viewerRenders.length = 0;
});

/** The checksum of a file that nobody is to read. */
const UNREAD = 'c0ffee';

/** What a display was made from, which is listed before it. */
const SOURCE: Representation = {
  '@type': 'schema:MediaObject',
  mediaType: 'text/markdown',
  byteSize: 8,
  rel: 'source',
  checksum: 'facade',
};

/** The address the gateway double gives a file. */
const addressOf = (id: string, checksum: string) =>
  `https://kb.test/api/resources/${id}?checksum=${checksum}&token=tok-1`;

/**
 * Mount the page for a resource whose bytes are really stored in the content
 * double, and which is described as having the file `stated`, else as having
 * those bytes as its display: a display, after the source it was made from, or a
 * source alone. Returns that file's checksum; the counters:
 * representation fetches (`getBinary`), addresses asked for (`getMediaUrl`)
 * and arrival reports (`resourceViewed`); and `replaceContent`, which gives the
 * page the same resource with a file of another checksum.
 */
async function mountPageFor(
  mediaType: string,
  bytes: string,
  stated?: Pick<Representation, 'rel' | 'checksum'>,
  read: 'read' | 'refused' = 'read',
) {
  const content = inMemoryContent();
  const { resourceId } = await content.putBinary({
    name: 'Fixture',
    file: new File([bytes], 'fixture', { type: mediaType }),
    format: mediaType,
    storageUri: 'file://fixture',
  });
  const [held] = content.representations(resourceId);
  const { rel, checksum: shown } = stated ?? held!;
  const getBinary = vi.spyOn(content, 'getBinary');
  const getMediaUrl = vi.fn<IGatewayOperations['getMediaUrl']>(
    async (id, checksum) => ({
      url: addressOf(id, checksum),
      expiresInSeconds: 3600,
    }),
  );
  if (read === 'refused') {
    getBinary.mockRejectedValue(new Error('refused'));
    getMediaUrl.mockRejectedValue(new Error('refused'));
  }

  const { session, client, storage } = createTestSession({
    ...testTiming,
    gateway: { ...stubGateway(), getMediaUrl },
    content,
  });
  const resourceViewed = vi.spyOn(client.browse, 'resourceViewed');
  const browser = new XynologBrowser({
    storage,
    sessionFactory: () => session,
    clientTiming: testTiming.timing,
    transportTiming: testTiming.transportTiming,
  });
  browser.activeSession$.next(session);
  browser.activeSignals$.next(createSessionSignals());
  cleanups.push(async () => {
    await browser.dispose();
    client.dispose();
  });

  const described = (checksum: string): ResourceDescriptor => {
    const file: Representation = {
      '@type': 'schema:MediaObject',
      mediaType,
      byteSize: bytes.length,
      rel,
      checksum,
    };
    return {
      '@context': 'https://www.w3.org/ns/anno.jsonld',
      '@id': resourceId,
      '@type': 'schema:DigitalDocument',
      name: 'Fixture',
      archived: false,
      representations: rel === 'display' ? [SOURCE, file] : [file],
    };
  };

  const page = (checksum: string) => (
    <ThemeProvider>
      <ResourceViewerPage
        resource={described(checksum)}
        rUri={resourceId}
        locale="en"
        Link={({ href, children }: LinkComponentProps) => (
          <a href={href}>{children}</a>
        )}
        routes={{
          resourceDetail: (id: string) => `/know/resource/${id}`,
          knowledge: () => '/know',
        }}
        ToolbarPanels={() => null}
        refetchDocument={vi.fn().mockResolvedValue(undefined)}
        streamStatus="open"
      />
    </ThemeProvider>
  );
  const { rerender } = renderWithProviders(page(shown), { browser });
  const replaceContent = (checksum: string) => rerender(page(checksum));

  return {
    resourceId,
    checksum: shown!,
    getBinary,
    getMediaUrl,
    resourceViewed,
    replaceContent,
  };
}

/** Let every already-started fetch settle, so a late duplicate is counted. */
const settle = () =>
  act(() => new Promise<void>((resolve) => setTimeout(resolve, 0)));

const viewerContent = () => screen.getByTestId('resource-viewer').textContent;

describe('ResourceViewerPage — one owner of content loading', () => {
  it.each([
    ['a PDF', 'application/pdf'],
    ['a GIF', 'image/gif'],
    ['an SVG, though it is XML', 'image/svg+xml'],
    ['a film', 'video/mp4'],
    ['a sound recording', 'audio/mpeg'],
  ])(
    '%s is never fetched as a representation: its bytes travel by its address',
    async (_what, mediaType) => {
      const { resourceId, checksum, getBinary, getMediaUrl } =
        await mountPageFor(mediaType, 'fixture bytes');

      await waitFor(() =>
        expect(viewerContent()).toBe(addressOf(resourceId, checksum)),
      );
      await settle();

      expect(getBinary).toHaveBeenCalledTimes(0);
      expect(getMediaUrl.mock.calls).toEqual([[resourceId, checksum]]);
    },
  );

  it('a text resource is fetched exactly once, and asks for no address', async () => {
    const { resourceId, checksum, getBinary, getMediaUrl } = await mountPageFor(
      'text/plain',
      'hello',
    );

    await waitFor(() => expect(viewerContent()).toBe('hello'));
    await settle();

    expect(getBinary.mock.calls).toEqual([[resourceId, { checksum }]]);
    expect(getMediaUrl).toHaveBeenCalledTimes(0);
  });
});

// The viewer mounts its no-preview fallback for every `render: 'none'` type and
// for a registry miss, and that fallback reads no content: its download link
// asks for its own address. So the page has nothing to load for any of these.
describe('ResourceViewerPage — a type with no preview loads nothing', () => {
  it.each([
    ['application/zip', 'an archive'],
    ['text/csv', 'decodable text the viewer does not render'],
    ['text/x-custom', 'a registry miss'],
  ])('%s (%s): no representation fetch, no address', async (mediaType) => {
    const { getBinary, getMediaUrl } = await mountPageFor(
      mediaType,
      'fixture bytes',
    );

    await screen.findByTestId('resource-viewer');
    await settle();

    expect(getBinary).toHaveBeenCalledTimes(0);
    expect(getMediaUrl).toHaveBeenCalledTimes(0);
    expect(viewerContent()).toBe('');
  });

  it.each(['text/plain', 'image/png', 'application/pdf'])(
    'a resource with no display, whose source is %s: no representation fetch, no address',
    async (mediaType) => {
      const { getBinary, getMediaUrl } = await mountPageFor(
        mediaType,
        'fixture bytes',
        { rel: 'source', checksum: UNREAD },
      );

      await screen.findByTestId('resource-viewer');
      await settle();

      expect(getBinary).toHaveBeenCalledTimes(0);
      expect(getMediaUrl).toHaveBeenCalledTimes(0);
      expect(viewerContent()).toBe('');
    },
  );

  // Nothing to wait for is not the same as never loaded: the fallback is on
  // screen at once, so the arrival is announced and reported like any other.
  it('still counts as loaded: announced, and reported viewed once', async () => {
    const { resourceId, resourceViewed } = await mountPageFor(
      'application/zip',
      'fixture bytes',
    );

    await screen.findByTestId('resource-viewer');
    await settle();

    expect(announcements.announceResourceLoaded).toHaveBeenCalledWith(
      'Fixture',
    );
    expect(resourceViewed).toHaveBeenCalledTimes(1);
    expect(resourceViewed).toHaveBeenCalledWith(resourceId);
  });
});

// Loaded is a fact of the source, never inferred from a non-empty string: a
// zero-byte document that has been fetched is on screen like any other.
describe('ResourceViewerPage — an empty document is a loaded document', () => {
  it('a zero-byte text resource is announced, and reported viewed once', async () => {
    const { resourceId, getBinary, resourceViewed } = await mountPageFor(
      'text/plain',
      '',
    );

    await waitFor(() => expect(resourceViewed).toHaveBeenCalledTimes(1));
    await settle();

    expect(resourceViewed).toHaveBeenCalledTimes(1);
    expect(resourceViewed).toHaveBeenCalledWith(resourceId);
    expect(announcements.announceResourceLoaded).toHaveBeenCalledWith(
      'Fixture',
    );
    expect(getBinary).toHaveBeenCalledTimes(1);
    expect(new Set(viewerRenders)).toEqual(new Set(['']));
  });
});

// The viewer shows an empty text, and says of `undefined` that there is no
// preview. So what could not be had is never handed over as an empty string.
describe('ResourceViewerPage: content that could not be had is none, and not an empty document', () => {
  it.each(['image/png', 'application/pdf', 'audio/mpeg', 'video/mp4'])(
    '%s whose address could not be had',
    async (mediaType) => {
      const { getMediaUrl, resourceViewed } = await mountPageFor(
        mediaType,
        'fixture bytes',
        { rel: 'display', checksum: UNREAD },
        'refused',
      );

      await screen.findByTestId('resource-viewer');
      await settle();

      expect(new Set(viewerRenders)).toEqual(new Set([undefined]));
      expect(getMediaUrl).toHaveBeenCalled();
      expect(resourceViewed).not.toHaveBeenCalled();
      expect(announcements.announceResourceLoaded).not.toHaveBeenCalled();
    },
  );

  it('a text that could not be read', async () => {
    const { resourceViewed } = await mountPageFor(
      'text/plain',
      'hello',
      { rel: 'display', checksum: UNREAD },
      'refused',
    );

    await screen.findByTestId('resource-viewer');
    await settle();

    expect(new Set(viewerRenders)).toEqual(new Set([undefined]));
    expect(resourceViewed).not.toHaveBeenCalled();
    expect(announcements.announceResourceLoaded).not.toHaveBeenCalled();
  });
});

// The page shows the viewer whenever nothing is loading, so a hook that says
// "not loading" on the frame before its fetch starts gets the viewer mounted
// on an empty document, torn down for the loading notice, and mounted again.
describe('ResourceViewerPage — the viewer mounts with its content, not before it', () => {
  it('a text resource never renders the viewer on an empty document first', async () => {
    await mountPageFor('text/plain', 'hello');

    await waitFor(() => expect(viewerContent()).toBe('hello'));
    await settle();

    expect(viewerRenders).not.toContain('');
  });
});

// A player keeps its place when its address is renewed, and it is the same
// player for as long as the viewer stays. So the viewer does not stay for new
// content, which would then begin at the place the old recording was left at.
describe('ResourceViewerPage: new content of a resource gets a viewer of its own', () => {
  it('takes the viewer down while the address of the new file is asked for', async () => {
    const { resourceId, checksum, replaceContent } = await mountPageFor(
      'audio/mpeg',
      'fixture bytes',
    );
    await waitFor(() =>
      expect(viewerContent()).toBe(addressOf(resourceId, checksum)),
    );
    const before = screen.getByTestId('resource-viewer');

    replaceContent('decaf');

    expect(screen.queryByTestId('resource-viewer')).not.toBeInTheDocument();
    await waitFor(() =>
      expect(viewerContent()).toBe(addressOf(resourceId, 'decaf')),
    );
    expect(screen.getByTestId('resource-viewer')).not.toBe(before);
  });
});
