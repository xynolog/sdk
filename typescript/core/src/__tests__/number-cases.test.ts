/**
 * How a `number` member is written, held to protocol/specs/src/json/number-cases.json:
 * the table every implementation that reads and writes a payload runs.
 *
 * A transport reads a frame's text with `JSON.parse`, which reads a number as
 * the double nearest it, and writes a payload with `JSON.stringify`, which
 * writes a double as ECMA-262's Number::toString does: the rule itself. Each
 * case is read here as the `percentage` of a `job:report-progress` payload,
 * and of the progress it carries, as a client reads what its transport
 * delivers (`asDeclared`), and the payload is written back.
 */

import { describe, it, expect } from 'vitest';
import { asDeclared, Refused } from '../bus';
import type { EventMap } from '../bus-protocol';
import { said } from '../required';
import { table } from './cases/json_number_cases';

/** A `job:report-progress` payload's text, with `number` its percentage and its progress's. */
const payloadText = (number: string): string =>
  `{"resourceId":"r1","jobId":"j1","jobType":"mark","percentage":${number},"progress":{"percentage":${number}}}`;

describe('a number member is written as Number::toString writes it (protocol/specs/src/json/number-cases.json)', () => {
  it('has cases', () => {
    expect(table.cases.length).toBeGreaterThan(0);
  });

  it.each(table.cases)(
    '$why: $read is written $written',
    ({ read, written }) => {
      // As a transport hands on what it parsed off the wire: its channel's payload, until the channel's reader holds it to its shape.
      const payload = asDeclared(
        'job:report-progress',
        JSON.parse(payloadText(read)) as EventMap['job:report-progress'],
        {},
      );
      if (payload instanceof Refused)
        throw new Error(
          `${payloadText(read)} was not read: ${said(payload.refusal)}`,
        );
      expect(JSON.stringify(payload)).toBe(payloadText(written));
    },
  );
});
