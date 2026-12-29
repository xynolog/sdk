/**
 * The TypeScript wire driver for the SDK conformance suite
 * (protocol/conformance/sdk). The suite starts it, sends it one operation per
 * line on stdin and reads what it did, and what it saw, one line at a time
 * from stdout; protocol/conformance/sdk/README.md is the protocol.
 *
 * It reaches the transport only as an application does, through what
 * `@xynolog/http-transport` and `@xynolog/core` export, so what the suite
 * observes is what a caller of the SDK gets. Node runs this file as it is
 * (types stripped); `npm run typecheck:conformance` is its type check.
 */
import { mkdtempSync, openAsBlob, rmSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { createInterface } from 'node:readline';
import { BehaviorSubject } from 'rxjs';
import {
  Bus,
  DEFAULT_TRANSPORT_TIMING,
  JobAttempt,
  Refused,
  errorCodeOf,
  AccessToken,
  baseUrl,
  binaryText,
  byteSourceOf,
  faultOf,
  isAnnotationId,
  isConversationId,
  isJobId,
  isObject,
  isResourceId,
  isRunId,
  isTurnId,
  type BusOperationKey,
  type ByteSource,
  type ContentFormat,
  type EventMap,
  type GetBinaryOptions,
  type GivenTextKind,
  type Instrument,
  type PutBinaryRequest,
  type PutRepresentationRequest,
  type RepresentationFields,
  type ResourceId,
  type ResourceOrigin,
  type RetryBudget,
  type TransportTiming,
  DEFAULT_CLIENT_TIMING,
  ServiceEnvironmentVariable,
} from '@xynolog/core';
import { HttpContentTransport, HttpTransport } from '@xynolog/http-transport';
import { withSpan, withTraceparent } from '@xynolog/observability';
import {
  initObservabilityNode,
  shutdownObservabilityNode,
} from '@xynolog/observability/node';
import manifest from '../package.json' with { type: 'json' };

type Arguments = Record<string, unknown>;

/** The suite sent something this driver cannot act on: the suite's mistake, never the SDK's. */
class Misuse extends Error {}

/** The request settled because the suite abandoned it, and the SDK reported nothing else. */
class Abandoned extends Error {}

const say = (line: Record<string, unknown>): void => {
  process.stdout.write(`${JSON.stringify(line)}\n`);
};

function text(args: Arguments, name: string): string {
  const value = args[name];
  if (typeof value !== 'string') throw new Misuse(`${name} must be a string`);
  return value;
}

function optionalText(args: Arguments, name: string): string | undefined {
  return args[name] === undefined ? undefined : text(args, name);
}

/** The argument `name`, which is an id of the kind `is` tells. */
function identifier<Id extends string>(
  args: Arguments,
  name: string,
  is: (value: string) => value is Id,
): Id {
  const value = text(args, name);
  if (!is(value)) throw new Misuse(`${name} is no id of its kind: ${value}`);
  return value;
}

function flag(args: Arguments, name: string): boolean {
  const value = args[name] ?? false;
  if (typeof value !== 'boolean')
    throw new Misuse(`${name} must be true or false`);
  return value;
}

/**
 * Make `made` as code serving something else makes it: given `continuing`, a
 * W3C traceparent, in a span of the driver's own, `caller`, whose parent is
 * that trace context, and given `child` as well, in caller's child, `callee`.
 */
function madeIn<T>(args: Arguments, made: () => Promise<T>): Promise<T> {
  const continuing = optionalText(args, 'continuing');
  const child = flag(args, 'child');
  if (continuing === undefined) {
    if (child)
      throw new Misuse('child is a child of the span continuing opens');
    return made();
  }
  return withTraceparent({ traceparent: continuing }, () =>
    withSpan('caller', () => (child ? withSpan('callee', made) : made())),
  );
}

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

function texts(args: Arguments, name: string): string[] {
  const value = args[name];
  if (
    !Array.isArray(value) ||
    !value.every((v): v is string => typeof v === 'string')
  )
    throw new Misuse(`${name} must be a list of strings`);
  return value;
}

const isResourceOrigin = (value: unknown): value is ResourceOrigin =>
  faultOf('ResourceOrigin', value) === undefined;

function origin(args: Arguments, name: string): ResourceOrigin {
  const value = args[name];
  if (!isResourceOrigin(value))
    throw new Misuse(`${name} must be a ResourceOrigin`);
  return value;
}

const isInstrument = (value: unknown): value is Instrument =>
  faultOf('Instrument', value) === undefined;

function instruments(args: Arguments, name: string): Instrument[] {
  const value = args[name];
  if (!Array.isArray(value) || !value.every(isInstrument))
    throw new Misuse(`${name} must be a list of Instruments`);
  return value;
}

const isGivenTextKind = (value: unknown): value is GivenTextKind =>
  faultOf('GivenTextKind', value) === undefined;

const isRepresentationFields = (
  value: unknown,
): value is RepresentationFields =>
  faultOf('RepresentationFields', value) === undefined;

/** A file beside a resource's display: its `bytes`, and what its upload states of them, its `instrument` as the list the form writes as text. */
function furtherFile(file: unknown): PutRepresentationRequest {
  if (!isObject(file)) throw new Misuse('a further file must be an object');
  const { instrument, ...stated } = file;
  if (!isRepresentationFields(stated))
    throw new Misuse('a further file must be a RepresentationFields');
  const { format, rel, storageUri, language } = stated;
  return {
    file: byteSourceOf(bytesOf(stated)),
    format,
    rel,
    storageUri,
    ...(language === undefined ? {} : { language }),
    ...(instrument === undefined
      ? {}
      : { instrument: instruments(file, 'instrument') }),
  };
}

function furtherFiles(
  args: Arguments,
  name: string,
): PutRepresentationRequest[] {
  const value = args[name];
  if (!Array.isArray(value)) throw new Misuse(`${name} must be a list`);
  return value.map(furtherFile);
}

/** Which representation a read is of: the one whose `checksum` is given, or the display. */
function readOf(args: Arguments): GetBinaryOptions {
  return args['checksum'] === undefined
    ? {}
    : { checksum: text(args, 'checksum') };
}

/** A failure as the protocol carries it: the SDK's code, and the status when a server stated one. */
function failure(error: unknown): {
  code?: string;
  status?: number;
  detail: string;
} {
  const detail =
    error instanceof Error ? `${error.name}: ${error.message}` : String(error);
  const code = errorCodeOf(error);
  if (code === undefined) return { detail };
  const status = (error as { status?: unknown }).status;
  return {
    code,
    ...(typeof status === 'number' && status > 0 ? { status } : {}),
    detail,
  };
}

let token$: BehaviorSubject<AccessToken | null> | undefined;
let transport: HttpTransport | undefined;
let content: HttpContentTransport | undefined;
/** The disposers `subscribe-resource` got, per resource, newest last. */
const held = new Map<string, Array<() => void>>();
/** What abandons each request or upload still unsettled, by the id of its operation. */
const callers = new Map<number, AbortController>();

function opened(): HttpTransport {
  if (!transport) throw new Misuse('no transport is open');
  return transport;
}

function contentTransport(): HttpContentTransport {
  content ??= new HttpContentTransport(opened());
  return content;
}

/** Where the driver keeps the files `upload-held` writes, made when it writes the first. */
let heldDirectory: string | undefined;
/** Each file `upload-held` wrote, by its name. */
const heldFiles = new Map<string, string>();

/** The file `resize-held` names, one `upload-held` wrote. */
function heldFile(args: Arguments): string {
  const name = text(args, 'file');
  const file = heldFiles.get(name);
  if (file === undefined) throw new Misuse(`no upload-held wrote ${name}`);
  return file;
}

/** The bytes an upload, or one of its further files, is asked for with. */
const bytesOf = (args: Arguments): Uint8Array =>
  new Uint8Array(Buffer.from(text(args, 'bytes'), 'base64'));

/**
 * The bytes `upload-unsized` is asked for with: a source the driver opens
 * afresh each time the SDK asks, which states no length.
 */
function unsized(args: Arguments): ByteSource {
  const { open } = byteSourceOf(bytesOf(args));
  return { open };
}

/**
 * `upload` as its operation `id`: reporting its progress as it is sent, and
 * one `abandon` can abandon.
 */
async function uploading(
  upload: PutBinaryRequest,
  id: number,
): Promise<{ resourceId: ResourceId }> {
  const caller = new AbortController();
  callers.set(id, caller);
  try {
    return await contentTransport().putBinary(upload, {
      signal: caller.signal,
      onProgress: (progress) => say({ progress: { upload: id, ...progress } }),
    });
  } catch (error) {
    if (caller.signal.aborted && error === caller.signal.reason)
      throw new Abandoned();
    throw error;
  } finally {
    callers.delete(id);
  }
}

/** The upload `put`, `upload`, `upload-unsized` and `upload-held` are asked for, of `file`. */
function uploadOf(args: Arguments, file: ByteSource): PutBinaryRequest {
  return {
    name: text(args, 'name'),
    format: text(args, 'format') as ContentFormat,
    storageUri: text(args, 'storageUri'),
    file,
    ...(args['entityTypes'] === undefined
      ? {}
      : { entityTypes: texts(args, 'entityTypes') }),
    ...(args['language'] === undefined
      ? {}
      : { language: text(args, 'language') }),
    ...(args['sourceResourceId'] === undefined
      ? {}
      : {
          sourceResourceId: identifier(args, 'sourceResourceId', isResourceId),
        }),
    ...(args['sourceAnnotationId'] === undefined
      ? {}
      : {
          sourceAnnotationId: identifier(
            args,
            'sourceAnnotationId',
            isAnnotationId,
          ),
        }),
    ...(args['generationPrompt'] === undefined
      ? {}
      : { generationPrompt: text(args, 'generationPrompt') }),
    ...(args['originatedFrom'] === undefined
      ? {}
      : { originatedFrom: origin(args, 'originatedFrom') }),
    ...(args['instrument'] === undefined
      ? {}
      : { instrument: instruments(args, 'instrument') }),
    ...(args['jobId'] === undefined
      ? {}
      : { jobId: identifier(args, 'jobId', isJobId) }),
    ...(args['attempt'] === undefined
      ? {}
      : { attempt: JobAttempt(count(args, 'attempt')) }),
    ...(args['isDraft'] === undefined
      ? {}
      : { isDraft: args['isDraft'] === true }),
    ...(args['representations'] === undefined
      ? {}
      : { representations: furtherFiles(args, 'representations') }),
  };
}

function budget(args: Arguments, name: string): RetryBudget {
  const stated = object(args, name);
  return {
    attempts: count(stated, 'attempts'),
    initialDelayMs: count(stated, 'initialDelayMs'),
    maxDelayMs: count(stated, 'maxDelayMs'),
  };
}

const isTransportTiming = (name: string): name is keyof TransportTiming =>
  Object.hasOwn(DEFAULT_TRANSPORT_TIMING, name);

const operations: Record<
  string,
  (args: Arguments, id: number) => Promise<unknown> | unknown
> = {
  open(args) {
    if (transport) throw new Misuse('a transport is already open');
    const timing = args['timing'] === undefined ? {} : object(args, 'timing');
    const transportTiming: TransportTiming = { ...DEFAULT_TRANSPORT_TIMING };
    for (const name of Object.keys(timing)) {
      if (!isTransportTiming(name))
        throw new Misuse(`this driver cannot override ${name}`);
      if (name === 'emitRetry') transportTiming[name] = budget(timing, name);
      else transportTiming[name] = count(timing, name);
    }
    const source = new BehaviorSubject<AccessToken | null>(
      AccessToken(text(args, 'token')),
    );
    token$ = source;
    // The tokens the client's refresher gives, one each time it is asked, and
    // none once they run out. The token it gives becomes the client's, as a
    // session pushes a renewed token into its source.
    const renewals =
      args['renewals'] === undefined ? undefined : [...texts(args, 'renewals')];
    const tokenRefresher =
      renewals === undefined
        ? undefined
        : async (): Promise<string | null> => {
            const renewed = renewals.shift();
            if (renewed === undefined) return null;
            source.next(AccessToken(renewed));
            return renewed;
          };
    transport = new HttpTransport({
      baseUrl: baseUrl(text(args, 'baseUrl')),
      token$: source,
      channels: texts(args, 'channels') as (keyof EventMap)[],
      ...(tokenRefresher === undefined ? {} : { tokenRefresher }),
      timing: transportTiming,
    });
    transport.state$.subscribe((state) => say({ state }));
    transport.errors$.subscribe((error) => say({ error: failure(error) }));
  },

  close() {
    opened().dispose();
  },

  'set-token'(args) {
    opened();
    token$!.next(AccessToken(text(args, 'token')));
  },

  listen(args) {
    const channel = text(args, 'channel');
    opened()
      .frames(channel as keyof EventMap)
      .subscribe((frame) => {
        // The suite's backend sends only frames BusFrame allows, and the driver's lines have none for a
        // refusal: a frame the transport refused is its bug, which ends the driver, uncaught.
        if (frame.payload instanceof Refused) {
          const { reason, member } = frame.payload.refusal;
          throw new Error(
            `the transport refused a frame on ${channel}: ${reason}, at its \`${member}\``,
          );
        }
        say({
          frame: {
            channel,
            payload: frame.payload,
            ...(frame.correlationId === undefined
              ? {}
              : { correlationId: frame.correlationId }),
            ...(frame.scope === undefined ? {} : { scope: frame.scope }),
            ...(frame.trace === undefined ? {} : { trace: frame.trace }),
          },
        });
      });
  },

  'subscribe-resource'(args) {
    const resource = identifier(args, 'resource', isResourceId);
    const release = opened().subscribeToResource(resource);
    held.set(resource, [...(held.get(resource) ?? []), release]);
  },

  'release-resource'(args) {
    const resource = text(args, 'resource');
    const release = held.get(resource)?.pop();
    if (!release) throw new Misuse(`nothing holds ${resource}`);
    release();
  },

  async emit(args) {
    const correlationId = optionalText(args, 'correlationId');
    const scope =
      args['scope'] === undefined
        ? undefined
        : identifier(args, 'scope', isResourceId);
    const subscribers = await madeIn(args, () =>
      opened().emit(
        text(args, 'channel') as keyof EventMap,
        object(args, 'payload') as EventMap[keyof EventMap],
        {
          ...(correlationId === undefined ? {} : { correlationId }),
          ...(scope === undefined ? {} : { scope }),
        },
      ),
    );
    return subscribers === undefined ? {} : { subscribers };
  },

  async request(args, id) {
    const caller = new AbortController();
    callers.set(id, caller);
    try {
      return await new Bus(opened(), DEFAULT_CLIENT_TIMING).request(
        text(args, 'operation') as BusOperationKey,
        object(args, 'payload') as EventMap[BusOperationKey],
        count(args, 'timeoutMs'),
        caller.signal,
      );
    } catch (error) {
      if (caller.signal.aborted && error === caller.signal.reason)
        throw new Abandoned();
      throw error;
    } finally {
      callers.delete(id);
    }
  },

  abandon(args) {
    const caller = callers.get(count(args, 'request'));
    if (!caller) throw new Misuse('no such request is unsettled');
    caller.abort();
  },

  put(args) {
    return contentTransport().putBinary(
      uploadOf(args, byteSourceOf(bytesOf(args))),
    );
  },

  upload(args, id) {
    return uploading(uploadOf(args, byteSourceOf(bytesOf(args))), id);
  },

  'upload-unsized'(args, id) {
    return uploading(uploadOf(args, unsized(args)), id);
  },

  /** `upload` of a file the driver writes and keeps, given as the `Blob` Node holds of it. */
  async 'upload-held'(args, id) {
    heldDirectory ??= mkdtempSync(join(tmpdir(), 'xynolog-wire-driver-'));
    const file = join(heldDirectory, text(args, 'file'));
    writeFileSync(file, bytesOf(args));
    heldFiles.set(text(args, 'file'), file);
    return uploading(uploadOf(args, await openAsBlob(file)), id);
  },

  'resize-held'(args) {
    writeFileSync(heldFile(args), bytesOf(args));
  },

  'put-representation'(args) {
    return contentTransport().putRepresentation(
      identifier(args, 'resource', isResourceId),
      furtherFile(args),
    );
  },

  'put-anchored-text'(args) {
    return contentTransport().putAnchoredText(
      identifier(args, 'resource', isResourceId),
      {
        file: byteSourceOf(bytesOf(args)),
        contentChecksum: text(args, 'contentChecksum'),
        ...(args['replaces'] === undefined
          ? {}
          : { replaces: text(args, 'replaces') }),
        ...(args['jobId'] === undefined
          ? {}
          : { jobId: identifier(args, 'jobId', isJobId) }),
        ...(args['attempt'] === undefined
          ? {}
          : { attempt: JobAttempt(count(args, 'attempt')) }),
        ...(args['language'] === undefined
          ? {}
          : { language: text(args, 'language') }),
        ...(args['instrument'] === undefined
          ? {}
          : { instrument: instruments(args, 'instrument') }),
      },
    );
  },

  'put-message'(args) {
    return contentTransport().putMessage(
      identifier(args, 'conversation', isConversationId),
      identifier(args, 'turn', isTurnId),
      {
        name: text(args, 'name'),
        format: text(args, 'format'),
        file: byteSourceOf(bytesOf(args)),
        ...(args['priorTurnId'] === undefined
          ? {}
          : { priorTurnId: identifier(args, 'priorTurnId', isTurnId) }),
        ...(args['runId'] === undefined
          ? {}
          : { runId: identifier(args, 'runId', isRunId) }),
        ...(args['instrument'] === undefined
          ? {}
          : { instrument: instruments(args, 'instrument') }),
      },
    );
  },

  'put-given-text'(args) {
    const madeAs = args['madeAs'];
    if (!isGivenTextKind(madeAs))
      throw new Misuse('madeAs must be a GivenTextKind');
    return contentTransport().putGivenText({
      madeAs,
      file: byteSourceOf(bytesOf(args)),
    });
  },

  async get(args) {
    const { data, contentType } = await contentTransport().getBinary(
      identifier(args, 'resource', isResourceId),
      readOf(args),
    );
    return {
      contentType,
      bytes: binaryText(data),
    };
  },

  async 'get-stream'(args) {
    const { stream, contentType } = await contentTransport().getBinaryStream(
      identifier(args, 'resource', isResourceId),
      readOf(args),
    );
    const chunks: Uint8Array[] = [];
    const reader = stream.getReader();
    for (;;) {
      const { value, done } = await reader.read();
      if (done) break;
      chunks.push(value);
    }
    return { contentType, bytes: Buffer.concat(chunks).toString('base64') };
  },

  graph(args) {
    return contentTransport().getResourceGraph(
      identifier(args, 'resource', isResourceId),
    );
  },

  annotations(args) {
    return contentTransport().getAnnotations(
      identifier(args, 'resource', isResourceId),
    );
  },

  conversation(args) {
    return contentTransport().getConversation(
      identifier(args, 'conversation', isConversationId),
    );
  },

  'conversation-run'(args) {
    return contentTransport().getConversationRun(
      identifier(args, 'conversation', isConversationId),
      identifier(args, 'run', isRunId),
    );
  },

  health() {
    return opened().healthCheck();
  },

  status() {
    return opened().getStatus();
  },

  'current-user'() {
    return opened().getCurrentUser();
  },

  'media-url'(args) {
    return opened().getMediaUrl(
      identifier(args, 'resource', isResourceId),
      text(args, 'checksum'),
    );
  },

  'protected-resource-metadata'() {
    return opened().getProtectedResourceMetadata();
  },

  // Answers after everything the transport reported before it: the suite's
  // way to know it has read every state the connection was in.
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
    const value: unknown = await operation(args, id);
    say({ id, ok: value === undefined ? null : value });
  } catch (error) {
    if (error instanceof Misuse) say({ id, misuse: error.message });
    else if (error instanceof Abandoned) say({ id, abandoned: true });
    else say({ id, error: failure(error) });
  }
}

// Exports only when the suite names an OTLP endpoint in the environment; the
// exporters read it themselves. The driver is the transport's, so it reports
// the transport's version.
if (ServiceEnvironmentVariable.OTEL_EXPORTER_OTLP_ENDPOINT in process.env)
  initObservabilityNode({
    serviceName: 'xynolog-conformance-driver',
    serviceVersion: manifest.version,
  });

const lines = createInterface({ input: process.stdin });
lines.on('line', (line) => void run(line));
lines.on('close', () => {
  transport?.dispose();
  if (heldDirectory !== undefined)
    rmSync(heldDirectory, { recursive: true, force: true });
  // Whatever it had not exported yet goes out before it exits.
  void shutdownObservabilityNode().finally(() => process.exit(0));
});
say({ ready: true });
