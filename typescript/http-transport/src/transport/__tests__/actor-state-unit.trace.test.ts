/**
 * The trace a frame is received in: the one it was sent under, and none for a
 * frame sent under none, whatever span was active where the stream was
 * opened (WORKER-CONTRACT T1: a job whose reply carried no trace has a trace
 * of its own, of nothing the worker's code was doing).
 */
import { afterAll, beforeAll, describe, expect, it } from 'vitest';
import { context, propagation } from '@opentelemetry/api';
import { AsyncLocalStorageContextManager } from '@opentelemetry/context-async-hooks';
import { W3CTraceContextPropagator } from '@opentelemetry/core';
import { DEFAULT_TRANSPORT_TIMING, TRACE_FIELD } from '@xynolog/core';
import { getActiveTraceparent, withTraceparent } from '@xynolog/observability';
import { createActorStateUnit } from '../actor-state-unit';
import { mockFetch, mockSSEResponse, sseChunk } from './helpers/mock-conn';

const traceparent = (digit: string) =>
  `00-${digit.repeat(32)}-${digit.repeat(16)}-01`;

describe('the trace a frame is received in', () => {
  beforeAll(() => {
    context.setGlobalContextManager(
      new AsyncLocalStorageContextManager().enable(),
    );
    propagation.setGlobalPropagator(new W3CTraceContextPropagator());
  });
  afterAll(() => {
    propagation.disable();
    context.disable();
  });

  it('is the one it was sent under, and none for one sent under none, though the stream was opened inside a span', async () => {
    mockFetch.mockReset();
    const sse = mockSSEResponse();
    const stateUnit = createActorStateUnit({
      baseUrl: 'http://localhost:4000',
      token: 'tok',
      channels: ['gather:requested'],
      timing: DEFAULT_TRANSPORT_TIMING,
    });
    const receivedIn: Array<string | undefined> = [];
    stateUnit
      .stream('gather:requested')
      .subscribe(() => receivedIn.push(getActiveTraceparent()?.traceparent));

    // Opened in the span of whatever the caller was doing.
    withTraceparent({ traceparent: traceparent('7') }, () => stateUnit.start());
    await expect.poll(() => mockFetch.mock.calls.length).toBeGreaterThan(0);

    const frame = (payload: Record<string, unknown>) =>
      sse.push(
        sseChunk(
          'bus-event',
          JSON.stringify({ channel: 'gather:requested', payload }),
        ),
      );
    frame({
      resourceId: 'res-1',
      [TRACE_FIELD]: { traceparent: traceparent('1') },
    });
    frame({ resourceId: 'res-2' });

    await expect.poll(() => receivedIn.length).toBe(2);
    expect(receivedIn).toEqual([traceparent('1'), undefined]);
    stateUnit.dispose();
  });
});
