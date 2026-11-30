/**
 * The states a client reports, written by hand where their documentation
 * lives and stated by Protocol only in the conformance schemas that read
 * them: a state either side gains or loses fails to compile.
 */

import { describe, expectTypeOf, it } from 'vitest';
import type { ConnectionState, components } from '@xynolog/core';
import type { CacheState } from '@xynolog/core';

type Schemas = components['schemas'];

// The transport's step: its `state` is a string, where a live observer's
// (`reaches`, `holds`) is any value.
type StatedConnection = Extract<
  Schemas['ConformanceStep'],
  { state: string }
>['state'];

type StatedEmission = Extract<
  Schemas['ConformanceDriverLine'],
  { emission: unknown }
>['emission']['state']['status'];

describe('the states a client reports', () => {
  it('are the states the conformance schemas state', () => {
    expectTypeOf<ConnectionState>().toEqualTypeOf<StatedConnection>();
    expectTypeOf<
      CacheState<unknown>['status']
    >().toEqualTypeOf<StatedEmission>();
  });
});
