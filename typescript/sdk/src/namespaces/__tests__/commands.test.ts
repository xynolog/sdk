import { describe, it, expect, beforeEach, afterEach, vi } from 'vitest';
import {
  resourceContextFor,
  annotationContextFor,
} from '../../__tests__/fixtures/gathered-context';
import { queuedJob } from '../../__tests__/fixtures/queued-job';
import { mockResource } from '../../__tests__/fixtures/resource';
import {
  EventBus,
  JobAttempt,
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
import type {
  AddRepresentationResponse,
  ByteSource,
  PutBinaryProgress,
  PutRepresentationRequest,
  UploadProgress,
  JobDescription,
} from '@xynolog/core';
import type {
  EventMap,
  IGatewayOperations,
  ITransport,
  IContentTransport,
  GatheredContext,
  GenerationJobParams,
} from '@xynolog/core';
import {
  inMemoryTransport,
  gatewayOperationSpies,
} from '../../__tests__/helpers/in-memory-transport';
import { inMemoryContent } from '../../testing';

const RID = resourceId('res-1');
const AID = annotationId('ann-1');
const JID = jobId('j1');
const JOB = queuedJob('j1');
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
    putAnchoredText: vi.fn(),
    putMessage: vi.fn(),
    putGivenText: vi.fn(),
    getBinary: vi.fn(),
    getBinaryStream: vi.fn(),
    getAnchoredText: vi.fn(),
    getResourceGraph: vi.fn(),
    getAnnotations: vi.fn(),
    getConversation: vi.fn(),
    getConversationRun: vi.fn(),
    dispose: vi.fn(),
  };
}

// ── Mark ────────────────────────────────────────────────────────────────────

