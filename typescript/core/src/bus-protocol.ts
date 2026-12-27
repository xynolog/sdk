// Generated from protocol/specs/src/bus/registry.json (channels, payloads, operations); do not edit.
// Regenerate: make generate (codegen/lib/bus/typescript.ml)
// Go counterpart: codegen/lib/bus/go.ml → go/bus
//
// Payload schemas themselves live in the OpenAPI components; the registry
// names which one each channel carries, and every payload type here is
// derived from that. Add or change a channel THERE.

/**
 * Bus Protocol
 *
 * The complete EventMap for the RxJS EventBus. Every channel name and
 * its payload type is defined here — domain events, commands, reads,
 * results, SSE stream payloads, and UI events. What TypeScript
 * narrows in a payload is bus-refinements.ts's.
 *
 * Organized by flow (verb), then by category within each flow.
 */

import type { components } from './types';
import type { EnrichedEvent, StoredEvent } from './event-base';
import type { EventOfType, PersistedEventType } from './persisted-events';
import type { ChannelRefinements } from './bus-refinements';

/** Each channel's payload as the registry states it. */
export type StatedEventMap = {
  // ========================================================================
  // YIELD FLOW — resource creation, update, move, clone
  // ========================================================================

  // Domain events (branded — system of record)
  'yield:created': StoredEvent<EventOfType<'yield:created'>>;
  'yield:cloned': StoredEvent<EventOfType<'yield:cloned'>>;
  'yield:updated': StoredEvent<EventOfType<'yield:updated'>>;
  'yield:moved': StoredEvent<EventOfType<'yield:moved'>>;
  'yield:representation-added': StoredEvent<
    EventOfType<'yield:representation-added'>
  >;
  'yield:representation-removed': StoredEvent<
    EventOfType<'yield:representation-removed'>
  >;
  'yield:turn-added': StoredEvent<EventOfType<'yield:turn-added'>>;

  // Generation lifecycle flows through the unified job:* family (job:start,
  // job:report-progress, job:complete, job:fail).

  // Commands
  'yield:create': components['schemas']['YieldCreateCommand'];
  'yield:clone-persist': components['schemas']['YieldClonePersistCommand'];
  'yield:update': components['schemas']['YieldUpdateCommand'];
  'yield:clone': void;
  'yield:clone-token-requested': components['schemas']['YieldCloneTokenRequest'];
  'yield:clone-resource-requested': components['schemas']['YieldCloneResourceRequest'];
  'yield:clone-create': components['schemas']['YieldCloneCreateCommand'];

  // Command results
  'yield:create-ok': components['schemas']['YieldCreateOk'];
  'yield:create-failed': components['schemas']['CommandError'];
  'yield:clone-persist-ok': components['schemas']['YieldClonePersistOk'];
  'yield:clone-persist-failed': components['schemas']['CommandError'];
  'yield:update-ok': components['schemas']['YieldUpdateOk'];
  'yield:update-failed': components['schemas']['CommandError'];
  'yield:clone-token-generated': {
    response: components['schemas']['CloneResourceWithTokenResponse'];
  };
  'yield:clone-token-failed': components['schemas']['CommandError'];
  'yield:clone-resource-result': {
    response: components['schemas']['GetResourceByTokenResponse'];
  };
  'yield:clone-resource-failed': components['schemas']['CommandError'];
  'yield:clone-created': components['schemas']['YieldCloneCreated'];
  'yield:clone-create-failed': components['schemas']['CommandError'];
  // A turn whose message is a resource already there. One whose message is not
  // there yet is uploaded with it, over HTTP.
  'yield:add-turn': components['schemas']['YieldAddTurnCommand'];
  'yield:add-turn-ok': Record<string, never>;
  'yield:add-turn-failed': components['schemas']['CommandError'];

  // ========================================================================
  // MARK FLOW — annotation CRUD, delegated annotation, resource lifecycle
  // ========================================================================

  // Domain events (branded — system of record)
  'mark:added': EnrichedEvent<EventOfType<'mark:added'>>;
  'mark:removed': StoredEvent<EventOfType<'mark:removed'>>;
  'mark:body-updated': EnrichedEvent<EventOfType<'mark:body-updated'>>;
  'mark:entity-tag-added': StoredEvent<EventOfType<'mark:entity-tag-added'>>;
  'mark:entity-tag-removed': StoredEvent<
    EventOfType<'mark:entity-tag-removed'>
  >;
  'mark:archived': StoredEvent<EventOfType<'mark:archived'>>;
  'mark:unarchived': StoredEvent<EventOfType<'mark:unarchived'>>;
  'mark:conversation-named': StoredEvent<
    EventOfType<'mark:conversation-named'>
  >;

  // Annotation-job lifecycle flows through the unified job:* family (job:start,
  // job:report-progress, job:complete, job:fail). UI consumers filter by
  // jobType.

  // Commands
  'mark:create-request': components['schemas']['MarkCreateRequest'];
  'mark:delete': components['schemas']['MarkDeleteCommand'];
  'mark:update-body': components['schemas']['MarkUpdateBodyCommand'];
  'mark:archive': components['schemas']['MarkArchiveCommand'];
  'mark:unarchive': components['schemas']['MarkUnarchiveCommand'];
  'mark:update-entity-types': components['schemas']['MarkUpdateEntityTypesCommand'];

  // Command results
  'mark:create-ok': components['schemas']['MarkCreateOk'];
  'mark:create-failed': components['schemas']['CommandError'];

  /**
   * Persist a detection unit's annotations as ONE acknowledged batch. Answered
   * only after every annotation is in the event log, so a worker can gate unit
   * completion on durability instead of on emission — which is what makes an
   * Archivist outage a delay rather than silent data loss.
   */
  'mark:commit': components['schemas']['MarkCommitCommand'];
  'mark:commit-ok': components['schemas']['MarkCommitOk'];
  'mark:commit-failed': components['schemas']['CommandError'];
  'mark:delete-ok': components['schemas']['MarkDeleteOk'];
  'mark:delete-failed': components['schemas']['CommandError'];
  // archive/unarchive confirmed-write replies (bridged) — correlation-keyed
  // acks the SDK's Bus.request awaits. Failure routes the real outcome back; a
  // fire-and-forget command would fail in silence.
  'mark:archive-ok': Record<string, never>;
  'mark:archive-failed': components['schemas']['CommandError'];
  'mark:unarchive-ok': Record<string, never>;
  'mark:unarchive-failed': components['schemas']['CommandError'];
  // update-entity-types confirmed-write reply (bridged) — correlation-keyed ack
  // the SDK's Bus.request awaits; failure routes the real outcome back, where a
  // fire-and-forget command would fail in silence.
  'mark:update-entity-types-ok': Record<string, never>;
  'mark:update-entity-types-failed': components['schemas']['CommandError'];
  'mark:name-conversation': components['schemas']['MarkNameConversationCommand'];
  'mark:name-conversation-ok': Record<string, never>;
  'mark:name-conversation-failed': components['schemas']['CommandError'];
  'mark:body-update-failed': components['schemas']['CommandError'];

  // UI events
  'mark:requested': components['schemas']['MarkRequestedEvent'];
  'mark:submit': components['schemas']['MarkSubmitEvent'];
  // Client-local: a delegated job went silent past its deadline (no progress,
  // no completion, no job:fail). Emitted by mark-state-unit so the
  // outcome-notification layer can tell the user; a real job failure arrives as
  // job:fail instead and never produces this.
  'mark:delegate-timeout': components['schemas']['MarkDelegateTimeoutEvent'];
  // Client-local UI notifications for annotation command failures, emitted by
  // the awaiting catch (mark-state-unit), which inherently knows whose command
  // failed on which resource. Distinct from the `mark:create-failed` /
  // `mark:delete-failed` wire replies above: those are Bus.request correlation
  // plumbing (CommandError, matched by correlationId, delivered to the
  // requesting client) and are NOT for UI consumption — subscribing to them raw
  // toasts the requester twice.
  'mark:create-error': components['schemas']['ResourceErrorEvent'];
  'mark:delete-error': components['schemas']['ResourceErrorEvent'];
  // Same pattern for bind body updates initiated by callers that cannot toast
  // directly (e.g. ReferenceEntry's unlink); awaiting callers with their own
  // toast surface (the reference wizard) surface failures themselves instead.
  'bind:body-error': components['schemas']['ResourceErrorEvent'];

  // ========================================================================
  // FRAME FLOW — schema-layer vocabulary (entity types, tag schemas). The
  // eighth flow.
  // ========================================================================

  // Domain events (branded — system of record), in the vocabulary's stream: no
  // resourceId.
  'frame:entity-type-added': StoredEvent<
    EventOfType<'frame:entity-type-added'>
  >;
  'frame:tag-schema-added': StoredEvent<EventOfType<'frame:tag-schema-added'>>;

  // Commands
  'frame:add-entity-type': components['schemas']['FrameAddEntityTypeCommand'];
  'frame:add-tag-schema': components['schemas']['FrameAddTagSchemaCommand'];

  // Command results: each says whether the vocabulary changed. A
  // `frame:*-added` event is recorded and published only when it did.
  'frame:entity-type-add-ok': components['schemas']['FrameAddOk'];
  'frame:entity-type-add-failed': components['schemas']['CommandError'];
  'frame:tag-schema-add-ok': components['schemas']['FrameAddOk'];
  'frame:tag-schema-add-failed': components['schemas']['CommandError'];

  // ========================================================================
  // PRINCIPAL FLOW — who a principal is. One line per NAME it has had, in a
  // stream of the principal's own. Never read by provenance: every artifact
  // joins on the DID, and names are resolved from the projection when a record
  // is READ.
  // ========================================================================

  // Domain event (branded — system of record), in the principal's stream: no
  // resourceId.
  'principal:profiled': StoredEvent<EventOfType<'principal:profiled'>>;

  // Command — what a principal is called: published by the gateway, from the
  // name the principal's token carries, when it writes. `_userId` is the
  // principal's DID.
  'principal:profile': components['schemas']['PrincipalProfileCommand'];

  // ========================================================================
  // BIND FLOW — reference linking
  // ========================================================================

  'bind:initiate': components['schemas']['BindInitiateCommand'];
  'bind:update-body': components['schemas']['BindUpdateBodyCommand'];
  'bind:body-updated': components['schemas']['BindBodyUpdated'];
  'bind:body-update-failed': components['schemas']['CommandError'];

  // ========================================================================
  // MATCH FLOW — search
  // ========================================================================

  'match:search-requested': components['schemas']['MatchSearchRequest'];
  'match:search-results': components['schemas']['MatchSearchResult'];
  'match:search-failed': components['schemas']['MatchSearchFailed'];

  // Searching resources by text: lexical first, by meaning when nothing
  // matches.
  'match:resources-requested': components['schemas']['MatchResourcesRequest'];
  'match:resources-result': components['schemas']['MatchResourcesResult'];
  'match:resources-failed': components['schemas']['CommandError'];
  'match:limits-requested': components['schemas']['InferenceLimitsRequest'];
  'match:limits-result': components['schemas']['InferenceLimitsResult'];
  'match:limits-failed': components['schemas']['CommandError'];

  // ========================================================================
  // GATHER FLOW — context gathering
  // ========================================================================

  'gather:requested': components['schemas']['GatherAnnotationRequest'];
  'gather:complete': components['schemas']['GatherAnnotationComplete'];
  'gather:failed': components['schemas']['GatherFailed'];
  'gather:resource-requested': components['schemas']['GatherResourceRequest'];
  'gather:resource-complete': components['schemas']['GatherResourceComplete'];
  'gather:resource-failed': components['schemas']['GatherResourceFailed'];

  'gather:summary-requested': components['schemas']['GatherSummaryRequest'];
  'gather:summary-result': {
    response: components['schemas']['ContextualSummaryResponse'];
  };
  'gather:summary-failed': components['schemas']['CommandError'];

  // What refers to a resource: the annotations elsewhere that cite it.
  'gather:referenced-by-requested': components['schemas']['GatherReferencedByRequest'];
  'gather:referenced-by-result': components['schemas']['GatherReferencedByResult'];
  'gather:referenced-by-failed': components['schemas']['CommandError'];
  'gather:limits-requested': components['schemas']['InferenceLimitsRequest'];
  'gather:limits-result': components['schemas']['InferenceLimitsResult'];
  'gather:limits-failed': components['schemas']['CommandError'];

  // ========================================================================
  // BROWSE FLOW — knowledge base reads + UI navigation
  // ========================================================================

  // Reads.
  'browse:resource-requested': components['schemas']['BrowseResourceRequest'];
  'browse:resource-result': components['schemas']['BrowseResourceResult'];
  'browse:resource-failed': components['schemas']['CommandError'];

  'browse:resources-requested': components['schemas']['BrowseResourcesRequest'];
  'browse:resources-result': components['schemas']['BrowseResourcesResult'];
  'browse:resources-failed': components['schemas']['CommandError'];

  'browse:annotation-requested': components['schemas']['BrowseAnnotationRequest'];
  'browse:annotation-result': components['schemas']['BrowseAnnotationResult'];
  'browse:annotation-failed': components['schemas']['CommandError'];

  'browse:events-requested': components['schemas']['BrowseEventsRequest'];
  'browse:events-result': components['schemas']['BrowseEventsResult'];
  'browse:events-failed': components['schemas']['CommandError'];

  'browse:annotation-history-requested': components['schemas']['BrowseAnnotationHistoryRequest'];
  'browse:annotation-history-result': components['schemas']['BrowseAnnotationHistoryResult'];
  'browse:annotation-history-failed': components['schemas']['CommandError'];

  'browse:entity-types-requested': components['schemas']['BrowseEntityTypesRequest'];
  'browse:entity-types-result': components['schemas']['BrowseEntityTypesResult'];
  'browse:entity-types-failed': components['schemas']['CommandError'];

  'browse:tag-schemas-requested': components['schemas']['BrowseTagSchemasRequest'];
  'browse:tag-schemas-result': components['schemas']['BrowseTagSchemasResult'];
  'browse:tag-schemas-failed': components['schemas']['CommandError'];

  'browse:engines-requested': components['schemas']['BrowseEnginesRequest'];
  'browse:engines-result': components['schemas']['BrowseEnginesResult'];
  'browse:engines-failed': components['schemas']['CommandError'];

  'browse:profiles-requested': components['schemas']['BrowseProfilesRequest'];
  'browse:profiles-result': components['schemas']['BrowseProfilesResult'];
  'browse:profiles-failed': components['schemas']['CommandError'];

  'browse:kb-requested': components['schemas']['BrowseKbRequest'];
  'browse:kb-result': components['schemas']['BrowseKbResult'];
  'browse:kb-failed': components['schemas']['CommandError'];

  'browse:directory-requested': components['schemas']['BrowseDirectoryRequest'];
  'browse:directory-result': components['schemas']['BrowseDirectoryResult'];
  'browse:directory-failed': components['schemas']['BrowseDirectoryFailed'];
  'browse:conversations-requested': components['schemas']['BrowseConversationsRequest'];
  'browse:conversations-result': components['schemas']['BrowseConversationsResult'];
  'browse:conversations-failed': components['schemas']['CommandError'];

  // UI events (session-scoped — fire on the client bus, tied to a KB)
  'browse:click': components['schemas']['BrowseClickEvent'];
  'browse:resource-open': components['schemas']['BrowseResourceOpenEvent'];
  'browse:resource-viewed': components['schemas']['BrowseResourceViewedEvent'];
  'browse:entity-type-clicked': components['schemas']['BrowseEntityTypeClickedEvent'];

  // ========================================================================
  // SHELL — app-scoped UI events (fire on XynologBrowser's bus, not the
  // per-session client bus). These must work regardless of whether a KB session
  // is active: panel toggles, sidebar, tab bar, routing.
  // ========================================================================

  'panel:toggle': components['schemas']['BrowsePanelToggleEvent'];
  'panel:open': components['schemas']['BrowsePanelOpenEvent'];
  'panel:close': void;
  'shell:sidebar-toggle': void;
  'tabs:close': components['schemas']['BrowseResourceCloseEvent'];
  'tabs:reorder': components['schemas']['BrowseResourceReorderEvent'];
  'nav:link-clicked': components['schemas']['BrowseLinkClickedEvent'];
  'nav:push': components['schemas']['BrowseRouterPushEvent'];
  'nav:external': components['schemas']['BrowseExternalNavigateEvent'];

  // ========================================================================
  // BECKON FLOW — annotation attention
  // ========================================================================

  'beckon:hover': components['schemas']['BeckonHoverEvent'];
  'beckon:focus': components['schemas']['BeckonFocusEvent'];
  'beckon:sparkle': components['schemas']['BeckonSparkleEvent'];

  // ========================================================================
  // JOB FLOW — worker commands + domain events
  // ========================================================================

  // Domain events (branded — system of record)
  'job:started': StoredEvent<EventOfType<'job:started'>>;
  'job:assigned': StoredEvent<EventOfType<'job:assigned'>>;
  'job:completed': StoredEvent<EventOfType<'job:completed'>>;
  'job:failed': StoredEvent<EventOfType<'job:failed'>>;
  'job:cancelled': StoredEvent<EventOfType<'job:cancelled'>>;

  // Commands
  'job:start': components['schemas']['JobStartCommand'];
  'job:assign': components['schemas']['JobAssignCommand'];
  'job:report-progress': components['schemas']['JobReportProgressCommand'];
  'job:complete': components['schemas']['JobCompleteCommand'];
  'job:fail': components['schemas']['JobFailCommand'];
  'job:checkpoint': components['schemas']['JobCheckpointCommand'];
  'job:queued': components['schemas']['JobQueuedEvent'];
  'job:cancel-requested': components['schemas']['JobCancelRequest'];
  'job:cancel': components['schemas']['JobCancelCommand'];
  'job:conclude': components['schemas']['JobConclusion'];
  'job:announce': components['schemas']['JobAnnouncement'];
  'job:limits-requested': components['schemas']['InferenceLimitsRequest'];
  'job:limits-result': components['schemas']['InferenceLimitsResult'];
  'job:limits-failed': components['schemas']['CommandError'];
  'job:status-requested': components['schemas']['JobStatusRequest'];
  'job:list-requested': components['schemas']['JobListRequest'];
  'job:create': components['schemas']['JobCreateCommand'];
  'job:claim': components['schemas']['JobClaimCommand'];

  // Results
  'job:status-result': components['schemas']['JobStatusResult'];
  'job:status-failed': components['schemas']['CommandError'];
  'job:list-result': components['schemas']['JobListResult'];
  'job:list-failed': components['schemas']['CommandError'];
  'job:created': components['schemas']['JobCreatedResult'];
  'job:create-failed': components['schemas']['CommandError'];
  'job:claimed': components['schemas']['JobClaimedResult'];
  'job:claim-failed': components['schemas']['CommandError'];
  // confirmed-write reply to a cancellation: whether the queue acted on the job
  // it named (a pending job is cancelled; a running one is left to its worker).
  // Failure surfaces a queue error rather than being swallowed.
  'job:cancel-ok': { response: components['schemas']['JobCancelResult'] };
  'job:cancel-failed': components['schemas']['CommandError'];

  // ========================================================================
  // CONVERSATIONS — running a model over one: what it was given, the tools it
  // called, and how the run ended
  // ========================================================================

  // Domain events (branded — system of record)
  'conversation:run-started': StoredEvent<
    EventOfType<'conversation:run-started'>
  >;
  'conversation:tools-called': StoredEvent<
    EventOfType<'conversation:tools-called'>
  >;
  'conversation:tool-returned': StoredEvent<
    EventOfType<'conversation:tool-returned'>
  >;
  'conversation:run-ended': StoredEvent<EventOfType<'conversation:run-ended'>>;
  // Commands, each answered once what it says is recorded
  'conversation:start-run': components['schemas']['ConversationStartRunCommand'];
  'conversation:start-run-ok': Record<string, never>;
  'conversation:start-run-failed': components['schemas']['CommandError'];
  'conversation:call-tools': components['schemas']['ConversationCallToolsCommand'];
  'conversation:call-tools-ok': Record<string, never>;
  'conversation:call-tools-failed': components['schemas']['CommandError'];
  'conversation:return-tool': components['schemas']['ConversationReturnToolCommand'];
  'conversation:return-tool-ok': Record<string, never>;
  'conversation:return-tool-failed': components['schemas']['CommandError'];
  'conversation:end-run': components['schemas']['ConversationEndRunCommand'];
  'conversation:end-run-ok': Record<string, never>;
  'conversation:end-run-failed': components['schemas']['CommandError'];

  // ========================================================================
  // WEAVE FLOW — graph projection progress, pushed by the Weaver, not polled
  // ========================================================================

  /**
   * Emitted by the Weaver after applying an event (or a batch's last event) for
   * a resource to the graph. `sequenceNumber` is the resource-stream sequence
   * of the last applied event. Folded by the Librarian's `WeaveProgress` into a
   * process-local applied map that its `when_applied` barrier awaits. The
   * Weaver runs as its own process, so the signal reaches the fold over the
   * bus.
   */
  'weave:applied': components['schemas']['WeaveApplied'];

  // Signal — the vector projection's per-resource decision report: emitted by
  // the Smelter after indexing a resource's content ('indexed') or after
  // deciding not to ('skipped', with a `reason` naming the decline:
  // 'no-extractor', 'empty', or one of the PDF decline classes). Keyed by the
  // checksum of the bytes inspected — "settled at C" is read-your-writes for
  // exactly that content. NEVER emitted on transient failures: an error is not
  // a decision. Consumed by the process-local `SmeltProgress` folds behind the
  // gather and anchored-text barriers. This is the Smelter's single outbound
  // signal.
  'smelt:settled': components['schemas']['SmeltSettled'];

  // Command — rebuild the graph projection from the event log (full when
  // resourceId is absent, one resource when present). Served by the Weaver over
  // the bus: a direct `rebuildAll()`/`rebuildResource()` call cannot reach a
  // Weaver running in its own container. Correlated request/reply via the
  // BUS_OPERATIONS registry.
  'weave:rebuild': components['schemas']['WeaveRebuildCommand'];
  'weave:rebuild-ok': Record<string, never>;
  'weave:rebuild-failed': components['schemas']['CommandError'];

  // Command — rebuild anchored-text artifacts by re-running extraction (every
  // geometry-capable resource when resourceId is absent, one when present).
  // Served by the Smelter, serialized, never destructive, and with ZERO
  // embedding calls — only the derived map is re-made. Correlated request/reply
  // via BUS_OPERATIONS.
  'smelt:rebuild-anchors': components['schemas']['SmeltRebuildAnchorsCommand'];
  'smelt:rebuild-anchors-ok': Record<string, never>;
  'smelt:rebuild-anchors-failed': components['schemas']['CommandError'];

  // ========================================================================
  // SETTINGS (in-process)
  // ========================================================================

  'settings:theme-changed': components['schemas']['SettingsThemeChangedEvent'];
  'settings:line-numbers-toggled': void;
  'settings:locale-changed': components['schemas']['SettingsLocaleChangedEvent'];
  'settings:hover-delay-changed': components['schemas']['SettingsHoverDelayChangedEvent'];

  // ========================================================================
  // SSE infrastructure
  // ========================================================================

  /**
   * Written by the `/bus/subscribe` handler when a scoped entry's `lastEventId`
   * cannot be honoured — the watermark is unparseable or names another scope,
   * the record no longer holds the events after it, or the record could not be
   * read. The client falls back to invalidating what it caches for that scope
   * and re-reading it.
   */
  'bus:resume-gap': components['schemas']['BusResumeGap'];
  'session:joined': components['schemas']['SessionJoinedEvent'];
  'session:left': components['schemas']['SessionLeftEvent'];
};

