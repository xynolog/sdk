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
 *
 * A payload an `emit` step marks `turnedAway` is one a client turns away, as
 * the step says (protocol/conformance/sdk/README.md, Backend directives):
 * `refused`, it is not read; or `readWithout`, it is read and written back
 * without the members named, each by its way from the payload, and with every
 * other member as it was. Every payload no step marks is read whole.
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
import type { ConformanceStepBackendTurnedAway, components } from '../types';
import { cases, type Json } from './cases/conformance_corpus';

/** The values the suite binds before every case begins. */
const BOUND: ReadonlyMap<string, Json> = new Map<string, Json>([
  ...['r1', 'r2', 'r3', 'a1', 'a2'].map((name): [string, Json] => [name, name]),
  ...['client', 'participant'].map((name): [string, Json] => [
    name,
    `did:web:example.org:users:${name}`,
  ]),
]);

/** A payload captures what only a run tells: an unbound `$var`, or `_`. */
class OnlyARunTells extends Error {}

const isObject = (value: Json): value is { [key: string]: Json } =>
  typeof value === 'object' && value !== null && !Array.isArray(value);

/** A step of a case, as the corpus's schema reads it. */
const isStep = (
  value: unknown,
): value is components['schemas']['ConformanceStep'] =>
  faultOf('ConformanceStep', value) === undefined;

/** How the backend step `value` says a client turns away the payload it states; nothing, for any other value. */
function markOf(value: unknown): ConformanceStepBackendTurnedAway | undefined {
  return isStep(value) && 'backend' in value ? value.turnedAway : undefined;
}

/** How many of the steps of the case `json` mark a payload a client turns away. */
const marked = (json: Json): number =>
  isObject(json) && Array.isArray(json['steps'])
    ? json['steps'].filter((step) => markOf(step) !== undefined).length
    : 0;

/** A frame a case states: its channel, its payload as resolved, and how its step says a client turns it away. */
interface Stated {
  readonly channel: string;
  readonly payload: Json;
  readonly turnedAway: ConformanceStepBackendTurnedAway | undefined;
}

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

/** Every frame `json` states that a run does not alone tell, in the case's order. A name a `let` step binds holds from that step on. */
function frames(json: Json): Stated[] {
  const names = new Map(BOUND);
  const found: Stated[] = [];
  const known = (value: Json): Json | undefined => {
    try {
      return resolved(value, names);
    } catch (error) {
      if (error instanceof OnlyARunTells) return undefined;
      throw error;
    }
  };
  const walk = (
    value: Json,
    turnedAway: ConformanceStepBackendTurnedAway | undefined,
  ): void => {
    if (Array.isArray(value)) {
      value.forEach((item) => walk(item, turnedAway));
      return;
    }
    if (!isObject(value) || value['backend'] === 'carry') return;
    const mark = markOf(value) ?? turnedAway;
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
      if (resolvedPayload !== undefined)
        found.push({ channel, payload: resolvedPayload, turnedAway: mark });
    }
    Object.values(value).forEach((member) => walk(member, mark));
  };
  walk(json, undefined);
  return found;
}

/** `name` within the member at `way`, as a mark names a member: the names joined by dots. */
const within = (way: string, name: string): string =>
  way === '' ? name : `${way}.${name}`;

/** The ways to the members of `read` that `back` leaves out, each once, in order. */
function leftOut(read: Json, back: Json): string[] {
  const ways = (way: string, value: Json, written: Json): string[] => {
    if (isObject(value) && isObject(written))
      return Object.entries(value).flatMap(([name, member]) => {
        const kept = written[name];
        return kept === undefined
          ? [within(way, name)]
          : ways(within(way, name), member, kept);
      });
    if (
      Array.isArray(value) &&
      Array.isArray(written) &&
      value.length === written.length
    )
      return value.flatMap((item, index) => ways(way, item, written[index]!));
    return [];
  };
  return [...new Set(ways('', read, back))].sort();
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

/** What is wrong with how `payload`, which a step marks turned away as `mark`, was read; nothing, when it was read as the mark says. */
function againstMark(
  payload: Json,
  mark: ConformanceStepBackendTurnedAway,
  reading: ReadBack,
): string | undefined {
  if (mark === 'refused')
    return 'back' in reading
      ? `is marked refused, and was read as ${shown(reading.back)}`
      : undefined;
  if (typeof mark === 'string') return `is marked ${mark}, no mark there is`;
  const named = [...mark.readWithout].sort();
  if ('not' in reading)
    return `is marked read without ${named.join(', ')}, and was not read: ${reading.not}`;
  const { back } = reading;
  return shown(leftOut(payload, back)) === shown(named) &&
    shown(without(payload, back)) === shown(back)
    ? undefined
    : `is marked read without ${named.join(', ')}, and was written back as ${shown(back)}`;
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

  it('writes every payload back as it was read, and turns away each its step marks as the mark says', () => {
    const failed: string[] = [];
    let held = 0;
    let recorded = 0;
    let turned = 0;
    let marks = 0;
    for (const { file, json } of cases) {
      marks += marked(json);
      for (const { channel, payload, turnedAway } of frames(json)) {
        const where = `${file} ${channel}`;
        if (!isChannel(channel)) {
          failed.push(`${where}: no channel of the registry`);
          continue;
        }
        const reading = readBack(channel, payload);
        if (turnedAway !== undefined) {
          turned += 1;
          const wrong = againstMark(payload, turnedAway, reading);
          if (wrong !== undefined)
            failed.push(`${where}: ${shown(payload)} ${wrong}`);
          continue;
        }
        if ('not' in reading) {
          failed.push(
            `${where}: ${shown(payload)} was not read: ${reading.not}`,
          );
          continue;
        }
        const { back } = reading;
        held += 1;
        if (isRecorded(channel)) recorded += 1;
        const lost = leftOut(payload, back).filter(
          (way) => !way.slice(way.lastIndexOf('.') + 1).startsWith('_'),
        );
        if (lost.length > 0)
          failed.push(
            `${where}: ${shown(payload)} lost ${lost.join(', ')}, written back as ${shown(back)}`,
          );
        else if (shown(without(payload, back)) !== shown(back))
          failed.push(
            `${where}: ${shown(payload)} was written back as ${shown(back)}`,
          );
      }
    }
    expect(failed).toEqual([]);
    expect(turned, 'a payload a step marks was passed over').toBe(marks);
    expect(marks, 'the corpora mark no payload turned away').toBeGreaterThan(0);
    expect(held, 'the walk is reading the wrong thing').toBeGreaterThanOrEqual(
      150,
    );
    expect(recorded, 'the corpora gave no recorded event').toBeGreaterThan(0);
  });
});
