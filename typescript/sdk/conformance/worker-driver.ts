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
 * job is handed to it, and ended once its attempt is over. Everything it
 * does for the job it does in that span, but for an operation given
 * `continuing`, which it runs in another trace, as a worker's code serving
 * something else runs it.
 */
import { createInterface } from 'node:readline';
import { BehaviorSubject } from 'rxjs';
import {
  errorCodeOf,
  AccessToken,
  baseUrl,
  faultOf,
  resourceId,
  ServiceEnvironmentVariable,
  type ClaimOptions,
  type HttpStatus,
  type JobReply,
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
  Worker,
  XynologClient,
  type ClaimsObservable,
  type HeldJob,
} from '@xynolog/sdk';
import {
  Misuse,
  count,
  instrument,
  listed,
  object,
  optional,
  reached,
  text,
  timingOf,
  typed,
  type Arguments,
} from './worker-arguments.ts';

const say = (line: components['schemas']['ConformanceDriverLine']): void => {
  process.stdout.write(`${JSON.stringify(line)}\n`);
};

/** A status as its own schema reads it. */
const isHttpStatus = (value: unknown): value is HttpStatus =>
  faultOf('HttpStatus', value) === undefined;

/** A failure as the protocol carries it: the SDK's code, and the status when a server stated one. */
function failure(error: unknown): components['schemas']['ConformanceFailure'] {
  const detail =
    error instanceof Error ? `${error.name}: ${error.message}` : String(error);
  const code = errorCodeOf(error);
  if (code === undefined) return { detail };
  const status = (error as { status?: unknown }).status;
  return {
    code,
    ...(isHttpStatus(status) ? { status } : {}),
    detail,
  };
}

let client: XynologClient | undefined;
/** The waits a worker's claiming is told, as `open` stated them. */
let claimOptions: ClaimOptions = {};
/** The worker, from the first `claim` on: a later client is given it too. */
let worker: Worker | undefined;
let claims: ClaimsObservable | undefined;
/** The job the worker holds, until an operation ends it, and the span it is run in: its trace, for what is done in it, and what ends it. */
let held:
  | {
      readonly job: HeldJob;
      readonly trace: TraceCarrier | undefined;
      readonly end: () => void;
    }
  | undefined;

function opened(): XynologClient {
  if (!client) throw new Misuse('no transport is open');
  return client;
}

function claiming(): ClaimsObservable {
  if (!claims) throw new Misuse('the worker is not claiming');
  return claims;
}

function made(): Worker {
  if (!worker) throw new Misuse('no worker was made');
  return worker;
}

function holding(): NonNullable<typeof held> {
  if (!held) throw new Misuse('the worker holds no job');
  return held;
}

/** The trace an operation states it is run in, `continuing`, when it states one. */
function continuing(args: Arguments): TraceCarrier | undefined {
  if (args['continuing'] === undefined) return undefined;
  const carrier = { traceparent: text(args, 'continuing') };
  if (faultOf('TraceCarrier', carrier) !== undefined)
    throw new Misuse(
      `continuing is no W3C traceparent: ${JSON.stringify(carrier.traceparent)}`,
    );
  return carrier;
}

/**
 * Do `work` for a held job: in the job's span, or for an operation given
 * `continuing`, in a span of its own, `elsewhere`, whose parent is that
 * trace, and which carries no `job.id`.
 */
function working<T>(
  { job, trace }: NonNullable<typeof held>,
  elsewhere: TraceCarrier | undefined,
  work: (job: HeldJob) => Promise<T>,
): Promise<T> {
  return elsewhere === undefined
    ? withTraceparent(trace, () => work(job))
    : withTraceparent(elsewhere, () => withSpan('elsewhere', () => work(job)));
}

/** End the held job, and its span once that is done, however it went: what the queue answered. */
async function settling(
  elsewhere: TraceCarrier | undefined,
  settle: (job: HeldJob) => Promise<JobReply>,
): Promise<JobReply> {
  const ending = holding();
  held = undefined;
  try {
    return await working(ending, elsewhere, settle);
  } finally {
    ending.end();
  }
}

const operations: Record<
  string,
  (args: Arguments) => Promise<unknown> | unknown
