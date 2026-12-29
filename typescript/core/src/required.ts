/**
 * The first fault of a value as one of the spec's component schemas: a member
 * it lacks, or one that is not what its schema allows.
 *
 * Every SDK holds a reply to what its schema requires before it reads it, and
 * names the first fault it finds the same way, by the same table: what each
 * schema requires is generated from the spec (`required-schemas.ts`, by the
 * rules of codegen/lib/required/shape.ml, which every SDK's table is written
 * by). This SDK does not decode a reply: it refuses one with a fault,
 * as every other SDK refuses it, and reads the rest as its schema's type,
 * without each member the table reads as absent (`recognized`) and each it
 * reads past (`held`).
 */

import { byCodePoint } from './by-code-point';
import { REQUIRED_SCHEMAS } from './required-schemas';
import type { Fault } from './types';
/** A component schema of the spec or a table record, by its name. */
type SchemaName = keyof typeof REQUIRED_SCHEMAS;

/** The kind of a JSON value, as a schema names it. An integer is a number with no fractional part. */
type Kind =
  'object' | 'array' | 'string' | 'integer' | 'number' | 'boolean' | 'null';

/** One step of a pattern: at least `min` of a text's next code points, and at most `max` (none: any number), each in one of the ranges `of`. */
interface Step {
  readonly of: readonly (readonly [number, number])[];
  readonly either?: never;
  readonly min: number;
  readonly max?: number;
}

/** One group of a pattern: the text's next code points one of the series `either`, at least `min` times and at most `max` (none: any number). */
interface Group {
  readonly either: readonly (readonly Term[])[];
  readonly of?: never;
  readonly min: number;
  readonly max?: number;
}

/** One term of a pattern: a step or a group, never both. */
type Term = Step | Group;

/** What a value must be: codegen/lib/required/shape.ml states what each part means. */
export interface Shape {
  readonly ref?: SchemaName;
  readonly kinds?: readonly Kind[];
  /** Of an object's member, the texts it is read as: one that holds a text none of them is no fault, and is left out of what is read. */
  readonly recognized?: readonly string[];
  readonly enum?: readonly (string | number | boolean)[];
  readonly pattern?: readonly Term[];
  readonly minLength?: number;
  readonly maxLength?: number;
  readonly minimum?: number;
  readonly maximum?: number;
  readonly minItems?: number;
  readonly maxItems?: number;
  readonly required?: readonly string[];
  readonly members?: { readonly [name: string]: Shape };
  /** The only members an object may carry; none, where it may carry any. */
  readonly closed?: readonly string[];
  /** The members an object names where it says nothing of others: a reader reads past each member none of the shapes that hold the object names. */
  readonly held?: readonly string[];
  readonly items?: Shape;
  readonly values?: Shape;
  readonly oneOf?: readonly Shape[];
  readonly discriminator?: {
    readonly property: string;
    readonly mapping: { readonly [value: string]: number };
  };
  readonly allOf?: readonly Shape[];
  /** Sets of members an object does not carry all of. */
  readonly notAll?: readonly (readonly string[])[];
  readonly minMembers?: number;
  readonly maxMembers?: number;
  /** What each of an object's members' names must be. */
  readonly names?: Shape;
}

/**
 * What a reader keeps of an object: not a member it leaves out (`leftOut`),
 * one holding a text none of its shape's `recognized` texts; and, where a
 * shape that holds the object states `held`, only a member one of the shapes
 * that hold it names (`named`).
 */
interface Keeping {
  readonly leftOut: Set<string>;
  readonly named: Set<string>;
  held: boolean;
}

/** What a reader keeps of each object within a value, by the object. */
type Kept = Map<object, Keeping>;

function keepingOf(kept: Kept, object: object): Keeping {
  const keeping = kept.get(object);
  if (keeping !== undefined) return keeping;
  const fresh: Keeping = { leftOut: new Set(), named: new Set(), held: false };
  kept.set(object, fresh);
  return fresh;
}

function leaveOut(kept: Kept, object: object, name: string): void {
  keepingOf(kept, object).leftOut.add(name);
}

/** `shape` holds `object`: the members it names are kept, and each other is read past where it states `held`. */
function heldBy(kept: Kept, object: object, shape: Shape): void {
  if (shape.held === undefined && shape.closed === undefined) return;
  const keeping = keepingOf(kept, object);
  for (const name of [...(shape.held ?? []), ...(shape.closed ?? [])])
    keeping.named.add(name);
  if (shape.held !== undefined) keeping.held = true;
}

