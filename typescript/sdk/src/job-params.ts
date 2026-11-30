// ⚠ GENERATED FILE — do not edit.
//
// Authority:   protocol/specs/src/components/schemas/JobCreateCommand.json,
//              protocol/specs/src/components/schemas/JobType.json
// Regenerate:  make generate  (codegen/lib/job_storage/job_storage.ml)

import type { components, JobType } from '@xynolog/core';

/** The schema a job's params are, by its job type (WORKER-CONTRACT R3). */
export const JOB_PARAMS_SCHEMAS = {
  mark: 'MarkJobParams',
  yield: 'GenerationJobParams',
} as const satisfies Record<JobType, keyof components['schemas']>;
