/**
 * The client's surface against protocol/specs/src/client/surface.json: every method
 * the table lists is called as each of its cases states, and what the call
 * did first is held to the row. Every SDK runs the same table, so two SDKs
 * given the same call send the same thing.
 *
 * `CALLS` is typed by the namespace interfaces, which the generator writes
 * from the same table, so a row with no call here does not compile, and
 * neither does a call for a method the table does not list.
 */

import { afterEach, describe, it, expect, vi, inject } from 'vitest';
import { Observable } from 'rxjs';
import {
  Binary,
  ToolArgument,
  ToolArguments,
  annotationId,
  BRIDGED_CHANNELS,
  byteSourceOf,
  callId,
  conversationId,
  jobId,
  openSource,
  resourceId,
  runId,
  turnId,
  userId,
  type AnnotationId,
  type BodyOperation,
  type ByteSource,
  type ConversationId,
  type EventMap,
  type GatheredContext,
  type GetBinaryOptions,
  type IContentTransport,
  type IGatewayOperations,
  type Motivation,
  type MarkAnnotationRequest,
  type PutBinaryRequest,
  type PutGivenTextRequest,
  type PutMessageRequest,
  type PutAnchoredTextRequest,
  type PutRepresentationRequest,
  type ResourceId,
  type RunEnd,
  type RunId,
  type CreateFromTokenOptions,
  type TagSchema,
  type ToolCall,
  type ToolCallOutcome,
  type TurnId,
  type UserId,
  type components,
  DEFAULT_CLIENT_TIMING,
} from '@xynolog/core';
import {
  CacheObservable,
  DelegationObservable,
  StreamObservable,
  UploadObservable,
} from '../awaitable';
import { ClaimsObservable, Worker } from '../claims';
import { JOB_CLAIM_CHANNELS } from '../worker-channels';
import { XynologClient } from '../client';
import { FaultyTransport } from '../testing';
import type {
  AuthNamespace,
  BeckonNamespace,
  BindNamespace,
  BrowseNamespace,
  ConversationNamespace,
  FrameNamespace,
  GatherNamespace,
  JobNamespace,
  MarkNamespace,
  MatchNamespace,
  SystemNamespace,
  YieldNamespace,
} from '../namespaces/surface';
import * as protocolData from '@xynolog/protocol-data';
import { asSchema } from './helpers/as-schema';

const table = protocolData.clientSurface(inject('protocol'));

type Args = { [key: string]: protocolData.Json };

/** The table's fixtures, by name. */
const FIXTURES: { [name: string]: protocolData.Json } = table.fixtures;

/** `value` with each `{"$fixture": name}` replaced by the table's fixture. */
function resolved(value: protocolData.Json): protocolData.Json {
  if (Array.isArray(value)) return value.map(resolved);
  if (value === null || typeof value !== 'object') return value;
  const keys = Object.keys(value);
  if (keys.length === 1 && keys[0] === '$fixture') {
    const fixture = FIXTURES[String(value['$fixture'])];
    if (fixture === undefined)
      throw new Error(`the table has no fixture ${String(value['$fixture'])}`);
    return fixture;
  }
  return Object.fromEntries(
    keys.map((key) => [key, resolved(value[key] as protocolData.Json)]),
  );
}

/** A value as it goes over a wire: what is undefined is not there, and a payload of nothing is the empty object. */
const wired = (value: unknown): protocolData.Json =>
  JSON.parse(JSON.stringify(value ?? {}));

// ── What the client makes for itself ────────────────────────────────────

/** Every value the client made for itself, in any case: none is made twice. */
const everMade = new Set<string>();

/**
 * `stated` with each `{"$fresh": name}` replaced by the value `sent` has in
 * its place, once that is held to be of the client's making. A name stands for
 * one value wherever it is in a case (`made`), and no two cases, nor two
 * names, are given the same.
 */
