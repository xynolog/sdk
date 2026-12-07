/**
 * FaultyTransport — a seeded, scriptable `ITransport` simulator for the
 * liveness axioms. fast-check draws a fault
 * schedule; the transport applies one `FaultAction` per request-channel emit
 * and synthesizes replies from the `BUS_OPERATIONS` registry, so real
 * compositions (`Bus.request`, SWR caches, live queries) run unmodified against
 * generated wire behavior no hand-written test names.
 *
 * Home is core (not sdk/test-utils) for the same reason as
 * `assertStateUnitAxioms`: it needs only core types, and every layer —
 * including `http-transport`, below sdk — can consume it via
 * `@xynolog/core/testing` without a dependency cycle.
 *
 * Each frame emitted is relayed back in the trace it was sent under, the
 * active trace at the emit (`activeTrace`), as a gateway relays a frame in
 * the trace its sender put on it; a reply carries none. Each frame its
 * stream carries arrives as a frame a wire transport reads arrives: its
 * arrival is marked in the trace it was sent under (`arrived`, the
 * `bus.recv:{channel}` span `@xynolog/observability` registers), and it is
 * delivered in the trace that gives. So a job a claim is answered with is in
 * the trace its reply's arrival began when the installed tracer records that
 * span, as it is over the wire (WORKER-CONTRACT T1).
 *
 * Deterministic-by-construction: no `Date.now`, no randomness of its own —
 * all variation comes in through the schedule (fast-check owns the seed).
 * Time is real `setTimeout` at millisecond scale; properties pass a small
 * explicit `timeoutMs` to `Bus.request`, so nothing waits 30 s.
 */

import { BehaviorSubject, type Observable } from 'rxjs';
import { map } from 'rxjs/operators';
import { activeTrace, arrived } from './active-trace';
import { TransportError } from './errors';
import { KeptForFirstReader } from './kept-for-first-reader';
import type { BaseUrl } from './branded-types';
import { baseUrl as makeBaseUrl } from './branded-types';
import { TRACE_FIELD, USER_FIELD, type EventMap } from './bus-protocol';
import type { Frame } from './event-bus';
import type { ITransport } from './transport';
import { EventBus } from './event-bus';
import {
  BUS_OPERATIONS,
  REPLY_NAMES,
  type BusOperationKey,
} from './bus-operations';
import { asDeclared, type Refused } from './bus';
import { BusRequestError } from './bus-request';
import { RESOURCE_SCOPED_CHANNELS } from './bridged-channels';
import { isResourceScopedChannel } from './bridging';
import { relayFrames } from './relay-frames';
import type { FaultAction, RequestLogEntry } from './testing-kit';
import type {
  ConnectionState,
  ResourceId,
  Envelope,
  TraceCarrier,
} from './types';

export interface FaultyTransportConfig {
  /**
   * The global channels this transport is given, as a wire transport is
   * given its stream's: a frame of no scope reaches a reader only on one of
   * them, a request's echo and a reply included; it bridges them, beside the
   * resource-scoped channels, into a client's bus, answers `isSubscribed` for
   * them alone, and assumes none of its own. A full client's test gives it `BRIDGED_CHANNELS`; a worker's,
   * the reply channels it awaits and what its claims read
   * (`JOB_CLAIM_CHANNELS`).
   */
  channels: readonly (keyof EventMap)[];
  /**
   * The i-th request-channel emit applies `schedule[i % schedule.length]`.
   * Empty/omitted → every request delivers.
   */
  schedule?: readonly FaultAction[];
  /**
   * Synthesize the `response` value for a delivered reply. Return `undefined`
   * for a void ack (a reply that carries no `response`). Default:
   * `refuseUnscriptedOperation`, which throws a `TransportError` naming the
   * operation.
   */
  makeResponse?: (
    operation: BusOperationKey,
    payload: Record<string, unknown>,
  ) => unknown;
}

/**
 * The default `makeResponse`: refuse, rather than invent.
 *
 * A `() => ({})` default would answer every unscripted operation with a
 * SUCCESS whose every field is `undefined`. That is not a neutral default —
 * it is a fabricated reply, and it surfaces far from its cause (a caller doing
 * `result.engines.find(...)` reports `undefined is not a function`, naming
 * neither the operation nor the missing script). A shape-correct empty default
 * would be worse still: a hand-written mirror of a wire shape the spec owns,
 * carrying a fallback.
 *
 * So the default names the gap. A test that wants an answer scripts one via
 * `queueReply` or its own `makeResponse`.
 */
