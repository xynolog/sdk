import { describe, it, expect, beforeEach, afterEach, vi } from 'vitest';
import {
  resourceContextFor,
  annotationContextFor,
} from '../../__tests__/fixtures/gathered-context';
import { mockResource } from '../../__tests__/fixtures/resource';
import {
  BusRequestError,
  EventBus,
  Refused,
  byteSourceOf,
  resourceId,
  annotationId,
  jobId,
  userId,
  DEFAULT_CLIENT_TIMING,
  Bus,
} from '@xynolog/core';
import { Mark } from '../mark';
import { Bind } from '../bind';
import { Gather } from '../gather';
import { Match } from '../match';
import { Yield } from '../yield';
import { Job } from '../job';
import { JobFailedError } from '../job-status-poll';
import type {
  AddRepresentationResponse,
  ByteSource,
  PutBinaryProgress,
  PutRepresentationRequest,
  UploadProgress,
  FailedJobConclusion,
  JobCompleteCommand,
  JobPending,
  JobType,
} from '@xynolog/core';
import type { JobEvent } from '@xynolog/core';
import type {
  EventMap,
  IGatewayOperations,
  ITransport,
  IContentTransport,
  GatheredContext,
} from '@xynolog/core';
import {
  inMemoryTransport,
  gatewayOperationSpies,
} from '../../__tests__/helpers/in-memory-transport';
import { inMemoryContent } from '../../testing';

const RID = resourceId('res-1');
const AID = annotationId('ann-1');
const JID = jobId('j1');
const UID = userId('did:web:test:users:u');
const STARTED = '2026-01-01T00:00:01.000Z';
const ENDED = '2026-01-01T00:01:00.000Z';
/** What the queue holds of job `j1`, of this type, whatever its status. */
const j1 = (type: JobType): Pick<JobPending, 'metadata' | 'params'> => ({
  metadata: {
    id: JID,
    type,
    userId: UID,
    created: '2026-01-01T00:00:00.000Z',
    revision: 1,
    retryCount: 0,
    maxRetries: 1,
  },
  params: { resourceId: RID },
});
// The job's resource is derived FROM the focus — these fixtures carry RID/AID so
// the derivation pins below compare against known values.
const CTX_RES = resourceContextFor('res-1');
const CTX_ANN = annotationContextFor('res-1', 'ann-1');
// The context a match.search for reference `ref-1` is run with.
const REF = annotationId('ref-1');
const CTX_REF = annotationContextFor('res-1', 'ref-1');

/** Answers the request being handled, on any channel, with that channel's payload. */
type Reply = <K extends keyof EventMap>(
  channel: K,
  payload: EventMap[K],
) => void;

/**
 * Mock transport whose `emit(channel, payload, envelope)` looks up a handler
 * and lets it reply on the transport's internal bus, in a frame whose envelope
 * carries the request's `correlationId`. Bus.request reads replies via
 * `frames(resultChannel)` and matches on that envelope; this lets tests script
 * per-call request/response round-trips without faking SSE. A reply is typed
 * by the channel it goes out on, so a scripted payload the spec does not
 * define does not compile.
 */
function createMockTransport(
  responses: Partial<Record<keyof EventMap, (reply: Reply) => void>> = {},
): {
  transport: ITransport;
  emitSpy: ReturnType<typeof vi.fn>;
  transportBus: EventBus;
} {
  const transportBus = new EventBus();
  const emitSpy = vi.fn();

  const replyTo =
    (correlationId: string): Reply =>
    <K extends keyof EventMap>(channel: K, payload: EventMap[K]) => {
      queueMicrotask(() => {
        transportBus.emit(channel, payload, { correlationId });
      });
    };

  const transport: ITransport & IGatewayOperations = {
    ...inMemoryTransport({
      bus: transportBus,
      onEmit: (channel, payload, envelope) => {
        emitSpy(channel, payload, envelope);
        const handler = responses[channel];
        if (!handler) return;
        const correlationId = envelope?.correlationId;
        if (correlationId === undefined) {
          throw new Error(
            `mock transport: ${channel} has a scripted reply but was emitted with no correlationId to answer`,
          );
        }
        handler(replyTo(correlationId));
      },
    }),
    ...gatewayOperationSpies(),
  };

  return { transport, emitSpy, transportBus };
}

function makeMockContent(): IContentTransport {
  return {
    putBinary: vi.fn().mockResolvedValue({ resourceId: 'res-new' }),
    putRepresentation: vi.fn(),
    putMessage: vi.fn(),
    putGivenText: vi.fn(),
    getBinary: vi.fn(),
    getBinaryStream: vi.fn(),
    getResourceGraph: vi.fn(),
    getAnnotations: vi.fn(),
    getAnchoredText: vi.fn(),
    getConversation: vi.fn(),
    getConversationRun: vi.fn(),
    dispose: vi.fn(),
  };
}

// ── Mark ────────────────────────────────────────────────────────────────────