function readIn(
  stated: protocolData.Json,
  sent: protocolData.Json | undefined,
  made: Map<string, string>,
): protocolData.Json {
  if (Array.isArray(stated)) {
    const items = Array.isArray(sent) ? sent : [];
    return stated.map((item, at) => readIn(item, items[at], made));
  }
  if (stated === null || typeof stated !== 'object') return stated;
  const entries = Object.entries(stated);
  const [first] = entries;
  if (entries.length === 1 && first?.[0] === '$fresh')
    return freshOf(String(first[1]), sent, made);
  const members =
    sent === null || typeof sent !== 'object' || Array.isArray(sent)
      ? {}
      : sent;
  return Object.fromEntries(
    entries.map(([key, value]) => [key, readIn(value, members[key], made)]),
  );
}

function freshOf(
  name: string,
  sent: protocolData.Json | undefined,
  made: Map<string, string>,
): string {
  if (typeof sent !== 'string' || sent === '')
    throw new Error(`no ${name} was made: ${JSON.stringify(sent)}`);
  const inThisCase = made.get(name);
  if (inThisCase !== undefined) return inThisCase;
  if (everMade.has(sent))
    throw new Error(`the ${name} ${sent} was made before`);
  everMade.add(sent);
  made.set(name, sent);
  return sent;
}

// ── The calls ───────────────────────────────────────────────────────────

interface Namespaces {
  frame: FrameNamespace;
  browse: BrowseNamespace;
  mark: MarkNamespace;
  bind: BindNamespace;
  gather: GatherNamespace;
  match: MatchNamespace;
  yield: YieldNamespace;
  beckon: BeckonNamespace;
  job: JobNamespace;
  conversation: ConversationNamespace;
  auth: AuthNamespace;
  system: SystemNamespace;
}

/** A member's name as the table has it: an `events` row is a property named `<method>$`. */
type Listed<K> = K extends `${infer Stem}$` ? Stem : K;
type Call = (client: XynologClient, args: Args) => unknown;
type Calls = {
  [N in keyof Namespaces]: {
    [M in keyof Namespaces[N] as Listed<M & string>]: Call;
  };
};

const rid = (args: Args): ResourceId => resourceId(String(args['resourceId']));
const aid = (args: Args): AnnotationId =>
  annotationId(String(args['annotationId']));
const cid = (args: Args): ConversationId =>
  conversationId(String(args['conversationId']));
const tid = (args: Args, name = 'turnId'): TurnId => turnId(String(args[name]));
const run = (args: Args): RunId => runId(String(args['runId']));
const asked = (args: Args): UserId | undefined =>
  args['askedOf'] === undefined ? undefined : userId(String(args['askedOf']));
/** The calls of a case, their arguments the JSON the table has. */
const callsOf = (args: Args): ToolCall[] =>
  (args['calls'] as { callId: string; tool: string; arguments: Args }[]).map(
    ({ callId: id, tool, arguments: given }) => ({
      callId: callId(id),
      tool,
      arguments: ToolArguments(
        Object.fromEntries(
          Object.entries(given).map(([name, value]) => [
            name,
            ToolArgument(value),
          ]),
        ),
      ),
    }),
  );
const optional = <T>(value: protocolData.Json | undefined): T | undefined =>
  value === undefined ? undefined : (value as T);
/** An upload as the table writes it: its bytes are text. */
type Written<Request> = Omit<Request, 'file'> & { file: string };
const sourceOf = (text: string): ByteSource =>
  byteSourceOf(new TextEncoder().encode(text));
const sent = <Stated extends { file: string }>({
  file,
  ...stated
}: Stated) => ({ ...stated, file: sourceOf(file) });
const gatewayOf = <T>(namespace: T | undefined): T => {
  if (!namespace)
    throw new Error('a client with a gateway has auth and system');
  return namespace;
};

