import type {
  Engine,
  EngineWithLimits,
  JobFilter,
  JobWorker,
  JobWorkersOfAccount,
} from '@xynolog/core';

const workersOf = (accounts: readonly JobWorkersOfAccount[]): JobWorker[] =>
  accounts.flatMap((account) => account.workers);

/** What a kind of job is called where a worker's are listed: a `mark` job by its motivation. */
const jobKind = (filter: JobFilter): string =>
  filter.jobType === 'mark' ? filter.params.motivation : filter.jobType;

/** The kinds of job that are done with `engine`, each once: what every worker that has it takes. */
export function jobsDoneWith(
  engine: Engine,
  accounts: readonly JobWorkersOfAccount[],
): string[] {
  const kinds = workersOf(accounts)
    .filter(
      (worker) =>
        worker.engine?.provider === engine.provider &&
        worker.engine.model === engine.model,
    )
    .flatMap((worker) => worker.accepts.map(jobKind));
  return [...new Set(kinds)];
}

/**
 * The engine a request for a resource keeps within: of those the workers that
 * make resources have, the one that writes least, so that whoever takes the job
 * can write what was asked for. Undefined while none has said its limits.
 */
export function generationEngineOf(
  accounts: readonly JobWorkersOfAccount[],
): Required<EngineWithLimits> | undefined {
  return workersOf(accounts)
    .filter((worker) =>
      worker.accepts.some(
        (filter) =>
          filter.jobType === 'yield' && filter.params.yields === 'resource',
      ),
    )
    .flatMap(({ engine, limits }) =>
      engine && limits ? [{ engine, limits }] : [],
    )
    .sort((a, b) => a.limits.maxOutputTokens - b.limits.maxOutputTokens)[0];
}
