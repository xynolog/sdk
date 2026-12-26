/**
 * The typed bus over a transport: what a client hands out as `client.wire`,
 * as Rust's `xynolog::bus::Bus` (`client.wire()`) and Python's
 * `xynolog.bus.Bus` (`client.wire`) are. What it emits goes over the wire,
 * and what it reads is what the wire delivers. A client's own in-process
 * signals (`beckon:hover`, `mark:requested`, the selections) never cross the
 * wire: they are on the client's own bus, `client.bus`.
 *
 * Four verbs:
 *
 * - `emit` sends a frame on a channel.
 * - `frames` reads a channel's frames, each with its envelope, who emitted
 *   it and the trace its reader's work continues. A channel of a resource's
 *   scope is read for one resource: the read holds that resource's scope
 *   while it is read, and is given that resource's frames and no other's.
 *   Read with no resource, such a channel does not compile, and is refused
 *   when called; so is any other channel read for a resource. A frame the
 *   transport refused, or whose payload has a fault as its channel's, is
 *   told the reader in its place, as a `Refused` (`asDeclared`), and the
 *   frames after it follow.
 * - `request` sends an operation's request and awaits its reply.
 * - `answer` answers a request of an operation, for the service that holds
 *   it: on its result channel or its failure channel, under the request's
 *   correlation id (protocol/specs/src/bus/answer-cases.json).
 */

import { Observable, firstValueFrom, merge, race } from 'rxjs';
import { defaultIfEmpty, filter, map, take } from 'rxjs/operators';
import {
  CHANNEL_FACTS,
  STORED_EVENT_COMPONENTS,
  type ChannelFacts,
} from './bus-classification';
import { USER_FIELD, type EventMap } from './bus-protocol';
import type { Frame } from './event-bus';
import type {
  Delivered,
  ConnectionState,
  ResourceId,
  Fault,
  FrameRefusal,
  Envelope,
  TraceCarrier,
} from './types';
import {
  BUS_OPERATIONS,
  FAILURE_NAMES,
  type BusOperationKey,
} from './bus-operations';
import {
  BusRequestError,
  classifyFailureCode,
  type BusResult,
} from './bus-request';
import { TransportError } from './errors';
import { said } from './fault-said';
import { readOfShape, within, type Shape } from './required';
import type { components } from './types';
import type { ClientTiming } from './client-timing';
import type {
  ResourceScopedChannel,
  UnscopedChannel,
} from './bridged-channels';
import { isResourceScopedChannel } from './bridging';
import { continuing } from './active-trace';
import { isObject } from './type-guards';
import { uuidV4 } from './id-generation';
import { userId } from './identifiers';

/**
 * What a bus is built over: the part of a transport (`ITransport`) its three
 * verbs use. Every transport has it, and so can a bus in one process, which
 * delivers what it is sent without a wire.
 */