describe('Mark', () => {
  let eventBus: EventBus;
  let mark: Mark;

  beforeEach(() => {
    eventBus = new EventBus();
    const mock = createMockTransport({
      'job:create': (reply) =>
        reply('job:created', { response: { jobId: JID } }),
    });
    mark = new Mark(
      new Bus(mock.transport, DEFAULT_CLIENT_TIMING),
      eventBus,
      DEFAULT_CLIENT_TIMING,
    );
  });

  it('annotation() emits mark:create-request on bus', async () => {
    const mock = createMockTransport({
      'job:create': (reply) =>
        reply('job:created', { response: { jobId: JID } }),
      'mark:create-request': (reply) =>
        reply('mark:create-ok', {
          response: { annotationId: annotationId('ann-new') },
        }),
    });
    const m = new Mark(
      new Bus(mock.transport, DEFAULT_CLIENT_TIMING),
      eventBus,
      DEFAULT_CLIENT_TIMING,
    );
    const result = await m.annotation({
      motivation: 'highlighting',
      target: { source: RID },
    });
    expect(mock.emitSpy).toHaveBeenCalledWith(
      'mark:create-request',
      expect.objectContaining({ resourceId: RID }),
      expect.objectContaining({ correlationId: expect.any(String) }),
    );
    expect(result.annotationId).toBe('ann-new');
  });

  it('delete() emits mark:delete and resolves on mark:delete-ok', async () => {
    const mock = createMockTransport({
      'mark:delete': (reply) =>
        reply('mark:delete-ok', { response: { annotationId: AID } }),
    });
    const m = new Mark(
      new Bus(mock.transport, DEFAULT_CLIENT_TIMING),
      eventBus,
      DEFAULT_CLIENT_TIMING,
    );
    await m.delete(RID, AID);
    expect(mock.emitSpy).toHaveBeenCalledWith(
      'mark:delete',
      expect.objectContaining({ annotationId: AID, resourceId: RID }),
      expect.objectContaining({ correlationId: expect.any(String) }),
    );
  });

  it('delete() REJECTS on mark:delete-failed — a delete failure is not silently dropped', async () => {
    const mock = createMockTransport();
    const m = new Mark(
      new Bus(mock.transport, DEFAULT_CLIENT_TIMING),
      eventBus,
      DEFAULT_CLIENT_TIMING,
    );
    const assertion = expect(m.delete(RID, AID)).rejects.toThrow(/denied/);
    await new Promise((r) => setTimeout(r, 10));
    const cid = mock.emitSpy.mock.calls[0]?.[2]?.correlationId as string;
    mock.transportBus.emit(
      'mark:delete-failed',
      { message: 'denied' },
      { correlationId: cid },
    );
    await assertion;
  });

  it('archive() emits mark:archive and resolves on mark:archive-ok', async () => {
    const mock = createMockTransport({
      'mark:archive': (reply) => reply('mark:archive-ok', {}),
    });
    const m = new Mark(
      new Bus(mock.transport, DEFAULT_CLIENT_TIMING),
      eventBus,
      DEFAULT_CLIENT_TIMING,
    );
    await m.archive(RID);
    expect(mock.emitSpy).toHaveBeenCalledWith(
      'mark:archive',
      expect.objectContaining({ resourceId: RID }),
      expect.objectContaining({ correlationId: expect.any(String) }),
    );
  });

  it('archive() REJECTS on mark:archive-failed — an archive failure is not silently dropped', async () => {
    const mock = createMockTransport();
    const m = new Mark(
      new Bus(mock.transport, DEFAULT_CLIENT_TIMING),
      eventBus,
      DEFAULT_CLIENT_TIMING,
    );
    const assertion = expect(m.archive(RID)).rejects.toThrow(/archive boom/);
    await new Promise((r) => setTimeout(r, 10));
    const cid = mock.emitSpy.mock.calls[0]?.[2]?.correlationId as string;
    mock.transportBus.emit(
      'mark:archive-failed',
      { message: 'archive boom' },
      { correlationId: cid },
    );
    await assertion;
  });

  it('unarchive() emits mark:unarchive and resolves on mark:unarchive-ok', async () => {
    const mock = createMockTransport({
      'mark:unarchive': (reply) => reply('mark:unarchive-ok', {}),
    });
    const m = new Mark(
      new Bus(mock.transport, DEFAULT_CLIENT_TIMING),
      eventBus,
      DEFAULT_CLIENT_TIMING,
    );
    await m.unarchive(RID);
    expect(mock.emitSpy).toHaveBeenCalledWith(
      'mark:unarchive',
      expect.objectContaining({ resourceId: RID }),
      expect.objectContaining({ correlationId: expect.any(String) }),
    );
  });

  it('unarchive() REJECTS on mark:unarchive-failed (a failure is never a silent no-op)', async () => {
    const mock = createMockTransport();
    const m = new Mark(
      new Bus(mock.transport, DEFAULT_CLIENT_TIMING),
      eventBus,
      DEFAULT_CLIENT_TIMING,
    );
    const assertion = expect(m.unarchive(RID)).rejects.toThrow(
      /file not found/,
    );
    await new Promise((r) => setTimeout(r, 10));
    const cid = mock.emitSpy.mock.calls[0]?.[2]?.correlationId as string;
    mock.transportBus.emit(
      'mark:unarchive-failed',
      { message: 'Cannot unarchive: file not found at x' },
      { correlationId: cid },
    );
    await assertion;
  });

  it('updateEntityTypes() emits mark:update-entity-types (diff payload) and resolves on -ok', async () => {
    const mock = createMockTransport({
      'mark:update-entity-types': (reply) =>
        reply('mark:update-entity-types-ok', {}),
    });
    const m = new Mark(
      new Bus(mock.transport, DEFAULT_CLIENT_TIMING),
      eventBus,
      DEFAULT_CLIENT_TIMING,
    );
    await m.updateEntityTypes(RID, ['A'], ['A', 'B']);
    expect(mock.emitSpy).toHaveBeenCalledWith(
      'mark:update-entity-types',
      expect.objectContaining({
        resourceId: RID,
        currentEntityTypes: ['A'],
        updatedEntityTypes: ['A', 'B'],
      }),
      expect.objectContaining({ correlationId: expect.any(String) }),
    );
  });

  it('updateEntityTypes() REJECTS on mark:update-entity-types-failed — a tag write failure is not silently dropped', async () => {
    const mock = createMockTransport();
    const m = new Mark(
      new Bus(mock.transport, DEFAULT_CLIENT_TIMING),
      eventBus,
      DEFAULT_CLIENT_TIMING,
    );
    const assertion = expect(
      m.updateEntityTypes(RID, [], ['Person']),
    ).rejects.toThrow(/rejected/);
    await new Promise((r) => setTimeout(r, 10));
    const cid = mock.emitSpy.mock.calls[0]?.[2]?.correlationId as string;
    mock.transportBus.emit(
      'mark:update-entity-types-failed',
      { message: 'rejected by handler' },
      { correlationId: cid },
    );
    await assertion;
  });

  it('delegate() returns Observable that emits on job:report-progress', async () => {
    const progress: JobEvent<JobCompleteCommand>[] = [];
    const completed = new Promise<void>((resolve) => {
      mark
        .delegate(RID, { motivation: 'linking', entityTypes: ['Person'] })
        .subscribe({
          next: (p) => progress.push(p),
          complete: () => resolve(),
        });
    });

    await new Promise((r) => setTimeout(r, 10));
    // Unified lifecycle: filter by the jobId (`j1`) assigned by job:create.
    // delegate() forwards the inner `progress` field as the Observable's `next`.
    eventBus.emit('job:report-progress', {
      jobId: JID,
      resourceId: RID,
      _userId: UID,
      jobType: 'mark',
      percentage: 50,
      progress: {
        percentage: 50,
        message: { code: 'detecting-entities', entityType: 'Person' },
      },
    });
    eventBus.emit('job:complete', {
      jobId: JID,
      resourceId: RID,
      _userId: UID,
      jobType: 'mark',
      result: { found: 3, persisted: 3 },
    });

    await completed;
    expect(progress.length).toBeGreaterThan(0);
  });

  // The id is what `job.cancel` names, so a follower's caller has it before
  // anything else of the job.
  it("delegate() gives the job's id first, as the queue answered its creation, ahead of a frame it held", async () => {
    const events: JobEvent<JobCompleteCommand>[] = [];
    const completed = new Promise<void>((resolve) => {
      mark
        .delegate(RID, { motivation: 'linking', entityTypes: ['Person'] })
        .subscribe({
          next: (e) => events.push(e),
          complete: () => resolve(),
        });
    });

    // Published before the creation is answered: held until the id is known.
    eventBus.emit('job:report-progress', {
      jobId: JID,
      resourceId: RID,
      _userId: UID,
      jobType: 'mark',
      percentage: 10,
      progress: { percentage: 10 },
    });
    expect(events).toEqual([]);

    await new Promise((r) => setTimeout(r, 10));
    eventBus.emit('job:complete', {
      jobId: JID,
      resourceId: RID,
      _userId: UID,
      jobType: 'mark',
    });
    await completed;

    expect(events.map((e) => e.kind)).toEqual([
      'created',
      'progress',
      'complete',
    ]);
    expect(events[0]).toEqual({ kind: 'created', data: { jobId: JID } });
  });

  it('delegate() falls back to job polling when SSE is silent', async () => {
    vi.useFakeTimers();
    const bus = new EventBus();
    const mock = createMockTransport({
      'job:create': (reply) =>
        reply('job:created', { response: { jobId: JID } }),
      'job:status-requested': (reply) =>
        reply('job:status-result', {
          response: {
            ...j1('mark'),
            status: 'complete',
            startedAt: STARTED,
            completedAt: ENDED,
            result: { found: 5, persisted: 5 },
          },
        }),
    });
    const m = new Mark(
      new Bus(mock.transport, DEFAULT_CLIENT_TIMING),
      bus,
      DEFAULT_CLIENT_TIMING,
    );

    const progress: JobEvent<JobCompleteCommand>[] = [];
    let completed = false;
    m.delegate(RID, { motivation: 'highlighting' }).subscribe({
      next: (p) => progress.push(p),
      complete: () => {
        completed = true;
      },
    });

    await vi.advanceTimersByTimeAsync(100);
    await vi.advanceTimersByTimeAsync(16_000);

    expect(mock.emitSpy).toHaveBeenCalledWith(
      'job:status-requested',
      expect.any(Object),
      expect.objectContaining({ correlationId: expect.any(String) }),
    );
    expect(completed).toBe(true);

    bus.destroy();
    vi.useRealTimers();
  });

  it("delegate() awaited gives the mark job's completion, its result a mark job's", async () => {
    const done = mark
      .delegate(RID, { motivation: 'highlighting' })
      .run(() => {});
    await new Promise((r) => setTimeout(r, 10));
    eventBus.emit('job:complete', {
      jobId: JID,
      resourceId: RID,
      jobType: 'mark',
      result: { found: 3, persisted: 2, errors: 1 },
    });

    const completion = await done;
    // Typed by the verb: a mark job's result is its counts or a decline, so
    // one narrowing reads the counts.
    const counts =
      completion.result && 'found' in completion.result
        ? completion.result
        : undefined;
    expect(counts).toEqual({ found: 3, persisted: 2, errors: 1 });
  });

  it("delegate() errors when the job's status carries another verb's result: it is not the job that was delegated", async () => {
    vi.useFakeTimers();
    const bus = new EventBus();
    const mock = createMockTransport({
      'job:create': (reply) =>
        reply('job:created', { response: { jobId: JID } }),
      'job:status-requested': (reply) =>
        reply('job:status-result', {
          response: {
            ...j1('mark'),
            status: 'complete',
            startedAt: STARTED,
            completedAt: ENDED,
            result: {
              resourceId: resourceId('res-made'),
              resourceName: 'Made',
              truncated: false,
              citations: 0,
              citationsDropped: 0,
            },
          },
        }),
    });
    const m = new Mark(
      new Bus(mock.transport, DEFAULT_CLIENT_TIMING),
      bus,
      DEFAULT_CLIENT_TIMING,
    );

    let failure: unknown;
    let completed = false;
    m.delegate(RID, { motivation: 'highlighting' }).subscribe({
      error: (e) => {
        failure = e;
      },
      complete: () => {
        completed = true;
      },
    });
    await vi.advanceTimersByTimeAsync(100);
    await vi.advanceTimersByTimeAsync(16_000);

    expect(completed).toBe(false);
    // Not a failed job: the transport's code for a failure no other names.
    expect(failure).toMatchObject({
      code: 'error',
      message: "The status of job j1 is not a completed mark job's",
    });

    bus.destroy();
    vi.useRealTimers();
  });

  it("delegate() errors on a job:complete of its job that is another verb's", async () => {
    const failed = new Promise<Error>((resolve) => {
      mark
        .delegate(RID, { motivation: 'highlighting' })
        .subscribe({ error: resolve });
    });
    await new Promise((r) => setTimeout(r, 10));
    eventBus.emit('job:complete', {
      jobId: JID,
      resourceId: RID,
      jobType: 'yield',
      result: {
        resourceId: resourceId('res-made'),
        resourceName: 'Made',
        truncated: false,
        citations: 0,
        citationsDropped: 0,
      },
    });

    expect(await failed).toMatchObject({
      code: 'error',
      message: "A job:complete of job j1 is not a completed mark job's",
    });
  });

  it('delegate() SSE completion wins over polling', async () => {
    vi.useFakeTimers();
    const bus = new EventBus();
    const mock = createMockTransport({
      'job:create': (reply) =>
        reply('job:created', { response: { jobId: JID } }),
    });
    const m = new Mark(
      new Bus(mock.transport, DEFAULT_CLIENT_TIMING),
      bus,
      DEFAULT_CLIENT_TIMING,
    );

    let completed = false;
    m.delegate(RID, {
      motivation: 'linking',
      entityTypes: ['Person'],
    }).subscribe({
      next: () => {},
      complete: () => {
        completed = true;
      },
    });

    await vi.advanceTimersByTimeAsync(100);
    bus.emit('job:complete', {
      jobId: JID,
      resourceId: RID,
      _userId: UID,
      jobType: 'mark',
      result: { found: 0, persisted: 0 },
    });
    expect(completed).toBe(true);

    bus.destroy();
    vi.useRealTimers();
  });

  it('delegate() progress resets poll timer', async () => {
    vi.useFakeTimers();
    const bus = new EventBus();
    const mock = createMockTransport({
      'job:create': (reply) =>
        reply('job:created', { response: { jobId: JID } }),
    });
    const m = new Mark(
      new Bus(mock.transport, DEFAULT_CLIENT_TIMING),
      bus,
      DEFAULT_CLIENT_TIMING,
    );

    m.delegate(RID, { motivation: 'highlighting' }).subscribe({
      next: () => {},
      error: () => {},
    });

    await vi.advanceTimersByTimeAsync(100);
    await vi.advanceTimersByTimeAsync(9_000);
    bus.emit('job:report-progress', {
      jobId: JID,
      resourceId: RID,
      _userId: UID,
      jobType: 'mark',
      percentage: 50,
      progress: { percentage: 50, message: { code: 'analyzing' } },
    });

    await vi.advanceTimersByTimeAsync(9_000);
    expect(mock.emitSpy).not.toHaveBeenCalledWith(
      'job:status-requested',
      expect.any(Object),
    );

    bus.destroy();
    vi.useRealTimers();
  });

  // ── A retryable failure is not the end ───────────────────────────────
  // The queue re-queues a transient failure while the budget has room, and
  // the work continues on a fresh worker. A stream that ended on every
  // `job:fail` would report a RECOVERING run as a failed one — and the
  // consumer would never see the completion that follows. `willRetry`
  // (stamped by the worker from the same predicate the queue applies) is
  // what separates the two.

  it('delegate() survives a retryable failure and completes on the later terminal', async () => {
    const bus = new EventBus();
    const mock = createMockTransport({
      'job:create': (reply) =>
        reply('job:created', { response: { jobId: JID } }),
    });
    const m = new Mark(
      new Bus(mock.transport, DEFAULT_CLIENT_TIMING),
      bus,
      DEFAULT_CLIENT_TIMING,
    );

    const events: string[] = [];
    let errored: Error | null = null;
    let completed = false;
    m.delegate(RID, { motivation: 'highlighting' }).subscribe({
      next: (e) => events.push(e.kind),
      error: (e: Error) => {
        errored = e;
      },
      complete: () => {
        completed = true;
      },
    });
    await new Promise((r) => setTimeout(r, 0));

    const fail = (willRetry: boolean) =>
      bus.emit('job:fail', {
        jobId: JID,
        resourceId: RID,
        jobType: 'mark',
        error: 'transient blip',
        willRetry,
      });

    fail(true);
    expect(errored).toBeNull(); // the run is not over
    expect(completed).toBe(false);

    // Progress must keep flowing on the retried attempt, too — a
    // takeUntil(fail$) would silence it even when the stream survives.
    bus.emit('job:report-progress', {
      jobId: JID,
      resourceId: RID,
      jobType: 'mark',
      percentage: 20,
      progress: { percentage: 20 },
    });

    bus.emit('job:complete', {
      jobId: JID,
      resourceId: RID,
      jobType: 'mark',
    });

    expect(errored).toBeNull();
    expect(completed).toBe(true);
    expect(events).toContain('failed'); // surfaced as an EVENT, not a throw
    expect(events).toContain('progress'); // and the retry's progress arrived
    expect(events).toContain('complete');

    bus.destroy();
  });

  // ── A refused frame of the lifecycle ─────────────────────────────────
  // It names no job, so it is reported to the follower once its job has an
  // id, in the order it came, and it is no word of the job.

  it('delegate() reports a refused frame of the lifecycle once its job has an id, and follows on to the completion', async () => {
    const bus = new EventBus();
    const mock = createMockTransport({
      'job:create': (reply) =>
        reply('job:created', { response: { jobId: JID } }),
    });
    const m = new Mark(
      new Bus(mock.transport, DEFAULT_CLIENT_TIMING),
      bus,
      DEFAULT_CLIENT_TIMING,
    );

    const events: JobEvent<JobCompleteCommand>[] = [];
    let completed = false;
    m.delegate(RID, { motivation: 'highlighting' }).subscribe({
      next: (e) => events.push(e),
      complete: () => {
        completed = true;
      },
    });
    // Before the reply to job:create is handled.
    bus.emit(
      'job:fail',
      new Refused({
        channel: 'job:fail',
        member: 'payload.error',
        reason: 'lacks',
        payload: { jobId: JID },
      }),
    );
    await new Promise((r) => setTimeout(r, 0));

    bus.emit(
      'job:report-progress',
      new Refused({
        channel: 'job:report-progress',
        member: 'payload.jobId',
        reason: 'lacks',
        payload: { percentage: 10 },
      }),
    );
    expect(completed).toBe(false);
    bus.emit('job:complete', { jobId: JID, resourceId: RID, jobType: 'mark' });

    expect(events.map((e) => e.kind)).toEqual([
      'created',
      'refused',
      'refused',
      'complete',
    ]);
    expect(events[1]).toEqual({
      kind: 'refused',
      data: { channel: 'job:fail', member: 'payload.error', reason: 'lacks' },
    });
    expect(events[2]).toEqual({
      kind: 'refused',
      data: {
        channel: 'job:report-progress',
        member: 'payload.jobId',
        reason: 'lacks',
      },
    });
    expect(completed).toBe(true);

    bus.destroy();
  });

  it('delegate() takes a refused frame for no word of the job: its silence goes on being counted, and the status is asked for', async () => {
    vi.useFakeTimers();
    const bus = new EventBus();
    const mock = createMockTransport({
      'job:create': (reply) =>
        reply('job:created', { response: { jobId: JID } }),
    });
    const m = new Mark(
      new Bus(mock.transport, DEFAULT_CLIENT_TIMING),
      bus,
      DEFAULT_CLIENT_TIMING,
    );
    m.delegate(RID, { motivation: 'highlighting' }).subscribe({
      next: () => {},
      error: () => {},
    });

    await vi.advanceTimersByTimeAsync(100);
    await vi.advanceTimersByTimeAsync(
      DEFAULT_CLIENT_TIMING.jobSilenceMs - 1_000,
    );
    bus.emit(
      'job:complete',
      new Refused({
        channel: 'job:complete',
        member: 'payload.jobId',
        reason: 'lacks',
        payload: { resourceId: RID, jobType: 'mark' },
      }),
    );
    await vi.advanceTimersByTimeAsync(1_000);

    expect(mock.emitSpy).toHaveBeenCalledWith(
      'job:status-requested',
      { jobId: JID },
      expect.objectContaining({ correlationId: expect.any(String) }),
    );

    bus.destroy();
    vi.useRealTimers();
  });

  it('delegate() still errors when the failure IS terminal', async () => {
    const bus = new EventBus();
    const mock = createMockTransport({
      'job:create': (reply) =>
        reply('job:created', { response: { jobId: JID } }),
    });
    const m = new Mark(
      new Bus(mock.transport, DEFAULT_CLIENT_TIMING),
      bus,
      DEFAULT_CLIENT_TIMING,
    );

    const err = await new Promise<Error>((resolve) => {
      m.delegate(RID, { motivation: 'highlighting' }).subscribe({
        error: resolve,
      });
      setTimeout(
        () =>
          bus.emit('job:fail', {
            jobId: JID,
            resourceId: RID,
            jobType: 'mark',
            error: 'budget spent',
            willRetry: false,
          }),
        0,
      );
    });
    expect(err.message).toBe('budget spent');
    // A failure a caller can route on: the code every SDK reports for it.
    expect(err).toBeInstanceOf(JobFailedError);
    expect((err as JobFailedError).code).toBe('job.failed');
    expect((err as JobFailedError).jobId).toBe('j1');
    bus.destroy();
  });

  it('delegate() treats an ABSENT willRetry as terminal — an older worker must not hang the stream', async () => {
    const bus = new EventBus();
    const mock = createMockTransport({
      'job:create': (reply) =>
        reply('job:created', { response: { jobId: JID } }),
    });
    const m = new Mark(
      new Bus(mock.transport, DEFAULT_CLIENT_TIMING),
      bus,
      DEFAULT_CLIENT_TIMING,
    );

    const err = await new Promise<Error>((resolve) => {
      m.delegate(RID, { motivation: 'highlighting' }).subscribe({
        error: resolve,
      });
      setTimeout(
        () =>
          bus.emit('job:fail', {
            jobId: JID,
            resourceId: RID,
            jobType: 'mark',
            error: 'no field',
          }),
        0,
      );
    });
    expect(err.message).toBe('no field');
    bus.destroy();
  });

  it("delegate() ends as cancelled when the job's status says it was", async () => {
    vi.useFakeTimers();
    const bus = new EventBus();
    const mock = createMockTransport({
      'job:create': (reply) =>
        reply('job:created', { response: { jobId: JID } }),
      'job:status-requested': (reply) =>
        reply('job:status-result', {
          response: { ...j1('mark'), status: 'cancelled', completedAt: ENDED },
        }),
    });
    const m = new Mark(
      new Bus(mock.transport, DEFAULT_CLIENT_TIMING),
      bus,
      DEFAULT_CLIENT_TIMING,
    );

    let failure: unknown;
    m.delegate(RID, { motivation: 'highlighting' }).subscribe({
      error: (e) => {
        failure = e;
      },
    });
    await vi.advanceTimersByTimeAsync(100);
    await vi.advanceTimersByTimeAsync(16_000);

    expect(failure).toMatchObject({
      name: 'JobCancelledError',
      code: 'job.cancelled',
      message: 'The job was cancelled',
      jobId: 'j1',
    });
    // Asked about once: a cancelled job is over.
    expect(
      mock.emitSpy.mock.calls.filter(
        ([channel]) => channel === 'job:status-requested',
      ),
    ).toHaveLength(1);
    bus.destroy();
    vi.useRealTimers();
  });

  it('delegate() ends as cancelled when the dispatcher announces it of its job, and passes over the cancellation of another', async () => {
    const bus = new EventBus();
    const mock = createMockTransport({
      'job:create': (reply) =>
        reply('job:created', { response: { jobId: JID } }),
    });
    const m = new Mark(
      new Bus(mock.transport, DEFAULT_CLIENT_TIMING),
      bus,
      DEFAULT_CLIENT_TIMING,
    );

    let failure: unknown;
    m.delegate(RID, { motivation: 'highlighting' }).subscribe({
      error: (e) => {
        failure = e;
      },
    });
    await new Promise((r) => setTimeout(r, 0));

    const cancelled = (id: string) =>
      bus.emit('job:conclude', {
        jobId: jobId(id),
        jobType: 'mark',
        resourceId: RID,
        outcome: 'cancelled',
        requester: UID,
        cancelledBy: UID,
      });

    cancelled('another');
    expect(failure).toBeUndefined();
    cancelled('j1');
    expect(failure).toMatchObject({
      name: 'JobCancelledError',
      code: 'job.cancelled',
      message: 'The job was cancelled',
      jobId: 'j1',
    });
    expect(
      mock.emitSpy.mock.calls.filter(
        ([channel]) => channel === 'job:status-requested',
      ),
    ).toHaveLength(0);
    bus.destroy();
  });

  it("delegate() reads the conclusion of a silent worker's job as the job:fail it stands for", async () => {
    vi.useFakeTimers();
    const bus = new EventBus();
    const mock = createMockTransport({
      'job:create': (reply) =>
        reply('job:created', { response: { jobId: JID } }),
    });
    const m = new Mark(
      new Bus(mock.transport, DEFAULT_CLIENT_TIMING),
      bus,
      DEFAULT_CLIENT_TIMING,
    );

    const events: JobEvent<JobCompleteCommand>[] = [];
    let failure: unknown;
    m.delegate(RID, { motivation: 'highlighting' }).subscribe({
      next: (e) => events.push(e),
      error: (e) => {
        failure = e;
      },
    });
    await vi.advanceTimersByTimeAsync(100);

    const swept: FailedJobConclusion = {
      _userId: userId('did:web:test:services:dispatcher'),
      jobId: JID,
      jobType: 'mark',
      resourceId: RID,
      outcome: 'failed',
      requester: UID,
      attempt: 1,
      error: 'worker presumed dead',
      failureClass: 'transient',
      willRetry: true,
    };
    bus.emit('job:conclude', swept);

    expect(failure).toBeUndefined();
    expect(events).toEqual([
      { kind: 'created', data: { jobId: JID } },
      {
        kind: 'failed',
        data: {
          _userId: 'did:web:test:services:dispatcher',
          jobId: 'j1',
          jobType: 'mark',
          resourceId: 'res-1',
          attempt: 1,
          error: 'worker presumed dead',
          failureClass: 'transient',
          willRetry: true,
        },
      },
    ]);
    // The attempt that died is not asked about.
    await vi.advanceTimersByTimeAsync(DEFAULT_CLIENT_TIMING.jobSilenceMs * 2);
    expect(
      mock.emitSpy.mock.calls.filter(
        ([channel]) => channel === 'job:status-requested',
      ),
    ).toHaveLength(0);

    bus.emit('job:conclude', { ...swept, attempt: 2, willRetry: false });
    expect(failure).toBeInstanceOf(JobFailedError);
    expect(failure).toMatchObject({
      code: 'job.failed',
      message: 'worker presumed dead',
      jobId: 'j1',
      failureClass: 'transient',
    });
    expect(events).toHaveLength(2);
    bus.destroy();
    vi.useRealTimers();
  });

  it("delegate() reports a failure it learned from the job's status under the same code", async () => {
    vi.useFakeTimers();
    const bus = new EventBus();
    const mock = createMockTransport({
      'job:create': (reply) =>
        reply('job:created', { response: { jobId: JID } }),
      'job:status-requested': (reply) =>
        reply('job:status-result', {
          response: {
            ...j1('mark'),
            status: 'failed',
            startedAt: STARTED,
            completedAt: ENDED,
            error: 'worker gave up',
            failureClass: 'deterministic',
          },
        }),
    });
    const m = new Mark(
      new Bus(mock.transport, DEFAULT_CLIENT_TIMING),
      bus,
      DEFAULT_CLIENT_TIMING,
    );

    let failure: unknown;
    m.delegate(RID, { motivation: 'highlighting' }).subscribe({
      error: (e) => {
        failure = e;
      },
    });
    await vi.advanceTimersByTimeAsync(100);
    await vi.advanceTimersByTimeAsync(16_000);

    expect(failure).toBeInstanceOf(JobFailedError);
    expect((failure as JobFailedError).code).toBe('job.failed');
    expect((failure as JobFailedError).message).toBe('worker gave up');
    expect((failure as JobFailedError).failureClass).toBe('deterministic');
    bus.destroy();
    vi.useRealTimers();
  });

  it('delegate() asks again at the next poll for a status the follow rule asks again for', async () => {
    vi.useFakeTimers();
    const bus = new EventBus();
    const mock = createMockTransport({
      'job:create': (reply) =>
        reply('job:created', { response: { jobId: JID } }),
      'job:status-requested': (reply) =>
        reply('job:status-failed', {
          message: 'the queue is not answering',
          code: 'peer-unavailable',
        }),
    });
    const m = new Mark(
      new Bus(mock.transport, DEFAULT_CLIENT_TIMING),
      bus,
      DEFAULT_CLIENT_TIMING,
    );

    let ended = false;
    m.delegate(RID, { motivation: 'highlighting' }).subscribe({
      error: () => {
        ended = true;
      },
      complete: () => {
        ended = true;
      },
    });
    await vi.advanceTimersByTimeAsync(100);
    await vi.advanceTimersByTimeAsync(16_000);

    // `bus.peer-unavailable` is a code of the follow rule: the job is still followed, and asked about again.
    expect(
      mock.emitSpy.mock.calls.filter(
        ([channel]) => channel === 'job:status-requested',
      ),
    ).toHaveLength(2);
    expect(ended).toBe(false);
    bus.destroy();
    vi.useRealTimers();
  });

  it('delegate() ends with what a status ask failed with when the follow rule does not ask again for its code, and cancels nothing', async () => {
    vi.useFakeTimers();
    const bus = new EventBus();
    const mock = createMockTransport({
      'job:create': (reply) =>
        reply('job:created', { response: { jobId: JID } }),
      // A refusal that states no code: a job's record deleted among them.
      'job:status-requested': (reply) =>
        reply('job:status-failed', { message: 'no such job' }),
    });
    const m = new Mark(
      new Bus(mock.transport, DEFAULT_CLIENT_TIMING),
      bus,
      DEFAULT_CLIENT_TIMING,
    );

    let failure: unknown;
    m.delegate(RID, { motivation: 'highlighting' }).subscribe({
      error: (e) => {
        failure = e;
      },
    });
    await vi.advanceTimersByTimeAsync(100);
    await vi.advanceTimersByTimeAsync(16_000);

    expect(failure).toBeInstanceOf(BusRequestError);
    expect((failure as BusRequestError).code).toBe('bus.rejected');
    const asked = (name: string) =>
      mock.emitSpy.mock.calls.filter(([channel]) => channel === name);
    // Asked about once: the follower ended there, and the job was left alone.
    expect(asked('job:status-requested')).toHaveLength(1);
    expect(asked('job:cancel-requested')).toHaveLength(0);
    bus.destroy();
    vi.useRealTimers();
  });

  it('delegate() asks for a status one at a time: a poll that comes round while the last ask is unanswered asks nothing', async () => {
    vi.useFakeTimers();
    const bus = new EventBus();
    const mock = createMockTransport({
      'job:create': (reply) =>
        reply('job:created', { response: { jobId: JID } }),
      // Never answered: each ask is settled only by its own deadline.
      'job:status-requested': () => {},
    });
    const m = new Mark(
      new Bus(mock.transport, DEFAULT_CLIENT_TIMING),
      bus,
      DEFAULT_CLIENT_TIMING,
    );
    const asked = () =>
      mock.emitSpy.mock.calls.filter(
        ([channel]) => channel === 'job:status-requested',
      );

    m.delegate(RID, { motivation: 'highlighting' }).subscribe({
      error: () => {},
    });
    await vi.advanceTimersByTimeAsync(100);
    // The silence, then four polls, all inside the first ask's deadline.
    await vi.advanceTimersByTimeAsync(
      DEFAULT_CLIENT_TIMING.jobSilenceMs +
        4 * DEFAULT_CLIENT_TIMING.jobStatusPollMs,
    );
    expect(asked()).toHaveLength(1);
    // The first ask times out; the poll after that asks again.
    await vi.advanceTimersByTimeAsync(
      DEFAULT_CLIENT_TIMING.busRequestTimeoutMs,
    );
    expect(asked()).toHaveLength(2);
    bus.destroy();
    vi.useRealTimers();
  });

  it('delegate() ends with what a status ask failed with when that is no failed request', async () => {
    vi.useFakeTimers();
    const bus = new EventBus();
    const broken = new TypeError('the transport broke');
    const mock = createMockTransport({
      'job:create': (reply) =>
        reply('job:created', { response: { jobId: JID } }),
      'job:status-requested': () => {
        throw broken;
      },
    });
    const m = new Mark(
      new Bus(mock.transport, DEFAULT_CLIENT_TIMING),
      bus,
      DEFAULT_CLIENT_TIMING,
    );

    let failure: unknown;
    m.delegate(RID, { motivation: 'highlighting' }).subscribe({
      error: (e) => {
        failure = e;
      },
    });
    await vi.advanceTimersByTimeAsync(100);
    await vi.advanceTimersByTimeAsync(16_000);

    expect(failure).toBe(broken);
    // Asked about once: the follower ended there.
    expect(
      mock.emitSpy.mock.calls.filter(
        ([channel]) => channel === 'job:status-requested',
      ),
    ).toHaveLength(1);
    bus.destroy();
    vi.useRealTimers();
  });
});

