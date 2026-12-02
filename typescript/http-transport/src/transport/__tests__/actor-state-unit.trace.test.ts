/**
 * The trace a frame is received in: the one it was sent under, and none for a
 * frame sent under none, whatever span was active where the stream was
 * opened (WORKER-CONTRACT T1: a job whose reply carried no trace has a trace
 * of its own, of nothing the worker's code was doing).
 *
 * And the trace a frame sent under none is delivered in (EVENT-BUS.md, Trace
 * context on a relayed frame), on a channel that is no job's, taken from
 * frame-cases.json: that of the `bus.recv:{channel}` span it was received
 * in, a root, when the installed tracer records it, and none when no tracer
 * is installed or the sampler drops the span. A frame the transport bridges
 * onto a client's own bus is in the trace the transport delivered it in.
 */
import {
  afterAll,
  afterEach,
  beforeAll,
  beforeEach,
  describe,
  expect,
  it,
  type MockInstance,
  vi,
} from 'vitest';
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
  type Sampler,
} from '@opentelemetry/sdk-trace';
import {
  AccessToken,
  DEFAULT_TRANSPORT_TIMING,
  EventBus,
  TRACE_FIELD,
  baseUrl,
  busLogTagOf,
  isObject,
  type EventMap,
  type TraceCarrier,
} from '@xynolog/core';
import {
  SPAN_BUS_RECV,
  TELEMETRY_CHANNEL,
  getActiveTraceparent,
  withTraceparent,
} from '@xynolog/observability';
import { createActorStateUnit } from '../actor-state-unit';
import { HttpContentTransport } from '../http-content-transport';
import { HttpTransport } from '../http-transport';
import { mockFetch, mockSSEResponse, sseChunk } from './helpers/mock-conn';
import { table, type Delivered } from '../../__tests__/cases/bus_frame_cases';

const traceparent = (digit: string) =>
  `00-${digit.repeat(32)}-${digit.repeat(16)}-01`;

const tracelessCase = table.cases.find(
  (stated): stated is Delivered =>
    !('refused' in stated) && !stated.frame.channel.startsWith('job:'),
);
if (tracelessCase === undefined)
  throw new Error("frame-cases.json delivers no frame on a channel no job's");
/** The first frame frame-cases.json delivers on a channel that is no job's: it carries no trace. */
const TRACELESS = tracelessCase.frame;
const TRACELESS_CHANNEL = TRACELESS.channel as keyof EventMap;
const RECEIVED = SPAN_BUS_RECV.replace(TELEMETRY_CHANNEL, TRACELESS_CHANNEL);

const exporter = new InMemorySpanExporter();

/** The `bus.recv` spans of `TRACELESS`'s channel the installed tracer exported. */
const receivedSpans = () =>
  exporter.getFinishedSpans().filter((span) => span.name === RECEIVED);

/** Install a tracer of `sampler`. */
function installTracer(sampler: Sampler): void {
  trace.disable();
  trace.setGlobalTracerProvider(
    new TracerProvider({
      sampler,
      spanProcessors: [new SimpleSpanProcessor({ exporter })],
    }),
  );
}

/** The frame the transport delivers for `TRACELESS`, its stream opened in a span of the caller's. */
async function deliveredTraceless() {
  mockFetch.mockReset();
  const sse = mockSSEResponse();
  const stateUnit = createActorStateUnit({
    baseUrl: 'http://localhost:4000',
    token: 'tok',
    channels: [TRACELESS_CHANNEL],
    timing: DEFAULT_TRANSPORT_TIMING,
  });
  const delivering = firstValueFrom(stateUnit.frames(TRACELESS_CHANNEL));
  withTraceparent({ traceparent: traceparent('7') }, () => stateUnit.start());
  await expect.poll(() => mockFetch.mock.calls.length).toBeGreaterThan(0);
  sse.push(sseChunk('bus-event', JSON.stringify(TRACELESS)));
  try {
    return await delivering;
  } finally {
    stateUnit.dispose();
  }
}