/** What `into` keeps, together with what `from` keeps. */
function keepAlso(into: Kept, from: Kept): void {
  for (const [object, keeping] of from) {
    const together = keepingOf(into, object);
    for (const name of keeping.leftOut) together.leftOut.add(name);
    for (const name of keeping.named) together.named.add(name);
    if (keeping.held) together.held = true;
  }
}

function isObject(value: unknown): value is Record<string, unknown> {
  return typeof value === 'object' && value !== null && !Array.isArray(value);
}

/** The names of the members an object carries: a member that is undefined is one JSON does not carry. */
const carried = (object: Record<string, unknown>): string[] =>
  Object.keys(object).filter((name) => object[name] !== undefined);

/** The kind of a value JSON carries; none for what JSON never carries. */
function kindOf(value: unknown): Kind | undefined {
  if (value === null) return 'null';
  if (Array.isArray(value)) return 'array';
  switch (typeof value) {
    case 'object':
      return 'object';
    case 'string':
      return 'string';
    case 'number':
      return 'number';
    case 'boolean':
      return 'boolean';
    default:
      return undefined;
  }
}

/** Whether `kinds` allow `value`: none allow any, and an integer is a number with no fractional part. */
function allows(kinds: readonly Kind[] | undefined, value: unknown): boolean {
  if (kinds === undefined) return true;
  const kind = kindOf(value);
  if (kind === undefined) return false;
  return (
    kinds.includes(kind) ||
    (kinds.includes('integer') && Number.isInteger(value))
  );
}

/** `shape`, or the component it refers to. */
function resolved(shape: Shape): Shape {
  return shape.ref === undefined
    ? shape
    : resolved(REQUIRED_SCHEMAS[shape.ref]);
}

/** The way to `name` within the member at `way`: their names joined by a dot; `name` alone within the value itself. */
export const within = (way: string, name: string): string =>
  way === '' ? name : `${way}.${name}`;

/** Whether `count` is at least `least` and at most `most`, where each is stated. */
const counted = (
  least: number | undefined,
  count: number,
  most: number | undefined,
): boolean =>
  (least === undefined || count >= least) &&
  (most === undefined || count <= most);

/**
 * Whether all of `points` are of `terms`. Every way of reading them is
 * followed at once, as the places it has come to, so neither the depth of the
 * calls nor the ways there are grow with a text's length.
 */
const isOfPattern = (
  terms: readonly Term[],
  points: readonly number[],
): boolean => reached(terms, points, [0]).at(-1) === points.length;

/** The places among `points` that `terms` come to from any of `places`. A list of places is in order, each once. */
const reached = (
  terms: readonly Term[],
  points: readonly number[],
  places: readonly number[],
): readonly number[] =>
  terms.reduce(
    (from, term) =>
      term.either === undefined
        ? stepped(term, points, from)
        : repeated(term, points, from),
    places,
  );

/** The places `step` comes to from any of `places`. */
function stepped(
  step: Step,
  points: readonly number[],
  places: readonly number[],
): number[] {
  const after: number[] = [];
  // Where the points the step holds, from the last place on, have been read
  // to, and the first place not yet in `after`.
  let end = 0;
  let next = 0;
  for (const place of places) {
    const most = Math.min(points.length, place + (step.max ?? points.length));
    end = Math.max(end, place);
    while (
      end < most &&
      step.of.some(([from, to]) => from <= points[end]! && points[end]! <= to)
    ) {
      end += 1;
    }
    for (next = Math.max(next, place + step.min); next <= end; next += 1)
      after.push(next);
  }
  return after;
}

/**
 * The places `group` comes to from any of `places`, repeated as often as it
 * may be: a repetition past its `min` that comes to no new place adds none.
 */
function repeated(
  group: Group,
  points: readonly number[],
  places: readonly number[],
): number[] {
  const inOrder = (from: Set<number>): number[] =>
    [...from].sort((one, other) => one - other);
  const once = (from: readonly number[]): number[] =>
    inOrder(
      new Set(group.either.flatMap((series) => reached(series, points, from))),
    );
  let last = places;
  for (let count = 0; count < group.min; count += 1) last = once(last);
  const after = new Set(last);
  for (
    let count = group.min;
    last.length > 0 && (group.max === undefined || count < group.max);
    count += 1
  ) {
    last = once(last).filter((place) => !after.has(place));
    for (const place of last) after.add(place);
  }
  return inOrder(after);
}