// ── Bind ────────────────────────────────────────────────────────────────────

describe('Bind', () => {
  it('body() emits bind:update-body and resolves on bind:body-updated', async () => {
    const mock = createMockTransport({
      'bind:update-body': (reply) => reply('bind:body-updated', {}),
    });
    const bind = new Bind(
      new Bus(mock.transport, DEFAULT_CLIENT_TIMING),
      new EventBus(),
    );
    await bind.body(RID, AID, [
      {
        op: 'add',
        item: { type: 'SpecificResource', source: resourceId('res-2') },
      },
    ]);
    expect(mock.emitSpy).toHaveBeenCalledWith(
      'bind:update-body',
      expect.objectContaining({
        annotationId: AID,
        resourceId: RID,
        operations: expect.any(Array),
      }),
      expect.objectContaining({ correlationId: expect.any(String) }),
    );
  });

  it('body() REJECTS on bind:body-update-failed — a bind failure is not silently dropped', async () => {
    const mock = createMockTransport();
    const bind = new Bind(
      new Bus(mock.transport, DEFAULT_CLIENT_TIMING),
      new EventBus(),
    );
    const assertion = expect(
      bind.body(RID, AID, [
        {
          op: 'add',
          item: { type: 'SpecificResource', source: resourceId('res-2') },
        },
      ]),
    ).rejects.toThrow(/rejected/);
    await new Promise((r) => setTimeout(r, 10));
    const cid = mock.emitSpy.mock.calls[0]?.[2]?.correlationId as string;
    mock.transportBus.emit(
      'bind:body-update-failed',
      { message: 'rejected by handler' },
      { correlationId: cid },
    );
    await assertion;
  });
});

