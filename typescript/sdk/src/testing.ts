/**
 * `@xynolog/sdk/testing` — the SDK's contract double, exported where
 * consumers already look.
 *
 * One scriptable, REAL-pathway test client: `createTestClient` wires a real
 * `XynologClient` — real `createCache`, real `Bus.request`, real namespaces —
 * over a `FaultyTransport` (re-exported below; its home stays
 * `@xynolog/core/testing`). Script the transport, observe through the
 * client. `createTestSession` wraps the same stack in a real
 * `XynologSession` for state-unit factories, which take a session.
 *
 * Why this exists: a hand-rolled mock encodes its author's model of the
 * contract instead of the contract, so a wrong belief about the SDK passes
 * inside green tests — a fixture whose `state$` satisfies the TYPE but not
 * the contract, for one.
 * Tests whose subject is consumer behavior should start here; bespoke
 * fixtures are for testing the transport contract itself.
 */

import { BehaviorSubject } from 'rxjs';
import type {
  AccessToken,
  AddRepresentationResponse,
  AnchoredTextAnswer,
  ByteSource,
  ClientTiming,
  Conversation,
  ConversationId,
  ConversationRunDetail,
  CreateResourceResponse,
  GetBinaryOptions,
  IGatewayOperations,
  IContentTransport,
  PutBinaryOptions,
  PutAnchoredTextRequest,
  PutBinaryRequest,
  PutGivenTextRequest,
  PutMessageRequest,
  PutRepresentationRequest,
  Representation,
  RepresentationRel,
  ResourceId,
  RunId,
  TransportTiming,
  TurnId,
  GetResourceResponse,
  GetAnnotationsResponse,
} from '@xynolog/core';
import type { CachePersistence } from './cache-persister';
import {
  BRIDGED_CHANNELS,
  Binary,
  TransportError,
  archivistMessagesHttpRepresentationPlaceTaken,
  archivistMessagesHttpRepresentationTextNotDerived,
  archivistMessagesHttpRepresentationTextOfOtherContent,
  archivistMessagesHttpRepresentationTextReplaced,
  archivistMessagesHttpUploadPlaceTaken,
  derivesTextOf,
  givenTextFormats,
  heldOf,
  lengthOf,
  resourceId as makeResourceId,
  sourcesOf,
  unpackAnchoredText,
} from '@xynolog/core';
import {
  FaultyTransport,
  type FaultyTransportConfig,
} from '@xynolog/core/testing';
import { XynologClient } from './client';
import { XynologSession } from './session/xynolog-session';
import type {
  KbTarget,
  ResourceRepresentation,
  ResourceRepresentationStream,
} from '@xynolog/core';
import { checksumOf } from './checksum';
import { doneWith } from './instrument';
import { TESTING_CREATE_TEST_SESSION_KB } from './option-defaults';
import { keptIn } from './session/storage';
import { InMemorySessionStorage } from './session/session-storage';

// The transport double's scripting surface, so a consumer test imports ONE
// module. `FaultyTransport`'s home remains `@xynolog/core/testing` — this is
// the consumer-facing barrel, not a second home.
export {
  FaultyTransport,
  refuseUnscriptedOperation,
  retryKeyOf,
  type FaultAction,
  type FaultyTransportConfig,
  type RequestLogEntry,
} from '@xynolog/core/testing';

/** What `inMemoryContent` fails with when asked of what it does not hold, as a real transport fails a 404. */
const notHeld = (missing: string): TransportError =>
  new TransportError(`inMemoryContent: ${missing}`, 'not-found', {
    status: 404,
  });

/** What it refuses an upload with, as a real transport fails a 400. */
const badRequest = (message: string): TransportError =>
  new TransportError(message, 'bad-request', { status: 400 });

/** One of a resource's files, as `inMemoryContent` holds it. */
interface HeldFile {
  readonly representation: Representation;
  readonly data: Binary;
}

/** The bytes of an upload's files, each read whole in its turn, and reported as sent once all of them are. */
async function received(
  sources: readonly ByteSource[],
  options: PutBinaryOptions | undefined,
): Promise<Binary[]> {
  const files: Binary[] = [];
  for (const source of sources) {
    const held =
      source instanceof Blob
        ? source
        : // A release that fails changes nothing of the upload, and this double has no error stream to report it on.
          await heldOf(source, options?.signal, () => {});
    files.push(Binary(new Uint8Array(await held.arrayBuffer())));
  }
  const bytesUploaded = files.reduce((sent, file) => sent + file.length, 0);
  const totalBytes = lengthOf(...sources);
  options?.onProgress?.(
    totalBytes === undefined
      ? { bytesUploaded }
      : { bytesUploaded, totalBytes },
  );
  return files;
}