export function refuseUnscriptedOperation(operation: string): never {
  throw new TransportError(
    `No response scripted for bus operation "${operation}". ` +
      `Script one with transport.queueReply('${operation}', <response>) ` +
      `or pass a makeResponse that handles it.`,
    'error',
  );
}

function isOperation(channel: string): channel is BusOperationKey {
  return channel in BUS_OPERATIONS;
}

/** Stable request identity: channel + sorted payload minus per-issue fields.
 *  The correlation key is not among them — it rides the envelope, so the
 *  payload is stable across retries of the same request. */
export function retryKeyOf(
  channel: string,
  payload: Record<string, unknown>,
): string {
  const entries = Object.entries(payload)
    .filter(([k]) => k !== TRACE_FIELD && k !== USER_FIELD)
    .sort(([a], [b]) => (a < b ? -1 : 1));
  return `${channel} ${JSON.stringify(entries)}`;
}

export class FaultyTransport implements ITransport {
  readonly baseUrl: BaseUrl = makeBaseUrl('faulty://simulator');
  readonly state$ = new BehaviorSubject<ConnectionState>('open');
  private readonly failures = new KeptForFirstReader<TransportError>();
  /**
   * The failures `fail` reports. Of those reported before its first reader,
   * the latest `ERRORS_KEPT_FOR_FIRST_READER_COUNT` are kept for it, in the
   * order reported; what is still kept when the transport is disposed is
   * dropped.
   */
  readonly errors$: Observable<TransportError> = this.failures.said$;

  /** Every request-channel emit, in order — the L2 accounting surface. */
  readonly requestLog: RequestLogEntry[] = [];

  /** Every frame its stream carries, a request's echo and its reply included, as it arrived (`arrive`). */
  private readonly bus = new EventBus();
  private readonly channels: ReadonlySet<keyof EventMap>;
  /** The resources whose scopes are held, each with how many hold it. */
  private readonly scopeRefCounts = new Map<ResourceId, number>();
  private readonly schedule: readonly FaultAction[];
  private readonly makeResponse: (
    op: BusOperationKey,
    payload: Record<string, unknown>,
  ) => unknown;
  private readonly replyQueues = new Map<BusOperationKey, unknown[]>();
  private requestCount = 0;
  private readonly timers = new Set<ReturnType<typeof setTimeout>>();
  private disposed = false;

  constructor(cfg: FaultyTransportConfig) {
    this.channels = new Set(cfg.channels);
    this.schedule = cfg.schedule ?? [];
    this.makeResponse = cfg.makeResponse ?? refuseUnscriptedOperation;
  }

  /**
   * Queue responses for `op`, consumed FIFO — one per request that reaches
   * the simulated gateway — before falling back to `makeResponse`. The queue
   * scripts the GATEWAY; the fault schedule scripts the WIRE. Consequences,
   * deliberately: `duplicate-reply` replays one entry's body twice, and a
   * `drop-reply` still consumes its entry (the gateway answered; the wire ate
   * it) — so "first reply lost, the retry sees the NEXT page" is expressible.
   * `reject-emit` consumes nothing: that request never reached the gateway.
   *
   * Each entry is a `response`. A reply that names what it answers for beside
   * its response (`REPLY_NAMES`: the resource a context was gathered for, the
   * reference a search was for) takes that from its request, as a gateway's
   * does: a test queues the response alone.
   */
  queueReply(op: BusOperationKey, ...responses: unknown[]): void {
    const q = this.replyQueues.get(op) ?? [];
    q.push(...responses);
    this.replyQueues.set(op, q);
  }

  /**
   * Report `error` on `errors$`, as a transport reports a request the
   * gateway refused. A disposed transport reports nothing.
   */
  fail(error: TransportError): void {
    this.failures.say(error);
  }

  // ── Bus primitives ──────────────────────────────────────────────────────