/**
 * The unified EventMap — every channel on the EventBus: each channel's
 * stated payload, or its refinement where bus-refinements.ts narrows it.
 *
 * Convention:
 * - Domain events (past tense): StoredEvent<Interface> — branded types
 * - Annotation-mutating events: EnrichedEvent<Interface> — the stored event
 *   plus the annotation the EventStore attaches before publishing
 * - Commands/reads/results/UI: OpenAPI schema refs — plain strings
 * - void: UI-only signals with no payload
 */
export type EventMap = {
  [K in keyof StatedEventMap]: K extends keyof ChannelRefinements
    ? ChannelRefinements[K]
    : StatedEventMap[K];
};

/**
 * Any valid channel name on the EventBus — `keyof EventMap`, the root channel
 * type. A name being valid says neither who may emit on it nor who hears it,
 * and confusing the three is a silent-failure trap:
 *
 * - `CHANNEL_FACTS[channel].mayEmit` (bus-classification.ts) is who may emit it.
 *   The gateway refuses an emit from anyone else.
 * - `BridgedChannel` (bridged-channels.ts) is what a full client's transport
 *   subscribes to.
 *
 * `Bus.request` takes no reply channels: it looks them up in `BUS_OPERATIONS`,
 * where each is a `BridgedChannel`, and refuses a request whose replies its
 * transport is not subscribed to, as `bus.unsubscribed`.
 */
