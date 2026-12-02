/**
 * Bus logging — runtime-toggleable cross-wire visibility.
 *
 * One line per event that crosses a process boundary, in a grep-able
 * format that's the same in every process: the head the table
 * (protocol/specs/src/service-telemetry/log-lines.json `bus`) writes, with the
 * op and the channel; then each of the table's parts the frame has, in the
 * table's order, with as many of its first characters as the table shows;
 * then the payload. A LINGER line follows the RECV line of a frame a retired
 * connection delivered: its head, then the table's `lingerNote`.
 *
 * Tier 1 of the observability stack. A line also carries, as the table's
 * `traceId` part, the trace what it says travels in: the one an emit, an
 * upload or a read is sent with, or the one a frame received is delivered in.
 *
 * No line holds a credential. The value of a member whose whole name is one
 * a credential goes by (`token`, which is what a payload names the token a
 * resource is cloned by, and the rest of `CREDENTIALS`) is written as
 * `[withheld]`, as every bus log writes it (protocol/specs/src/bus/log-cases.json).
 *
 * Cost when disabled: one property read per call, zero allocations.
 *
 * Enable:
 *   - Browser:  `window.__XYNOLOG_BUS_LOG__ = true` (DevTools or e2e init)
 *   - Node:     `XYNOLOG_BUS_LOG=1` in the process env (read at module load)
 */

import { BUS_PARTS, type BusPart } from './bus-log-line';
import { CREDENTIALS } from './bus-log-credentials';
import { ServiceEnvironmentVariable } from './service-environment';
import { SERVICE_TELEMETRY_LOG_LINES } from './service-tables';
import { isObject } from './type-guards';
import type { TraceCarrier } from './payload-types';
import type { ServiceTelemetryLogLinesBusOpsItem } from './types';

const NODE_BUS_LOG =
  typeof process !== 'undefined' &&
  !!process.env?.[ServiceEnvironmentVariable.XYNOLOG_BUS_LOG];

/**
 * An op whose line shows the frame's payload: every op but LINGER, whose
 * line ends in the table's words.
 */
export type PayloadBusOp = Exclude<
  ServiceTelemetryLogLinesBusOpsItem,
  'LINGER'
>;

const BUS = SERVICE_TELEMETRY_LOG_LINES.bus;

/**
 * Where a line goes: stderr, through `console.error`, where the process has
 * one (Node); a browser's console at its debug level where there is none.
 */
const written = (...line: unknown[]): void => {
  if (typeof process !== 'undefined' && process.stderr) console.error(...line);
  // eslint-disable-next-line no-console
  else console.debug(...line);
};

/** The placeholder a part or the head names in braces. */
const placeholderOf = (name: string): string => `{${name}}`;

/** `text` with each placeholder `values` names replaced by its value. */
const filled = (text: string, values: Record<string, string>): string =>
  Object.entries(values).reduce(
    (line, [name, value]) => line.replace(placeholderOf(name), () => value),
    text,
  );

/** A line's head, as the table writes it: the op and the channel. */
const headOf = (
  op: ServiceTelemetryLogLinesBusOpsItem,
  channel: string,
): string => filled(BUS.line, { op, channel });

/** The one part whose placeholder a row of the table's `parts` holds. */
function partOf(text: string): BusPart {
  const held = BUS_PARTS.filter((part) => text.includes(placeholderOf(part)));
  const [part] = held;
  if (held.length !== 1 || part === undefined)
    throw new Error(`the bus log's part ${text} holds not one part`);
  return part;
}

/** The table's parts, in its order, each with the part it shows. */
const PARTS = BUS.parts.map(({ text, characters }) => ({
  part: partOf(text),
  text,
  characters,
}));

/** What follows a line's head: each part with a value, as the table shows it. */
const partsOf = (values: Record<BusPart, string | undefined>): string =>
  PARTS.map(({ part, text, characters }) => {
    const value = values[part];
    if (value === undefined || value.length === 0) return '';
    return filled(text, { [part]: value.slice(0, characters) });
  }).join('');

export function busLogEnabled(): boolean {
  const g = globalThis as { __XYNOLOG_BUS_LOG__?: boolean };
  if (g.__XYNOLOG_BUS_LOG__) return true;
  return NODE_BUS_LOG;
}

/** What a line says in place of a credential. */
const WITHHELD = '[withheld]';

/**
 * A payload as a line shows it: as it is, less the value of each credential.
 *
 * Arrays and plain objects are read through and shown as copies, so the
 * payload itself, which its bus goes on to deliver, is left as it was.
 * Anything else (a date, a DOM rectangle, a callback) is shown as it is.
 * `copies` holds what has been read so far, so a payload that holds itself
 * is read once.
 */
