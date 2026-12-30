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
 *
 * And a trace on the wire is W3C trace context whatever propagator the
 * process installed, or none (EVENT-BUS.md, Trace context on a relayed
 * frame): a frame that carried one is received in a child of it, and an emit
 * made inside a span carries that span's. This file installs no propagator of
 * its own, and runs those two under each kind a process may install.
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
  inject,
} from 'vitest';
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
  type Sampler,
} from '@opentelemetry/sdk-trace';
import {
  AccessToken,
  DEFAULT_TRANSPORT_TIMING,
  EventBus,
  TRACE_FIELD,
  annotationId,
  baseUrl,
  busLogTagOf,
  byteSourceOf,
  conversationId,
  isObject,
  resourceId,
  runId,
  turnId,
  type EventMap,
  type TraceCarrier,
} from '@xynolog/core';
import {
  SPAN_BUS_EMIT,
  SPAN_BUS_RECV,
  SPAN_CONTENT_PUT,
  TELEMETRY_CHANNEL,
  getActiveTraceparent,
  withSpan,
  withTraceparent,
} from '@xynolog/observability';
import { createActorStateUnit } from '../actor-state-unit';
import { HttpContentTransport } from '../http-content-transport';
import { HttpTransport } from '../http-transport';
import { mockFetch, mockSSEResponse, sseChunk } from './helpers/mock-conn';
import * as protocolData from '@xynolog/protocol-data';

const table = protocolData.busFrameCases(inject('protocol'));

const traceparent = (digit: string) =>
  `00-${digit.repeat(32)}-${digit.repeat(16)}-01`;

const tracelessCase = table.cases.find(
  (stated): stated is protocolData.BusFrameCasesDelivered =>
    !('refused' in stated) && !stated.frame.channel.startsWith('job:'),
);
if (tracelessCase === undefined)
  throw new Error("frame-cases.json delivers no frame on a channel no job's");
/** The first frame frame-cases.json delivers on a channel that is no job's: it carries no trace. */
const TRACELESS = tracelessCase.frame;
const TRACELESS_CHANNEL = TRACELESS.channel as keyof EventMap;
const RECEIVED = SPAN_BUS_RECV.replace(TELEMETRY_CHANNEL, TRACELESS_CHANNEL);

const exporter = new InMemorySpanExporter();

/** The spans named `name` the installed tracer exported. */
const spansNamed = (name: string) =>
  exporter.getFinishedSpans().filter((span) => span.name === name);

/** The `bus.recv` spans of `TRACELESS`'s channel the installed tracer exported. */
const receivedSpans = () => spansNamed(RECEIVED);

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

/** The frame the transport delivers for `sent`, a frame on `TRACELESS`'s channel, its stream opened in a span of the caller's. */
async function deliveredOf(sent: Record<string, unknown>) {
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
  sse.push(sseChunk('bus-event', JSON.stringify(sent)));
  try {
    return await delivering;
  } finally {
    stateUnit.dispose();
  }
}

beforeAll(() => {
  context.setGlobalContextManager(
    new AsyncLocalStorageContextManager().enable(),
  );
});
beforeEach(() => exporter.reset());
afterEach(() => trace.disable());
afterAll(() => context.disable());

