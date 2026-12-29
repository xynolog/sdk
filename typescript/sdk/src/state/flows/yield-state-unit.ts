import type {
  GenerationJobParams,
  Job,
  StateUnit,
  UserId,
  Watched,
} from '@xynolog/core';
import type { XynologClient } from '../../client';
import type { DelegationFailure } from '../../namespaces/delegation';
import { Delegated } from '../lib/delegated';

export interface YieldStateUnit extends StateUnit {
  /** Whether a generation is under way: from when it is asked for to when its job ends, a wait to be tried again among it. */
  isGenerating$: Watched<boolean>;
  /**
   * The job asked for last, as the queue has it and then as it ended. Null
   * before the queue has it, and once dismissed. What it made is in the job
   * that is complete, and how far it came in the one that is not.
   */
  job$: Watched<Job | null>;
  /**
   * Why the last job ended without a result: it failed or was cancelled, or it
   * could be followed no further. Its `code` (`errorCodeOf`) says which. Null
   * while one is under way, after one that completed, and once dismissed.
   */
  failure$: Watched<DelegationFailure | null>;
  /**
   * Generate a resource from a gathered context, as `client.yield.delegate`
   * does. The arguments are that method's own, not a restatement: every
   * parameter the job takes (format, entity types, task, structure, citations)
   * reaches it untouched. The one behavior this adds is the locale:
   * `language` unset means the unit's locale, never the model's guess.
   */
  generate(params: GenerationJobParams, askedOf?: UserId): void;
  /** Show the last job no more, nor why it ended. */
  dismissJob(): void;
}

/** `locale` is the language a generation is written in when its request states none. BCP 47. */
export function createYieldStateUnit(
  client: XynologClient,
  locale: string,
): YieldStateUnit {
  const delegated = new Delegated<boolean>(false);
  let disposed = false;

  return {
    isGenerating$: delegated.underWay$,
    job$: delegated.job$,
    failure$: delegated.failure$,
    generate(params, askedOf) {
      if (disposed) return;
      delegated.show(
        true,
        client.yield.delegate(
          { ...params, language: params.language || locale },
          askedOf,
        ),
      );
    },
    dismissJob: () => delegated.dismiss(),
    dispose() {
      disposed = true;
      delegated.dispose();
    },
  };
}
