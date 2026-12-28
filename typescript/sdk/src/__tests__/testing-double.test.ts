/**
 * Acceptance for `@xynolog/sdk/testing`.
 *
 * The acceptance scenario is the one a hand-rolled mock gets wrong: a
 * two-state model of a three-outcome contract. Here it runs
 * on the REAL cache and REAL Bus.request over the scriptable transport —
 * no hand-rolled mock anywhere in this file. The cache's own breadcrumbs
 * ([cache RETRY] / [cache IDLE]) are asserted as proof the real path ran.
 */

import { describe, it, expect, vi, afterEach } from 'vitest';
import {
  archivistMessagesHttpRepresentationTextNotDerived,
  archivistMessagesHttpRepresentationTextOfOtherContent,
  archivistMessagesHttpRepresentationTextReplaced,
  BusRequestError,
  DEFAULT_CLIENT_TIMING,
  DEFAULT_TRANSPORT_TIMING,
  TransportError,
  byteSourceOf,
  conversationId,
  givenTextFormats,
  resourceId,
  runId,
  turnId,
  type ByteSource,
  type GivenTextKind,
  type IContentTransport,
  type IGatewayOperations,
  type PutAnchoredTextRequest,
  type PutBinaryRequest,
  type PutMessageRequest,
  type PutRepresentationRequest,
} from '@xynolog/core';
import {
  createTestClient,
  createTestSession,
  inMemoryContent,
  stubGateway,
} from '../testing';
import { checksumOf } from '../checksum';
import { mockConversation, mockConversationRun } from './fixtures/conversation';

afterEach(() => {
  vi.restoreAllMocks();
});

const bytes = (text: string): Uint8Array => new TextEncoder().encode(text);

/** Two anchored texts, each a decline that says why there is no text. */
const NO_TEXT = '{"declined":"no-text-layer"}';
const LOCKED = '{"declined":"encrypted"}';

/** The upload of `packed` as the anchored text of what `contentChecksum` names. */
const textOf = (
  packed: string,
  contentChecksum: string,
): PutAnchoredTextRequest => ({
  file: byteSourceOf(bytes(packed)),
  contentChecksum,
});

/** A PDF put into `content`, and its display's checksum. */
async function paperIn(content: IContentTransport) {
  const { resourceId: stored } = await content.putBinary({
    name: 'A paper',
    file: byteSourceOf(bytes('the paper')),
    format: 'application/pdf',
    storageUri: 'file://paper.pdf',
  });
  return { resourceId: stored, display: checksumOf(bytes('the paper')) };
}