  async emit<K extends keyof EventMap>(
    channel: K,
    payload: EventMap[K],
    envelope?: Envelope,
    _signal?: AbortSignal,
    held?: TraceCarrier,
  ): Promise<number | undefined> {
    // The double models exactly one connected participant, so a delivered
    // emit reports `1`; post-dispose it is inert and reports no count.
    if (this.disposed) return undefined;
    const name = channel as string;
    // The frame as it is relayed back: its envelope, and the trace it was sent
    // under, when there is one: the active trace, or else the one it was
    // given to be sent in.
    const trace = activeTrace() ?? held;
    const sent: Frame<EventMap[K]> =
      trace === undefined
        ? { ...envelope, payload }
        : { ...envelope, payload, trace };
    if (!isOperation(name)) {
      // Non-request channel: forward as it was sent (scoped or global).
      this.arrive(channel, sent);
      return 1;
    }

    const record = payload as Record<string, unknown>;
    const action: FaultAction =
      this.schedule.length === 0
        ? { kind: 'deliver' }
        : this.schedule[this.requestCount % this.schedule.length]!;
    this.requestCount += 1;
    this.requestLog.push({
      channel: name,
      action,
      correlationId: envelope?.correlationId,
      retryKey: retryKeyOf(name, record),
      // Copied at emit time, so a caller that mutates its own payload
      // afterwards cannot rewrite the log; nested objects are shared.
      payload: { ...record },
    });

    if (action.kind === 'reject-emit') {
      // Models a /bus/emit 4xx: the request never reaches the bus.
      throw new Error(
        `FaultyTransport: emit rejected by schedule (reject-emit) on ${name}`,
      );
    }

    // The request itself is observable (handlers-eye view) to a reader of a
    // transport given its channel, then the simulator plays gateway:
    // synthesize the registry reply per the action. The envelope rides along:
    // a handler watching this double must read the same frame it would across
    // a broker.
    this.arrive(channel, sent);

    // The gateway's answer is computed ONCE per request that reaches it —
    // the reply QUEUE scripts the gateway, the fault schedule scripts the
    // wire. So `duplicate-reply` replays the same body twice, and a
    // `drop-reply` still consumes its queue entry: the gateway answered, the
    // wire ate it.
    const queue = this.replyQueues.get(name);
    const response =
      queue && queue.length > 0
        ? queue.shift()
        : this.makeResponse(name, record);

    // A reply that names what it answers for names what its request did, as a
    // gateway's does. Refused here, where it rejects the emit, rather than in
    // the reply's own microtask, where nobody is awaiting it.
    const named: Record<string, unknown> = {};
    for (const property of REPLY_NAMES[name]) {
      if (record[property] === undefined) {
        throw new Error(
          `FaultyTransport: the reply to ${name} names "${property}", which this request does not state`,
        );
      }
      named[property] = record[property];
    }

    const reply = (): void => {
      if (this.disposed) return;
      const replyPayload =
        response === undefined ? { ...named } : { ...named, response };
      const resultChannel = BUS_OPERATIONS[name].result as keyof EventMap;
      // The key rides back on the envelope, never inside the reply payload.
      this.arrive(resultChannel, {
        correlationId: envelope?.correlationId,
        payload: replyPayload as EventMap[keyof EventMap],
      });
    };

    switch (action.kind) {
      case 'deliver':
        queueMicrotask(reply);
        break;
      case 'duplicate-reply':
        queueMicrotask(reply);
        queueMicrotask(reply);
        break;
      case 'delay': {
        const t = setTimeout(() => {
          this.timers.delete(t);
          reply();
        }, action.ms);
        this.timers.add(t);
        break;
      }
      case 'drop-reply':
        break;
    }
    return 1;
  }

  on<K extends keyof EventMap>(
    channel: K,
    handler: (payload: EventMap[K] | Refused) => void,
  ): () => void {
    const sub = this.stream(channel).subscribe(handler);
    return () => sub.unsubscribe();
  }

  stream<K extends keyof EventMap>(
    channel: K,
  ): Observable<EventMap[K] | Refused> {
    return this.frames(channel).pipe(map((frame) => frame.payload));
  }

  /**
   * The frames on the channel that a wire transport's stream would carry: one
   * of no scope on a channel this transport was given, and one of a
   * resource's scope on a resource-scoped channel while that scope is held.
   * Every other frame is dropped. A stream carries every scope it holds on
   * the one channel, so a reader of one resource's keeps that scope's
   * (`Bus.frames(channel, resourceId)`).
   *
   * A resource-scoped channel is read with no scope held, as a wire
   * transport reads it, and carries nothing until one is. Any other channel
   * not given is refused at the call, as `bus.unsubscribed`: a frame on it
   * could never arrive.
   */
  frames<K extends keyof EventMap>(
    channel: K,
  ): Observable<Frame<EventMap[K] | Refused>> {
    if (!this.channels.has(channel) && !isResourceScopedChannel(channel)) {
      throw new BusRequestError(
        `Transport is not subscribed to ${channel as string} — a frame on it can never arrive on this connection. Give the transport the channel.`,
        'bus.unsubscribed',
        { channel },
      );
    }
    return this.bus.channelStream(channel);
  }