// ── Gather ──────────────────────────────────────────────────────────────────

describe('Gather', () => {
  let eventBus: EventBus;
  let gather: Gather;
  let emitSpy: ReturnType<typeof vi.fn>;

  beforeEach(() => {
    eventBus = new EventBus();
    const mock = createMockTransport();
    emitSpy = mock.emitSpy;
    gather = new Gather(
      mock.transport,
      new Bus(mock.transport, DEFAULT_CLIENT_TIMING),
      eventBus,
      DEFAULT_CLIENT_TIMING,
    );
  });

  it('annotation() emits gather:requested on bus', () => {
    const asking = gather
      .annotation(RID, AID, { contextWindow: 2000 })
      .subscribe(() => {});
    return new Promise<void>((resolve) =>
      setTimeout(() => {
        expect(emitSpy).toHaveBeenCalledWith(
          'gather:requested',
          expect.objectContaining({
            annotationId: AID,
            resourceId: RID,
            options: { contextWindow: 2000 },
          }),
          expect.objectContaining({ correlationId: expect.any(String) }),
        );
        // Abandons the request, which nobody answers here.
        asking.unsubscribe();
        resolve();
      }, 20),
    );
  });

  it('annotation() completes on gather:complete', async () => {
    const answeredTransport = createMockTransport({
      'gather:requested': (reply) =>
        reply('gather:complete', { annotationId: AID, response: CTX_ANN }),
    }).transport;
    const answered = new Gather(
      answeredTransport,
      new Bus(answeredTransport, DEFAULT_CLIENT_TIMING),
      eventBus,
      DEFAULT_CLIENT_TIMING,
    );
    const gathered: unknown[] = [];
    await new Promise<void>((resolve) => {
      answered.annotation(RID, AID).subscribe({
        next: (result) => gathered.push(result),
        complete: () => resolve(),
      });
    });
    expect(gathered).toEqual([{ annotationId: AID, response: CTX_ANN }]);
  });

  it('annotation() errors on gather:failed', async () => {
    const refusedTransport = createMockTransport({
      'gather:requested': (reply) =>
        reply('gather:failed', { annotationId: AID, message: 'boom' }),
    }).transport;
    const refused = new Gather(
      refusedTransport,
      new Bus(refusedTransport, DEFAULT_CLIENT_TIMING),
      eventBus,
      DEFAULT_CLIENT_TIMING,
    );
    const err = await new Promise<Error>((resolve) => {
      refused
        .annotation(RID, AID)
        .subscribe({ error: (error: Error) => resolve(error) });
    });
    expect(err.message).toBe('boom');
  });
});

