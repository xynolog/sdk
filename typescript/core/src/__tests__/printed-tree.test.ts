/**
 * A file of a printed tree, read through `printed`: a value that reads as its
 * shape is what is read, and one with a fault throws, naming the file and
 * its fault.
 */
import { mkdtempSync, rmSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { afterAll, describe, expect, it } from 'vitest';
import { printed } from '../printed-tree';
import type { Shape } from '../required';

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
