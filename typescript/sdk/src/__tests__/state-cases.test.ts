/**
 * The state units against protocol/specs/src/client/state-units.json.
 *
 * Each case is run as the table states it: its units are built over a
 * scripted transport, driven step by step, and held to what the case says they
 * hold and said. What the table may say is held by
 * .github/scripts/checks/check-state-unit-cases.mjs; what a case cannot say, the axioms,
 * each unit's own test holds.
 */

import {
  afterEach,
  beforeEach,
  describe,
  expect,
  it,
  vi,
  inject,
} from 'vitest';
import { Subject, type Observable } from 'rxjs';
import {
  annotationId,
  type AnnotationId,
  type BusOperationKey,
  type components,
  DEFAULT_CLIENT_TIMING,
  errorCodeOf,
  type EventMap,
  faultOf,
  type GenerationJobParams,
  jobId,
  type JobRunning,
  type MarkJobParams,
  resourceId,
  type StateUnit,
  userId,
  type Watched,
} from '@xynolog/core';
import type { XynologClient } from '../client';
import {
  createTestClient,
  refuseUnscriptedOperation,
  type FaultAction,
  type FaultyTransport,
  type TestClientOptions,
} from '../testing';
import {
  createBeckonStateUnit,
  createHoverDwell,
  type BeckonStateUnit,
  type HoverDwell,
} from '../state/flows/beckon-state-unit';
import {
  createGatherStateUnit,
  type GatherStateUnit,
} from '../state/flows/gather-state-unit';
import {
  createJobsStateUnit,
  type JobsStateUnit,
} from '../state/flows/jobs-state-unit';
import {
  createMarkStateUnit,
  type MarkStateUnit,
} from '../state/flows/mark-state-unit';
import {
  createMatchStateUnit,
  type MatchStateUnit,
} from '../state/flows/match-state-unit';
import {
  createYieldStateUnit,
  type YieldStateUnit,
} from '../state/flows/yield-state-unit';
import {
  createSearchPipeline,
  type SearchPipeline,
} from '../state/lib/search-pipeline';
import {
  createSessionSignals,
  type SessionSignals,
} from '../session/session-signals';
import type { KbIdentityConflict, SessionEndReason } from '@xynolog/core';
import * as protocolData from '@xynolog/core/protocol-data';

const table = protocolData.clientStateUnits(inject('protocol'));
const surface = protocolData.clientSurface(inject('protocol'));
const timing = protocolData.clientTiming(inject('protocol'));

/** How many rounds a settle lets pass: enough for what any case sets going to run to its end, the clock held still. */
const SETTLE_TURNS = 200;

type JsonObject = { [key: string]: protocolData.Json };

/** The table's fixtures, by name. */
const FIXTURES: { [name: string]: protocolData.Json } = table.fixtures;
const TIMING = new Map(timing.timing.map(({ name, value }) => [name, value]));

// ── Reading the table ───────────────────────────────────────────────────

function text(value: protocolData.Json | undefined, what: string): string {
  if (typeof value !== 'string')
    throw new Error(`${what} is not a string: ${JSON.stringify(value)}`);
  return value;
}

function object(
  value: protocolData.Json | undefined,
  what: string,
): JsonObject {
  if (value === null || typeof value !== 'object' || Array.isArray(value))
    throw new Error(`${what} is not an object: ${JSON.stringify(value)}`);
  return value;
}

function count(value: protocolData.Json | undefined, what: string): number {
  if (typeof value !== 'number')
    throw new Error(`${what} is not a number: ${JSON.stringify(value)}`);
  return value;
}

function isGatherAnnotationOptions(
  value: unknown,
): value is components['schemas']['GatherAnnotationOptions'] {
  return faultOf('GatherAnnotationOptions', value) === undefined;
}

function gatherAnnotationOptions(
  value: protocolData.Json,
): components['schemas']['GatherAnnotationOptions'] {
  if (!isGatherAnnotationOptions(value))
    throw new Error(
      `options are not GatherAnnotationOptions: ${JSON.stringify(value)}`,
    );
  return value;
}

function isKbIdentityConflict(value: unknown): value is KbIdentityConflict {
  return faultOf('KbIdentityConflict', value) === undefined;
}