/**
 * Whether `value` is one of `shape`'s values, a text is of its pattern and
 * has as many code points as it allows, a number is within its bounds, an
 * array has as many items and an object as many members as it allows.
 */
function isAsStated(shape: Shape, value: unknown): boolean {
  if (shape.enum !== undefined && !shape.enum.some((one) => one === value))
    return false;
  if (typeof value === 'string') {
    const points = Array.from(value, (point) => point.codePointAt(0)!);
    return (
      counted(shape.minLength, points.length, shape.maxLength) &&
      (shape.pattern === undefined || isOfPattern(shape.pattern, points))
    );
  }
  if (typeof value === 'number')
    return counted(shape.minimum, value, shape.maximum);
  if (Array.isArray(value))
    return counted(shape.minItems, value.length, shape.maxItems);
  if (isObject(value))
    return counted(shape.minMembers, carried(value).length, shape.maxMembers);
  return true;
}

/** The first fault `value` has as a value of `shape`, from `way`; what to keep of each object within it is added to `kept`. */
function faultAt(
  shape: Shape,
  value: unknown,
  way: string,
  kept: Kept,
): Fault | undefined {
  const own = resolved(shape);
  if (!allows(own.kinds, value) || !isAsStated(own, value))
    return { member: way, reason: 'malformed' };
  if (isObject(value)) {
    const fault = faultOfMembers(own, value, way, kept);
    if (fault !== undefined) return fault;
    heldBy(kept, value, own);
  }
  if (Array.isArray(value) && own.items !== undefined) {
    for (const item of value) {
      const fault = faultAt(own.items, item, way, kept);
      if (fault !== undefined) return fault;
    }
  }
  if (own.oneOf !== undefined) {
    const fault = faultOfOneOf(own.oneOf, own.discriminator, value, way, kept);
    if (fault !== undefined) return fault;
  }
  if (own.allOf !== undefined) {
    for (const part of own.allOf) {
      const fault = faultAt(part, value, way, kept);
      if (fault !== undefined) return fault;
    }
  }
  return undefined;
}

/** The first fault of an object in the members `shape` requires, in what its members are, in the members it may not carry, in its members' names, in the sets of members it may not carry all of, and in its values. */
function faultOfMembers(
  shape: Shape,
  object: Record<string, unknown>,
  way: string,
  kept: Kept,
): Fault | undefined {
  for (const name of shape.required ?? []) {
    const held = object[name];
    const member = shape.members?.[name];
    // A member that is undefined is one JSON does not carry.
    if (
      held === undefined ||
      (held === null &&
        member !== undefined &&
        !allows(resolved(member).kinds, null))
    ) {
      return { member: within(way, name), reason: 'lacks' };
    }
  }
  for (const [name, member] of Object.entries(shape.members ?? {})) {
    const held = object[name];
    if (held === undefined) continue;
    const { recognized } = resolved(member);
    if (
      recognized !== undefined &&
      typeof held === 'string' &&
      !recognized.includes(held)
    ) {
      leaveOut(kept, object, name);
      continue;
    }
    const fault = faultAt(member, held, within(way, name), kept);
    if (fault !== undefined) return fault;
  }
  const { closed } = shape;
  if (closed !== undefined) {
    const unnamed = carried(object)
      .filter((name) => !closed.includes(name))
      .sort(byCodePoint)[0];
    if (unnamed !== undefined)
      return { member: within(way, unnamed), reason: 'malformed' };
  }
  if (shape.names !== undefined) {
    for (const name of carried(object).sort(byCodePoint)) {
      if (faultAt(shape.names, name, '', new Map()) !== undefined)
        return { member: within(way, name), reason: 'malformed' };
    }
  }
  for (const set of shape.notAll ?? []) {
    if (set.every((name) => object[name] !== undefined))
      return { member: way, reason: 'malformed' };
  }
  if (shape.values !== undefined) {
    for (const key of Object.keys(object).sort(byCodePoint)) {
      const fault = faultAt(shape.values, object[key], way, kept);
      if (fault !== undefined) return fault;
    }
  }
  return undefined;
}

/**
 * The fault `value` has as one of a union's `variants`: the variant its
 * discriminator names, or else each variant whose kinds allow it. None when
 * one of them has none, what to keep of whose objects is added to `kept`;
 * the first one's when each has one; and a value no variant allows is
 * malformed.
 */