export interface BusPrimitive {
  /**
   * Matches `ITransport.emit`'s return: the subscriber count, absent when
   * there is none. A request ignores it — the reply channel is its ack — but
   * the primitive must stay assignable from every ITransport. A request gives
   * its emit a `signal` that aborts when its deadline falls due or its caller
   * abandons it, and the emit is given up then. A held job gives its emit
   * its `trace`, which it is sent in unless the active span is of that trace
   * (`ITransport.emit`).
   */
  emit<K extends keyof EventMap>(
    channel: K,
    payload: EventMap[K],
    envelope?: Envelope,
    signal?: AbortSignal,
    trace?: TraceCarrier,
  ): Promise<number | undefined>;
  /**
   * The ENVELOPE view: every frame the transport delivers on a channel,
   * whatever its scope, and in place of one it refused that names the
   * channel, its `Refused`, with the frame's scope. A request matches
   * its reply on `frame.correlationId`, which is why the key never needs to
   * enter a channel's domain type.
   * Required, not optional: every transport can answer it, and an optional
   * member here would be one interface in two dialects — the
   * capability-sniffing compatibility layer that a required `isSubscribed`
   * exists to rule out.
   */
  frames<K extends keyof EventMap>(
    channel: K,
  ): Observable<Frame<EventMap[K] | Refused>>;
  /** The payload view, DERIVED from `frames` so the two cannot disagree. */
  stream<K extends keyof EventMap>(
    channel: K,
  ): Observable<EventMap[K] | Refused>;
  /**
   * Connection state of the stream that carries replies. Required, not
   * optional: a request gates its emit on this — no correlated emit before
   * the reply path exists. Implementers back it with a `BehaviorSubject`, so
   * the current state arrives synchronously on subscribe; a bus that cannot
   * lose replies (in-process) reports `'open'` until disposal.
   */
  state$: Observable<ConnectionState>;
  /**
   * Correlated-reply retention, client side. A request registers its
   * correlationId here BEFORE emitting and calls the returned disposer on
   * every settle path; a wire transport includes the currently-tracked ids
   * as `pendingReplies` in each subscribe body, so a reply published while
   * the connection was down is replayed from the server's retention buffer
   * on reconnect. Required, not optional, for the reason `frames` and
   * `isSubscribed` are: an in-process bus that cannot lose a reply returns a
   * disposer that does nothing, and a request has one path.
   */
  trackReply(correlationId: string): () => void;
  /**
   * Whether this transport's receive path delivers `channel` — i.e. a reply
   * published there can actually reach this process. A transport whose
   * subscription set is narrowed (a worker subscribing only the reply
   * channels it awaits) answers from that set, so a request on a channel
   * outside it fails fast with `bus.unsubscribed` instead of burning its
   * timeout on a reply that could never arrive.
   *
   * REQUIRED. An in-process bus answers `true` for every channel,
   * because it delivers every emit — that is the true answer, not a stub.
   * An optional member would be a compatibility layer: a request would
   * branch on whether the method exists, so the check would run or not
   * according to which implementation it held rather than according to what
   * is true.
   *
   * Answers for the GLOBAL subscription set only. Correlated replies always
   * ride global channels, so a scope-only subscription cannot deliver one —
   * which is why a transport's `stream` refusal asks the wider question
   * (global OR any scope) separately rather than reusing this.
   *
   * Registry keys, not strings: asking about a channel `EventMap` does not
   * declare has no useful answer, and a request only ever asks about reply
   * channels it derived from the registry in the first place.
   */
  isSubscribed(channel: keyof EventMap): boolean;
  /**
   * Take one hold on a resource's scope; the returned disposer lets it go.
   * Holds of one resource are counted, and distinct resources compose on one
   * connection. A transport with no wire may deliver without scoping.
   */
  subscribeToResource(resourceId: ResourceId): () => void;
}

/**
 * A frame refused, in its place: by its transport, for a fault it has as
 * BusFrame, or by a typed read, for a fault its payload has as its channel's;
 * a member it lacks or one that is malformed. `refusal` is the refusal as
 * Protocol states it. A class, so that a reader of payloads (`EventBus.on`),
 * whatever their shape, and a reader of frames, tells one apart with
 * `instanceof`.
 */
export class Refused {
  constructor(readonly refusal: FrameRefusal) {}
}

/** What a typed read gives for each frame: the frame, or, in its place, its refusal. */
export type Heard<T> = Delivered<T> | Refused;

/**
 * What a payload on `channel` must be: a value of the component schema its
 * facts name (`CHANNEL_FACTS`), a `response` that is one, or an event of the
 * record in its stored form.
 */
function payloadShape(channel: keyof EventMap): Shape {
  const { shape }: ChannelFacts = CHANNEL_FACTS[channel];
  switch (shape.kind) {
    case 'schema':
      return { ref: shape.component };
    case 'envelope':
      return {
        kinds: ['object'],
        required: ['response'],
        members: { response: { ref: shape.component } },
      };
    case 'storedEvent':
      return {
        ref: STORED_EVENT_COMPONENTS[shape.enriched ? 'enriched' : 'stored'],
      };
    case 'void':
    case 'empty':
      return {};
  }
}

/** What is said of a payload on `channel` that has `fault`, in every SDK's words. */
const notTheChannels = (channel: string, fault: Fault): string =>
  `a payload on ${channel} is not that channel's: ${said(fault)}`;

/** What is said of a frame refused, in every SDK's words. */
const notTheFrames = ({ refusal }: Refused): string =>
  `a frame on ${refusal.channel} is not that channel's: ${said(refusal)}`;

