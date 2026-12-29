/**
 * The worker driver's split of the timing `open` states, held to every timing
 * override the worker suite's cases state, read through
 * `protocolData.workerSuite`, and to every row of the timing table, read
 * through `protocolData.clientTiming`: a row of the transport's record or of
 * the client's, or a member of `ClaimOptions`, is given to the record that
 * reads it, and any other is refused (protocol/conformance/worker/README.md).
 */
import { describe, expect, inject, it } from 'vitest';
import {
  DEFAULT_CLIENT_TIMING,
  DEFAULT_TRANSPORT_TIMING,
  membersOf,
} from '@xynolog/core';
import * as protocolData from '@xynolog/protocol-data';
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

const claimMembers = membersOf('ClaimOptions');
const isTransportRow = (name: string): boolean =>
  Object.hasOwn(DEFAULT_TRANSPORT_TIMING, name);
const isClientRow = (name: string): boolean =>
  Object.hasOwn(DEFAULT_CLIENT_TIMING, name);

describe("the worker driver's timing split, over every timing override of the worker suite", () => {
  it('meets overrides of each record in the cases', () => {
    const named = overrides.flatMap(([, timing]) => Object.keys(timing));
    expect(named.filter(isTransportRow)).not.toEqual([]);
    expect(named.filter(isClientRow)).not.toEqual([]);
    expect(named.filter((name) => claimMembers.includes(name))).not.toEqual([]);
  });

  it.each(overrides)(
    '%s: gives each row it names to the record that reads it',
    (_, timing) => {
      const { transport, client, claims } = timingOf(timing);
      for (const [name, value] of Object.entries(timing)) {
        if (isTransportRow(name))
          expect(transport, name).toHaveProperty(name, value);
        else if (isClientRow(name))
          expect(client, name).toHaveProperty(name, value);
        else expect(claims, name).toHaveProperty(name, value);
      }
      expect(Object.keys(claims).sort()).toEqual(
        Object.keys(timing)
          .filter((name) => claimMembers.includes(name))
          .sort(),
      );
    },
  );

  const rows = protocolData.clientTiming(inject('protocol')).timing;
  const mayOverride = ({ record, member }: (typeof rows)[number]): boolean =>
    record === 'transport' ||
    record === 'client' ||
    member?.startsWith('ClaimOptions.') === true;

  it.each(rows.filter(mayOverride).map((row) => [row.name, row] as const))(
    'reads %s, which a worker reads',
    (name, row) => {
      expect(() => timingOf({ [name]: row.value })).not.toThrow();
    },
  );

  it.each(
    rows
      .filter((row) => !mayOverride(row))
      .map((row) => [row.name, row] as const),
  )('refuses %s, which a worker does not read', (name, row) => {
    expect(() => timingOf({ [name]: row.value })).toThrow(Misuse);
  });
});
