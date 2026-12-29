/**
 * A claim reply's trace over the testing kit's `FaultyTransport`, with a
 * tracer installed whose sampler is parent-based, as a deployment's is. The
 * double marks a reply's arrival as the HTTP transport does
 * (job-claims.recv-span.test.ts): in one `bus.recv:job:claimed` span of no
 * parent, whose trace its held job takes. So what a worker does for the job,
 * in a span of the job's trace, is recorded, as it is over the wire
 * (WORKER-CONTRACT T1).
 */
import { afterAll, beforeAll, expect, it } from 'vitest';
import { firstValueFrom } from 'rxjs';
import { context, trace } from '@opentelemetry/api';
import { AsyncLocalStorageContextManager } from '@opentelemetry/context-async-hooks';
import {
  AlwaysOnSampler,
  InMemorySpanExporter,
  ParentBasedSampler,
  SimpleSpanProcessor,
  TracerProvider,
} from '@opentelemetry/sdk-trace';
import { DEFAULT_CLIENT_TIMING } from '@xynolog/core';
import {
  SPAN_BUS_RECV,
  TELEMETRY_CHANNEL,
  withSpan,
  withTraceparent,
} from '@xynolog/observability';
import { isObject } from '../../../core/src/__tests__/case-values';
import { Worker } from '../claims';
import { XynologClient } from '../client';
import {
  FaultyTransport,
  inMemoryContent,
  refuseUnscriptedOperation,
} from '../testing';
import { JOB_CLAIM_CHANNELS } from '../worker-channels';
import { heldInCases } from './fixtures/worker-cases';

const RECEIVED = SPAN_BUS_RECV.replace(TELEMETRY_CHANNEL, 'job:claimed');

const caseJob = heldInCases.find(({ name }) => name === 'job-trace');
if (caseJob === undefined || !isObject(caseJob.reply))
  throw new Error('job-trace holds no job');
/** The job the job-trace case's backend hands its first claim. */
const RESPONSE = caseJob.reply['response'];

const exporter = new InMemorySpanExporter();

beforeAll(() => {
  context.setGlobalContextManager(
    new AsyncLocalStorageContextManager().enable(),
  );
  trace.setGlobalTracerProvider(
    new TracerProvider({
      sampler: new ParentBasedSampler({ root: new AlwaysOnSampler() }),
      spanProcessors: [new SimpleSpanProcessor({ exporter })],
    }),
  );
});
afterAll(() => {
  trace.disable();
  context.disable();
});

it("a job held over the double is in the trace its reply's arrival began, and what is done for it is recorded", async () => {
  const transport = new FaultyTransport({
    channels: JOB_CLAIM_CHANNELS,
    makeResponse: (operation) => {
      switch (operation) {
        case 'job:register-workers':
          return { held: [] };
        case 'job:claim':
          return RESPONSE;
        default:
          return refuseUnscriptedOperation(operation);
      }
    },
  });
  const client = new XynologClient(transport, inMemoryContent(), undefined, {
    timing: DEFAULT_CLIENT_TIMING,
  });
  const claims = client.job.claim(
    new Worker([{ jobType: 'mark', params: { motivation: 'highlighting' } }]),
  );
  try {
    const held = await firstValueFrom(claims);
    await withTraceparent(held.trace, () =>
      withSpan('worker.job', () => undefined),
    );

    const spans = exporter.getFinishedSpans();
    const received = spans.filter((span) => span.name === RECEIVED);
    expect(received).toHaveLength(1);
    expect(received[0]!.parentSpanContext).toBeUndefined();
    const { traceId, spanId } = received[0]!.spanContext();
    expect(held.trace.traceparent).toBe(`00-${traceId}-${spanId}-01`);
    const worked = spans.find((span) => span.name === 'worker.job');
    expect(worked?.spanContext().traceId).toBe(traceId);
    expect(worked?.parentSpanContext?.spanId).toBe(spanId);
  } finally {
    await claims.stop();
    client.dispose();
  }
});
