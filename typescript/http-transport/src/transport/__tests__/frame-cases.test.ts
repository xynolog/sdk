/**
 * The stream's reader, held to protocol/specs/src/bus/frame-cases.json: the
 * table every SDK's stream reader runs.
 *
 * Each case's line is carried by a stream, and after it a frame of
 * `beckon:focus` that is read cleanly, so the stream is seen to go on past
 * it. What the transport delivers, what a typed read of the case's channel is
 * given, what the failure report is told, and what becomes of a request
 * awaiting the case's reply are each held to the case. A case that states a
 * key this runner does not hold it to fails.
 */

import { beforeEach, describe, expect, it, vi, inject } from 'vitest';
import { filter, firstValueFrom } from 'rxjs';
import {
  Bus,
  Refused,
  XynologError,
  isObject,
  resourceId,
  type EventMap,
  type Heard,
  DEFAULT_CLIENT_TIMING,
  DEFAULT_TRANSPORT_TIMING,
} from '@xynolog/core';
import { createActorStateUnit } from '../actor-state-unit';
import { mockFetch, mockSSEResponse, sseChunk } from './helpers/mock-conn';
import * as protocolData from '@xynolog/core/protocol-data';

const table = protocolData.busFrameCases(inject('protocol'));

const delivered = table.cases.filter(
  (stated): stated is protocolData.BusFrameCasesDelivered =>
    !('refused' in stated),
);
const refused = table.cases.filter(
  (
    stated,
  ): stated is
    | protocolData.BusFrameCasesFrameRefused
    | protocolData.BusFrameCasesLineRefused => 'refused' in stated,
);

/** The keys this runner holds a case to, of each kind. */
const DELIVERED_KEYS = new Set(['why', 'frame', 'read']);
const REFUSED_KEYS = new Set([
  'why',
  'frame',
  'data',
  'refused',
  'member',
  'reason',
  'told',
  'payload',
  'correlationId',
  'request',
]);

/** The channel every case told to its readers is on, but a request's and a number's no double holds, read here by type. */
const READ = 'beckon:focus';
/** The operation a request's case awaits the reply of, and the reply's channels. */
const REQUEST = 'browse:resource-requested';
const REPLIES = ['browse:resource-result', 'browse:resource-failed'] as const;
/** The channels a delivered case is read on by type: the one every case told to its readers is on, and the failures whose code is read. */
const TYPED = [READ, 'browse:resource-failed', 'gather:failed'] as const;
/** The correlation id a request's case names its request's by. */
const AWAITED = 'c-1';
/**
 * The members of a line a case states as `data`: none for a line that is no
 * JSON object. One that holds a number no double holds is read here with it
 * as an infinity, which is all this runner reads of it.
 */
function membersOf(data: string): Record<string, unknown> | undefined {
  let value: unknown;
  try {
    value = JSON.parse(data);
  } catch (error) {
    if (!(error instanceof SyntaxError)) throw error;
    return undefined;
  }
  return isObject(value) ? value : undefined;
}

/** Each channel the table's frames and lines name, once: the channels the transport subscribes to. */
const CHANNELS = [
  ...new Set(
    table.cases.flatMap((stated) => {
      const members: unknown =
        'frame' in stated ? stated.frame : membersOf(stated.data);
      const channel = isObject(members) ? members.channel : undefined;
      return typeof channel === 'string' ? [channel] : [];
    }),
  ),
];

/** The frame each case's line is followed by. */
const AFTER = { channel: READ, payload: { resourceId: 'after' } };

/** A fault in the words every SDK says one in. */
function said(
  member: string,
  reason: protocolData.BusFrameCasesFrameRefusalReason,
): string {
  if (reason === 'lacks') return `it has no \`${member}\``;
  return member === '' ? 'it is malformed' : `its \`${member}\` is malformed`;
}

function isAfter(heard: Heard<EventMap[typeof READ]>): boolean {
  return (
    !(heard instanceof Refused) &&
    heard.payload.resourceId === AFTER.payload.resourceId
  );
}

/** A transport's stream, carrying the lines it is given. */
async function carrying() {
  const sse = mockSSEResponse();
  const stream = createActorStateUnit({
    baseUrl: 'http://localhost:4000',
    token: 'tok',
    channels: CHANNELS,
    timing: DEFAULT_TRANSPORT_TIMING,
  });
  const told: { code: string; message: string }[] = [];
  stream.errors$.subscribe((error) =>
    told.push({ code: error.code, message: error.message }),
  );
  stream.start();
  await vi.waitFor(() => expect(mockFetch).toHaveBeenCalled());
  return { sse, stream, told };
}

/** The request a request's case awaits the reply of, and the correlation id it sent, which stands in for `c-1`. */
async function asking(bus: Bus) {
  mockFetch.mockResolvedValueOnce({ ok: true });
  let settled: { readonly error: unknown } | 'answered' | undefined;
  void bus.request(REQUEST, { resourceId: resourceId('res-1') }, 60_000).then(
    () => {
      settled = 'answered';
    },
    (error: unknown) => {
      settled = { error };
    },
  );
  await vi.waitFor(() => expect(mockFetch).toHaveBeenCalledTimes(2));
  const [, sent] = mockFetch.mock.calls[1] as [string, { body: string }];
  const { correlationId } = JSON.parse(sent.body) as { correlationId: string };
  return { correlationId, settled: () => settled };
}