// ── Match ───────────────────────────────────────────────────────────────────

describe('Match', () => {
  let eventBus: EventBus;
  let match: Match;
  let emitSpy: ReturnType<typeof vi.fn>;

  beforeEach(() => {
    eventBus = new EventBus();
    const mock = createMockTransport();
    emitSpy = mock.emitSpy;
    match = new Match(
      mock.transport,
      new Bus(mock.transport, DEFAULT_CLIENT_TIMING),
      eventBus,
      DEFAULT_CLIENT_TIMING,
    );
  });

  it('search() emits match:search-requested on bus', () => {
    const asking = match.search(RID, REF, CTX_REF).subscribe(() => {});
    return new Promise<void>((resolve) =>
      setTimeout(() => {
        expect(emitSpy).toHaveBeenCalledWith(
          'match:search-requested',
          expect.objectContaining({
            resourceId: RID,
            referenceId: 'ref-1',
          }),
          expect.objectContaining({ correlationId: expect.any(String) }),
        );
        // Abandons the request, which nobody answers here.
        asking.unsubscribe();
        resolve();
      }, 20),
    );
  });

  it('search() completes on match:search-results', async () => {
    const answeredTransport = createMockTransport({
      'match:search-requested': (reply) =>
        reply('match:search-results', { referenceId: REF, response: [] }),
    }).transport;
    const answered = new Match(
      answeredTransport,
      new Bus(answeredTransport, DEFAULT_CLIENT_TIMING),
      eventBus,
      DEFAULT_CLIENT_TIMING,
    );
    const results: unknown[] = [];
    await new Promise<void>((resolve) => {
      answered.search(RID, REF, CTX_REF).subscribe({
        next: (result) => results.push(result),
        complete: () => resolve(),
      });
    });
    expect(results).toEqual([{ referenceId: REF, response: [] }]);
  });

  it('search() errors on match:search-failed, with what went wrong', async () => {
    const refusedTransport = createMockTransport({
      'match:search-requested': (reply) =>
        reply('match:search-failed', {
          referenceId: REF,
          message: 'no results',
        }),
    }).transport;
    const refused = new Match(
      refusedTransport,
      new Bus(refusedTransport, DEFAULT_CLIENT_TIMING),
      eventBus,
      DEFAULT_CLIENT_TIMING,
    );
    const err = await new Promise<Error>((resolve) => {
      refused
        .search(RID, REF, CTX_REF)
        .subscribe({ error: (error: Error) => resolve(error) });
    });
    expect(err.message).toBe('no results');
  });
});

// ── Yield ───────────────────────────────────────────────────────────────────

describe('Job', () => {
  // A cancellation says WHICH job. Awaited: the caller learns whether the
  // queue acted on it.
  it('cancel(jobId) targets one job and resolves with whether the queue acted on it', async () => {
    const bus = new EventBus();
    const mock = createMockTransport({
      'job:cancel-requested': (reply) =>
        reply('job:cancel-ok', { response: { cancelled: true } }),
    });
    const j = new Job(
      mock.transport,
      new Bus(mock.transport, DEFAULT_CLIENT_TIMING),
      bus,
      DEFAULT_CLIENT_TIMING,
    );

    await expect(j.cancel(jobId('j-42'))).resolves.toBe(true);
    expect(mock.emitSpy).toHaveBeenCalledWith(
      'job:cancel-requested',
      { jobId: 'j-42' },
      expect.objectContaining({ correlationId: expect.any(String) }),
    );
    bus.destroy();
  });

  it('cancel(jobId) REJECTS on job:cancel-failed (a queue error is not swallowed)', async () => {
    const mock = createMockTransport();
    const job = new Job(
      mock.transport,
      new Bus(mock.transport, DEFAULT_CLIENT_TIMING),
      new EventBus(),
      DEFAULT_CLIENT_TIMING,
    );
    const assertion = expect(job.cancel(jobId('j-42'))).rejects.toThrow(
      /queue down/,
    );
    await new Promise((r) => setTimeout(r, 10));
    const cid = mock.emitSpy.mock.calls[0]?.[2]?.correlationId as string;
    mock.transportBus.emit(
      'job:cancel-failed',
      { message: 'queue down' },
      { correlationId: cid },
    );
    await assertion;
  });
});

describe('Job.pollUntilComplete', () => {
  it('a job that does not end within the time allowed fails as a timeout, under its code', async () => {
    vi.useFakeTimers();
    const mock = createMockTransport({
      'job:status-requested': (reply) =>
        reply('job:status-result', {
          response: {
            ...j1('mark'),
            status: 'running',
            startedAt: STARTED,
            progress: {},
          },
        }),
    });
    const job = new Job(
      mock.transport,
      new Bus(mock.transport, DEFAULT_CLIENT_TIMING),
      new EventBus(),
      DEFAULT_CLIENT_TIMING,
    );

    const polling = job.pollUntilComplete(jobId('j1'), {
      everyMs: 10,
      withinMs: 50,
    });
    const refusal = expect(polling).rejects.toMatchObject({
      code: 'bus.timeout',
    });
    await vi.advanceTimersByTimeAsync(200);
    await refusal;
    vi.useRealTimers();
  });
});

