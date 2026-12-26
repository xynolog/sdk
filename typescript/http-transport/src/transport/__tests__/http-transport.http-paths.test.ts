/**
 * HttpTransport / HttpContentTransport — HTTP wire-shape tests.
 *
 * Pins the URL paths, methods, headers, and multipart shape that the
 * gateway's routes expect. Mocks `ky` at the module boundary; no
 * XynologClient involvement.
 *
 * Covers:
 *   - Auth / status / health endpoints
 *   - Binary content (`HttpContentTransport.getBinary` + stream)
 *   - A resource's description, its annotations and its anchored text
 *     (`HttpContentTransport.getResourceGraph`, `getAnnotations`, `getAnchoredText`)
 *   - A conversation and a run over it (`HttpContentTransport.getConversation`,
 *     `getConversationRun`)
 *   - Multipart upload (`HttpContentTransport.putBinary`)
 *   - `HttpTransport.subscribeToResource` ref-counting (mocks the
 *     local `actor-state-unit` module to assert add/removeChannels)
 *   - `token$` lifecycle
 */

import { describe, test, expect, beforeEach, vi } from 'vitest';
import type { KyInstance } from 'ky';
import {
  AccessToken,
  BRIDGED_CHANNELS,
  annotationId,
  baseUrl,
  conversationId,
  resourceId,
  runId,
  DEFAULT_TRANSPORT_TIMING,
  type GetBinaryOptions,
} from '@xynolog/core';

vi.mock('ky', () => ({
  default: {
    create: vi.fn(),
  },
}));

// Mock the local actor-state-unit so subscribeToResource ref-counting can be
// asserted via spies without spinning up a real SSE connection. `pushEvent`
// injects a wire event into the CURRENT actor's stream() fan-out (the bridge
// single-delivery test drives it).
const actorHarness = {
  addChannels: vi.fn(),
  removeChannels: vi.fn(),
  start: vi.fn(),
  stop: vi.fn(),
  dispose: vi.fn(),
  pushEvent: (
    channel: string,
    payload: Record<string, unknown>,
    correlationId?: string,
  ): void => {
    throw new Error(
      `no actor constructed yet (pushing ${channel} ${JSON.stringify(payload)}${correlationId ? ` cid=${correlationId}` : ''})`,
    );
  },
};

vi.mock('../actor-state-unit', async (importOriginal) => {
  const actual = await importOriginal<typeof import('../actor-state-unit')>();
  const { BehaviorSubject, Subject } = await import('rxjs');
  const { filter, map } = await import('rxjs/operators');
  return {
    ...actual,
    createActorStateUnit: () => {
      const events$ = new Subject<{
        channel: string;
        payload: Record<string, unknown>;
        correlationId?: string;
      }>();
      actorHarness.pushEvent = (channel, payload, correlationId) =>
        events$.next({ channel, payload, correlationId });
      return {
        stream: <T>(channel: string) =>
          events$.pipe(
            filter((e) => e.channel === channel),
            map((e) => e.payload as T),
          ),
        // The bridge reads FRAMES: the transport forwards the envelope
        // into the client bus, so a double that only answered `stream` would
        // let a key-dropping bridge pass.
        frames: <T>(channel: string) =>
          events$.pipe(
            filter((e) => e.channel === channel),
            map((e) => ({
              correlationId: e.correlationId,
              payload: e.payload as T,
            })),
          ),
        emit: vi.fn(),
        state$: new BehaviorSubject<string>('open').asObservable(),
        // Required by ActorStateUnit, where a refused connect surfaces; the
        // transport bridges it into its own errors$ at construction.
        errors$: new Subject<unknown>().asObservable(),
        addChannels: actorHarness.addChannels,
        removeChannels: actorHarness.removeChannels,
        start: actorHarness.start,
        stop: actorHarness.stop,
        dispose: actorHarness.dispose,
      };
    },
  };
});

import ky from 'ky';
import { HttpTransport } from '../http-transport';
import { APIError } from '../api-error';
import { HttpContentTransport } from '../http-content-transport';

const testBaseUrl = baseUrl('http://localhost:4000');
const testResourceId = resourceId('test-resource-id');

