/**
 * The TypeScript live driver for the SDK conformance suite
 * (protocol/conformance/sdk): the client, its live queries and their cache,
 * driven one operation per line on stdin, reporting each observer's states on
 * stdout. protocol/conformance/sdk/README.md is the protocol.
 *
 * It reaches the SDK only as an application does, through what `@xynolog/sdk`
 * and `@xynolog/core` export. Node runs this file as it is (types stripped);
 * `npm run typecheck:conformance` is its type check.
 */
import { createInterface } from 'node:readline';
import { BehaviorSubject, type Subscription } from 'rxjs';
import {
  BRIDGED_CHANNELS,
  DEFAULT_CLIENT_TIMING,
  DEFAULT_TRANSPORT_TIMING,
  errorCodeOf,
  faultOf,
  AccessToken,
  annotationId,
  baseUrl,
  conversationId,
  resourceId,
  runId,
  type ClientTiming,
  type GenerationJobParams,
  type MarkJobParams,
  type RetryBudget,
  type TransportTiming,
  type HttpStatus,
  type TagSchema,
  type components,
} from '@xynolog/core';
import type { Observable } from 'rxjs';
import {
  HttpContentTransport,
  HttpTransport,
  InMemorySessionStorage,
  JobFailedError,
  XynologClient,
  personKey,
  type CacheObservable,
  type CacheState,
} from '@xynolog/sdk';

type Arguments = Record<string, unknown>;

/** The suite sent something this driver cannot act on: the suite's mistake, never the SDK's. */
class Misuse extends Error {}

const say = (line: components['schemas']['ConformanceDriverLine']): void => {
  process.stdout.write(`${JSON.stringify(line)}\n`);
};

function text(args: Arguments, name: string): string {
  const value = args[name];
  if (typeof value !== 'string') throw new Misuse(`${name} must be a string`);
  return value;
}

function texts(args: Arguments, name: string): string[] {
  const value = args[name];
  if (
    !Array.isArray(value) ||
    !value.every((item): item is string => typeof item === 'string')
  )
    throw new Misuse(`${name} must be a list of strings`);
  return value;
}

const isGenerationJobParams = (value: unknown): value is GenerationJobParams =>
  faultOf('GenerationJobParams', value) === undefined;

function count(args: Arguments, name: string): number {
  const value = args[name];
  if (typeof value !== 'number') throw new Misuse(`${name} must be a number`);
  return value;
}

function object(args: Arguments, name: string): Arguments {
  const value = args[name];
  if (typeof value !== 'object' || value === null || Array.isArray(value))
    throw new Misuse(`${name} must be an object`);
  return value as Arguments;
}

function budget(args: Arguments, name: string): RetryBudget {
  const stated = object(args, name);
  return {
    attempts: count(stated, 'attempts'),
    initialDelayMs: count(stated, 'initialDelayMs'),
    maxDelayMs: count(stated, 'maxDelayMs'),
  };
}

const isClientTiming = (name: string): name is keyof ClientTiming =>
  Object.hasOwn(DEFAULT_CLIENT_TIMING, name);

const isTransportTiming = (name: string): name is keyof TransportTiming =>
  Object.hasOwn(DEFAULT_TRANSPORT_TIMING, name);

/** A status as its own schema reads it. */
const isHttpStatus = (value: unknown): value is HttpStatus =>
  faultOf('HttpStatus', value) === undefined;

/** A failure as the protocol carries it: the SDK's code, the status when a server stated one, and a job failure's class when it has one. */
function failure(error: unknown): components['schemas']['ConformanceFailure'] {
  const detail =
    error instanceof Error ? `${error.name}: ${error.message}` : String(error);
  const code = errorCodeOf(error);
  if (code === undefined) return { detail };
  const status = (error as { status?: unknown }).status;
  const failureClass =
    error instanceof JobFailedError ? error.failureClass : undefined;
  return {
    code,
    ...(isHttpStatus(status) ? { status } : {}),
    ...(failureClass === undefined ? {} : { failureClass }),
    detail,
  };
}