describe('Yield', () => {
  let eventBus: EventBus;
  let content: IContentTransport;
  let yld: Yield;
  let emitSpy: ReturnType<typeof vi.fn>;

  beforeEach(() => {
    eventBus = new EventBus();
    content = makeMockContent();
    const mock = createMockTransport({
      'yield:clone-token-requested': (reply) =>
        reply('yield:clone-token-generated', {
          response: {
            token: 'tok',
            expiresAt: '2026-01-01',
            resource: mockResource('res-1'),
          },
        }),
      'job:create': (reply) =>
        reply('job:created', { response: { jobId: JID } }),
    });
    emitSpy = mock.emitSpy;
    yld = new Yield(
      new Bus(mock.transport, DEFAULT_CLIENT_TIMING),
      eventBus,
      content,
      DEFAULT_CLIENT_TIMING,
    );
  });

  it('resource() delegates to content.putBinary', async () => {
    const result = await yld.resource({
      name: 'doc',
      file: new File(['hi'], 'doc.txt'),
      format: 'text/plain',
      storageUri: 'file://x',
    });
    expect(content.putBinary).toHaveBeenCalled();
    expect(result.resourceId).toBe('res-new');
  });

  it('resource() emits started → progress* → finished as the upload runs', async () => {
    // Capture the onProgress hook so we can drive byte progress from
    // outside the namespace, simulating what HttpContentTransport's XHR
    // path would feed in.
    let captured: {
      onProgress?: (e: { bytesUploaded: number; totalBytes: number }) => void;
    } = {};
    let resolveUpload!: (value: { resourceId: string }) => void;
    const uploadPromise = new Promise<{ resourceId: string }>((r) => {
      resolveUpload = r;
    });
    (content.putBinary as ReturnType<typeof vi.fn>).mockImplementation(
      (_req: unknown, opts: typeof captured) => {
        captured = opts ?? {};
        return uploadPromise;
      },
    );

    const events: UploadProgress[] = [];
    const file = new Blob([new Uint8Array(1024)]); // 1 KB pre-flight size
    yld
      .resource({
        name: 'doc',
        file,
        format: 'text/plain',
        storageUri: 'file://x',
      })
      .subscribe({
        next: (e) => events.push(e),
      });

    // `started` fires synchronously on subscribe.
    expect(events).toEqual([{ phase: 'started', totalBytes: 1024 }]);

    // Drive a couple of progress events through the captured hook.
    captured.onProgress?.({ bytesUploaded: 512, totalBytes: 1024 });
    captured.onProgress?.({ bytesUploaded: 1024, totalBytes: 1024 });

    expect(events).toEqual([
      { phase: 'started', totalBytes: 1024 },
      { phase: 'progress', bytesUploaded: 512, totalBytes: 1024 },
      { phase: 'progress', bytesUploaded: 1024, totalBytes: 1024 },
    ]);

    // Resolve the upload; `finished` fires.
    resolveUpload({ resourceId: 'res-new' });
    await uploadPromise;
    // Allow the .then() callback to run.
    await new Promise((r) => setTimeout(r, 0));

    expect(events.at(-1)).toMatchObject({ phase: 'finished' });
    expect(events.filter((e) => e.phase === 'progress')).toHaveLength(2);
  });

  it("resource() states no total where its source states no length, and passes on the transport's report as it is", async () => {
    let captured: { onProgress?: PutBinaryProgress } = {};
    (content.putBinary as ReturnType<typeof vi.fn>).mockImplementation(
      (_req: unknown, opts: typeof captured) => {
        captured = opts ?? {};
        return new Promise(() => {
          /* never resolves; we only assert progress shape here */
        });
      },
    );

    const events: UploadProgress[] = [];
    const { open } = byteSourceOf(new Uint8Array(2048));
    yld
      .resource({
        name: 'doc',
        file: { open },
        format: 'text/plain',
        storageUri: 'file://x',
      })
      .subscribe({ next: (e) => events.push(e) });

    captured.onProgress?.({ bytesUploaded: 256 });

    expect(events).toEqual([
      { phase: 'started' },
      { phase: 'progress', bytesUploaded: 256 },
    ]);
  });

  it("resource() states as its total the sum of its files' lengths, or none as soon as one states none", () => {
    (content.putBinary as ReturnType<typeof vi.fn>).mockImplementation(
      () => new Promise(() => {}),
    );
    const startedOf = (further: ByteSource): UploadProgress[] => {
      const events: UploadProgress[] = [];
      yld
        .resource({
          name: 'doc',
          file: new Blob([new Uint8Array(1024)]),
          format: 'text/plain',
          storageUri: 'file://x',
          representations: [
            {
              file: further,
              format: 'text/markdown',
              rel: 'source',
              storageUri: 'file://x.md',
            },
          ],
        })
        .subscribe((e) => events.push(e));
      return events;
    };

    const further = byteSourceOf(new Uint8Array(512));
    expect(startedOf(further)).toEqual([
      { phase: 'started', totalBytes: 1536 },
    ]);
    expect(startedOf({ open: further.open })).toEqual([{ phase: 'started' }]);
  });

  const DRAWING: PutRepresentationRequest = {
    file: byteSourceOf(new Uint8Array(1024)),
    format: 'application/vnd.apple.drawing',
    rel: 'source',
    storageUri: 'file://sketch.drawing',
  };

  it('representation() says its progress and then the resource it was added to, and awaited gives the answer whole, from ONE upload', async () => {
    const answer: AddRepresentationResponse = {
      representation: { mediaType: DRAWING.format, rel: 'source' },
    };
    const putRepresentation = vi.fn<IContentTransport['putRepresentation']>(
      async (_resourceId, _request, options) => {
        options?.onProgress?.({ bytesUploaded: 512, totalBytes: 1024 });
        options?.onProgress?.({ bytesUploaded: 1024, totalBytes: 1024 });
        return answer;
      },
    );
    content.putRepresentation = putRepresentation;

    const events: UploadProgress[] = [];
    const result = await yld
      .representation(RID, DRAWING)
      .run((e) => events.push(e));

    expect(result).toBe(answer);
    expect(events).toEqual([
      { phase: 'started', totalBytes: 1024 },
      { phase: 'progress', bytesUploaded: 512, totalBytes: 1024 },
      { phase: 'progress', bytesUploaded: 1024, totalBytes: 1024 },
      { phase: 'finished', resourceId: RID },
    ]);
    expect(putRepresentation).toHaveBeenCalledTimes(1);
    expect(putRepresentation).toHaveBeenCalledWith(
      RID,
      DRAWING,
      expect.anything(),
    );
    expect(content.putBinary).not.toHaveBeenCalled();
  });

  it('representation() fails as its upload fails, and is cancelled by unsubscribing', async () => {
    const failure = new Error('refused');
    let signal: AbortSignal | undefined;
    content.putRepresentation = vi
      .fn<IContentTransport['putRepresentation']>()
      .mockRejectedValueOnce(failure)
      .mockImplementationOnce((_resourceId, _request, options) => {
        signal = options?.signal;
        return new Promise(() => {});
      });

    await expect(
      Promise.resolve(yld.representation(RID, DRAWING)),
    ).rejects.toBe(failure);

    const sub = yld.representation(RID, DRAWING).subscribe();
    expect(signal?.aborted).toBe(false);
    sub.unsubscribe();
    expect(signal?.aborted).toBe(true);
  });

  it('resource() of an empty source over the in-memory content says started, then none of it sent, then finished', async () => {
    const inMemory = new Yield(
      new Bus(createMockTransport({}).transport, DEFAULT_CLIENT_TIMING),
      eventBus,
      inMemoryContent(),
      DEFAULT_CLIENT_TIMING,
    );
    const events: UploadProgress[] = [];

    await new Promise<void>((done, failed) =>
      inMemory
        .resource({
          name: 'empty',
          file: byteSourceOf(new Uint8Array(0)),
          format: 'text/plain',
          storageUri: 'file://empty.txt',
        })
        .subscribe({
          next: (e) => events.push(e),
          error: failed,
          complete: done,
        }),
    );

    expect(events).toEqual([
      { phase: 'started', totalBytes: 0 },
      { phase: 'progress', bytesUploaded: 0, totalBytes: 0 },
      { phase: 'finished', resourceId: expect.any(String) },
    ]);
  });

  it('resource() aborts the in-flight upload when the subscriber unsubscribes', () => {
    let capturedSignal: AbortSignal | undefined;
    (content.putBinary as ReturnType<typeof vi.fn>).mockImplementation(
      (_req: unknown, opts: { signal?: AbortSignal }) => {
        capturedSignal = opts?.signal;
        return new Promise(() => {
          /* never resolves */
        });
      },
    );

    const sub = yld
      .resource({
        name: 'doc',
        file: new Blob(['xx']),
        format: 'text/plain',
        storageUri: 'file://x',
      })
      .subscribe({ next: () => {} });

    expect(capturedSignal?.aborted).toBe(false);
    sub.unsubscribe();
    expect(capturedSignal?.aborted).toBe(true);
  });

  it('delegate(annotation focus) sends NO ids — the context is the wire truth', () => {
    yld
      .delegate({ title: 'T', storageUri: 'file://x', context: CTX_ANN })
      .subscribe(() => {});
    return new Promise<void>((resolve) =>
      setTimeout(() => {
        const call = emitSpy.mock.calls.find(
          (c: unknown[]) => c[0] === 'job:create',
        );
        const payload = call![1] as Record<string, unknown>;
        expect(payload.jobType).toBe('yield');
        // The server derives both ids from params.context.focus; a
        // caller-supplied id is REJECTED there, so the sdk must not send
        // either.
        expect('resourceId' in payload).toBe(false);
        const params = payload.params as Record<string, unknown>;
        expect('referenceId' in params).toBe(false);
        expect(params.context).toBe(CTX_ANN);
        resolve();
      }, 20),
    );
  });

  it('delegate throws loudly on a context with no usable focus — never guesses', () => {
    // The one place a cast remains, deliberately: it models a context whose
    // type history was severed (wire JSON, storage, a hand-built object).
    expect(() =>
      yld.delegate({
        title: 'T',
        storageUri: 'file://x',
        context: {} as GatheredContext,
      }),
    ).toThrow(/gather\.resource|gather\.annotation/);
  });

  it('delegate(resource focus) sends NO ids; the context rides in params', () => {
    yld
      .delegate({ title: 'T', storageUri: 'file://x', context: CTX_RES })
      .subscribe(() => {});
    return new Promise<void>((resolve) =>
      setTimeout(() => {
        const call = emitSpy.mock.calls.find(
          (c: unknown[]) => c[0] === 'job:create',
        );
        const payload = call![1] as Record<string, unknown>;
        expect(payload.jobType).toBe('yield');
        expect('resourceId' in payload).toBe(false);
        const params = payload.params as Record<string, unknown>;
        expect('referenceId' in params).toBe(false);
        expect(params.context).toBe(CTX_RES);
        resolve();
      }, 20),
    );
  });

  it('delegate({ outputMediaType }) [resource focus] carries outputMediaType into job:create params', () => {
    yld
      .delegate({
        title: 'T',
        storageUri: 'file://x',
        outputMediaType: 'text/plain',
        context: CTX_RES,
      })
      .subscribe(() => {});
    return new Promise<void>((resolve) =>
      setTimeout(() => {
        expect(emitSpy).toHaveBeenCalledWith(
          'job:create',
          expect.objectContaining({
            params: expect.objectContaining({ outputMediaType: 'text/plain' }),
          }),
          expect.objectContaining({ correlationId: expect.any(String) }),
        );
        resolve();
      }, 20),
    );
  });

  it('delegate({ outputMediaType }) [annotation focus] carries outputMediaType into job:create params', () => {
    yld
      .delegate({
        title: 'T',
        storageUri: 'file://x',
        outputMediaType: 'text/plain',
        context: CTX_ANN,
      })
      .subscribe(() => {});
    return new Promise<void>((resolve) =>
      setTimeout(() => {
        expect(emitSpy).toHaveBeenCalledWith(
          'job:create',
          expect.objectContaining({
            params: expect.objectContaining({ outputMediaType: 'text/plain' }),
          }),
          expect.objectContaining({ correlationId: expect.any(String) }),
        );
        resolve();
      }, 20),
    );
  });

  it('delegate({ task, structure }) [resource focus] carries both into job:create params', () => {
    // The Q&A recipe these options exist for: task frames the ask, structure
    // forces the shape. The worker's template branches on both.
    yld
      .delegate({
        title: 'T',
        storageUri: 'file://x',
        task: 'answer',
        structure: 'prose',
        context: CTX_RES,
      })
      .subscribe(() => {});
    return new Promise<void>((resolve) =>
      setTimeout(() => {
        expect(emitSpy).toHaveBeenCalledWith(
          'job:create',
          expect.objectContaining({
            params: expect.objectContaining({
              task: 'answer',
              structure: 'prose',
            }),
          }),
          expect.objectContaining({ correlationId: expect.any(String) }),
        );
        resolve();
      }, 20),
    );
  });

  it('delegate({ task, structure }) [annotation focus] carries both — including an open-union custom string', () => {
    // structure 'chat' is the third canonical; task exercises the
    // (string & {}) escape hatch — the SDK must pass it through verbatim.
    yld
      .delegate({
        title: 'T',
        storageUri: 'file://x',
        task: 'translate to French',
        structure: 'chat',
        context: CTX_ANN,
      })
      .subscribe(() => {});
    return new Promise<void>((resolve) =>
      setTimeout(() => {
        expect(emitSpy).toHaveBeenCalledWith(
          'job:create',
          expect.objectContaining({
            params: expect.objectContaining({
              task: 'translate to French',
              structure: 'chat',
            }),
          }),
          expect.objectContaining({ correlationId: expect.any(String) }),
        );
        resolve();
      }, 20),
    );
  });

  it('unset task/structure reach job:create as undefined — the SDK invents no defaults', () => {
    // Unset structure ⇒ the worker emits NO structure directive. That
    // only holds if the SDK leaves the fields untouched (undefined keys
    // vanish at JSON serialization on the wire).
    yld
      .delegate({ title: 'T', storageUri: 'file://x', context: CTX_RES })
      .subscribe(() => {});
    return new Promise<void>((resolve) =>
      setTimeout(() => {
        const call = emitSpy.mock.calls.find(
          (c: unknown[]) => c[0] === 'job:create',
        );
        const params = (call![1] as { params: Record<string, unknown> }).params;
        expect(params.task).toBeUndefined();
        expect(params.structure).toBeUndefined();
        resolve();
      }, 20),
    );
  });

  it('delegate({ cite: true }) [resource focus] carries cite into job:create params', () => {
    yld
      .delegate({
        title: 'T',
        storageUri: 'file://x',
        cite: true,
        context: CTX_RES,
      })
      .subscribe(() => {});
    return new Promise<void>((resolve) =>
      setTimeout(() => {
        expect(emitSpy).toHaveBeenCalledWith(
          'job:create',
          expect.objectContaining({
            params: expect.objectContaining({ cite: true }),
          }),
          expect.objectContaining({ correlationId: expect.any(String) }),
        );
        resolve();
      }, 20),
    );
  });

  it('delegate({ cite: true }) [annotation focus] carries cite into job:create params', () => {
    yld
      .delegate({
        title: 'T',
        storageUri: 'file://x',
        cite: true,
        context: CTX_ANN,
      })
      .subscribe(() => {});
    return new Promise<void>((resolve) =>
      setTimeout(() => {
        expect(emitSpy).toHaveBeenCalledWith(
          'job:create',
          expect.objectContaining({
            params: expect.objectContaining({ cite: true }),
          }),
          expect.objectContaining({ correlationId: expect.any(String) }),
        );
        resolve();
      }, 20),
    );
  });

  it('unset cite reaches job:create as undefined — the resolver gates on presence', () => {
    // The worker parses/strips [[..]] tokens ONLY when cite is set: double-
    // bracketed text is legitimate content otherwise. An SDK-invented
    // default would corrupt non-citing generations.
    yld
      .delegate({ title: 'T', storageUri: 'file://x', context: CTX_RES })
      .subscribe(() => {});
    return new Promise<void>((resolve) =>
      setTimeout(() => {
        const call = emitSpy.mock.calls.find(
          (c: unknown[]) => c[0] === 'job:create',
        );
        const params = (call![1] as { params: Record<string, unknown> }).params;
        expect(params.cite).toBeUndefined();
        resolve();
      }, 20),
    );
  });

  it('delegate({ entityTypes }) carries entityTypes through into job:create params', () => {
    // entityTypes must survive from the caller's params to the
    // bus payload: dropped there, synthesized resources go un-stamped at
    // schema-layer queries.
    yld
      .delegate({
        title: 'T',
        storageUri: 'file://x',
        entityTypes: ['Character', 'Hero'],
        context: CTX_ANN,
      })
      .subscribe(() => {});
    return new Promise<void>((resolve) =>
      setTimeout(() => {
        expect(emitSpy).toHaveBeenCalledWith(
          'job:create',
          expect.objectContaining({
            jobType: 'yield',
            params: expect.objectContaining({
              entityTypes: ['Character', 'Hero'],
            }),
          }),
          expect.objectContaining({ correlationId: expect.any(String) }),
        );
        resolve();
      }, 20),
    );
  });

  it('delegate() emits progress and completes on job:complete', async () => {
    const progress: JobEvent<JobCompleteCommand>[] = [];
    const completed = new Promise<void>((resolve) => {
      yld
        .delegate({ title: 'T', storageUri: 'file://x', context: CTX_ANN })
        .subscribe({
          next: (p) => progress.push(p),
          complete: () => resolve(),
        });
    });

    await new Promise((r) => setTimeout(r, 20));
    eventBus.emit('job:report-progress', {
      jobId: JID,
      resourceId: RID,
      _userId: UID,
      jobType: 'yield',
      percentage: 50,
      progress: { percentage: 50, message: { code: 'generating-resource' } },
    });
    eventBus.emit('job:complete', {
      jobId: JID,
      resourceId: RID,
      _userId: UID,
      jobType: 'yield',
      result: {
        resourceId: resourceId('res-new'),
        resourceName: 'T',
        truncated: false,
        citations: 0,
        citationsDropped: 0,
      },
    });

    await completed;
    expect(progress.length).toBeGreaterThanOrEqual(1);
  });

  it('cloneToken() uses bus request', async () => {
    const result = await yld.cloneToken(RID);
    expect(result).toEqual({
      token: 'tok',
      expiresAt: '2026-01-01',
      resource: mockResource('res-1'),
    });
  });

  it('delegate() falls back to job polling when SSE is silent', async () => {
    vi.useFakeTimers();
    const bus = new EventBus();
    const mock = createMockTransport({
      'job:create': (reply) =>
        reply('job:created', { response: { jobId: JID } }),
      'job:status-requested': (reply) =>
        reply('job:status-result', {
          response: {
            ...j1('yield'),
            status: 'complete',
            startedAt: STARTED,
            completedAt: ENDED,
            result: {
              resourceId: resourceId('res-poll'),
              resourceName: 'T',
              truncated: false,
              citations: 0,
              citationsDropped: 0,
            },
          },
        }),
    });
    const y = new Yield(
      new Bus(mock.transport, DEFAULT_CLIENT_TIMING),
      bus,
      makeMockContent(),
      DEFAULT_CLIENT_TIMING,
    );

    const progress: unknown[] = [];
    let completed = false;
    y.delegate({
      title: 'T',
      storageUri: 'file://x',
      context: annotationContextFor('res-1', 'ann-1'),
    }).subscribe({
      next: (p) => progress.push(p),
      complete: () => {
        completed = true;
      },
    });

    await vi.advanceTimersByTimeAsync(100);
    await vi.advanceTimersByTimeAsync(16_000);

    expect(mock.emitSpy).toHaveBeenCalledWith(
      'job:status-requested',
      expect.any(Object),
      expect.objectContaining({ correlationId: expect.any(String) }),
    );
    expect(completed).toBe(true);

    bus.destroy();
    vi.useRealTimers();
  });

  it('delegate() SSE completion wins over polling', async () => {
    vi.useFakeTimers();
    const bus = new EventBus();
    const mock = createMockTransport({
      'job:create': (reply) =>
        reply('job:created', { response: { jobId: JID } }),
    });
    const y = new Yield(
      new Bus(mock.transport, DEFAULT_CLIENT_TIMING),
      bus,
      makeMockContent(),
      DEFAULT_CLIENT_TIMING,
    );

    let completed = false;
    y.delegate({
      title: 'T',
      storageUri: 'file://x',
      context: annotationContextFor('res-1', 'ann-1'),
    }).subscribe({
      next: () => {},
      complete: () => {
        completed = true;
      },
    });

    await vi.advanceTimersByTimeAsync(100);
    bus.emit('job:complete', {
      jobId: JID,
      resourceId: RID,
      _userId: UID,
      jobType: 'yield',
      result: {
        resourceId: resourceId('res-new'),
        resourceName: 'T',
        truncated: false,
        citations: 0,
        citationsDropped: 0,
      },
    });
    expect(completed).toBe(true);

    bus.destroy();
    vi.useRealTimers();
  });
});