export type EventName = keyof EventMap;

/**
 * Channels whose published event carries the annotation as it stands in the
 * view — the registry's `enriched` flag, generated so the flag and the code
 * that acts on it cannot disagree.
 *
 * The enricher switches on THIS list: a flag with no case fails to compile
 * rather than silently never attaching, which consumers cannot detect because
 * `annotation` is optional and their absent-branch is indistinguishable from a
 * genuine decline.
 *
 * Typed `PersistedEventType`, not `EventName`: the validator already allows the
 * flag only on a stored event, so this makes enriched ⊆ persisted a
 * compile-time fact rather than a convention.
 */
export const ENRICHED_EVENT_TYPES = [
  'mark:added',
  'mark:body-updated',
] as const satisfies readonly PersistedEventType[];

export type EnrichedEventType = (typeof ENRICHED_EVENT_TYPES)[number];

/** The field of a relayed frame's payload that carries the trace the frame was published under: a definitions/schemas/client/types/trace_carrier.ml: W3C's `traceparent` and, when it has one, `tracestate`. A frame the gateway relays over the stream has no headers of its own, so the gateway writes the field on its payload, and a receiver takes it off before the payload is delivered and continues the trace from it. No payload schema declares it, and no subscriber sees it. An emit carries its trace in its request's `traceparent` header, and its payload carries no such field. */
export const TRACE_FIELD = '_trace';

/** The member a gateway stamps a payload's emitter under: no part of what was asked. */
export const USER_FIELD = '_userId';
