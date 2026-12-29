/**
 * A claim reply's trace, end to end over the HTTP transport with a tracer
 * installed (WORKER-CONTRACT T1), the reply the job-trace case's backend answers
 * with. The one span a traceless reply is recorded in is the transport's own
 * `bus.recv:job:claimed`, begun with no parent through the installed tracer,
 * though the worker's code was in a span of its own: the reply is delivered
 * in that span's trace, and its held job takes it, when the sampler records
 * it, and the held job takes a fresh unsampled one of other ids when it does
 * not, or when no tracer is installed. A reply that carried a trace is
 * received in a span that is its child, and gives its job that span's trace
 * when the sampler records it, and the trace as it was written when it does
 * not. Each is so whatever propagator the process installed, or none: the
 * SDK reads and writes a trace as W3C trace context, and this file installs
 * each kind a process may.
 */
import { afterAll, beforeAll, beforeEach, describe, expect, it } from 'vitest';
import { BehaviorSubject, firstValueFrom } from 'rxjs';
import {
  context,
  propagation,
  trace,
  type TextMapPropagator,
} from '@opentelemetry/api';
import { AsyncLocalStorageContextManager } from '@opentelemetry/context-async-hooks';
import {
  W3CBaggagePropagator,
  W3CTraceContextPropagator,
} from '@opentelemetry/core';
import {
  AlwaysOffSampler,
  AlwaysOnSampler,
  InMemorySpanExporter,
  SimpleSpanProcessor,
  TracerProvider,
  type IdGenerator,
  type Sampler,
} from '@opentelemetry/sdk-trace';
import {
  AccessToken,
  baseUrl,
  DEFAULT_CLIENT_TIMING,
  DEFAULT_TRANSPORT_TIMING,
  TRACE_FIELD,
  type TraceCarrier,
} from '@xynolog/core';
import { HttpContentTransport, HttpTransport } from '@xynolog/http-transport';
import {
  SPAN_BUS_RECV,
  TELEMETRY_CHANNEL,
  withSpan,
} from '@xynolog/observability';
import { isObject } from '../../../core/src/__tests__/case-values';
import type { Json } from '@xynolog/protocol-data';
import { Worker } from '../claims';
import { XynologClient } from '../client';
import { JOB_CLAIM_CHANNELS } from '../worker-channels';
import { heldInCases } from './fixtures/worker-cases';

const RECEIVED = SPAN_BUS_RECV.replace(TELEMETRY_CHANNEL, 'job:claimed');

const caseJob = heldInCases.find(({ name }) => name === 'job-trace');
if (caseJob === undefined || !isObject(caseJob.reply))
  throw new Error('job-trace holds no job');
/** The reply the job-trace case's backend answers its first claim with. */
const REPLY: { [key: string]: Json } = caseJob.reply;

/** A trace a reply was sent under, as the gateway writes it on the frame. */
const CARRIED = `00-${'c'.repeat(32)}-${'d'.repeat(16)}-01`;

/** A gateway that holds each stream open and takes every emit. A list of workers is answered with none of their jobs, in no trace, and a claim with the case's reply, in a frame that carries `carried` or no trace. */
function gateway(carried: TraceCarrier | undefined): typeof fetch {
  const encoder = new TextEncoder();
  let stream: ReadableStreamDefaultController<Uint8Array> | undefined;
  return async (input, init) => {
    const url = new URL(
      input instanceof Request
        ? input.url
        : input instanceof URL
          ? input.href
          : input,
    );
    if (url.pathname === '/bus/subscribe')
      return new Response(
        new ReadableStream<Uint8Array>({
          start(opened) {
            stream = opened;
          },
        }),
        { status: 200, headers: { 'content-type': 'text/event-stream' } },
      );
    if (url.pathname === '/bus/emit') {
      const sent = JSON.parse(String(init?.body)) as {
        channel: string;
        correlationId?: string;
      };
      const answer = (channel: string, payload: { [key: string]: unknown }) => {
        const frame = { channel, correlationId: sent.correlationId, payload };
        queueMicrotask(() =>
          stream?.enqueue(
            encoder.encode(
              `event: bus-event\ndata: ${JSON.stringify(frame)}\n\n`,
            ),
          ),
        );
      };
      if (sent.channel === 'job:register-workers')
        answer('job:register-workers-ok', { response: { held: [] } });
      if (sent.channel === 'job:claim')
        answer(
          'job:claimed',
          carried === undefined ? REPLY : { ...REPLY, [TRACE_FIELD]: carried },
        );
      return new Response('{}', {
        status: 202,
        headers: { 'content-type': 'application/json' },
      });
    }
    return new Response(null, { status: 404 });
  };
}

const exporter = new InMemorySpanExporter();

/** Install a tracer of `sampler`, of the ids `idGenerator` draws, or its own. */
function installTracer(sampler: Sampler, idGenerator?: IdGenerator): void {
  trace.disable();
  trace.setGlobalTracerProvider(
    new TracerProvider({
      sampler,
      ...(idGenerator === undefined ? {} : { idGenerator }),
      spanProcessors: [new SimpleSpanProcessor({ exporter })],
    }),
  );
}

