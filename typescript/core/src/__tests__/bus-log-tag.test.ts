/**
 * `busLogTagOf` reads back what `busLog` and `busLogLinger` write: every op,
 * with and without what a tag states beside the op and the channel. The ops
 * are the table's (service-telemetry/log-lines.json), and the LINGER line
 * ends in the table's words.
 */

import { describe, it, expect, vi, beforeEach, afterEach } from 'vitest';
import {
  BUS_OPS,
  busLog,
  busLogLinger,
  busLogTagOf,
  type PayloadBusOp,
} from '../bus-log';
import { SERVICE_TELEMETRY_LOG_LINES } from '../service-tables';

const flag = globalThis as { __XYNOLOG_BUS_LOG__?: boolean };
let saved: boolean | undefined;
let debug: ReturnType<typeof vi.spyOn>;

beforeEach(() => {
  saved = flag.__XYNOLOG_BUS_LOG__;
  flag.__XYNOLOG_BUS_LOG__ = true;
  debug = vi.spyOn(console, 'debug').mockImplementation(() => {});
});

afterEach(() => {
  if (saved === undefined) delete flag.__XYNOLOG_BUS_LOG__;
  else flag.__XYNOLOG_BUS_LOG__ = saved;
  debug.mockRestore();
});

/** The tag of the one line written. */
function written(): string {
  expect(debug).toHaveBeenCalledTimes(1);
  const [tag] = debug.mock.calls[0] ?? [];
  if (typeof tag !== 'string') throw new Error('busLog wrote no tag');
  return tag;
}

/** The ops whose line shows a payload: every one but LINGER. */
const PAYLOAD_OPS = BUS_OPS.filter((op): op is PayloadBusOp => op !== 'LINGER');

describe('busLogTagOf', () => {
  it("names the ops the table's bus log names, and no other", () => {
    expect([...BUS_OPS]).toEqual(SERVICE_TELEMETRY_LOG_LINES.bus.ops);
  });

  it.each(PAYLOAD_OPS)('reads back a bare %s line', (op) => {
    busLog(op, 'browse:resource-requested', {});
    expect(busLogTagOf(written())).toEqual({
      op,
      channel: 'browse:resource-requested',
    });
  });

  it('reads back the scope and the correlation id', () => {
    busLog('EMIT', 'mark:added', {}, 'res-1', '0123456789abcdef');
    expect(busLogTagOf(written())).toEqual({
      op: 'EMIT',
      channel: 'mark:added',
      scope: 'res-1',
      cid: '01234567',
    });
  });

  it('writes a LINGER line as its head and the words the table gives it, and reads it back', () => {
    busLogLinger('mark:added');
    const line = written();
    expect(line).toBe(
      `[bus LINGER] mark:added ${SERVICE_TELEMETRY_LOG_LINES.bus.lingerNote}`,
    );
    expect(busLogTagOf(line)).toEqual({ op: 'LINGER', channel: 'mark:added' });
  });

  it('reads nothing of a line busLog did not write', () => {
    expect(busLogTagOf('[bus WHAT] mark:added')).toBeUndefined();
    expect(busLogTagOf('a line of something else')).toBeUndefined();
  });
});