/**
 * What a resource says of `data`, a file it holds as `rel` that an upload
 * states as `stated`, with the checksum and size of its bytes.
 */
function representationOf(
  data: Binary,
  rel: RepresentationRel,
  {
    format,
    storageUri,
    language,
    instrument,
  }: Pick<Representation, 'storageUri' | 'language' | 'instrument'> & {
    format: string;
  },
): Representation {
  return {
    mediaType: format,
    rel,
    ...(storageUri === undefined ? {} : { storageUri }),
    ...(language === undefined ? {} : { language }),
    ...doneWith(instrument),
    checksum: checksumOf(data),
    byteSize: data.length,
  };
}

/**
 * The representation of `data` among `files`: the one that holds the same
 * bytes, or, where none does, one made of what the upload states, which
 * `files` then holds. Where a file of `files` or of `stored` is at its place
 * already, it fails with `placeTaken`'s words, as a real transport fails a
 * 409, and `files` holds what it did.
 */
function heldAs(
  files: HeldFile[],
  data: Binary,
  rel: RepresentationRel,
  stated: Omit<PutRepresentationRequest, 'file' | 'rel'>,
  stored: Iterable<readonly HeldFile[]>,
  placeTaken: (place: { uri: string }) => string,
): Representation {
  const representation = representationOf(data, rel, stated);
  const same = files.find(
    (file) => file.representation.checksum === representation.checksum,
  );
  if (same) return same.representation;
  const isThere = (file: HeldFile) =>
    file.representation.storageUri === stated.storageUri;
  if ([files, ...stored].some((held) => held.some(isThere)))
    throw new TransportError(
      placeTaken({ uri: stated.storageUri }),
      'conflict',
      { status: 409 },
    );
  files.push({ representation, data });
  return representation;
}

/**
 * The representation of `data` as the anchored text of a resource that holds
 * `files`, in the place of the one it had. One it is not to have fails as a
 * knowledge base refuses it, in the Archivist's order and words, and changes
 * nothing: a file that is no anchored text, one of a resource whose text is
 * its bytes or that has none, one read from other bytes than the display's,
 * and one that does not name the anchored text whose place it takes. The text
 * the resource has already, in the same language and made with the same
 * things, is no other, whatever the upload names.
 */
function heldAsText(
  files: HeldFile[],
  data: Binary,
  { contentChecksum, replaces, language, instrument }: PutAnchoredTextRequest,
): Representation {
  try {
    unpackAnchoredText(data);
  } catch (error) {
    throw error instanceof TransportError ? badRequest(error.message) : error;
  }
  const display = files.find(
    ({ representation }) => representation.rel === 'display',
  )?.representation;
  if (display === undefined || !derivesTextOf(display.mediaType))
    throw badRequest(
      archivistMessagesHttpRepresentationTextNotDerived({
        type: display?.mediaType ?? 'no display',
      }),
    );
  if (display.checksum !== contentChecksum)
    throw badRequest(archivistMessagesHttpRepresentationTextOfOtherContent());
  const representation: Representation = {
    mediaType: 'application/vnd.xynolog.anchored-text+json',
    rel: 'anchored-text',
    contentChecksum,
    ...(language === undefined ? {} : { language }),
    ...doneWith(instrument),
    checksum: checksumOf(data),
    byteSize: data.length,
  };
  const at = files.findIndex(
    ({ representation }) => representation.rel === 'anchored-text',
  );
  const had = files[at]?.representation;
  if (JSON.stringify(had) === JSON.stringify(representation))
    return representation;
  if (replaces !== had?.checksum)
    throw new TransportError(
      archivistMessagesHttpRepresentationTextReplaced({
        checksum: had?.checksum ?? 'none',
      }),
      'conflict',
      { status: 409 },
    );
  files.splice(had === undefined ? files.length : at, 1, {
    representation,
    data,
  });
  return representation;
}

/**
 * `inMemoryContent`'s content: every operation of a real one, and what a test
 * seeds for the reads nothing it uploads makes an answer to.
 */
