/**
 * What an operation of the worker conformance suite states, as the worker
 * driver reads it (protocol/conformance/worker/README.md): each argument as
 * its kind, and the timing `open` states, split between the transport's
 * record, the client's and the claims'. Anything else is a `Misuse`.
 */
import {
  DEFAULT_CLIENT_TIMING,
  DEFAULT_TRANSPORT_TIMING,
  faultOf,
  membersOf,
  said,
  type ClaimOptions,
  type ClientTiming,
  type Instrument,
  type JobReached,
  type RetryBudget,
  type TransportTiming,
  type components,
} from '@xynolog/core';

export type Arguments = Record<string, unknown>;

/** The suite sent something this driver cannot act on: the suite's mistake, never the worker's. */
export class Misuse extends Error {}

export function text(args: Arguments, name: string): string {
  const value = args[name];
  if (typeof value !== 'string') throw new Misuse(`${name} must be a string`);
  return value;
}

export function count(args: Arguments, name: string): number {
  const value = args[name];
  if (typeof value !== 'number') throw new Misuse(`${name} must be a number`);
  return value;
}

export function object(args: Arguments, name: string): Arguments {
  const value = args[name];
  if (typeof value !== 'object' || value === null || Array.isArray(value))
    throw new Misuse(`${name} must be an object`);
  return value as Arguments;
}

type Schemas = components['schemas'];

/** `value`, which a case states as the wire carries it, as `schema` reads it. */
export function typed<S extends keyof Schemas>(
  schema: S,
  value: unknown,
  name: string,
): Schemas[S] {
  const isOne = (read: unknown): read is Schemas[S] =>
    faultOf(schema, read) === undefined;
  if (isOne(value)) return value;
  const fault = faultOf(schema, value);
  throw new Misuse(
    `${name} is no ${schema}${fault === undefined ? '' : `: ${said(fault)}`}`,
  );
}

/** Each of the list an operation states as `name`, as `schema` reads it. */
export function listed<S extends keyof Schemas>(
  schema: S,
  args: Arguments,
  name: string,
): Schemas[S][] {
  const value = args[name];
  if (!Array.isArray(value)) throw new Misuse(`${name} must be a list`);
  return value.map((item: unknown) => typed(schema, item, name));
}

/** What an operation states as `name`, as `schema` reads it, when it states any. */
export const optional = <S extends keyof Schemas>(
  schema: S,
  args: Arguments,
  name: string,
): Schemas[S] | undefined =>
  args[name] === undefined ? undefined : typed(schema, args[name], name);

/** What the worker does this with, of an operation that states it. */
export const instrument = (args: Arguments): Instrument[] | undefined =>
  args['instrument'] === undefined
    ? undefined
    : listed('Instrument', args, 'instrument');

/** How far a job got, of an operation that states any of it. */
export function reached(args: Arguments): JobReached {
  const units = args['completedUnits'];
  if (
    units !== undefined &&
    (!Array.isArray(units) ||
      !units.every((u): u is string => typeof u === 'string'))
  )
    throw new Misuse('completedUnits must be a list of strings');
  return {
    ...(units === undefined ? {} : { completedUnits: units }),
    ...(args['unitCursors'] === undefined
      ? {}
      : {
          unitCursors: Object.fromEntries(
            Object.entries(object(args, 'unitCursors')).map(
              ([unit, cursor]) => [
                unit,
                typed('UnitCursor', cursor, `unitCursors.${unit}`),
              ],
            ),
          ),
        }),
  };
}

function budget(args: Arguments, name: string): RetryBudget {
  const stated = object(args, name);
  return {
    attempts: count(stated, 'attempts'),
    initialDelayMs: count(stated, 'initialDelayMs'),
    maxDelayMs: count(stated, 'maxDelayMs'),
  };
}

/*
 * A worker case overrides only the rows of protocol/specs/src/client/timing.json
 * a worker reads: a row of the transport's record or of the client's, and a
 * member of `ClaimOptions` (protocol/conformance/worker/README.md).
 */
const isTransportTiming = (name: string): name is keyof TransportTiming =>
  Object.hasOwn(DEFAULT_TRANSPORT_TIMING, name);

const isClientTiming = (name: string): name is keyof ClientTiming =>
  Object.hasOwn(DEFAULT_CLIENT_TIMING, name);

const isClaimTiming = (name: string): name is keyof ClaimOptions =>
  membersOf('ClaimOptions').includes(name);

/** The timing `open` states, each row given to the record that reads it: the transport's or the client's, over the table's values, or the claims'. */
export function timingOf(timing: Arguments): {
  transport: TransportTiming;
  client: ClientTiming;
  claims: ClaimOptions;
} {
  const transport: TransportTiming = { ...DEFAULT_TRANSPORT_TIMING };
  const client: ClientTiming = { ...DEFAULT_CLIENT_TIMING };
  const claims: ClaimOptions = {};
  for (const name of Object.keys(timing)) {
    if (isTransportTiming(name)) {
      if (name === 'emitRetry') transport[name] = budget(timing, name);
      else transport[name] = count(timing, name);
    } else if (isClientTiming(name)) client[name] = count(timing, name);
    else if (isClaimTiming(name)) claims[name] = count(timing, name);
    else throw new Misuse(`this driver cannot override ${name}`);
  }
  return { transport, client, claims };
}