describe('the trace a frame is received in', () => {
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
    const delivered = await deliveredOf(TRACELESS);

    expect(delivered.trace).toBeUndefined();
  });

  it('of a frame sent under none is the trace of the recv span it was received in, a root, where the installed tracer records it', async () => {
    installTracer(new AlwaysOnSampler());

    const delivered = await deliveredOf(TRACELESS);

    await expect.poll(receivedSpans).toHaveLength(1);
    const received = receivedSpans();
    expect(received[0]!.parentSpanContext).toBeUndefined();
    const { traceId, spanId } = received[0]!.spanContext();
    expect(traceId).not.toBe('7'.repeat(32));
    expect(delivered.trace).toEqual({
      traceparent: `00-${traceId}-${spanId}-01`,
    });
  });

  it("of a frame sent under none is none, not the recv span's ids, where the installed tracer's sampler drops the span", async () => {
    installTracer(new AlwaysOffSampler());

    const delivered = await deliveredOf(TRACELESS);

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

  /** The payload each line written so far shows, as JSON: its members in the order they are written. */
  const payloads = () =>
    stderr.mock.calls.map((call) => JSON.stringify(call[1]));

  /** The first eight characters of the trace's id a `traceparent` names. */
  const shownOf = (sent: string | null | undefined) =>
    sent?.split('-')[1]?.slice(0, 8);

  beforeEach(() => {
    saved = flag.__XYNOLOG_BUS_LOG__;
    flag.__XYNOLOG_BUS_LOG__ = true;
    stderr = vi.spyOn(console, 'error').mockImplementation(() => {});
  });
  afterEach(() => {
    if (saved === undefined) delete flag.__XYNOLOG_BUS_LOG__;
    else flag.__XYNOLOG_BUS_LOG__ = saved;
    stderr.mockRestore();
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
    const delivered = await deliveredOf(TRACELESS);
    expect(delivered.trace).toBeUndefined();
    expect(shown('RECV')).toEqual([undefined]);

    stderr.mockClear();
    installTracer(new AlwaysOnSampler());
    const recorded = await deliveredOf(TRACELESS);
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

  it("of an upload, and its span, state how many bytes the upload's files are together, or not at all as soon as one's source states none", async () => {
    installTracer(new AlwaysOnSampler());
    const representation = {
      format: 'text/markdown',
      rel: 'source' as const,
      storageUri: 'file://uploads/a-name.md',
    };
    const transport = new HttpTransport({
      baseUrl: baseUrl('http://localhost:4000'),
      channels: [],
      timing: DEFAULT_TRANSPORT_TIMING,
      fetch: async (input) =>
        Response.json(
          (input as Request).url.endsWith('/resources')
            ? { resourceId: 'uploaded' }
            : {
                representation: {
                  mediaType: representation.format,
                  checksum: 'a'.repeat(64),
                },
              },
          { status: 202 },
        ),
    });
    const content = new HttpContentTransport(transport);
    const five = byteSourceOf(new Uint8Array(5));
    const upload = {
      name: 'A name',
      file: new Blob(['four']),
      format: 'text/plain',
      storageUri: 'file://uploads/a-name.txt',
    };

    await content.putBinary({
      ...upload,
      representations: [{ ...representation, file: five }],
    });
    await content.putBinary({
      ...upload,
      representations: [{ ...representation, file: { open: five.open } }],
    });
    await content.putRepresentation(resourceId('res-1'), {
      ...representation,
      file: five,
    });
    await content.putRepresentation(resourceId('res-1'), {
      ...representation,
      file: { open: five.open },
    });

    expect(payloads()).toEqual([
      '{"name":"A name","format":"text/plain","storageUri":"file://uploads/a-name.txt","sizeBytes":9}',
      '{"name":"A name","format":"text/plain","storageUri":"file://uploads/a-name.txt"}',
      '{"resourceId":"res-1","format":"text/markdown","rel":"source","storageUri":"file://uploads/a-name.md","sizeBytes":5}',
      '{"resourceId":"res-1","format":"text/markdown","rel":"source","storageUri":"file://uploads/a-name.md"}',
    ]);
    expect(
      spansNamed(SPAN_CONTENT_PUT).map(({ attributes }) => attributes),
    ).toEqual([
      { 'content.format': 'text/plain', 'content.size_bytes': 9 },
      { 'content.format': 'text/plain' },
      { 'content.format': 'text/markdown', 'content.size_bytes': 5 },
      { 'content.format': 'text/markdown' },
    ]);
    transport.dispose();
  });

  it('of a message and of a text a model is given, and their spans, state what each is of and how many bytes its source states', async () => {
    installTracer(new AlwaysOnSampler());
    const transport = new HttpTransport({
      baseUrl: baseUrl('http://localhost:4000'),
      channels: [],
      timing: DEFAULT_TRANSPORT_TIMING,
      fetch: async () =>
        Response.json({ resourceId: 'uploaded' }, { status: 202 }),
    });
    const content = new HttpContentTransport(transport);
    const five = byteSourceOf(new Uint8Array(5));

    for (const file of [five, { open: five.open }]) {
      await content.putMessage(conversationId('c-1'), turnId('t-1'), {
        name: 'Asked',
        file,
        format: 'text/markdown',
      });
      await content.putGivenText({ madeAs: 'tool-definitions', file });
    }

    expect(shown('PUT')).toHaveLength(4);
    expect(payloads()).toEqual([
      '{"conversationId":"c-1","turnId":"t-1","name":"Asked","format":"text/markdown","sizeBytes":5}',
      '{"madeAs":"tool-definitions","format":"application/json","sizeBytes":5}',
      '{"conversationId":"c-1","turnId":"t-1","name":"Asked","format":"text/markdown"}',
      '{"madeAs":"tool-definitions","format":"application/json"}',
    ]);
    expect(
      spansNamed(SPAN_CONTENT_PUT).map(({ attributes }) => attributes),
    ).toEqual([
      { 'content.format': 'text/markdown', 'content.size_bytes': 5 },
      { 'content.format': 'application/json', 'content.size_bytes': 5 },
      { 'content.format': 'text/markdown' },
      { 'content.format': 'application/json' },
    ]);
    transport.dispose();
  });

  it('is not written of an upload refused before it is sent', async () => {
    const transport = new HttpTransport({
      baseUrl: baseUrl('http://localhost:4000'),
      channels: [],
      timing: DEFAULT_TRANSPORT_TIMING,
      fetch: async () => Response.json({ resourceId: 'uploaded' }),
    });

    await expect(
      new HttpContentTransport(transport).putBinary({
        name: 'A name',
        file: new Blob(['what is uploaded']),
        format: 'text/plain\r\nX-Header: d',
        storageUri: 'file://uploads/a-name.txt',
      }),
    ).rejects.toMatchObject({ name: 'TransportError', code: 'error' });

    expect(payloads()).toEqual([]);
    transport.dispose();
  });

  it("of a read of a resource's bytes says the checksum it asks for, and none when it asks for the display", async () => {
    const transport = new HttpTransport({
      baseUrl: baseUrl('http://localhost:4000'),
      channels: [],
      timing: DEFAULT_TRANSPORT_TIMING,
      fetch: async () =>
        new Response('strokes', { headers: { 'content-type': 'text/plain' } }),
    });
    const content = new HttpContentTransport(transport);

    for (const options of [undefined, { checksum: '9f86d081' }]) {
      await content.getBinary(resourceId('res-1'), options);
      const { stream } = await content.getBinaryStream(
        resourceId('res-1'),
        options,
      );
      await stream.cancel();
    }

    expect(payloads()).toEqual([
      '{"resourceId":"res-1"}',
      '{"resourceId":"res-1","stream":true}',
      '{"resourceId":"res-1","checksum":"9f86d081"}',
      '{"resourceId":"res-1","checksum":"9f86d081","stream":true}',
    ]);
    transport.dispose();
  });

  it('of a read of a conversation and of a run says whose it is, held by the gateway or not; one it does not hold fails as not-found and is reported; and neither read has a span', async () => {
    installTracer(new AlwaysOnSampler());
    const transport = new HttpTransport({
      baseUrl: baseUrl('http://localhost:4000'),
      channels: [],
      timing: DEFAULT_TRANSPORT_TIMING,
      fetch: async () =>
        Response.json({ error: 'No such conversation' }, { status: 404 }),
    });
    const errors: unknown[] = [];
    transport.errors$.subscribe((error) => errors.push(error));
    const content = new HttpContentTransport(transport);

    const failures = [
      await content
        .getConversation(conversationId('c-1'))
        .catch((error: unknown) => error),
      await content
        .getConversationRun(conversationId('c-1'), runId('run-1'))
        .catch((error: unknown) => error),
    ];

    for (const failure of failures)
      expect(failure).toMatchObject({ code: 'not-found', status: 404 });
    expect(errors).toEqual(failures);
    expect(shown('GET')).toHaveLength(2);
    expect(payloads()).toEqual([
      '{"conversationId":"c-1"}',
      '{"conversationId":"c-1","runId":"run-1"}',
    ]);
    expect(exporter.getFinishedSpans()).toEqual([]);
    transport.dispose();
  });
});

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

/** A trace sent on the wire, with a tracestate. */
const CARRIED_WITH_STATE = {
  traceparent: traceparent('1'),
  tracestate: 'vendor=value',
};

describe.each(PROPAGATORS)(
  'a trace on the wire, with $installed installed',
  ({ propagator }) => {
    beforeAll(() => {
      propagation.disable();
      if (propagator !== undefined) propagation.setGlobalPropagator(propagator);
    });
    afterAll(() => propagation.disable());

    it('of a frame that carried one is that trace as it was written, received in a span that is its child', async () => {
      installTracer(new AlwaysOnSampler());
      const payload = TRACELESS.payload;
      if (!isObject(payload)) throw new Error('the case carries no payload');

      const delivered = await deliveredOf({
        ...TRACELESS,
        payload: { ...payload, [TRACE_FIELD]: CARRIED_WITH_STATE },
      });

      await expect.poll(receivedSpans).toHaveLength(1);
      const received = receivedSpans()[0]!;
      expect(received.spanContext().traceId).toBe('1'.repeat(32));
      expect(received.parentSpanContext?.spanId).toBe('1'.repeat(16));
      expect(delivered.trace).toEqual(CARRIED_WITH_STATE);
    });

    it("of an emit made inside a span is that span's, its exact traceparent and tracestate on the request", async () => {
      installTracer(new AlwaysOnSampler());
      mockFetch.mockReset();
      mockFetch.mockResolvedValueOnce({
        ok: true,
        text: async () => JSON.stringify({}),
      });
      const transport = new HttpTransport({
        baseUrl: baseUrl('http://localhost:4000'),
        channels: [TRACELESS_CHANNEL],
        timing: DEFAULT_TRANSPORT_TIMING,
      });

      await withTraceparent(CARRIED_WITH_STATE, () =>
        withSpan('caller', () =>
          transport.emit('beckon:hover', { annotationId: annotationId('a-1') }),
        ),
      );

      const emitted = () =>
        spansNamed(SPAN_BUS_EMIT.replace(TELEMETRY_CHANNEL, 'beckon:hover'));
      await expect.poll(emitted).toHaveLength(1);
      const emit = emitted()[0]!;
      const [caller] = spansNamed('caller');
      expect(emit.parentSpanContext?.spanId).toBe(caller?.spanContext().spanId);
      const { traceId, spanId } = emit.spanContext();
      expect(traceId).toBe('1'.repeat(32));
      const [, sent] = mockFetch.mock.calls[0] as [
        string,
        { headers: Record<string, string> },
      ];
      expect({
        traceparent: sent.headers['traceparent'],
        tracestate: sent.headers['tracestate'],
      }).toEqual({
        traceparent: `00-${traceId}-${spanId}-01`,
        tracestate: 'vendor=value',
      });
      transport.dispose();
    });
  },
);

describe('the trace an emit given one is sent in', () => {
  /** A held job's own trace, begun for a reply that arrived in none: unsampled. */
  const HELD: TraceCarrier = {
    traceparent: `00-${'2'.repeat(32)}-${'2'.repeat(16)}-00`,
  };
  const EMITTED = SPAN_BUS_EMIT.replace(TELEMETRY_CHANNEL, 'beckon:hover');

  /** The headers of the one request `emitting` makes. */
  async function sentHeaders(
    emitting: (transport: HttpTransport) => Promise<unknown>,
  ) {
    mockFetch.mockReset();
    mockFetch.mockResolvedValueOnce({
      ok: true,
      text: async () => JSON.stringify({}),
    });
    const transport = new HttpTransport({
      baseUrl: baseUrl('http://localhost:4000'),
      channels: [TRACELESS_CHANNEL],
      timing: DEFAULT_TRANSPORT_TIMING,
    });
    await emitting(transport);
    transport.dispose();
    const [, sent] = mockFetch.mock.calls[0] as [
      string,
      { headers: Record<string, string> },
    ];
    return sent.headers;
  }
  const hover = { annotationId: annotationId('a-1') };

  it('is that trace where no tracer is installed and no trace is active', async () => {
    const headers = await sentHeaders((transport) =>
      transport.emit('beckon:hover', hover, undefined, undefined, HELD),
    );
    expect(headers['traceparent']).toBe(HELD.traceparent);
  });

  it('is that trace where the installed tracer records and no trace is active: the emit is a span of it', async () => {
    installTracer(new AlwaysOnSampler());
    const headers = await sentHeaders((transport) =>
      transport.emit('beckon:hover', hover, undefined, undefined, HELD),
    );
    await expect.poll(() => spansNamed(EMITTED)).toHaveLength(1);
    const emit = spansNamed(EMITTED)[0]!;
    const { traceId, spanId, traceFlags } = emit.spanContext();
    expect(traceId).toBe('2'.repeat(32));
    expect(emit.parentSpanContext?.spanId).toBe('2'.repeat(16));
    expect(headers['traceparent']).toBe(
      `00-${traceId}-${spanId}-0${traceFlags.toString(16)}`,
    );
  });

  it('is that trace where a span of another trace is active', async () => {
    const headers = await sentHeaders((transport) =>
      withTraceparent({ traceparent: traceparent('3') }, () =>
        transport.emit('beckon:hover', hover, undefined, undefined, HELD),
      ),
    );
    expect(headers['traceparent']).toBe(HELD.traceparent);
  });

  it('is that trace where the installed tracer records a span of another trace that is active: the emit is a span of the given one', async () => {
    installTracer(new AlwaysOnSampler());
    const headers = await sentHeaders((transport) =>
      withSpan('elsewhere', () =>
        transport.emit('beckon:hover', hover, undefined, undefined, HELD),
      ),
    );
    await expect.poll(() => spansNamed(EMITTED)).toHaveLength(1);
    const emit = spansNamed(EMITTED)[0]!;
    const { traceId, spanId, traceFlags } = emit.spanContext();
    expect(traceId).toBe('2'.repeat(32));
    expect(emit.parentSpanContext?.spanId).toBe('2'.repeat(16));
    expect(headers['traceparent']).toBe(
      `00-${traceId}-${spanId}-0${traceFlags.toString(16)}`,
    );
  });

  it('is the active span where it is of that trace', async () => {
    const ofTheJob = `00-${'2'.repeat(32)}-${'5'.repeat(16)}-01`;
    const headers = await sentHeaders((transport) =>
      withTraceparent({ traceparent: ofTheJob }, () =>
        transport.emit('beckon:hover', hover, undefined, undefined, HELD),
      ),
    );
    expect(headers['traceparent']).toBe(ofTheJob);
  });

  it("is that trace where a span of another trace is active, as the transport's actor sends it", async () => {
    mockFetch.mockReset();
    mockFetch.mockResolvedValueOnce({ ok: true });
    const stateUnit = createActorStateUnit({
      baseUrl: 'http://localhost:4000',
      token: 'tok',
      channels: [],
      timing: DEFAULT_TRANSPORT_TIMING,
    });

    await withTraceparent({ traceparent: traceparent('3') }, () =>
      stateUnit.emit('beckon:hover', hover, undefined, undefined, HELD),
    );

    const [, sent] = mockFetch.mock.calls[0] as [
      string,
      { headers: Record<string, string> },
    ];
    expect(sent.headers['traceparent']).toBe(HELD.traceparent);
    stateUnit.dispose();
  });
});
