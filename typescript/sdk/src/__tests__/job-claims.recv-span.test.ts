/**
 * A traceless claim reply's trace, end to end over the HTTP transport with a
 * tracer installed (WORKER-CONTRACT T1). The one span the reply is recorded
 * in is the transport's own `bus.recv:job:claimed`, begun with no parent
 * through the installed tracer, though the worker's code was in a span of its
 * own: the held job takes that span's trace when the sampler records it, and
 * a fresh unsampled one of other ids when it does not.
 */
import { afterAll, beforeAll, beforeEach, describe, expect, it } from 'vitest';
import { BehaviorSubject, firstValueFrom } from 'rxjs';
import { context, propagation, trace } from '@opentelemetry/api';
import { AsyncLocalStorageContextManager } from '@opentelemetry/context-async-hooks';
import { W3CTraceContextPropagator } from '@opentelemetry/core';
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
} from '@xynolog/core';
import { HttpContentTransport, HttpTransport } from '@xynolog/http-transport';
import {
  SPAN_BUS_RECV,
  TELEMETRY_CHANNEL,
  withSpan,
} from '@xynolog/observability';
import { XynologClient } from '../client';
import { JOB_CLAIM_CHANNELS } from '../worker-channels';

const RECEIVED = SPAN_BUS_RECV.replace(TELEMETRY_CHANNEL, 'job:claimed');

const JOB = {
  status: 'running',
  metadata: {
    id: 'job-1',
    type: 'mark',
    userId: 'did:web:example.org:users:client',
    created: '2026-01-01T00:00:00.000Z',
    retryCount: 0,
    maxRetries: 3,
  },
  params: { resourceId: 'r1', motivation: 'highlighting' },
  startedAt: '2026-01-01T00:00:01.000Z',
  progress: {},
};

/** A gateway that holds each stream open, takes every emit, and answers a claim with `JOB` in a frame that carries no trace. */
function gateway(): typeof fetch {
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
      if (sent.channel === 'job:claim') {
        const frame = {
          channel: 'job:claimed',
          correlationId: sent.correlationId,
          payload: { response: JOB },
        };
        queueMicrotask(() =>
          stream?.enqueue(
            encoder.encode(
              `event: bus-event\ndata: ${JSON.stringify(frame)}\n\n`,
            ),
          ),
        );
      }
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

/** The trace the first job a worker is handed states, the worker's code opening its client and reading its claims in a span of its own. */
async function firstHeldTrace(): Promise<string | undefined> {
  const transport = new HttpTransport({
    baseUrl: baseUrl('http://gateway.test'),
    token$: new BehaviorSubject<AccessToken | null>(AccessToken('a-token')),
    channels: JOB_CLAIM_CHANNELS,
    fetch: gateway(),
    timing: DEFAULT_TRANSPORT_TIMING,
  });
  const client = new XynologClient(
    transport,
    new HttpContentTransport(transport),
    transport,
    { timing: DEFAULT_CLIENT_TIMING },
  );
  const claims = client.job.claim({ accepts: [{ jobType: 'mark' }] });
  try {
    const held = await withSpan('worker.code', () => firstValueFrom(claims));
    return held.trace?.traceparent;
  } finally {
    await claims.stop();
    client.dispose();
  }
}

describe("a traceless claim reply's trace, over the HTTP transport", () => {
  beforeAll(() => {
    context.setGlobalContextManager(
      new AsyncLocalStorageContextManager().enable(),
    );
    propagation.setGlobalPropagator(new W3CTraceContextPropagator());
  });
  afterAll(() => {
    trace.disable();
    propagation.disable();
    context.disable();
  });
  beforeEach(() => exporter.reset());

  it('is recorded in exactly one recv span, a root, whose trace the held job takes', async () => {
    installTracer(new AlwaysOnSampler());

    const held = await firstHeldTrace();

    const spans = exporter.getFinishedSpans();
    const received = spans.filter((span) => span.name === RECEIVED);
    expect(received).toHaveLength(1);
    expect(received[0]!.parentSpanContext).toBeUndefined();
    const { traceId, spanId } = received[0]!.spanContext();
    expect(held).toBe(`00-${traceId}-${spanId}-01`);
    const workersOwn = spans.find((span) => span.name === 'worker.code');
    expect(workersOwn?.spanContext().traceId).not.toBe(traceId);
  });

  it("is a fresh unsampled trace, not the recv span's, when the sampler does not record it", async () => {
    installTracer(new AlwaysOffSampler(), {
      generateTraceId: () => 'a'.repeat(32),
      generateSpanId: () => 'b'.repeat(16),
    });

    const held = await firstHeldTrace();

    expect(held).toMatch(/^00-[0-9a-f]{32}-[0-9a-f]{16}-00$/);
    expect(held?.split('-')[1]).not.toBe('a'.repeat(32));
    expect(
      exporter.getFinishedSpans().filter((span) => span.name === RECEIVED),
    ).toEqual([]);
  });
});