function kbIdentityConflict(value: protocolData.Json): KbIdentityConflict {
  if (!isKbIdentityConflict(value))
    throw new Error(
      `the conflict is not a KbIdentityConflict: ${JSON.stringify(value)}`,
    );
  return value;
}

/** `value` with each `{"$fixture": name}` replaced by the table's fixture. */
function resolved(value: protocolData.Json): protocolData.Json {
  if (Array.isArray(value)) return value.map(resolved);
  if (value === null || typeof value !== 'object') return value;
  const keys = Object.keys(value);
  if (keys.length === 1 && keys[0] === '$fixture') {
    const name = text(value['$fixture'], "a fixture's name");
    const fixture = FIXTURES[name];
    if (fixture === undefined)
      throw new Error(`the table has no fixture ${name}`);
    return resolved(fixture);
  }
  return Object.fromEntries(
    keys.map((key) => [key, resolved(value[key] as protocolData.Json)]),
  );
}

/** A duration as the table states it, in milliseconds: a number, or a timing of protocol/specs/src/client/timing.json scaled and moved. */
function durationMs(
  value: protocolData.ClientStateUnitsPass | undefined,
): number {
  if (typeof value === 'number') return value;
  if (value === undefined) throw new Error('a duration is not stated');
  const base = TIMING.get(value.timing);
  if (base === undefined)
    throw new Error(
      `${value.timing} is no timing of protocol/specs/src/client/timing.json`,
    );
  if (typeof base !== 'number')
    throw new Error(`${value.timing} is no duration`);
  const times = value.times === undefined ? 1 : value.times;
  const plus = value.plusMs === undefined ? 0 : value.plusMs;
  return base * times + plus;
}

// ── What a case searches with ───────────────────────────────────────────

/** What a case's search pipeline searches with: it records each query it is asked, and gives each the answers a step gives it. */
class Searches {
  readonly asked: Array<{
    query: string;
    answers: Subject<string[] | undefined>;
  }> = [];

  search(query: string): Observable<string[] | undefined> {
    const answers = new Subject<string[] | undefined>();
    this.asked.push({ query, answers });
    return answers;
  }

  /** Answer the `nth` query: its results, or none for one still on its way. One that was abandoned has nobody to give it to. */
  answer(nth: number, results: string[] | undefined): void {
    const asked = this.asked[nth];
    if (asked === undefined) throw new Error(`query #${nth} was not asked`);
    asked.answers.next(results);
  }
}

// ── The units, as a case drives and reads them ──────────────────────────

/** What a case calls a method with: its arguments by the method's parameter names. */
type Args = JsonObject;

/** A unit's methods by name, each as a case calls it: every public method but `dispose`, which is a step of its own. */
type Methods<U> = {
  [
    M in keyof U as U[M] extends (...args: never[]) => unknown
      ? M extends 'dispose'
        ? never
        : M
      : never
  ]: (args: Args) => void;
};

/** A unit's states by the table's name for each: `<member>$` here. */
type States<U> = {
  [M in keyof U as M extends `${infer Stem}$` ? Stem : never]: Watched<unknown>;
};

/** A unit made for a case: the unit, and its methods and states by the names the table uses. */
interface Played {
  unit: StateUnit;
  methods: Readonly<Record<string, (args: Args) => void>>;
  states: Readonly<Record<string, Watched<unknown>>>;
}

type Make = (
  client: XynologClient,
  searches: Searches,
  made: protocolData.ClientStateUnitsMadeValue,
) => Played;

const annotationOf = (args: Args): AnnotationId =>
  annotationId(text(args['annotationId'], 'annotationId'));

/**
 * How this SDK makes each unit, from the client and what the case
 * makes it from. Each unit's methods and states are listed in full: the
 * compiler holds each list to the unit's own interface.
 */
