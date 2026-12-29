// Generated from protocol/specs/src/bus/registry.json (channels, payloads, operations); do not edit.
// Regenerate: make generate (codegen/lib/bus/typescript.ml)
// Go counterpart: codegen/lib/bus/go.ml → go/bus
//
// Payload schemas themselves live in the OpenAPI components; the registry
// names which one each channel carries, and every payload type here is
// derived from that. Add or change a channel THERE.

import type { EventMap, EventName } from './bus-protocol';
import type { BridgedChannel } from './bridged-channels';

/**
 * BUS_OPERATIONS — the request/reply operations registry.
 *
 * Each entry declares ONE operation as a triple, so its three facts are
 * stated together rather than maintained independently across call sites:
 *   - the request channel (the key),
 *   - the `result` channel (success reply),
 *   - and the `failure` channel.
 *
 * Each reply is a `BridgedChannel`: a full client is always subscribed to it, so
 * "a reply channel no client hears" is not representable.
 */
export interface BusOperationSpec {
  result: BridgedChannel;
  failure: BridgedChannel;
}

export const BUS_OPERATIONS = {
  // ── BIND ────────────────────────────────────────────────────────
  'bind:update-body': {
    result: 'bind:body-updated',
    failure: 'bind:body-update-failed',
  },

  // ── BROWSE (reads) ──────────────────────────────────────────────
  'browse:resource-requested': {
    result: 'browse:resource-result',
    failure: 'browse:resource-failed',
  },
  'browse:resources-requested': {
    result: 'browse:resources-result',
    failure: 'browse:resources-failed',
  },
  'browse:annotation-requested': {
    result: 'browse:annotation-result',
    failure: 'browse:annotation-failed',
  },
  'browse:annotation-history-requested': {
    result: 'browse:annotation-history-result',
    failure: 'browse:annotation-history-failed',
  },
  'browse:events-requested': {
    result: 'browse:events-result',
    failure: 'browse:events-failed',
  },
  'browse:entity-types-requested': {
    result: 'browse:entity-types-result',
    failure: 'browse:entity-types-failed',
  },
  'browse:tag-schemas-requested': {
    result: 'browse:tag-schemas-result',
    failure: 'browse:tag-schemas-failed',
  },
  'browse:engines-requested': {
    result: 'browse:engines-result',
    failure: 'browse:engines-failed',
  },
  'browse:profiles-requested': {
    result: 'browse:profiles-result',
    failure: 'browse:profiles-failed',
  },
  'browse:kb-requested': {
    result: 'browse:kb-result',
    failure: 'browse:kb-failed',
  },
  'browse:directory-requested': {
    result: 'browse:directory-result',
    failure: 'browse:directory-failed',
  },
  'browse:conversations-requested': {
    result: 'browse:conversations-result',
    failure: 'browse:conversations-failed',
  },

  // ── FRAME (KB schema writes) ────────────────────────────────────
  'frame:add-entity-type': {
    result: 'frame:entity-type-add-ok',
    failure: 'frame:entity-type-add-failed',
  },
  'frame:add-tag-schema': {
    result: 'frame:tag-schema-add-ok',
    failure: 'frame:tag-schema-add-failed',
  },

  // ── GATHER ──────────────────────────────────────────────────────
  'gather:requested': { result: 'gather:complete', failure: 'gather:failed' },
  'gather:resource-requested': {
    result: 'gather:resource-complete',
    failure: 'gather:resource-failed',
  },
  // dormant — handler registered, no client caller (annotation summary)
  'gather:summary-requested': {
    result: 'gather:summary-result',
    failure: 'gather:summary-failed',
  },
  'gather:referenced-by-requested': {
    result: 'gather:referenced-by-result',
    failure: 'gather:referenced-by-failed',
  },
  'gather:limits-requested': {
    result: 'gather:limits-result',
    failure: 'gather:limits-failed',
  },

  // ── JOB ─────────────────────────────────────────────────────────
  'job:create': { result: 'job:created', failure: 'job:create-failed' },
  'job:ask': { result: 'job:ask-ok', failure: 'job:ask-failed' },
  'job:status-requested': {
    result: 'job:status-result',
    failure: 'job:status-failed',
  },
  'job:list-requested': {
    result: 'job:list-result',
    failure: 'job:list-failed',
  },
  'job:take': { result: 'job:take-ok', failure: 'job:take-failed' },
  'job:claim': { result: 'job:claimed', failure: 'job:claim-failed' },
  'job:settle': { result: 'job:settle-ok', failure: 'job:settle-failed' },
  'job:cancel-requested': {
    result: 'job:cancel-ok',
    failure: 'job:cancel-failed',
  },
  'job:register-workers': {
    result: 'job:register-workers-ok',
    failure: 'job:register-workers-failed',
  },
  'job:workers-requested': {
    result: 'job:workers-result',
    failure: 'job:workers-failed',
  },
  'job:append': { result: 'job:append-ok', failure: 'job:append-failed' },

  // ── CONVERSATIONS ───────────────────────────────────────────────
  'conversation:start-run': {
    result: 'conversation:start-run-ok',
    failure: 'conversation:start-run-failed',
  },
  'conversation:call-tools': {
    result: 'conversation:call-tools-ok',
    failure: 'conversation:call-tools-failed',
  },
  'conversation:return-tool': {
    result: 'conversation:return-tool-ok',
    failure: 'conversation:return-tool-failed',
  },
  'conversation:end-run': {
    result: 'conversation:end-run-ok',
    failure: 'conversation:end-run-failed',
  },

  // ── MARK ────────────────────────────────────────────────────────
  'mark:create-request': {
    result: 'mark:create-ok',
    failure: 'mark:create-failed',
  },
  'mark:commit': { result: 'mark:commit-ok', failure: 'mark:commit-failed' },
  'mark:delete': { result: 'mark:delete-ok', failure: 'mark:delete-failed' },
  'mark:archive': { result: 'mark:archive-ok', failure: 'mark:archive-failed' },
  'mark:unarchive': {
    result: 'mark:unarchive-ok',
    failure: 'mark:unarchive-failed',
  },
  'mark:update-entity-types': {
    result: 'mark:update-entity-types-ok',
    failure: 'mark:update-entity-types-failed',
  },
  'mark:name-conversation': {
    result: 'mark:name-conversation-ok',
    failure: 'mark:name-conversation-failed',
  },

  // ── MATCH ───────────────────────────────────────────────────────
  // take-1 dressed as an Observable in the SDK
  'match:search-requested': {
    result: 'match:search-results',
    failure: 'match:search-failed',
  },
  'match:resources-requested': {
    result: 'match:resources-result',
    failure: 'match:resources-failed',
  },
  'match:limits-requested': {
    result: 'match:limits-result',
    failure: 'match:limits-failed',
  },

  // ── WEAVE ───────────────────────────────────────────────────────
  // Graph-projection rebuild, served by the Weaver
  'weave:rebuild': {
    result: 'weave:rebuild-ok',
    failure: 'weave:rebuild-failed',
  },

  // ── YIELD ───────────────────────────────────────────────────────
  // clients refresh on the persisted `yield:created`, never on the -ok reply
  'yield:create': { result: 'yield:create-ok', failure: 'yield:create-failed' },
  'yield:clone-persist': {
    result: 'yield:clone-persist-ok',
    failure: 'yield:clone-persist-failed',
  },
  // dormant — handler in stower exists, no request emitter
  'yield:update': { result: 'yield:update-ok', failure: 'yield:update-failed' },
  'yield:clone-create': {
    result: 'yield:clone-created',
    failure: 'yield:clone-create-failed',
  },
  'yield:clone-resource-requested': {
    result: 'yield:clone-resource-result',
    failure: 'yield:clone-resource-failed',
  },
  'yield:clone-token-requested': {
    result: 'yield:clone-token-generated',
    failure: 'yield:clone-token-failed',
  },
  'yield:add-turn': {
    result: 'yield:add-turn-ok',
    failure: 'yield:add-turn-failed',
  },
} as const satisfies Partial<Record<EventName, BusOperationSpec>>;