describe('the trace a frame is received in', () => {
  beforeAll(() => {
    context.setGlobalContextManager(
      new AsyncLocalStorageContextManager().enable(),
    );
    propagation.setGlobalPropagator(new W3CTraceContextPropagator());
  });
  beforeEach(() => exporter.reset());
  afterEach(() => trace.disable());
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

  it('of a frame sent under none is none where no tracer is installed', async () => {
    const delivered = await deliveredTraceless();

    expect(delivered.trace).toBeUndefined();
  });

  it('of a frame sent under none is the trace of the recv span it was received in, a root, where the installed tracer records it', async () => {
    installTracer(new AlwaysOnSampler());

    const delivered = await deliveredTraceless();

    await expect.poll(receivedSpans).toHaveLength(1);
    const received = receivedSpans();
    expect(received[0]!.parentSpanContext).toBeUndefined();
    const { traceId, spanId } = received[0]!.spanContext();
    expect(traceId).not.toBe('7'.repeat(32));
    expect(delivered.trace).toEqual({
      traceparent: `00-${traceId}-${spanId}-01`,
    });
  });

  it("of a frame sent under none is the recv span's trace, written as W3C trace context, where no propagation is set up", async () => {
    installTracer(new AlwaysOnSampler());
    propagation.disable();
    try {
      const delivered = await deliveredTraceless();

      await expect.poll(receivedSpans).toHaveLength(1);
      const received = receivedSpans();
      const { traceId, spanId } = received[0]!.spanContext();
      expect(delivered.trace).toEqual({
        traceparent: `00-${traceId}-${spanId}-01`,
      });
    } finally {
      propagation.setGlobalPropagator(new W3CTraceContextPropagator());
    }
  });

  it("of a frame sent under none is none, not the recv span's ids, where the installed tracer's sampler drops the span", async () => {
    installTracer(new AlwaysOffSampler());

    const delivered = await deliveredTraceless();

    expect(delivered.trace).toBeUndefined();
    expect(receivedSpans()).toEqual([]);
  });

  it("of a frame on a client's own bus is the one the transport delivered it in, carried or recorded", async () => {
    installTracer(new AlwaysOnSampler());
    mockFetch.mockReset();
    const sse = mockSSEResponse();
    const transport = new HttpTransport({
      baseUrl: baseUrl('http://localhost:4000'),
      token$: new BehaviorSubject<AccessToken | null>(AccessToken('tok')),
      channels: [TRACELESS_CHANNEL],
      timing: DEFAULT_TRANSPORT_TIMING,
    });
    const bus = new EventBus();
    transport.bridgeInto(bus);
    const delivered: Array<TraceCarrier | undefined> = [];
    const bridged: Array<TraceCarrier | undefined> = [];
    transport
      .frames(TRACELESS_CHANNEL)
      .subscribe((frame) => delivered.push(frame.trace));
    bus
      .frames(TRACELESS_CHANNEL)
      .subscribe((frame) => bridged.push(frame.trace));
    await expect.poll(() => mockFetch.mock.calls.length).toBeGreaterThan(0);

    const carried = { traceparent: traceparent('1') };
    const payload = TRACELESS.payload;
    if (!isObject(payload)) throw new Error('the case carries no payload');
    sse.push(
      sseChunk(
        'bus-event',
        JSON.stringify({
          ...TRACELESS,
          payload: { ...payload, [TRACE_FIELD]: carried },
        }),
      ),
    );
    sse.push(sseChunk('bus-event', JSON.stringify(TRACELESS)));

    await expect.poll(() => bridged.length).toBe(2);
    await expect.poll(receivedSpans).toHaveLength(2);
    const root = receivedSpans().find(
      (span) => span.parentSpanContext === undefined,
    );
    expect(root, 'the traceless frame is received in a root').toBeDefined();
    const { traceId, spanId } = root!.spanContext();
    expect(delivered).toEqual([
      carried,
      { traceparent: `00-${traceId}-${spanId}-01` },
    ]);
    expect(bridged).toEqual(delivered);
    transport.dispose();
    bus.destroy();
  });
});

/**
 * The trace a bus log line shows (service-telemetry/log-lines.json): the one
 * its frame or request travels in. What is sent shows the trace its
 * `traceparent` is sent with; a frame received shows the trace it is
 * delivered in, and nothing where it is delivered in none.
 */
