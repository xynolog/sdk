/**
 * A line `busLog` writes is the table's (service-telemetry/log-lines.json
 * `bus`): its head, then each of its parts the frame has, in its order and
 * with its `characters`, then the payload; and `busLogTagOf` reads back what
 * `busLog` and `busLogLinger` write. Every expectation is built from the
 * table.
 */

import { describe, it, expect, vi, beforeEach, afterEach } from 'vitest';
import {
  busLog,
  busLogLinger,
  busLogTagOf,
  type BusLogTag,
  type PayloadBusOp,
} from '../bus-log';
import { BUS_PARTS, type BusPart } from '../bus-log-line';
import { SERVICE_TELEMETRY_LOG_LINES } from '../service-tables';
import type { ServiceTelemetryLogLinesBusOpsItem } from '../types';

const BUS = SERVICE_TELEMETRY_LOG_LINES.bus;

const flag = globalThis as { __XYNOLOG_BUS_LOG__?: boolean };
let saved: boolean | undefined;
let stderr: ReturnType<typeof vi.spyOn>;

beforeEach(() => {
  saved = flag.__XYNOLOG_BUS_LOG__;
  flag.__XYNOLOG_BUS_LOG__ = true;
  stderr = vi.spyOn(console, 'error').mockImplementation(() => {});
});

afterEach(() => {
  if (saved === undefined) delete flag.__XYNOLOG_BUS_LOG__;
  else flag.__XYNOLOG_BUS_LOG__ = saved;
  stderr.mockRestore();
});

/** What the one line written says: its tag, and the payload beside it. */
function writtenLine(): { tag: string; payload: unknown } {
  expect(stderr).toHaveBeenCalledTimes(1);
  const [tag, payload] = stderr.mock.calls[0] ?? [];
  if (typeof tag !== 'string') throw new Error('busLog wrote no tag');
  return { tag, payload };
}

/** The tag of the one line written. */
const written = (): string => writtenLine().tag;

/** The ops whose line shows a payload: every one but LINGER. */
const PAYLOAD_OPS = BUS.ops.filter((op): op is PayloadBusOp => op !== 'LINGER');

/** The table's head of a line naming `op`. */
const headOf = (op: string, channel: string): string =>
  BUS.line.split('{op}').join(op).split('{channel}').join(channel);

/** The table's row for `part`: the generated parts are the table's, in its order. */
function rowOf(part: BusPart): (typeof BUS.parts)[number] {
  const row = BUS.parts[BUS_PARTS.indexOf(part)];
  if (row === undefined) throw new Error(`the table has no ${part}`);
  return row;
}

/** As much of `value` as the table shows of `part`. */
const shown = (part: BusPart, value: string): string =>
  value.slice(0, rowOf(part).characters);

/** The table's line for these values: its head, then each part with one. */
const lineOf = (
  op: ServiceTelemetryLogLinesBusOpsItem,
  channel: string,
  values: Record<BusPart, string | undefined>,
): string =>
  headOf(op, channel) +
  BUS_PARTS.map((part) => {
    const value = values[part];
    if (value === undefined || value === '') return '';
    return rowOf(part).text.split(`{${part}}`).join(shown(part, value));
  }).join('');

const CHANNEL = 'mark:added';
const SCOPE = 'resource-0123456789abcdef';
const CID = '0123456789abcdef0123456789';
const TRACE = '4bf92f3577b34da6a3ce929d0e0e4736';

/** Writes one line with these values, the trace as the one it travels in. */
function write(
  op: PayloadBusOp,
  values: Record<BusPart, string | undefined>,
): void {
  const { traceId } = values;
  busLog(
    op,
    CHANNEL,
    { n: 1 },
    values.scope,
    values.correlationId,
    traceId === undefined
      ? undefined
      : { traceparent: `00-${traceId}-b7ad6b7169203331-01` },
  );
}

describe('busLog', () => {
  it("writes the table's head, its parts in its order with their characters, and the payload", () => {
    const values = { scope: SCOPE, correlationId: CID, traceId: TRACE };
    write('EMIT', values);
    const { tag, payload } = writtenLine();
    expect(tag).toBe(lineOf('EMIT', CHANNEL, values));
    expect(payload).toEqual({ n: 1 });
  });

  it.each<{ name: string; values: Record<BusPart, string | undefined> }>([
    {
      name: 'no scope',
      values: { scope: undefined, correlationId: CID, traceId: TRACE },
    },
    {
      name: 'an empty scope',
      values: { scope: '', correlationId: CID, traceId: TRACE },
    },
    {
      name: 'no correlation id',
      values: { scope: SCOPE, correlationId: undefined, traceId: TRACE },
    },
    {
      name: 'an empty correlation id',
      values: { scope: SCOPE, correlationId: '', traceId: undefined },
    },
    {
      name: 'no trace',
      values: { scope: SCOPE, correlationId: CID, traceId: undefined },
    },
    {
      name: 'an empty trace',
      values: { scope: SCOPE, correlationId: CID, traceId: '' },
    },
    {
      name: 'a trace alone',
      values: { scope: undefined, correlationId: undefined, traceId: TRACE },
    },
  ])('leaves out a part with no value: $name', ({ values }) => {
    write('RECV', values);
    expect(written()).toBe(lineOf('RECV', CHANNEL, values));
  });

  it('writes a value as it is, whatever it holds', () => {
    const values = { scope: '$&$1', correlationId: undefined, traceId: TRACE };
    write('SSE', values);
    expect(written()).toBe(lineOf('SSE', CHANNEL, values));
  });
});

describe('busLogTagOf', () => {
  it.each(PAYLOAD_OPS)('reads back a bare %s line', (op) => {
    busLog(op, 'browse:resource-requested', {});
    expect(busLogTagOf(written())).toEqual({
      op,
      channel: 'browse:resource-requested',
    });
  });

  it.each<{ values: Record<BusPart, string | undefined>; tag: BusLogTag }>([
    {
      values: { scope: SCOPE, correlationId: CID, traceId: TRACE },
      tag: {
        op: 'EMIT',
        channel: CHANNEL,
        scope: SCOPE,
        cid: shown('correlationId', CID),
        trace: shown('traceId', TRACE),
      },
    },
    {
      values: { scope: undefined, correlationId: CID, traceId: undefined },
      tag: { op: 'EMIT', channel: CHANNEL, cid: shown('correlationId', CID) },
    },
    {
      values: { scope: SCOPE, correlationId: undefined, traceId: TRACE },
      tag: {
        op: 'EMIT',
        channel: CHANNEL,
        scope: SCOPE,
        trace: shown('traceId', TRACE),
      },
    },
    {
      values: { scope: undefined, correlationId: undefined, traceId: TRACE },
      tag: { op: 'EMIT', channel: CHANNEL, trace: shown('traceId', TRACE) },
    },
  ])('reads back each part a line shows: $tag', ({ values, tag }) => {
    write('EMIT', values);
    expect(busLogTagOf(written())).toEqual(tag);
  });

  it('writes a LINGER line as its head and the words the table gives it, and reads it back', () => {
    busLogLinger(CHANNEL);
    const line = written();
    expect(line).toBe(`${headOf('LINGER', CHANNEL)} ${BUS.lingerNote}`);
    expect(busLogTagOf(line)).toEqual({ op: 'LINGER', channel: CHANNEL });
  });

  it('reads nothing of a line busLog did not write', () => {
    expect(busLogTagOf(headOf('WHAT', CHANNEL))).toBeUndefined();
    expect(busLogTagOf('a line of something else')).toBeUndefined();
  });
});
