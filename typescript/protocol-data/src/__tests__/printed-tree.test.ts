/**
 * A file of a printed tree, read through `printed`: a value that reads as its
 * shape is what is read, and one with a fault throws, naming the file and
 * its fault.
 */
import { mkdtempSync, rmSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { afterAll, describe, expect, it } from 'vitest';
import { asStated, printed } from '../printed-tree';
import type { Json } from '../printed-tree';
import type { Shape } from '@xynolog/core';

const root = mkdtempSync(join(tmpdir(), 'printed-tree-'));
afterAll(() => rmSync(root, { recursive: true }));

const named: Shape = {
  kinds: ['object'],
  required: ['name'],
  members: { name: { kinds: ['string'] } },
};

describe('printed', () => {
  it('reads a file whose value reads as its shape', () => {
    writeFileSync(join(root, 'kept.json'), '{"name":"n"}');
    expect(printed<{ name: string }>(root, 'kept.json', named)).toEqual({
      name: 'n',
    });
  });

  it('throws for a file whose value has a fault, naming the file and the fault', () => {
    writeFileSync(join(root, 'faulted.json'), '{"name":7}');
    expect(() => printed(root, 'faulted.json', named)).toThrow(
      'faulted.json does not read as its table: its `name` is malformed',
    );
  });
});

describe('asStated', () => {
  const holding: Shape = {};

  it('gives a whole number its double is not as the bigint its text states, where the table holds its double', () => {
    writeFileSync(
      join(root, 'past.json'),
      '{"n":[9007199254740993,9007199254740993.0,9.007199254740993e15,-9007199254740993,900719925474099300e-2,9007199254740995,1.7976931348623157e308]}',
    );
    const read = printed<{ n: number[] }>(root, 'past.json', holding);
    expect(read).toEqual({
      n: [
        2 ** 53,
        2 ** 53,
        2 ** 53,
        -(2 ** 53),
        2 ** 53,
        2 ** 53 + 4,
        Number.MAX_VALUE,
      ],
    });
    expect(asStated(read)).toEqual({
      n: [
        9007199254740993n,
        9007199254740993n,
        9007199254740993n,
        -9007199254740993n,
        9007199254740993n,
        9007199254740995n,
        17976931348623157n * 10n ** 292n,
      ],
    });
  });

  it('keeps every number its double is, and every number that is not whole, the double it is read as', () => {
    writeFileSync(
      join(root, 'held.json'),
      '{"whole":9007199254740992.0,"past":9007199254740994,"far":1e21,"wide":9223372036854775808,"part":9007199254740992.5,"small":[0,-0,1.0,100e-2,1.5]}',
    );
    const read = printed<Json>(root, 'held.json', holding);
    expect(asStated(read)).toEqual({
      whole: 2 ** 53,
      past: 2 ** 53 + 2,
      far: 1e21,
      wide: 2 ** 63,
      part: 2 ** 53,
      small: [0, -0, 1, 1, 1.5],
    });
  });
});