const MAKERS: Record<string, Make> = {
  match: (client) => {
    const unit: MatchStateUnit = createMatchStateUnit(client);
    return {
      unit,
      methods: {} satisfies Methods<MatchStateUnit>,
      states: {} satisfies States<MatchStateUnit>,
    };
  },
  beckon: (client, _searches, made) => {
    const unit: BeckonStateUnit = createBeckonStateUnit(
      client,
      resourceId(text(made['resourceId'], 'a resource')),
    );
    return {
      unit,
      methods: {
        focus: (args) => unit.focus(annotationOf(args)),
      } satisfies Methods<BeckonStateUnit>,
      states: {
        hoveredAnnotationId: unit.hoveredAnnotationId$,
      } satisfies States<BeckonStateUnit>,
    };
  },
  hoverDwell: (client, _searches, made) => {
    const unit: HoverDwell = createHoverDwell(
      (hovered) => client.beckon.hover(hovered),
      durationMs(made['delayMs']),
    );
    return {
      unit,
      methods: {
        enter: (args) => unit.enter(annotationOf(args)),
        leave: () => unit.leave(),
      } satisfies Methods<HoverDwell>,
      states: {} satisfies States<HoverDwell>,
    };
  },
  gather: (client, _searches, made) => {
    const unit: GatherStateUnit = createGatherStateUnit(
      client,
      resourceId(text(made['resourceId'], 'a resource')),
    );
    return {
      unit,
      methods: {
        gatherAnnotation: (args) =>
          unit.gatherAnnotation(
            annotationOf(args),
            args['options'] === undefined
              ? undefined
              : gatherAnnotationOptions(args['options']),
          ),
        gatherResource: (args) =>
          unit.gatherResource(
            resourceId(text(args['resourceId'], 'resourceId')),
          ),
      } satisfies Methods<GatherStateUnit>,
      states: {
        context: unit.context$,
        loading: unit.loading$,
        error: unit.error$,
        annotationId: unit.annotationId$,
        resourceContext: unit.resourceContext$,
        resourceLoading: unit.resourceLoading$,
        resourceError: unit.resourceError$,
      } satisfies States<GatherStateUnit>,
    };
  },
  search: (_client, searches, made) => {
    const unit: SearchPipeline<string> = createSearchPipeline(
      (query) => searches.search(query),
      {
        ...(made['debounceMs'] !== undefined
          ? { debounceMs: durationMs(made['debounceMs']) }
          : {}),
        ...(made['initialQuery'] !== undefined
          ? { initialQuery: text(made['initialQuery'], 'an initial query') }
          : {}),
      },
    );
    return {
      unit,
      methods: {
        setQuery: (args) => unit.setQuery(text(args['value'], 'value')),
      } satisfies Methods<SearchPipeline<string>>,
      states: { query: unit.query$, state: unit.state$ } satisfies States<
        SearchPipeline<string>
      >,
    };
  },
  yield: (client, _searches, made) => {
    const unit: YieldStateUnit = createYieldStateUnit(
      client,
      text(made['locale'], 'a locale'),
    );
    return {
      unit,
      methods: {
        // The generation's parameters are the wire's, as the case writes them.
        generate: (args) =>
          unit.generate(
            object(args['params'], 'params') as unknown as GenerationJobParams,
            args['stallDeadlineMs'] === undefined
              ? undefined
              : count(args['stallDeadlineMs'], 'stallDeadlineMs'),
          ),
        dismissProgress: () => unit.dismissProgress(),
      } satisfies Methods<YieldStateUnit>,
      states: {
        isGenerating: unit.isGenerating$,
        progress: unit.progress$,
        outcome: unit.outcome$,
        failure: unit.failure$,
        jobId: unit.jobId$,
      } satisfies States<YieldStateUnit>,
    };
  },
  mark: (client, _searches, made) => {
    const unit: MarkStateUnit = createMarkStateUnit(
      client,
      resourceId(text(made['resourceId'], 'a resource')),
    );
    return {
      unit,
      methods: {
        // The job's parameters are the wire's, as the case writes them.
        requestDelegate: (args) =>
          unit.requestDelegate(
            object(args['params'], 'params') as unknown as MarkJobParams,
          ),
        cancelPending: () => unit.cancelPending(),
        dismissProgress: () => unit.dismissProgress(),
      } satisfies Methods<MarkStateUnit>,
      states: {
        pendingAnnotation: unit.pendingAnnotation$,
        delegatingMotivation: unit.delegatingMotivation$,
        progress: unit.progress$,
        progressMotivation: unit.progressMotivation$,
        failure: unit.failure$,
        jobId: unit.jobId$,
      } satisfies States<MarkStateUnit>,
    };
  },
  jobs: (client, _searches, made) => {
    const unit: JobsStateUnit = createJobsStateUnit(
      client,
      made['resourceId'] === undefined
        ? undefined
        : resourceId(text(made['resourceId'], 'a resource')),
    );
    return {
      unit,
      methods: {} satisfies Methods<JobsStateUnit>,
      states: { state: unit.state$ } satisfies States<JobsStateUnit>,
    };
  },
  sessionSignals: () => {
    const unit: SessionSignals = createSessionSignals();
    return {
      unit,
      methods: {
        notifySessionEnded: (args) =>
          unit.notifySessionEnded(
            text(args['reason'], 'reason') as SessionEndReason,
          ),
        notifyPermissionDenied: (args) =>
          unit.notifyPermissionDenied(
            args['detail'] === null ? null : text(args['detail'], 'detail'),
          ),
        notifyKbIdentityConflict: (args) =>
          unit.notifyKbIdentityConflict(
            kbIdentityConflict(object(args['conflict'], 'conflict')),
          ),
        acknowledgeSessionEnded: () => unit.acknowledgeSessionEnded(),
        acknowledgePermissionDenied: () => unit.acknowledgePermissionDenied(),
        acknowledgeKbIdentityConflict: () =>
          unit.acknowledgeKbIdentityConflict(),
      } satisfies Methods<SessionSignals>,
      states: {
        sessionEnded: unit.sessionEnded$,
        permissionDenied: unit.permissionDenied$,
        kbIdentityConflict: unit.kbIdentityConflict$,
      } satisfies States<SessionSignals>,
    };
  },
};