/** What a cache persists to, kept across `close` and the next `open`: a reload, to the client. */
const storage = new InMemorySessionStorage();
/** The person a persisting client keeps its caches for: one fixed did, the same in every SDK's driver. */
const DRIVER_PERSON = personKey('did:web:conformance.example:users:driver');
/** The client, kept once closed: what a closed client does is part of what the suite asks. */
let client: XynologClient | undefined;
let closed = false;
/** Each observer's subscription, by the name the suite gave it. */
const observers = new Map<string, Subscription>();

function opened(): XynologClient {
  if (!client) throw new Misuse('no client is open');
  return client;
}

/**
 * A job followed to its end, observed as a live query is: each copy of it is
 * a `ready` state, its failure a `failed` one, its end a completion.
 */
function follow(observer: string, job: () => Observable<unknown>): void {
  if (observers.has(observer))
    throw new Misuse(`${observer} is already observing`);
  observers.set(
    observer,
    job().subscribe({
      next: (value) =>
        say({
          emission: { observer, state: { status: 'ready', value } },
        }),
      error: (error: unknown) =>
        say({
          emission: {
            observer,
            state: { status: 'failed', error: failure(error) },
          },
        }),
      complete: () => say({ completed: observer }),
    }),
  );
}

/** The live query a case names. */
function live(query: Arguments): CacheObservable<unknown> {
  const { browse, gather, match } = opened();
  const resource = () => resourceId(text(query, 'resource'));
  const conversation = () => conversationId(text(query, 'conversation'));
  switch (text(query, 'query')) {
    case 'resource':
      return browse.resource(resource());
    case 'annotations':
      return browse.annotations(resource());
    case 'annotation':
      return browse.annotation(
        resource(),
        annotationId(text(query, 'annotation')),
      );
    case 'events':
      return browse.events(resource());
    case 'referencedBy':
      return gather.referencedBy(
        resource(),
        query['filters'] === undefined ? undefined : object(query, 'filters'),
      );
    case 'resources':
      return browse.resources(
        query['filters'] === undefined ? undefined : object(query, 'filters'),
      );
    case 'conversations':
      return browse.conversations(
        query['filters'] === undefined ? undefined : object(query, 'filters'),
      );
    case 'conversation':
      return browse.conversation(conversation());
    case 'conversationRun':
      return browse.conversationRun(conversation(), runId(text(query, 'run')));
    case 'matchedResources':
      return match.resources(
        text(query, 'search'),
        query['filters'] === undefined ? undefined : object(query, 'filters'),
      );
    case 'entityTypes':
      return browse.entityTypes();
    case 'tagSchemas':
      return browse.tagSchemas();
    case 'engines':
      return browse.engines();
    default:
      throw new Misuse(`no live query ${String(query['query'])}`);
  }
}

/** A live query's state, as an emission line carries it. */
type EmittedState = Extract<
  components['schemas']['ConformanceDriverLine'],
  { emission: unknown }
>['emission']['state'];

const state = (s: CacheState<unknown>): EmittedState =>
  s.status === 'failed' ? { status: 'failed', error: failure(s.error) } : s;

const operations: Record<
  string,
  (args: Arguments) => Promise<unknown> | unknown