/**
 * `payload` as `channel` types it, or the first fault it has as that
 * channel's, named from the payload. A stamp the gateway put on it that the
 * channel does not declare (its facts' `stamps`) is the bus's,
 * not the payload's, and is left out before the payload is held to its shape.
 * So is a member the table reads as absent: a failure's code that is none of
 * CommandError's recognized codes, which is read as a failure that states none;
 * and a member the table reads past, one the payload's schema does not name
 * where it says nothing of others.
 */
function readAs<K extends keyof EventMap>(
  channel: K,
  payload: unknown,
): { readonly payload: EventMap[K] } | { readonly fault: Fault } {
  const { stamps }: ChannelFacts = CHANNEL_FACTS[channel];
  const declared =
    typeof payload === 'object' && payload !== null && !Array.isArray(payload)
      ? Object.fromEntries(
          Object.entries(payload).filter(
            ([name]) => !name.startsWith('_') || stamps.includes(name),
          ),
        )
      : payload;
  const reading = readOfShape(payloadShape(channel), declared);
  return 'fault' in reading
    ? reading
    : { payload: reading.read as EventMap[K] };
}

/**
 * `payload` as `channel` types it (`readAs`): the rule every SDK's typed read
 * keeps. A payload with a fault as its channel's is not its channel's: its
 * frame's refusal is given in its place, naming the fault by its way from the
 * frame and carrying the frame's `scope` and `correlationId`, as every SDK's
 * typed read
 * gives one. A refusal, which a transport delivers in place of a frame it
 * refused, a bus it bridged into carries and a relay passes on, is one already.
 */
export function asDeclared<K extends keyof EventMap>(
  channel: K,
  payload: EventMap[K] | Refused,
  envelope: Envelope,
): EventMap[K] | Refused {
  if (payload instanceof Refused) return payload;
  const read = readAs(channel, payload);
  if ('fault' in read)
    return new Refused({
      channel,
      member: within('payload', read.fault.member),
      reason: read.fault.reason,
      payload,
      ...(envelope.scope !== undefined ? { scope: envelope.scope } : {}),
      ...(envelope.correlationId !== undefined
        ? { correlationId: envelope.correlationId }
        : {}),
    });
  return read.payload;
}

/** Whether its transport delivered `frame`, rather than refused it. */
function isDelivered<T>(frame: Frame<T | Refused>): frame is Frame<T> {
  return !(frame.payload instanceof Refused);
}

/**
 * What a typed read of `channel` gives for `frame`, one its transport carried:
 * the frame, its payload as `channel` types it, or its refusal when its
 * transport refused it or its payload is not that channel's. A program that
 * reads several channels as one stream, in the order they were delivered,
 * reads each frame as its channel's with it. A frame names its channel by the
 * read that gave it, and a refusal names its own: one that names another
 * channel throws a `TransportError` coded `error`.
 */
export function heard<K extends keyof EventMap>(
  channel: K,
  frame: Frame<EventMap[K] | Refused>,
): Heard<EventMap[K]> {
  if (
    frame.payload instanceof Refused &&
    frame.payload.refusal.channel !== channel
  ) {
    throw new TransportError(
      `a frame on ${frame.payload.refusal.channel} read as one on ${channel}`,
      'error',
    );
  }
  const declared = asDeclared(channel, frame.payload, frame);
  if (declared instanceof Refused) return declared;
  const stamped = (frame.payload as Record<string, unknown>)[USER_FIELD];
  return {
    payload: declared,
    ...(frame.correlationId !== undefined
      ? { correlationId: frame.correlationId }
      : {}),
    ...(frame.scope !== undefined ? { scope: frame.scope } : {}),
    ...(typeof stamped === 'string' ? { userId: userId(stamped) } : {}),
    ...(frame.trace !== undefined ? { trace: frame.trace } : {}),
  };
}

/**
 * `error` as a payload of `operation`'s failure channel: beside it, each
 * member the failure names (`FAILURE_NAMES`) as `request` states it. None
 * when `request` does not state one as the failure allows it.
 */
function failureOf<Op extends BusOperationKey>(
  operation: Op,
  request: unknown,
  error: Readonly<Record<string, unknown>>,
) {
  const names: readonly string[] = FAILURE_NAMES[operation];
  const stated: Readonly<Record<string, unknown>> = isObject(request)
    ? request
    : {};
  const read = readAs(BUS_OPERATIONS[operation].failure, {
    ...error,
    ...Object.fromEntries(
      names
        .filter((name) => name in stated)
        .map((name) => [name, stated[name]]),
    ),
  });
  return 'fault' in read ? undefined : read.payload;
}