> = {
  open(args) {
    // A client that was open is closed first, as the client of a worker whose
    // token is gone: its claims go with it, and the worker, with the job it
    // holds, does not.
    claims = undefined;
    client?.dispose();
    const timing = timingOf(
      args['timing'] === undefined ? {} : object(args, 'timing'),
    );
    claimOptions = timing.claims;
    const commits = args['commits'] ?? false;
    if (typeof commits !== 'boolean')
      throw new Misuse('commits must be a boolean');
    const token$ = new BehaviorSubject<AccessToken | null>(
      AccessToken(text(args, 'token')),
    );
    const transport = new HttpTransport({
      baseUrl: baseUrl(text(args, 'baseUrl')),
      token$,
      // What a worker's stream names for its claims, and for its commits when
      // it will make any, and no more: this worker awaits nothing else.
      channels: commits
        ? [...JOB_CLAIM_CHANNELS, ...JOB_COMMIT_CHANNELS]
        : JOB_CLAIM_CHANNELS,
      timing: timing.transport,
    });
    client = new XynologClient(
      transport,
      new HttpContentTransport(transport),
      transport,
      { timing: timing.client },
    );
    transport.state$.subscribe((state) => say({ state }));
    transport.errors$.subscribe((error) => say({ error: failure(error) }));
  },

  // A worker that stops: what it still holds is let go of first.
  async close() {
    await claims?.stop();
    opened().dispose();
  },

  'subscribe-resource'(args) {
    opened().transport.subscribeToResource(resourceId(text(args, 'resource')));
  },

  claim(args) {
    if (claims) throw new Misuse('the worker is already claiming');
    if (args['accepts'] !== undefined)
      worker = new Worker(
        listed('JobFilter', args, 'accepts'),
        optional('Engine', args, 'engine'),
        optional('InferenceLimits', args, 'limits'),
      );
    const claiming = opened().job.claim(made(), claimOptions);
    claims = claiming;
    claiming.refused$.subscribe((refusal) =>
      say({
        refused: {
          ...(refusal.code === null ? {} : { code: refusal.code }),
          detail: refusal.message,
        },
      }),
    );
    claiming.stalled$.subscribe((stall) => say({ stalled: stall.jobId }));
    claiming.subscribe({
      next: (job) => {
        // Opened here, where the claims hand the job over, and held open until its attempt is over.
        void withSpan(
          `job:${job.jobType}`,
          () =>
            new Promise<void>((end) => {
              held = { job, trace: getActiveTraceparent(), end };
            }),
          { kind: SpanKind.CONSUMER, attrs: { 'job.id': job.jobId } },
        );
        say({ claimed: { ...job.record, description: job.description } });
        const signalled = () => say({ signalled: job.jobId });
        // A stop asked for before the claim has aborted it already, and an aborted signal calls no new listener.
        if (job.cancelled.aborted) signalled();
        else job.cancelled.addEventListener('abort', signalled, { once: true });
      },
      error: (error) => say({ error: failure(error) }),
    });
  },

  limits(args) {
    made().setLimits(typed('InferenceLimits', args['limits'], 'limits'));
  },

  async progress(args) {
    const percentage = count(args, 'percentage');
    const message = optional('JobProgressMessage', args, 'message');
    await working(holding(), continuing(args), (job) =>
      job.progress({
        percentage,
        ...(message === undefined ? {} : { message }),
      }),
    );
  },

  async checkpoint(args) {
    const { completedUnits, unitCursors } = reached(args);
    if (completedUnits === undefined)
      throw new Misuse('a checkpoint states the units finished');
    await working(holding(), continuing(args), (job) =>
      job.checkpoint({
        completedUnits,
        ...(unitCursors === undefined ? {} : { unitCursors }),
      }),
    );
  },

  // The held job commits for itself: it cites its own id.
  async commit(args) {
    const resource = resourceId(text(args, 'resourceId'));
    const annotations = listed('Annotation', args, 'annotations');
    const using = instrument(args);
    await working(holding(), continuing(args), (job) =>
      job.commit(resource, annotations, using),
    );
  },

  // A completion is its verb's, so the verb is narrowed before the result is given.
  complete(args) {
    const { result } = args;
    const using = instrument(args);
    return settling(continuing(args), (job) =>
      job.jobType === 'mark'
        ? job.complete(typed('MarkJobResult', result, 'result'), using)
        : job.complete(typed('YieldJobResult', result, 'result'), using),
    );
  },

  fail(args) {
    const failureClass = optional('FailureClass', args, 'failureClass');
    const error = text(args, 'error');
    const said = {
      ...reached(args),
      ...(failureClass === undefined ? {} : { failureClass }),
    };
    const using = instrument(args);
    return settling(continuing(args), (job) => job.fail(error, said, using));
  },

  release(args) {
    const got = reached(args);
    const using = instrument(args);
    return settling(continuing(args), (job) => job.release(got, using));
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

// Exports only when the suite names an OTLP endpoint in the environment; the
// exporters read it themselves. The driver is the SDK's, so it reports the
// SDK's version.
if (ServiceEnvironmentVariable.OTEL_EXPORTER_OTLP_ENDPOINT in process.env)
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