describe('createTestClient', () => {
  it('acceptance: entityTypes() through B14 exhaustion surfaces the B15 `failed` state on the real cache', async () => {
    // Every reply dropped; the small busRequestTimeoutMs (threaded client → browse)
    // keeps B14's chain in test time. First fetch times out → [cache RETRY]
    // → retry times out → [cache IDLE] + B15: the observers see `failed`.
    const { client } = createTestClient({
      // The gateway ANSWERS (scripted here); the wire eats every reply. Both
      // halves matter: `drop-reply` still consumes the gateway's answer, so
      // leaving it unscripted would fail on the refusing default instead of
      // on the timeout this test is about.
      transport: {
        schedule: [{ kind: 'drop-reply' }],
        makeResponse: () => ({ entityTypes: [] }),
      },
      timing: { ...DEFAULT_CLIENT_TIMING, busRequestTimeoutMs: 40 },
    });
    const warnSpy = vi.spyOn(console, 'warn').mockImplementation(() => {});

    const states: Array<{ status: string; error?: unknown }> = [];
    const sub = client.browse.entityTypes().subscribe((s) => states.push(s));

    await vi.waitFor(
      () => expect(states[states.length - 1]!.status).toBe('failed'),
      { timeout: 2_000 },
    );

    // Three-outcome contract, third outcome: failed is an EMISSION —
    // typed, in-stream, and the subscription stays alive.
    expect(states.some((s) => s.status === 'ready')).toBe(false);
    expect(
      (states[states.length - 1] as { error: unknown }).error,
    ).toBeInstanceOf(BusRequestError);

    // The real pathway's own breadcrumbs — a hand-rolled mock cannot fake
    // these into existence.
    const warns = warnSpy.mock.calls.map((c: unknown[]) => String(c[0]));
    expect(warns.some((w) => w.includes('[cache RETRY]'))).toBe(true);
    expect(warns.some((w) => w.includes('[cache IDLE]'))).toBe(true);

    sub.unsubscribe();
    client.dispose();
  });

  it('delivers a scripted reply through the real cache when the wire is healthy', async () => {
    const { client, transport } = createTestClient({
      timing: DEFAULT_CLIENT_TIMING,
      transport: {
        makeResponse: (op) =>
          op === 'browse:entity-types-requested'
            ? { entityTypes: ['Person', 'Place'] }
            : {},
      },
    });

    const values: string[][] = [];
    const sub = client.browse.entityTypes().subscribe((s) => {
      if (s.status === 'ready') values.push(s.value);
    });

    await vi.waitFor(() => expect(values).toHaveLength(1));
    expect(values[0]).toEqual(['Person', 'Place']);

    // The transport handed back is the FaultyTransport itself — its
    // accounting surface is the test's accounting surface.
    expect(transport.requestLog).toHaveLength(1);
    expect(transport.requestLog[0]!.channel).toBe(
      'browse:entity-types-requested',
    );

    sub.unsubscribe();
    client.dispose();
  });

  it('holds an anchored text a test put there as one of its files', async () => {
    const content = inMemoryContent();
    const { client } = createTestClient({
      timing: DEFAULT_CLIENT_TIMING,
      content,
    });
    const { resourceId: stored, display } = await paperIn(content);
    const { representation: added } = await client.yield.anchoredText(stored, {
      ...textOf(NO_TEXT, display),
      language: 'en',
      instrument: [{ name: 'a reader' }],
    });

    // Nobody names where it is kept, so nothing says so.
    expect(added).toEqual({
      mediaType: 'application/vnd.xynolog.anchored-text+json',
      rel: 'anchored-text',
      contentChecksum: display,
      language: 'en',
      instrument: [{ name: 'a reader' }],
      checksum: checksumOf(bytes(NO_TEXT)),
      byteSize: NO_TEXT.length,
    });
    expect(content.representations(stored).slice(1)).toEqual([added]);

    client.dispose();
  });

  it('gives the anchored text a test seeded, in one read of the content', async () => {
    const content = inMemoryContent();
    const { client, transport } = createTestClient({
      timing: DEFAULT_CLIENT_TIMING,
      content,
    });
    const read = resourceId('res-1');
    await expect(client.browse.resourceAnchoredText(read)).rejects.toThrow(
      expect.objectContaining({ code: 'not-found' }),
    );
    const answer = { kind: 'declined', declined: 'no-text-layer' } as const;
    content.seedAnchoredText(read, answer);
    expect(await client.browse.resourceAnchoredText(read)).toEqual(answer);
    expect(transport.requestLog).toHaveLength(0);

    client.dispose();
  });
});

describe('stubGateway', () => {
  it('refuses the address of a file no test gave it, and names the operation', async () => {
    const { client } = createTestClient({
      gateway: stubGateway(),
      timing: DEFAULT_CLIENT_TIMING,
    });

    await expect(
      client.auth!.mediaUrl(resourceId('res-1'), 'c0ffee'),
    ).rejects.toThrow('stubGateway: not scripted: getMediaUrl');

    client.dispose();
  });

  it('gives the address a test scripts, asked for by its resource and its checksum', async () => {
    const made = {
      url: 'https://kb.test/api/resources/res-1?checksum=c0ffee&token=one',
      expiresInSeconds: 90,
    };
    const getMediaUrl = vi
      .fn<IGatewayOperations['getMediaUrl']>()
      .mockResolvedValue(made);
    const { client } = createTestClient({
      gateway: { ...stubGateway(), getMediaUrl },
      timing: DEFAULT_CLIENT_TIMING,
    });

    await expect(
      client.auth!.mediaUrl(resourceId('res-1'), 'c0ffee'),
    ).resolves.toEqual(made);
    expect(getMediaUrl.mock.calls).toEqual([['res-1', 'c0ffee']]);

    client.dispose();
  });
});