export interface InMemoryContent extends IContentTransport {
  /** What a resource holds, its display first: what a test answers a request for its description with. A resource nobody stored holds nothing. */
  representations(resourceId: ResourceId): Representation[];
  /** Hold `answer` as what a read of `resourceId`'s anchored text gives. */
  seedAnchoredText(resourceId: ResourceId, answer: AnchoredTextAnswer): void;
  /** Hold `conversation` as what a read of it gives. */
  seedConversation(conversation: Conversation): void;
  /** Hold `run` as what a read of it gives. */
  seedConversationRun(run: ConversationRunDetail): void;
}

/**
 * Minimal in-memory `IContentTransport`. Stores the bytes of each file an
 * upload brings: a `Blob`'s, and a source's,
 * opened once and read through, and reports all of them as sent, once. It
 * reads a source as the HTTP transport reads one into a `Blob` (`heldOf`), so
 * a source that cannot be opened, fails as it is read, or gives other than
 * the length it states ends the upload with a `TransportError` coded `error`,
 * its cause the source's own, and what it opened is released. A release that
 * fails changes nothing of the upload. Each file is held as a representation
 * made of what the upload states, with the checksum and size of its bytes,
 * and a resource holds the same bytes once. A message put to a turn twice is
 * one resource, and so is a text a model is given, whoever gives it.
 *
 * No file replaces one. Bytes a resource does not hold yet, sent to a
 * `storageUri` where a file is already, of any resource or of the same
 * upload, fail as a real transport fails a 409, with a `TransportError` coded
 * `conflict`, and nothing of that upload is stored.
 *
 * `getBinary` answers the display, or the representation with the `checksum`
 * asked for. Where there is none it fails as a real transport fails a 404,
 * with a `TransportError` coded `not-found`, and so does `putRepresentation`
 * of an unknown id, so a test that forgets to seed content fails loudly
 * instead of returning fabricated bytes. An anchored text is one of its
 * resource's files, and takes the place of the one the resource had:
 * `representations` gives a test what to answer the request for the resource's
 * description with. What `getAnchoredText` gives is what a test seeded, and it
 * fails so too where nothing is. `getAnnotations` fails for every id: nothing here records
 * annotations, and an answer is a test's to give. A test that needs one passes
 * its own `content`. What an upload says of a conversation is kept
 * nowhere: a conversation and a run are read as a test seeded them, and one
 * not seeded fails so too.
 */
