// Generated from protocol/specs/src/bus/registry.json (channels, payloads, operations); do not edit.
// Regenerate: make generate (codegen/lib/bus/typescript.ml)
// Go counterpart: codegen/lib/bus/go.ml → go/bus
//
// Payload schemas themselves live in the OpenAPI components; the registry
// names which one each channel carries, and every payload type here is
// derived from that. Add or change a channel THERE.

import type { EventName } from './bus-protocol';

/**
 * What a full client's transport delivers into its bus through `bridgeInto`:
 * every operation's result and failure, and every broadcast. Every `ITransport`
 * is given the same set, over SSE or in process. It is what a client hears, not
 * what it may emit. The channels a resource's scope carries are apart from it:
 * a transport joins those by `subscribeToResource`.
 */
export const BRIDGED_CHANNELS = [
  'yield:created',
  'yield:cloned',
  'yield:updated',
  'yield:moved',
  'yield:turn-added',
  'yield:create-ok',
  'yield:create-failed',
  'yield:clone-persist-ok',
  'yield:clone-persist-failed',
  'yield:update-ok',
  'yield:update-failed',
  'yield:clone-token-generated',
  'yield:clone-token-failed',
  'yield:clone-resource-result',
  'yield:clone-resource-failed',
  'yield:clone-created',
  'yield:clone-create-failed',
  'yield:add-turn-ok',
  'yield:add-turn-failed',
  'mark:conversation-named',
  'mark:create-ok',
  'mark:create-failed',
  'mark:commit-ok',
  'mark:commit-failed',
  'mark:delete-ok',
  'mark:delete-failed',
  'mark:archive-ok',
  'mark:archive-failed',
  'mark:unarchive-ok',
  'mark:unarchive-failed',
  'mark:update-entity-types-ok',
  'mark:update-entity-types-failed',
  'mark:name-conversation-ok',
  'mark:name-conversation-failed',
  'frame:entity-type-added',
  'frame:tag-schema-added',
  'frame:entity-type-add-ok',
  'frame:entity-type-add-failed',
  'frame:tag-schema-add-ok',
  'frame:tag-schema-add-failed',
  'bind:body-updated',
  'bind:body-update-failed',
  'match:search-results',
  'match:search-failed',
  'match:resources-result',
  'match:resources-failed',
  'match:limits-result',
  'match:limits-failed',
  'gather:complete',
  'gather:failed',
  'gather:resource-complete',
  'gather:resource-failed',
  'gather:summary-result',
  'gather:summary-failed',
  'gather:referenced-by-result',
  'gather:referenced-by-failed',
  'gather:limits-result',
  'gather:limits-failed',
  'browse:resource-result',
  'browse:resource-failed',
  'browse:resources-result',
  'browse:resources-failed',
  'browse:annotation-result',
  'browse:annotation-failed',
  'browse:events-result',
  'browse:events-failed',
  'browse:annotation-history-result',
  'browse:annotation-history-failed',
  'browse:entity-types-result',
  'browse:entity-types-failed',
  'browse:tag-schemas-result',
  'browse:tag-schemas-failed',
  'browse:engines-result',
  'browse:engines-failed',
  'browse:profiles-result',
  'browse:profiles-failed',
  'browse:kb-result',
  'browse:kb-failed',
  'browse:directory-result',
  'browse:directory-failed',
  'browse:conversations-result',
  'browse:conversations-failed',
  'browse:click',
  'browse:resource-open',
  'browse:resource-viewed',
  'beckon:focus',
  'beckon:sparkle',
  'job:append-ok',
  'job:append-failed',
  'job:announce',
  'job:status-result',
  'job:status-failed',
  'job:list-result',
  'job:list-failed',
  'job:created',
  'job:create-failed',
  'job:ask-ok',
  'job:ask-failed',
  'job:take-ok',
  'job:take-failed',
  'job:claimed',
  'job:claim-failed',
  'job:settle-ok',
  'job:settle-failed',
  'job:cancel-ok',
  'job:cancel-failed',
  'job:register-workers-ok',
  'job:register-workers-failed',
  'job:workers-result',
  'job:workers-failed',
  'conversation:run-started',
  'conversation:run-ended',
  'conversation:start-run-ok',
  'conversation:start-run-failed',
  'conversation:call-tools-ok',
  'conversation:call-tools-failed',
  'conversation:return-tool-ok',
  'conversation:return-tool-failed',
  'conversation:end-run-ok',
  'conversation:end-run-failed',
  'smelt:settled',
  'weave:rebuild-ok',
  'weave:rebuild-failed',
  'bus:resume-gap',
  'session:joined',
  'session:left',
] as const satisfies readonly EventName[];

/** A channel every full client's transport subscribes to. */
export type BridgedChannel = (typeof BRIDGED_CHANNELS)[number];

/**
 * WHO receives a wire-crossing channel — independent of `kind` and of
 * `recorded`. An OPERATION's channels are absent: a request reaches the one
 * service that answers it, and a reply is correlated-addressed to its owner.
 *
 * - everyone — every full client subscribes, with every operation's reply
 *   channels (derives BRIDGED_CHANNELS)
 * - scoped — delivered to clients that joined the frame's RESOURCE scope
 *   (derives RESOURCE_SCOPED_CHANNELS)
 * - declared — only clients whose manifest names it: workers, sidecars, and the
 *   gateway's own handlers
 */
export const BRIDGED_BROADCASTS = [
  'yield:created',
  'yield:cloned',
  'yield:updated',
  'yield:moved',
  'yield:turn-added',
  'mark:conversation-named',
  'frame:entity-type-added',
  'frame:tag-schema-added',
  'browse:click',
  'browse:resource-open',
  'browse:resource-viewed',
  'beckon:focus',
  'beckon:sparkle',
  'job:announce',
  'conversation:run-started',
  'conversation:run-ended',
  'smelt:settled',
  'bus:resume-gap',
  'session:joined',
  'session:left',
] as const satisfies readonly EventName[];

/**
 * The channels a client receives per RESOURCE SCOPE rather than globally —
 * what `subscribeToResource` joins. `audience: scoped` in the registry.
 */
export const RESOURCE_SCOPED_CHANNELS = [
  'yield:representation-added',
  'yield:representation-removed',
  'mark:added',
  'mark:removed',
  'mark:body-updated',
  'mark:entity-tag-added',
  'mark:entity-tag-removed',
  'mark:archived',
  'mark:unarchived',
  'job:assigned',
  'job:cancel-accepted',
  'job:released',
  'job:completed',
  'job:failed',
  'job:cancelled',
] as const satisfies readonly EventName[];

/** A channel a resource's scope carries. A read of one names its resource. */
export type ResourceScopedChannel = (typeof RESOURCE_SCOPED_CHANNELS)[number];

/** A channel of no resource's scope: every other channel. */
export type UnscopedChannel = Exclude<EventName, ResourceScopedChannel>;