describe('the trace a bus log line shows', () => {
  const flag = globalThis as { __XYNOLOG_BUS_LOG__?: boolean };
  let saved: boolean | undefined;
  let stderr: MockInstance<Console['error']>;

  /** The trace each line written so far shows, by op. */
  const shown = (op: string) =>
    stderr.mock.calls
      .map((call) => busLogTagOf(String(call[0])))
      .filter((tag) => tag?.op === op)
      .map((tag) => tag?.trace);

  /** The first eight characters of the trace's id a `traceparent` names. */
  const shownOf = (sent: string | null | undefined) =>
    sent?.split('-')[1]?.slice(0, 8);

  beforeAll(() => {
    context.setGlobalContextManager(
      new AsyncLocalStorageContextManager().enable(),
    );
    propagation.setGlobalPropagator(new W3CTraceContextPropagator());
  });
  beforeEach(() => {
    exporter.reset();
    saved = flag.__XYNOLOG_BUS_LOG__;
    flag.__XYNOLOG_BUS_LOG__ = true;
    stderr = vi.spyOn(console, 'error').mockImplementation(() => {});
  });
  afterEach(() => {
    if (saved === undefined) delete flag.__XYNOLOG_BUS_LOG__;
    else flag.__XYNOLOG_BUS_LOG__ = saved;
    stderr.mockRestore();
    trace.disable();
  });
  afterAll(() => {
    propagation.disable();
    context.disable();
  });

  it('of an emit is the one its request is sent with', async () => {
    mockFetch.mockReset();
    mockFetch.mockResolvedValueOnce({ ok: true });
    const stateUnit = createActorStateUnit({
      baseUrl: 'http://localhost:4000',
      token: 'tok',
      channels: [],
      timing: DEFAULT_TRANSPORT_TIMING,
    });

    await withTraceparent({ traceparent: traceparent('3') }, () =>
      stateUnit.emit(TRACELESS_CHANNEL, TRACELESS.payload as never),
    );

    const [, sent] = mockFetch.mock.calls[0] as [
      string,
      { headers: Record<string, string> },
    ];
    expect(shownOf(sent.headers['traceparent'])).toBe('3'.repeat(8));
    expect(shown('EMIT')).toEqual(['3'.repeat(8)]);
    stateUnit.dispose();
  });

  it("of a frame received is the one it is delivered in: the trace it carried, the recorded recv span's, or none", async () => {
    const delivered = await deliveredTraceless();
    expect(delivered.trace).toBeUndefined();
    expect(shown('RECV')).toEqual([undefined]);

    stderr.mockClear();
    installTracer(new AlwaysOnSampler());
    const recorded = await deliveredTraceless();
    expect(shown('RECV')).toEqual([shownOf(recorded.trace?.traceparent)]);
    expect(shown('RECV')[0]).toBeDefined();

    stderr.mockClear();
    mockFetch.mockReset();
    const sse = mockSSEResponse();
    const stateUnit = createActorStateUnit({
      baseUrl: 'http://localhost:4000',
      token: 'tok',
      channels: [TRACELESS_CHANNEL],
      timing: DEFAULT_TRANSPORT_TIMING,
    });
    const delivering = firstValueFrom(stateUnit.frames(TRACELESS_CHANNEL));
    stateUnit.start();
    await expect.poll(() => mockFetch.mock.calls.length).toBeGreaterThan(0);
    const payload = TRACELESS.payload;
    if (!isObject(payload)) throw new Error('the case carries no payload');
    sse.push(
      sseChunk(
        'bus-event',
        JSON.stringify({
          ...TRACELESS,
          payload: {
            ...payload,
            [TRACE_FIELD]: { traceparent: traceparent('1') },
          },
        }),
      ),
    );
    await delivering;
    expect(shown('RECV')).toEqual(['1'.repeat(8)]);
    const [line] = stderr.mock.calls.map((call) => call[1]);
    expect(line, 'the line shows the payload as delivered').not.toHaveProperty(
      TRACE_FIELD,
    );
    stateUnit.dispose();
  });

  it('of an upload is the one its request is sent with', async () => {
    const sent: Array<string | null> = [];
    const transport = new HttpTransport({
      baseUrl: baseUrl('http://localhost:4000'),
      channels: [],
      timing: DEFAULT_TRANSPORT_TIMING,
      fetch: async (input) => {
        sent.push((input as Request).headers.get('traceparent'));
        return Response.json({ resourceId: 'uploaded' }, { status: 202 });
      },
    });
    const content = new HttpContentTransport(transport);

    await withTraceparent({ traceparent: traceparent('4') }, () =>
      content.putBinary({
        name: 'A name',
        file: new Blob(['what is uploaded']),
        format: 'text/plain',
        storageUri: 'file://uploads/a-name.txt',
      }),
    );

    expect(sent.map(shownOf)).toEqual(['4'.repeat(8)]);
    expect(shown('PUT')).toEqual(['4'.repeat(8)]);
    transport.dispose();
  });
});