// ── Late-rejection guards ──────────────────────────────────────────────────
//
// Three namespaces guard their `.catch` handlers against firing
// `subscriber.error` on an already-closed subscriber:
//
//   gather.ts  — the `gather:requested` request's rejection checks
//                `subscriber.closed`; unsubscribing abandons the request
//   match.ts   — the `match:search-requested` request's rejection checks
//                `subscriber.closed`; unsubscribing abandons the request
//   delegation.ts — the `job:create` request's `.catch(...)` checks the local `done`
//                flag set by cleanup()
//
// Without the guards, a rejection that arrived after consumer disposal
// (e.g. `xynolog.dispose()` completing the actor's `events$` Subject
// while a fire-and-forget bus call is still pending) lands as an
// uncaught exception via RxJS's host-error machinery. With the guards,
// the rejection is silently dropped — the consumer is gone and there's
// no one to receive the error.
//
// Each pair below: (1) guard fires → no error after unsubscribe;
// (2) guard does NOT fire when the consumer is still subscribed → error
// propagates as expected.

function makeDeferred<T>(): {
  promise: Promise<T>;
  resolve: (v: T) => void;
  reject: (e: Error) => void;
} {
  let resolve!: (v: T) => void;
  let reject!: (e: Error) => void;
  const promise = new Promise<T>((res, rej) => {
    resolve = res;
    reject = rej;
  });
  return { promise, resolve, reject };
}