/** Fails with the signal's reason when it aborts; says nothing until then. */
function onAbort(signal: AbortSignal): Observable<never> {
  return new Observable<never>((subscriber) => {
    const abandon = () => subscriber.error(signal.reason);
    signal.addEventListener('abort', abandon, { once: true });
    return () => signal.removeEventListener('abort', abandon);
  });
}

/** See the module's documentation. */
export class Bus {
  readonly #transport: BusPrimitive;
  readonly #busRequestTimeoutMs: number;

  /** A bus over `transport`, whose requests have `timing`'s `busRequestTimeoutMs` unless a call states its own deadline. */
  constructor(transport: BusPrimitive, timing: ClientTiming) {
    this.#transport = transport;
    this.#busRequestTimeoutMs = timing.busRequestTimeoutMs;
  }

  /**
   * Send `payload` on `channel`. Resolves with the number of subscribers the
   * emit reached, or with nothing when there is no count to give.
   */
  emit<K extends keyof EventMap>(
    channel: K,
    payload: EventMap[K],
    envelope?: Envelope,
  ): Promise<number | undefined> {
    return this.#transport.emit(channel, payload, envelope);
  }

  /**
   * The frames delivered on `channel` from now on: each a `Delivered`, or, in
   * place of one whose payload is not the channel's, a `Refused`.
   */
  frames<K extends UnscopedChannel>(channel: K): Observable<Heard<EventMap[K]>>;
  /**
   * The frames delivered on `channel` for `resourceId` from now on. The read
   * holds that resource's scope until it is unsubscribed, and is given that
   * resource's frames and no other's.
   */
  frames<K extends ResourceScopedChannel>(
    channel: K,
    resourceId: ResourceId,
  ): Observable<Heard<EventMap[K]>>;
  frames<K extends keyof EventMap>(
    channel: K,
    resourceId?: ResourceId,
  ): Observable<Heard<EventMap[K]>> {
    if (resourceId === undefined) {
      if (isResourceScopedChannel(channel)) {
        throw new TypeError(
          `${channel} is delivered on a resource's scope, so a read of it names the resource: frames(channel, resourceId)`,
        );
      }
      return this.#transport
        .frames(channel)
        .pipe(map((frame) => heard(channel, frame)));
    }
    if (!isResourceScopedChannel(channel)) {
      throw new TypeError(
        `${channel} is no resource's channel: frames(channel)`,
      );
    }
    const transport = this.#transport;
    return new Observable<Heard<EventMap[K]>>((subscriber) => {
      const leave = transport.subscribeToResource(resourceId);
      // A stream carries every scope it holds on the one channel, and another
      // reader may hold another resource's.
      const reading = transport
        .frames(channel)
        .pipe(
          filter((frame) => frame.scope === resourceId),
          map((frame) => heard(channel, frame)),
        )
        .subscribe(subscriber);
      return () => {
        reading.unsubscribe();
        leave();
      };
    });
  }