// ── The transport ───────────────────────────────────────────────────────

const JOB_RUNNING: JobRunning = {
  status: 'running',
  metadata: {
    id: jobId('job-1'),
    type: 'mark',
    userId: userId('did:web:example.org:users:alice'),
    created: '2026-10-01T00:00:00.000Z',
    revision: 2,
    retryCount: 0,
    maxRetries: 1,
  },
  params: { resourceId: resourceId('res-1'), motivation: 'highlighting' },
  startedAt: '2026-10-01T00:00:01.000Z',
  progress: {},
};

function jobs(operation: BusOperationKey): unknown {
  switch (operation) {
    case 'job:create':
      return { jobId: 'job-1' };
    case 'job:status-requested':
      return JOB_RUNNING;
    default:
      return refuseUnscriptedOperation(operation);
  }
}

/** The transport a case states. Its stream carries what a client's does: the replies and the broadcasts, never the requests. */
function transportOf(
  stated: protocolData.ClientStateUnitsCasesItem['transport'],
): NonNullable<TestClientOptions['transport']> {
  const answers = stated.answers;
  const delay = stated.delayMs;
  const schedule: FaultAction[] =
    delay === undefined ? [] : [{ kind: 'delay', ms: durationMs(delay) }];
  switch (answers) {
    case 'never':
      if (delay !== undefined)
        throw new Error('a transport that never answers holds no reply');
      // The reply this answers with is dropped on its way, and a step answers instead.
      return {
        schedule: [{ kind: 'drop-reply' }],
        makeResponse: () => undefined,
      };
    case 'refuses':
      return { schedule };
    case 'jobs':
      return { schedule, makeResponse: jobs };
    default:
      throw new Error(`no transport answers ${answers}`);
  }
}

// ── What a unit holds, as the wire writes it ────────────────────────────

/** An error as the wire writes it: its code, where it has one, and its message. */
class WrittenError {
  constructor(readonly stated: { code?: string; message: string }) {}

  toJSON(): { code?: string; message: string } {
    return this.stated;
  }
}

type Written =
  | null
  | boolean
  | number
  | string
  | WrittenError
  | Written[]
  | { [key: string]: Written };