/** Build a transport whose `emit` always returns the supplied promise. */
function makeDeferredEmitTransport(emitPromise: Promise<unknown>): {
  transport: ITransport;
  emitSpy: ReturnType<typeof vi.fn>;
  bus: EventBus;
} {
  const bus = new EventBus();
  const emitSpy = vi.fn().mockReturnValue(emitPromise);
  const transport: ITransport & IGatewayOperations = {
    ...inMemoryTransport({
      onEmit: (channel, payload, envelope) => {
        void emitSpy(channel, payload, envelope);
      },
    }),
    ...gatewayOperationSpies(),
  };
  return { transport, emitSpy, bus };
}

// Each test pins the late-rejection-after-unsubscribe path. The converse
// (rejection while still subscribed → error propagates) is covered for
// gather/match by the `gather:failed` / `match:search-failed` tests above;
// mark/yield rely on the same promise-then-catch shape so a separate
// positive test would be duplicative.

describe('late-rejection guards', () => {
  it('gather.annotation does NOT propagate a rejection after the consumer unsubscribes', async () => {
    const { promise, reject } = makeDeferred<void>();
    const { transport, bus } = makeDeferredEmitTransport(promise);
    const gather = new Gather(
      transport,
      new Bus(transport, DEFAULT_CLIENT_TIMING),
      new EventBus(),
      DEFAULT_CLIENT_TIMING,
    );

    const errors: Error[] = [];
    const sub = gather.annotation(RID, AID).subscribe({
      next: () => {},
      error: (e: Error) => errors.push(e),
    });

    sub.unsubscribe();
    reject(new Error('late failure'));
    await new Promise((r) => setTimeout(r, 10));

    expect(errors).toHaveLength(0);
    bus.destroy();
  });

  it('match.search does NOT propagate a rejection after the consumer unsubscribes', async () => {
    const { promise, reject } = makeDeferred<void>();
    const { transport, bus } = makeDeferredEmitTransport(promise);
    const match = new Match(
      transport,
      new Bus(transport, DEFAULT_CLIENT_TIMING),
      new EventBus(),
      DEFAULT_CLIENT_TIMING,
    );

    const errors: Error[] = [];
    const sub = match.search(RID, REF, CTX_REF).subscribe({
      next: () => {},
      error: (e: Error) => errors.push(e),
    });

    sub.unsubscribe();
    reject(new Error('late failure'));
    await new Promise((r) => setTimeout(r, 10));

    expect(errors).toHaveLength(0);
    bus.destroy();
  });

  it('mark.delegate does NOT propagate a late job:create rejection after the consumer unsubscribes', async () => {
    // The delegation round-trips on 'job:create' / 'job:created'. Make
    // the underlying emit() pend indefinitely, then reject after the
    // consumer has torn down — exercises the `done` guard set by
    // cleanup() in the delegation's teardown.
    const { promise, reject } = makeDeferred<void>();
    const { transport, bus } = makeDeferredEmitTransport(promise);
    const mark = new Mark(
      new Bus(transport, DEFAULT_CLIENT_TIMING),
      new EventBus(),
      DEFAULT_CLIENT_TIMING,
    );

    const errors: Error[] = [];
    const sub = mark
      .delegate(RID, { motivation: 'linking', entityTypes: ['Person'] })
      .subscribe({
        next: () => {},
        error: (e: Error) => errors.push(e),
      });

    sub.unsubscribe();
    reject(new Error('bus disposed mid-flight'));
    await new Promise((r) => setTimeout(r, 10));

    expect(errors).toHaveLength(0);
    bus.destroy();
  });

  it('yield.delegate does NOT propagate a late Bus.request rejection after the consumer unsubscribes', async () => {
    const { promise, reject } = makeDeferred<void>();
    const { transport, bus } = makeDeferredEmitTransport(promise);
    const yld = new Yield(
      new Bus(transport, DEFAULT_CLIENT_TIMING),
      new EventBus(),
      makeMockContent(),
      DEFAULT_CLIENT_TIMING,
    );

    const errors: Error[] = [];
    const sub = yld
      .delegate({
        title: 'T',
        storageUri: 'file://x',
        context: annotationContextFor('res-1', 'ann-1'),
      })
      .subscribe({
        next: () => {},
        error: (e: Error) => errors.push(e),
      });

    sub.unsubscribe();
    reject(new Error('bus disposed mid-flight'));
    await new Promise((r) => setTimeout(r, 10));

    expect(errors).toHaveLength(0);
    bus.destroy();
  });
});

/**
 * `yield.resource()` names no Node global: with `globalThis.Buffer`
 * deleted, as in a browser, the upload of a `File` goes through.
 */
describe('Yield.resource — runtime fallback when Buffer is unavailable', () => {
  let bufferGlobal: PropertyDescriptor | undefined;
  let eventBus: EventBus;
  let content: IContentTransport;
  let yld: Yield;

  beforeEach(() => {
    eventBus = new EventBus();
    content = makeMockContent();
    const mock = createMockTransport();
    yld = new Yield(
      new Bus(mock.transport, DEFAULT_CLIENT_TIMING),
      eventBus,
      content,
      DEFAULT_CLIENT_TIMING,
    );

    // Remove the `Buffer` global to model a browser runtime. Its property
    // descriptor is saved so it can be put back exactly for sibling tests
    // that depend on `Buffer.from(...)`.
    bufferGlobal = Object.getOwnPropertyDescriptor(globalThis, 'Buffer');
    Reflect.deleteProperty(globalThis, 'Buffer');
  });

  afterEach(() => {
    if (bufferGlobal) Object.defineProperty(globalThis, 'Buffer', bufferGlobal);
  });

  it('emits started → finished with a File-shaped input when Buffer is undefined', async () => {
    // Browser shape: a File, no Buffer involvement.
    const file = new File([new Uint8Array(4096)], 'doc.bin');

    const events: UploadProgress[] = [];
    const errors: unknown[] = [];
    yld
      .resource({
        name: 'doc',
        file,
        format: 'text/plain',
        storageUri: 'file://x',
      })
      .subscribe({
        next: (e) => events.push(e),
        error: (e) => errors.push(e),
      });

    expect(events[0]).toEqual({ phase: 'started', totalBytes: 4096 });
    expect(errors).toEqual([]);

    // Let the mocked putBinary resolve and `finished` to fire.
    await new Promise((r) => setTimeout(r, 0));
    expect(events.at(-1)).toMatchObject({ phase: 'finished' });
  });

  it('passes the File through to content.putBinary unchanged', async () => {
    const file = new File([new Uint8Array(1024)], 'doc.bin');
    yld
      .resource({
        name: 'doc',
        file,
        format: 'text/plain',
        storageUri: 'file://x',
      })
      .subscribe();

    await new Promise((r) => setTimeout(r, 0));
    expect(content.putBinary).toHaveBeenCalledWith(
      expect.objectContaining({ file, name: 'doc' }),
      expect.objectContaining({
        onProgress: expect.any(Function),
        signal: expect.any(AbortSignal),
      }),
    );
  });
});
