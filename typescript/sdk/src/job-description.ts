/**
 * What a job was asked to do, by its type.
 *
 * A job's `params` are what everybody is given of it: its resource, and what
 * was asked, whose schema the job's type says. This reads them as that
 * schema's, whoever asked for the job and however it stands. It reads the job
 * alone, so of a job that makes a resource it gives what was asked for without
 * the `context` it is made from, which only its holder is given.
 */

import { membersOf, readOfShape, said } from '@xynolog/core';
import type {
  Fault,
  Job,
  JobParams,
  MarkJobParams,
  YieldJobRequest,
  components,
} from '@xynolog/core';

/** What a job was asked to do: told apart by its verb. */
export type JobRequest =
  | { readonly jobType: 'mark'; readonly params: MarkJobParams }
  | { readonly jobType: 'yield'; readonly params: YieldJobRequest };

/** The members every job's params have, whatever its verb: the ones `JobParams` states. */
const EVERY_JOBS = membersOf('JobParams');

/** A job's params as `schema`, the one its verb states them in, without the members every job's have; or their first fault there. */
export function paramsAs<S extends keyof components['schemas']>(
  schema: S,
  params: JobParams,
): { read: components['schemas'][S] } | { fault: Fault } {
  const asked = Object.fromEntries(
    Object.entries(params).filter(([name]) => !EVERY_JOBS.includes(name)),
  );
  const reading = readOfShape({ ref: schema }, asked);
  // With no fault, what is read holds every member `schema` requires, each as it states.
  return 'fault' in reading
    ? reading
    : { read: reading.read as components['schemas'][S] };
}

/** What a job of `jobType` with params that are not `schema`'s is said to be. */
export const notItsVerbs = (
  jobType: Job['metadata']['type'],
  schema: keyof components['schemas'],
  fault: Fault,
): string =>
  `the params of a \`${jobType}\` job are not \`${schema}\`'s: ${said(fault)}`;

/**
 * What `job` was asked to do. It throws, naming the first fault, for a job
 * whose parameters are not its type's. The queue takes no such job.
 */
export function jobDescription(job: Job): JobRequest {
  const jobType = job.metadata.type;
  const stated = <S extends keyof components['schemas']>(schema: S) => {
    const reading = paramsAs(schema, job.params);
    if ('fault' in reading)
      throw new Error(notItsVerbs(jobType, schema, reading.fault));
    return reading.read;
  };
  switch (jobType) {
    case 'mark':
      return { jobType, params: stated('MarkJobParams') };
    case 'yield':
      return { jobType, params: stated('YieldJobRequest') };
  }
}