export function inMemoryContent(): InMemoryContent {
  const store = new Map<string, HeldFile[]>();
  /** The resource the message of each turn is, by its conversation's id and its own. */
  const messages = new Map<string, ResourceId>();
  /** The resource each text a model is given is, by the text's checksum. */
  const givenTexts = new Map<string, ResourceId>();
  const anchoredTexts = new Map<ResourceId, AnchoredTextAnswer>();
  const conversations = new Map<ConversationId, Conversation>();
  const runs = new Map<string, ConversationRunDetail>();
  let seq = 0;

  const stored = (files: HeldFile[]): ResourceId => {
    const rId = makeResourceId(`test-content-${++seq}`);
    store.set(rId as string, files);
    return rId;
  };

  /** The resource `of` holds under `key`: made of `data`, its display, where it holds none. */
  const once = (
    of: Map<string, ResourceId>,
    key: string,
    data: Binary,
    stated: Parameters<typeof representationOf>[2],
  ): ResourceId => {
    const held = of.get(key);
    if (held !== undefined) return held;
    const made = stored([
      { representation: representationOf(data, 'display', stated), data },
    ]);
    of.set(key, made);
    return made;
  };

  const filesOf = (rId: ResourceId): HeldFile[] => {
    const files = store.get(rId as string);
    if (!files) throw notHeld(`no content stored for ${String(rId)}`);
    return files;
  };

  return {
    async putBinary(
      request: PutBinaryRequest,
      options?: PutBinaryOptions,
    ): Promise<{ resourceId: ResourceId }> {
      const [display, ...further] = await received(sourcesOf(request), options);
      const files: HeldFile[] = [];
      const hold = (
        data: Binary,
        rel: RepresentationRel,
        stated: Omit<PutRepresentationRequest, 'file' | 'rel'>,
      ) =>
        heldAs(
          files,
          data,
          rel,
          stated,
          store.values(),
          archivistMessagesHttpUploadPlaceTaken,
        );
      hold(display!, 'display', request);
      for (const [at, stated] of (request.representations ?? []).entries())
        hold(further[at]!, stated.rel, stated);
      return { resourceId: stored(files) };
    },
    async putRepresentation(
      rId: ResourceId,
      request: PutRepresentationRequest,
      options?: PutBinaryOptions,
    ): Promise<AddRepresentationResponse> {
      const files = filesOf(rId);
      const [data] = await received([request.file], options);
      return {
        representation: heldAs(
          files,
          data!,
          request.rel,
          request,
          store.values(),
          archivistMessagesHttpRepresentationPlaceTaken,
        ),
      };
    },
    async putAnchoredText(
      rId: ResourceId,
      request: PutAnchoredTextRequest,
      options?: PutBinaryOptions,
    ): Promise<AddRepresentationResponse> {
      const files = filesOf(rId);
      const [data] = await received([request.file], options);
      return { representation: heldAsText(files, data!, request) };
    },
    async putMessage(
      conversationId: ConversationId,
      turnId: TurnId,
      { file, format, instrument }: PutMessageRequest,
      options?: PutBinaryOptions,
    ): Promise<CreateResourceResponse> {
      const [data] = await received([file], options);
      return {
        resourceId: once(messages, `${conversationId}/${turnId}`, data!, {
          format,
          instrument,
        }),
      };
    },
    async putGivenText(
      { madeAs, file }: PutGivenTextRequest,
      options?: PutBinaryOptions,
    ): Promise<CreateResourceResponse> {
      const [data] = await received([file], options);
      return {
        resourceId: once(givenTexts, checksumOf(data!), data!, {
          format: givenTextFormats[madeAs],
        }),
      };
    },
    async getBinary(
      rId: ResourceId,
      options?: GetBinaryOptions,
    ): Promise<ResourceRepresentation> {
      const checksum = options?.checksum;
      const file = filesOf(rId).find(({ representation }) =>
        checksum === undefined
          ? representation.rel === 'display'
          : representation.checksum === checksum,
      );
      if (!file)
        throw notHeld(
          `${String(rId)} has no representation whose checksum is ${checksum}`,
        );
      return {
        data: file.data,
        contentType: file.representation.mediaType,
      };
    },
    async getBinaryStream(
      rId: ResourceId,
      options?: GetBinaryOptions,
    ): Promise<ResourceRepresentationStream> {
      const { data, contentType } = await this.getBinary(rId, options);
      return {
        stream: new ReadableStream<Uint8Array>({
          start(controller) {
            controller.enqueue(data);
            controller.close();
          },
        }),
        contentType,
      };
    },
    async getAnchoredText(rId: ResourceId): Promise<AnchoredTextAnswer> {
      const held = anchoredTexts.get(rId);
      if (!held) throw notHeld(`no anchored text for ${String(rId)}`);
      return held;
    },
    async getResourceGraph(rId: ResourceId): Promise<GetResourceResponse> {
      return {
        resource: {
          '@context': 'https://xynolog.dev/context/v1',
          '@id': rId,
          name: String(rId),
          representations: [],
        },
        annotations: [],
      };
    },
    async getAnnotations(rId: ResourceId): Promise<GetAnnotationsResponse> {
      throw notHeld(`no annotations for ${String(rId)}`);
    },
    async getConversation(
      conversationId: ConversationId,
    ): Promise<Conversation> {
      const held = conversations.get(conversationId);
      if (!held) throw notHeld(`no conversation stored for ${conversationId}`);
      return held;
    },
    async getConversationRun(
      conversationId: ConversationId,
      runId: RunId,
    ): Promise<ConversationRunDetail> {
      const key = `${conversationId}/${runId}`;
      const held = runs.get(key);
      if (!held) throw notHeld(`no run stored for ${key}`);
      return held;
    },
    representations(rId: ResourceId): Representation[] {
      return (store.get(rId as string) ?? []).map(
        ({ representation }) => representation,
      );
    },
    seedAnchoredText(rId: ResourceId, answer: AnchoredTextAnswer): void {
      anchoredTexts.set(rId, answer);
    },
    seedConversation(conversation: Conversation): void {
      conversations.set(conversation.conversationId, conversation);
    },
    seedConversationRun(run: ConversationRunDetail): void {
      runs.set(`${run.conversationId}/${run.run.runId}`, run);
    },
    dispose(): void {
      for (const held of [
        store,
        messages,
        givenTexts,
        anchoredTexts,
        conversations,
        runs,
      ])
        held.clear();
    },
  };
}