describe('createTestSession', () => {
  it('wires a REAL XynologSession over the same scriptable transport', async () => {
    const { session, client, transport, storage } = createTestSession({
      timing: DEFAULT_CLIENT_TIMING,
      transportTiming: DEFAULT_TRANSPORT_TIMING,
    });

    // Real session, real client, same transport instance — one scripting
    // surface end to end.
    expect(session.client).toBe(client);
    expect(client.transport).toBe(transport);
    expect(typeof session.id).toBe('string');
    expect(session.kb.id).toBeTruthy();

    // No stored token was seeded → the initial validation settles cleanly.
    await session.ready;
    expect(storage.get(`xynolog.session.${session.kb.id}`)).toBeNull();

    client.dispose();
    session.dispose();
  });
});

describe('inMemoryContent', () => {
  const upload = (file: ByteSource): PutBinaryRequest => ({
    name: 'Every byte',
    file,
    format: 'image/png',
    storageUri: 'file://uploads/every-byte.png',
    language: 'en',
  });

  /**
   * A source the double opens, of `size` bytes, stating `length`: `tally`
   * counts its openings and how many of them were released, read through or
   * cancelled.
   */
  const counted = (
    size: number,
    length: number,
  ): { source: ByteSource; tally: { opened: number; released: number } } => {
    const tally = { opened: 0, released: 0 };
    const open = (): ReadableStream<Uint8Array> => {
      tally.opened += 1;
      let given = false;
      return new ReadableStream<Uint8Array>({
        pull(controller) {
          if (given) {
            tally.released += 1;
            controller.close();
            return;
          }
          given = true;
          controller.enqueue(new Uint8Array(size));
        },
        cancel() {
          tally.released += 1;
        },
      });
    };
    return { source: { open, length }, tally };
  };

  /** A source the double opens that fails as `fails` says. */
  const failing = (
    fails: 'opened' | 'read',
  ): { source: ByteSource; opened: () => number } => {
    let opened = 0;
    return {
      source: {
        open: () => {
          opened += 1;
          if (fails === 'opened') throw new Error('the disk went away');
          let given = false;
          return new ReadableStream<Uint8Array>({
            pull(controller) {
              if (given) {
                controller.error(new Error('the disk went away'));
                return;
              }
              given = true;
              controller.enqueue(new Uint8Array(1024));
            },
          });
        },
        length: 2048,
      },
      opened: () => opened,
    };
  };

  for (const fails of ['opened', 'read'] as const) {
    it(`fails a source that cannot be ${fails} with a TransportError coded error, its cause the source's own`, async () => {
      const { source, opened } = failing(fails);

      const failure = await inMemoryContent()
        .putBinary(upload(source))
        .catch((error: unknown) => error);

      expect(failure).toBeInstanceOf(TransportError);
      expect(failure).toMatchObject({
        code: 'error',
        message: "the upload's source could not be read: the disk went away",
      });
      expect((failure as Error).cause).toEqual(new Error('the disk went away'));
      expect(opened()).toBe(1);
    });
  }

  for (const [gives, states, cause] of [
    [1024, 1025, 'it gave 1024 bytes, and states 1025'],
    [1024, 1023, 'it gave more bytes than the 1023 it states'],
  ] as const) {
    it(`fails a source that gives ${gives} bytes and states ${states} with a TransportError coded error, and releases its opening`, async () => {
      const { source, tally } = counted(gives, states);

      const failure = await inMemoryContent()
        .putBinary(upload(source))
        .catch((error: unknown) => error);

      expect(failure).toBeInstanceOf(TransportError);
      expect(failure).toMatchObject({
        code: 'error',
        message: `the upload's source could not be read: ${cause}`,
      });
      expect((failure as Error).cause).toEqual(new Error(cause));
      expect(tally).toEqual({ opened: 1, released: 1 });
    });
  }

  it('stores a source read through to the length it states, and releases its opening', async () => {
    const { source, tally } = counted(1024, 1024);
    const content = inMemoryContent();

    const { resourceId: stored } = await content.putBinary(upload(source));

    expect((await content.getBinary(stored)).data.length).toBe(1024);
    expect(tally).toEqual({ opened: 1, released: 1 });
  });

  /** The SHA-256 of `picture` and of `strokes`, as `shasum -a 256` gives them. */
  const PICTURE_SHA256 =
    '2cea274d0bedc39ec4ab6ba9e59ec889e3ed6fb56a1cf088a64d9b383378dc97';
  const STROKES_SHA256 =
    '1cf43c8d781b5d6181bc9f1bb074437e3a75d952be8c46578a1a726f202ad585';

  const DRAWING: PutRepresentationRequest = {
    file: byteSourceOf(bytes('strokes')),
    format: 'application/vnd.apple.drawing',
    rel: 'source',
    storageUri: 'file://uploads/every-byte.drawing',
  };

  it('stores every file of an upload, answers the display with no checksum and each by its own, and reports them as one count', async () => {
    const content = inMemoryContent();
    const reports: unknown[] = [];

    const { resourceId: stored } = await content.putBinary(
      {
        ...upload(byteSourceOf(bytes('picture'))),
        representations: [DRAWING],
      },
      { onProgress: (report) => reports.push(report) },
    );

    const display = {
      data: bytes('picture'),
      contentType: 'image/png',
    };
    expect(await content.getBinary(stored)).toEqual(display);
    expect(
      await content.getBinary(stored, { checksum: PICTURE_SHA256 }),
    ).toEqual(display);
    expect(
      await content.getBinary(stored, { checksum: STROKES_SHA256 }),
    ).toEqual({
      data: bytes('strokes'),
      contentType: 'application/vnd.apple.drawing',
    });
    const streamed = await content.getBinaryStream(stored, {
      checksum: STROKES_SHA256,
    });
    expect(await new Response(streamed.stream).text()).toBe('strokes');
    await expect(
      content.getBinary(stored, { checksum: 'c0ffee' }),
    ).rejects.toThrow('no representation whose checksum is c0ffee');
    expect(reports).toEqual([{ bytesUploaded: 14, totalBytes: 14 }]);
  });

  it('adds a file to a resource and answers the representation made of what was stated and of its bytes, and of bytes it holds the one that holds them', async () => {
    const content = inMemoryContent();
    const { resourceId: stored } = await content.putBinary(
      upload(byteSourceOf(bytes('picture'))),
    );

    const added = await content.putRepresentation(stored, {
      ...DRAWING,
      language: 'fr',
      instrument: [{ name: 'Apple Pencil' }],
    });
    expect(added).toEqual({
      representation: {
        mediaType: 'application/vnd.apple.drawing',
        rel: 'source',
        storageUri: 'file://uploads/every-byte.drawing',
        language: 'fr',
        instrument: [{ name: 'Apple Pencil' }],
        checksum: STROKES_SHA256,
        byteSize: 7,
      },
    });
    expect(
      (await content.getBinary(stored, { checksum: STROKES_SHA256 })).data,
    ).toEqual(bytes('strokes'));

    expect(
      await content.putRepresentation(stored, {
        ...DRAWING,
        rel: 'other',
        storageUri: 'file://uploads/again.drawing',
      }),
    ).toEqual(added);
    await expect(
      content.putRepresentation(resourceId('res-unknown'), DRAWING),
    ).rejects.toThrow('no content stored for res-unknown');
  });

  it('refuses a file at a place another has, as a real transport fails a 409, and stores nothing of its upload', async () => {
    const content = inMemoryContent();
    const at = (storageUri: string, text: string) => ({
      ...upload(byteSourceOf(bytes(text))),
      storageUri,
    });
    const beside = (storageUri: string, text: string) => ({
      ...DRAWING,
      file: byteSourceOf(bytes(text)),
      storageUri,
    });
    const { resourceId: stored } = await content.putBinary({
      ...at('file://a.png', 'picture'),
      representations: [beside('file://a.drawing', 'strokes')],
    });

    for (const [asked, place] of [
      // The bytes the other resource has there are no reason to share its file.
      [() => content.putBinary(at('file://a.png', 'picture')), 'file://a.png'],
      [
        () => content.putBinary(at('file://a.drawing', 'other')),
        'file://a.drawing',
      ],
      [
        () =>
          content.putBinary({
            ...at('file://b.png', 'other'),
            representations: [beside('file://a.drawing', 'more')],
          }),
        'file://a.drawing',
      ],
      [
        () =>
          content.putBinary({
            ...at('file://b.png', 'other'),
            representations: [beside('file://b.png', 'more')],
          }),
        'file://b.png',
      ],
      [
        () => content.putRepresentation(stored, beside('file://a.png', 'more')),
        'file://a.png',
      ],
    ] as const) {
      const failure = await asked().catch((error: unknown) => error);

      expect(failure).toBeInstanceOf(TransportError);
      expect(failure).toMatchObject({
        code: 'conflict',
        message: `Another file is at this storage URI: ${place}`,
        details: { status: 409 },
      });
    }

    // Nothing of a refused upload was stored: its own place is free, and its id.
    const next = await content.putBinary({
      ...at('file://b.png', 'other'),
      // The display's bytes again, which the resource holds already.
      representations: [beside('file://a.png', 'other')],
    });
    expect(next).toEqual({ resourceId: 'test-content-2' });
    await expect(
      content.putRepresentation(stored, beside('file://b.png', 'more')),
    ).rejects.toMatchObject({
      code: 'conflict',
      message: 'Another file is at this storage URI: file://b.png',
    });
    expect(
      (
        await content.putRepresentation(
          stored,
          beside('file://b.png', 'strokes'),
        )
      ).representation.storageUri,
    ).toBe('file://a.drawing');
  });

  it('puts an anchored text in the place of the one it names, and of no other file', async () => {
    const content = inMemoryContent();
    const { resourceId: stored, display } = await paperIn(content);
    // A file of the text's own bytes is no reason to write over that file.
    const { representation: outline } = await content.putRepresentation(
      stored,
      { ...DRAWING, file: byteSourceOf(bytes(LOCKED)) },
    );
    const { representation: first } = await content.putAnchoredText(
      stored,
      textOf(NO_TEXT, display),
    );

    for (const names of [{}, { replaces: 'a text that was never there' }]) {
      await expect(
        content.putAnchoredText(stored, {
          ...textOf(LOCKED, display),
          ...names,
        }),
      ).rejects.toMatchObject({
        code: 'conflict',
        message: archivistMessagesHttpRepresentationTextReplaced({
          checksum: first.checksum!,
        }),
        details: { status: 409 },
      });
      // One sent again is there already, whatever it names.
      expect(
        await content.putAnchoredText(stored, {
          ...textOf(NO_TEXT, display),
          ...names,
        }),
      ).toEqual({ representation: first });
    }

    const { representation: second } = await content.putAnchoredText(stored, {
      ...textOf(LOCKED, display),
      replaces: first.checksum!,
    });
    expect(content.representations(stored).slice(1)).toEqual([outline, second]);
    await expect(
      content.getBinary(stored, { checksum: first.checksum! }),
    ).rejects.toMatchObject({ code: 'not-found' });
  });

  it('refuses an anchored text its resource is not to have, as a knowledge base does, and stores nothing of it', async () => {
    const content = inMemoryContent();
    const { resourceId: stored, display } = await paperIn(content);
    const { resourceId: picture } = await content.putBinary(
      upload(byteSourceOf(bytes('picture'))),
    );
    const never = checksumOf(bytes('never'));

    for (const [of, text, status, message] of [
      [
        stored,
        textOf('no text', display),
        400,
        'The file is not an anchored text: it is no JSON',
      ],
      [
        picture,
        textOf(NO_TEXT, never),
        400,
        archivistMessagesHttpRepresentationTextNotDerived({
          type: 'image/png',
        }),
      ],
      [
        stored,
        textOf(NO_TEXT, never),
        400,
        archivistMessagesHttpRepresentationTextOfOtherContent(),
      ],
      [
        stored,
        { ...textOf(NO_TEXT, display), replaces: never },
        409,
        archivistMessagesHttpRepresentationTextReplaced({ checksum: 'none' }),
      ],
    ] as const) {
      await expect(content.putAnchoredText(of, text)).rejects.toMatchObject({
        message,
        details: { status },
      });
      expect(content.representations(of)).toHaveLength(1);
    }
  });

  it('holds the message of a turn as one resource, however often it is sent, and that of another turn as another', async () => {
    const content = inMemoryContent();
    const talk = conversationId('c-1');
    const reports: unknown[] = [];
    const message = (): PutMessageRequest => ({
      name: 'Asked',
      file: byteSourceOf(bytes('Where does it begin?')),
      format: 'text/markdown',
    });

    const { resourceId: asked } = await content.putMessage(
      talk,
      turnId('t-1'),
      message(),
      { onProgress: (report) => reports.push(report) },
    );
    const again = await content.putMessage(talk, turnId('t-1'), message());
    const others = [
      await content.putMessage(talk, turnId('t-2'), message()),
      await content.putMessage(conversationId('c-2'), turnId('t-1'), message()),
    ];

    expect(again.resourceId).toBe(asked);
    expect(
      new Set([asked, ...others.map((other) => other.resourceId)]).size,
    ).toBe(3);
    expect(await content.getBinary(asked)).toEqual({
      data: bytes('Where does it begin?'),
      contentType: 'text/markdown',
    });
    expect(reports).toEqual([{ bytesUploaded: 20, totalBytes: 20 }]);
  });

  it('holds a text a model is given as one resource, however often it is sent, as the media type of that text', async () => {
    const content = inMemoryContent();
    const give = (madeAs: GivenTextKind, text: string) =>
      content.putGivenText({ madeAs, file: byteSourceOf(bytes(text)) });

    const { resourceId: told } = await give('instructions', 'Be brief.');
    const { resourceId: tools } = await give('tool-definitions', '[]');

    expect((await give('instructions', 'Be brief.')).resourceId).toBe(told);
    expect((await give('instructions', 'Be exact.')).resourceId).not.toBe(told);
    expect(await content.getBinary(told)).toEqual({
      data: bytes('Be brief.'),
      contentType: givenTextFormats.instructions,
    });
    expect(await content.getBinary(tools)).toEqual({
      data: bytes('[]'),
      contentType: givenTextFormats['tool-definitions'],
    });
  });

  it('gives a conversation and a run as a test seeded them, to a client that asks nothing of the bus', async () => {
    const content = inMemoryContent();
    const { client, transport } = createTestClient({
      timing: DEFAULT_CLIENT_TIMING,
      content,
    });
    const talk = conversationId('c-1');
    const run = runId('run-1');

    await expect(client.browse.conversation(talk).fresh()).rejects.toThrow(
      'no conversation stored for c-1',
    );
    await expect(
      client.browse.conversationRun(talk, run).fresh(),
    ).rejects.toThrow('no run stored for c-1/run-1');

    content.seedConversation(mockConversation('c-1'));
    content.seedConversationRun(mockConversationRun('c-1', 'run-1'));

    expect(await client.browse.conversation(talk).fresh()).toEqual(
      mockConversation('c-1'),
    );
    expect(await client.browse.conversationRun(talk, run).fresh()).toEqual(
      mockConversationRun('c-1', 'run-1'),
    );
    expect(transport.requestLog).toHaveLength(0);

    client.dispose();
  });

  it('fails what it does not hold as a real transport fails a 404, and reads nothing of a file for a resource it does not hold', async () => {
    const content = inMemoryContent();
    const { resourceId: stored } = await content.putBinary(
      upload(byteSourceOf(bytes('picture'))),
    );
    const unknown = resourceId('res-unknown');
    const { source, tally } = counted(1024, 1024);

    for (const asked of [
      () => content.getBinary(unknown),
      () => content.getBinary(stored, { checksum: 'c0ffee' }),
      () => content.getBinaryStream(unknown),
      () => content.putRepresentation(unknown, { ...DRAWING, file: source }),
      () => content.getResourceGraph(stored),
      () => content.getAnnotations(stored),
      () =>
        content.putAnchoredText(unknown, {
          file: source,
          contentChecksum: 'c0ffee',
        }),
      () => content.getConversation(conversationId('c-1')),
      () => content.getConversationRun(conversationId('c-1'), runId('run-1')),
    ]) {
      const failure = await asked().catch((error: unknown) => error);

      expect(failure).toBeInstanceOf(TransportError);
      expect(failure).toMatchObject({
        code: 'not-found',
        details: { status: 404 },
      });
    }
    expect(tally).toEqual({ opened: 0, released: 0 });
  });
});
