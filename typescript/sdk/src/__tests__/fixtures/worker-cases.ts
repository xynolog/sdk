import {
  BOUND,
  bindLet,
  isObject,
  resolved,
} from '../../../../core/src/__tests__/case-values';
import { inject } from 'vitest';
import * as protocolData from '@xynolog/core/protocol-data';
import type { Json, WorkerSuiteCase } from '@xynolog/core/protocol-data';

/** A job a worker case has its worker hold. */
export interface HeldInCase {
  /** The case's name. */
  readonly name: WorkerSuiteCase;
  /** The job's id, as its `claimed` step names it. */
  readonly jobId: string;
  /** The `job:claimed` payload the case's backend answered the claim with. */
  readonly reply: Json;
}

/**
 * Each job a case of the worker suite has its worker hold,
 * in the cases' order: the reply before its `claimed` step, sent by an
 * `emit` or written by a `carry`. A name a `let` step binds holds from that
 * step on.
 */
export const heldInCases: readonly HeldInCase[] = protocolData
  .workerSuite(inject('protocol'))
  .flatMap(({ name, json }) => {
    const steps = isObject(json) ? json['steps'] : undefined;
    if (!Array.isArray(steps)) throw new Error(`${name} states no steps`);
    const names = new Map(BOUND);
    let reply: Json | undefined;
    return steps.flatMap((step): HeldInCase[] => {
      if (!isObject(step)) return [];
      bindLet(step, names);
      const answer = step['with'];
      const frame =
        step['backend'] === 'carry' && isObject(answer)
          ? answer['frame']
          : step['backend'] === 'emit'
            ? answer
            : undefined;
      if (
        frame !== undefined &&
        isObject(frame) &&
        frame['channel'] === 'job:claimed'
      )
        reply = frame['payload'];
      const claimed = step['claimed'];
      if (claimed === undefined || !isObject(claimed)) return [];
      const jobId = claimed['jobId'];
      if (typeof jobId !== 'string')
        throw new Error(`${name} holds a job it names no id of`);
      if (reply === undefined)
        throw new Error(`${name} holds ${jobId} before any reply carries it`);
      return [{ name, jobId, reply: resolved(reply, names) }];
    });
  });
