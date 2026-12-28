import {
  BOUND,
  bindLet,
  isObject,
  resolved,
} from '../../../../core/src/__tests__/case-values';
import { inject } from 'vitest';
import * as protocolData from '@xynolog/protocol-data';
import type { Json, WorkerSuiteCase } from '@xynolog/protocol-data';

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
 * What a case's values name before it begins: what the suite binds, and the
 * worker's id, which a run learns from the list its client says.
 */
const namesOf = (): Map<string, Json> =>
  new Map([...BOUND, ['worker', 'the-worker']]);

/** The steps of the case `name` states as `json`. */
function stepsOf({ name, json }: { name: string; json: Json }): Json[] {
  const steps = isObject(json) ? json['steps'] : undefined;
  if (!Array.isArray(steps)) throw new Error(`${name} states no steps`);
  return steps;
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
    const names = namesOf();
    let reply: Json | undefined;
    return stepsOf({ name, json }).flatMap((step): HeldInCase[] => {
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

/** What a case has its worker do with the job it holds, and what the job says of it on the wire. */
export interface DoneInCase extends HeldInCase {
  /** Each operation of the job, and what it is given. */
  readonly does: readonly {
    readonly operation: string;
    readonly given: { readonly [argument: string]: Json };
  }[];
  readonly says: readonly { readonly channel: Json; readonly payload: Json }[];
}

const OF_THE_JOB: readonly Json[] = [
  'job:report-progress',
  'job:checkpoint',
  'job:settle',
];

/** The case `name`, whose worker does the one job it holds to its end. */
export function doneInCase(name: WorkerSuiteCase): DoneInCase {
  const held = heldInCases.find((each) => each.name === name);
  const stated = protocolData
    .workerSuite(inject('protocol'))
    .find((each) => each.name === name);
  if (held === undefined || stated === undefined)
    throw new Error(`the worker suite's ${name} holds no job`);
  const names = namesOf();
  const does: { operation: string; given: { [argument: string]: Json } }[] = [];
  const says: { channel: Json; payload: Json }[] = [];
  let holds = false;
  for (const step of stepsOf(stated)) {
    if (!isObject(step)) continue;
    if (step['claimed'] !== undefined) holds = true;
    const operation = step['driver'];
    const given = step['with'] ?? {};
    if (holds && typeof operation === 'string' && isObject(given))
      does.push({ operation, given });
    // What the job says is its payload: the body's other members are bound as
    // the wire carries them, which no job decides.
    const body = step['body'];
    if (body === undefined || !isObject(body)) continue;
    const { channel, payload } = body;
    if (channel === undefined || payload === undefined) continue;
    if (OF_THE_JOB.includes(channel))
      says.push({ channel, payload: resolved(payload, names) });
  }
  return { ...held, does, says };
}
