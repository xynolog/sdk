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
 * Tier 1 of the observability stack. With a Tier 2 trace-id provider
 * registered, each line also carries the active span's W3C trace-id, as the
 * table's `traceId` part.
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

import { RESOURCE_SCOPED_CHANNELS } from './bridged-channels';
import { BRIDGED_CHANNELS } from './bridging';
import { BUS_OPS, BUS_PARTS, type BusOp, type BusPart } from './bus-log-line';
import { BUS_OPERATIONS } from './bus-operations';
import { CREDENTIALS } from './bus-log-credentials';
import { ServiceEnvironmentVariable } from './service-environment';
import { SERVICE_TELEMETRY_LOG_LINES } from './service-tables';
import { isObject } from './type-guards';

const NODE_BUS_LOG =
  typeof process !== 'undefined' &&
  !!process.env?.[ServiceEnvironmentVariable.XYNOLOG_BUS_LOG];

const IS_NODE = typeof process !== 'undefined' && !!process.versions?.node;

/**
 * An op whose line shows the frame's payload: every op but LINGER, whose
 * line ends in the table's words.
 */
export type PayloadBusOp = Exclude<BusOp, 'LINGER'>;

const BUS = SERVICE_TELEMETRY_LOG_LINES.bus;

/** The placeholder a part or the head names in braces. */
const placeholderOf = (name: string): string => `{${name}}`;

/** `text` with each placeholder `values` names replaced by its value. */
const filled = (text: string, values: Record<string, string>): string =>
  Object.entries(values).reduce(
    (line, [name, value]) => line.replace(placeholderOf(name), () => value),
    text,
  );

/** A line's head, as the table writes it: the op and the channel. */
const headOf = (op: BusOp, channel: string): string =>
  filled(BUS.line, { op, channel });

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

/**
 * Optional active-span trace-id provider. When a Tier 2 OTel SDK is
 * initialized, `@xynolog/observability` registers a provider here that
 * returns the active span's W3C `trace_id`. busLog appends it to each
 * emitted line so the grep-timeline correlates with the span tree in
 * an APM UI.
 *
 * Decoupling: `@xynolog/core` does not depend on `@opentelemetry/api`.
 * If no provider is registered (Tier 1-only deployments, or before
 * `initObservabilityNode` runs), the field is omitted from the line.
 */
let traceIdProvider: (() => string | undefined) | undefined;

