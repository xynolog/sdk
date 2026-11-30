// ⚠ GENERATED FILE — do not edit.
//
// Authority:   protocol/specs/src/components/schemas/JobCreateCommand.json
// Regenerate:  make generate  (codegen/lib/job_params/typescript.ml)

import type { components, JobType } from '@xynolog/core';

/** The schema a job's params are its job type's by (WORKER-CONTRACT R3): the one JobCreateCommand's branch for the job type names its params by. */
export const JOB_PARAMS_SCHEMAS = {
  mark: 'MarkJobParams',
  yield: 'GenerationJobParams',
} as const satisfies Record<JobType, keyof components['schemas']>;