/** The request-channel key of a registered operation — what `Bus.request` takes. */
export type BusOperationKey = keyof typeof BUS_OPERATIONS;

/**
 * REPLY_NAMES — what each operation's reply states beside its `response`.
 *
 * A reply names what it answers for by stating a property of its request
 * again: the annotation or the resource a context was gathered for, the
 * reference a search was for. Whoever answers takes each from the request.
 * Most replies name nothing.
 *
 * Each list is what the reply's component schema requires, without
 * `response`. The generator refuses a name the request's schema does not
 * state, and the `satisfies` below holds each to the TypeScript types of both
 * payloads.
 */
export const REPLY_NAMES = {
  'bind:update-body': [],
  'browse:resource-requested': [],
  'browse:resources-requested': [],
  'browse:annotation-requested': [],
  'browse:annotation-history-requested': [],
  'browse:events-requested': [],
  'browse:entity-types-requested': [],
  'browse:tag-schemas-requested': [],
  'browse:engines-requested': [],
  'browse:profiles-requested': [],
  'browse:kb-requested': [],
  'browse:directory-requested': [],
  'browse:conversations-requested': [],
  'frame:add-entity-type': [],
  'frame:add-tag-schema': [],
  'gather:requested': ['annotationId'],
  'gather:resource-requested': ['resourceId'],
  'gather:summary-requested': [],
  'gather:referenced-by-requested': [],
  'gather:limits-requested': [],
  'job:create': [],
  'job:ask': [],
  'job:status-requested': [],
  'job:list-requested': [],
  'job:take': [],
  'job:claim': [],
  'job:settle': [],
  'job:cancel-requested': [],
  'job:register-workers': [],
  'job:workers-requested': [],
  'job:append': [],
  'conversation:start-run': [],
  'conversation:call-tools': [],
  'conversation:return-tool': [],
  'conversation:end-run': [],
  'mark:create-request': [],
  'mark:commit': [],
  'mark:delete': [],
  'mark:archive': [],
  'mark:unarchive': [],
  'mark:update-entity-types': [],
  'mark:name-conversation': [],
  'match:search-requested': ['referenceId'],
  'match:resources-requested': [],
  'match:limits-requested': [],
  'weave:rebuild': [],
  'yield:create': [],
  'yield:clone-persist': [],
  'yield:update': [],
  'yield:clone-create': [],
  'yield:clone-resource-requested': [],
  'yield:clone-token-requested': [],
  'yield:add-turn': [],
} as const satisfies {
  readonly [Op in BusOperationKey]: readonly (keyof EventMap[Op] &
    keyof EventMap[(typeof BUS_OPERATIONS)[Op]['result'] & EventName])[];
};

