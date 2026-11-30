/**
 * The TypeScript worker driver for the worker conformance suite
 * (protocol/conformance/worker). The suite starts it, sends it one operation per
 * line on stdin and reads what it did, and what it saw, one line at a time
 * from stdout; protocol/conformance/worker/README.md is the protocol.
 *
 * It reaches the worker's surface only as a worker's author does, through
 * what `@xynolog/sdk` and `@xynolog/core` export: `job.claim`, the claims it
 * returns, and the held jobs they hand out. Node runs this file as it is
 * (types stripped); `npm run typecheck:conformance` is its type check.
 *
 * As a worker's code does, it runs each job it is handed in a span of its
 * own, `job:{jobType}` carrying the job's id as `job.id`: opened where the
 * job is handed to it, and ended once it has settled the job. Everything it
 * does for the job it does in that span.
 */
import { createInterface } from 'node:readline';
import { BehaviorSubject } from 'rxjs';
import {
  DEFAULT_CLIENT_TIMING,
  DEFAULT_TRANSPORT_TIMING,
  errorCodeOf,
  accessToken,
  baseUrl,
  faultOf,
  resourceId,
  type AccessToken,
  type ClaimOptions,
  type ClientTiming,
  type JobFilter,
  type RetryBudget,
  type TransportTiming,
  type components,
} from '@xynolog/core';
import type { TraceCarrier } from '@xynolog/core';
import {
  SpanKind,
  getActiveTraceparent,
  withSpan,
  withTraceparent,
} from '@xynolog/observability';
import {
  initObservabilityNode,
  shutdownObservabilityNode,
} from '@xynolog/observability/node';
import manifest from '../package.json' with { type: 'json' };
import {
  HttpContentTransport,
  HttpTransport,
  JOB_CLAIM_CHANNELS,
  JOB_COMMIT_CHANNELS,
  XynologClient,
  type ClaimsObservable,
  type HeldJob,
  type HeldMarkJob,
  type HeldYieldJob,
  type JobCheckpoint,
  type JobFailure,
} from '@xynolog/sdk';

type Arguments = Record<string, unknown>;

/** A class of a failure, as its own schema reads it. */
const isFailureClass = (
  value: unknown,
): value is NonNullable<JobFailure['failureClass']> =>
  faultOf('FailureClass', value) === undefined;

/** The suite sent something this driver cannot act on: the suite's mistake, never the worker's. */
class Misuse extends Error {}

const say = (line: components['schemas']['ConformanceDriverLine']): void => {
  process.stdout.write(`${JSON.stringify(line)}\n`);
};

