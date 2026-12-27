// Generated from protocol/specs/src/client/surface.json and protocol/specs/src/bus/registry.json; do not edit.
// Regenerate: make generate (codegen/lib/worker_channels/typescript.ml)

import type { EventMap } from '@xynolog/core';

/** Each operation whose replies JOB_CLAIM_CHANNELS names. */
export type JobClaimChannelsOperation =
  'job:register-workers' | 'job:claim' | 'job:settle' | 'job:status-requested';

/** The channels a stream names for client/surface.json's jobClaimChannels: the replies of job:register-workers, job:claim, job:settle and job:status-requested, then job:announce. */
export const JOB_CLAIM_CHANNELS: readonly (keyof EventMap)[] = [
  'job:register-workers-ok',
  'job:register-workers-failed',
  'job:claimed',
  'job:claim-failed',
  'job:settle-ok',
  'job:settle-failed',
  'job:status-result',
  'job:status-failed',
  'job:announce',
];

/** Each operation whose replies JOB_COMMIT_CHANNELS names. */
export type JobCommitChannelsOperation = 'mark:commit';

/** The channels a stream names for client/surface.json's jobCommitChannels: the replies of mark:commit. */
export const JOB_COMMIT_CHANNELS: readonly (keyof EventMap)[] = [
  'mark:commit-ok',
  'mark:commit-failed',
];