const CALLS: Calls = {
  frame: {
    addEntityType: (c, a) =>
      c.frame.addEntityType(String(a['type']), optional(a['instrument'])),
    addEntityTypes: (c, a) =>
      c.frame.addEntityTypes(a['types'] as string[], optional(a['instrument'])),
    addTagSchema: (c, a) =>
      c.frame.addTagSchema(a['schema'] as TagSchema, optional(a['instrument'])),
  },
  browse: {
    resource: (c, a) => c.browse.resource(rid(a)),
    resources: (c, a) => c.browse.resources(optional(a['filters'])),
    annotations: (c, a) => c.browse.annotations(rid(a)),
    annotation: (c, a) => c.browse.annotation(rid(a), aid(a)),
    conversations: (c, a) => c.browse.conversations(optional(a['filters'])),
    conversation: (c, a) => c.browse.conversation(cid(a)),
    conversationRun: (c, a) => c.browse.conversationRun(cid(a), run(a)),
    entityTypes: (c) => c.browse.entityTypes(),
    tagSchemas: (c) => c.browse.tagSchemas(),
    engines: (c) => c.browse.engines(),
    profiles: (c, a) =>
      c.browse.profiles(
        (a['dids'] as string[] | undefined)?.map((did) => userId(did)),
      ),
    events: (c, a) => c.browse.events(rid(a)),
    resourceContent: (c, a) => c.browse.resourceContent(rid(a)),
    resourceGraph: (c, a) => c.browse.resourceGraph(rid(a)),
    resourceAnchoredText: (c, a) => c.browse.resourceAnchoredText(rid(a)),
    resourceRepresentation: (c, a) =>
      c.browse.resourceRepresentation(rid(a), optional(a['checksum'])),
    resourceRepresentationStream: (c, a) =>
      c.browse.resourceRepresentationStream(rid(a), optional(a['checksum'])),
    resourceEvents: (c, a) => c.browse.resourceEvents(rid(a)),
    annotationHistory: (c, a) => c.browse.annotationHistory(rid(a), aid(a)),
    files: (c, a) =>
      c.browse.files(optional(a['dirPath']), optional(a['sort'])),
    kb: (c) => c.browse.kb(),
    click: (c, a) => c.browse.click(aid(a), optional(a['anchorRect'])),
    openResource: (c, a) => c.browse.openResource(rid(a)),
    resourceViewed: (c, a) => c.browse.resourceViewed(rid(a)),
  },
  mark: {
    annotation: (c, a) =>
      c.mark.annotation(
        a['input'] as MarkAnnotationRequest,
        optional(a['instrument']),
      ),
    delete: (c, a) => c.mark.delete(rid(a), aid(a), optional(a['instrument'])),
    archive: (c, a) => c.mark.archive(rid(a), optional(a['instrument'])),
    unarchive: (c, a) => c.mark.unarchive(rid(a), optional(a['instrument'])),
    updateEntityTypes: (c, a) =>
      c.mark.updateEntityTypes(
        rid(a),
        a['current'] as string[],
        a['updated'] as string[],
        optional(a['instrument']),
      ),
    nameConversation: (c, a) =>
      c.mark.nameConversation(
        cid(a),
        String(a['name']),
        optional(a['instrument']),
      ),
    delegate: (c, a) =>
      c.mark.delegate(rid(a), asSchema('MarkJobParams', a['params']), asked(a)),
    request: (c, a) =>
      c.mark.request(
        resourceId(String(a['source'])),
        a[
          'selector'
        ] as components['schemas']['MarkRequestedEvent']['selector'],
        a['motivation'] as Motivation,
      ),
    submit: (c, a) =>
      c.mark.submit(a['input'] as components['schemas']['MarkSubmitEvent']),
    reportDeleteError: (c, a) =>
      c.mark.reportDeleteError(a['input'] as EventMap['mark:delete-error']),
  },
  bind: {
    body: (c, a) =>
      c.bind.body(
        rid(a),
        aid(a),
        a['operations'] as BodyOperation[],
        optional(a['instrument']),
      ),
    initiate: (c, a) =>
      c.bind.initiate(a['input'] as EventMap['bind:initiate']),
    reportBodyError: (c, a) =>
      c.bind.reportBodyError(a['input'] as EventMap['bind:body-error']),
  },
  gather: {
    annotation: (c, a) =>
      c.gather.annotation(rid(a), aid(a), optional(a['options'])),
    resource: (c, a) => c.gather.resource(rid(a), optional(a['options'])),
    referencedBy: (c, a) =>
      c.gather.referencedBy(rid(a), optional(a['filters'])),
  },
  match: {
    search: (c, a) =>
      c.match.search(
        rid(a),
        annotationId(String(a['referenceId'])),
        a['context'] as unknown as GatheredContext,
        optional(a['options']),
      ),
    requestSearch: (c, a) =>
      c.match.requestSearch(
        a['input'] as unknown as components['schemas']['MatchSearchRequest'],
        String(a['correlationId']),
      ),
    resources: (c, a) =>
      c.match.resources(String(a['search']), optional(a['filters'])),
  },
  yield: {
    resource: (c, a) => {
      const { file, representations, ...stated } = a['data'] as Written<
        Omit<PutBinaryRequest, 'representations'>
      > & { representations?: Written<PutRepresentationRequest>[] };
      return c.yield.resource({
        ...stated,
        file: sourceOf(file),
        representations: representations?.map(sent),
      });
    },
    representation: (c, a) =>
      c.yield.representation(
        rid(a),
        sent(a['data'] as unknown as Written<PutRepresentationRequest>),
      ),
    anchoredText: (c, a) =>
      c.yield.anchoredText(
        rid(a),
        sent(a['data'] as unknown as Written<PutAnchoredTextRequest>),
      ),
    message: (c, a) =>
      c.yield.message(
        cid(a),
        tid(a),
        sent(a['data'] as Written<PutMessageRequest>),
      ),
    turn: (c, a) =>
      c.yield.turn(
        cid(a),
        tid(a),
        rid(a),
        optional(a['priorTurnId']),
        optional(a['runId']),
        optional(a['instrument']),
      ),
    givenText: (c, a) =>
      c.yield.givenText(sent(a['data'] as Written<PutGivenTextRequest>)),
    delegate: (c, a) =>
      c.yield.delegate(asSchema('GenerationJobParams', a['params']), asked(a)),
    delegateAnchoredText: (c, a) =>
      c.yield.delegateAnchoredText(
        rid(a),
        asSchema('AnchoredTextJobParams', a['params']),
        asked(a),
      ),
    cloneToken: (c, a) => c.yield.cloneToken(rid(a)),
    fromToken: (c, a) => c.yield.fromToken(String(a['token'])),
    createFromToken: (c, a) =>
      c.yield.createFromToken(a['options'] as CreateFromTokenOptions),
    clone: (c) => c.yield.clone(),
  },
  beckon: {
    attention: (c, a) =>
      c.beckon.attention(
        rid(a),
        a['annotationId'] === undefined ? undefined : aid(a),
      ),
    click: (c, a) => c.beckon.click(aid(a)),
    openResource: (c, a) => c.beckon.openResource(rid(a)),
    sparkleAll: (c, a) => c.beckon.sparkleAll(aid(a)),
    hover: (c, a) => c.beckon.hover(a['annotationId'] === null ? null : aid(a)),
    sparkle: (c, a) => c.beckon.sparkle(aid(a)),
  },
  job: {
    announce: (c) => c.job.announce$,
    status: (c, a) => c.job.status(jobId(String(a['jobId']))),
    list: (c, a) => c.job.list(asSchema('JobListRequest', a['page'])),
    create: (c, a) =>
      c.job.create(asSchema('JobDescription', a['job']), asked(a)),
    take: (c, a) =>
      c.job.take(asSchema('Job', a['job']), optional(a['instrument'])),
    complete: (c, a) =>
      c.job.complete(
        asSchema('JobRunning', a['job']),
        optional(a['result']),
        optional(a['instrument']),
      ),
    release: (c, a) =>
      c.job.release(
        asSchema('JobRunning', a['job']),
        optional(a['reached']),
        optional(a['instrument']),
      ),
    cancel: (c, a) =>
      c.job.cancel(jobId(String(a['jobId'])), optional(a['instrument'])),
    workers: (c) => c.job.workers(),
    claim: (c, a) => {
      const { accepts, engine, limits } = asSchema('JobWorker', a['worker']);
      return c.job.claim(
        new Worker(accepts, engine, limits),
        optional(a['options']),
      );
    },
  },
  conversation: {
    startRun: (c, a) =>
      c.conversation.startRun(
        cid(a),
        run(a),
        tid(a, 'answersTurnId'),
        tid(a, 'shownFromTurnId'),
        (a['givenResourceIds'] as string[]).map((id) => resourceId(id)),
        optional(a['callsShownFromTurnId']),
        optional(a['instrument']),
      ),
    callTools: (c, a) =>
      c.conversation.callTools(
        cid(a),
        run(a),
        callsOf(a),
        optional(a['said']),
        optional(a['instrument']),
      ),
    returnTool: (c, a) =>
      c.conversation.returnTool(
        cid(a),
        run(a),
        callId(String(a['callId'])),
        a['outcome'] as ToolCallOutcome,
        String(a['told']),
        optional(a['instrument']),
      ),
    endRun: (c, a) =>
      c.conversation.endRun(
        cid(a),
        run(a),
        a['outcome'] as RunEnd,
        optional(a['reason']),
        optional(a['instrument']),
      ),
  },
  auth: {
    me: (c) => gatewayOf(c.auth).me(),
    mediaUrl: (c, a) =>
      gatewayOf(c.auth).mediaUrl(rid(a), String(a['checksum'])),
    protectedResourceMetadata: (c) =>
      gatewayOf(c.auth).protectedResourceMetadata(),
  },
  system: {
    healthCheck: (c) => gatewayOf(c.system).healthCheck(),
    status: (c) => gatewayOf(c.system).status(),
  },
};

