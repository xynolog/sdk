/**
 * The worker driver's split of the timing `open` states, held to every timing
 * override the worker suite's cases state, read through
 * `protocolData.workerSuite`: each is a row of the transport's record or a
 * member of `ClaimOptions`, and is given to the record that reads it. A row
 * only the client reads is refused (protocol/conformance/worker/README.md).
 */
import { describe, expect, inject, it } from 'vitest';
import {
  DEFAULT_CLIENT_TIMING,
  DEFAULT_TRANSPORT_TIMING,
  membersOf,
} from '@xynolog/core';
import * as protocolData from '@xynolog/core/protocol-data';
import { Misuse, timingOf, type Arguments } from './worker-arguments.ts';

const isArguments = (value: unknown): value is Arguments =>
  typeof value === 'object' && value !== null && !Array.isArray(value);

/** The timing each `open` step of a worker case states, by its case's name. */
const overrides: Array<[string, Arguments]> = protocolData
  .workerSuite(inject('protocol'))
  .flatMap(({ name, json }) => {
    const steps = isArguments(json) ? json['steps'] : undefined;
    if (!Array.isArray(steps)) throw new Error(`${name} states no steps`);
    return steps.flatMap((step): Array<[string, Arguments]> => {
      if (!isArguments(step) || step['driver'] !== 'open') return [];
      const opened = step['with'];
      const timing = isArguments(opened) ? opened['timing'] : undefined;
      return isArguments(timing) ? [[name, timing]] : [];
    });
  });

const claimMembers = membersOf('ClaimOptions').filter(
  (name) => name !== 'accepts',
);
const isTransportRow = (name: string): boolean =>
  Object.hasOwn(DEFAULT_TRANSPORT_TIMING, name);

describe("the worker driver's timing split, over every timing override of the worker suite", () => {
  it('meets overrides of both records in the cases', () => {
    const named = overrides.flatMap(([, timing]) => Object.keys(timing));
    expect(named.filter(isTransportRow)).not.toEqual([]);
    expect(named.filter((name) => claimMembers.includes(name))).not.toEqual([]);
  });

  it.each(overrides)(
    '%s: gives each row it names to the record that reads it',
    (_, timing) => {
      const { transport, claims } = timingOf(timing);
      for (const [name, value] of Object.entries(timing)) {
        if (isTransportRow(name))
          expect(transport, name).toHaveProperty(name, value);
        else expect(claims, name).toHaveProperty(name, value);
      }
      expect(Object.keys(claims).sort()).toEqual(
        Object.keys(timing)
          .filter((name) => claimMembers.includes(name))
          .sort(),
      );
    },
  );

  const clientRows = Object.keys(DEFAULT_CLIENT_TIMING).filter(
    (name) => !isTransportRow(name) && !claimMembers.includes(name),
  );

  it('has client rows to refuse', () => {
    expect(clientRows).not.toEqual([]);
  });

  it.each(clientRows)('refuses %s, a row only the client reads', (name) => {
    expect(() => timingOf({ [name]: 50 })).toThrow(Misuse);
  });
});