describe('Mark', () => {
  let eventBus: EventBus;

  beforeEach(() => {
    eventBus = new EventBus();
  });

  it('annotation() emits mark:create-request on bus', async () => {
    const mock = createMockTransport({
      'mark:create-request': (reply) =>
        reply('mark:create-ok', {
          response: { annotationId: annotationId('ann-new') },
        }),
    });
    const m = new Mark(
      mock.transport,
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
      mock.transport,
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
      mock.transport,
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
      mock.transport,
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
      mock.transport,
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
      mock.transport,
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
      mock.transport,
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
      mock.transport,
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
      mock.transport,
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

// ── Job ─────────────────────────────────────────────────────────────────────

describe('Job', () => {
  /** A `job` namespace whose requests are answered by `responses`, and what it sent. */
  function jobOver(responses: Parameters<typeof createMockTransport>[0]) {
    const mock = createMockTransport(responses);
    const job = new Job(
      mock.transport,
      new Bus(mock.transport, DEFAULT_CLIENT_TIMING),
      new EventBus(),
      DEFAULT_CLIENT_TIMING,
    );
    const sent = (channel: keyof EventMap): unknown[] =>
      mock.emitSpy.mock.calls
        .filter(([on]) => on === channel)
        .map(([, payload]) => payload);
    return { job, sent, transportBus: mock.transportBus, mock };
  }
  const BOB = userId('did:web:test:users:bob');
  const DESCRIPTION: JobDescription = {
    jobType: 'mark',
    resourceId: RID,
    params: { motivation: 'highlighting' },
  };

  it('create() asks for the job, of whom it is told, and gives it as the queue has it', async () => {
    const waits = JOB.pending(1);
    const { job, sent } = jobOver({
      'job:create': (reply) => reply('job:created', { response: waits }),
    });

    await expect(job.create(DESCRIPTION)).resolves.toEqual(waits);
    await job.create(DESCRIPTION, BOB);

    const [first, second] = sent('job:create');
    expect(first).toStrictEqual({ key: expect.any(String), job: DESCRIPTION });
    expect(second).toStrictEqual({
      key: expect.any(String),
      askedOf: BOB,
      job: DESCRIPTION,
    });
    expect(second, 'asked twice, two jobs are').not.toHaveProperty(
      'key',
      Object(first).key,
    );
  });

  // Whoever takes a job says which attempt they saw end last, so that one
  // taken since is not taken twice.
  it.each([
    { seen: 'a job nobody has held', job: JOB.pending(1), lastAttempt: 0 },
    {
      seen: 'a job whose second attempt ended',
      job: JOB.pending(5, {
        lastAttempt: {
          attempt: JobAttempt(2),
          holder: BOB,
          endedAt: '2026-01-01T00:01:00.000Z',
        },
      }),
      lastAttempt: 2,
    },
    {
      seen: 'a job in its first attempt',
      job: JOB.running(2),
      lastAttempt: 0,
    },
  ])(
    'take() of $seen says that attempt $lastAttempt is the last that is over',
    async ({ job: seen, lastAttempt }) => {
      const taken = { accepted: true, job: JOB.running(6) };
      const { job, sent } = jobOver({
        'job:take': (reply) => reply('job:take-ok', { response: taken }),
      });

      await expect(job.take(seen)).resolves.toEqual(taken);
      expect(sent('job:take')).toStrictEqual([{ jobId: 'j1', lastAttempt }]);
    },
  );

  it('complete() and release() end the attempt the job names, with what each is given', async () => {
    const running = JOB.running(4, { attempt: JobAttempt(3) });
    const { job, sent } = jobOver({
      'job:settle': (reply) =>
        reply('job:settle-ok', {
          response: { accepted: true, job: JOB.complete(5) },
        }),
    });
    const instrument = [{ name: 'gemma3:27b' }];

    await job.complete(running, { found: 2 }, instrument);
    await job.complete(running);
    await job.release(running, { completedUnits: ['Person'] });
    await job.release(running);

    const attempt = { jobId: 'j1', attempt: 3 };
    expect(sent('job:settle')).toStrictEqual([
      { ...attempt, outcome: 'completed', result: { found: 2 }, instrument },
      { ...attempt, outcome: 'completed' },
      { ...attempt, outcome: 'released', completedUnits: ['Person'] },
      { ...attempt, outcome: 'released' },
    ]);
  });

  it('a call that comes too late is answered, and does not reject: the queue did not do it, and gives the job as it stands', async () => {
    const late = { accepted: false, job: JOB.cancelled(6) };
    const { job } = jobOver({
      'job:take': (reply) => reply('job:take-ok', { response: late }),
      'job:settle': (reply) => reply('job:settle-ok', { response: late }),
      'job:cancel-requested': (reply) =>
        reply('job:cancel-ok', { response: late }),
    });

    for (const answer of [
      job.take(JOB.pending(1)),
      job.complete(JOB.running(2)),
      job.release(JOB.running(2)),
      job.cancel(JID),
    ])
      await expect(answer).resolves.toEqual(late);
  });

  it('cancel() names the one job that is to be stopped', async () => {
    const { job, sent } = jobOver({
      'job:cancel-requested': (reply) =>
        reply('job:cancel-ok', {
          response: { accepted: true, job: JOB.cancelled(2) },
        }),
    });
    await job.cancel(jobId('j-42'));
    expect(sent('job:cancel-requested')).toStrictEqual([{ jobId: 'j-42' }]);
  });

  it('cancel() REJECTS on job:cancel-failed (a queue error is not swallowed)', async () => {
    const { job, mock, transportBus } = jobOver({});
    const assertion = expect(job.cancel(jobId('j-42'))).rejects.toThrow(
      /queue down/,
    );
    await new Promise((r) => setTimeout(r, 10));
    const cid = mock.emitSpy.mock.calls[0]?.[2]?.correlationId as string;
    transportBus.emit(
      'job:cancel-failed',
      { message: 'queue down' },
      { correlationId: cid },
    );
    await assertion;
  });
});

// ── Yield ───────────────────────────────────────────────────────────────────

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
        reply('job:created', { response: JOB.pending(1) }),
    });
    emitSpy = mock.emitSpy;
    yld = new Yield(
      mock.transport,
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
      representation: {
        mediaType: DRAWING.format,
        checksum: 'a'.repeat(64),
        rel: 'source',
      },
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
    const transport = createMockTransport({}).transport;
    const inMemory = new Yield(
      transport,
      new Bus(transport, DEFAULT_CLIENT_TIMING),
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

  /** What delegating `params` asks the queue for, beside the key the SDK makes up. */
  const asked = async (params: GenerationJobParams): Promise<unknown> => {
    yld.delegate(params).subscribe(() => {});
    await new Promise((r) => setTimeout(r, 0));
    const [, payload] =
      emitSpy.mock.calls.find(([channel]) => channel === 'job:create') ?? [];
    expect(payload).toHaveProperty('key', expect.any(String));
    const { key: _key, ...rest } = Object(payload);
    return rest;
  };

  // The server derives the job's resource from the context's focus, and
  // refuses one a caller supplies: the job asked for names none.
  it.each([
    { focus: 'a resource', context: CTX_RES },
    { focus: 'an annotation', context: CTX_ANN },
  ])(
    'delegate() from the context of $focus asks for a job of exactly the params it is given, and names no resource',
    async ({ context }) => {
      const params: GenerationJobParams = {
        yields: 'resource',
        title: 'T',
        storageUri: 'file://x',
        outputMediaType: 'text/plain',
        task: 'translate to French',
        structure: 'chat',
        cite: true,
        entityTypes: ['Character', 'Hero'],
        context,
      };
      expect(await asked(params)).toStrictEqual({
        job: { jobType: 'yield', params },
      });
    },
  );

  // Unset structure ⇒ the worker gives NO structure directive, and it reads
  // [[..]] tokens ONLY when cite is set: double-bracketed text is legitimate
  // content otherwise. That holds only while the SDK leaves both unsaid.
  it('delegate() makes up no default for what it is not given', async () => {
    const params: GenerationJobParams = {
      yields: 'resource',
      title: 'T',
      storageUri: 'file://x',
      context: CTX_RES,
    };
    expect(await asked(params)).toStrictEqual({
      job: { jobType: 'yield', params },
    });
  });

  it('delegate throws loudly on a context with no usable focus — never guesses', () => {
    // The one place a cast remains, deliberately: it models a context whose
    // type history was severed (wire JSON, storage, a hand-built object).
    expect(() =>
      yld.delegate({
        yields: 'resource',
        title: 'T',
        storageUri: 'file://x',
        context: {} as GatheredContext,
      }),
    ).toThrow(/gather\.resource|gather\.annotation/);
  });

  it('cloneToken() uses bus request', async () => {
    const result = await yld.cloneToken(RID);
    expect(result).toEqual({
      token: 'tok',
      expiresAt: '2026-01-01',
      resource: mockResource('res-1'),
    });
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
      transport,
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
      transport,
      new Bus(transport, DEFAULT_CLIENT_TIMING),
      new EventBus(),
      makeMockContent(),
      DEFAULT_CLIENT_TIMING,
    );

    const errors: Error[] = [];
    const sub = yld
      .delegate({
        yields: 'resource',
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
      mock.transport,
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
