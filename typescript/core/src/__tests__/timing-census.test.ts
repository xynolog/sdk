/**
 * The timing a request waits is its caller's.
 *
 * `DEFAULT_CLIENT_TIMING` and `DEFAULT_TRANSPORT_TIMING` hold the values
 * protocol/specs/src/client/timing.json gives, and are a caller's to build a
 * record from. Every maker that makes a request takes the record it waits,
 * required, so the library source of every package reads neither: a default
 * read there is a request that waits the table whatever its caller gave.
 * The testing kits build the records their fixtures run on, each listed here.
 */

import { describe, expect, test } from 'vitest';
import { readFileSync } from 'node:fs';
import { join } from 'node:path';
import { REPO, stripComments, typeScriptFiles } from './repository-files';

const LIBRARY_SOURCE = [
  'typescript/core/src',
  'typescript/observability/src',
  'typescript/http-transport/src',
  'typescript/sdk/src',
  'typescript/react-ui/src',
];

const TEST_FILE = /(?:^|\/)__tests__\/|\.test\.tsx?$/;

const DEFAULT_RECORD = /\bDEFAULT_(?:CLIENT|TRANSPORT)_TIMING\b/g;

/** The files that read a default record, and why. */
const MAY_READ = new Map<string, string>([
  ['typescript/core/src/client-timing.ts', 'where the records are defined'],
  ['typescript/sdk/src/testing.ts', "the sdk's testing kit: a test client"],
  ['typescript/react-ui/src/test-utils.tsx', "react-ui's testing kit"],
]);

/** Each place in `source` that reads a default record. */
function reads(path: string, source: string): string[] {
  if (MAY_READ.has(path)) return [];
  const read = stripComments(source);
  const at = (index: number) => read.slice(0, index).split('\n').length;
  return [...read.matchAll(DEFAULT_RECORD)].map(
    (match) => `${path}:${at(match.index)} ${match[0]}`,
  );
}

const libraryFiles = () =>
  typeScriptFiles(...LIBRARY_SOURCE).filter((path) => !TEST_FILE.test(path));

describe("every request waits its caller's timing", () => {
  test('the census reads what it is shown', () => {
    const sample = [
      'const timing = DEFAULT_CLIENT_TIMING;',
      'const timing = { ...DEFAULT_TRANSPORT_TIMING, reconnectMs: 5 };',
      '// DEFAULT_CLIENT_TIMING in a comment says nothing',
      'const timing: ClientTiming = given;',
    ].join('\n');
    expect(reads('sample.ts', sample)).toEqual([
      'sample.ts:1 DEFAULT_CLIENT_TIMING',
      'sample.ts:2 DEFAULT_TRANSPORT_TIMING',
    ]);
    expect(
      reads(
        'typescript/sdk/src/testing.ts',
        'const t = DEFAULT_CLIENT_TIMING;',
      ),
    ).toEqual([]);
  });

  test('nothing in the library source reads a default record', () => {
    const found = libraryFiles().flatMap((path) =>
      reads(path, readFileSync(join(REPO, path), 'utf-8')),
    );
    expect(
      found,
      'a default record read where a caller gives the timing',
    ).toEqual([]);
  });

  test('each file listed as reading one reads one', () => {
    const files = new Set(libraryFiles());
    const stale = [...MAY_READ].filter(
      ([path]) =>
        !files.has(path) ||
        !stripComments(readFileSync(join(REPO, path), 'utf-8')).match(
          DEFAULT_RECORD,
        ),
    );
    expect(
      stale.map(([path, why]) => `${path} (${why})`),
      'a listing whose file no longer reads one: remove it',
    ).toEqual([]);
  });
});
