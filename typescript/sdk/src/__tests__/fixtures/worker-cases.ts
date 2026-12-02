import {
  BOUND,
  bindLet,
  isObject,
  resolved,
} from '../../../../core/src/__tests__/case-values';
import {
  cases,
  type Json,
} from '../../../../core/src/__tests__/cases/conformance_corpus';

/** A job a worker case has its worker hold. */
export interface HeldInCase {
  /** The case's file. */
  readonly file: string;
  /** The job's id, as its `claimed` step names it. */
  readonly jobId: string;
  /** The `job:claimed` payload the case's backend answered the claim with. */
  readonly reply: Json;
}

/**
 * Each job a case of protocol/conformance/worker/cases has its worker hold,
 * in the cases' order: the reply before its `claimed` step, sent by an
 * `emit` or written by a `carry`. A name a `let` step binds holds from that
 * step on.
 */
export const heldInCases: readonly HeldInCase[] = cases
  .filter(({ file }) => file.startsWith('conformance/worker/cases/'))
  .flatMap(({ file, json }) => {
    const steps = isObject(json) ? json['steps'] : undefined;
    if (!Array.isArray(steps)) throw new Error(`${file} states no steps`);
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
        throw new Error(`${file} holds a job it names no id of`);
      if (reply === undefined)
        throw new Error(`${file} holds ${jobId} before any reply carries it`);
      return [{ file, jobId, reply: resolved(reply, names) }];
    });
  });
