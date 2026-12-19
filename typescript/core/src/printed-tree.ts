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
import { said } from './fault-said';
import { readOfShape, type Shape } from './required';

/** A JSON value. */
export type Json =
  null | boolean | number | string | Json[] | { [member: string]: Json };

/** A JSON value as its text states it: a whole number that no double holds is a bigint. */
export type Stated =
  | null
  | boolean
  | number
  | bigint
  | string
  | Stated[]
  | { [member: string]: Stated };

const textOf = (root: string, path: string): string =>
  readFileSync(join(root, path), 'utf-8');

/** The file at `path` within the printed tree laid at `root`, as the JSON it is. */
export function printedJson(root: string, path: string): Json {
  return JSON.parse(textOf(root, path));
}

/**
 * Each whole number `printed` read whose text states a number its double is
 * not, by the object or array that holds it and its member there.
 * `JSON.parse` reads such a number as the double nearest it, and a table's
 * value is that double: only `asStated` gives the number the text states.
 */
const statedNumbers = new WeakMap<object, Map<string, bigint>>();

const NUMBER_TEXT = /^(-?)(\d+)(?:\.(\d+))?(?:[eE]([+-]?\d+))?$/;

/** The whole number `text` states, or none for a number that is not whole. */
function wholeOf(text: string): bigint | undefined {
  const [, sign, integer, fraction = '', exponent = '0'] =
    NUMBER_TEXT.exec(text)!;
  const digits = `${integer}${fraction}`.replace(/^0+/, '');
  if (digits === '') return 0n;
  const significant = digits.replace(/0+$/, '');
  const scale =
    Number(exponent) - fraction.length + (digits.length - significant.length);
  if (scale < 0) return undefined;
  return BigInt(`${sign}${significant}`) * 10n ** BigInt(scale);
}

/**
 * The reviver `printed` reads with: it keeps every value `JSON.parse` reads,
 * and records each whole number whose double is not the number its text
 * states. The third argument is the source text of a number, which ES2022's
 * library does not type.
 */
function recordStated(
  this: object,
  member: string,
  value: unknown,
  context?: { source?: string },
): unknown {
  if (typeof value !== 'number' || !Number.isInteger(value)) return value;
  if (context?.source === undefined)
    throw new Error(
      `JSON.parse gave no source text for the number at member ${member}`,
    );
  const whole = wholeOf(context.source);
  if (whole !== undefined && whole !== BigInt(value)) {
    const recorded = statedNumbers.get(this) ?? new Map<string, bigint>();
    recorded.set(member, whole);
    statedNumbers.set(this, recorded);
  }
  return value;
}

/**
 * `value`, a value of a table `printed` read, as its text states it: each
 * whole number in it that no double holds is the bigint its text states,
 * where the table holds the double nearest it. A value `printed` keeps
 * whole is the value it read; an object it reads past a member of is a new
 * object, which holds its numbers as doubles.
 */
export function asStated(value: Json): Stated {
  const recorded =
    value !== null && typeof value === 'object'
      ? statedNumbers.get(value)
      : undefined;
  if (Array.isArray(value))
    return value.map((item, at) => recorded?.get(String(at)) ?? asStated(item));
  if (value === null || typeof value !== 'object') return value;
  return Object.fromEntries(
    Object.entries(value).map(
      ([member, held]) =>
        [member, recorded?.get(member) ?? asStated(held)] as const,
    ),
  );
}

/** The file at `path` within the printed tree laid at `root`, read as a value of `shape`, which `T` types. */
export function printed<T>(root: string, path: string, shape: Shape): T {
  const reading = readOfShape(
    shape,
    JSON.parse(textOf(root, path), recordStated),
  );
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
