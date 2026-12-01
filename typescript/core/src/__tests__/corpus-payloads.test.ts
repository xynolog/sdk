/**
 * A client hands on what it was sent: every payload Protocol's conformance
 * corpora state, read and written back, is the JSON it was.
 *
 * The corpora are protocol/conformance/sdk/wire, sdk/live and worker/cases
 * (`cases/conformance_corpus`), and every case of them is a ConformanceCase.
 * A frame's payload is read as a client reads what its transport delivers
 * (`asDeclared`); a recorded event's payload, which a `record` step hands the
 * backend to record, as the schema the registry names for the event's own
 * payload (`PERSISTED_EVENT_PAYLOADS`). What is read is written back as JSON.
 * What a payload states is resolved as the suite resolves it
 * (protocol/conformance/sdk/README.md, Values): `$var` is a value the suite
 * binds before a case begins or a `let` step binds, and `$join` the text its
 * parts make. A payload that captures what only a run tells (an unbound
 * `$var`, or `_`) states nothing to compare, and is passed over. So is a
 * frame a `carry` step writes: the gateway never sends it, it is written for
 * a client to refuse, and its case holds the refusal. A member that a gateway
 * stamps (its name begins with `_`) and the payload's type does not declare
 * is left out as it is read.
 */

import { describe, expect, it } from 'vitest';
import { asDeclared, Refused } from '../bus';
import {
  CHANNEL_PAYLOADS,
  type EventMap,
  type EventName,
} from '../bus-protocol';
import { PERSISTED_EVENT_PAYLOADS } from '../persisted-events';
import { faultOf, readOfShape, said } from '../required';
import { cases, type Json } from './cases/conformance_corpus';

/** The values the suite binds before every case begins. */
const BOUND: ReadonlyMap<string, Json> = new Map<string, Json>([
  ...['r1', 'r2', 'r3', 'a1', 'a2'].map((name): [string, Json] => [name, name]),
  ...['client', 'participant'].map((name): [string, Json] => [
    name,
    `did:web:example.org:users:${name}`,
  ]),
]);

/**
 * What a payload the corpus states to see a client turn it away is read as:
 * refused, or read and written back without the members at the paths named,
 * a code it does not recognize, which a reader leaves out (`readOfShape`).
 */
type Turned =
  { readonly refused: true } | { readonly without: readonly string[] };

/** A payload the corpus states to see a client turn it away, in the file it is in, as it is read, with why. */
interface TurnedAway {
  readonly file: string;
  readonly payload: Json;
  readonly read: Turned;
  readonly why: string;
}

/** Each payload the corpus states to see a client turn it away: each must be found, and be read as it says. */
const TURNED_AWAY: readonly TurnedAway[] = [
  {
    file: 'failure-codes.json',
    payload: { message: 'a code from the future', code: 'not-invented-yet' },
    read: { without: ['$.code'] },
    why: "a failure's code no client knows: the request is rejected (errors/codes.json, busRequest's unrecognizedFailure), and the failure is its channel's",
  },
  {
    file: 'failure-codes.json',
    payload: { code: 'not-found' },
    read: { refused: true },
    why: 'a failure with no words, which the case expects every client to refuse',
  },
  {
    file: 'malformed-reply.json',
    payload: {
      response: { status: 'running', params: { resourceId: 'r1' } },
    },
    read: { refused: true },
    why: 'a reply missing what its schema requires, which the case expects a client to refuse',
  },
];

/** A payload captures what only a run tells: an unbound `$var`, or `_`. */
class OnlyARunTells extends Error {}

const isObject = (value: Json): value is { [key: string]: Json } =>
  typeof value === 'object' && value !== null && !Array.isArray(value);

