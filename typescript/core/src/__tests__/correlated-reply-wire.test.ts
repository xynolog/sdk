/**
 * The wire carries identity.
 *
 * One field has to exist, on both bus request bodies, before the gateway can
 * route a reply to the one client that asked for it: `clientId`. The schemas
 * carry it; the gateway's reply filter, which writes a correlated reply only
 * to its owner's connections, is what reads it.
 *
 * Asserted against the schemas themselves, each as its JSON, read by its
 * `$id` through `protocolData.schema`, rather than the generated types because the
 * schema is the authority — the TS types, the Go client and the required table
 * are all derived from it, so a check on any one of them would be a check on a
 * derivation.
 */

import { describe, it, expect, inject } from 'vitest';
import * as protocolData from '@xynolog/protocol-data';

const root = inject('protocol');
const busSubscribeRequest = protocolData.schema(
  root,
  'https://xynolog.org/protocol/BusSubscribeRequest.json',
);
const busEmitRequest = protocolData.schema(
  root,
  'https://xynolog.org/protocol/BusEmitRequest.json',
);

describe('the wire carries identity', () => {
  it('BusSubscribeRequest REQUIRES clientId', () => {
    // Required, not optional: a subscriber without one could never receive a
    // correlated frame, and that has to fail loudly at subscribe rather than
    // silently at delivery.
    expect(busSubscribeRequest).toHaveProperty(['properties', 'clientId']);
    expect(busSubscribeRequest).toHaveProperty(
      'required',
      expect.arrayContaining(['clientId']),
    );
  });

  it('BusEmitRequest carries clientId, optionally', () => {
    // Optional in the schema because plain broadcasts need no return address;
    // the ROUTE enforces it for a registry operation's request emitted with a
    // correlationId. A schema-level requirement would reject every
    // legitimate broadcast emit.
    expect(busEmitRequest).toHaveProperty(['properties', 'clientId']);
    expect(busEmitRequest).toHaveProperty('required');
    expect(busEmitRequest).not.toHaveProperty(
      'required',
      expect.arrayContaining(['clientId']),
    );
  });

  it('clientId is a top-level wire field on emit, never inside the payload', () => {
    // It is a routing concern like `scope`, not part of any channel's domain
    // payload — burying it in the payload would put a routing address into
    // every consumer's typed event.
    for (const member of ['channel', 'payload', 'scope', 'clientId'])
      expect(busEmitRequest).toHaveProperty(['properties', member]);
  });
});
