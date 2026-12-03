/**
 * A text of the services' tables, filled by its function: each placeholder is
 * the member of its name, a call that leaves one out or names one the text has
 * not fails its type check, and a number is written in the digits its table
 * states.
 */

import { describe, it, expect } from 'vitest';
import {
  archivistLayoutEventFileName,
  archivistLayoutEventStreamPath,
  archivistMessagesRefusalsUnassignedJob,
  gatewayMessagesMessagesNotFound,
} from '../service-texts';

describe('service texts', () => {
  it('fills each placeholder of a refusal with the member of its name', () => {
    expect(
      archivistMessagesRefusalsUnassignedJob({
        channel: 'mark:commit',
        jobId: 'job-1',
        resourceId: 'res-1',
      }),
    ).toBe(
      'mark:commit refused: cites job job-1, but the log of res-1 holds no assignment of it, and the job did not make it',
    );
  });

  it('answers a text with no placeholder as it is', () => {
    expect(gatewayMessagesMessagesNotFound()).toBe('Not found');
  });

  it("fills a path, and writes an event file's number in its digits", () => {
    expect(
      archivistLayoutEventStreamPath({ shard: '2b/bb', resourceId: 'res-1' }),
    ).toBe('.xynolog/events/2b/bb/res-1');
    expect(archivistLayoutEventFileName({ number: 7 })).toBe(
      'events-000007.jsonl',
    );
    expect(archivistLayoutEventFileName({ number: 1234567 })).toBe(
      'events-1234567.jsonl',
    );
  });

  it('refuses a call that leaves a placeholder out or names one the text has not', () => {
    const short = () =>
      // @ts-expect-error — resourceId is left out
      archivistMessagesRefusalsUnassignedJob({ channel: 'c', jobId: 'j' });
    const extra = () =>
      archivistMessagesRefusalsUnassignedJob({
        channel: 'c',
        jobId: 'j',
        resourceId: 'r',
        // @ts-expect-error — the text names no holder
        holder: 'h',
      });
    expect(typeof short).toBe('function');
    expect(typeof extra).toBe('function');
  });
});
