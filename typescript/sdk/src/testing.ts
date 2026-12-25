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
  GetBinaryOptions,
  IGatewayOperations,
  IContentTransport,
  PutBinaryOptions,
  PutBinaryRequest,
  PutRepresentationRequest,
  Representation,
  RepresentationRel,
  ResourceId,
  TransportTiming,
  GetResourceResponse,
  GetAnnotationsResponse,
} from '@xynolog/core';
import type { CachePersistence } from './cache-persister';
import {
  BRIDGED_CHANNELS,
  Binary,
  TransportError,
  archivistMessagesHttpRepresentationPlaceTaken,
  archivistMessagesHttpUploadPlaceTaken,
  heldOf,
  lengthOf,
  resourceId as makeResourceId,
  sha256,
  sourcesOf,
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
  {
    format,
    storageUri,
    language,
    instrument,
  }: Omit<PutRepresentationRequest, 'file' | 'rel'>,
  stored: Iterable<readonly HeldFile[]>,
  placeTaken: (place: { uri: string }) => string,
): Representation {
  const checksum = Array.from(sha256(data), (byte) =>
    byte.toString(16).padStart(2, '0'),
  ).join('');
  const same = files.find((file) => file.representation.checksum === checksum);
  if (same) return same.representation;
  const isThere = (file: HeldFile) =>
    file.representation.storageUri === storageUri;
  if ([files, ...stored].some((held) => held.some(isThere)))
    throw new TransportError(placeTaken({ uri: storageUri }), 'conflict', {
      status: 409,
    });
  const representation: Representation = {
    mediaType: format,
    rel,
    storageUri,
    ...(language === undefined ? {} : { language }),
    ...doneWith(instrument),
    checksum,
    byteSize: data.length,
  };
  files.push({ representation, data });
  return representation;
}

/**
 * Minimal in-memory `IContentTransport`. Stores the bytes of each file
 * `putBinary` and `putRepresentation` receive: a `Blob`'s, and a source's,
 * opened once and read through, and reports all of them as sent, once. It
 * reads a source as the HTTP transport reads one into a `Blob` (`heldOf`), so
 * a source that cannot be opened, fails as it is read, or gives other than
 * the length it states ends the upload with a `TransportError` coded `error`,
 * its cause the source's own, and what it opened is released. A release that
 * fails changes nothing of the upload. Each file is held as a representation
 * made of what the upload states, with the checksum and size of its bytes,
 * and a resource holds the same bytes once.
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
 * instead of returning fabricated bytes. `getAnchoredText` and
 * `getAnnotations` fail so for every id: nothing here derives text or records
 * annotations, and an answer is a test's to give. A test that needs one
 * passes its own `content`.
 */
export function inMemoryContent(): IContentTransport {
  const store = new Map<string, HeldFile[]>();
  let seq = 0;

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
      const rId = makeResourceId(`test-content-${++seq}`);
      store.set(rId as string, files);
      return { resourceId: rId };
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
    async getAnchoredText(rId: ResourceId): Promise<AnchoredTextAnswer> {
      throw notHeld(`no anchored text for ${String(rId)}`);
    },
    dispose(): void {
      store.clear();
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
    getMediaToken: notScripted('getMediaToken'),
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
