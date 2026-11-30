/**
 * A source of whole bytes, and how long a source states it is.
 */

import { describe, expect, test } from 'vitest';
import { byteSourceOf, lengthOf } from '../byte-source';

const read = async (stream: ReadableStream<Uint8Array>): Promise<Uint8Array> =>
  new Uint8Array(await new Response(stream).arrayBuffer());

describe('byteSourceOf', () => {
  test('is opened afresh each time, from the first byte, and states its length', async () => {
    const whole = byteSourceOf(new Uint8Array([1, 2, 3]));

    expect(whole.length).toBe(3);
    expect(await read(whole.open())).toEqual(new Uint8Array([1, 2, 3]));
    expect(await read(whole.open())).toEqual(new Uint8Array([1, 2, 3]));
  });
});

describe('lengthOf', () => {
  test("is a Blob's size, a stated length, or none", () => {
    expect(lengthOf(new Blob(['four']))).toBe(4);
    expect(lengthOf(byteSourceOf(new Uint8Array(5)))).toBe(5);
    expect(lengthOf({ open: byteSourceOf(new Uint8Array(5)).open })).toBe(
      undefined,
    );
  });
});