/** What a state holds, as the wire writes it. */
function wire(held: unknown): Written {
  if (held instanceof Error) {
    const code = errorCodeOf(held);
    return new WrittenError({
      ...(code === undefined ? {} : { code }),
      message: held.message,
    });
  }
  if (held === undefined)
    throw new Error('it holds undefined, where none is null');
  if (Array.isArray(held)) return held.map(wire);
  if (held !== null && typeof held === 'object')
    return Object.fromEntries(
      Object.entries(held)
        .filter(([, value]) => value !== undefined)
        .map(([key, value]) => [key, wire(value)]),
    );
  return JSON.parse(JSON.stringify(held)) as protocolData.Json;
}

/** Whether `actual` is what `expected` states: exactly, but where `$has` asks only for some members, and of an error, wherever it is, only what is stated. */
function matches(expected: protocolData.Json, actual: Written): boolean {
  if (actual instanceof WrittenError) {
    const written: { [key: string]: string | undefined } = actual.stated;
    return Object.entries(object(expected, 'a statement of an error')).every(
      ([key, value]) => written[key] === value,
    );
  }
  if (
    expected !== null &&
    typeof expected === 'object' &&
    !Array.isArray(expected)
  ) {
    const keys = Object.keys(expected);
    if (actual === null || typeof actual !== 'object' || Array.isArray(actual))
      return false;
    if (keys.length === 1 && keys[0] === '$has') {
      const has = object(expected['$has'], '$has');
      return Object.keys(has).every(
        (key) =>
          key in actual &&
          matches(has[key] as protocolData.Json, actual[key] as Written),
      );
    }
    const theirs = Object.keys(actual);
    return (
      keys.length === theirs.length &&
      keys.every(
        (key) =>
          key in actual &&
          matches(expected[key] as protocolData.Json, actual[key] as Written),
      )
    );
  }
  if (Array.isArray(expected)) {
    return (
      Array.isArray(actual) &&
      expected.length === actual.length &&
      expected.every((one, at) => matches(one, actual[at] as Written))
    );
  }
  return expected === actual;
}

function check(condition: boolean, message: () => string): asserts condition {
  if (!condition) throw new Error(message());
}

/** Whether a reader of `state` ends, as a state's readers do once its unit is disposed. */
function hasEnded(state: Watched<unknown>): boolean {
  let ended = false;
  state
    .subscribe({
      complete: () => {
        ended = true;
      },
    })
    .unsubscribe();
  return ended;
}

// ── A case, played ──────────────────────────────────────────────────────

/** Let what is ready run, and what that makes ready, without moving the clock. */
async function settle(): Promise<void> {
  for (let turn = 0; turn < SETTLE_TURNS; turn++)
    await vi.advanceTimersByTimeAsync(0);
}

interface Heard {
  channel: string;
  payload: unknown;
  correlationId: string | undefined;
}

/** The correlation id the `nth` request sent on a channel carried. */
function requestId(
  transport: FaultyTransport,
  named: protocolData.ClientStateUnitsCorrelationIdObject,
): string | undefined {
  const channel = named.sent;
  const nth = named.nth;
  const sent = transport.requestLog.filter(
    (entry) => entry.channel === channel,
  );
  const entry = sent[nth];
  check(
    entry !== undefined,
    () => `request #${nth} on ${channel} was not sent`,
  );
  return entry.correlationId;
}

/** An envelope carrying `correlationId`, or none when the step states none. */
const envelopeOf = (
  correlation: string | undefined,
): { correlationId: string } | undefined =>
  correlation === undefined ? undefined : { correlationId: correlation };

interface World {
  client: XynologClient;
  transport: FaultyTransport;
  searches: Searches;
  units: Record<string, Played>;
  heard: Heard[];
}

function unitOf(world: World, name: string): Played {
  const unit = world.units[name];
  if (unit === undefined) throw new Error(`the case made no unit ${name}`);
  return unit;
}

function stateOf(world: World, name: string, member: string): Watched<unknown> {
  const state = unitOf(world, name).states[member];
  if (state === undefined) throw new Error(`${name} has no state ${member}`);
  return state;
}