// ── The world a case runs in ────────────────────────────────────────────

interface Recorded {
  operation: string;
  given: protocolData.Json;
}

function recordingContent(calls: Recorded[]): IContentTransport {
  const read = (
    operation: string,
    id: ResourceId,
    options?: GetBinaryOptions,
  ): void => {
    calls.push({
      operation,
      given: wired({ resourceId: id, checksum: options?.checksum }),
    });
  };
  /** A file as it was given, its bytes as the table writes them. */
  const givenOf = async <Request extends { file: ByteSource }>({
    file,
    ...stated
  }: Request) => ({
    ...stated,
    content: await new Response(openSource(file)).text(),
  });
  return {
    async putBinary({ representations, ...resource }: PutBinaryRequest) {
      calls.push({
        operation: 'putBinary',
        given: wired({
          ...(await givenOf(resource)),
          representations:
            representations &&
            (await Promise.all(representations.map(givenOf))),
        }),
      });
      return { resourceId: resourceId('res-new') };
    },
    async putRepresentation(id, request) {
      calls.push({
        operation: 'putRepresentation',
        given: wired({ resourceId: id, ...(await givenOf(request)) }),
      });
      return {
        representation: { mediaType: request.format, checksum: 'a'.repeat(64) },
      };
    },
    async putAnchoredText(id, request) {
      calls.push({
        operation: 'putAnchoredText',
        given: wired({ resourceId: id, ...(await givenOf(request)) }),
      });
      return {
        representation: {
          mediaType: 'application/vnd.xynolog.anchored-text+json',
          checksum: 'a'.repeat(64),
        },
      };
    },
    async putMessage(conversation, turn, request) {
      calls.push({
        operation: 'putMessage',
        given: wired({
          conversationId: conversation,
          turnId: turn,
          ...(await givenOf(request)),
        }),
      });
      return { resourceId: resourceId('res-message') };
    },
    async putGivenText(request) {
      calls.push({
        operation: 'putGivenText',
        given: wired(await givenOf(request)),
      });
      return { resourceId: resourceId('res-given') };
    },
    async getBinary(id, options) {
      read('getBinary', id, options);
      return { data: Binary(new Uint8Array()), contentType: 'text/plain' };
    },
    async getBinaryStream(id, options) {
      read('getBinaryStream', id, options);
      return {
        stream: new ReadableStream<Uint8Array>(),
        contentType: 'text/plain',
      };
    },
    async getAnchoredText(id) {
      read('getAnchoredText', id);
      return { kind: 'not-yet' };
    },
    async getResourceGraph(id) {
      read('getResourceGraph', id);
      throw new Error('no description is scripted');
    },
    async getAnnotations(id) {
      read('getAnnotations', id);
      throw new Error('no annotations are scripted');
    },
    async getConversation(conversation) {
      calls.push({
        operation: 'getConversation',
        given: wired({ conversationId: conversation }),
      });
      throw new Error('no conversation is scripted');
    },
    async getConversationRun(conversation, of) {
      calls.push({
        operation: 'getConversationRun',
        given: wired({ conversationId: conversation, runId: of }),
      });
      throw new Error('no run is scripted');
    },
    dispose() {},
  };
}