  /**
   * Request/reply over the bus, keyed by the operation's request channel.
   *
   * The `operation` is a `BusOperationKey` (a request channel declared in
   * `BUS_OPERATIONS`); the matching `result`/`failure` reply channels are
   * looked up from the registry, so a caller cannot pass a mismatched or
   * unbridged reply pair — the unbridged-reply bug class is
   * unrepresentable. Each reply in the registry is a `BridgedChannel`, so a
   * transport given `BRIDGED_CHANNELS` (bridged-channels.ts) is subscribed to
   * it. A request over one that is not is refused as `bus.unsubscribed`,
   * before anything is sent.
   *
   * The payload is the operation's request channel's, and the return type is
   * INFERRED from the registry (`BusResult<Op>`, the result channel's payload)
   * — callers never annotate it. A result reply is a frame whose envelope
   * carries the request's `correlationId`; the request matches on the
   * envelope and resolves to the frame's payload, as its channel reads it.
   * A result or a failure that lacks a member its schema requires rejects, as a `TransportError` coded `error` naming
   * the member; a failure's code that is none CommandError recognizes is
   * read as absent, and a failure read with no code is `bus.rejected`, in the
   * failure's words. So does a reply its transport refused that carries the
   * request's `correlationId`, at once, naming the frame's fault.
   *
   * `timeoutMs` is the request's one deadline, counted from the call: left
   * out, the bus's `busRequestTimeoutMs`. It
   * covers the wait for the stream to open, the emit with its retries and the
   * waits between them, and the wait for the reply. When it falls due the
   * request rejects `bus.timeout`, and an emit still in flight is given up:
   * the attempt in progress is cancelled, and no attempt is made after it.
   *
   * `signal` lets the caller ABANDON the request. Abandoned, it rejects with
   * the signal's reason, as an abortable API does, and that is all it does:
   * what was already sent stays sent, an emit still in flight is given up as
   * it is when the deadline falls due, the reply stops being tracked, and a
   * reply that arrives later is reported to nobody. Abandoned before the
   * stream that carries its reply opened, it sends nothing. The rejection
   * carries no `BusRequestErrorCode`: it states the caller's own act, not a
   * failure.
   *
   * `trace`, when given, is a held job's own, which its commits are in
   * (WORKER-CONTRACT T1) whether or not a tracer is installed. The request is
   * sent in it unless the active span is of that trace, which it is sent in
   * then (`ITransport.emit`).
   */
  async request<Op extends BusOperationKey>(
    operation: Op,
    payload: EventMap[Op],
    timeoutMs: number = this.#busRequestTimeoutMs,
    signal?: AbortSignal,
    trace?: TraceCarrier,
  ): Promise<BusResult<Op>> {
    const bus = this.#transport;
    signal?.throwIfAborted();
    const correlationId = uuidV4();
    const resultChannel: (typeof BUS_OPERATIONS)[Op]['result'] =
      BUS_OPERATIONS[operation].result;
    const failureChannel = BUS_OPERATIONS[operation].failure;

    // A transport with a narrowed subscription set (a worker) that is not
    // subscribed to this operation's reply channels can never deliver the
    // reply — fail loudly NOW, naming the fix, instead of a 30 s timeout
    // that reads as network weather.
    for (const replyChannel of [resultChannel, failureChannel]) {
      if (!bus.isSubscribed(replyChannel)) {
        throw new BusRequestError(
          `Transport is not subscribed to reply channel ${replyChannel as string} — a reply to ${operation} can never arrive. Add this operation's reply channels to the transport's channel set.`,
          'bus.unsubscribed',
          { channel: operation, resultChannel, failureChannel },
        );
      }
    }

    // Matched on the ENVELOPE. The payload is read only for what it means —
    // the response, or the failure's message and code — never for routing. A
    // result or a failure with a fault as its schema's is refused, as every
    // other SDK refuses it, and so is a reply its transport refused, which
    // carries the correlation id in its refusal.
    const refused$ = merge(
      bus.frames(resultChannel as keyof EventMap),
      bus.frames(failureChannel as keyof EventMap),
    ).pipe(
      map(({ payload }) => payload),
      filter(
        (payload): payload is Refused =>
          payload instanceof Refused &&
          payload.refusal.correlationId === correlationId,
      ),
      map((refused) => ({
        ok: false as const,
        error: new TransportError(notTheFrames(refused), 'error', {
          channel: refused.refusal.channel,
          correlationId,
        }),
      })),
    );
    const settled$ = merge(
      refused$,
      bus.frames(resultChannel as keyof EventMap).pipe(
        filter(isDelivered),
        filter((frame) => frame.correlationId === correlationId),
        map(({ payload: e }) => {
          const read = readAs(resultChannel, e);
          return 'fault' in read
            ? {
                ok: false as const,
                error: new TransportError(
                  notTheChannels(resultChannel, read.fault),
                  'error',
                  {
                    channel: resultChannel,
                    correlationId,
                  },
                ),
              }
            : { ok: true as const, result: read.payload };
        }),
      ),
      bus.frames(failureChannel as keyof EventMap).pipe(
        filter(isDelivered),
        filter((frame) => frame.correlationId === correlationId),
        map(({ payload: e }) => {
          const read = readAs(failureChannel as keyof EventMap, e);
          if ('fault' in read) {
            return {
              ok: false as const,
              error: new TransportError(
                notTheChannels(failureChannel, read.fault),
                'error',
                {
                  channel: failureChannel,
                  correlationId,
                },
              ),
            };
          }
          // Every failure channel carries a CommandError, or one that extends it.
          const failure = read.payload as components['schemas']['CommandError'];
          return {
            ok: false as const,
            error: new BusRequestError(
              failure.message,
              classifyFailureCode(failure.code),
              {
                channel: failureChannel,
                correlationId,
                payload: e,
              },
            ),
          };
        }),
      ),
    ).pipe(
      take(1),
      // If the stream completes with no value — the bus was disposed before a
      // reply (e.g. during `xynolog.dispose()` with a request in flight) —
      // resolve to a typed `bus.closed` result instead of letting
      // `firstValueFrom` throw rxjs `EmptyError`. An awaited caller then gets
      // a clean BusRequestError; an in-flight promise nobody is awaiting
      // simply resolves, so it can't surface as an unhandled rejection on
      // dispose.
      defaultIfEmpty({
        ok: false as const,
        error: new BusRequestError(
          `Bus closed before a reply on ${resultChannel}`,
          'bus.closed',
          { channel: operation, resultChannel, correlationId },
        ),
      }),
    );

    // The request's one deadline, from the call: a timer global, which a
    // test's fake timers move. It ends the request, as its caller's
    // abandonment does: either rejects the reply, and gives up the emit if
    // the emit is still in flight.
    const due = new AbortController();
    const dueAt = setTimeout(() => {
      due.abort(
        new BusRequestError(
          `Bus request timed out after ${timeoutMs}ms on ${resultChannel}`,
          'bus.timeout',
          {
            channel: operation,
            resultChannel,
            correlationId,
            timeoutMs,
          },
        ),
      );
    }, timeoutMs);
    const ended =
      signal === undefined ? due.signal : AbortSignal.any([due.signal, signal]);

    // Subscribe before emitting so we don't miss an instantaneous reply
    // (which can happen with an in-process bus).
    const resultPromise = firstValueFrom(race(settled$, onAbort(ended)));
    // Settled, it needs its deadline no more. It rejects on the deadline or
    // an abandonment, and is read only where it is awaited, at the tail.
    // Every path that leaves before then — a closed bus, a refused emit —
    // leaves it rejected with nobody holding it, which a Node process treats
    // as fatal. Handled once, here; the await at the tail still throws what
    // it rejected with.
    resultPromise.then(
      () => clearTimeout(dueAt),
      () => clearTimeout(dueAt),
    );

    // ── Attach gate ─────────────────────────────────────────────────────────
    // No correlated emit before the reply path exists: an emit accepted (202)
    // and answered while the session's subscribe stream has not attached
    // publishes its reply to nobody. Wait, inside the SAME deadline (it is
    // already ticking), for the transport to report
    // the one deliverable state. Only `'open'` delivers; `'degraded'` is a
    // dropped stream by definition and waits like `connecting`/`reconnecting`.
    // `'closed'` fails fast — a request against a closed bus should not burn a
    // timeout.
    const closedBeforeEmit = () =>
      new BusRequestError(
        `Bus closed before emit on ${operation}`,
        'bus.closed',
        {
          channel: operation,
          correlationId,
        },
      );

    // Synchronous fast path: `state$` is BehaviorSubject-backed (see the
    // interface contract), so the current state lands during subscribe.
    // Already `'open'` → fall straight through to the emit with zero added
    // microtasks — the gate can only remove latency, never add it.
    let currentState: ConnectionState | undefined;
    bus.state$
      .subscribe((s) => {
        currentState = s;
      })
      .unsubscribe();

    if (currentState === 'closed') {
      throw closedBeforeEmit();
    }
    let emitAllowed = currentState === 'open';
    if (!emitAllowed) {
      const gate = firstValueFrom(
        bus.state$.pipe(
          filter((s) => s === 'open' || s === 'closed'),
          take(1),
          // `state$` completed without ever attaching: treat as closed.
          defaultIfEmpty('closed' as ConnectionState),
        ),
      );
      const outcome = await Promise.race([
        gate,
        // Either settlement of the reply machinery means "stop waiting, never
        // emit": the deadline rejecting `bus.timeout` at `timeoutMs`, or its
        // streams completing into the `bus.closed` default above. The shared
        // tail below carries it.
        resultPromise.then(
          () => 'settled' as const,
          () => 'settled' as const,
        ),
      ]);
      if (outcome === 'closed') {
        throw closedBeforeEmit();
      }
      // 'open' → the one emit below. 'settled' → skip the emit; awaiting the
      // reply at the tail rethrows its outcome. (Emit-exactly-once holds
      // structurally either way: nothing subscribes to state$ past this
      // point, so a flap after emission cannot re-emit.)
      emitAllowed = outcome === 'open';
    }

    // An emit rejection (e.g. /bus/emit 4xx) propagates to the caller. An
    // emit given up because the request ended rejects as the request ended:
    // `bus.timeout` when the deadline fell due, the caller's reason when it
    // abandoned the request.
    //
    // Reply tracking, the client side of correlated-reply retention: register
    // the cid BEFORE the emit — a reconnect body built while the emit is in
    // flight must already carry it in `pendingReplies`, or a reply published
    // in the old-connection-death → new-connection-open gap sits in the
    // server's retention buffer unasked-for. Released on every settle path;
    // the never-emitted paths above (closed fast-fail, 'settled' race arm)
    // never reach this line, so they never track.
    let releaseTracking: (() => void) | undefined;
    if (emitAllowed) {
      releaseTracking = bus.trackReply(correlationId);
      try {
        // The key goes on the ENVELOPE. A responder reads it from there and
        // echoes it back on one; no channel's domain type ever carries it.
        await bus.emit(operation, payload, { correlationId }, ended, trace);
      } catch (emitError) {
        releaseTracking?.();
        if (ended.aborted) throw ended.reason;
        // No reply can come, so what waits for one ends, and its deadline.
        due.abort(emitError);
        throw emitError;
      }
    }

    try {
      const result = await resultPromise;
      if (!result.ok) {
        throw result.error;
      }
      return result.result;
    } finally {
      releaseTracking?.();
    }
  }

