import { faultOf } from '@xynolog/core';
import type { components, records } from '@xynolog/core';

/** The type of what each schema reads: the components' and Protocol's own records'. */
type Read = components['schemas'] & records;

/** `value` as `schema` reads it. One that `schema` does not read fails the test that asks. */
export function asSchema<S extends Parameters<typeof faultOf>[0] & keyof Read>(
  schema: S,
  value: unknown,
): Read[S] {
  const isOne = (read: unknown): read is Read[S] =>
    faultOf(schema, read) === undefined;
  if (!isOne(value))
    throw new Error(`it is no ${schema}: ${JSON.stringify(value)}`);
  return value;
}