function recordingGateway(calls: Recorded[]): IGatewayOperations {
  const refused = (operation: string, given: protocolData.Json = {}) => {
    calls.push({ operation, given });
    return Promise.reject(new Error(`not scripted: ${operation}`));
  };
  return {
    getCurrentUser: () => refused('getCurrentUser'),
    getMediaUrl: (id, checksum) =>
      refused('getMediaUrl', { resourceId: id as string, checksum }),
    getProtectedResourceMetadata: () => refused('getProtectedResourceMetadata'),
    healthCheck: () => refused('healthCheck'),
    getStatus: () => refused('getStatus'),
  };
}

const opened: XynologClient[] = [];

function world() {
  const content: Recorded[] = [];
  const gateway: Recorded[] = [];
  // A client that is every namespace, a worker's claims among them: a full client's channels, and what claims read.
  const transport = new FaultyTransport({
    channels: [...BRIDGED_CHANNELS, ...JOB_CLAIM_CHANNELS],
  });
  const client = new XynologClient(
    transport,
    recordingContent(content),
    recordingGateway(gateway),
    { timing: DEFAULT_CLIENT_TIMING },
  );
  opened.push(client);
  const wire = vi.spyOn(transport, 'emit');
  const own = vi.spyOn(client.bus, 'emit');
  return { client, transport, wire, own, content, gateway };
}