/** The trace the first job a worker is handed states, its reply sent under `carried` or no trace, the worker's code opening its client and reading its claims in a span of its own. */
async function firstHeldTrace(
  carried: TraceCarrier | undefined,
): Promise<string> {
  const transport = new HttpTransport({
    baseUrl: baseUrl('http://gateway.test'),
    token$: new BehaviorSubject<AccessToken | null>(AccessToken('a-token')),
    channels: JOB_CLAIM_CHANNELS,
    fetch: gateway(carried),
    timing: DEFAULT_TRANSPORT_TIMING,
  });
  const client = new XynologClient(
    transport,
    new HttpContentTransport(transport),
    transport,
    { timing: DEFAULT_CLIENT_TIMING },
  );
  const claims = client.job.claim(
    new Worker([{ jobType: 'mark', params: { motivation: 'highlighting' } }]),
  );
  try {
    const held = await withSpan('worker.code', () => firstValueFrom(claims));
    return held.trace.traceparent;
  } finally {
    await claims.stop();
    client.dispose();
  }
}

/**
 * Each kind of propagator a process may install: W3C trace context's own,
 * none, and one that carries no trace context, W3C baggage's alone.
 */
const PROPAGATORS: ReadonlyArray<{
  installed: string;
  propagator: TextMapPropagator | undefined;
}> = [
  {
    installed: "W3C trace context's propagator",
    propagator: new W3CTraceContextPropagator(),
  },
  { installed: 'no propagator', propagator: undefined },
  {
    installed: "W3C baggage's propagator alone",
    propagator: new W3CBaggagePropagator(),
  },
];

beforeAll(() => {
  context.setGlobalContextManager(
    new AsyncLocalStorageContextManager().enable(),
  );
});
afterAll(() => context.disable());

describe.each(PROPAGATORS)(
  "a claim reply's trace, over the HTTP transport, with $installed installed",
  ({ propagator }) => {
    beforeAll(() => {
      propagation.disable();
      if (propagator !== undefined) propagation.setGlobalPropagator(propagator);
    });
    afterAll(() => {
      trace.disable();
      propagation.disable();
    });
    beforeEach(() => exporter.reset());

    it('of a traceless reply is recorded in exactly one recv span, a root, whose trace the held job takes', async () => {
      installTracer(new AlwaysOnSampler());

      const held = await firstHeldTrace(undefined);

      const spans = exporter.getFinishedSpans();
      const received = spans.filter((span) => span.name === RECEIVED);
      expect(received).toHaveLength(1);
      expect(received[0]!.parentSpanContext).toBeUndefined();
      const { traceId, spanId } = received[0]!.spanContext();
      expect(held).toBe(`00-${traceId}-${spanId}-01`);
      const workersOwn = spans.find((span) => span.name === 'worker.code');
      expect(workersOwn?.spanContext().traceId).not.toBe(traceId);
    });

    it("of a traceless reply is a fresh unsampled trace, not the recv span's, when the sampler does not record it", async () => {
      installTracer(new AlwaysOffSampler(), {
        generateTraceId: () => 'a'.repeat(32),
        generateSpanId: () => 'b'.repeat(16),
      });

      const held = await firstHeldTrace(undefined);

      expect(held).toMatch(/^00-[0-9a-f]{32}-[0-9a-f]{16}-00$/);
      expect(held.split('-')[1]).not.toBe('a'.repeat(32));
      expect(
        exporter.getFinishedSpans().filter((span) => span.name === RECEIVED),
      ).toEqual([]);
    });

    it('of a traceless reply is a fresh unsampled trace where no tracer is installed', async () => {
      trace.disable();

      const held = await firstHeldTrace(undefined);

      expect(held).toMatch(/^00-[0-9a-f]{32}-[0-9a-f]{16}-00$/);
    });

    it('of a reply that carried a trace is that trace, continued by the recv span it was received in', async () => {
      installTracer(new AlwaysOnSampler());

      const held = await firstHeldTrace({ traceparent: CARRIED });

      const received = exporter
        .getFinishedSpans()
        .filter((span) => span.name === RECEIVED);
      expect(received).toHaveLength(1);
      const { traceId, spanId } = received[0]!.spanContext();
      expect(traceId).toBe('c'.repeat(32));
      expect(received[0]!.parentSpanContext?.spanId).toBe('d'.repeat(16));
      expect(held).toBe(`00-${traceId}-${spanId}-01`);
    });

    it("of a reply that carried a trace is that trace as it was written, not the recv span's ids, when the sampler does not record it", async () => {
      installTracer(new AlwaysOffSampler(), {
        generateTraceId: () => 'a'.repeat(32),
        generateSpanId: () => 'b'.repeat(16),
      });

      const held = await firstHeldTrace({ traceparent: CARRIED });

      expect(held).toBe(CARRIED);
      expect(
        exporter.getFinishedSpans().filter((span) => span.name === RECEIVED),
      ).toEqual([]);
    });
  },
);