  /**
   * Whether its stream carries a frame on `channel`, on `scope`: one of no
   * scope on a channel this transport was given, and one of a resource's
   * scope on a resource-scoped channel while that scope is held.
   */
  private carries(
    channel: keyof EventMap,
    scope: ResourceId | undefined,
  ): boolean {
    return scope === undefined
      ? this.channels.has(channel)
      : isResourceScopedChannel(channel) && this.scopeRefCounts.has(scope);
  }

  /**
   * A frame `frame`, sent under its `trace`, arriving on the stream: one the
   * stream does not carry reaches nobody, and one it carries has its arrival
   * marked (`arrived`) and is delivered in the trace that gives.
   */
  private arrive<K extends keyof EventMap>(
    channel: K,
    frame: Frame<EventMap[K]>,
  ): void {
    if (!this.carries(channel, frame.scope)) return;
    const { trace: sentUnder, ...sent } = frame;
    arrived(channel, frame.scope, sentUnder, (deliveredIn) => {
      this.bus.emitFrame(
        channel,
        deliveredIn === undefined ? sent : { ...sent, trace: deliveredIn },
      );
    });
  }

  /**
   * Whether the channels this transport was given name `channel`, as a wire
   * transport answers for its stream's global set: a request whose replies
   * they do not name fails at once, as `bus.unsubscribed`.
   */
  isSubscribed(channel: keyof EventMap): boolean {
    return this.channels.has(channel);
  }

  /**
   * Hold `resourceId`'s scope until the returned release, as a wire
   * transport holds it: each acquisition counts, distinct resources compose,
   * the scope is let go at its last release, and a release is idempotent.
   */
  subscribeToResource(resourceId: ResourceId): () => void {
    this.scopeRefCounts.set(
      resourceId,
      (this.scopeRefCounts.get(resourceId) ?? 0) + 1,
    );
    let released = false;
    return () => {
      if (released) return;
      released = true;
      const holds = this.scopeRefCounts.get(resourceId);
      // None once the transport is disposed, which let every scope go.
      if (holds === undefined) return;
      if (holds > 1) this.scopeRefCounts.set(resourceId, holds - 1);
      else this.scopeRefCounts.delete(resourceId);
    };
  }

  /**
   * Correlated-reply tracking, exposed for assertions: `Bus.request` registers
   * each cid here before its emit and releases on settle, so a test can pin
   * the tracked set at any point of a request's lifecycle. This double never
   * drops its stream, so it has nothing to replay, and tracking has no
   * behavioral effect.
   */
  readonly pendingReplies = new Set<string>();

  trackReply(correlationId: string): () => void {
    this.pendingReplies.add(correlationId);
    let released = false;
    return () => {
      if (released) return;
      released = true;
      this.pendingReplies.delete(correlationId);
    };
  }

  /**
   * Publish on `bus` what `frames` delivers on the channels this transport
   * was given and on the resource-scoped ones, as a wire transport's bridge
   * does: a resource's frame while its scope is held, with no scope, since
   * the relay carries none.
   */
  bridgeInto(bus: EventBus): void {
    relayFrames(
      this,
      {
        // A payload that is not its channel's is published as its refusal, as a wire transport's bridge does.
        emitFrame: (channel, frame) =>
          bus.emitFrame(channel, {
            ...frame,
            payload: asDeclared(channel, frame.payload, frame),
          }),
      },
      [...this.channels, ...RESOURCE_SCOPED_CHANNELS],
      // `EventBus.emitFrame` is synchronous, so this never fires.
      (channel, error) => {
        throw new Error(
          `FaultyTransport: the bridge of ${channel as string} failed`,
          { cause: error },
        );
      },
    );
  }

  // ── Lifecycle ───────────────────────────────────────────────────────────

  dispose(): void {
    if (this.disposed) return;
    this.disposed = true;
    this.scopeRefCounts.clear();
    for (const t of this.timers) clearTimeout(t);
    this.timers.clear();
    this.state$.next('closed');
    this.state$.complete();
    this.failures.end();
    // Completes every subject: in-flight busRequests resolve `bus.closed`.
    this.bus.destroy();
  }
}
