/**
 * What the SDK says of each channel, held to
 * protocol/specs/src/bus/registry.json: `CHANNEL_FACTS` holds what the registry
 * states of every channel, how each is delivered
 * (protocol/contract/TRANSPORT-CONTRACT.md § Delivery) and the stamps its
 * payload's schema declares; and each set of channels names those the registry
 * does, in its event map's order.
 */
import { describe, test, expect, inject } from 'vitest';
import {
  CHANNEL_FACTS,
  STORED_EVENT_COMPONENTS,
  type MayEmit,
} from '../bus-classification';
import { ENRICHED_EVENT_TYPES } from '../bus-protocol';
import { BUS_OPERATIONS, LIMITS_OPERATIONS } from '../bus-operations';
import {
  BRIDGED_BROADCASTS,
  BRIDGED_CHANNELS,
  RESOURCE_SCOPED_CHANNELS,
} from '../bridged-channels';
import { PERSISTED_EVENT_TYPES } from '../persisted-events';
import * as protocolData from '@xynolog/protocol-data';
import { SERVICE_SCHEMAS } from '../schema-texts';

const registry = protocolData.busRegistry(inject('protocol'));
const replies = registry.operations.flatMap(({ result, failure }) => [
  result,
  failure,
]);

/** What of a component's schema says which stamps a payload declares. */
interface Schema {
  readonly $ref?: string;
  readonly properties?: Readonly<Record<string, unknown>>;
  readonly allOf?: readonly Schema[];
  readonly anyOf?: readonly Schema[];
  readonly oneOf?: readonly Schema[];
}

const { definitions }: { definitions: Readonly<Record<string, Schema>> } =
  JSON.parse(SERVICE_SCHEMAS);

/** The stamps `schema` declares: its properties whose names begin `_`, and those of each schema it refers to or is composed of. */
function stampsOf(schema: Schema): string[] {
  if (schema.$ref !== undefined)
    return stampsOf(component(schema.$ref.replace('#/definitions/', '')));
  const { properties = {}, allOf = [], anyOf = [], oneOf = [] } = schema;
  const own = Object.keys(properties).filter((name) => name.startsWith('_'));
  const parts = [...allOf, ...anyOf, ...oneOf].flatMap(stampsOf);
  return [...new Set([...own, ...parts])].sort();
}

function component(name: string): Schema {
  const found = definitions[name];
  if (found === undefined) throw new Error(`${name} is no component schema`);
  return found;
}

/** Which of `lists` names `channel`; null where none does. */
const placed = (channel: string, lists: Record<string, readonly string[]>) =>
  Object.keys(lists).find((name) => lists[name]?.includes(channel)) ?? null;

/** Who the registry lets emit `channel`: whom `mayEmit` names, the role that answers for a reply no role lists, and nobody for one that never leaves a process. */
function emitterOf(channel: string): MayEmit {
  const { anyone, roles, nobody, replies: answering } = registry.mayEmit;
  if (anyone.includes(channel)) return { kind: 'anyone' };
  if (nobody.includes(channel) || registry.inProcess.channels.includes(channel))
    return { kind: 'nobody' };
  const listed = roles.find(({ channels }) => channels.includes(channel));
  if (listed === undefined) expect(replies).toContain(channel);
  return { kind: 'role', role: listed?.role ?? answering };
}

/** What the registry states of the payload of the channel `item` is of, and the component a frame of it is read as, where it is one. */
function payloadOf(item: protocolData.BusRegistryChannelsItem) {
  switch (item.shape) {
    case 'schema':
      return {
        shape: { kind: item.shape, component: item.schema },
        read: item.schema,
      };
    case 'envelope':
      return { shape: { kind: item.shape, component: item.schema } };
    case 'storedEvent': {
      const { payload, stream } = item;
      const enriched = item.enriched === true;
      return {
        shape: {
          kind: item.shape,
          payload,
          enriched,
          stream: { kind: stream.kind, namedBy: stream.namedBy ?? null },
        },
        read: STORED_EVENT_COMPONENTS[enriched ? 'enriched' : 'stored'],
      };
    }
    case 'void':
    case 'empty':
      return { shape: { kind: item.shape } };
  }
}

describe("each channel's facts", () => {
  const stated = Object.fromEntries(
    registry.channels.map((item) => {
      const { channel, validate } = item;
      const { shape, read } = payloadOf(item);
      const inProcess = registry.inProcess.channels.includes(channel);
      const { command, event } = registry.kind;
      const { everyone, scoped, declared } = registry.audience;
      const { writes, reads } = registry.effect;
      const positioned =
        item.shape === 'storedEvent' && scoped.includes(channel);
      const crossing = replies.includes(channel)
        ? 'correlated'
        : positioned
          ? 'positioned'
          : 'passing';
      return [
        channel,
        {
          shape,
          validate,
          kind: placed(channel, { command, event }),
          audience: placed(channel, { everyone, scoped, declared }),
          effect: placed(channel, { writes, reads }),
          inProcess,
          mayEmit: emitterOf(channel),
          instrument: registry.instrument.takes.includes(channel),
          delivery: inProcess ? null : crossing,
          stamps: read === undefined ? [] : stampsOf(component(read)),
        },
      ];
    }),
  );

  test('are what the registry states', () => {
    expect(CHANNEL_FACTS).toEqual(stated);
  });

  test('were read against schemas that declare who emitted a payload', () => {
    expect(
      Object.values(stated).some(({ stamps }) =>
        stamps.includes(registry.stamps.emitter),
      ),
    ).toBe(true);
  });
});

describe("each set of channels is the registry's, in its event map's order", () => {
  const { eventMap } = registry.channelOrder;
  const stored = registry.channels.flatMap((item) =>
    item.shape === 'storedEvent' ? [item] : [],
  );
  const enriched = stored.filter((item) => item.enriched === true);
  const among = (channels: readonly string[]) =>
    eventMap.filter((channel) => channels.includes(channel));

  test.each([
    [
      'BRIDGED_CHANNELS',
      BRIDGED_CHANNELS,
      [...registry.audience.everyone, ...replies],
    ],
    ['BRIDGED_BROADCASTS', BRIDGED_BROADCASTS, registry.audience.everyone],
    [
      'RESOURCE_SCOPED_CHANNELS',
      RESOURCE_SCOPED_CHANNELS,
      registry.audience.scoped,
    ],
    [
      'PERSISTED_EVENT_TYPES',
      PERSISTED_EVENT_TYPES,
      stored.map(({ channel }) => channel),
    ],
    [
      'ENRICHED_EVENT_TYPES',
      ENRICHED_EVENT_TYPES,
      enriched.map(({ channel }) => channel),
    ],
  ])('%s', (_name, named, stated) => {
    expect(stated.length).toBeGreaterThan(0);
    expect(named).toEqual(among(stated));
  });

  test("LIMITS_OPERATIONS is every operation whose reply is a service's limits", () => {
    const limits = registry.operations.filter(({ result }) => {
      const answer = registry.channels.find(
        ({ channel }) => channel === result,
      );
      return (
        answer?.shape === 'schema' && answer.schema === 'InferenceLimitsResult'
      );
    });
    expect(LIMITS_OPERATIONS).toEqual(limits.map(({ request }) => request));
    for (const request of LIMITS_OPERATIONS)
      expect(BUS_OPERATIONS).toHaveProperty([request]);
  });
});