function faultOfOneOf(
  variants: readonly Shape[],
  discriminator: Shape['discriminator'],
  value: unknown,
  way: string,
  kept: Kept,
): Fault | undefined {
  let candidates = variants.filter((variant) =>
    allows(resolved(variant).kinds, value),
  );
  if (isObject(value) && discriminator !== undefined) {
    const named = value[discriminator.property];
    const at =
      typeof named === 'string' && Object.hasOwn(discriminator.mapping, named)
        ? discriminator.mapping[named]
        : undefined;
    const variant = at === undefined ? undefined : variants[at];
    if (variant !== undefined) candidates = [variant];
  }
  if (candidates.length === 0) return { member: way, reason: 'malformed' };
  let first: Fault | undefined;
  for (const candidate of candidates) {
    const tried: Kept = new Map();
    const fault = faultAt(candidate, value, way, tried);
    if (fault === undefined) {
      keepAlso(kept, tried);
      return undefined;
    }
    if (first === undefined) first = fault;
  }
  return first;
}

/** Whether a reader keeps `name` of an object, as `keeping` says. */
const keeps = (keeping: Keeping | undefined, name: string): boolean =>
  keeping === undefined ||
  (!keeping.leftOut.has(name) && (!keeping.held || keeping.named.has(name)));

/** `value` as its reader reads it: each object within it with only the members `kept` keeps of it, and `value` itself where that is all of it. */
function keptOf(value: unknown, kept: Kept): unknown {
  if (Array.isArray(value)) {
    const items = value.map((item) => keptOf(item, kept));
    return items.every((item, at) => item === value[at]) ? value : items;
  }
  if (!isObject(value)) return value;
  const keeping = kept.get(value);
  const entries = Object.entries(value);
  const read = entries
    .filter(([name]) => keeps(keeping, name))
    .map(([name, held]) => [name, keptOf(held, kept)] as const);
  return read.length === entries.length &&
    read.every(([name, held]) => held === value[name])
    ? value
    : Object.fromEntries(read);
}

/** A value as its reader reads it (`read`), or its first fault. */
export type Reading = { readonly read: unknown } | { readonly fault: Fault };

/** Whether `name` is a component schema's or a table record's, as a `$ref` a table states names one. */
export function isSchemaName(name: string): name is SchemaName {
  return Object.hasOwn(REQUIRED_SCHEMAS, name);
}

/** The names of the members `schema` states, its own and those of each part it is all of: none, for one that states no members. */
export function membersOf(schema: SchemaName): readonly string[] {
  return [...new Set(membersOfShape(REQUIRED_SCHEMAS[schema]))];
}

function membersOfShape(shape: Shape): string[] {
  const { members, allOf } = resolved(shape);
  return [
    ...Object.keys(members ?? {}),
    ...(allOf ?? []).flatMap(membersOfShape),
  ];
}

/** The most characters (Unicode code points) `schema`, one of a text, allows. It throws for one that states no most. */
export function longestOf(schema: SchemaName): number {
  const { maxLength } = resolved(REQUIRED_SCHEMAS[schema]);
  if (maxLength === undefined)
    throw new Error(`\`${schema}\` states no most characters`);
  return maxLength;
}

/** The first fault `value` has as a `schema`, by the rules every SDK reads the table by; nothing, when it has none. */
export function faultOf(schema: SchemaName, value: unknown): Fault | undefined {
  return faultAt(REQUIRED_SCHEMAS[schema], value, '', new Map());
}

/** Whether `LastEventIds` holds `id` as the place reached in `scope`: the one decider of what a stream's place is. */
export function isPlace(scope: string, id: unknown): id is string {
  return faultOf('LastEventIds', { [scope]: id }) === undefined;
}

/**
 * `value` as a value of `shape`, read by the rules every SDK reads the table
 * by: its first fault, as `faultOf` finds it, or what is read of it, which
 * carries no member the table reads as absent (a failure's code that is none
 * of CommandError's recognized codes) and none it reads past (one an object's
 * shapes do not name, where one of them states `held`).
 */
export function readOfShape(shape: Shape, value: unknown): Reading {
  const kept: Kept = new Map();
  const fault = faultAt(shape, value, '', kept);
  if (fault !== undefined) return { fault };
  return { read: keptOf(value, kept) };
}