> = {
  open(args) {
    if (client && !closed) throw new Misuse('a client is already open');
    const timing = args['timing'] === undefined ? {} : object(args, 'timing');
    const clientTiming: ClientTiming = { ...DEFAULT_CLIENT_TIMING };
    const transportTiming: TransportTiming = { ...DEFAULT_TRANSPORT_TIMING };
    for (const name of Object.keys(timing)) {
      if (isClientTiming(name)) clientTiming[name] = count(timing, name);
      else if (isTransportTiming(name)) {
        if (name === 'emitRetry') transportTiming[name] = budget(timing, name);
        else transportTiming[name] = count(timing, name);
      } else throw new Misuse(`this driver cannot override ${name}`);
    }

    const transport = new HttpTransport({
      baseUrl: baseUrl(text(args, 'baseUrl')),
      token$: new BehaviorSubject<AccessToken | null>(
        AccessToken(text(args, 'token')),
      ),
      channels: BRIDGED_CHANNELS,
      timing: transportTiming,
    });
    client = new XynologClient(
      transport,
      new HttpContentTransport(transport),
      transport,
      {
        timing: clientTiming,
        ...(args['persist'] === true
          ? {
              cachePersistence: {
                storage,
                kbId: 'conformance',
                personKey: DRIVER_PERSON,
              },
            }
          : {}),
      },
    );
    closed = false;
    observers.clear();
    client.state$.subscribe((s) => say({ state: s }));
    transport.errors$.subscribe((error) => say({ error: failure(error) }));
  },

  close() {
    opened().dispose();
    closed = true;
  },

  observe(args) {
    const observer = text(args, 'observer');
    if (observers.has(observer))
      throw new Misuse(`${observer} is already observing`);
    observers.set(
      observer,
      live(object(args, 'query')).subscribe({
        next: (s) => say({ emission: { observer, state: state(s) } }),
        complete: () => say({ completed: observer }),
      }),
    );
  },

  unobserve(args) {
    const observer = text(args, 'observer');
    const subscription = observers.get(observer);
    if (!subscription) throw new Misuse(`${observer} is not observing`);
    subscription.unsubscribe();
    observers.delete(observer);
  },

  // `params` is what the job is created with, as the suite wrote it: the
  // suite's JSON is not checked against the job's type here, so that a case
  // may send what the knowledge base refuses.
  markDelegate(args) {
    follow(text(args, 'observer'), () =>
      opened().mark.delegate(
        resourceId(text(args, 'resource')),
        object(args, 'params') as MarkJobParams,
      ),
    );
  },

  // A generation. `params` is what the job is created with, its context among them.
  yieldDelegate(args) {
    const params: unknown = object(args, 'params');
    if (!isGenerationJobParams(params))
      throw new Misuse('params are no GenerationJobParams');
    follow(text(args, 'observer'), () => opened().yield.delegate(params));
  },

  async delete(args) {
    await opened().mark.delete(
      resourceId(text(args, 'resource')),
      annotationId(text(args, 'annotation')),
    );
  },

  async addEntityType(args) {
    return { value: await opened().frame.addEntityType(text(args, 'type')) };
  },

  async addEntityTypes(args) {
    return { value: await opened().frame.addEntityTypes(texts(args, 'types')) };
  },

  async addTagSchema(args) {
    const schema = object(args, 'schema') as unknown as TagSchema;
    return { value: await opened().frame.addTagSchema(schema) };
  },

  async fresh(args) {
    return { value: await live(object(args, 'query')).fresh() };
  },

  async anchoredText(args) {
    return {
      value: await opened().browse.resourceAnchoredText(
        resourceId(text(args, 'resource')),
      ),
    };
  },

  invalidate(args) {
    live(object(args, 'query')).invalidate();
  },

  // Answers after everything the client reported before it: the suite's way
  // to know it has read every state an observer was in.
  sync() {},
};

async function run(line: string): Promise<void> {
  const { id, op, ...args } = JSON.parse(line) as {
    id: number;
    op: string;
  } & Arguments;
  const operation = operations[op];
  if (!operation) {
    say({ id, unsupported: true });
    return;
  }
  try {
    const value: unknown = await operation(args);
    say({ id, ok: value === undefined ? null : value });
  } catch (error) {
    if (error instanceof Misuse) say({ id, misuse: error.message });
    else say({ id, error: failure(error) });
  }
}

const lines = createInterface({ input: process.stdin });
lines.on('line', (line) => void run(line));
lines.on('close', () => {
  client?.dispose();
  process.exit(0);
});
say({ ready: true });
