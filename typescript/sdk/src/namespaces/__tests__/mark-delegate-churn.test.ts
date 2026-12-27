/**
 * `mark.delegate` must not churn the SSE connection.
 *
 * The queue announces each change of a job to every client, so whoever asked
 * for the job hears of it on the always-on global bridge. A resource's scope
 * carries none of the announcements.
 *
 * A headless `mark.delegate` that called `transport.subscribeToResource(rId)`
 * anyway would change the SSE channel set, which the HTTP transport applies
 * by handing the stream over to a second connection opened beside the live
 * one — so every delegated job would cost two handoffs, one when the scope is
 * joined and one when it is left, and gain nothing.
 *
 * No gateway: the transport double stands in for the bus.
 */

import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest';
import {
  DEFAULT_CLIENT_TIMING,
  Refused,
  resourceId as makeResourceId,
} from '@xynolog/core';
import { createTestClient } from '../../testing';
import { queuedJob } from '../../__tests__/fixtures/queued-job';

const job = queuedJob('job-1');

const world = () =>
  createTestClient({
    timing: DEFAULT_CLIENT_TIMING,
    transport: { makeResponse: () => job.pending(1) },
  });

let w: ReturnType<typeof world>;

beforeEach(() => {
  w = world();
});

afterEach(() => {
  w.client.dispose();
});

it("mark.delegate joins no resource's scope, and hears how its job ends without one", async () => {
  const joins = vi.spyOn(w.transport, 'subscribeToResource');
  const created = vi.fn();
  const done = w.client.mark
    .delegate(makeResourceId('res-1'), {
      motivation: 'linking',
      entityTypes: ['Person'],
    })
    .run(created);
  await vi.waitFor(() => expect(created).toHaveBeenCalled());

  const complete = job.complete(3);
  await w.transport.emit('job:announce', {
    jobId: complete.metadata.id,
    job: complete,
  });

  await expect(done).resolves.toEqual(complete);
  expect(joins).not.toHaveBeenCalled();
});

describe('job.announce$', () => {
  it('gives each announcement as it came: one delivered twice is given twice, and one that is refused in its place', async () => {
    const seen: string[] = [];
    const reading = w.client.job.announce$.subscribe((said) =>
      seen.push(
        said instanceof Refused
          ? `refused: no ${said.refusal.member}`
          : `${said.jobId} ${said.job ? said.job.status : 'let go'}`,
      ),
    );
    const running = job.running(2);
    const { id: jobId } = running.metadata;

    await w.transport.emit('job:announce', { jobId, job: running });
    await w.transport.emit('job:announce', { jobId, job: running });
    w.client.bus.emit(
      'job:announce',
      new Refused({
        channel: 'job:announce',
        member: 'payload.jobId',
        reason: 'lacks',
        payload: {},
      }),
    );
    await w.transport.emit('job:announce', { jobId });

    expect(seen).toEqual([
      'job-1 running',
      'job-1 running',
      'refused: no payload.jobId',
      'job-1 let go',
    ]);
    reading.unsubscribe();
  });
});