export function setBusLogTraceIdProvider(
  fn: (() => string | undefined) | undefined,
): void {
  traceIdProvider = fn;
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

export function busLog(
  op: PayloadBusOp,
  channel: string,
  payload: unknown,
  scope?: string,
  correlationId?: string,
): void {
  if (!busLogEnabled()) return;
  let traceId: string | undefined;
  if (traceIdProvider) {
    try {
      traceId = traceIdProvider();
    } catch {
      /* noop */
    }
  }
  const tag = headOf(op, channel) + partsOf({ scope, correlationId, traceId });
  // eslint-disable-next-line no-console
  console.debug(tag, shown(payload, new Map()));
}

/**
 * The LINGER line of a frame on `channel` that a connection a handoff retired
 * delivered while it was still read: the head, then the table's `lingerNote`.
 */
export function busLogLinger(channel: string): void {
  if (!busLogEnabled()) return;
  // eslint-disable-next-line no-console
  console.debug(`${headOf('LINGER', channel)} ${BUS.lingerNote}`);
}

/** A line's tag as `busLog` writes it: the op, the channel, and what is stated beside them. */
export interface BusLogTag {
  op: BusOp;
  channel: string;
  scope?: string;
  /** As many of the frame's correlation id's first characters as the line shows. */
  cid?: string;
  /** As many of the active span's trace id's first characters as the line shows. */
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
  op: `(?<op>${BUS_OPS.map(literal).join('|')})`,
  channel: '(?<channel>\\S+)',
};

/** A part as a pattern: its row's text, where the line shows it. */
const partPattern = ({ part, text }: (typeof PARTS)[number]): string =>
  `(?:${patternOf(text, { [part]: `(?<${part}>\\S+)` })})?`;

const TAG = new RegExp(
  `^${patternOf(BUS.line, HEAD_GROUPS)}${PARTS.map(partPattern).join('')}`,
);

const isBusOp = (op: string): op is BusOp =>
  (BUS_OPS as readonly string[]).includes(op);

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

/**
 * Whether to run the unobserved-reply check on every local emit.
 *
 * On in Node (a process on an SDK session), where a dropped reply is a real
 * delivery bug; off in the browser, where a 0-observer bridged reply just
 * means the awaiting `Bus.request` already resolved/timed out (benign).
 *
 * Always-on (no env flag) by design: the failure it catches is rare and
 * high-signal, and the whole point is that it fires with zero setup — a
 * flag-gated check stays silent in every process running with bus-logging off.
 */
export function warnUnobservedRepliesEnabled(): boolean {
  return IS_NODE;
}

/** One line per channel per process — a missing fan-in wiring is a config
 *  bug, so the first dropped reply is enough; we don't spam on retries. */
const unobservedReplyWarned = new Set<string>();

/**
 * The silent-dropped-reply detector.
 *
 * A correlation-bearing payload is a request/reply *reply* (`*-result`,
 * `*-complete`, `*-failed`, …). If one is emitted on a service's bus with
 * **zero local observers**, nothing forwards it — no SSE subscription, no
 * in-process consumer — so the awaiting client never receives it and times
 * out 30 s later with no error logged anywhere.
 *
 * Emits one WARN per channel naming the likely fix. Ignored (no warning):
 * non-reply emits (no `correlationId`), emits with observers, a request (it
 * carries the correlationId its reply will echo, and is no reply), the channels of
 * a resource's scope (an event of the record carries the correlationId of the
 * request that caused it, and is no reply), and — crucially — channels already
 * in `BRIDGED_CHANNELS`: a 0-observer emit there is a redundant copy, not a
 * gap. So the detector fires only for a genuine missing forwarder, and its
 * remediation text is always correct.
 */
export function warnIfUnobservedReply(
  channel: string,
  correlationId: string | undefined,
  observerCount: number,
): void {
  if (observerCount > 0) return;
  if (correlationId === undefined || correlationId.length === 0) return;
  if (Object.hasOwn(BUS_OPERATIONS, channel)) return;
  // A 0-observer emit on a *bridged* channel is a redundant copy (a global +
  // resource-scoped dual-emit, or an SSE reconnect replay), not a missing
  // forwarder — the first copy already reached the awaiting `take(1)`
  // subscriber. Only a NOT-bridged channel is a genuine drop. (A `Bus.request`
  // reply channel comes from the registry, and every registry reply derives
  // into `BRIDGED_CHANNELS`; this runtime check covers non-`Bus.request`
  // correlation emits.)
  if ((BRIDGED_CHANNELS as readonly string[]).includes(channel)) return;
  if ((RESOURCE_SCOPED_CHANNELS as readonly string[]).includes(channel)) return;
  if (unobservedReplyWarned.has(channel)) return;
  unobservedReplyWarned.add(channel);
  console.warn(
    `[bus DROP] ${channel} cid=${correlationId.slice(0, 8)} emitted with 0 subscribers and not in ` +
      `BRIDGED_CHANNELS — a correlation reply with no forwarder is dropped, so the awaiting ` +
      `client times out (no error). Bridge it by declaring its operation in BUS_OPERATIONS ` +
      `(typescript/core/src/bus-operations.ts) — or, if it is a non-reply broadcast, add it to ` +
      `BRIDGED_BROADCASTS (typescript/core/src/bridged-channels.ts) — so transports subscribe to it.`,
  );
}