/** `value` as JSON, its objects' members in order of their names: so two values are one when they show alike. */
function shown(value: Json): string {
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

/** `value` with what it states resolved by `names`. Throws `OnlyARunTells` where part of it is known only to a run. */
function resolved(value: Json, names: ReadonlyMap<string, Json>): Json {
  if (value === '_') throw new OnlyARunTells('_');
  if (Array.isArray(value)) return value.map((item) => resolved(item, names));
  if (!isObject(value)) return value;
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

/** Every frame `json` states that a run does not alone tell, each its channel and its payload as resolved, in the case's order. A name a `let` step binds holds from that step on. */
function frames(json: Json): [string, Json][] {
  const names = new Map(BOUND);
  const found: [string, Json][] = [];
  const known = (value: Json): Json | undefined => {
    try {
      return resolved(value, names);
    } catch (error) {
      if (error instanceof OnlyARunTells) return undefined;
      throw error;
    }
  };
  const walk = (value: Json): void => {
    if (Array.isArray(value)) {
      value.forEach(walk);
      return;
    }
    if (!isObject(value) || value['backend'] === 'carry') return;
    const bindings = value['let'];
    if (bindings !== undefined && isObject(bindings))
      for (const [name, bound] of Object.entries(bindings)) {
        const resolvedBound = known(bound);
        if (resolvedBound !== undefined) names.set(name, resolvedBound);
      }
    const channel = value['channel'];
    const payload = value['payload'];
    if (typeof channel === 'string' && payload !== undefined) {
      const resolvedPayload = known(payload);
      if (resolvedPayload !== undefined) found.push([channel, resolvedPayload]);
    }
    Object.values(value).forEach(walk);
  };
  walk(json);
  return found;
}

/** The paths of the members of `read` that `back` leaves out. */
function leftOut(path: string, read: Json, back: Json): string[] {
  if (isObject(read) && isObject(back))
    return Object.entries(read).flatMap(([name, member]) => {
      const written = back[name];
      return written === undefined
        ? [`${path}.${name}`]
        : leftOut(`${path}.${name}`, member, written);
    });
  if (Array.isArray(read) && Array.isArray(back) && read.length === back.length)
    return read.flatMap((item, index) =>
      leftOut(`${path}[${index}]`, item, back[index]!),
    );
  return [];
}

/** `value` without the members `back` leaves out. */
function without(value: Json, back: Json): Json {
  if (isObject(value) && isObject(back))
    return Object.fromEntries(
      Object.entries(value).flatMap(([name, member]): [string, Json][] => {
        const written = back[name];
        return written === undefined ? [] : [[name, without(member, written)]];
      }),
    );
  if (
    Array.isArray(value) &&
    Array.isArray(back) &&
    value.length === back.length
  )
    return value.map((item, index) => without(item, back[index]!));
  return value;
}

const isChannel = (name: string): name is EventName =>
  Object.hasOwn(CHANNEL_PAYLOADS, name);

/** Whether `channel` carries events of the record, whose own payload a `record` step states. */
const isRecorded = (
  channel: EventName,
): channel is keyof typeof PERSISTED_EVENT_PAYLOADS =>
  Object.hasOwn(PERSISTED_EVENT_PAYLOADS, channel);

/** What is read, written as JSON and read back, as a client hands it on. */
const written = (read: unknown): Json => JSON.parse(JSON.stringify(read));

/** `payload` as `channel` reads it, written back; or why it is not read. */
type ReadBack = { readonly back: Json } | { readonly not: string };

function readBack(channel: EventName, payload: Json): ReadBack {
  if (isRecorded(channel)) {
    const reading = readOfShape(
      { ref: PERSISTED_EVENT_PAYLOADS[channel] },
      payload,
    );
    return 'fault' in reading
      ? { not: said(reading.fault) }
      : { back: written(reading.read) };
  }
  // As a transport hands on what it parsed off the wire: its channel's payload, until the channel's reader holds it to its shape.
  const read = asDeclared(channel, payload as EventMap[EventName], {});
  return read instanceof Refused
    ? { not: said(read.refusal) }
    : { back: written(read) };
}

describe('the conformance corpora (protocol/conformance/sdk/wire, sdk/live, worker/cases)', () => {
  it('has cases, each a ConformanceCase', () => {
    expect(cases.length).toBeGreaterThan(0);
    expect(
      cases.flatMap(({ file, json }) => {
        const fault = faultOf('ConformanceCase', json);
        return fault === undefined ? [] : [`${file}: ${said(fault)}`];
      }),
    ).toEqual([]);
  });

  it('writes every payload back as it was read', () => {
    const failed: string[] = [];
    const found = new Set<TurnedAway>();
    let held = 0;
    let recorded = 0;
    for (const { file, json } of cases) {
      const base = file.slice(file.lastIndexOf('/') + 1);
      for (const [name, payload] of frames(json)) {
        const where = `${file} ${name}`;
        if (!isChannel(name)) {
          failed.push(`${where}: no channel of the registry`);
          continue;
        }
        const turned = TURNED_AWAY.find(
          (stated) =>
            stated.file === base && shown(stated.payload) === shown(payload),
        );
        const reading = readBack(name, payload);
        if (turned === undefined) {
          if ('not' in reading) {
            failed.push(
              `${where}: ${shown(payload)} was not read: ${reading.not}`,
            );
            continue;
          }
          const { back } = reading;
          held += 1;
          if (isRecorded(name)) recorded += 1;
          const lost = leftOut('$', payload, back).filter(
            (path) => !path.slice(path.lastIndexOf('.') + 1).startsWith('_'),
          );
          if (lost.length > 0)
            failed.push(
              `${where}: ${shown(payload)} lost ${lost.join(', ')}, written back as ${shown(back)}`,
            );
          else if (shown(without(payload, back)) !== shown(back))
            failed.push(
              `${where}: ${shown(payload)} was written back as ${shown(back)}`,
            );
          continue;
        }
        found.add(turned);
        if ('refused' in turned.read) {
          if ('back' in reading)
            failed.push(
              `${where}: ${shown(payload)} is said to be refused, and was read as ${shown(reading.back)}`,
            );
          continue;
        }
        const paths = turned.read.without;
        if ('not' in reading)
          failed.push(
            `${where}: ${shown(payload)} is said to be read without ${paths.join(', ')}, and was not read: ${reading.not}`,
          );
        else if (
          shown(leftOut('$', payload, reading.back)) !== shown([...paths]) ||
          shown(without(payload, reading.back)) !== shown(reading.back)
        )
          failed.push(
            `${where}: ${shown(payload)} is said to be read without ${paths.join(', ')}, and was written back as ${shown(reading.back)}`,
          );
      }
    }
    expect(failed).toEqual([]);
    expect(
      TURNED_AWAY.filter((stated) => !found.has(stated)).map(({ why }) => why),
      'a payload said to be turned away is not in the corpora',
    ).toEqual([]);
    expect(held, 'the walk is reading the wrong thing').toBeGreaterThanOrEqual(
      150,
    );
    expect(recorded, 'the corpora gave no recorded event').toBeGreaterThan(0);
  });
});