/** Start what a call returned, as its shape says a caller would, and hold the shape to the row. */
function started(
  row: protocolData.ClientSurfaceMethodsItem,
  returned: unknown,
): void {
  switch (row.shape) {
    case 'signal':
      expect(returned).toBeUndefined();
      return;
    case 'promise':
    case 'count':
      expect(returned).toBeInstanceOf(Promise);
      (returned as Promise<unknown>).catch(() => {});
      return;
    case 'cache':
      expect(returned).toBeInstanceOf(CacheObservable);
      (returned as CacheObservable<unknown>).fresh().catch(() => {});
      return;
    case 'stream':
      expect(returned).toBeInstanceOf(StreamObservable);
      (returned as StreamObservable<unknown>).subscribe({ error: () => {} });
      return;
    case 'delegation':
      expect(returned).toBeInstanceOf(DelegationObservable);
      (returned as DelegationObservable).subscribe({ error: () => {} });
      return;
    case 'upload':
      expect(returned).toBeInstanceOf(UploadObservable);
      (returned as UploadObservable<unknown>).subscribe({ error: () => {} });
      return;
    case 'events':
      expect(returned).toBeInstanceOf(Observable);
      return;
    case 'claims':
      expect(returned).toBeInstanceOf(ClaimsObservable);
      (returned as ClaimsObservable).subscribe({ error: () => {} });
      return;
  }
}