/** Perform one step. Returns how much of what was heard has been checked. */
async function perform(
  step: protocolData.ClientStateUnitsStepsItem,
  world: World,
  told: number,
): Promise<number> {
  const { client, transport, searches, heard } = world;
  if (step === 'settle') {
    await settle();
    return told;
  }
  if ('say' in step) {
    client.bus.emit(
      step.say as keyof EventMap,
      resolved(
        object(step.payload, 'a payload'),
      ) as unknown as EventMap[keyof EventMap],
      envelopeOf(step.correlationId),
    );
  } else if ('deliver' in step) {
    // The test transport hands what it is sent on a channel that is no request to the client's stream, as the wire does another participant's.
    void transport.emit(
      step.deliver as keyof EventMap,
      resolved(
        object(step.payload, 'a payload'),
      ) as unknown as EventMap[keyof EventMap],
      envelopeOf(step.correlationId),
    );
  } else if ('answer' in step) {
    const asked = requestId(transport, { sent: step.answer, nth: step.nth });
    void transport.emit(
      step.reply as keyof EventMap,
      resolved(
        object(step.payload, 'a payload'),
      ) as unknown as EventMap[keyof EventMap],
      asked === undefined ? undefined : { correlationId: asked },
    );
  } else if ('queueReply' in step) {
    transport.queueReply(
      step.queueReply as BusOperationKey,
      resolved(step.response),
    );
  } else if ('invoke' in step) {
    const method = unitOf(world, step.of).methods[step.invoke];
    if (method === undefined)
      throw new Error(`${step.of} has no method ${step.invoke}`);
    method(object(resolved(step.args), 'args'));
  } else if ('pass' in step) {
    // What is ready runs at the time it became ready, before the clock moves; what falls due runs to its end.
    await settle();
    await vi.advanceTimersByTimeAsync(durationMs(step.pass));
    await settle();
  } else if ('reopen' in step) {
    transport.state$.next('reconnecting');
    transport.state$.next('open');
  } else if ('dispose' in step) {
    unitOf(world, step.dispose).unit.dispose();
  } else if ('answerSearch' in step) {
    searches.answer(
      step.answerSearch,
      step.results === null ? undefined : step.results,
    );
  } else if ('searched' in step) {
    const queries = searches.asked.map((asked) => asked.query);
    check(
      matches(step.searched, queries),
      () => `the search was asked ${JSON.stringify(queries)}`,
    );
  } else if ('expect' in step) {
    for (const [name, members] of Object.entries(step.expect)) {
      for (const [member, value] of Object.entries(members)) {
        const held = stateOf(world, name, member).getValue();
        check(
          matches(resolved(value), wire(held)),
          () =>
            `${name}.${member} holds ${JSON.stringify(wire(held))}, not ${JSON.stringify(value)}`,
        );
      }
    }
  } else if ('sent' in step) {
    const channel = step.sent;
    const sent = transport.requestLog
      .filter((entry) => entry.channel === channel)
      .map((entry) => wire(entry.payload));
    if ('count' in step) {
      const stated = step.count;
      check(
        sent.length === stated,
        () =>
          `${sent.length} requests were sent on ${channel}, not ${JSON.stringify(stated)}`,
      );
    } else {
      check(
        matches(resolved(step.payloads), sent),
        () => `sent on ${channel}: ${JSON.stringify(sent)}`,
      );
    }
  } else if ('nothingSent' in step) {
    check(
      transport.requestLog.length === 0,
      () =>
        `requests were sent: ${JSON.stringify(transport.requestLog.map((entry) => entry.channel))}`,
    );
  } else if ('heard' in step) {
    await settle();
    const frames = heard.slice(told);
    const got = frames.map((frame) => ({
      channel: frame.channel,
      payload: wire(frame.payload),
      correlationId: frame.correlationId ?? null,
    }));
    const wanted = step.heard;
    check(
      wanted.length === frames.length,
      () => `heard ${JSON.stringify(got)}`,
    );
    frames.forEach((frame, at) => {
      const one = wanted[at];
      const correlation = one.correlationId;
      const expectedId =
        correlation === undefined || typeof correlation === 'string'
          ? correlation
          : requestId(transport, correlation);
      check(
        frame.channel === one.channel,
        () => `heard ${JSON.stringify(got)}`,
      );
      check(
        matches(resolved(one.payload), wire(frame.payload)),
        () => `heard ${JSON.stringify(got)}`,
      );
      check(
        frame.correlationId === expectedId,
        () => `heard ${JSON.stringify(got)}`,
      );
    });
    return heard.length;
  } else if ('ended' in step) {
    for (const [name, members] of Object.entries(step.ended)) {
      for (const member of members) {
        check(
          hasEnded(stateOf(world, name, member)),
          () => `${name}.${member} has not ended`,
        );
      }
    }
  } else if ('busDestroyed' in step) {
    check(
      client.bus.destroyed === step.busDestroyed,
      () =>
        `the client's bus is${client.bus.destroyed ? '' : ' not'} destroyed`,
    );
  } else {
    throw new Error('no step this runner performs');
  }
  return told;
}