describe('HttpTransport — HTTP wire shape', () => {
  let transport: HttpTransport;
  let content: HttpContentTransport;
  let mockKy: KyInstance;

  beforeEach(() => {
    mockKy = {
      get: vi.fn(),
      post: vi.fn(),
      patch: vi.fn(),
      put: vi.fn(),
      delete: vi.fn(),
    } as unknown as KyInstance;
    vi.mocked(ky.create).mockReturnValue(mockKy);
    actorHarness.addChannels.mockClear();
    actorHarness.removeChannels.mockClear();
    actorHarness.dispose.mockClear();
    transport = new HttpTransport({
      baseUrl: testBaseUrl,
      channels: BRIDGED_CHANNELS,
      timing: { ...DEFAULT_TRANSPORT_TIMING, httpRequestTimeoutMs: 10000 },
    });
    content = new HttpContentTransport(transport);
  });

  describe('The deadline on a request', () => {
    test('is the one every SDK keeps, when the caller states none', () => {
      vi.mocked(ky.create).mockClear();
      new HttpTransport({
        baseUrl: testBaseUrl,
        channels: BRIDGED_CHANNELS,
        timing: DEFAULT_TRANSPORT_TIMING,
      });
      expect(vi.mocked(ky.create).mock.calls[0]?.[0]).toMatchObject({
        timeout: DEFAULT_TRANSPORT_TIMING.httpRequestTimeoutMs,
      });
    });

    test('is the one the caller states', () => {
      vi.mocked(ky.create).mockClear();
      new HttpTransport({
        baseUrl: testBaseUrl,
        channels: BRIDGED_CHANNELS,
        timing: { ...DEFAULT_TRANSPORT_TIMING, httpRequestTimeoutMs: 1234 },
      });
      expect(vi.mocked(ky.create).mock.calls[0]?.[0]).toMatchObject({
        timeout: 1234,
      });
    });
  });

  describe('Auth', () => {
    test('getCurrentUser gets /api/users/me', async () => {
      vi.mocked(mockKy.get).mockReturnValue({
        text: vi.fn().mockResolvedValue(
          JSON.stringify({
            did: 'did:web:localhost:users:u1',
            email: null,
            name: null,
            image: null,
            domain: 'localhost',
          }),
        ),
      } as never);
      await transport.getCurrentUser();
      expect(mockKy.get).toHaveBeenCalledWith(`${testBaseUrl}/api/users/me`, {
        headers: {},
      });
    });

    test('getProtectedResourceMetadata gets /.well-known/oauth-protected-resource with no token', async () => {
      vi.mocked(mockKy.get).mockReturnValue({
        text: vi.fn().mockResolvedValue(
          JSON.stringify({
            resource: testBaseUrl,
            authorization_servers: ['http://localhost:8080/realms/xynolog'],
            bearer_methods_supported: ['header'],
          }),
        ),
      } as never);
      await transport.getProtectedResourceMetadata();
      expect(mockKy.get).toHaveBeenCalledWith(
        `${testBaseUrl}/.well-known/oauth-protected-resource`,
      );
    });

    /** The gateway's answers, one for each time it is asked for a media token. */
    const mints = (...answers: { token: string; expiresInSeconds: number }[]) =>
      answers.forEach((answer) =>
        vi.mocked(mockKy.post).mockReturnValueOnce({
          text: vi.fn().mockResolvedValue(JSON.stringify(answer)),
        } as never),
      );

    test('getMediaUrl posts the resource and the checksum to /api/tokens/media', async () => {
      mints({ token: 'media-tok', expiresInSeconds: 90 });

      await transport.getMediaUrl(testResourceId, 'c0ffee');

      expect(vi.mocked(mockKy.post).mock.calls).toEqual([
        [
          `${testBaseUrl}/api/tokens/media`,
          {
            json: { resourceId: testResourceId, checksum: 'c0ffee' },
            headers: {},
          },
        ],
      ]);
    });

    test('getMediaUrl gives the address of the one file under the base URL, and how long the gateway says it is good for', async () => {
      mints({ token: 'a&b=c+d', expiresInSeconds: 90 });

      // Neither an id nor a checksum: a caller with no type checker hands over any text.
      const made = await transport.getMediaUrl(
        'what? 100% #1/x' as never,
        'sha256:a&b=c d',
      );

      expect(made).toEqual({
        url: `${testBaseUrl}/api/resources/what%3F%20100%25%20%231%2Fx?checksum=sha256%3Aa%26b%3Dc%20d&token=a%26b%3Dc%2Bd`,
        expiresInSeconds: 90,
      });
    });

    test('getMediaUrl asks the gateway each time, and gives each answer its own address', async () => {
      mints(
        { token: 'first', expiresInSeconds: 90 },
        { token: 'second', expiresInSeconds: 45 },
      );

      const made = [
        await transport.getMediaUrl(testResourceId, 'c0ffee'),
        await transport.getMediaUrl(testResourceId, 'c0ffee'),
      ];

      const address = `${testBaseUrl}/api/resources/${testResourceId}?checksum=c0ffee`;
      expect(made).toEqual([
        { url: `${address}&token=first`, expiresInSeconds: 90 },
        { url: `${address}&token=second`, expiresInSeconds: 45 },
      ]);
      expect(mockKy.post).toHaveBeenCalledTimes(2);
    });
  });

  describe('System status', () => {
    test('getStatus gets /api/status', async () => {
      vi.mocked(mockKy.get).mockReturnValue({
        text: vi.fn().mockResolvedValue(
          JSON.stringify({
            status: 'ok',
            version: '1.0.0',
            features: { semanticContent: 'enabled', collaboration: 'enabled' },
            message: 'Xynolog is running',
          }),
        ),
      } as never);
      const result = await transport.getStatus();
      expect((result as { version: string }).version).toBe('1.0.0');
      expect(mockKy.get).toHaveBeenCalledWith(`${testBaseUrl}/api/status`, {
        headers: {},
      });
    });

    test('healthCheck gets /api/health', async () => {
      vi.mocked(mockKy.get).mockReturnValue({
        text: vi.fn().mockResolvedValue(
          JSON.stringify({
            status: 'ok',
            message: 'Xynolog is running',
            version: '1.0.0',
            timestamp: '2026-10-31T00:00:00.000Z',
          }),
        ),
      } as never);
      await transport.healthCheck();
      expect(mockKy.get).toHaveBeenCalledWith(`${testBaseUrl}/api/health`, {
        headers: {},
      });
    });
  });

  describe('Binary content (HttpContentTransport.getBinary)', () => {
    test('returns buffer + content type', async () => {
      const text = 'hello';
      vi.mocked(mockKy.get).mockReturnValue({
        headers: {
          get: vi.fn((h: string) =>
            h === 'content-type' ? 'text/plain' : null,
          ),
        },
        arrayBuffer: vi
          .fn()
          .mockResolvedValue(new TextEncoder().encode(text).buffer),
      } as never);

      const result = await content.getBinary(testResourceId);
      expect(result.contentType).toBe('text/plain');
      expect(new TextDecoder().decode(result.data)).toBe(text);
    });

    test('getBinaryStream returns readable stream', async () => {
      const data = new Uint8Array([1, 2, 3]);
      const stream = new ReadableStream<Uint8Array>({
        start(controller) {
          controller.enqueue(data);
          controller.close();
        },
      });
      vi.mocked(mockKy.get).mockReturnValue({
        headers: { get: vi.fn(() => 'video/mp4') },
        body: stream,
      } as never);

      const result = await content.getBinaryStream(testResourceId);
      expect(result.contentType).toBe('video/mp4');
      const reader = result.stream.getReader();
      const { value } = await reader.read();
      expect(value).toEqual(data);
    });

    const READS: [string, (options?: GetBinaryOptions) => Promise<unknown>][] =
      [
        ['getBinary', (options) => content.getBinary(testResourceId, options)],
        [
          'getBinaryStream',
          (options) => content.getBinaryStream(testResourceId, options),
        ],
      ];
    for (const [read, reading] of READS) {
      test(`${read} asks for the display with no query, and for the representation of a checksum by it`, async () => {
        vi.mocked(mockKy.get).mockReturnValue({
          headers: { get: vi.fn(() => 'image/png') },
          body: new ReadableStream<Uint8Array>(),
          arrayBuffer: vi.fn().mockResolvedValue(new ArrayBuffer(0)),
        } as never);

        await reading();
        await reading({ auth: AccessToken('tok-123') });
        await reading({ checksum: 'c0ffee' });
        // No checksum: a caller with no type checker hands over any text.
        await reading({ checksum: 'sha256:a&b=c d', auth: AccessToken('tok') });

        const path = `${testBaseUrl}/resources/${testResourceId}`;
        expect(vi.mocked(mockKy.get).mock.calls).toEqual([
          [path, { headers: {} }],
          [path, { headers: { Authorization: 'Bearer tok-123' } }],
          [`${path}?checksum=c0ffee`, { headers: {} }],
          [
            `${path}?checksum=sha256%3Aa%26b%3Dc%20d`,
            { headers: { Authorization: 'Bearer tok' } },
          ],
        ]);
      });
    }

    test('getBinaryStream throws when body is null', async () => {
      vi.mocked(mockKy.get).mockReturnValue({
        headers: { get: vi.fn(() => 'text/plain') },
        body: null,
      } as never);
      await expect(content.getBinaryStream(testResourceId)).rejects.toThrow(
        'Response body is null',
      );
    });
  });

  describe('Resource graph (HttpContentTransport.getResourceGraph)', () => {
    const graph = {
      resource: {
        '@context': 'https://schema.org/',
        '@id': 'test-resource-id',
        name: 'A resource',
        representations: [],
      },
      annotations: [],
    };

    test('GETs /resources/:id/jsonld and returns the parsed graph', async () => {
      vi.mocked(mockKy.get).mockReturnValue({
        text: vi.fn().mockResolvedValue(JSON.stringify(graph)),
      } as never);

      const result = await content.getResourceGraph(testResourceId);
      expect(result).toEqual(graph);
      expect(mockKy.get).toHaveBeenCalledWith(
        `${testBaseUrl}/resources/${testResourceId}/jsonld`,
        { headers: {} },
      );
    });

    test('an id is one segment of the path, whatever text a caller with no type checker hands over', async () => {
      vi.mocked(mockKy.get).mockReturnValue({
        text: vi.fn().mockResolvedValue(JSON.stringify(graph)),
      } as never);

      // Not a ResourceId: its constructor refuses this. JavaScript does not ask.
      await content.getResourceGraph('what? 100% #1/x' as never);
      expect(mockKy.get).toHaveBeenCalledWith(
        `${testBaseUrl}/resources/what%3F%20100%25%20%231%2Fx/jsonld`,
        { headers: {} },
      );
    });

    test('sends the bearer auth header when a token is provided', async () => {
      vi.mocked(mockKy.get).mockReturnValue({
        text: vi.fn().mockResolvedValue(JSON.stringify(graph)),
      } as never);

      await content.getResourceGraph(testResourceId, {
        auth: 'tok-123' as never,
      });
      expect(mockKy.get).toHaveBeenCalledWith(
        `${testBaseUrl}/resources/${testResourceId}/jsonld`,
        { headers: { Authorization: 'Bearer tok-123' } },
      );
    });
  });

  describe('Annotations (HttpContentTransport.getAnnotations)', () => {
    test('GETs /resources/:id/annotations and returns the parsed answer', async () => {
      const held = { annotations: [], total: 0 };
      vi.mocked(mockKy.get).mockReturnValue({
        text: vi.fn().mockResolvedValue(JSON.stringify(held)),
      } as never);

      const result = await content.getAnnotations(testResourceId);
      expect(result).toEqual(held);
      expect(mockKy.get).toHaveBeenCalledWith(
        `${testBaseUrl}/resources/${testResourceId}/annotations`,
        { headers: {} },
      );
    });

    test('sends the bearer auth header when a token is provided', async () => {
      vi.mocked(mockKy.get).mockReturnValue({
        text: vi
          .fn()
          .mockResolvedValue(JSON.stringify({ annotations: [], total: 0 })),
      } as never);

      await content.getAnnotations(testResourceId, {
        auth: 'tok-123' as never,
      });
      expect(mockKy.get).toHaveBeenCalledWith(
        `${testBaseUrl}/resources/${testResourceId}/annotations`,
        { headers: { Authorization: 'Bearer tok-123' } },
      );
    });
  });

  describe('Anchored text (HttpContentTransport.getAnchoredText)', () => {
    test('GETs /resources/:id/anchored-text and returns the body as the answer', async () => {
      const answer = {
        kind: 'extracted',
        text: 'hello',
        items: [],
        method: 'pdf-text-layer',
      };
      vi.mocked(mockKy.get).mockReturnValue({
        text: vi.fn().mockResolvedValue(JSON.stringify(answer)),
      } as never);

      const result = await content.getAnchoredText(testResourceId);
      expect(result).toEqual(answer);
      // No deadline of its own: the transport's is the one that outlasts the
      // Archivist's wait for the Smelter.
      expect(mockKy.get).toHaveBeenCalledWith(
        `${testBaseUrl}/resources/${testResourceId}/anchored-text`,
        { headers: {} },
      );
    });

    test('an absence is the answer, and no failure', async () => {
      vi.mocked(mockKy.get).mockReturnValue({
        text: vi.fn().mockResolvedValue(JSON.stringify({ kind: 'not-yet' })),
      } as never);

      await expect(content.getAnchoredText(testResourceId)).resolves.toEqual({
        kind: 'not-yet',
      });
    });

    test('an id is one segment of the path, whatever text a caller with no type checker hands over', async () => {
      vi.mocked(mockKy.get).mockReturnValue({
        text: vi.fn().mockResolvedValue(JSON.stringify({ kind: 'unknown' })),
      } as never);

      // Not a ResourceId: its constructor refuses this. JavaScript does not ask.
      await content.getAnchoredText('what? 100% #1/x' as never);
      expect(mockKy.get).toHaveBeenCalledWith(
        `${testBaseUrl}/resources/what%3F%20100%25%20%231%2Fx/anchored-text`,
        { headers: {} },
      );
    });

    test('sends the bearer auth header when a token is provided', async () => {
      vi.mocked(mockKy.get).mockReturnValue({
        text: vi.fn().mockResolvedValue(JSON.stringify({ kind: 'unknown' })),
      } as never);

      await content.getAnchoredText(testResourceId, {
        auth: 'tok-123' as never,
      });
      expect(mockKy.get).toHaveBeenCalledWith(
        `${testBaseUrl}/resources/${testResourceId}/anchored-text`,
        { headers: { Authorization: 'Bearer tok-123' } },
      );
    });
  });

  describe('A conversation and a run over it (HttpContentTransport.getConversation, getConversationRun)', () => {
    const by = { '@type': 'Person', '@id': 'did:web:localhost:users:u1' };
    const conversation = {
      conversationId: 'c-1',
      title: 'Where does it begin?',
      turns: [
        {
          turnId: 't-1',
          message: { resourceId: 'res-1', contentChecksum: 'a'.repeat(64) },
          by,
          added: '2026-10-31T00:00:00.000Z',
        },
      ],
      runs: [],
    };
    const run = {
      conversationId: 'c-1',
      run: {
        runId: 'run-1',
        answersTurnId: 't-1',
        given: [],
        shownFromTurnId: 't-1',
        by,
        started: '2026-10-31T00:00:00.000Z',
        state: 'open',
      },
      steps: [],
    };
    const answered = (body: unknown): void => {
      vi.mocked(mockKy.get).mockReturnValue({
        text: vi.fn().mockResolvedValue(JSON.stringify(body)),
      } as never);
    };

    test('GETs /conversations/:conversationId and returns the body as the answer', async () => {
      answered(conversation);

      await expect(
        content.getConversation(conversationId('c-1')),
      ).resolves.toEqual(conversation);
      await content.getConversation(conversationId('c-1'), {
        auth: AccessToken('tok-123'),
      });
      expect(vi.mocked(mockKy.get).mock.calls).toEqual([
        [`${testBaseUrl}/conversations/c-1`, { headers: {} }],
        [
          `${testBaseUrl}/conversations/c-1`,
          { headers: { Authorization: 'Bearer tok-123' } },
        ],
      ]);
    });

    test('GETs /conversations/:conversationId/runs/:runId and returns the body as the answer', async () => {
      answered(run);

      await expect(
        content.getConversationRun(conversationId('c-1'), runId('run-1')),
      ).resolves.toEqual(run);
      await content.getConversationRun(conversationId('c-1'), runId('run-1'), {
        auth: AccessToken('tok-123'),
      });
      expect(vi.mocked(mockKy.get).mock.calls).toEqual([
        [`${testBaseUrl}/conversations/c-1/runs/run-1`, { headers: {} }],
        [
          `${testBaseUrl}/conversations/c-1/runs/run-1`,
          { headers: { Authorization: 'Bearer tok-123' } },
        ],
      ]);
    });

    test('each id is one segment of the path, whatever text a caller with no type checker hands over', async () => {
      answered(run);

      // Not ids: their constructors refuse these. JavaScript does not ask.
      await content.getConversationRun('a/{runId}' as never, '$& #1' as never);
      expect(mockKy.get).toHaveBeenCalledWith(
        `${testBaseUrl}/conversations/a%2F%7BrunId%7D/runs/%24%26%20%231`,
        { headers: {} },
      );
    });
  });

  describe('Multipart upload (HttpContentTransport.putBinary)', () => {
    // Pin the multipart wire shape that POST /resources expects. The
    // frontend compose page, the generation worker, and any future
    // server-side caller all funnel through this serializer; drift
    // here = 400s or silent field drops at the route boundary.

    // Where there is no XMLHttpRequest, an upload is sent with the
    // transport's own `fetch`, never ky: this one reads each request's form,
    // as the gateway would, and answers it.
    const posted: { request: Request; form: FormData }[] = [];
    const getPostedForm = (): FormData => {
      expect(posted).toHaveLength(1);
      return posted[0]!.form;
    };

    beforeEach(() => {
      posted.length = 0;
      transport = new HttpTransport({
        baseUrl: testBaseUrl,
        channels: BRIDGED_CHANNELS,
        timing: { ...DEFAULT_TRANSPORT_TIMING, httpRequestTimeoutMs: 10000 },
        fetch: async (input) => {
          const request = input as Request;
          posted.push({ request, form: await request.formData() });
          return Response.json({ resourceId: 'new-res-42' }, { status: 202 });
        },
      });
      content = new HttpContentTransport(transport);
    });

    test('POSTs to /resources (not /api/resources) with core fields', async () => {
      await content.putBinary({
        name: 'My Doc',
        file: new Blob(['hello']),
        format: 'text/plain',
        storageUri: 'file://docs/my-doc.txt',
      });

      expect(posted).toHaveLength(1);
      expect(posted[0]!.request.method).toBe('POST');
      expect(posted[0]!.request.url).toBe(`${testBaseUrl}/resources`);

      const form = getPostedForm();
      expect(form.get('name')).toBe('My Doc');
      expect(form.get('format')).toBe('text/plain');
      expect(form.get('storageUri')).toBe('file://docs/my-doc.txt');
      expect(form.get('file')).toBeInstanceOf(Blob);
    });

    test("a name with quotes and line breaks arrives as the runtime's own form sends it, as a field and as the file's name", async () => {
      const name = 'My "quoted"\nDoc\r';
      await content.putBinary({
        name,
        file: new Blob(['x']),
        format: 'text/plain',
        storageUri: 'file://docs/quoted.txt',
      });

      const own = new FormData();
      own.append('name', name);
      own.append('file', new File(['x'], name, { type: 'text/plain' }));
      const expected = await new Request(testBaseUrl, {
        method: 'POST',
        body: own,
      }).formData();
      const form = getPostedForm();
      expect(form.get('name')).toBe(expected.get('name'));
      expect((form.get('file') as File).name).toBe(
        (expected.get('file') as File).name,
      );
    });

    test('serializes a Node Buffer as a Blob with the declared format', async () => {
      await content.putBinary({
        name: 'Binary.png',
        file: new Blob([new Uint8Array([137, 80, 78, 71])]),
        format: 'image/png',
        storageUri: 'file://img/Binary.png',
      });

      const form = getPostedForm();
      const blob = form.get('file') as Blob;
      expect(blob.type).toBe('image/png');
      expect(blob.size).toBe(4);
    });

    test('appends entityTypes as a JSON-stringified array', async () => {
      await content.putBinary({
        name: 'Tagged',
        file: new Blob(['x']),
        format: 'text/plain',
        storageUri: 'file://docs/tagged.txt',
        entityTypes: ['Person', 'Location'],
      });
      expect(getPostedForm().get('entityTypes')).toBe('["Person","Location"]');
    });

    test('omits entityTypes when empty (avoids posting an empty array)', async () => {
      await content.putBinary({
        name: 'Plain',
        file: new Blob(['x']),
        format: 'text/plain',
        storageUri: 'file://docs/plain.txt',
        entityTypes: [],
      });
      expect(getPostedForm().get('entityTypes')).toBeNull();
    });

    test('appends the full set of provenance fields', async () => {
      await content.putBinary({
        name: 'Generated Summary',
        file: new Blob(['# Summary\n']),
        format: 'text/markdown',
        storageUri: 'file://generated/summary.md',
        sourceResourceId: resourceId('res-abc'),
        sourceAnnotationId: annotationId('ann-xyz'),
        generationPrompt: 'Summarize the key points',
        originatedFrom: {
          address: 'https://example.org/report',
          learned: 'read',
        },
        instrument: [
          {
            name: 'gemma4:26b',
            provider: 'ollama',
            settings: { temperature: 0.2, stream: true },
          },
          { name: 'notes-app', version: '3.1' },
        ],
        isDraft: true,
        language: 'en',
      });

      const form = getPostedForm();
      expect(form.get('sourceResourceId')).toBe('res-abc');
      expect(form.get('sourceAnnotationId')).toBe('ann-xyz');
      expect(form.get('generationPrompt')).toBe('Summarize the key points');
      expect(form.get('originatedFrom')).toBe(
        '{"address":"https://example.org/report","learned":"read"}',
      );
      expect(form.get('instrument')).toBe(
        '[{"name":"gemma4:26b","provider":"ollama","settings":{"temperature":0.2,"stream":true}},{"name":"notes-app","version":"3.1"}]',
      );
      expect(form.get('isDraft')).toBe('true');
      expect(form.get('language')).toBe('en');
    });

    for (const [how, representations] of [
      ['states no further file', undefined],
      ['states an empty list of them', []],
    ] as const) {
      test(`an upload that ${how} has no part for them, and none of what is stated of them`, async () => {
        await content.putBinary({
          name: 'Alone',
          file: new Blob(['x']),
          format: 'text/plain',
          storageUri: 'file://docs/alone.txt',
          representations: representations && [...representations],
        });
        expect([...getPostedForm().keys()].sort()).toEqual([
          'file',
          'format',
          'name',
          'storageUri',
        ]);
      });
    }

    test("a further file's instrument is its own, JSON text in what is stated of that file, and none is stated of a file that has none", async () => {
      await content.putBinary({
        name: 'A sketch',
        file: new Blob(['a picture']),
        format: 'image/png',
        storageUri: 'file://docs/sketch.png',
        representations: [
          {
            file: new Blob(['strokes']),
            format: 'application/vnd.apple.drawing',
            rel: 'source',
            storageUri: 'file://docs/sketch.drawing',
            instrument: [{ name: 'Apple Pencil' }],
          },
          {
            file: new Blob(['the words in it']),
            format: 'text/plain',
            rel: 'other',
            storageUri: 'file://docs/sketch.txt',
          },
        ],
      });

      const form = getPostedForm();
      expect(form.has('instrument')).toBe(false);
      expect(JSON.parse(String(form.get('representationFields')))).toEqual([
        {
          format: 'application/vnd.apple.drawing',
          rel: 'source',
          storageUri: 'file://docs/sketch.drawing',
          instrument: '[{"name":"Apple Pencil"}]',
        },
        {
          format: 'text/plain',
          rel: 'other',
          storageUri: 'file://docs/sketch.txt',
        },
      ]);
    });

    test('an instrument that names nothing is sent as it was given, for the gateway to refuse', async () => {
      await content.putBinary({
        name: 'Alone',
        file: new Blob(['x']),
        format: 'text/plain',
        storageUri: 'file://docs/alone.txt',
        instrument: [],
      });
      expect(getPostedForm().get('instrument')).toBe('[]');
    });

    test("a further file that is a File keeps its own name and type, as the display's does", async () => {
      await content.putBinary({
        name: 'With a File',
        file: new Blob(['x']),
        format: 'text/plain',
        storageUri: 'file://docs/with.txt',
        representations: [
          {
            file: new File(['y'], 'chosen.md', { type: 'text/x-markdown' }),
            format: 'text/markdown',
            rel: 'source',
            storageUri: 'file://docs/with.md',
          },
        ],
      });
      const part = getPostedForm().get('representation') as File;
      expect({ name: part.name, type: part.type }).toEqual({
        name: 'chosen.md',
        type: 'text/x-markdown',
      });
    });

    test('sends Authorization header when auth option is provided', async () => {
      await content.putBinary(
        {
          name: 'Auth Check',
          file: new Blob(['x']),
          format: 'text/plain',
          storageUri: 'file://docs/auth-check.txt',
        },
        { auth: 'tok-123' as never },
      );

      expect(posted[0]!.request.headers.get('Authorization')).toBe(
        'Bearer tok-123',
      );
    });

    test('returns the resourceId from the server response', async () => {
      const result = await content.putBinary({
        name: 'Round-trip',
        file: new Blob(['x']),
        format: 'text/plain',
        storageUri: 'file://docs/round-trip.txt',
      });
      expect(result).toEqual({ resourceId: 'new-res-42' });
    });
  });

  describe('subscribeToResource', () => {
    test('adds scoped channels and returns a cleanup function', () => {
      const cleanup = transport.subscribeToResource(testResourceId);
      expect(actorHarness.addChannels).toHaveBeenCalledWith(
        expect.any(Array),
        testResourceId as unknown as string,
      );
      expect(typeof cleanup).toBe('function');
      cleanup();
      expect(actorHarness.removeChannels).toHaveBeenCalled();
    });

    test('same-resource re-entry is ref-counted (no extra addChannels, no teardown until last unsubscribe)', () => {
      const addBefore = actorHarness.addChannels.mock.calls.length;
      const removeBefore = actorHarness.removeChannels.mock.calls.length;

      const first = transport.subscribeToResource(testResourceId);
      const second = transport.subscribeToResource(testResourceId);
      expect(actorHarness.addChannels.mock.calls.length - addBefore).toBe(1);

      first();
      expect(actorHarness.removeChannels.mock.calls.length - removeBefore).toBe(
        0,
      );

      second();
      expect(actorHarness.removeChannels.mock.calls.length - removeBefore).toBe(
        1,
      );
    });

    test('calling an unsubscribe twice is a no-op (idempotent)', () => {
      const removeBefore = actorHarness.removeChannels.mock.calls.length;
      const cleanup = transport.subscribeToResource(testResourceId);
      cleanup();
      cleanup();
      expect(actorHarness.removeChannels.mock.calls.length - removeBefore).toBe(
        1,
      );
    });

    // ── Distinct resources COMPOSE ───────────────────────────────────────

    test('different-resource subscriptions compose — no throw, independent per-scope lifecycles', () => {
      const otherResourceId = resourceId('other-resource');
      const addBefore = actorHarness.addChannels.mock.calls.length;
      const removeBefore = actorHarness.removeChannels.mock.calls.length;

      const releaseA = transport.subscribeToResource(testResourceId);
      const releaseB = transport.subscribeToResource(otherResourceId);
      expect(actorHarness.addChannels.mock.calls.length - addBefore).toBe(2);
      expect(actorHarness.addChannels).toHaveBeenCalledWith(
        expect.any(Array),
        testResourceId as unknown as string,
      );
      expect(actorHarness.addChannels).toHaveBeenCalledWith(
        expect.any(Array),
        otherResourceId as unknown as string,
      );

      // Releasing A drops ONLY A's scope; B stays subscribed.
      releaseA();
      expect(actorHarness.removeChannels.mock.calls.length - removeBefore).toBe(
        1,
      );
      expect(actorHarness.removeChannels).toHaveBeenCalledWith(
        expect.any(Array),
        testResourceId as unknown as string,
      );

      releaseB();
      expect(actorHarness.removeChannels.mock.calls.length - removeBefore).toBe(
        2,
      );
      expect(actorHarness.removeChannels).toHaveBeenCalledWith(
        expect.any(Array),
        otherResourceId as unknown as string,
      );
    });

    test('per-scope ref-counting stays independent across resources', () => {
      const otherResourceId = resourceId('other-resource');
      const addBefore = actorHarness.addChannels.mock.calls.length;
      const removeBefore = actorHarness.removeChannels.mock.calls.length;

      const a1 = transport.subscribeToResource(testResourceId);
      const a2 = transport.subscribeToResource(testResourceId); // ref-counted, no extra add
      const b1 = transport.subscribeToResource(otherResourceId);
      expect(actorHarness.addChannels.mock.calls.length - addBefore).toBe(2);

      a1();
      expect(actorHarness.removeChannels.mock.calls.length - removeBefore).toBe(
        0,
      );
      b1(); // B's LAST release — drops B even while A is still held
      expect(actorHarness.removeChannels.mock.calls.length - removeBefore).toBe(
        1,
      );
      a2();
      expect(actorHarness.removeChannels.mock.calls.length - removeBefore).toBe(
        2,
      );
    });

    test('one scoped SSE event reaches a bridged bus exactly ONCE with several scopes subscribed (singleton fan-in)', async () => {
      const { EventBus } = await import('@xynolog/core');
      const bus = new EventBus();
      transport.bridgeInto(bus);

      transport.subscribeToResource(testResourceId);
      transport.subscribeToResource(resourceId('other-resource'));

      const received: unknown[] = [];
      bus.on('mark:added').subscribe((p) => received.push(p));

      actorHarness.pushEvent('mark:added', {
        id: 'evt-test-resource-id-1',
        type: 'mark:added',
        timestamp: '2026-01-01T00:00:00.000Z',
        userId: 'did:web:example.org:users:alice',
        resourceId: 'test-resource-id',
        version: 1,
        payload: {
          annotation: {
            '@context': 'http://www.w3.org/ns/anno.jsonld',
            type: 'Annotation',
            id: 'ann-1',
            motivation: 'highlighting',
            target: { source: 'test-resource-id' },
            created: '2026-01-01T00:00:00.000Z',
          },
        },
        metadata: { sequenceNumber: 1 },
      });
      expect(received).toHaveLength(1);

      bus.destroy();
    });
  });

  describe('bridgeInto', () => {
    test("a bridged bus is given each payload as its channel types it, while the transport's own frames are the wire's", async () => {
      const { EventBus } = await import('@xynolog/core');
      const bus = new EventBus();
      transport.bridgeInto(bus);

      const wire: unknown[] = [];
      transport
        .frames('job:fail')
        .subscribe((frame) => wire.push(frame.payload));
      const bridged: unknown[] = [];
      bus.on('job:fail').subscribe((payload) => bridged.push(payload));

      // job:fail's payload declares `_userId` and not `_roles`.
      const failed = {
        resourceId: 'res-1',
        jobId: 'job-1',
        jobType: 'mark',
        error: 'the model did not answer',
        _userId: 'did:web:example.org:agents:worker',
      };
      actorHarness.pushEvent('job:fail', {
        ...failed,
        _roles: ['xynolog-service'],
      });

      expect(wire).toEqual([{ ...failed, _roles: ['xynolog-service'] }]);
      expect(bridged).toEqual([failed]);

      bus.destroy();
    });

    test("a payload that lacks a member its channel's schema requires is published as a refusal in its place, and said nowhere else", async () => {
      const { EventBus, Refused } = await import('@xynolog/core');
      const bus = new EventBus();
      transport.bridgeInto(bus);
      const warned = vi.spyOn(console, 'warn');

      // The wire's own frames are read first, which is what makes the actor the bridge relays from.
      const wire: unknown[] = [];
      transport
        .frames('job:fail')
        .subscribe((frame) => wire.push(frame.payload));
      const bridged: unknown[] = [];
      bus.on('job:fail').subscribe((payload) => bridged.push(payload));

      const lacking = {
        resourceId: 'res-1',
        jobType: 'mark',
        error: 'the model did not answer',
      };
      const failed = { ...lacking, jobId: 'job-1' };
      actorHarness.pushEvent('job:fail', lacking);
      actorHarness.pushEvent('job:fail', failed);

      expect(wire, "the transport's own frames are the wire's").toEqual([
        lacking,
        failed,
      ]);
      expect(bridged).toStrictEqual([
        new Refused({
          channel: 'job:fail',
          member: 'payload.jobId',
          reason: 'lacks',
          payload: lacking,
        }),
        failed,
      ]);
      expect(warned).not.toHaveBeenCalled();

      warned.mockRestore();
      bus.destroy();
    });
  });

  describe("An answer with a fault as its schema's", () => {
    // Refused as every SDK's transport refuses it before it reads it: an
    // `error` that states the answer's status, says the answer is not its
    // declared body and names its first fault, and is on `errors$` as well.
    async function refusedAs(
      answering: () => Promise<unknown>,
      said: string,
    ): Promise<void> {
      const reported: unknown[] = [];
      const listening = transport.errors$.subscribe((failure) =>
        reported.push(failure),
      );
      const refusal = await answering().then(
        () => undefined,
        (thrown: unknown) => thrown,
      );
      listening.unsubscribe();
      expect(refusal).toBeInstanceOf(APIError);
      expect(refusal).toMatchObject({
        code: 'error',
        status: 200,
        message: said,
      });
      expect(reported).toEqual([refusal]);
    }

    test("is refused: the gateway's answer to who a token is", async () => {
      vi.mocked(mockKy.get).mockReturnValue({
        status: 200,
        statusText: 'OK',
        text: vi.fn().mockResolvedValue(
          JSON.stringify({
            did: 'did:web:example.org:users:alice',
            email: null,
            name: null,
            image: null,
          }),
        ),
      } as never);
      await refusedAs(
        () => transport.getCurrentUser(),
        'GET /api/users/me answered what is not its declared body: it has no `domain`',
      );
    });

    test("is refused: a resource's description whose resource states no representations", async () => {
      vi.mocked(mockKy.get).mockReturnValue({
        status: 200,
        statusText: 'OK',
        text: vi.fn().mockResolvedValue(
          JSON.stringify({
            resource: {
              '@context': 'https://schema.org/',
              '@id': 'test-resource-id',
              name: 'A resource',
            },
            annotations: [],
          }),
        ),
      } as never);
      await refusedAs(
        () => content.getResourceGraph(testResourceId),
        `GET /resources/${testResourceId}/jsonld answered what is not its declared body: it has no \`resource.representations\``,
      );
    });

    test('is refused: an answer whose member is of a kind its schema does not allow', async () => {
      vi.mocked(mockKy.get).mockReturnValue({
        status: 200,
        statusText: 'OK',
        text: vi.fn().mockResolvedValue(
          JSON.stringify({
            did: 'did:web:example.org:users:alice',
            domain: 'example.org',
            email: null,
            name: null,
            image: 7,
          }),
        ),
      } as never);
      await refusedAs(
        () => transport.getCurrentUser(),
        'GET /api/users/me answered what is not its declared body: its `image` is malformed',
      );
    });

    test('is refused: an answer that is no object', async () => {
      vi.mocked(mockKy.get).mockReturnValue({
        status: 200,
        statusText: 'OK',
        text: vi.fn().mockResolvedValue(JSON.stringify('alice')),
      } as never);
      await refusedAs(
        () => transport.getCurrentUser(),
        'GET /api/users/me answered what is not its declared body: it is malformed',
      );
    });

    test('is refused: an answer that is no JSON', async () => {
      vi.mocked(mockKy.get).mockReturnValue({
        status: 200,
        statusText: 'OK',
        text: vi.fn().mockResolvedValue('<html></html>'),
      } as never);
      await refusedAs(
        () => transport.getCurrentUser(),
        'GET /api/users/me answered what is not its declared body: it is malformed',
      );
    });

    test.each([
      ['a number past the greatest finite double', '1e400'],
      ['an integer of 400 digits', `1${'0'.repeat(399)}`],
      ['a raw control character in a string', '"a\u0001b"'],
    ])(
      'is refused: an answer holding %s, in a member no schema names, is no JSON',
      async (_, member) => {
        vi.mocked(mockKy.get).mockReturnValue({
          status: 200,
          statusText: 'OK',
          text: vi
            .fn()
            .mockResolvedValue(
              `{"did":"did:web:example.org:users:alice","domain":"example.org","email":null,"name":null,"image":null,"extra":${member}}`,
            ),
        } as never);
        await refusedAs(
          () => transport.getCurrentUser(),
          'GET /api/users/me answered what is not its declared body: it is malformed',
        );
      },
    );
  });

  describe('token$', () => {
    test('accepts a BehaviorSubject token source and constructs without error', async () => {
      const { BehaviorSubject } = await import('rxjs');
      const token$ = new BehaviorSubject<string | null>('tok-1');
      const t = new HttpTransport({
        baseUrl: testBaseUrl,
        channels: BRIDGED_CHANNELS,
        token$: token$ as never,
        timing: DEFAULT_TRANSPORT_TIMING,
      });
      expect(t).toBeDefined();
      // Updates propagate; no throw.
      token$.next('tok-2');
    });

    test('defaults to a null BehaviorSubject when token$ is omitted', () => {
      const t = new HttpTransport({
        baseUrl: testBaseUrl,
        channels: BRIDGED_CHANNELS,
        timing: DEFAULT_TRANSPORT_TIMING,
      });
      expect(t).toBeDefined();
    });
  });
});