describe('frame-cases.json', () => {
  beforeEach(() => {
    vi.useRealTimers();
    mockFetch.mockReset();
  });

  it('has a frame of each kind', () => {
    expect(delivered.length).toBeGreaterThan(0);
    expect(new Set(refused.map((stated) => stated.reason))).toEqual(
      new Set(['lacks', 'malformed']),
    );
    expect(new Set(refused.map((stated) => stated.told))).toEqual(
      new Set(['readers', 'failure-report']),
    );
    expect(
      new Set(
        refused.flatMap((stated) =>
          stated.request === undefined ? [] : [stated.request],
        ),
      ),
    ).toEqual(new Set(['fails', 'waits']));
    // A case's `read` is what the channel's typed reader reads of the payload, where that is not the payload as the frame states it.
    expect(delivered.some((stated) => stated.read !== undefined)).toBe(true);
  });

  it('states no key it does not hold a case to', () => {
    for (const stated of delivered)
      expect(
        Object.keys(stated).filter((key) => !DELIVERED_KEYS.has(key)),
        stated.why,
      ).toEqual([]);
    for (const stated of refused)
      expect(
        Object.keys(stated).filter((key) => !REFUSED_KEYS.has(key)),
        stated.why,
      ).toEqual([]);
  });

  it.each(delivered.map((stated) => [stated.why, stated] as const))(
    '%s',
    async (_why, stated) => {
      const channel = stated.frame.channel as keyof EventMap;
      const typed = TYPED.find((one) => one === channel);
      if (typed === undefined && stated.read !== undefined)
        throw new Error(
          `this runner reads ${channel} by no type, and cannot hold what is read of it`,
        );
      const { sse, stream, told } = await carrying();
      const bus = new Bus(
        {
          ...stream,
          subscribeToResource: () => () => undefined,
        },
        DEFAULT_CLIENT_TIMING,
      );
      const delivering = firstValueFrom(stream.frames(channel));
      const heard =
        typed === undefined ? undefined : firstValueFrom(bus.frames(typed));
      sse.push(sseChunk('bus-event', JSON.stringify(stated.frame)));
      const { channel: _channel, ...envelope } = stated.frame;
      expect(await delivering).toEqual(envelope);
      if (heard !== undefined) {
        expect(await heard).toEqual({
          payload:
            stated.read === undefined ? stated.frame.payload : stated.read,
          ...(stated.frame.correlationId === undefined
            ? {}
            : { correlationId: stated.frame.correlationId }),
          ...(stated.frame.scope === undefined
            ? {}
            : { scope: stated.frame.scope }),
        });
      }
      expect(told).toEqual([]);
      stream.dispose();
    },
  );

  it.each(refused.map((stated) => [stated.why, stated] as const))(
    '%s',
    async (_why, stated) => {
      const { sse, stream, told } = await carrying();
      const bus = new Bus(
        {
          ...stream,
          subscribeToResource: () => () => undefined,
        },
        DEFAULT_CLIENT_TIMING,
      );
      const request =
        stated.request === undefined ? undefined : await asking(bus);
      const sent = 'frame' in stated ? stated.frame : undefined;
      const members =
        'data' in stated
          ? membersOf(stated.data)
          : isObject(sent)
            ? sent
            : undefined;
      // The request's own correlation id, in place of the one the case names it by.
      const awaited =
        request !== undefined && members?.['correlationId'] === AWAITED;
      const line =
        'data' in stated
          ? awaited
            ? stated.data.replace(
                `"correlationId":"${AWAITED}"`,
                `"correlationId":"${request.correlationId}"`,
              )
            : stated.data
          : JSON.stringify(
              awaited
                ? { ...members, correlationId: request.correlationId }
                : sent,
            );
      const named =
        'correlationId' in stated ? stated.correlationId : undefined;
      const carried =
        named === AWAITED && request !== undefined
          ? request.correlationId
          : named;
      const channel: keyof EventMap =
        REPLIES.find((reply) => reply === members?.['channel']) ?? READ;

      const heard: Heard<EventMap[keyof EventMap]>[] = [];
      const reading = bus.frames(channel).subscribe((one) => heard.push(one));
      const after = firstValueFrom(bus.frames(READ).pipe(filter(isAfter)));
      sse.push(sseChunk('bus-event', line));
      sse.push(sseChunk('bus-event', JSON.stringify(AFTER)));
      await after;
      reading.unsubscribe();
      const before = channel === READ ? heard.slice(0, -1) : heard;

      if (stated.told === 'readers') {
        expect(members?.['channel']).toBe(channel);
        expect(before).toHaveLength(1);
        const [refusal] = before;
        expect(refusal).toBeInstanceOf(Refused);
        expect(refusal).toEqual(
          new Refused({
            channel,
            member: stated.member,
            reason: stated.reason,
            ...(stated.payload === 'as it came'
              ? { payload: members?.['payload'] }
              : {}),
            ...(carried === undefined ? {} : { correlationId: carried }),
          }),
        );
        expect(told).toEqual([]);
      } else {
        // The failure report is given no payload.
        expect(stated.payload).toBe('none');
        expect(before).toEqual([]);
        expect(told).toEqual([
          {
            code: 'error',
            message: `the stream carried what is not a frame: ${said(stated.member, stated.reason)}`,
          },
        ]);
      }

      if (request !== undefined && stated.request === 'fails') {
        await vi.waitFor(() => expect(request.settled()).not.toBeUndefined());
        const settled = request.settled();
        if (settled === undefined || settled === 'answered')
          throw new Error('the request was answered, not failed');
        expect(settled.error).toBeInstanceOf(XynologError);
        expect(settled.error).toMatchObject({
          code: 'error',
          message: `a frame on ${channel} is not that channel's: ${said(stated.member, stated.reason)}`,
        });
      }
      if (request !== undefined && stated.request === 'waits') {
        expect(request.settled()).toBeUndefined();
      }
      stream.dispose();
    },
  );
});