function shown(value: unknown, copies: Map<unknown, unknown>): unknown {
  if (copies.has(value)) return copies.get(value);
  if (Array.isArray(value)) {
    const items: unknown[] = [];
    copies.set(value, items);
    for (const item of value) items.push(shown(item, copies));
    return items;
  }
  if (!isObject(value)) return value;
  const prototype: unknown = Object.getPrototypeOf(value);
  if (prototype !== Object.prototype && prototype !== null) return value;
  const members: Record<string, unknown> = {};
  copies.set(value, members);
  for (const [name, member] of Object.entries(value)) {
    // Defined, not assigned: assigning a member named `__proto__` would set the copy's prototype.
    Object.defineProperty(members, name, {
      value: CREDENTIALS.has(name) ? WITHHELD : shown(member, copies),
      enumerable: true,
      writable: true,
      configurable: true,
    });
  }
  return members;
}

/**
 * The trace's id a W3C `traceparent` names: its second field
 * (`00-<traceId>-<spanId>-<flags>`).
 */
const traceIdOf = (trace: TraceCarrier): string | undefined =>
  trace.traceparent.split('-')[1];

/**
 * Write the line of one frame sent or received, or of one read or upload of
 * content. `trace` is the trace it travels in: for what is sent, the one its
 * `traceparent` is sent with; for a frame received, the one it is delivered
 * in. The line of what travels in no trace has no trace part.
 */
export function busLog(
  op: PayloadBusOp,
  channel: string,
  payload: unknown,
  scope?: string,
  correlationId?: string,
  trace?: TraceCarrier,
): void {
  if (!busLogEnabled()) return;
  const traceId = trace === undefined ? undefined : traceIdOf(trace);
  const tag = headOf(op, channel) + partsOf({ scope, correlationId, traceId });
  written(tag, shown(payload, new Map()));
}

/**
 * The LINGER line of a frame on `channel` that a connection a handoff retired
 * delivered while it was still read: the head, then the table's `lingerNote`.
 */
export function busLogLinger(channel: string): void {
  if (!busLogEnabled()) return;
  written(`${headOf('LINGER', channel)} ${BUS.lingerNote}`);
}

/** A line's tag as `busLog` writes it: the op, the channel, and what is stated beside them. */
export interface BusLogTag {
  op: ServiceTelemetryLogLinesBusOpsItem;
  channel: string;
  scope?: string;
  /** As many of the frame's correlation id's first characters as the line shows. */
  cid?: string;
  /** As many of the first characters of the id of the trace the line's frame or request travels in as the line shows. */
  trace?: string;
}

/** The field of a tag each part is read into. */
const TAG_FIELD: Record<BusPart, 'scope' | 'cid' | 'trace'> = {
  scope: 'scope',
  correlationId: 'cid',
  traceId: 'trace',
};

/** A pattern that matches `text` as it is. */
const literal = (text: string): string =>
  text.replace(/[.*+?^${}()|[\]\\]/g, '\\$&');

/** `text` as a pattern: its words as they are, each placeholder as `groups` gives it. */
const patternOf = (text: string, groups: Record<string, string>): string =>
  text
    .split(/(\{\w+\})/)
    .map((piece) => {
      const name = /^\{(\w+)\}$/.exec(piece)?.[1];
      if (name === undefined) return literal(piece);
      const group = groups[name];
      if (group === undefined)
        throw new Error(`the bus log's ${text} names no ${name}`);
      return group;
    })
    .join('');

/** What the head's placeholders are read as. */
const HEAD_GROUPS = {
  op: `(?<op>${BUS.ops.map(literal).join('|')})`,
  channel: '(?<channel>\\S+)',
};

/** A part as a pattern: its row's text, where the line shows it. */
const partPattern = ({ part, text }: (typeof PARTS)[number]): string =>
  `(?:${patternOf(text, { [part]: `(?<${part}>\\S+)` })})?`;

const TAG = new RegExp(
  `^${patternOf(BUS.line, HEAD_GROUPS)}${PARTS.map(partPattern).join('')}`,
);

const isBusOp = (op: string): op is ServiceTelemetryLogLinesBusOpsItem =>
  (BUS.ops as readonly string[]).includes(op);

/** The tag of a line `busLog` wrote; nothing, for a line it did not. */
export function busLogTagOf(line: string): BusLogTag | undefined {
  const groups = TAG.exec(line)?.groups;
  const op = groups?.op;
  const channel = groups?.channel;
  if (op === undefined || !isBusOp(op) || channel === undefined)
    return undefined;
  const tag: BusLogTag = { op, channel };
  for (const part of BUS_PARTS) {
    const value = groups?.[part];
    if (value !== undefined) tag[TAG_FIELD[part]] = value;
  }
  return tag;
}
