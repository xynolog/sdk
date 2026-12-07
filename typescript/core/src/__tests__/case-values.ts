/**
 * The values Protocol's conformance cases state, resolved as the suite
 * resolves them (protocol/conformance/sdk/README.md, Values): `$var` is a
 * value the suite binds before a case begins or a `let` step binds, and
 * `$join` the text its parts make. A value that captures what only a run
 * tells (an unbound `$var`, or `_`) is `OnlyARunTells`. Every test that reads
 * a case's values reads them here.
 */

import type { Json } from './cases/conformance_corpus';

/** The values the suite binds before every case begins. */
export const BOUND: ReadonlyMap<string, Json> = new Map<string, Json>([
  ...['r1', 'r2', 'r3', 'a1', 'a2'].map((name): [string, Json] => [name, name]),
  ...['client', 'participant'].map((name): [string, Json] => [
    name,
    `did:web:example.org:users:${name}`,
  ]),
]);

/** A value captures what only a run tells: an unbound `$var`, or `_`. */
export class OnlyARunTells extends Error {}

/** A value holds a `$number`: a number by the text it is written as, which its value does not say. */
export class WrittenByText extends Error {}

export const isObject = (value: Json): value is { [key: string]: Json } =>
  typeof value === 'object' && value !== null && !Array.isArray(value);

/** `value` as JSON, its objects' members in order of their names: so two values are one when they show alike. */
export function shown(value: Json): string {
  return JSON.stringify(value, (_, member: Json) =>
    isObject(member)
      ? Object.fromEntries(
          Object.entries(member).sort(([a], [b]) =>
            a < b ? -1 : a > b ? 1 : 0,
          ),
        )
      : member,
  );
}

/**
 * `value` with what it states resolved by `names`. Throws `OnlyARunTells` where part of it is known only to a run, and
 * `WrittenByText` where it holds a `$number`.
 */
export function resolved(value: Json, names: ReadonlyMap<string, Json>): Json {
  if (value === '_') throw new OnlyARunTells('_');
  if (Array.isArray(value)) return value.map((item) => resolved(item, names));
  if (!isObject(value)) return value;
  if (value['$number'] !== undefined) throw new WrittenByText(shown(value));
  const variable = value['$var'];
  if (variable !== undefined) {
    if (typeof variable !== 'string')
      throw new Error(`a $var names no value: ${shown(value)}`);
    const bound = names.get(variable);
    if (bound === undefined) throw new OnlyARunTells(variable);
    return bound;
  }
  const parts = value['$join'];
  if (parts !== undefined) {
    if (!Array.isArray(parts))
      throw new Error(`a $join joins no list: ${shown(value)}`);
    return parts
      .map((part) => {
        const text = resolved(part, names);
        if (typeof text === 'string') return text;
        if (typeof text === 'number' && Number.isInteger(text))
          return String(text);
        throw new Error(`a $join joins what is no text: ${shown(text)}`);
      })
      .join('');
  }
  return Object.fromEntries(
    Object.entries(value).map(([name, member]) => [
      name,
      resolved(member, names),
    ]),
  );
}

/** `value` resolved by `names`, or nothing where part of it is known only to a run or is a `$number`. */
export function known(
  value: Json,
  names: ReadonlyMap<string, Json>,
): Json | undefined {
  try {
    return resolved(value, names);
  } catch (error) {
    if (error instanceof OnlyARunTells || error instanceof WrittenByText)
      return undefined;
    throw error;
  }
}

/** Bind in `names` each name the `let` step `step` binds, from that step on: each one a run does not alone tell. */
export function bindLet(step: Json, names: Map<string, Json>): void {
  const bindings = isObject(step) ? step['let'] : undefined;
  if (bindings === undefined || !isObject(bindings)) return;
  for (const [name, bound] of Object.entries(bindings)) {
    const value = known(bound, names);
    if (value !== undefined) names.set(name, value);
  }
}