/**
 * FAILURE_NAMES — what each operation's failure states again from its request,
 * beside the error.
 *
 * A failure names what failed by stating a member of its request again: the
 * directory a read was for, the reference a search was for. Whoever answers
 * (`Bus.answer`) takes each from the request, or from the payload of a request
 * it refused. Most failures name nothing.
 *
 * Each list is what the failure's component schema requires beyond
 * CommandError's. The generator refuses a name the request's schema does not
 * require, and the `satisfies` below holds each to the TypeScript types of both
 * payloads.
 */
export const FAILURE_NAMES = {
  'bind:update-body': [],
  'browse:resource-requested': [],
  'browse:resources-requested': [],
  'browse:annotation-requested': [],
  'browse:annotation-history-requested': [],
  'browse:events-requested': [],
  'browse:entity-types-requested': [],
  'browse:tag-schemas-requested': [],
  'browse:engines-requested': [],
  'browse:profiles-requested': [],
  'browse:kb-requested': [],
  'browse:directory-requested': ['path'],
  'browse:conversations-requested': [],
  'frame:add-entity-type': [],
  'frame:add-tag-schema': [],
  'gather:requested': ['annotationId'],
  'gather:resource-requested': ['resourceId'],
  'gather:summary-requested': [],
  'gather:referenced-by-requested': [],
  'gather:limits-requested': [],
  'job:create': [],
  'job:ask': [],
  'job:status-requested': [],
  'job:list-requested': [],
  'job:take': [],
  'job:claim': [],
  'job:settle': [],
  'job:cancel-requested': [],
  'job:register-workers': [],
  'job:workers-requested': [],
  'job:append': [],
  'conversation:start-run': [],
  'conversation:call-tools': [],
  'conversation:return-tool': [],
  'conversation:end-run': [],
  'mark:create-request': [],
  'mark:commit': [],
  'mark:delete': [],
  'mark:archive': [],
  'mark:unarchive': [],
  'mark:update-entity-types': [],
  'mark:name-conversation': [],
  'match:search-requested': ['referenceId'],
  'match:resources-requested': [],
  'match:limits-requested': [],
  'weave:rebuild': [],
  'yield:create': [],
  'yield:clone-persist': [],
  'yield:update': [],
  'yield:clone-create': [],
  'yield:clone-resource-requested': [],
  'yield:clone-token-requested': [],
  'yield:add-turn': [],
} as const satisfies {
  readonly [Op in BusOperationKey]: readonly (keyof EventMap[Op] &
    keyof EventMap[(typeof BUS_OPERATIONS)[Op]['failure'] & EventName])[];
};

/**
 * The operations that report the limits of the models a service holds
 * credentials for.
 */
export const LIMITS_OPERATIONS = [
  'gather:limits-requested',
  'match:limits-requested',
] as const satisfies readonly BusOperationKey[];

export type LimitsOperation = (typeof LIMITS_OPERATIONS)[number];