/** One step of a case: what was done, and what it was given. */
async function heldTo(
  w: ReturnType<typeof world>,
  at: number,
  step: Partial<protocolData.ClientSurfaceVia>,
  sends: protocolData.Json,
  made: Map<string, string>,
): Promise<void> {
  const named = step.request ?? step.emit;
  if (named !== undefined) {
    await vi.waitFor(() =>
      expect(w.wire.mock.calls.length).toBeGreaterThan(at),
    );
    const [channel, payload, envelope] = w.wire.mock.calls[at]!;
    expect(channel).toBe(named);
    const sent = wired(payload);
    expect(sent).toEqual(readIn(sends, sent, made));
    expect(envelope?.scope).toBeUndefined();
    // A request carries a key of the client's making; a frame nobody answers carries none.
    expect(envelope?.correlationId !== undefined).toBe(
      step.request !== undefined,
    );
    return;
  }
  const calls = step.content !== undefined ? w.content : w.gateway;
  await vi.waitFor(() => expect(calls.length).toBeGreaterThan(0));
  expect(calls[0]).toEqual({
    operation: step.content ?? step.gateway,
    given: sends,
  });
}

function callOf(namespace: string, method: string): Call | undefined {
  const calls: Record<string, Record<string, Call>> = CALLS;
  return calls[namespace]?.[method];
}

describe('the client surface', () => {
  afterEach(() => {
    for (const client of opened.splice(0)) client.dispose();
  });

  const listed = table.namespaces.flatMap(({ namespace, methods }) =>
    methods.map((row) => ({ namespace, row })),
  );

  for (const { namespace, row } of listed) {
    const [[kind, channel]] = Object.entries(row.via) as [
      [keyof protocolData.ClientSurfaceVia, string],
    ];

    it.each(row.cases.map((c) => [c.why ?? 'as stated', c] as const))(
      `${namespace}.${row.method}: %s`,
      async (_why, stated) => {
        const call = callOf(namespace, row.method);
        if (!call)
          throw new Error(
            `this SDK's surface test has no call for ${namespace}.${row.method}`,
          );
        const w = world();
        const args = resolved(stated.args) as Args;
        const sends = resolved(stated.sends);
        if ('answers' in stated) {
          w.transport.queueReply(
            channel as Parameters<typeof w.transport.queueReply>[0],
            stated.answers === null
              ? undefined
              : resolved(stated.answers ?? null),
          );
        }

        if (kind === 'observes') {
          const heard: unknown[] = [];
          const events = call(w.client, args);
          started(row, events);
          (events as Observable<unknown>).subscribe((event) =>
            heard.push(event),
          );
          w.client.bus.emit(channel as keyof EventMap, sends as never);
          expect(heard.map(wired)).toEqual([sends]);
          return;
        }

        started(row, call(w.client, args));

        if (kind === 'local') {
          expect(w.own.mock.calls.length).toBeGreaterThan(0);
          const [published, payload, envelope] = w.own.mock.calls[0]!;
          expect(published).toBe(channel);
          expect(wired(payload)).toEqual(sends);
          expect(envelope?.correlationId).toBe(stated.correlationId);
          await Promise.resolve();
          // A signal never reaches the wire.
          expect(w.wire).not.toHaveBeenCalled();
          return;
        }

        const made = new Map<string, string>();
        await heldTo(w, 0, row.via, sends, made);
        for (const [index, step] of (stated.then ?? []).entries()) {
          await heldTo(w, index + 1, step, resolved(step.sends), made);
        }
      },
    );
  }
});
