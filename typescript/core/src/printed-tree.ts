/**
 * A file of Protocol's printed tree, read as what it is: the reading every
 * loader of `@xynolog/core/protocol-data` makes. A loader names its file's
 * path within the tree and what the file requires of its value; the caller
 * names the tree's root, where it is laid. A file that is missing, that is no
 * JSON, or whose value has a fault as its table's throws: a table that does
 * not read as its own schema's model is the tree's fault, not a test's.
 */
import { readFileSync } from 'node:fs';
import { join } from 'node:path';
import { readOfShape, said, type Shape } from './required';

/** A JSON value. */
export type Json =
  null | boolean | number | string | Json[] | { [member: string]: Json };

/** The file at `path` within the printed tree laid at `root`, as the JSON it is. */
export function printedJson(root: string, path: string): Json {
  return JSON.parse(readFileSync(join(root, path), 'utf-8'));
}

/** The file at `path` within the printed tree laid at `root`, read as a value of `shape`, which `T` types. */
export function printed<T>(root: string, path: string, shape: Shape): T {
  const reading = readOfShape(shape, printedJson(root, path));
  if ('fault' in reading)
    throw new Error(
      `${path} does not read as its table: ${said(reading.fault)}`,
    );
  // With no fault, what is read is a value of the model `shape` and `T` are both written from.
  return reading.read as T;
}

/** A case of a suite of the conformance corpus: its name, and the JSON it is. */
export type SuiteCase<Name extends string> = {
  readonly name: Name;
  readonly json: Json;
};

/** Each case of a suite, `names` in their order, each read from its file within the printed tree laid at `root`, as `files` names it. */
export function printedSuite<Name extends string>(
  root: string,
  names: readonly Name[],
  files: { readonly [name in Name]: string },
): SuiteCase<Name>[] {
  return names.map((name) => ({ name, json: printedJson(root, files[name]) }));
}
