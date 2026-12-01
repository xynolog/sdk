import { describe, it, expectTypeOf } from 'vitest';
import type { DelegationFailureCode } from '@xynolog/core';
import type { DelegationFailure } from '../delegation';

describe('DelegationFailure', () => {
  it("carries exactly Protocol's DelegationFailureCode: a vocabulary Protocol adds is a member it lacks", () => {
    expectTypeOf<
      DelegationFailure['code']
    >().toEqualTypeOf<DelegationFailureCode>();
  });
});