async function play(
  stated: protocolData.ClientStateUnitsCasesItem,
): Promise<void> {
  const make = MAKERS[stated.unit];
  if (make === undefined)
    throw new Error(`this runner makes no ${stated.unit}`);
  const { client, transport } = createTestClient({
    timing: DEFAULT_CLIENT_TIMING,
    transport: transportOf(stated.transport),
  });
  for (const [operation, responses] of Object.entries(
    stated.transport.replies ?? {},
  )) {
    transport.queueReply(
      operation as BusOperationKey,
      ...responses.map(resolved),
    );
  }
  const searches = new Searches();
  const units: Record<string, Played> = {};
  for (const [name, given] of Object.entries(stated.made))
    units[name] = make(client, searches, given);
  const heard: Heard[] = [];
  // Taken now, before anything runs, so what is said from the moment the units are made is heard.
  const listening = (stated.listen ?? []).map((channel) =>
    client.bus.frames(channel as keyof EventMap).subscribe((frame) => {
      heard.push({
        channel,
        payload: frame.payload,
        correlationId: frame.correlationId,
      });
    }),
  );
  const world: World = { client, transport, searches, units, heard };
  let told = 0;
  try {
    for (const [at, step] of stated.steps.entries()) {
      try {
        told = await perform(step, world, told);
      } catch (broken) {
        throw new Error(
          `steps[${at}] ${JSON.stringify(step)}: ${broken instanceof Error ? broken.message : String(broken)}`,
          { cause: broken },
        );
      }
    }
  } finally {
    for (const unit of Object.values(units)) unit.unit.dispose();
    for (const listener of listening) listener.unsubscribe();
    await settle();
    client.dispose();
  }
}

// ── The tests ───────────────────────────────────────────────────────────

describe('the state units, against their cases', () => {
  beforeEach(() => {
    // The microtasks the test transport answers on stay real; the clock is held.
    vi.useFakeTimers({
      toFake: [
        'setTimeout',
        'clearTimeout',
        'setInterval',
        'clearInterval',
        'Date',
      ],
    });
  });
  afterEach(() => {
    vi.useRealTimers();
  });

  it('makes each unit the table has cases of, and no other', () => {
    // A unit the table states no case of (the cache, whose behaviour its own tables hold) needs no maker here.
    expect(new Set(Object.keys(MAKERS))).toEqual(
      new Set(table.cases.map((stated) => stated.unit)),
    );
  });

  it('runs only cases of units the names table has', () => {
    const named = new Set(surface.stateUnits.map((row) => row.unit));
    expect(
      table.cases
        .filter((stated) => !named.has(stated.unit))
        .map((stated) => stated.unit),
    ).toEqual([]);
  });

  it.each(
    table.cases.map(
      (stated) => [`${stated.unit}: ${stated.case}`, stated] as const,
    ),
  )('%s', async (_name, stated) => {
    await play(stated);
  });

  it('fails a case whose check is wrong', async () => {
    const match = table.cases.find((stated) => stated.unit === 'match');
    if (match === undefined) throw new Error('the table has no case of match');
    const told: protocolData.ClientStateUnitsCasesItem = structuredClone(match);
    told.steps = told.steps.map((step) =>
      step !== 'settle' && 'heard' in step ? { ...step, heard: [] } : step,
    );
    await expect(play(told)).rejects.toThrow(/heard/);
  });
});