function text(args: Arguments, name: string): string {
  const value = args[name];
  if (typeof value !== 'string') throw new Misuse(`${name} must be a string`);
  return value;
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

/** A failure as the protocol carries it: the SDK's code, and the status when a server stated one. */
function failure(error: unknown): components['schemas']['ConformanceFailure'] {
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

/** The entries of protocol/specs/src/client/timing.json that `ClaimOptions` holds. */
const CLAIM_TIMING = [
  'jobClaimTimeoutMs',
  'heldJobStallMs',
  'heldJobStallCheckMs',
  'markCommitTimeoutMs',
] as const satisfies readonly (keyof ClaimOptions)[];

type ClaimTiming = Pick<ClaimOptions, (typeof CLAIM_TIMING)[number]>;

const isClaimTiming = (name: string): name is keyof ClaimTiming =>
  CLAIM_TIMING.some((known) => known === name);

let transport: HttpTransport | undefined;
let client: XynologClient | undefined;
/** The claims' timing the case stated at `open`. */
let claimTiming: ClaimTiming = {};
let claims: ClaimsObservable | undefined;
/** The job the worker last came to hold, as its claims handed it out. */
let held: HeldJob | undefined;
/** The span the held job is run in: its trace, for what is done in it, and what ends it. */
let span: { trace: TraceCarrier | undefined; end: () => void } | undefined;

function opened(): XynologClient {
  if (!client) throw new Misuse('no transport is open');
  return client;
}

function claiming(): ClaimsObservable {
  if (!claims) throw new Misuse('the worker is not claiming');
  return claims;
}

function holding(): HeldJob {
  if (!held) throw new Misuse('the worker has held no job');
  return held;
}

/** Do `work` for the held job: in the job's span. */
function working<T>(work: (job: HeldJob) => T): T {
  const job = holding();
  return withTraceparent(span?.trace, () => work(job));
}

/** Settle the held job, and end its span once that is done, however it went. */
async function settling(
  settle: (job: HeldJob) => Promise<void>,
): Promise<void> {
  const ending = span;
  try {
    await working(settle);
  } finally {
    ending?.end();
  }
}

/** The checkpoint an operation states, when it states one. */
function checkpoint(args: Arguments): Partial<JobCheckpoint> {
  const units = args['completedUnits'];
  if (
    units !== undefined &&
    (!Array.isArray(units) ||
      !units.every((u): u is string => typeof u === 'string'))
  )
    throw new Misuse('completedUnits must be a list of strings');
  return {
    ...(units === undefined ? {} : { completedUnits: units }),
    // A case states a cursor as the wire carries one; the gateway holds it to the schema.
    ...(args['unitCursors'] === undefined
      ? {}
      : {
          unitCursors: object(args, 'unitCursors') as NonNullable<
            JobCheckpoint['unitCursors']
          >,
        }),
  };
}

const operations: Record<
  string,
  (args: Arguments) => Promise<unknown> | unknown
> = {
  open(args) {
    if (transport) throw new Misuse('a transport is already open');
    const timing = args['timing'] === undefined ? {} : object(args, 'timing');
    const clientTiming: ClientTiming = { ...DEFAULT_CLIENT_TIMING };
    const transportTiming: TransportTiming = { ...DEFAULT_TRANSPORT_TIMING };
    for (const name of Object.keys(timing)) {
      if (isClientTiming(name)) clientTiming[name] = count(timing, name);
      else if (isTransportTiming(name)) {
        if (name === 'emitRetry') transportTiming[name] = budget(timing, name);
        else transportTiming[name] = count(timing, name);
      } else if (isClaimTiming(name)) claimTiming[name] = count(timing, name);
      else throw new Misuse(`this driver cannot override ${name}`);
    }
    const commits = args['commits'] ?? false;
    if (typeof commits !== 'boolean')
      throw new Misuse('commits must be a boolean');
    const token$ = new BehaviorSubject<AccessToken | null>(
      accessToken(text(args, 'token')),
    );
    transport = new HttpTransport({
      baseUrl: baseUrl(text(args, 'baseUrl')),
      token$,
      // What a worker's stream names for its claims, and for its commits when
      // it will make any, and no more: this worker awaits nothing else.
      channels: commits
        ? [...JOB_CLAIM_CHANNELS, ...JOB_COMMIT_CHANNELS]
        : JOB_CLAIM_CHANNELS,
      timing: transportTiming,
    });
    client = new XynologClient(
      transport,
      new HttpContentTransport(transport),
      transport,
      { timing: clientTiming },
    );
    transport.state$.subscribe((state) => say({ state }));
    transport.errors$.subscribe((error) => say({ error: failure(error) }));
  },

  // A worker that stops: a job it still holds is failed first.
  async close() {
    await claims?.stop();
    opened().dispose();
  },

  'subscribe-resource'(args) {
    opened().transport.subscribeToResource(resourceId(text(args, 'resource')));
  },

  claim(args) {
    if (claims) throw new Misuse('the worker is already claiming');
    const accepts = args['accepts'];
    if (!Array.isArray(accepts))
      throw new Misuse('accepts must be a list of filters');
    const worker = opened().job.claim({
      // A case states its filters as the wire carries them; the gateway holds the claim to the schema.
      accepts: accepts as JobFilter[],
      ...claimTiming,
    });
    claims = worker;
    worker.refused$.subscribe((refusal) =>
      say({
        refused: {
          ...(refusal.code === null ? {} : { code: refusal.code }),
          detail: refusal.message,
        },
      }),
    );
    worker.stalled$.subscribe((stall) => say({ stalled: stall.jobId }));
    worker.subscribe({
      next: (job) => {
        held = job;
        // Opened here, where the claims hand the job over, and held open until the job is settled.
        void withSpan(
          `job:${job.jobType}`,
          () =>
            new Promise<void>((end) => {
              span = { trace: getActiveTraceparent(), end };
            }),
          { kind: SpanKind.CONSUMER, attrs: { 'job.id': job.jobId } },
        );
        job.cancelled.addEventListener(
          'abort',
          () => say({ signalled: job.jobId }),
          { once: true },
        );
        say({ claimed: job.record });
      },
      error: (error) => say({ error: failure(error) }),
    });
  },

  async start() {
    await working((job) => job.start());
  },

  async progress(args) {
    const percentage = count(args, 'percentage');
    // A case states a progress message as the wire carries one.
    const message =
      args['message'] === undefined
        ? undefined
        : (object(args, 'message') as Parameters<
            HeldJob['progress']
          >[0]['message']);
    await working((job) =>
      job.progress({
        percentage,
        ...(message === undefined ? {} : { message }),
      }),
    );
  },

  async checkpoint(args) {
    const { completedUnits, unitCursors } = checkpoint(args);
    if (completedUnits === undefined)
      throw new Misuse('a checkpoint states the units finished');
    await working((job) =>
      job.checkpoint({
        completedUnits,
        ...(unitCursors === undefined ? {} : { unitCursors }),
      }),
    );
  },

  // The held job commits for itself: it cites its own id, and remembers what
  // the commit observed for its settle.
  async commit(args) {
    const annotations = args['annotations'];
    if (!Array.isArray(annotations))
      throw new Misuse('annotations must be a list of annotations');
    // A case states an annotation as the wire carries one; the gateway holds the commit to the schema.
    const resource = resourceId(text(args, 'resourceId'));
    await working((job) =>
      job.commit(resource, annotations as Parameters<HeldJob['commit']>[1]),
    );
  },

  // A completion is its verb's, so the verb is narrowed before the result is
  // given. A case states a result as the wire carries one, and the gateway
  // refuses one that is the other verb's.
  async complete(args) {
    const result = object(args, 'result');
    await settling((job) =>
      job.jobType === 'mark'
        ? job.complete(result as Parameters<HeldMarkJob['complete']>[0])
        : job.complete(result as Parameters<HeldYieldJob['complete']>[0]),
    );
  },

  async fail(args) {
    // A class is one the spec names, as its own schema reads it.
    const failureClass = args['failureClass'];
    if (failureClass !== undefined && !isFailureClass(failureClass))
      throw new Misuse(
        `failureClass is no class of a failure: ${JSON.stringify(failureClass)}`,
      );
    const said: JobFailure = {
      ...checkpoint(args),
      ...(failureClass === undefined ? {} : { failureClass }),
    };
    const error = text(args, 'error');
    await settling((job) => job.fail(error, said));
  },

  async cancel(args) {
    const reached = checkpoint(args);
    await settling((job) => job.cancel(reached));
  },

  vitals() {
    return claiming().vitals();
  },

  // Answers after everything the worker reported before it.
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

// Exports only when the suite names an OTLP endpoint in the environment. The
// driver is the SDK's, so it reports the SDK's version.
initObservabilityNode({
  serviceName: 'xynolog-conformance-driver',
  serviceVersion: manifest.version,
});

const lines = createInterface({ input: process.stdin });
lines.on('line', (line) => void run(line));
// The suite is done with this worker. It ends as a process that is killed
// ends: it says nothing more, of a job it holds or of anything else.
lines.on('close', () => {
  client?.dispose();
  // Whatever it had not exported yet goes out before it exits.
  void shutdownObservabilityNode().finally(() => process.exit(0));
});
say({ ready: true });