export interface TestClientOptions {
  /**
   * FaultyTransport scripting: fault schedule and `makeResponse`. Its
   * channels are a full client's, `BRIDGED_CHANNELS`: a test of a client that
   * hears other channels builds its own `FaultyTransport`.
   */
  transport?: Omit<FaultyTransportConfig, 'channels'>;
  /**
   * Gateway operations for the `auth`/`system` namespaces. Omitted = both are
   * `undefined` (a transport-only client). Pass `stubGateway()` when a unit
   * under test touches
   * `client.auth` and the test scripts it by spying on that client's
   * `auth` (the AuthShell precedent).
   */
  gateway?: IGatewayOperations;
  /**
   * The client's `timing`, as a real client's caller resolves it. A test that
   * drives B14/B15 through timeouts states a small `busRequestTimeoutMs`
   * (e.g. 40); `reject-emit` faults need none.
   */
  timing: ClientTiming;
  /** Replace the in-memory content transport (e.g. to pre-seed bytes). */
  content?: IContentTransport;
  /** B17 persistence, for rehydration tests. Omitted = in-memory caches. */
  cachePersistence?: CachePersistence;
}

/**
 * A COMPLETE `IGatewayOperations` whose every method rejects loudly with its
 * own name — so a unit that touches an op the test didn't script fails with
 * "not scripted: <op>" instead of a fabricated success. Script behavior by
 * spying on a client's `auth` / `system`, or spread overrides over this
 * stub. tsc enforces completeness: a new gateway op is a compile error HERE,
 * not a silent gap.
 */
export function stubGateway(): IGatewayOperations {
  const notScripted = (name: string) => () =>
    Promise.reject(new Error(`stubGateway: not scripted: ${name}`));
  return {
    getCurrentUser: notScripted('getCurrentUser'),
    getMediaUrl: notScripted('getMediaUrl'),
    getProtectedResourceMetadata: notScripted('getProtectedResourceMetadata'),
    healthCheck: notScripted('healthCheck'),
    getStatus: notScripted('getStatus'),
  };
}

/**
 * A real `XynologClient` over a scriptable `FaultyTransport`.
 *
 * The returned `transport` IS the `FaultyTransport` instance, given a full
 * client's channels (`BRIDGED_CHANNELS`) — script faults via its config,
 * drive connection state via `transport.state$.next(...)`, and account
 * requests via `transport.requestLog`.
 */
export function createTestClient(options: TestClientOptions): {
  client: XynologClient;
  transport: FaultyTransport;
} {
  const transport = new FaultyTransport({
    ...options.transport,
    channels: BRIDGED_CHANNELS,
  });
  const client = new XynologClient(
    transport,
    options.content ?? inMemoryContent(),
    options.gateway,
    {
      timing: options.timing,
      ...(options.cachePersistence
        ? { cachePersistence: options.cachePersistence }
        : {}),
    },
  );
  return { client, transport };
}

export interface TestSessionOptions extends TestClientOptions {
  /** The session's transport timing, as a real session's caller resolves it. */
  transportTiming: TransportTiming;
  /** The knowledge base the session is with. Left out, `TESTING_CREATE_TEST_SESSION_KB`. */
  kb?: KbTarget;
}

/**
 * A real `XynologSession` over the same scriptable stack — for testing
 * state-unit factories, which take a session. Its sign-in is kept in
 * `storage`, as a registry's session's is (`keptIn`).
 * No token is seeded and no
 * `validate`/`refresh` callbacks are wired, so `session.ready` settles
 * immediately; tests that need an authenticated shape push into `token$`.
 * The caller ends the client and then the session: the session only uses it.
 */
export function createTestSession(options: TestSessionOptions): {
  session: XynologSession;
  client: XynologClient;
  transport: FaultyTransport;
  storage: InMemorySessionStorage;
  token$: BehaviorSubject<AccessToken | null>;
} {
  const { client, transport } = createTestClient(options);
  const storage = new InMemorySessionStorage();
  const token$ = new BehaviorSubject<AccessToken | null>(null);
  const kb = options.kb ?? TESTING_CREATE_TEST_SESSION_KB;
  const session = new XynologSession({
    kb,
    kept: keptIn(storage, kb.id),
    client,
    token$,
    transportTiming: options.transportTiming,
  });
  return { session, client, transport, storage, token$ };
}
