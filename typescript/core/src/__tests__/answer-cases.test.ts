/**
 * What `Bus.answer` sends for one request of an operation, held to
 * protocol/specs/src/bus/answer-cases.json: each case's frame, as its
 * transport carried it on the operation's request channel, is read as that
 * channel's (`heard`) and answered with a handler that does what the case
 * says, and what the answer sent is the case's.
 *
 * A handler fails with a `CommandError` by rejecting with it, and with an
 * error of its language's own by rejecting with an `Error`.
 */

import { describe, it, expect, vi, inject } from 'vitest';
import { EMPTY, of } from 'rxjs';
import { Bus, heard, type BusPrimitive } from '../bus';
import type { BusResult } from '../bus-request';
import type { EventMap } from '../bus-protocol';
import type { ConnectionState, Envelope } from '../types';
import { DEFAULT_CLIENT_TIMING } from '../client-timing';
import { TransportError } from '../errors';
import * as protocolData from '@xynolog/protocol-data';

const table = protocolData.busAnswerCases(inject('protocol'));

/** One frame a bus sent: its channel, its payload as the wire carries it, and its correlation id. */
type Sent = {
  channel: string;
  payload: protocolData.Json;
  correlationId?: string;
};

/**
 * A bus over a transport that keeps what it is sent, and rejects each send
 * with `refusing` when there is one.
 */
function sending(refusing?: TransportError): { wire: Bus; sent: Sent[] } {
  const sent: Sent[] = [];
  const transport: BusPrimitive = {
    emit: async (
      channel: keyof EventMap,
      payload: unknown,
      envelope?: Envelope,
    ) => {
      if (refusing !== undefined) throw refusing;
      sent.push({
        channel,
        payload: JSON.parse(JSON.stringify(payload)),
        ...(envelope?.correlationId === undefined
          ? {}
          : { correlationId: envelope.correlationId }),
      });
      return 1;
    },
    frames: () => EMPTY,
    stream: () => EMPTY,
    state$: of<ConnectionState>('open'),
    trackReply: () => () => {},
    isSubscribed: () => true,
    subscribeToResource: () => () => {},
  };
  return { wire: new Bus(transport, DEFAULT_CLIENT_TIMING), sent };
}

/** What a typed read of the operation's request channel gives for the case's frame. */
function askedIn({ operation, frame }: protocolData.BusAnswerCasesCasesItem) {
  return heard(operation, {
    // As a transport hands on what it parsed off the wire: its channel's payload, until the channel's reader holds it to its shape.
    payload: frame.payload as EventMap[typeof operation],
    ...(frame.correlationId === undefined
      ? {}
      : { correlationId: frame.correlationId }),
  });
}

/** A handler that does what the case's `handled` says it does. */
function handlerOf({ handled }: protocolData.BusAnswerCasesCasesItem) {
  return vi.fn(
    async (): Promise<
      BusResult<protocolData.BusAnswerCasesCasesItem['operation']>
    > => {
      if (handled === undefined)
        throw new Error('a request no handler is handed was handed one');
      if ('answers' in handled)
        // As a service builds its result: the operation's, as the case states it.
        return handled.answers as BusResult<
          protocolData.BusAnswerCasesCasesItem['operation']
        >;
      if ('fails' in handled) throw handled.fails;
      throw new Error(handled.raises);
    },
  );
}

describe("what a bus's answer to a request sends", () => {
  it('has cases', () => {
    expect(table.cases.length).toBeGreaterThan(0);
  });

  it.each(table.cases)('$why', async (stated) => {
    const { wire, sent } = sending();
    const handle = handlerOf(stated);

    await wire.answer(stated.operation, askedIn(stated), handle);

    expect(handle).toHaveBeenCalledTimes(stated.handled === undefined ? 0 : 1);
    expect(sent).toEqual(stated.sends === null ? [] : [stated.sends]);
  });
});

describe('what the cases cannot state', () => {
  const refusing = new TransportError('the gateway refused the emit', 'error');
  const answered = table.cases.find(
    ({ handled }) => handled !== undefined && 'answers' in handled,
  );
  const refused = table.cases.find(
    ({ handled, sends }) => handled === undefined && sends !== null,
  );
  if (answered === undefined || refused === undefined)
    throw new Error(
      'answer-cases.json holds no answered or answered refused request',
    );

  it('rejects with what the send of a result rejects with, and sends no failure for it', async () => {
    const { wire, sent } = sending(refusing);
    await expect(
      wire.answer(answered.operation, askedIn(answered), handlerOf(answered)),
    ).rejects.toBe(refusing);
    expect(sent).toEqual([]);
  });

  it("rejects with what the send of a refusal's answer rejects with", async () => {
    const { wire } = sending(refusing);
    await expect(
      wire.answer(refused.operation, askedIn(refused), handlerOf(refused)),
    ).rejects.toBe(refusing);
  });

  it('rejects with what the handler rejects with when it is neither an Error nor a CommandError, and sends nothing', async () => {
    const { wire, sent } = sending();
    const nothing = 'no failure at all';
    await expect(
      wire.answer(answered.operation, askedIn(answered), () =>
        Promise.reject(nothing),
      ),
    ).rejects.toBe(nothing);
    expect(sent).toEqual([]);
  });
});