  /**
   * Answer `asked`, one request of `operation` as a read of its request
   * channel gave it (`frames`, or `heard`), for the service that holds the
   * operation (protocol/specs/src/bus/answer-cases.json).
   *
   * A request delivered as its channel's is handed to `handle`, in the trace
   * it was delivered in (`Delivered`'s `trace`). What `handle` resolves with
   * is sent on the operation's result channel. A `CommandError` it rejects
   * with is sent on the failure channel as it is; an `Error` it rejects with
   * is sent there as a `CommandError` whose `message` is the error's, and
   * nothing else of it. A failure states again, beside the error, each member
   * the failure names (`FAILURE_NAMES`), as the request states it.
   *
   * A `Refused`, given in place of a request whose payload is not its
   * channel's, is never handed to `handle`. It is answered on the failure
   * channel, naming the frame's first fault, when it carries a correlation id
   * and its payload states each member the failure names as the failure
   * allows it. Otherwise nobody can be told, and it is not answered.
   *
   * What is sent carries the request's correlation id, and none when the
   * request carried none. Rejects with what the send rejects with, a
   * refusal's answer included; and with what `handle` rejects with when it is
   * neither an `Error` nor a `CommandError`, which is no failure to send.
   */
  async answer<Op extends BusOperationKey>(
    operation: Op,
    asked: Heard<EventMap[Op]>,
    handle: (request: Delivered<EventMap[Op]>) => Promise<BusResult<Op>>,
  ): Promise<void> {
    const { result, failure } = BUS_OPERATIONS[operation];
    if (asked instanceof Refused) {
      const { correlationId, payload } = asked.refusal;
      if (correlationId === undefined) return;
      const failed = failureOf(operation, payload, {
        message: notTheFrames(asked),
      });
      if (failed !== undefined)
        await this.#transport.emit(failure, failed, { correlationId });
      return;
    }
    const envelope: Envelope =
      asked.correlationId === undefined
        ? {}
        : { correlationId: asked.correlationId };
    await continuing(asked.trace, async () => {
      let answered: BusResult<Op>;
      try {
        answered = await handle(asked);
      } catch (raised) {
        const error =
          raised instanceof Error ? { message: raised.message } : raised;
        const failed = isObject(error)
          ? failureOf(operation, asked.payload, error)
          : undefined;
        if (failed === undefined) throw raised;
        await this.#transport.emit(failure, failed, envelope);
        return;
      }
      await this.#transport.emit(result, answered, envelope);
    });
  }
}
