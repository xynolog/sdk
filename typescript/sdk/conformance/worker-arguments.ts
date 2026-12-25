/**
 * What an operation of the worker conformance suite states, as the worker
 * driver reads it (protocol/conformance/worker/README.md): each argument as
 * its kind, and the timing `open` states, split between the transport's
 * record and the claims'. Anything else is a `Misuse`.
 */
import {
  DEFAULT_TRANSPORT_TIMING,
  faultOf,
  membersOf,
  type ClaimOptions,
  type Instrument,
  type RetryBudget,
  type TransportTiming,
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

const isInstrument = (value: unknown): value is Instrument =>
  faultOf('Instrument', value) === undefined;

/** What the worker does this with, of an operation that states it. */
export function instrument(args: Arguments): Instrument[] | undefined {
  const value = args['instrument'];
  if (value === undefined) return undefined;
  if (!Array.isArray(value) || !value.every(isInstrument))
    throw new Misuse('instrument must be a list of Instruments');
  return value;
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
 * a worker reads: a row of the transport's record, and a member of
 * `ClaimOptions` (protocol/conformance/worker/README.md).
 */
const isTransportTiming = (name: string): name is keyof TransportTiming =>
  Object.hasOwn(DEFAULT_TRANSPORT_TIMING, name);

/** What a claim waits for, of `ClaimOptions`: every member but the jobs it takes. */
export type ClaimTiming = Omit<ClaimOptions, 'accepts'>;

const isClaimTiming = (name: string): name is keyof ClaimTiming =>
  name !== 'accepts' && membersOf('ClaimOptions').includes(name);

/** The timing `open` states, each row given to the record that reads it: the transport's, over the table's values, or the claims'. */
export function timingOf(timing: Arguments): {
  transport: TransportTiming;
  claims: ClaimTiming;
} {
  const transport: TransportTiming = { ...DEFAULT_TRANSPORT_TIMING };
  const claims: ClaimTiming = {};
  for (const name of Object.keys(timing)) {
    if (isTransportTiming(name)) {
      if (name === 'emitRetry') transport[name] = budget(timing, name);
      else transport[name] = count(timing, name);
    } else if (isClaimTiming(name)) claims[name] = count(timing, name);
    else throw new Misuse(`this driver cannot override ${name}`);
  }
  return { transport, claims };
}
