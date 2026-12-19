/**
 * How a `number` member is written, held to protocol/specs/src/json/number-cases.json:
 * the table every implementation that reads and writes a payload runs.
 *
 * A transport reads a frame's text with `JSON.parse`, which reads a number as
 * the double nearest it, and writes a payload with `JSON.stringify` and
 * `refuseNonFinite`, which writes a double as ECMA-262's Number::toString
 * does: the rule itself. Each case is read here as the `percentage` of a
 * `job:report-progress` payload, and of the progress it carries, as a client
 * reads what its transport delivers (`asDeclared`), and the payload is
 * written back. Each is read again as a member a `yield:create` payload's
 * generator, an open extension, carries without naming it, and that payload
 * is written back, the member held to the case's text.
 *
 * A NaN or an infinity has no JSON text, and RFC 8785 refuses to write one,
 * where `JSON.stringify` alone writes `null`: `refuseNonFinite` refuses it,
 * as a `TypeError`, wherever it is in what is written.
 */

import { describe, it, expect, inject } from 'vitest';
import { asDeclared, Refused } from '../bus';
import type { EventMap } from '../bus-protocol';
import { ContentFormat } from '../held-kinds';
import { jobId, resourceId } from '../identifiers';
import { refuseNonFinite } from '../refuse-non-finite';
import { said } from '../fault-said';
import * as protocolData from '../protocol-data';

const table = protocolData.jsonNumberCases(inject('protocol'));

/** A `job:report-progress` payload's text, with `number` its percentage and its progress's. */
const payloadText = (number: string): string =>
  `{"resourceId":"r1","jobId":"j1","jobType":"mark","percentage":${number},"progress":{"percentage":${number}}}`;

describe('a number member is written as Number::toString writes it', () => {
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
      expect(JSON.stringify(payload, refuseNonFinite)).toBe(
        payloadText(written),
      );
    },
  );
});

/** A `yield:create` payload's text, its generator carrying `number` as a member its type does not name. */
const carryingText = (number: string): string =>
  `{"name":"Notes","storageUri":"file://notes.md","contentChecksum":"sha256-0","byteSize":1,"format":"text/markdown","generator":{"@type":"Software","carried":${number}}}`;

describe('a number a payload carries without naming it is written as Number::toString writes it', () => {
  it.each(table.cases)(
    '$why: $read is written $written',
    ({ read, written }) => {
      const payload = asDeclared(
        'yield:create',
        JSON.parse(carryingText(read)) as EventMap['yield:create'],
        {},
      );
      if (payload instanceof Refused)
        throw new Error(
          `${carryingText(read)} was not read: ${said(payload.refusal)}`,
        );
      expect(JSON.stringify(payload, refuseNonFinite)).toBe(
        carryingText(written),
      );
    },
  );
});

describe('a number with no finite value is refused where it is written', () => {
  const NON_FINITE = [NaN, Infinity, -Infinity];

  it.each(NON_FINITE)("a payload's named number, %s, is refused", (held) => {
    const payload: EventMap['job:report-progress'] = {
      resourceId: resourceId('r1'),
      jobId: jobId('j1'),
      jobType: 'mark',
      percentage: 50,
      progress: { percentage: held },
    };
    expect(() => JSON.stringify(payload, refuseNonFinite)).toThrow(
      new TypeError(
        `The member percentage is ${String(held)}, which is no number JSON writes`,
      ),
    );
  });

  it.each(NON_FINITE)("an open payload's number, %s, is refused", (held) => {
    const payload: EventMap['yield:create'] = {
      name: 'Notes',
      storageUri: 'file://notes.md',
      contentChecksum: 'sha256-0',
      byteSize: 1,
      format: ContentFormat('text/markdown'),
      generator: {
        '@type': 'Software',
        parameters: { sampling: [{ temperature: held }] },
      },
    };
    expect(() => JSON.stringify(payload, refuseNonFinite)).toThrow(
      new TypeError(
        `The member temperature is ${String(held)}, which is no number JSON writes`,
      ),
    );
  });

  it.each(NON_FINITE)('a value that is %s is refused', (held) => {
    expect(() => JSON.stringify(held, refuseNonFinite)).toThrow(
      new TypeError(
        `The value is ${String(held)}, which is no number JSON writes`,
      ),
    );
  });
});
