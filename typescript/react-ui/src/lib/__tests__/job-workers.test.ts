import { describe, it, expect } from 'vitest';
import {
  userId,
  type JobFilter,
  type JobWorker,
  type JobWorkersOfAccount,
} from '@xynolog/core';
import { generationEngineOf, jobsDoneWith } from '../job-workers';

const LINKING: JobFilter = {
  jobType: 'mark',
  params: { motivation: 'linking' },
};
const RESOURCE: JobFilter = {
  jobType: 'yield',
  params: { yields: 'resource' },
};
const ANCHORED_TEXT: JobFilter = {
  jobType: 'yield',
  params: { yields: 'anchored-text' },
};

const SONNET = { provider: 'anthropic', model: 'claude-sonnet-5' } as const;
const LLAMA = { provider: 'ollama', model: 'llama3' } as const;
const writes = (maxOutputTokens: number) => ({
  contextTokens: 200_000,
  maxOutputTokens,
});

/** An account that says it runs these workers. */
const account = (
  name: string,
  ...workers: JobWorker[]
): JobWorkersOfAccount => ({
  account: userId(`did:web:example.org:agents:${name}`),
  registeredAt: '2026-10-01T00:00:00.000Z',
  workers,
});

describe('jobsDoneWith', () => {
  it('names each kind of job that is done with an engine once, whoever does it', () => {
    const accounts = [
      account('one', { accepts: [RESOURCE, LINKING], engine: SONNET }),
      account(
        'two',
        { accepts: [LINKING], engine: SONNET },
        { accepts: [ANCHORED_TEXT] },
      ),
    ];
    expect(jobsDoneWith(SONNET, accounts)).toEqual(['yield', 'linking']);
    expect(jobsDoneWith(LLAMA, accounts)).toEqual([]);
  });
});

describe('generationEngineOf', () => {
  it('is the engine that writes least, of those that who makes resources has', () => {
    expect(
      generationEngineOf([
        account('one', {
          accepts: [RESOURCE],
          engine: SONNET,
          limits: writes(64_000),
        }),
        account(
          'two',
          { accepts: [RESOURCE], engine: LLAMA, limits: writes(8_000) },
          { accepts: [LINKING], engine: LLAMA, limits: writes(500) },
        ),
      ]),
    ).toEqual({ engine: LLAMA, limits: writes(8_000) });
  });

  it('is none while nobody who makes resources has said its limits', () => {
    expect(generationEngineOf([])).toBeUndefined();
    expect(
      generationEngineOf([
        account(
          'one',
          { accepts: [RESOURCE], engine: SONNET },
          { accepts: [ANCHORED_TEXT], engine: LLAMA, limits: writes(500) },
        ),
      ]),
    ).toBeUndefined();
  });
});
