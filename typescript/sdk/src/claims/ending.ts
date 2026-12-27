/** The end of an attempt, said until it is answered (WORKER-CONTRACT L5, L6). */

import {
  BusRequestError,
  JobError,
  RETRY_RULES,
  longestOf,
  requestFailureCode,
} from '@xynolog/core';
import type {
  Bus,
  BusRequestErrorCode,
  ClaimRefusal,
  JobReply,
  JobSettleCommand,
  TraceCarrier,
} from '@xynolog/core';
import { withoutTrace } from '@xynolog/observability';

/** `text` as a job's error, cut to the longest its schema allows. */
export function jobError(text: string): JobError {
  return JobError(Array.from(text).slice(0, longestOf('JobError')).join(''));
}

/** Whether a request that failed with `failure`'s code is made again. */
export const follows = (failure: unknown): boolean =>
  RETRY_RULES.follow.retryable({ code: requestFailureCode(failure) });

export const is = (failure: unknown, code: BusRequestErrorCode): boolean =>
  requestFailureCode(failure) === code;

/** A failure's words, without what names the kind of failure it was. */
const wordsOf = (failure: unknown): string =>
  failure instanceof Error ? failure.message : String(failure);

/**
 * What a worker's code is told of a request that failed. A failure that no
 * peer stated, of a reply that cannot be read among them, has no code.
 */
export const refusalOf = (failure: unknown): ClaimRefusal => ({
  code: failure instanceof BusRequestError ? failure.code : null,
  message: wordsOf(failure),
});

/** Resolves once `ms` have passed, or as soon as `signal` aborts, letting go of the wait. */
export function pause(ms: number, signal: AbortSignal): Promise<void> {
  return new Promise((resolve) => {
    if (signal.aborted) {
      resolve();
      return;
    }
    const over = () => {
      clearTimeout(timer);
      signal.removeEventListener('abort', over);
      resolve();
    };
    const timer = setTimeout(over, ms);
    signal.addEventListener('abort', over, { once: true });
  });
}

/** How long one saying of an end waits for its answer, and how long after one that failed the end is said again. */
export interface Waits {
  readonly answer: number;
  readonly again: number;
}

/** What became of an end: what the queue answered, or why it refused what was said first. */
export type Ended =
  { readonly reply: JobReply } | { readonly refused: unknown };

/**
 * The attempt of `refused` said once more, as a failure with an error alone:
 * its own where it had one, and otherwise the refusal's words.
 */
function withAnErrorAlone(
  refused: JobSettleCommand,
  refusal: unknown,
): JobSettleCommand {
  const error =
    refused.outcome === 'failed' && refused.error.length > 0
      ? refused.error
      : jobError(wordsOf(refusal));
  return {
    jobId: refused.jobId,
    attempt: refused.attempt,
    outcome: 'failed',
    error,
  };
}

/** How an attempt ended, and the trace it is said in. */
export class End {
  #command: JobSettleCommand;
  readonly #trace: TraceCarrier;
  /** Why what was said first is said no more: the queue refused it. */
  #refused: { readonly failure: unknown } | null = null;

  constructor(command: JobSettleCommand, trace: TraceCarrier) {
    this.#command = command;
    this.#trace = trace;
  }

  /**
   * Say it over `wire` until it is answered. `null` when it was not answered
   * and is no longer said here: the client closed, whoever says it let go of
   * it (`letGo`), or its worker is `stopping`, which says each thing once.
   * What is said now is kept, so that it can be said on from there.
   *
   * An attempt of a job the queue does not have is over, and so is one whose
   * end was refused twice.
   */
  async say(
    wire: Bus,
    waits: Waits,
    stopping: AbortSignal,
    letGo: AbortSignal,
  ): Promise<Ended | null> {
    while (!letGo.aborted) {
      try {
        // In the end's own trace, whatever is active where it is said again.
        const { response } = await withoutTrace(() =>
          wire.request(
            'job:settle',
            this.#command,
            waits.answer,
            letGo,
            this.#trace,
          ),
        );
        return this.#refused === null
          ? { reply: response }
          : { refused: this.#refused.failure };
      } catch (failure) {
        if (letGo.aborted || is(failure, 'bus.closed')) return null;
        if (follows(failure)) {
          if (stopping.aborted) return null;
          // One who asks for a stop has it said once more, at once.
          await pause(waits.again, AbortSignal.any([stopping, letGo]));
          continue;
        }
        if (this.#refused !== null) return { refused: this.#refused.failure };
        if (is(failure, 'bus.not-found')) return { refused: failure };
        this.#refused = { failure };
        this.#command = withAnErrorAlone(this.#command, failure);
      }
    }
    return null;
  }
}
