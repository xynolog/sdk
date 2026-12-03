/**
 * A request `Bus.answer` hands its handler is handled in the trace it was
 * delivered in (protocol/specs/src/bus/answer-cases.json, client/types/Delivered.json
 * `trace`), with `@xynolog/observability` loaded, as a service has it: what
 * the handler does joins the asker's trace, and so does the answer it sends.
 */
import { afterAll, beforeAll, expect, it } from 'vitest';
import { EMPTY, of } from 'rxjs';
import { context } from '@opentelemetry/api';
import { AsyncLocalStorageContextManager } from '@opentelemetry/context-async-hooks';
import {
  Bus,
  DEFAULT_CLIENT_TIMING,
  type BusPrimitive,
  type ConnectionState,
  type TraceCarrier,
} from '@xynolog/core';
import { getActiveTraceparent } from '@xynolog/observability';

const ASKER: TraceCarrier = {
  traceparent: '00-0af7651916cd43dd8448eb211c80319c-b7ad6b7169203331-01',
};

beforeAll(() => {
  context.setGlobalContextManager(
    new AsyncLocalStorageContextManager().enable(),
  );
});
afterAll(() => {
  context.disable();
});

it('hands the handler its request in the trace the request was delivered in, and sends the answer in it', async () => {
  const sentIn: (TraceCarrier | undefined)[] = [];
  const transport: BusPrimitive = {
    emit: async () => {
      sentIn.push(getActiveTraceparent());
      return 1;
    },
    frames: () => EMPTY,
    stream: () => EMPTY,
    state$: of<ConnectionState>('open'),
    trackReply: () => () => {},
    isSubscribed: () => true,
    subscribeToResource: () => () => {},
  };
  const wire = new Bus(transport, DEFAULT_CLIENT_TIMING);
  let handledIn: TraceCarrier | undefined;

  await wire.answer(
    'gather:limits-requested',
    { payload: {}, correlationId: 'c-1', trace: ASKER },
    async () => {
      handledIn = getActiveTraceparent();
      return { response: { limits: [] } };
    },
  );

  expect(handledIn).toEqual(ASKER);
  expect(sentIn).toEqual([ASKER]);
});
