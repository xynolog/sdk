/**
 * Which of a resource's files is its anchored text, and what that file holds,
 * held to protocol/specs/src/text/anchored-text-cases.json and
 * protocol/specs/src/text/unpack-cases.json: the tables every SDK runs, so
 * that a text is found and read alike whoever does it.
 */

import { describe, it, expect, inject } from 'vitest';
import { getAnchoredTextChecksum, unpackAnchoredText } from '../anchored-text';
import { TransportError } from '../errors';
import type { ResourceDescriptor } from '../types';
import * as protocolData from '@xynolog/protocol-data';

const taken = protocolData.textAnchoredTextCases(inject('protocol'));
const unpacking = protocolData.textUnpackCases(inject('protocol'));

const bytesOf = (text: string): Uint8Array => new TextEncoder().encode(text);

/** What `unpackAnchoredText` throws of `packed`. One it takes fails the test. */
function refusalOf(packed: Uint8Array): TransportError {
  try {
    unpackAnchoredText(packed);
  } catch (error) {
    if (error instanceof TransportError) return error;
    throw error;
  }
  throw new Error('the file was taken');
}

describe("which of a resource's files is its anchored text", () => {
  it('has cases of a text that is taken and of each reason for none', () => {
    const answers = taken.cases.map((stated) =>
      'taken' in stated ? 'taken' : stated.absent,
    );
    expect(new Set(answers)).toEqual(new Set(['taken', 'not-yet', 'no-map']));
  });

  for (const stated of taken.cases) {
    it(stated.why, () => {
      expect(
        getAnchoredTextChecksum(stated.resource as ResourceDescriptor),
      ).toStrictEqual(
        'taken' in stated ? stated.taken : { kind: stated.absent },
      );
    });
  }
});

describe('what the file of an anchored text holds', () => {
  it('has cases of a file that is taken and of one that is refused', () => {
    expect(unpacking.cases.some((stated) => 'unpacked' in stated)).toBe(true);
    expect(unpacking.cases.some((stated) => 'refused' in stated)).toBe(true);
  });

  for (const stated of unpacking.cases) {
    it(stated.why, () => {
      const packed = bytesOf(stated.packed);
      if ('unpacked' in stated) {
        // What the file does not say is no member of what is read of it.
        expect(unpackAnchoredText(packed)).toStrictEqual(stated.unpacked);
        return;
      }
      const refusal = refusalOf(packed);
      expect(refusal.code).toBe('error');
      expect(refusal.message).toMatch(/^The file is not an anchored text: /);
    });
  }

  it.each([
    ['no text at all', 'it is no JSON'],
    ['{"text": "Hello", "lines": []}', 'it has no `method`'],
    [
      '{"text":"Hello","method":"ocr","lines":[{"p":1,"y":7,"h":2,"words":[[1,2,0,5]]},{"p":1,"y":5,"h":2,"words":[[1,2,0,5],[1,2,3,9]]}]}',
      'its `lines[1].words[1]` is no stretch of its text',
    ],
  ])(
    'a refusal says what is wrong with the file, and shows nothing of what it holds: %s',
    (packed, why) => {
      expect(refusalOf(bytesOf(packed)).message).toBe(
        `The file is not an anchored text: ${why}`,
      );
    },
  );

  it.each([
    ['are no UTF-8', [0x7b, 0xff, 0x7d]],
    ['begin with a byte-order mark', [0xef, 0xbb, 0xbf, 0x7b, 0x7d]],
  ])('bytes that %s are no JSON', (_, bytes) => {
    expect(refusalOf(Uint8Array.from(bytes)).message).toBe(
      'The file is not an anchored text: it is no JSON',
    );
  });
});
