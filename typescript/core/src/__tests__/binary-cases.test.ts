/**
 * The text a `Binary` is held as in JSON, held to
 * protocol/specs/src/json/binary-cases.json: each case's text is the data of
 * a `ResourceRepresentation` held to the table as a client reads one, and
 * read by `binaryOf`; a case with bytes is read as them, and one without is
 * refused, its data malformed, by both. Each case's bytes are written by
 * `binaryText` as its text.
 */

import { describe, it, expect, inject } from 'vitest';
import { binaryOf, binaryText } from '../binary-text';
import { faultOf } from '../required';
import * as protocolData from '@xynolog/protocol-data';

const table = protocolData.jsonBinaryCases(inject('protocol'));

/** The bytes a case states in hexadecimal, two digits to a byte. */
const bytesOf = (hexadecimal: string): Uint8Array =>
  Uint8Array.from(
    hexadecimal.split(' ').filter((digits) => digits !== ''),
    (digits) => parseInt(digits, 16),
  );

describe('a Binary is held as the text its case states', () => {
  it('has cases', () => {
    expect(table.cases.length).toBeGreaterThan(0);
  });

  for (const { why, text, bytes } of table.cases) {
    it(why, () => {
      const fault = faultOf('ResourceRepresentation', {
        data: text,
        contentType: 'application/octet-stream',
      });
      if (bytes === null) {
        expect(fault).toEqual({ member: 'data', reason: 'malformed' });
        expect(binaryOf(text)).toBeUndefined();
        return;
      }
      expect(fault).toBeUndefined();
      expect(binaryOf(text)).toEqual(bytesOf(bytes));
      expect(binaryText(bytesOf(bytes))).toBe(text);
    });
  }
});
