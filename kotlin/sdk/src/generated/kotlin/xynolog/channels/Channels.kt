// Generated from protocol/specs/src/bus/registry.json; do not edit.
// Regenerate: make generate (codegen/lib/bus/kotlin.ml)

package xynolog.channels

import xynolog.Generated
import xynolog.types.BeckonFocusEvent
import xynolog.types.BeckonHoverEvent
import xynolog.types.BeckonSparkleEvent
import xynolog.types.BindBodyUpdated
import xynolog.types.BindInitiateCommand
import xynolog.types.BindUpdateBodyCommand
import xynolog.types.BrowseAnnotationHistoryRequest
import xynolog.types.BrowseAnnotationHistoryResult
import xynolog.types.BrowseAnnotationRequest
import xynolog.types.BrowseAnnotationResult
import xynolog.types.BrowseClickEvent
import xynolog.types.BrowseConversationsRequest
import xynolog.types.BrowseConversationsResult
import xynolog.types.BrowseDirectoryFailed
import xynolog.types.BrowseDirectoryRequest
import xynolog.types.BrowseDirectoryResult
import xynolog.types.BrowseEnginesRequest
import xynolog.types.BrowseEnginesResult
import xynolog.types.BrowseEntityTypeClickedEvent
import xynolog.types.BrowseEntityTypesRequest
import xynolog.types.BrowseEntityTypesResult
import xynolog.types.BrowseEventsRequest
import xynolog.types.BrowseEventsResult
import xynolog.types.BrowseExternalNavigateEvent
import xynolog.types.BrowseKbRequest
import xynolog.types.BrowseKbResult
import xynolog.types.BrowseLinkClickedEvent
import xynolog.types.BrowsePanelOpenEvent
import xynolog.types.BrowsePanelToggleEvent
import xynolog.types.BrowseProfilesRequest
import xynolog.types.BrowseProfilesResult
import xynolog.types.BrowseResourceCloseEvent
import xynolog.types.BrowseResourceOpenEvent
import xynolog.types.BrowseResourceReorderEvent
import xynolog.types.BrowseResourceRequest
import xynolog.types.BrowseResourceResult
import xynolog.types.BrowseResourceViewedEvent
import xynolog.types.BrowseResourcesRequest
import xynolog.types.BrowseResourcesResult
import xynolog.types.BrowseRouterPushEvent
import xynolog.types.BrowseTagSchemasRequest
import xynolog.types.BrowseTagSchemasResult
import xynolog.types.BusResumeGap
import xynolog.types.CloneResourceWithTokenResponse
import xynolog.types.CommandError
import xynolog.types.ContextualSummaryResponse
import xynolog.types.ConversationCallToolsCommand
import xynolog.types.ConversationEndRunCommand
import xynolog.types.ConversationReturnToolCommand
import xynolog.types.ConversationStartRunCommand
import xynolog.types.EmptyObject
import xynolog.types.EnrichedResourceEvent
import xynolog.types.FrameAddEntityTypeCommand
import xynolog.types.FrameAddOk
import xynolog.types.FrameAddTagSchemaCommand
import xynolog.types.GatherAnnotationComplete
import xynolog.types.GatherAnnotationRequest
import xynolog.types.GatherFailed
import xynolog.types.GatherReferencedByRequest
import xynolog.types.GatherReferencedByResult
import xynolog.types.GatherResourceComplete
import xynolog.types.GatherResourceFailed
import xynolog.types.GatherResourceRequest
import xynolog.types.GatherSummaryRequest
import xynolog.types.GetResourceByTokenResponse
import xynolog.types.InferenceLimitsRequest
import xynolog.types.InferenceLimitsResult
import xynolog.types.JobAnnouncement
import xynolog.types.JobAppendCommand
import xynolog.types.JobAppendOk
import xynolog.types.JobAskCommand
import xynolog.types.JobCancelRequest
import xynolog.types.JobCancelResult
import xynolog.types.JobCheckpointCommand
import xynolog.types.JobClaimCommand
import xynolog.types.JobClaimedResult
import xynolog.types.JobCreateCommand
import xynolog.types.JobCreatedResult
import xynolog.types.JobListRequest
import xynolog.types.JobListResult
import xynolog.types.JobRegisterWorkersCommand
import xynolog.types.JobRegisterWorkersResult
import xynolog.types.JobReportProgressCommand
import xynolog.types.JobSettleCommand
import xynolog.types.JobSettleResult
import xynolog.types.JobStatusRequest
import xynolog.types.JobStatusResult
import xynolog.types.JobTakeCommand
import xynolog.types.JobTakeResult
import xynolog.types.JobWorkersRequest
import xynolog.types.JobWorkersResult
import xynolog.types.MarkArchiveCommand
import xynolog.types.MarkCommitCommand
import xynolog.types.MarkCommitOk
import xynolog.types.MarkCreateOk
import xynolog.types.MarkCreateRequest
import xynolog.types.MarkDeleteCommand
import xynolog.types.MarkDeleteOk
import xynolog.types.MarkNameConversationCommand
import xynolog.types.MarkRequestedEvent
import xynolog.types.MarkSubmitEvent
import xynolog.types.MarkUnarchiveCommand
import xynolog.types.MarkUpdateBodyCommand
import xynolog.types.MarkUpdateEntityTypesCommand
import xynolog.types.MatchResourcesRequest
import xynolog.types.MatchResourcesResult
import xynolog.types.MatchSearchFailed
import xynolog.types.MatchSearchRequest
import xynolog.types.MatchSearchResult
import xynolog.types.PrincipalProfileCommand
import xynolog.types.ResourceErrorEvent
import xynolog.types.SessionJoinedEvent
import xynolog.types.SessionLeftEvent
import xynolog.types.SettingsHoverDelayChangedEvent
import xynolog.types.SettingsLocaleChangedEvent
import xynolog.types.SettingsThemeChangedEvent
import xynolog.types.SmeltSettled
import xynolog.types.StoredEventResponse
import xynolog.types.WeaveApplied
import xynolog.types.WeaveRebuildCommand
import xynolog.types.YieldAddTurnCommand
import xynolog.types.YieldCloneCreateCommand
import xynolog.types.YieldCloneCreated
import xynolog.types.YieldClonePersistCommand
import xynolog.types.YieldClonePersistOk
import xynolog.types.YieldCloneResourceRequest
import xynolog.types.YieldCloneTokenRequest
import xynolog.types.YieldCreateCommand
import xynolog.types.YieldCreateOk
import xynolog.types.YieldUpdateCommand
import xynolog.types.YieldUpdateOk

/**
 * The field of a relayed frame's payload its trace rides in (the bus registry's `trace`).
 */
@Generated
public const val TRACE_FIELD: String = "_trace"

/**
 * The member a gateway stamps a payload's emitter under: no part of what was asked.
 */
@Generated
internal const val USER_FIELD: String = "_userId"

/** Every channel of the bus, by name, each typed by the payload a frame on it carries; a channel a resource's scope carries is a `ScopedChannel`. */
@Generated
public object Channels {
    @JvmField
    public val YIELD_CREATED: Channel<StoredEventResponse> = Channel("yield:created", StoredEventResponse.serializer())

    @JvmField
    public val YIELD_CLONED: Channel<StoredEventResponse> = Channel("yield:cloned", StoredEventResponse.serializer())

    @JvmField
    public val YIELD_UPDATED: Channel<StoredEventResponse> = Channel("yield:updated", StoredEventResponse.serializer())

    @JvmField
    public val YIELD_MOVED: Channel<StoredEventResponse> = Channel("yield:moved", StoredEventResponse.serializer())

    @JvmField
    public val YIELD_REPRESENTATION_ADDED: ScopedChannel<StoredEventResponse> = ScopedChannel("yield:representation-added", StoredEventResponse.serializer())

    @JvmField
    public val YIELD_REPRESENTATION_REMOVED: ScopedChannel<StoredEventResponse> = ScopedChannel("yield:representation-removed", StoredEventResponse.serializer())

    @JvmField
    public val YIELD_TURN_ADDED: Channel<StoredEventResponse> = Channel("yield:turn-added", StoredEventResponse.serializer())

    @JvmField
    public val YIELD_CREATE: Channel<YieldCreateCommand> = Channel("yield:create", YieldCreateCommand.serializer())

    @JvmField
    public val YIELD_CLONE_PERSIST: Channel<YieldClonePersistCommand> = Channel("yield:clone-persist", YieldClonePersistCommand.serializer())

    @JvmField
    public val YIELD_UPDATE: Channel<YieldUpdateCommand> = Channel("yield:update", YieldUpdateCommand.serializer())

    @JvmField
    public val YIELD_CLONE: Channel<EmptyObject> = Channel("yield:clone", EmptyObject.serializer())

    @JvmField
    public val YIELD_CLONE_TOKEN_REQUESTED: Channel<YieldCloneTokenRequest> = Channel("yield:clone-token-requested", YieldCloneTokenRequest.serializer())

    @JvmField
    public val YIELD_CLONE_RESOURCE_REQUESTED: Channel<YieldCloneResourceRequest> = Channel("yield:clone-resource-requested", YieldCloneResourceRequest.serializer())

    @JvmField
    public val YIELD_CLONE_CREATE: Channel<YieldCloneCreateCommand> = Channel("yield:clone-create", YieldCloneCreateCommand.serializer())

    @JvmField
    public val YIELD_CREATE_OK: Channel<YieldCreateOk> = Channel("yield:create-ok", YieldCreateOk.serializer())

    @JvmField
    public val YIELD_CREATE_FAILED: Channel<CommandError> = Channel("yield:create-failed", CommandError.serializer())

    @JvmField
    public val YIELD_CLONE_PERSIST_OK: Channel<YieldClonePersistOk> = Channel("yield:clone-persist-ok", YieldClonePersistOk.serializer())

    @JvmField
    public val YIELD_CLONE_PERSIST_FAILED: Channel<CommandError> = Channel("yield:clone-persist-failed", CommandError.serializer())

    @JvmField
    public val YIELD_UPDATE_OK: Channel<YieldUpdateOk> = Channel("yield:update-ok", YieldUpdateOk.serializer())

    @JvmField
    public val YIELD_UPDATE_FAILED: Channel<CommandError> = Channel("yield:update-failed", CommandError.serializer())

    @JvmField
    public val YIELD_CLONE_TOKEN_GENERATED: Channel<Response<CloneResourceWithTokenResponse>> = Channel("yield:clone-token-generated", Response.serializer(CloneResourceWithTokenResponse.serializer()))

    @JvmField
    public val YIELD_CLONE_TOKEN_FAILED: Channel<CommandError> = Channel("yield:clone-token-failed", CommandError.serializer())

    @JvmField
    public val YIELD_CLONE_RESOURCE_RESULT: Channel<Response<GetResourceByTokenResponse>> = Channel("yield:clone-resource-result", Response.serializer(GetResourceByTokenResponse.serializer()))

    @JvmField
    public val YIELD_CLONE_RESOURCE_FAILED: Channel<CommandError> = Channel("yield:clone-resource-failed", CommandError.serializer())

    @JvmField
    public val YIELD_CLONE_CREATED: Channel<YieldCloneCreated> = Channel("yield:clone-created", YieldCloneCreated.serializer())

    @JvmField
    public val YIELD_CLONE_CREATE_FAILED: Channel<CommandError> = Channel("yield:clone-create-failed", CommandError.serializer())

    @JvmField
    public val YIELD_ADD_TURN: Channel<YieldAddTurnCommand> = Channel("yield:add-turn", YieldAddTurnCommand.serializer())

    @JvmField
    public val YIELD_ADD_TURN_OK: Channel<EmptyObject> = Channel("yield:add-turn-ok", EmptyObject.serializer())

    @JvmField
    public val YIELD_ADD_TURN_FAILED: Channel<CommandError> = Channel("yield:add-turn-failed", CommandError.serializer())

    @JvmField
    public val MARK_ADDED: ScopedChannel<EnrichedResourceEvent> = ScopedChannel("mark:added", EnrichedResourceEvent.serializer())

    @JvmField
    public val MARK_REMOVED: ScopedChannel<StoredEventResponse> = ScopedChannel("mark:removed", StoredEventResponse.serializer())

    @JvmField
    public val MARK_BODY_UPDATED: ScopedChannel<EnrichedResourceEvent> = ScopedChannel("mark:body-updated", EnrichedResourceEvent.serializer())

    @JvmField
    public val MARK_ENTITY_TAG_ADDED: ScopedChannel<StoredEventResponse> = ScopedChannel("mark:entity-tag-added", StoredEventResponse.serializer())

    @JvmField
    public val MARK_ENTITY_TAG_REMOVED: ScopedChannel<StoredEventResponse> = ScopedChannel("mark:entity-tag-removed", StoredEventResponse.serializer())

    @JvmField
    public val MARK_ARCHIVED: ScopedChannel<StoredEventResponse> = ScopedChannel("mark:archived", StoredEventResponse.serializer())

    @JvmField
    public val MARK_UNARCHIVED: ScopedChannel<StoredEventResponse> = ScopedChannel("mark:unarchived", StoredEventResponse.serializer())

    @JvmField
    public val MARK_CONVERSATION_NAMED: Channel<StoredEventResponse> = Channel("mark:conversation-named", StoredEventResponse.serializer())

    @JvmField
    public val MARK_CREATE_REQUEST: Channel<MarkCreateRequest> = Channel("mark:create-request", MarkCreateRequest.serializer())

    @JvmField
    public val MARK_DELETE: Channel<MarkDeleteCommand> = Channel("mark:delete", MarkDeleteCommand.serializer())

    @JvmField
    public val MARK_UPDATE_BODY: Channel<MarkUpdateBodyCommand> = Channel("mark:update-body", MarkUpdateBodyCommand.serializer())

    @JvmField
    public val MARK_ARCHIVE: Channel<MarkArchiveCommand> = Channel("mark:archive", MarkArchiveCommand.serializer())

    @JvmField
    public val MARK_UNARCHIVE: Channel<MarkUnarchiveCommand> = Channel("mark:unarchive", MarkUnarchiveCommand.serializer())

    @JvmField
    public val MARK_UPDATE_ENTITY_TYPES: Channel<MarkUpdateEntityTypesCommand> = Channel("mark:update-entity-types", MarkUpdateEntityTypesCommand.serializer())

    @JvmField
    public val MARK_CREATE_OK: Channel<MarkCreateOk> = Channel("mark:create-ok", MarkCreateOk.serializer())

    @JvmField
    public val MARK_CREATE_FAILED: Channel<CommandError> = Channel("mark:create-failed", CommandError.serializer())

    /**
     * Persist a detection unit's annotations as ONE acknowledged batch.
     * Answered only after every annotation is in the event log, so a worker can
     * gate unit completion on durability instead of on emission — which is what
     * makes an Archivist outage a delay rather than silent data loss.
     */
    @JvmField
    public val MARK_COMMIT: Channel<MarkCommitCommand> = Channel("mark:commit", MarkCommitCommand.serializer())

    @JvmField
    public val MARK_COMMIT_OK: Channel<MarkCommitOk> = Channel("mark:commit-ok", MarkCommitOk.serializer())

    @JvmField
    public val MARK_COMMIT_FAILED: Channel<CommandError> = Channel("mark:commit-failed", CommandError.serializer())

    @JvmField
    public val MARK_DELETE_OK: Channel<MarkDeleteOk> = Channel("mark:delete-ok", MarkDeleteOk.serializer())

    @JvmField
    public val MARK_DELETE_FAILED: Channel<CommandError> = Channel("mark:delete-failed", CommandError.serializer())

    @JvmField
    public val MARK_ARCHIVE_OK: Channel<EmptyObject> = Channel("mark:archive-ok", EmptyObject.serializer())

    @JvmField
    public val MARK_ARCHIVE_FAILED: Channel<CommandError> = Channel("mark:archive-failed", CommandError.serializer())

    @JvmField
    public val MARK_UNARCHIVE_OK: Channel<EmptyObject> = Channel("mark:unarchive-ok", EmptyObject.serializer())

    @JvmField
    public val MARK_UNARCHIVE_FAILED: Channel<CommandError> = Channel("mark:unarchive-failed", CommandError.serializer())

    @JvmField
    public val MARK_UPDATE_ENTITY_TYPES_OK: Channel<EmptyObject> = Channel("mark:update-entity-types-ok", EmptyObject.serializer())

    @JvmField
    public val MARK_UPDATE_ENTITY_TYPES_FAILED: Channel<CommandError> = Channel("mark:update-entity-types-failed", CommandError.serializer())

    @JvmField
    public val MARK_NAME_CONVERSATION: Channel<MarkNameConversationCommand> = Channel("mark:name-conversation", MarkNameConversationCommand.serializer())

    @JvmField
    public val MARK_NAME_CONVERSATION_OK: Channel<EmptyObject> = Channel("mark:name-conversation-ok", EmptyObject.serializer())

    @JvmField
    public val MARK_NAME_CONVERSATION_FAILED: Channel<CommandError> = Channel("mark:name-conversation-failed", CommandError.serializer())

    @JvmField
    public val MARK_BODY_UPDATE_FAILED: Channel<CommandError> = Channel("mark:body-update-failed", CommandError.serializer())

    @JvmField
    public val MARK_REQUESTED: Channel<MarkRequestedEvent> = Channel("mark:requested", MarkRequestedEvent.serializer())

    @JvmField
    public val MARK_SUBMIT: Channel<MarkSubmitEvent> = Channel("mark:submit", MarkSubmitEvent.serializer())

    @JvmField
    public val MARK_CREATE_ERROR: Channel<ResourceErrorEvent> = Channel("mark:create-error", ResourceErrorEvent.serializer())

    @JvmField
    public val MARK_DELETE_ERROR: Channel<ResourceErrorEvent> = Channel("mark:delete-error", ResourceErrorEvent.serializer())

    @JvmField
    public val BIND_BODY_ERROR: Channel<ResourceErrorEvent> = Channel("bind:body-error", ResourceErrorEvent.serializer())

    @JvmField
    public val FRAME_ENTITY_TYPE_ADDED: Channel<StoredEventResponse> = Channel("frame:entity-type-added", StoredEventResponse.serializer())

    @JvmField
    public val FRAME_TAG_SCHEMA_ADDED: Channel<StoredEventResponse> = Channel("frame:tag-schema-added", StoredEventResponse.serializer())

    @JvmField
    public val FRAME_ADD_ENTITY_TYPE: Channel<FrameAddEntityTypeCommand> = Channel("frame:add-entity-type", FrameAddEntityTypeCommand.serializer())

    @JvmField
    public val FRAME_ADD_TAG_SCHEMA: Channel<FrameAddTagSchemaCommand> = Channel("frame:add-tag-schema", FrameAddTagSchemaCommand.serializer())

    @JvmField
    public val FRAME_ENTITY_TYPE_ADD_OK: Channel<FrameAddOk> = Channel("frame:entity-type-add-ok", FrameAddOk.serializer())

    @JvmField
    public val FRAME_ENTITY_TYPE_ADD_FAILED: Channel<CommandError> = Channel("frame:entity-type-add-failed", CommandError.serializer())

    @JvmField
    public val FRAME_TAG_SCHEMA_ADD_OK: Channel<FrameAddOk> = Channel("frame:tag-schema-add-ok", FrameAddOk.serializer())

    @JvmField
    public val FRAME_TAG_SCHEMA_ADD_FAILED: Channel<CommandError> = Channel("frame:tag-schema-add-failed", CommandError.serializer())

    @JvmField
    public val PRINCIPAL_PROFILED: Channel<StoredEventResponse> = Channel("principal:profiled", StoredEventResponse.serializer())

    @JvmField
    public val PRINCIPAL_PROFILE: Channel<PrincipalProfileCommand> = Channel("principal:profile", PrincipalProfileCommand.serializer())

    @JvmField
    public val BIND_INITIATE: Channel<BindInitiateCommand> = Channel("bind:initiate", BindInitiateCommand.serializer())

    @JvmField
    public val BIND_UPDATE_BODY: Channel<BindUpdateBodyCommand> = Channel("bind:update-body", BindUpdateBodyCommand.serializer())

    @JvmField
    public val BIND_BODY_UPDATED: Channel<BindBodyUpdated> = Channel("bind:body-updated", BindBodyUpdated.serializer())

    @JvmField
    public val BIND_BODY_UPDATE_FAILED: Channel<CommandError> = Channel("bind:body-update-failed", CommandError.serializer())

    @JvmField
    public val MATCH_SEARCH_REQUESTED: Channel<MatchSearchRequest> = Channel("match:search-requested", MatchSearchRequest.serializer())

    @JvmField
    public val MATCH_SEARCH_RESULTS: Channel<MatchSearchResult> = Channel("match:search-results", MatchSearchResult.serializer())

    @JvmField
    public val MATCH_SEARCH_FAILED: Channel<MatchSearchFailed> = Channel("match:search-failed", MatchSearchFailed.serializer())

    @JvmField
    public val MATCH_RESOURCES_REQUESTED: Channel<MatchResourcesRequest> = Channel("match:resources-requested", MatchResourcesRequest.serializer())

    @JvmField
    public val MATCH_RESOURCES_RESULT: Channel<MatchResourcesResult> = Channel("match:resources-result", MatchResourcesResult.serializer())

    @JvmField
    public val MATCH_RESOURCES_FAILED: Channel<CommandError> = Channel("match:resources-failed", CommandError.serializer())

    @JvmField
    public val MATCH_LIMITS_REQUESTED: Channel<InferenceLimitsRequest> = Channel("match:limits-requested", InferenceLimitsRequest.serializer())

    @JvmField
    public val MATCH_LIMITS_RESULT: Channel<InferenceLimitsResult> = Channel("match:limits-result", InferenceLimitsResult.serializer())

    @JvmField
    public val MATCH_LIMITS_FAILED: Channel<CommandError> = Channel("match:limits-failed", CommandError.serializer())

    @JvmField
    public val GATHER_REQUESTED: Channel<GatherAnnotationRequest> = Channel("gather:requested", GatherAnnotationRequest.serializer())

    @JvmField
    public val GATHER_COMPLETE: Channel<GatherAnnotationComplete> = Channel("gather:complete", GatherAnnotationComplete.serializer())

    @JvmField
    public val GATHER_FAILED: Channel<GatherFailed> = Channel("gather:failed", GatherFailed.serializer())

    @JvmField
    public val GATHER_RESOURCE_REQUESTED: Channel<GatherResourceRequest> = Channel("gather:resource-requested", GatherResourceRequest.serializer())

    @JvmField
    public val GATHER_RESOURCE_COMPLETE: Channel<GatherResourceComplete> = Channel("gather:resource-complete", GatherResourceComplete.serializer())

    @JvmField
    public val GATHER_RESOURCE_FAILED: Channel<GatherResourceFailed> = Channel("gather:resource-failed", GatherResourceFailed.serializer())

    @JvmField
    public val GATHER_SUMMARY_REQUESTED: Channel<GatherSummaryRequest> = Channel("gather:summary-requested", GatherSummaryRequest.serializer())

    @JvmField
    public val GATHER_SUMMARY_RESULT: Channel<Response<ContextualSummaryResponse>> = Channel("gather:summary-result", Response.serializer(ContextualSummaryResponse.serializer()))

    @JvmField
    public val GATHER_SUMMARY_FAILED: Channel<CommandError> = Channel("gather:summary-failed", CommandError.serializer())

    @JvmField
    public val GATHER_REFERENCED_BY_REQUESTED: Channel<GatherReferencedByRequest> = Channel("gather:referenced-by-requested", GatherReferencedByRequest.serializer())

    @JvmField
    public val GATHER_REFERENCED_BY_RESULT: Channel<GatherReferencedByResult> = Channel("gather:referenced-by-result", GatherReferencedByResult.serializer())

    @JvmField
    public val GATHER_REFERENCED_BY_FAILED: Channel<CommandError> = Channel("gather:referenced-by-failed", CommandError.serializer())

    @JvmField
    public val GATHER_LIMITS_REQUESTED: Channel<InferenceLimitsRequest> = Channel("gather:limits-requested", InferenceLimitsRequest.serializer())

    @JvmField
    public val GATHER_LIMITS_RESULT: Channel<InferenceLimitsResult> = Channel("gather:limits-result", InferenceLimitsResult.serializer())

    @JvmField
    public val GATHER_LIMITS_FAILED: Channel<CommandError> = Channel("gather:limits-failed", CommandError.serializer())

    @JvmField
    public val BROWSE_RESOURCE_REQUESTED: Channel<BrowseResourceRequest> = Channel("browse:resource-requested", BrowseResourceRequest.serializer())

    @JvmField
    public val BROWSE_RESOURCE_RESULT: Channel<BrowseResourceResult> = Channel("browse:resource-result", BrowseResourceResult.serializer())

    @JvmField
    public val BROWSE_RESOURCE_FAILED: Channel<CommandError> = Channel("browse:resource-failed", CommandError.serializer())

    @JvmField
    public val BROWSE_RESOURCES_REQUESTED: Channel<BrowseResourcesRequest> = Channel("browse:resources-requested", BrowseResourcesRequest.serializer())

    @JvmField
    public val BROWSE_RESOURCES_RESULT: Channel<BrowseResourcesResult> = Channel("browse:resources-result", BrowseResourcesResult.serializer())

    @JvmField
    public val BROWSE_RESOURCES_FAILED: Channel<CommandError> = Channel("browse:resources-failed", CommandError.serializer())

    @JvmField
    public val BROWSE_ANNOTATION_REQUESTED: Channel<BrowseAnnotationRequest> = Channel("browse:annotation-requested", BrowseAnnotationRequest.serializer())

    @JvmField
    public val BROWSE_ANNOTATION_RESULT: Channel<BrowseAnnotationResult> = Channel("browse:annotation-result", BrowseAnnotationResult.serializer())

    @JvmField
    public val BROWSE_ANNOTATION_FAILED: Channel<CommandError> = Channel("browse:annotation-failed", CommandError.serializer())

    @JvmField
    public val BROWSE_EVENTS_REQUESTED: Channel<BrowseEventsRequest> = Channel("browse:events-requested", BrowseEventsRequest.serializer())

    @JvmField
    public val BROWSE_EVENTS_RESULT: Channel<BrowseEventsResult> = Channel("browse:events-result", BrowseEventsResult.serializer())

    @JvmField
    public val BROWSE_EVENTS_FAILED: Channel<CommandError> = Channel("browse:events-failed", CommandError.serializer())

    @JvmField
    public val BROWSE_ANNOTATION_HISTORY_REQUESTED: Channel<BrowseAnnotationHistoryRequest> = Channel("browse:annotation-history-requested", BrowseAnnotationHistoryRequest.serializer())

    @JvmField
    public val BROWSE_ANNOTATION_HISTORY_RESULT: Channel<BrowseAnnotationHistoryResult> = Channel("browse:annotation-history-result", BrowseAnnotationHistoryResult.serializer())

    @JvmField
    public val BROWSE_ANNOTATION_HISTORY_FAILED: Channel<CommandError> = Channel("browse:annotation-history-failed", CommandError.serializer())

    @JvmField
    public val BROWSE_ENTITY_TYPES_REQUESTED: Channel<BrowseEntityTypesRequest> = Channel("browse:entity-types-requested", BrowseEntityTypesRequest.serializer())

    @JvmField
    public val BROWSE_ENTITY_TYPES_RESULT: Channel<BrowseEntityTypesResult> = Channel("browse:entity-types-result", BrowseEntityTypesResult.serializer())

    @JvmField
    public val BROWSE_ENTITY_TYPES_FAILED: Channel<CommandError> = Channel("browse:entity-types-failed", CommandError.serializer())

    @JvmField
    public val BROWSE_TAG_SCHEMAS_REQUESTED: Channel<BrowseTagSchemasRequest> = Channel("browse:tag-schemas-requested", BrowseTagSchemasRequest.serializer())

    @JvmField
    public val BROWSE_TAG_SCHEMAS_RESULT: Channel<BrowseTagSchemasResult> = Channel("browse:tag-schemas-result", BrowseTagSchemasResult.serializer())

    @JvmField
    public val BROWSE_TAG_SCHEMAS_FAILED: Channel<CommandError> = Channel("browse:tag-schemas-failed", CommandError.serializer())

    @JvmField
    public val BROWSE_ENGINES_REQUESTED: Channel<BrowseEnginesRequest> = Channel("browse:engines-requested", BrowseEnginesRequest.serializer())

    @JvmField
    public val BROWSE_ENGINES_RESULT: Channel<BrowseEnginesResult> = Channel("browse:engines-result", BrowseEnginesResult.serializer())

    @JvmField
    public val BROWSE_ENGINES_FAILED: Channel<CommandError> = Channel("browse:engines-failed", CommandError.serializer())

    @JvmField
    public val BROWSE_PROFILES_REQUESTED: Channel<BrowseProfilesRequest> = Channel("browse:profiles-requested", BrowseProfilesRequest.serializer())

    @JvmField
    public val BROWSE_PROFILES_RESULT: Channel<BrowseProfilesResult> = Channel("browse:profiles-result", BrowseProfilesResult.serializer())

    @JvmField
    public val BROWSE_PROFILES_FAILED: Channel<CommandError> = Channel("browse:profiles-failed", CommandError.serializer())

    @JvmField
    public val BROWSE_KB_REQUESTED: Channel<BrowseKbRequest> = Channel("browse:kb-requested", BrowseKbRequest.serializer())

    @JvmField
    public val BROWSE_KB_RESULT: Channel<BrowseKbResult> = Channel("browse:kb-result", BrowseKbResult.serializer())

    @JvmField
    public val BROWSE_KB_FAILED: Channel<CommandError> = Channel("browse:kb-failed", CommandError.serializer())

    @JvmField
    public val BROWSE_DIRECTORY_REQUESTED: Channel<BrowseDirectoryRequest> = Channel("browse:directory-requested", BrowseDirectoryRequest.serializer())

    @JvmField
    public val BROWSE_DIRECTORY_RESULT: Channel<BrowseDirectoryResult> = Channel("browse:directory-result", BrowseDirectoryResult.serializer())

    @JvmField
    public val BROWSE_DIRECTORY_FAILED: Channel<BrowseDirectoryFailed> = Channel("browse:directory-failed", BrowseDirectoryFailed.serializer())

    @JvmField
    public val BROWSE_CONVERSATIONS_REQUESTED: Channel<BrowseConversationsRequest> = Channel("browse:conversations-requested", BrowseConversationsRequest.serializer())

    @JvmField
    public val BROWSE_CONVERSATIONS_RESULT: Channel<BrowseConversationsResult> = Channel("browse:conversations-result", BrowseConversationsResult.serializer())

    @JvmField
    public val BROWSE_CONVERSATIONS_FAILED: Channel<CommandError> = Channel("browse:conversations-failed", CommandError.serializer())

    @JvmField
    public val BROWSE_CLICK: Channel<BrowseClickEvent> = Channel("browse:click", BrowseClickEvent.serializer())

    @JvmField
    public val BROWSE_RESOURCE_OPEN: Channel<BrowseResourceOpenEvent> = Channel("browse:resource-open", BrowseResourceOpenEvent.serializer())

    @JvmField
    public val BROWSE_RESOURCE_VIEWED: Channel<BrowseResourceViewedEvent> = Channel("browse:resource-viewed", BrowseResourceViewedEvent.serializer())

    @JvmField
    public val BROWSE_ENTITY_TYPE_CLICKED: Channel<BrowseEntityTypeClickedEvent> = Channel("browse:entity-type-clicked", BrowseEntityTypeClickedEvent.serializer())

    @JvmField
    public val PANEL_TOGGLE: Channel<BrowsePanelToggleEvent> = Channel("panel:toggle", BrowsePanelToggleEvent.serializer())

    @JvmField
    public val PANEL_OPEN: Channel<BrowsePanelOpenEvent> = Channel("panel:open", BrowsePanelOpenEvent.serializer())

    @JvmField
    public val PANEL_CLOSE: Channel<EmptyObject> = Channel("panel:close", EmptyObject.serializer())

    @JvmField
    public val SHELL_SIDEBAR_TOGGLE: Channel<EmptyObject> = Channel("shell:sidebar-toggle", EmptyObject.serializer())

    @JvmField
    public val TABS_CLOSE: Channel<BrowseResourceCloseEvent> = Channel("tabs:close", BrowseResourceCloseEvent.serializer())

    @JvmField
    public val TABS_REORDER: Channel<BrowseResourceReorderEvent> = Channel("tabs:reorder", BrowseResourceReorderEvent.serializer())

    @JvmField
    public val NAV_LINK_CLICKED: Channel<BrowseLinkClickedEvent> = Channel("nav:link-clicked", BrowseLinkClickedEvent.serializer())

    @JvmField
    public val NAV_PUSH: Channel<BrowseRouterPushEvent> = Channel("nav:push", BrowseRouterPushEvent.serializer())

    @JvmField
    public val NAV_EXTERNAL: Channel<BrowseExternalNavigateEvent> = Channel("nav:external", BrowseExternalNavigateEvent.serializer())

    @JvmField
    public val BECKON_HOVER: Channel<BeckonHoverEvent> = Channel("beckon:hover", BeckonHoverEvent.serializer())

    @JvmField
    public val BECKON_FOCUS: Channel<BeckonFocusEvent> = Channel("beckon:focus", BeckonFocusEvent.serializer())

    @JvmField
    public val BECKON_SPARKLE: Channel<BeckonSparkleEvent> = Channel("beckon:sparkle", BeckonSparkleEvent.serializer())

    @JvmField
    public val JOB_ASSIGNED: ScopedChannel<StoredEventResponse> = ScopedChannel("job:assigned", StoredEventResponse.serializer())

    @JvmField
    public val JOB_CANCEL_ACCEPTED: ScopedChannel<StoredEventResponse> = ScopedChannel("job:cancel-accepted", StoredEventResponse.serializer())

    @JvmField
    public val JOB_RELEASED: ScopedChannel<StoredEventResponse> = ScopedChannel("job:released", StoredEventResponse.serializer())

    @JvmField
    public val JOB_COMPLETED: ScopedChannel<StoredEventResponse> = ScopedChannel("job:completed", StoredEventResponse.serializer())

    @JvmField
    public val JOB_FAILED: ScopedChannel<StoredEventResponse> = ScopedChannel("job:failed", StoredEventResponse.serializer())

    @JvmField
    public val JOB_CANCELLED: ScopedChannel<StoredEventResponse> = ScopedChannel("job:cancelled", StoredEventResponse.serializer())

    @JvmField
    public val JOB_APPEND: Channel<JobAppendCommand> = Channel("job:append", JobAppendCommand.serializer())

    @JvmField
    public val JOB_APPEND_OK: Channel<JobAppendOk> = Channel("job:append-ok", JobAppendOk.serializer())

    @JvmField
    public val JOB_APPEND_FAILED: Channel<CommandError> = Channel("job:append-failed", CommandError.serializer())

    @JvmField
    public val JOB_REPORT_PROGRESS: Channel<JobReportProgressCommand> = Channel("job:report-progress", JobReportProgressCommand.serializer())

    @JvmField
    public val JOB_CHECKPOINT: Channel<JobCheckpointCommand> = Channel("job:checkpoint", JobCheckpointCommand.serializer())

    @JvmField
    public val JOB_ANNOUNCE: Channel<JobAnnouncement> = Channel("job:announce", JobAnnouncement.serializer())

    @JvmField
    public val JOB_STATUS_REQUESTED: Channel<JobStatusRequest> = Channel("job:status-requested", JobStatusRequest.serializer())

    @JvmField
    public val JOB_LIST_REQUESTED: Channel<JobListRequest> = Channel("job:list-requested", JobListRequest.serializer())

    @JvmField
    public val JOB_CREATE: Channel<JobCreateCommand> = Channel("job:create", JobCreateCommand.serializer())

    @JvmField
    public val JOB_ASK: Channel<JobAskCommand> = Channel("job:ask", JobAskCommand.serializer())

    @JvmField
    public val JOB_TAKE: Channel<JobTakeCommand> = Channel("job:take", JobTakeCommand.serializer())

    @JvmField
    public val JOB_CLAIM: Channel<JobClaimCommand> = Channel("job:claim", JobClaimCommand.serializer())

    @JvmField
    public val JOB_SETTLE: Channel<JobSettleCommand> = Channel("job:settle", JobSettleCommand.serializer())

    @JvmField
    public val JOB_CANCEL_REQUESTED: Channel<JobCancelRequest> = Channel("job:cancel-requested", JobCancelRequest.serializer())

    @JvmField
    public val JOB_REGISTER_WORKERS: Channel<JobRegisterWorkersCommand> = Channel("job:register-workers", JobRegisterWorkersCommand.serializer())

    @JvmField
    public val JOB_WORKERS_REQUESTED: Channel<JobWorkersRequest> = Channel("job:workers-requested", JobWorkersRequest.serializer())

    @JvmField
    public val JOB_STATUS_RESULT: Channel<JobStatusResult> = Channel("job:status-result", JobStatusResult.serializer())

    @JvmField
    public val JOB_STATUS_FAILED: Channel<CommandError> = Channel("job:status-failed", CommandError.serializer())

    @JvmField
    public val JOB_LIST_RESULT: Channel<JobListResult> = Channel("job:list-result", JobListResult.serializer())

    @JvmField
    public val JOB_LIST_FAILED: Channel<CommandError> = Channel("job:list-failed", CommandError.serializer())

    @JvmField
    public val JOB_CREATED: Channel<JobCreatedResult> = Channel("job:created", JobCreatedResult.serializer())

    @JvmField
    public val JOB_CREATE_FAILED: Channel<CommandError> = Channel("job:create-failed", CommandError.serializer())

    @JvmField
    public val JOB_ASK_OK: Channel<JobCreatedResult> = Channel("job:ask-ok", JobCreatedResult.serializer())

    @JvmField
    public val JOB_ASK_FAILED: Channel<CommandError> = Channel("job:ask-failed", CommandError.serializer())

    @JvmField
    public val JOB_TAKE_OK: Channel<JobTakeResult> = Channel("job:take-ok", JobTakeResult.serializer())

    @JvmField
    public val JOB_TAKE_FAILED: Channel<CommandError> = Channel("job:take-failed", CommandError.serializer())

    @JvmField
    public val JOB_CLAIMED: Channel<JobClaimedResult> = Channel("job:claimed", JobClaimedResult.serializer())

    @JvmField
    public val JOB_CLAIM_FAILED: Channel<CommandError> = Channel("job:claim-failed", CommandError.serializer())

    @JvmField
    public val JOB_SETTLE_OK: Channel<JobSettleResult> = Channel("job:settle-ok", JobSettleResult.serializer())

    @JvmField
    public val JOB_SETTLE_FAILED: Channel<CommandError> = Channel("job:settle-failed", CommandError.serializer())

    @JvmField
    public val JOB_CANCEL_OK: Channel<JobCancelResult> = Channel("job:cancel-ok", JobCancelResult.serializer())

    @JvmField
    public val JOB_CANCEL_FAILED: Channel<CommandError> = Channel("job:cancel-failed", CommandError.serializer())

    @JvmField
    public val JOB_REGISTER_WORKERS_OK: Channel<JobRegisterWorkersResult> = Channel("job:register-workers-ok", JobRegisterWorkersResult.serializer())

    @JvmField
    public val JOB_REGISTER_WORKERS_FAILED: Channel<CommandError> = Channel("job:register-workers-failed", CommandError.serializer())

    @JvmField
    public val JOB_WORKERS_RESULT: Channel<JobWorkersResult> = Channel("job:workers-result", JobWorkersResult.serializer())

    @JvmField
    public val JOB_WORKERS_FAILED: Channel<CommandError> = Channel("job:workers-failed", CommandError.serializer())

    @JvmField
    public val CONVERSATION_RUN_STARTED: Channel<StoredEventResponse> = Channel("conversation:run-started", StoredEventResponse.serializer())

    @JvmField
    public val CONVERSATION_TOOLS_CALLED: Channel<StoredEventResponse> = Channel("conversation:tools-called", StoredEventResponse.serializer())

    @JvmField
    public val CONVERSATION_TOOL_RETURNED: Channel<StoredEventResponse> = Channel("conversation:tool-returned", StoredEventResponse.serializer())

    @JvmField
    public val CONVERSATION_RUN_ENDED: Channel<StoredEventResponse> = Channel("conversation:run-ended", StoredEventResponse.serializer())

    @JvmField
    public val CONVERSATION_START_RUN: Channel<ConversationStartRunCommand> = Channel("conversation:start-run", ConversationStartRunCommand.serializer())

    @JvmField
    public val CONVERSATION_START_RUN_OK: Channel<EmptyObject> = Channel("conversation:start-run-ok", EmptyObject.serializer())

    @JvmField
    public val CONVERSATION_START_RUN_FAILED: Channel<CommandError> = Channel("conversation:start-run-failed", CommandError.serializer())

    @JvmField
    public val CONVERSATION_CALL_TOOLS: Channel<ConversationCallToolsCommand> = Channel("conversation:call-tools", ConversationCallToolsCommand.serializer())

    @JvmField
    public val CONVERSATION_CALL_TOOLS_OK: Channel<EmptyObject> = Channel("conversation:call-tools-ok", EmptyObject.serializer())

    @JvmField
    public val CONVERSATION_CALL_TOOLS_FAILED: Channel<CommandError> = Channel("conversation:call-tools-failed", CommandError.serializer())

    @JvmField
    public val CONVERSATION_RETURN_TOOL: Channel<ConversationReturnToolCommand> = Channel("conversation:return-tool", ConversationReturnToolCommand.serializer())

    @JvmField
    public val CONVERSATION_RETURN_TOOL_OK: Channel<EmptyObject> = Channel("conversation:return-tool-ok", EmptyObject.serializer())

    @JvmField
    public val CONVERSATION_RETURN_TOOL_FAILED: Channel<CommandError> = Channel("conversation:return-tool-failed", CommandError.serializer())

    @JvmField
    public val CONVERSATION_END_RUN: Channel<ConversationEndRunCommand> = Channel("conversation:end-run", ConversationEndRunCommand.serializer())

    @JvmField
    public val CONVERSATION_END_RUN_OK: Channel<EmptyObject> = Channel("conversation:end-run-ok", EmptyObject.serializer())

    @JvmField
    public val CONVERSATION_END_RUN_FAILED: Channel<CommandError> = Channel("conversation:end-run-failed", CommandError.serializer())

    /**
     * Emitted by the Weaver after applying an event (or a batch's last event)
     * for a resource to the graph. `sequenceNumber` is the resource-stream
     * sequence of the last applied event. Folded by the Librarian's
     * `WeaveProgress` into a process-local applied map that its `when_applied`
     * barrier awaits. The Weaver runs as its own process, so the signal reaches
     * the fold over the bus.
     */
    @JvmField
    public val WEAVE_APPLIED: Channel<WeaveApplied> = Channel("weave:applied", WeaveApplied.serializer())

    @JvmField
    public val SMELT_SETTLED: Channel<SmeltSettled> = Channel("smelt:settled", SmeltSettled.serializer())

    @JvmField
    public val WEAVE_REBUILD: Channel<WeaveRebuildCommand> = Channel("weave:rebuild", WeaveRebuildCommand.serializer())

    @JvmField
    public val WEAVE_REBUILD_OK: Channel<EmptyObject> = Channel("weave:rebuild-ok", EmptyObject.serializer())

    @JvmField
    public val WEAVE_REBUILD_FAILED: Channel<CommandError> = Channel("weave:rebuild-failed", CommandError.serializer())

    @JvmField
    public val SETTINGS_THEME_CHANGED: Channel<SettingsThemeChangedEvent> = Channel("settings:theme-changed", SettingsThemeChangedEvent.serializer())

    @JvmField
    public val SETTINGS_LINE_NUMBERS_TOGGLED: Channel<EmptyObject> = Channel("settings:line-numbers-toggled", EmptyObject.serializer())

    @JvmField
    public val SETTINGS_LOCALE_CHANGED: Channel<SettingsLocaleChangedEvent> = Channel("settings:locale-changed", SettingsLocaleChangedEvent.serializer())

    @JvmField
    public val SETTINGS_HOVER_DELAY_CHANGED: Channel<SettingsHoverDelayChangedEvent> = Channel("settings:hover-delay-changed", SettingsHoverDelayChangedEvent.serializer())

    /**
     * Written by the `/bus/subscribe` handler when a scoped entry carries no
     * `lastEventId`, and when it cannot be honoured — the watermark is
     * unparseable or names another scope, the record no longer holds the events
     * after it, or the record could not be read. The client falls back to
     * invalidating what it caches for that scope and re-reading it.
     */
    @JvmField
    public val BUS_RESUME_GAP: Channel<BusResumeGap> = Channel("bus:resume-gap", BusResumeGap.serializer())

    @JvmField
    public val SESSION_JOINED: Channel<SessionJoinedEvent> = Channel("session:joined", SessionJoinedEvent.serializer())

    @JvmField
    public val SESSION_LEFT: Channel<SessionLeftEvent> = Channel("session:left", SessionLeftEvent.serializer())
}

/** Every channel's name, in the registry's order. */
@Generated
public val CHANNEL_NAMES: List<String> = listOf("yield:created", "yield:cloned", "yield:updated", "yield:moved", "yield:representation-added", "yield:representation-removed", "yield:turn-added", "yield:create", "yield:clone-persist", "yield:update", "yield:clone", "yield:clone-token-requested", "yield:clone-resource-requested", "yield:clone-create", "yield:create-ok", "yield:create-failed", "yield:clone-persist-ok", "yield:clone-persist-failed", "yield:update-ok", "yield:update-failed", "yield:clone-token-generated", "yield:clone-token-failed", "yield:clone-resource-result", "yield:clone-resource-failed", "yield:clone-created", "yield:clone-create-failed", "yield:add-turn", "yield:add-turn-ok", "yield:add-turn-failed", "mark:added", "mark:removed", "mark:body-updated", "mark:entity-tag-added", "mark:entity-tag-removed", "mark:archived", "mark:unarchived", "mark:conversation-named", "mark:create-request", "mark:delete", "mark:update-body", "mark:archive", "mark:unarchive", "mark:update-entity-types", "mark:create-ok", "mark:create-failed", "mark:commit", "mark:commit-ok", "mark:commit-failed", "mark:delete-ok", "mark:delete-failed", "mark:archive-ok", "mark:archive-failed", "mark:unarchive-ok", "mark:unarchive-failed", "mark:update-entity-types-ok", "mark:update-entity-types-failed", "mark:name-conversation", "mark:name-conversation-ok", "mark:name-conversation-failed", "mark:body-update-failed", "mark:requested", "mark:submit", "mark:create-error", "mark:delete-error", "bind:body-error", "frame:entity-type-added", "frame:tag-schema-added", "frame:add-entity-type", "frame:add-tag-schema", "frame:entity-type-add-ok", "frame:entity-type-add-failed", "frame:tag-schema-add-ok", "frame:tag-schema-add-failed", "principal:profiled", "principal:profile", "bind:initiate", "bind:update-body", "bind:body-updated", "bind:body-update-failed", "match:search-requested", "match:search-results", "match:search-failed", "match:resources-requested", "match:resources-result", "match:resources-failed", "match:limits-requested", "match:limits-result", "match:limits-failed", "gather:requested", "gather:complete", "gather:failed", "gather:resource-requested", "gather:resource-complete", "gather:resource-failed", "gather:summary-requested", "gather:summary-result", "gather:summary-failed", "gather:referenced-by-requested", "gather:referenced-by-result", "gather:referenced-by-failed", "gather:limits-requested", "gather:limits-result", "gather:limits-failed", "browse:resource-requested", "browse:resource-result", "browse:resource-failed", "browse:resources-requested", "browse:resources-result", "browse:resources-failed", "browse:annotation-requested", "browse:annotation-result", "browse:annotation-failed", "browse:events-requested", "browse:events-result", "browse:events-failed", "browse:annotation-history-requested", "browse:annotation-history-result", "browse:annotation-history-failed", "browse:entity-types-requested", "browse:entity-types-result", "browse:entity-types-failed", "browse:tag-schemas-requested", "browse:tag-schemas-result", "browse:tag-schemas-failed", "browse:engines-requested", "browse:engines-result", "browse:engines-failed", "browse:profiles-requested", "browse:profiles-result", "browse:profiles-failed", "browse:kb-requested", "browse:kb-result", "browse:kb-failed", "browse:directory-requested", "browse:directory-result", "browse:directory-failed", "browse:conversations-requested", "browse:conversations-result", "browse:conversations-failed", "browse:click", "browse:resource-open", "browse:resource-viewed", "browse:entity-type-clicked", "panel:toggle", "panel:open", "panel:close", "shell:sidebar-toggle", "tabs:close", "tabs:reorder", "nav:link-clicked", "nav:push", "nav:external", "beckon:hover", "beckon:focus", "beckon:sparkle", "job:assigned", "job:cancel-accepted", "job:released", "job:completed", "job:failed", "job:cancelled", "job:append", "job:append-ok", "job:append-failed", "job:report-progress", "job:checkpoint", "job:announce", "job:status-requested", "job:list-requested", "job:create", "job:ask", "job:take", "job:claim", "job:settle", "job:cancel-requested", "job:register-workers", "job:workers-requested", "job:status-result", "job:status-failed", "job:list-result", "job:list-failed", "job:created", "job:create-failed", "job:ask-ok", "job:ask-failed", "job:take-ok", "job:take-failed", "job:claimed", "job:claim-failed", "job:settle-ok", "job:settle-failed", "job:cancel-ok", "job:cancel-failed", "job:register-workers-ok", "job:register-workers-failed", "job:workers-result", "job:workers-failed", "conversation:run-started", "conversation:tools-called", "conversation:tool-returned", "conversation:run-ended", "conversation:start-run", "conversation:start-run-ok", "conversation:start-run-failed", "conversation:call-tools", "conversation:call-tools-ok", "conversation:call-tools-failed", "conversation:return-tool", "conversation:return-tool-ok", "conversation:return-tool-failed", "conversation:end-run", "conversation:end-run-ok", "conversation:end-run-failed", "weave:applied", "smelt:settled", "weave:rebuild", "weave:rebuild-ok", "weave:rebuild-failed", "settings:theme-changed", "settings:line-numbers-toggled", "settings:locale-changed", "settings:hover-delay-changed", "bus:resume-gap", "session:joined", "session:left")

/** What a full client gives its transport to name on no scope: the channels every client hears, and every operation's reply channels. */
@Generated
public val BRIDGED_CHANNELS: List<String> = listOf("yield:created", "yield:cloned", "yield:updated", "yield:moved", "yield:turn-added", "yield:create-ok", "yield:create-failed", "yield:clone-persist-ok", "yield:clone-persist-failed", "yield:update-ok", "yield:update-failed", "yield:clone-token-generated", "yield:clone-token-failed", "yield:clone-resource-result", "yield:clone-resource-failed", "yield:clone-created", "yield:clone-create-failed", "yield:add-turn-ok", "yield:add-turn-failed", "mark:conversation-named", "mark:create-ok", "mark:create-failed", "mark:commit-ok", "mark:commit-failed", "mark:delete-ok", "mark:delete-failed", "mark:archive-ok", "mark:archive-failed", "mark:unarchive-ok", "mark:unarchive-failed", "mark:update-entity-types-ok", "mark:update-entity-types-failed", "mark:name-conversation-ok", "mark:name-conversation-failed", "frame:entity-type-added", "frame:tag-schema-added", "frame:entity-type-add-ok", "frame:entity-type-add-failed", "frame:tag-schema-add-ok", "frame:tag-schema-add-failed", "bind:body-updated", "bind:body-update-failed", "match:search-results", "match:search-failed", "match:resources-result", "match:resources-failed", "match:limits-result", "match:limits-failed", "gather:complete", "gather:failed", "gather:resource-complete", "gather:resource-failed", "gather:summary-result", "gather:summary-failed", "gather:referenced-by-result", "gather:referenced-by-failed", "gather:limits-result", "gather:limits-failed", "browse:resource-result", "browse:resource-failed", "browse:resources-result", "browse:resources-failed", "browse:annotation-result", "browse:annotation-failed", "browse:events-result", "browse:events-failed", "browse:annotation-history-result", "browse:annotation-history-failed", "browse:entity-types-result", "browse:entity-types-failed", "browse:tag-schemas-result", "browse:tag-schemas-failed", "browse:engines-result", "browse:engines-failed", "browse:profiles-result", "browse:profiles-failed", "browse:kb-result", "browse:kb-failed", "browse:directory-result", "browse:directory-failed", "browse:conversations-result", "browse:conversations-failed", "browse:click", "browse:resource-open", "browse:resource-viewed", "beckon:focus", "beckon:sparkle", "job:append-ok", "job:append-failed", "job:announce", "job:status-result", "job:status-failed", "job:list-result", "job:list-failed", "job:created", "job:create-failed", "job:ask-ok", "job:ask-failed", "job:take-ok", "job:take-failed", "job:claimed", "job:claim-failed", "job:settle-ok", "job:settle-failed", "job:cancel-ok", "job:cancel-failed", "job:register-workers-ok", "job:register-workers-failed", "job:workers-result", "job:workers-failed", "conversation:run-started", "conversation:run-ended", "conversation:start-run-ok", "conversation:start-run-failed", "conversation:call-tools-ok", "conversation:call-tools-failed", "conversation:return-tool-ok", "conversation:return-tool-failed", "conversation:end-run-ok", "conversation:end-run-failed", "smelt:settled", "weave:rebuild-ok", "weave:rebuild-failed", "bus:resume-gap", "session:joined", "session:left")

/** The channels a resource's scope carries. */
@Generated
public val RESOURCE_SCOPED_CHANNELS: List<String> = listOf("yield:representation-added", "yield:representation-removed", "mark:added", "mark:removed", "mark:body-updated", "mark:entity-tag-added", "mark:entity-tag-removed", "mark:archived", "mark:unarchived", "job:assigned", "job:cancel-accepted", "job:released", "job:completed", "job:failed", "job:cancelled")

/** The type of every event of the record. */
internal val PERSISTED: List<String> = listOf("yield:created", "yield:cloned", "yield:updated", "yield:moved", "yield:representation-added", "yield:representation-removed", "yield:turn-added", "mark:added", "mark:removed", "mark:body-updated", "mark:entity-tag-added", "mark:entity-tag-removed", "mark:archived", "mark:unarchived", "mark:conversation-named", "frame:entity-type-added", "frame:tag-schema-added", "principal:profiled", "job:assigned", "job:cancel-accepted", "job:released", "job:completed", "job:failed", "job:cancelled", "conversation:run-started", "conversation:tools-called", "conversation:tool-returned", "conversation:run-ended")

/** The facts of a channel: what Protocol's bus registry states of it, how it is delivered, and the stamps its payload declares. */
@Generated
public data class ChannelFacts(
    /** What its payload is. */
    public val shape: ChannelShape,
    /** The component a payload emitted on it is validated against; absent where it is validated against none. Having one does not say that it may be emitted: the gateway asks who may emit it first. */
    public val validate: String?,
    /** Absent on an operation's channel, and on one that never crosses the wire. */
    public val kind: ChannelKind?,
    /** Absent on an operation's channel, and on one that never crosses the wire. Absent does not mean one receiver. */
    public val audience: ChannelAudience?,
    /** Absent on every channel but a request and a command, which ask the knowledge base to act: a reply and an event report what has already happened. Absent does not mean it only reads. */
    public val effect: ChannelEffect?,
    /** Whether it never crosses the wire. */
    public val inProcess: Boolean,
    /** Who may emit it through the gateway, as the registry's `mayEmit` decides. The gateway refuses an emit from anyone else, before it reads the payload. Whether one request is granted is the answering service's, which may still refuse it. */
    public val mayEmit: MayEmit,
    /** Whether its emitter may say what they did it with, in the payload's `instrument`. A stored event has an instrument of its own, which this is not about. */
    public val instrument: Boolean,
    /** Absent exactly when the channel never crosses the wire. */
    public val delivery: ChannelDelivery?,
    /** The stamp a gateway puts on a payload (`_userId`), where its payload's schema declares it. Elsewhere it is the bus's, not the payload's, and is left out of what a reader is given. */
    public val stamps: List<String>,
)

/** What a channel's payload is. A component is a schema of Protocol's. Package xynolog.types has its type under the same name. */
@Generated
public sealed interface ChannelShape {
    /** A component. */
    @Generated
    public data class Schema(
        /** The component's name. */
        public val component: String,
    ) : ChannelShape

    /** An object whose `response` is a component. Its type is `Response`. */
    @Generated
    public data class Envelope(
        /** The component's name. */
        public val component: String,
    ) : ChannelShape

    /** A stored event: the channel carries an event of the record. */
    @Generated
    public data class StoredEvent(
        /** The component of the event's own payload. */
        public val payload: String,
        /** Whether it is published with the annotation it changed, as the view then holds it, in the event's `annotation`. That may be absent: one the view does not hold is left out, and an event sent again never has it. */
        public val enriched: Boolean,
        /** The stream it is recorded in. */
        public val stream: RecordStream,
    ) : ChannelShape

    /** Nothing. */
    @Generated
    public data object Void : ChannelShape

    /** An empty object. */
    @Generated
    public data object Empty : ChannelShape
}

/** The stream of the record that an event is in. */
@Generated
public data class RecordStream(
    /** What it is of. */
    public val kind: RecordStreamKind,
    /** The member of the stored event that says which one, as a JSON Pointer; absent where the record has one stream of the kind. */
    public val namedBy: String?,
)

/** What a stream of the record is of. */
@Generated
public enum class RecordStreamKind {
    /** One resource: its own stream. */
    Resource,

    /** The knowledge base's vocabulary. */
    Vocabulary,

    /** One principal: its own stream. */
    Principal,

    /** One conversation: its own stream. */
    Conversation,
}

/** What a channel that crosses the wire outside any operation is for. */
@Generated
public enum class ChannelKind {
    /** A directive to the one handler that owns it. No reply. */
    Command,

    /** A fact, announced after it happened. No reply. */
    Event,
}

/** Who receives a channel that crosses the wire outside any operation. */
@Generated
public enum class ChannelAudience {
    /** Every full client subscribes to it. */
    Everyone,

    /** The clients that hold its resource's scope. A client that names the channel on no scope hears it too. */
    Scoped,

    /** Only a client that names it: a worker, a service or the gateway. */
    Declared,
}

/** What emitting a channel does to the knowledge base. */
@Generated
public enum class ChannelEffect {
    /** It changes it. */
    Writes,

    /** It only asks it something. */
    Reads,
}

/** What a subscriber is promised about a frame on a channel when its stream drops (protocol/contract/TRANSPORT-CONTRACT.md § Delivery). */
@Generated
public enum class ChannelDelivery {
    /** An event of the record, to a subscriber that holds its resource's scope. What it missed is sent again while the record holds it, and where it cannot be, `bus:resume-gap` says so on that scope. The event is published with no scope too, and nothing replays that copy. */
    Positioned,

    /** The reply to a request, routed to the client that asked, and sent again while it is retained. */
    Correlated,

    /** Every other frame. Nothing replays it. */
    Passing,
}

/** Who may emit a channel through the gateway's `POST /bus/emit` (protocol/contract/RBAC.md § Who may emit a channel). */
@Generated
public sealed interface MayEmit {
    /** Any principal. */
    @Generated
    public data object Anyone : MayEmit

    /** A principal whose token carries this role. */
    @Generated
    public data class Role(
        /** The role, as a token names it. */
        public val role: String,
    ) : MayEmit

    /** No principal: the channel never leaves a process, or the gateway publishes it itself. */
    @Generated
    public data object Nobody : MayEmit
}

/** Each channel's facts, by its name. */
@Generated
public val CHANNEL_FACTS: Map<String, ChannelFacts> = mapOf(
    "yield:created" to ChannelFacts(
        shape = ChannelShape.StoredEvent(payload = "ResourceCreatedPayload", enriched = false, stream = RecordStream(RecordStreamKind.Resource, "/resourceId")),
        validate = null,
        kind = ChannelKind.Event,
        audience = ChannelAudience.Everyone,
        effect = null,
        inProcess = false,
        mayEmit = MayEmit.Role("xynolog-service"),
        instrument = false,
        delivery = ChannelDelivery.Passing,
        stamps = emptyList(),
    ),
    "yield:cloned" to ChannelFacts(
        shape = ChannelShape.StoredEvent(payload = "ResourceClonedPayload", enriched = false, stream = RecordStream(RecordStreamKind.Resource, "/resourceId")),
        validate = null,
        kind = ChannelKind.Event,
        audience = ChannelAudience.Everyone,
        effect = null,
        inProcess = false,
        mayEmit = MayEmit.Role("xynolog-service"),
        instrument = false,
        delivery = ChannelDelivery.Passing,
        stamps = emptyList(),
    ),
    "yield:updated" to ChannelFacts(
        shape = ChannelShape.StoredEvent(payload = "ResourceUpdatedPayload", enriched = false, stream = RecordStream(RecordStreamKind.Resource, "/resourceId")),
        validate = null,
        kind = ChannelKind.Event,
        audience = ChannelAudience.Everyone,
        effect = null,
        inProcess = false,
        mayEmit = MayEmit.Role("xynolog-service"),
        instrument = false,
        delivery = ChannelDelivery.Passing,
        stamps = emptyList(),
    ),
    "yield:moved" to ChannelFacts(
        shape = ChannelShape.StoredEvent(payload = "ResourceMovedPayload", enriched = false, stream = RecordStream(RecordStreamKind.Resource, "/resourceId")),
        validate = null,
        kind = ChannelKind.Event,
        audience = ChannelAudience.Everyone,
        effect = null,
        inProcess = false,
        mayEmit = MayEmit.Role("xynolog-service"),
        instrument = false,
        delivery = ChannelDelivery.Passing,
        stamps = emptyList(),
    ),
    "yield:representation-added" to ChannelFacts(
        shape = ChannelShape.StoredEvent(payload = "RepresentationAddedPayload", enriched = false, stream = RecordStream(RecordStreamKind.Resource, "/resourceId")),
        validate = null,
        kind = ChannelKind.Event,
        audience = ChannelAudience.Scoped,
        effect = null,
        inProcess = false,
        mayEmit = MayEmit.Role("xynolog-service"),
        instrument = false,
        delivery = ChannelDelivery.Positioned,
        stamps = emptyList(),
    ),
    "yield:representation-removed" to ChannelFacts(
        shape = ChannelShape.StoredEvent(payload = "RepresentationRemovedPayload", enriched = false, stream = RecordStream(RecordStreamKind.Resource, "/resourceId")),
        validate = null,
        kind = ChannelKind.Event,
        audience = ChannelAudience.Scoped,
        effect = null,
        inProcess = false,
        mayEmit = MayEmit.Role("xynolog-service"),
        instrument = false,
        delivery = ChannelDelivery.Positioned,
        stamps = emptyList(),
    ),
    "yield:turn-added" to ChannelFacts(
        shape = ChannelShape.StoredEvent(payload = "TurnAddedPayload", enriched = false, stream = RecordStream(RecordStreamKind.Conversation, "/payload/conversationId")),
        validate = null,
        kind = ChannelKind.Event,
        audience = ChannelAudience.Everyone,
        effect = null,
        inProcess = false,
        mayEmit = MayEmit.Role("xynolog-service"),
        instrument = false,
        delivery = ChannelDelivery.Passing,
        stamps = emptyList(),
    ),
    "yield:create" to ChannelFacts(
        shape = ChannelShape.Schema("YieldCreateCommand"),
        validate = "YieldCreateCommand",
        kind = null,
        audience = null,
        effect = ChannelEffect.Writes,
        inProcess = false,
        mayEmit = MayEmit.Anyone,
        instrument = true,
        delivery = ChannelDelivery.Passing,
        stamps = listOf("_userId"),
    ),
    "yield:clone-persist" to ChannelFacts(
        shape = ChannelShape.Schema("YieldClonePersistCommand"),
        validate = "YieldClonePersistCommand",
        kind = null,
        audience = null,
        effect = ChannelEffect.Writes,
        inProcess = false,
        mayEmit = MayEmit.Anyone,
        instrument = true,
        delivery = ChannelDelivery.Passing,
        stamps = listOf("_userId"),
    ),
    "yield:update" to ChannelFacts(
        shape = ChannelShape.Schema("YieldUpdateCommand"),
        validate = "YieldUpdateCommand",
        kind = null,
        audience = null,
        effect = ChannelEffect.Writes,
        inProcess = false,
        mayEmit = MayEmit.Anyone,
        instrument = true,
        delivery = ChannelDelivery.Passing,
        stamps = listOf("_userId"),
    ),
    "yield:clone" to ChannelFacts(
        shape = ChannelShape.Void,
        validate = null,
        kind = null,
        audience = null,
        effect = null,
        inProcess = true,
        mayEmit = MayEmit.Nobody,
        instrument = false,
        delivery = null,
        stamps = emptyList(),
    ),
    "yield:clone-token-requested" to ChannelFacts(
        shape = ChannelShape.Schema("YieldCloneTokenRequest"),
        validate = "YieldCloneTokenRequest",
        kind = null,
        audience = null,
        effect = ChannelEffect.Reads,
        inProcess = false,
        mayEmit = MayEmit.Anyone,
        instrument = false,
        delivery = ChannelDelivery.Passing,
        stamps = emptyList(),
    ),
    "yield:clone-resource-requested" to ChannelFacts(
        shape = ChannelShape.Schema("YieldCloneResourceRequest"),
        validate = "YieldCloneResourceRequest",
        kind = null,
        audience = null,
        effect = ChannelEffect.Reads,
        inProcess = false,
        mayEmit = MayEmit.Anyone,
        instrument = false,
        delivery = ChannelDelivery.Passing,
        stamps = emptyList(),
    ),
    "yield:clone-create" to ChannelFacts(
        shape = ChannelShape.Schema("YieldCloneCreateCommand"),
        validate = "YieldCloneCreateCommand",
        kind = null,
        audience = null,
        effect = ChannelEffect.Writes,
        inProcess = false,
        mayEmit = MayEmit.Anyone,
        instrument = true,
        delivery = ChannelDelivery.Passing,
        stamps = listOf("_userId"),
    ),
    "yield:create-ok" to ChannelFacts(
        shape = ChannelShape.Schema("YieldCreateOk"),
        validate = "YieldCreateOk",
        kind = null,
        audience = null,
        effect = null,
        inProcess = false,
        mayEmit = MayEmit.Role("xynolog-service"),
        instrument = false,
        delivery = ChannelDelivery.Correlated,
        stamps = emptyList(),
    ),
    "yield:create-failed" to ChannelFacts(
        shape = ChannelShape.Schema("CommandError"),
        validate = "CommandError",
        kind = null,
        audience = null,
        effect = null,
        inProcess = false,
        mayEmit = MayEmit.Role("xynolog-service"),
        instrument = false,
        delivery = ChannelDelivery.Correlated,
        stamps = emptyList(),
    ),
    "yield:clone-persist-ok" to ChannelFacts(
        shape = ChannelShape.Schema("YieldClonePersistOk"),
        validate = "YieldClonePersistOk",
        kind = null,
        audience = null,
        effect = null,
        inProcess = false,
        mayEmit = MayEmit.Role("xynolog-service"),
        instrument = false,
        delivery = ChannelDelivery.Correlated,
        stamps = emptyList(),
    ),
    "yield:clone-persist-failed" to ChannelFacts(
        shape = ChannelShape.Schema("CommandError"),
        validate = null,
        kind = null,
        audience = null,
        effect = null,
        inProcess = false,
        mayEmit = MayEmit.Role("xynolog-service"),
        instrument = false,
        delivery = ChannelDelivery.Correlated,
        stamps = emptyList(),
    ),
    "yield:update-ok" to ChannelFacts(
        shape = ChannelShape.Schema("YieldUpdateOk"),
        validate = "YieldUpdateOk",
        kind = null,
        audience = null,
        effect = null,
        inProcess = false,
        mayEmit = MayEmit.Role("xynolog-service"),
        instrument = false,
        delivery = ChannelDelivery.Correlated,
        stamps = emptyList(),
    ),
    "yield:update-failed" to ChannelFacts(
        shape = ChannelShape.Schema("CommandError"),
        validate = null,
        kind = null,
        audience = null,
        effect = null,
        inProcess = false,
        mayEmit = MayEmit.Role("xynolog-service"),
        instrument = false,
        delivery = ChannelDelivery.Correlated,
        stamps = emptyList(),
    ),
    "yield:clone-token-generated" to ChannelFacts(
        shape = ChannelShape.Envelope("CloneResourceWithTokenResponse"),
        validate = null,
        kind = null,
        audience = null,
        effect = null,
        inProcess = false,
        mayEmit = MayEmit.Role("xynolog-service"),
        instrument = false,
        delivery = ChannelDelivery.Correlated,
        stamps = emptyList(),
    ),
    "yield:clone-token-failed" to ChannelFacts(
        shape = ChannelShape.Schema("CommandError"),
        validate = null,
        kind = null,
        audience = null,
        effect = null,
        inProcess = false,
        mayEmit = MayEmit.Role("xynolog-service"),
        instrument = false,
        delivery = ChannelDelivery.Correlated,
        stamps = emptyList(),
    ),
    "yield:clone-resource-result" to ChannelFacts(
        shape = ChannelShape.Envelope("GetResourceByTokenResponse"),
        validate = null,
        kind = null,
        audience = null,
        effect = null,
        inProcess = false,
        mayEmit = MayEmit.Role("xynolog-service"),
        instrument = false,
        delivery = ChannelDelivery.Correlated,
        stamps = emptyList(),
    ),
    "yield:clone-resource-failed" to ChannelFacts(
        shape = ChannelShape.Schema("CommandError"),
        validate = null,
        kind = null,
        audience = null,
        effect = null,
        inProcess = false,
        mayEmit = MayEmit.Role("xynolog-service"),
        instrument = false,
        delivery = ChannelDelivery.Correlated,
        stamps = emptyList(),
    ),
    "yield:clone-created" to ChannelFacts(
        shape = ChannelShape.Schema("YieldCloneCreated"),
        validate = "YieldCloneCreated",
        kind = null,
        audience = null,
        effect = null,
        inProcess = false,
        mayEmit = MayEmit.Role("xynolog-service"),
        instrument = false,
        delivery = ChannelDelivery.Correlated,
        stamps = emptyList(),
    ),
    "yield:clone-create-failed" to ChannelFacts(
        shape = ChannelShape.Schema("CommandError"),
        validate = null,
        kind = null,
        audience = null,
        effect = null,
        inProcess = false,
        mayEmit = MayEmit.Role("xynolog-service"),
        instrument = false,
        delivery = ChannelDelivery.Correlated,
        stamps = emptyList(),
    ),
    "yield:add-turn" to ChannelFacts(
        shape = ChannelShape.Schema("YieldAddTurnCommand"),
        validate = "YieldAddTurnCommand",
        kind = null,
        audience = null,
        effect = ChannelEffect.Writes,
        inProcess = false,
        mayEmit = MayEmit.Anyone,
        instrument = true,
        delivery = ChannelDelivery.Passing,
        stamps = listOf("_userId"),
    ),
    "yield:add-turn-ok" to ChannelFacts(
        shape = ChannelShape.Empty,
        validate = null,
        kind = null,
        audience = null,
        effect = null,
        inProcess = false,
        mayEmit = MayEmit.Role("xynolog-service"),
        instrument = false,
        delivery = ChannelDelivery.Correlated,
        stamps = emptyList(),
    ),
    "yield:add-turn-failed" to ChannelFacts(
        shape = ChannelShape.Schema("CommandError"),
        validate = "CommandError",
        kind = null,
        audience = null,
        effect = null,
        inProcess = false,
        mayEmit = MayEmit.Role("xynolog-service"),
        instrument = false,
        delivery = ChannelDelivery.Correlated,
        stamps = emptyList(),
    ),
    "mark:added" to ChannelFacts(
        shape = ChannelShape.StoredEvent(payload = "AnnotationAddedPayload", enriched = true, stream = RecordStream(RecordStreamKind.Resource, "/resourceId")),
        validate = null,
        kind = ChannelKind.Event,
        audience = ChannelAudience.Scoped,
        effect = null,
        inProcess = false,
        mayEmit = MayEmit.Role("xynolog-service"),
        instrument = false,
        delivery = ChannelDelivery.Positioned,
        stamps = emptyList(),
    ),
    "mark:removed" to ChannelFacts(
        shape = ChannelShape.StoredEvent(payload = "AnnotationRemovedPayload", enriched = false, stream = RecordStream(RecordStreamKind.Resource, "/resourceId")),
        validate = null,
        kind = ChannelKind.Event,
        audience = ChannelAudience.Scoped,
        effect = null,
        inProcess = false,
        mayEmit = MayEmit.Role("xynolog-service"),
        instrument = false,
        delivery = ChannelDelivery.Positioned,
        stamps = emptyList(),
    ),
    "mark:body-updated" to ChannelFacts(
        shape = ChannelShape.StoredEvent(payload = "AnnotationBodyUpdatedPayload", enriched = true, stream = RecordStream(RecordStreamKind.Resource, "/resourceId")),
        validate = null,
        kind = ChannelKind.Event,
        audience = ChannelAudience.Scoped,
        effect = null,
        inProcess = false,
        mayEmit = MayEmit.Role("xynolog-service"),
        instrument = false,
        delivery = ChannelDelivery.Positioned,
        stamps = emptyList(),
    ),
    "mark:entity-tag-added" to ChannelFacts(
        shape = ChannelShape.StoredEvent(payload = "EntityTagChangedPayload", enriched = false, stream = RecordStream(RecordStreamKind.Resource, "/resourceId")),
        validate = null,
        kind = ChannelKind.Event,
        audience = ChannelAudience.Scoped,
        effect = null,
        inProcess = false,
        mayEmit = MayEmit.Role("xynolog-service"),
        instrument = false,
        delivery = ChannelDelivery.Positioned,
        stamps = emptyList(),
    ),
    "mark:entity-tag-removed" to ChannelFacts(
        shape = ChannelShape.StoredEvent(payload = "EntityTagChangedPayload", enriched = false, stream = RecordStream(RecordStreamKind.Resource, "/resourceId")),
        validate = null,
        kind = ChannelKind.Event,
        audience = ChannelAudience.Scoped,
        effect = null,
        inProcess = false,
        mayEmit = MayEmit.Role("xynolog-service"),
        instrument = false,
        delivery = ChannelDelivery.Positioned,
        stamps = emptyList(),
    ),
    "mark:archived" to ChannelFacts(
        shape = ChannelShape.StoredEvent(payload = "ResourceArchivedPayload", enriched = false, stream = RecordStream(RecordStreamKind.Resource, "/resourceId")),
        validate = null,
        kind = ChannelKind.Event,
        audience = ChannelAudience.Scoped,
        effect = null,
        inProcess = false,
        mayEmit = MayEmit.Role("xynolog-service"),
        instrument = false,
        delivery = ChannelDelivery.Positioned,
        stamps = emptyList(),
    ),
    "mark:unarchived" to ChannelFacts(
        shape = ChannelShape.StoredEvent(payload = "ResourceUnarchivedPayload", enriched = false, stream = RecordStream(RecordStreamKind.Resource, "/resourceId")),
        validate = null,
        kind = ChannelKind.Event,
        audience = ChannelAudience.Scoped,
        effect = null,
        inProcess = false,
        mayEmit = MayEmit.Role("xynolog-service"),
        instrument = false,
        delivery = ChannelDelivery.Positioned,
        stamps = emptyList(),
    ),
    "mark:conversation-named" to ChannelFacts(
        shape = ChannelShape.StoredEvent(payload = "ConversationNamedPayload", enriched = false, stream = RecordStream(RecordStreamKind.Conversation, "/payload/conversationId")),
        validate = null,
        kind = ChannelKind.Event,
        audience = ChannelAudience.Everyone,
        effect = null,
        inProcess = false,
        mayEmit = MayEmit.Role("xynolog-service"),
        instrument = false,
        delivery = ChannelDelivery.Passing,
        stamps = emptyList(),
    ),
    "mark:create-request" to ChannelFacts(
        shape = ChannelShape.Schema("MarkCreateRequest"),
        validate = "MarkCreateRequest",
        kind = null,
        audience = null,
        effect = ChannelEffect.Writes,
        inProcess = false,
        mayEmit = MayEmit.Anyone,
        instrument = true,
        delivery = ChannelDelivery.Passing,
        stamps = emptyList(),
    ),
    "mark:delete" to ChannelFacts(
        shape = ChannelShape.Schema("MarkDeleteCommand"),
        validate = "MarkDeleteCommand",
        kind = null,
        audience = null,
        effect = ChannelEffect.Writes,
        inProcess = false,
        mayEmit = MayEmit.Anyone,
        instrument = true,
        delivery = ChannelDelivery.Passing,
        stamps = listOf("_userId"),
    ),
    "mark:update-body" to ChannelFacts(
        shape = ChannelShape.Schema("MarkUpdateBodyCommand"),
        validate = "MarkUpdateBodyCommand",
        kind = ChannelKind.Command,
        audience = ChannelAudience.Declared,
        effect = ChannelEffect.Writes,
        inProcess = false,
        mayEmit = MayEmit.Role("xynolog-service"),
        instrument = false,
        delivery = ChannelDelivery.Passing,
        stamps = listOf("_userId"),
    ),
    "mark:archive" to ChannelFacts(
        shape = ChannelShape.Schema("MarkArchiveCommand"),
        validate = "MarkArchiveCommand",
        kind = null,
        audience = null,
        effect = ChannelEffect.Writes,
        inProcess = false,
        mayEmit = MayEmit.Anyone,
        instrument = true,
        delivery = ChannelDelivery.Passing,
        stamps = listOf("_userId"),
    ),
    "mark:unarchive" to ChannelFacts(
        shape = ChannelShape.Schema("MarkUnarchiveCommand"),
        validate = "MarkUnarchiveCommand",
        kind = null,
        audience = null,
        effect = ChannelEffect.Writes,
        inProcess = false,
        mayEmit = MayEmit.Anyone,
        instrument = true,
        delivery = ChannelDelivery.Passing,
        stamps = listOf("_userId"),
    ),
    "mark:update-entity-types" to ChannelFacts(
        shape = ChannelShape.Schema("MarkUpdateEntityTypesCommand"),
        validate = "MarkUpdateEntityTypesCommand",
        kind = null,
        audience = null,
        effect = ChannelEffect.Writes,
        inProcess = false,
        mayEmit = MayEmit.Anyone,
        instrument = true,
        delivery = ChannelDelivery.Passing,
        stamps = listOf("_userId"),
    ),
    "mark:create-ok" to ChannelFacts(
        shape = ChannelShape.Schema("MarkCreateOk"),
        validate = "MarkCreateOk",
        kind = null,
        audience = null,
        effect = null,
        inProcess = false,
        mayEmit = MayEmit.Role("xynolog-service"),
        instrument = false,
        delivery = ChannelDelivery.Correlated,
        stamps = emptyList(),
    ),
    "mark:create-failed" to ChannelFacts(
        shape = ChannelShape.Schema("CommandError"),
        validate = "CommandError",
        kind = null,
        audience = null,
        effect = null,
        inProcess = false,
        mayEmit = MayEmit.Role("xynolog-service"),
        instrument = false,
        delivery = ChannelDelivery.Correlated,
        stamps = emptyList(),
    ),
    "mark:commit" to ChannelFacts(
        shape = ChannelShape.Schema("MarkCommitCommand"),
        validate = "MarkCommitCommand",
        kind = null,
        audience = null,
        effect = ChannelEffect.Writes,
        inProcess = false,
        mayEmit = MayEmit.Anyone,
        instrument = true,
        delivery = ChannelDelivery.Passing,
        stamps = listOf("_userId"),
    ),
    "mark:commit-ok" to ChannelFacts(
        shape = ChannelShape.Schema("MarkCommitOk"),
        validate = "MarkCommitOk",
        kind = null,
        audience = null,
        effect = null,
        inProcess = false,
        mayEmit = MayEmit.Role("xynolog-service"),
        instrument = false,
        delivery = ChannelDelivery.Correlated,
        stamps = emptyList(),
    ),
    "mark:commit-failed" to ChannelFacts(
        shape = ChannelShape.Schema("CommandError"),
        validate = "CommandError",
        kind = null,
        audience = null,
        effect = null,
        inProcess = false,
        mayEmit = MayEmit.Role("xynolog-service"),
        instrument = false,
        delivery = ChannelDelivery.Correlated,
        stamps = emptyList(),
    ),
    "mark:delete-ok" to ChannelFacts(
        shape = ChannelShape.Schema("MarkDeleteOk"),
        validate = "MarkDeleteOk",
        kind = null,
        audience = null,
        effect = null,
        inProcess = false,
        mayEmit = MayEmit.Role("xynolog-service"),
        instrument = false,
        delivery = ChannelDelivery.Correlated,
        stamps = emptyList(),
    ),
    "mark:delete-failed" to ChannelFacts(
        shape = ChannelShape.Schema("CommandError"),
        validate = "CommandError",
        kind = null,
        audience = null,
        effect = null,
        inProcess = false,
        mayEmit = MayEmit.Role("xynolog-service"),
        instrument = false,
        delivery = ChannelDelivery.Correlated,
        stamps = emptyList(),
    ),
    "mark:archive-ok" to ChannelFacts(
        shape = ChannelShape.Empty,
        validate = null,
        kind = null,
        audience = null,
        effect = null,
        inProcess = false,
        mayEmit = MayEmit.Role("xynolog-service"),
        instrument = false,
        delivery = ChannelDelivery.Correlated,
        stamps = emptyList(),
    ),
    "mark:archive-failed" to ChannelFacts(
        shape = ChannelShape.Schema("CommandError"),
        validate = "CommandError",
        kind = null,
        audience = null,
        effect = null,
        inProcess = false,
        mayEmit = MayEmit.Role("xynolog-service"),
        instrument = false,
        delivery = ChannelDelivery.Correlated,
        stamps = emptyList(),
    ),
    "mark:unarchive-ok" to ChannelFacts(
        shape = ChannelShape.Empty,
        validate = null,
        kind = null,
        audience = null,
        effect = null,
        inProcess = false,
        mayEmit = MayEmit.Role("xynolog-service"),
        instrument = false,
        delivery = ChannelDelivery.Correlated,
        stamps = emptyList(),
    ),
    "mark:unarchive-failed" to ChannelFacts(
        shape = ChannelShape.Schema("CommandError"),
        validate = "CommandError",
        kind = null,
        audience = null,
        effect = null,
        inProcess = false,
        mayEmit = MayEmit.Role("xynolog-service"),
        instrument = false,
        delivery = ChannelDelivery.Correlated,
        stamps = emptyList(),
    ),
    "mark:update-entity-types-ok" to ChannelFacts(
        shape = ChannelShape.Empty,
        validate = null,
        kind = null,
        audience = null,
        effect = null,
        inProcess = false,
        mayEmit = MayEmit.Role("xynolog-service"),
        instrument = false,
        delivery = ChannelDelivery.Correlated,
        stamps = emptyList(),
    ),
    "mark:update-entity-types-failed" to ChannelFacts(
        shape = ChannelShape.Schema("CommandError"),
        validate = "CommandError",
        kind = null,
        audience = null,
        effect = null,
        inProcess = false,
        mayEmit = MayEmit.Role("xynolog-service"),
        instrument = false,
        delivery = ChannelDelivery.Correlated,
        stamps = emptyList(),
    ),
    "mark:name-conversation" to ChannelFacts(
        shape = ChannelShape.Schema("MarkNameConversationCommand"),
        validate = "MarkNameConversationCommand",
        kind = null,
        audience = null,
        effect = ChannelEffect.Writes,
        inProcess = false,
        mayEmit = MayEmit.Anyone,
        instrument = true,
        delivery = ChannelDelivery.Passing,
        stamps = listOf("_userId"),
    ),
    "mark:name-conversation-ok" to ChannelFacts(
        shape = ChannelShape.Empty,
        validate = null,
        kind = null,
        audience = null,
        effect = null,
        inProcess = false,
        mayEmit = MayEmit.Role("xynolog-service"),
        instrument = false,
        delivery = ChannelDelivery.Correlated,
        stamps = emptyList(),
    ),
    "mark:name-conversation-failed" to ChannelFacts(
        shape = ChannelShape.Schema("CommandError"),
        validate = "CommandError",
        kind = null,
        audience = null,
        effect = null,
        inProcess = false,
        mayEmit = MayEmit.Role("xynolog-service"),
        instrument = false,
        delivery = ChannelDelivery.Correlated,
        stamps = emptyList(),
    ),
    "mark:body-update-failed" to ChannelFacts(
        shape = ChannelShape.Schema("CommandError"),
        validate = "CommandError",
        kind = ChannelKind.Event,
        audience = ChannelAudience.Declared,
        effect = null,
        inProcess = false,
        mayEmit = MayEmit.Role("xynolog-service"),
        instrument = false,
        delivery = ChannelDelivery.Passing,
        stamps = emptyList(),
    ),
    "mark:requested" to ChannelFacts(
        shape = ChannelShape.Schema("MarkRequestedEvent"),
        validate = "MarkRequestedEvent",
        kind = null,
        audience = null,
        effect = null,
        inProcess = true,
        mayEmit = MayEmit.Nobody,
        instrument = false,
        delivery = null,
        stamps = emptyList(),
    ),
    "mark:submit" to ChannelFacts(
        shape = ChannelShape.Schema("MarkSubmitEvent"),
        validate = "MarkSubmitEvent",
        kind = null,
        audience = null,
        effect = null,
        inProcess = true,
        mayEmit = MayEmit.Nobody,
        instrument = false,
        delivery = null,
        stamps = emptyList(),
    ),
    "mark:create-error" to ChannelFacts(
        shape = ChannelShape.Schema("ResourceErrorEvent"),
        validate = null,
        kind = null,
        audience = null,
        effect = null,
        inProcess = true,
        mayEmit = MayEmit.Nobody,
        instrument = false,
        delivery = null,
        stamps = emptyList(),
    ),
    "mark:delete-error" to ChannelFacts(
        shape = ChannelShape.Schema("ResourceErrorEvent"),
        validate = null,
        kind = null,
        audience = null,
        effect = null,
        inProcess = true,
        mayEmit = MayEmit.Nobody,
        instrument = false,
        delivery = null,
        stamps = emptyList(),
    ),
    "bind:body-error" to ChannelFacts(
        shape = ChannelShape.Schema("ResourceErrorEvent"),
        validate = null,
        kind = null,
        audience = null,
        effect = null,
        inProcess = true,
        mayEmit = MayEmit.Nobody,
        instrument = false,
        delivery = null,
        stamps = emptyList(),
    ),
    "frame:entity-type-added" to ChannelFacts(
        shape = ChannelShape.StoredEvent(payload = "EntityTypeAddedPayload", enriched = false, stream = RecordStream(RecordStreamKind.Vocabulary, null)),
        validate = null,
        kind = ChannelKind.Event,
        audience = ChannelAudience.Everyone,
        effect = null,
        inProcess = false,
        mayEmit = MayEmit.Role("xynolog-service"),
        instrument = false,
        delivery = ChannelDelivery.Passing,
        stamps = emptyList(),
    ),
    "frame:tag-schema-added" to ChannelFacts(
        shape = ChannelShape.StoredEvent(payload = "TagSchemaAddedPayload", enriched = false, stream = RecordStream(RecordStreamKind.Vocabulary, null)),
        validate = null,
        kind = ChannelKind.Event,
        audience = ChannelAudience.Everyone,
        effect = null,
        inProcess = false,
        mayEmit = MayEmit.Role("xynolog-service"),
        instrument = false,
        delivery = ChannelDelivery.Passing,
        stamps = emptyList(),
    ),
    "frame:add-entity-type" to ChannelFacts(
        shape = ChannelShape.Schema("FrameAddEntityTypeCommand"),
        validate = "FrameAddEntityTypeCommand",
        kind = null,
        audience = null,
        effect = ChannelEffect.Writes,
        inProcess = false,
        mayEmit = MayEmit.Anyone,
        instrument = true,
        delivery = ChannelDelivery.Passing,
        stamps = listOf("_userId"),
    ),
    "frame:add-tag-schema" to ChannelFacts(
        shape = ChannelShape.Schema("FrameAddTagSchemaCommand"),
        validate = "FrameAddTagSchemaCommand",
        kind = null,
        audience = null,
        effect = ChannelEffect.Writes,
        inProcess = false,
        mayEmit = MayEmit.Anyone,
        instrument = true,
        delivery = ChannelDelivery.Passing,
        stamps = listOf("_userId"),
    ),
    "frame:entity-type-add-ok" to ChannelFacts(
        shape = ChannelShape.Schema("FrameAddOk"),
        validate = "FrameAddOk",
        kind = null,
        audience = null,
        effect = null,
        inProcess = false,
        mayEmit = MayEmit.Role("xynolog-service"),
        instrument = false,
        delivery = ChannelDelivery.Correlated,
        stamps = emptyList(),
    ),
    "frame:entity-type-add-failed" to ChannelFacts(
        shape = ChannelShape.Schema("CommandError"),
        validate = "CommandError",
        kind = null,
        audience = null,
        effect = null,
        inProcess = false,
        mayEmit = MayEmit.Role("xynolog-service"),
        instrument = false,
        delivery = ChannelDelivery.Correlated,
        stamps = emptyList(),
    ),
    "frame:tag-schema-add-ok" to ChannelFacts(
        shape = ChannelShape.Schema("FrameAddOk"),
        validate = "FrameAddOk",
        kind = null,
        audience = null,
        effect = null,
        inProcess = false,
        mayEmit = MayEmit.Role("xynolog-service"),
        instrument = false,
        delivery = ChannelDelivery.Correlated,
        stamps = emptyList(),
    ),
    "frame:tag-schema-add-failed" to ChannelFacts(
        shape = ChannelShape.Schema("CommandError"),
        validate = "CommandError",
        kind = null,
        audience = null,
        effect = null,
        inProcess = false,
        mayEmit = MayEmit.Role("xynolog-service"),
        instrument = false,
        delivery = ChannelDelivery.Correlated,
        stamps = emptyList(),
    ),
    "principal:profiled" to ChannelFacts(
        shape = ChannelShape.StoredEvent(payload = "PrincipalProfiledPayload", enriched = false, stream = RecordStream(RecordStreamKind.Principal, "/userId")),
        validate = null,
        kind = ChannelKind.Event,
        audience = ChannelAudience.Declared,
        effect = null,
        inProcess = false,
        mayEmit = MayEmit.Role("xynolog-service"),
        instrument = false,
        delivery = ChannelDelivery.Passing,
        stamps = emptyList(),
    ),
    "principal:profile" to ChannelFacts(
        shape = ChannelShape.Schema("PrincipalProfileCommand"),
        validate = null,
        kind = ChannelKind.Command,
        audience = ChannelAudience.Declared,
        effect = ChannelEffect.Writes,
        inProcess = false,
        mayEmit = MayEmit.Nobody,
        instrument = false,
        delivery = ChannelDelivery.Passing,
        stamps = listOf("_userId"),
    ),
    "bind:initiate" to ChannelFacts(
        shape = ChannelShape.Schema("BindInitiateCommand"),
        validate = "BindInitiateCommand",
        kind = null,
        audience = null,
        effect = null,
        inProcess = true,
        mayEmit = MayEmit.Nobody,
        instrument = false,
        delivery = null,
        stamps = emptyList(),
    ),
    "bind:update-body" to ChannelFacts(
        shape = ChannelShape.Schema("BindUpdateBodyCommand"),
        validate = "BindUpdateBodyCommand",
        kind = null,
        audience = null,
        effect = ChannelEffect.Writes,
        inProcess = false,
        mayEmit = MayEmit.Anyone,
        instrument = true,
        delivery = ChannelDelivery.Passing,
        stamps = listOf("_userId"),
    ),
    "bind:body-updated" to ChannelFacts(
        shape = ChannelShape.Schema("BindBodyUpdated"),
        validate = "BindBodyUpdated",
        kind = null,
        audience = null,
        effect = null,
        inProcess = false,
        mayEmit = MayEmit.Role("xynolog-service"),
        instrument = false,
        delivery = ChannelDelivery.Correlated,
        stamps = emptyList(),
    ),
    "bind:body-update-failed" to ChannelFacts(
        shape = ChannelShape.Schema("CommandError"),
        validate = "CommandError",
        kind = null,
        audience = null,
        effect = null,
        inProcess = false,
        mayEmit = MayEmit.Role("xynolog-service"),
        instrument = false,
        delivery = ChannelDelivery.Correlated,
        stamps = emptyList(),
    ),
    "match:search-requested" to ChannelFacts(
        shape = ChannelShape.Schema("MatchSearchRequest"),
        validate = "MatchSearchRequest",
        kind = null,
        audience = null,
        effect = ChannelEffect.Reads,
        inProcess = false,
        mayEmit = MayEmit.Anyone,
        instrument = false,
        delivery = ChannelDelivery.Passing,
        stamps = emptyList(),
    ),
    "match:search-results" to ChannelFacts(
        shape = ChannelShape.Schema("MatchSearchResult"),
        validate = "MatchSearchResult",
        kind = null,
        audience = null,
        effect = null,
        inProcess = false,
        mayEmit = MayEmit.Role("xynolog-service"),
        instrument = false,
        delivery = ChannelDelivery.Correlated,
        stamps = emptyList(),
    ),
    "match:search-failed" to ChannelFacts(
        shape = ChannelShape.Schema("MatchSearchFailed"),
        validate = "MatchSearchFailed",
        kind = null,
        audience = null,
        effect = null,
        inProcess = false,
        mayEmit = MayEmit.Role("xynolog-service"),
        instrument = false,
        delivery = ChannelDelivery.Correlated,
        stamps = emptyList(),
    ),
    "match:resources-requested" to ChannelFacts(
        shape = ChannelShape.Schema("MatchResourcesRequest"),
        validate = "MatchResourcesRequest",
        kind = null,
        audience = null,
        effect = ChannelEffect.Reads,
        inProcess = false,
        mayEmit = MayEmit.Anyone,
        instrument = false,
        delivery = ChannelDelivery.Passing,
        stamps = emptyList(),
    ),
    "match:resources-result" to ChannelFacts(
        shape = ChannelShape.Schema("MatchResourcesResult"),
        validate = "MatchResourcesResult",
        kind = null,
        audience = null,
        effect = null,
        inProcess = false,
        mayEmit = MayEmit.Role("xynolog-service"),
        instrument = false,
        delivery = ChannelDelivery.Correlated,
        stamps = emptyList(),
    ),
    "match:resources-failed" to ChannelFacts(
        shape = ChannelShape.Schema("CommandError"),
        validate = null,
        kind = null,
        audience = null,
        effect = null,
        inProcess = false,
        mayEmit = MayEmit.Role("xynolog-service"),
        instrument = false,
        delivery = ChannelDelivery.Correlated,
        stamps = emptyList(),
    ),
    "match:limits-requested" to ChannelFacts(
        shape = ChannelShape.Schema("InferenceLimitsRequest"),
        validate = "InferenceLimitsRequest",
        kind = null,
        audience = null,
        effect = ChannelEffect.Reads,
        inProcess = false,
        mayEmit = MayEmit.Anyone,
        instrument = false,
        delivery = ChannelDelivery.Passing,
        stamps = emptyList(),
    ),
    "match:limits-result" to ChannelFacts(
        shape = ChannelShape.Schema("InferenceLimitsResult"),
        validate = "InferenceLimitsResult",
        kind = null,
        audience = null,
        effect = null,
        inProcess = false,
        mayEmit = MayEmit.Role("xynolog-service"),
        instrument = false,
        delivery = ChannelDelivery.Correlated,
        stamps = emptyList(),
    ),
    "match:limits-failed" to ChannelFacts(
        shape = ChannelShape.Schema("CommandError"),
        validate = null,
        kind = null,
        audience = null,
        effect = null,
        inProcess = false,
        mayEmit = MayEmit.Role("xynolog-service"),
        instrument = false,
        delivery = ChannelDelivery.Correlated,
        stamps = emptyList(),
    ),
    "gather:requested" to ChannelFacts(
        shape = ChannelShape.Schema("GatherAnnotationRequest"),
        validate = "GatherAnnotationRequest",
        kind = null,
        audience = null,
        effect = ChannelEffect.Reads,
        inProcess = false,
        mayEmit = MayEmit.Anyone,
        instrument = false,
        delivery = ChannelDelivery.Passing,
        stamps = emptyList(),
    ),
    "gather:complete" to ChannelFacts(
        shape = ChannelShape.Schema("GatherAnnotationComplete"),
        validate = "GatherAnnotationComplete",
        kind = null,
        audience = null,
        effect = null,
        inProcess = false,
        mayEmit = MayEmit.Role("xynolog-service"),
        instrument = false,
        delivery = ChannelDelivery.Correlated,
        stamps = emptyList(),
    ),
    "gather:failed" to ChannelFacts(
        shape = ChannelShape.Schema("GatherFailed"),
        validate = null,
        kind = null,
        audience = null,
        effect = null,
        inProcess = false,
        mayEmit = MayEmit.Role("xynolog-service"),
        instrument = false,
        delivery = ChannelDelivery.Correlated,
        stamps = emptyList(),
    ),
    "gather:resource-requested" to ChannelFacts(
        shape = ChannelShape.Schema("GatherResourceRequest"),
        validate = "GatherResourceRequest",
        kind = null,
        audience = null,
        effect = ChannelEffect.Reads,
        inProcess = false,
        mayEmit = MayEmit.Anyone,
        instrument = false,
        delivery = ChannelDelivery.Passing,
        stamps = emptyList(),
    ),
    "gather:resource-complete" to ChannelFacts(
        shape = ChannelShape.Schema("GatherResourceComplete"),
        validate = "GatherResourceComplete",
        kind = null,
        audience = null,
        effect = null,
        inProcess = false,
        mayEmit = MayEmit.Role("xynolog-service"),
        instrument = false,
        delivery = ChannelDelivery.Correlated,
        stamps = emptyList(),
    ),
    "gather:resource-failed" to ChannelFacts(
        shape = ChannelShape.Schema("GatherResourceFailed"),
        validate = null,
        kind = null,
        audience = null,
        effect = null,
        inProcess = false,
        mayEmit = MayEmit.Role("xynolog-service"),
        instrument = false,
        delivery = ChannelDelivery.Correlated,
        stamps = emptyList(),
    ),
    "gather:summary-requested" to ChannelFacts(
        shape = ChannelShape.Schema("GatherSummaryRequest"),
        validate = "GatherSummaryRequest",
        kind = null,
        audience = null,
        effect = ChannelEffect.Reads,
        inProcess = false,
        mayEmit = MayEmit.Anyone,
        instrument = false,
        delivery = ChannelDelivery.Passing,
        stamps = emptyList(),
    ),
    "gather:summary-result" to ChannelFacts(
        shape = ChannelShape.Envelope("ContextualSummaryResponse"),
        validate = null,
        kind = null,
        audience = null,
        effect = null,
        inProcess = false,
        mayEmit = MayEmit.Role("xynolog-service"),
        instrument = false,
        delivery = ChannelDelivery.Correlated,
        stamps = emptyList(),
    ),
    "gather:summary-failed" to ChannelFacts(
        shape = ChannelShape.Schema("CommandError"),
        validate = null,
        kind = null,
        audience = null,
        effect = null,
        inProcess = false,
        mayEmit = MayEmit.Role("xynolog-service"),
        instrument = false,
        delivery = ChannelDelivery.Correlated,
        stamps = emptyList(),
    ),
    "gather:referenced-by-requested" to ChannelFacts(
        shape = ChannelShape.Schema("GatherReferencedByRequest"),
        validate = "GatherReferencedByRequest",
        kind = null,
        audience = null,
        effect = ChannelEffect.Reads,
        inProcess = false,
        mayEmit = MayEmit.Anyone,
        instrument = false,
        delivery = ChannelDelivery.Passing,
        stamps = emptyList(),
    ),
    "gather:referenced-by-result" to ChannelFacts(
        shape = ChannelShape.Schema("GatherReferencedByResult"),
        validate = "GatherReferencedByResult",
        kind = null,
        audience = null,
        effect = null,
        inProcess = false,
        mayEmit = MayEmit.Role("xynolog-service"),
        instrument = false,
        delivery = ChannelDelivery.Correlated,
        stamps = emptyList(),
    ),
    "gather:referenced-by-failed" to ChannelFacts(
        shape = ChannelShape.Schema("CommandError"),
        validate = null,
        kind = null,
        audience = null,
        effect = null,
        inProcess = false,
        mayEmit = MayEmit.Role("xynolog-service"),
        instrument = false,
        delivery = ChannelDelivery.Correlated,
        stamps = emptyList(),
    ),
    "gather:limits-requested" to ChannelFacts(
        shape = ChannelShape.Schema("InferenceLimitsRequest"),
        validate = "InferenceLimitsRequest",
        kind = null,
        audience = null,
        effect = ChannelEffect.Reads,
        inProcess = false,
        mayEmit = MayEmit.Anyone,
        instrument = false,
        delivery = ChannelDelivery.Passing,
        stamps = emptyList(),
    ),
    "gather:limits-result" to ChannelFacts(
        shape = ChannelShape.Schema("InferenceLimitsResult"),
        validate = "InferenceLimitsResult",
        kind = null,
        audience = null,
        effect = null,
        inProcess = false,
        mayEmit = MayEmit.Role("xynolog-service"),
        instrument = false,
        delivery = ChannelDelivery.Correlated,
        stamps = emptyList(),
    ),
    "gather:limits-failed" to ChannelFacts(
        shape = ChannelShape.Schema("CommandError"),
        validate = null,
        kind = null,
        audience = null,
        effect = null,
        inProcess = false,
        mayEmit = MayEmit.Role("xynolog-service"),
        instrument = false,
        delivery = ChannelDelivery.Correlated,
        stamps = emptyList(),
    ),
    "browse:resource-requested" to ChannelFacts(
        shape = ChannelShape.Schema("BrowseResourceRequest"),
        validate = "BrowseResourceRequest",
        kind = null,
        audience = null,
        effect = ChannelEffect.Reads,
        inProcess = false,
        mayEmit = MayEmit.Anyone,
        instrument = false,
        delivery = ChannelDelivery.Passing,
        stamps = emptyList(),
    ),
    "browse:resource-result" to ChannelFacts(
        shape = ChannelShape.Schema("BrowseResourceResult"),
        validate = "BrowseResourceResult",
        kind = null,
        audience = null,
        effect = null,
        inProcess = false,
        mayEmit = MayEmit.Role("xynolog-service"),
        instrument = false,
        delivery = ChannelDelivery.Correlated,
        stamps = emptyList(),
    ),
    "browse:resource-failed" to ChannelFacts(
        shape = ChannelShape.Schema("CommandError"),
        validate = null,
        kind = null,
        audience = null,
        effect = null,
        inProcess = false,
        mayEmit = MayEmit.Role("xynolog-service"),
        instrument = false,
        delivery = ChannelDelivery.Correlated,
        stamps = emptyList(),
    ),
    "browse:resources-requested" to ChannelFacts(
        shape = ChannelShape.Schema("BrowseResourcesRequest"),
        validate = "BrowseResourcesRequest",
        kind = null,
        audience = null,
        effect = ChannelEffect.Reads,
        inProcess = false,
        mayEmit = MayEmit.Anyone,
        instrument = false,
        delivery = ChannelDelivery.Passing,
        stamps = emptyList(),
    ),
    "browse:resources-result" to ChannelFacts(
        shape = ChannelShape.Schema("BrowseResourcesResult"),
        validate = "BrowseResourcesResult",
        kind = null,
        audience = null,
        effect = null,
        inProcess = false,
        mayEmit = MayEmit.Role("xynolog-service"),
        instrument = false,
        delivery = ChannelDelivery.Correlated,
        stamps = emptyList(),
    ),
    "browse:resources-failed" to ChannelFacts(
        shape = ChannelShape.Schema("CommandError"),
        validate = null,
        kind = null,
        audience = null,
        effect = null,
        inProcess = false,
        mayEmit = MayEmit.Role("xynolog-service"),
        instrument = false,
        delivery = ChannelDelivery.Correlated,
        stamps = emptyList(),
    ),
    "browse:annotation-requested" to ChannelFacts(
        shape = ChannelShape.Schema("BrowseAnnotationRequest"),
        validate = "BrowseAnnotationRequest",
        kind = null,
        audience = null,
        effect = ChannelEffect.Reads,
        inProcess = false,
        mayEmit = MayEmit.Anyone,
        instrument = false,
        delivery = ChannelDelivery.Passing,
        stamps = emptyList(),
    ),
    "browse:annotation-result" to ChannelFacts(
        shape = ChannelShape.Schema("BrowseAnnotationResult"),
        validate = "BrowseAnnotationResult",
        kind = null,
        audience = null,
        effect = null,
        inProcess = false,
        mayEmit = MayEmit.Role("xynolog-service"),
        instrument = false,
        delivery = ChannelDelivery.Correlated,
        stamps = emptyList(),
    ),
    "browse:annotation-failed" to ChannelFacts(
        shape = ChannelShape.Schema("CommandError"),
        validate = null,
        kind = null,
        audience = null,
        effect = null,
        inProcess = false,
        mayEmit = MayEmit.Role("xynolog-service"),
        instrument = false,
        delivery = ChannelDelivery.Correlated,
        stamps = emptyList(),
    ),
    "browse:events-requested" to ChannelFacts(
        shape = ChannelShape.Schema("BrowseEventsRequest"),
        validate = "BrowseEventsRequest",
        kind = null,
        audience = null,
        effect = ChannelEffect.Reads,
        inProcess = false,
        mayEmit = MayEmit.Anyone,
        instrument = false,
        delivery = ChannelDelivery.Passing,
        stamps = emptyList(),
    ),
    "browse:events-result" to ChannelFacts(
        shape = ChannelShape.Schema("BrowseEventsResult"),
        validate = "BrowseEventsResult",
        kind = null,
        audience = null,
        effect = null,
        inProcess = false,
        mayEmit = MayEmit.Role("xynolog-service"),
        instrument = false,
        delivery = ChannelDelivery.Correlated,
        stamps = emptyList(),
    ),
    "browse:events-failed" to ChannelFacts(
        shape = ChannelShape.Schema("CommandError"),
        validate = null,
        kind = null,
        audience = null,
        effect = null,
        inProcess = false,
        mayEmit = MayEmit.Role("xynolog-service"),
        instrument = false,
        delivery = ChannelDelivery.Correlated,
        stamps = emptyList(),
    ),
    "browse:annotation-history-requested" to ChannelFacts(
        shape = ChannelShape.Schema("BrowseAnnotationHistoryRequest"),
        validate = "BrowseAnnotationHistoryRequest",
        kind = null,
        audience = null,
        effect = ChannelEffect.Reads,
        inProcess = false,
        mayEmit = MayEmit.Anyone,
        instrument = false,
        delivery = ChannelDelivery.Passing,
        stamps = emptyList(),
    ),
    "browse:annotation-history-result" to ChannelFacts(
        shape = ChannelShape.Schema("BrowseAnnotationHistoryResult"),
        validate = "BrowseAnnotationHistoryResult",
        kind = null,
        audience = null,
        effect = null,
        inProcess = false,
        mayEmit = MayEmit.Role("xynolog-service"),
        instrument = false,
        delivery = ChannelDelivery.Correlated,
        stamps = emptyList(),
    ),
    "browse:annotation-history-failed" to ChannelFacts(
        shape = ChannelShape.Schema("CommandError"),
        validate = null,
        kind = null,
        audience = null,
        effect = null,
        inProcess = false,
        mayEmit = MayEmit.Role("xynolog-service"),
        instrument = false,
        delivery = ChannelDelivery.Correlated,
        stamps = emptyList(),
    ),
    "browse:entity-types-requested" to ChannelFacts(
        shape = ChannelShape.Schema("BrowseEntityTypesRequest"),
        validate = "BrowseEntityTypesRequest",
        kind = null,
        audience = null,
        effect = ChannelEffect.Reads,
        inProcess = false,
        mayEmit = MayEmit.Anyone,
        instrument = false,
        delivery = ChannelDelivery.Passing,
        stamps = emptyList(),
    ),
    "browse:entity-types-result" to ChannelFacts(
        shape = ChannelShape.Schema("BrowseEntityTypesResult"),
        validate = "BrowseEntityTypesResult",
        kind = null,
        audience = null,
        effect = null,
        inProcess = false,
        mayEmit = MayEmit.Role("xynolog-service"),
        instrument = false,
        delivery = ChannelDelivery.Correlated,
        stamps = emptyList(),
    ),
    "browse:entity-types-failed" to ChannelFacts(
        shape = ChannelShape.Schema("CommandError"),
        validate = null,
        kind = null,
        audience = null,
        effect = null,
        inProcess = false,
        mayEmit = MayEmit.Role("xynolog-service"),
        instrument = false,
        delivery = ChannelDelivery.Correlated,
        stamps = emptyList(),
    ),
    "browse:tag-schemas-requested" to ChannelFacts(
        shape = ChannelShape.Schema("BrowseTagSchemasRequest"),
        validate = "BrowseTagSchemasRequest",
        kind = null,
        audience = null,
        effect = ChannelEffect.Reads,
        inProcess = false,
        mayEmit = MayEmit.Anyone,
        instrument = false,
        delivery = ChannelDelivery.Passing,
        stamps = emptyList(),
    ),
    "browse:tag-schemas-result" to ChannelFacts(
        shape = ChannelShape.Schema("BrowseTagSchemasResult"),
        validate = "BrowseTagSchemasResult",
        kind = null,
        audience = null,
        effect = null,
        inProcess = false,
        mayEmit = MayEmit.Role("xynolog-service"),
        instrument = false,
        delivery = ChannelDelivery.Correlated,
        stamps = emptyList(),
    ),
    "browse:tag-schemas-failed" to ChannelFacts(
        shape = ChannelShape.Schema("CommandError"),
        validate = null,
        kind = null,
        audience = null,
        effect = null,
        inProcess = false,
        mayEmit = MayEmit.Role("xynolog-service"),
        instrument = false,
        delivery = ChannelDelivery.Correlated,
        stamps = emptyList(),
    ),
    "browse:engines-requested" to ChannelFacts(
        shape = ChannelShape.Schema("BrowseEnginesRequest"),
        validate = "BrowseEnginesRequest",
        kind = null,
        audience = null,
        effect = ChannelEffect.Reads,
        inProcess = false,
        mayEmit = MayEmit.Anyone,
        instrument = false,
        delivery = ChannelDelivery.Passing,
        stamps = emptyList(),
    ),
    "browse:engines-result" to ChannelFacts(
        shape = ChannelShape.Schema("BrowseEnginesResult"),
        validate = "BrowseEnginesResult",
        kind = null,
        audience = null,
        effect = null,
        inProcess = false,
        mayEmit = MayEmit.Role("xynolog-service"),
        instrument = false,
        delivery = ChannelDelivery.Correlated,
        stamps = emptyList(),
    ),
    "browse:engines-failed" to ChannelFacts(
        shape = ChannelShape.Schema("CommandError"),
        validate = null,
        kind = null,
        audience = null,
        effect = null,
        inProcess = false,
        mayEmit = MayEmit.Role("xynolog-service"),
        instrument = false,
        delivery = ChannelDelivery.Correlated,
        stamps = emptyList(),
    ),
    "browse:profiles-requested" to ChannelFacts(
        shape = ChannelShape.Schema("BrowseProfilesRequest"),
        validate = "BrowseProfilesRequest",
        kind = null,
        audience = null,
        effect = ChannelEffect.Reads,
        inProcess = false,
        mayEmit = MayEmit.Anyone,
        instrument = false,
        delivery = ChannelDelivery.Passing,
        stamps = emptyList(),
    ),
    "browse:profiles-result" to ChannelFacts(
        shape = ChannelShape.Schema("BrowseProfilesResult"),
        validate = "BrowseProfilesResult",
        kind = null,
        audience = null,
        effect = null,
        inProcess = false,
        mayEmit = MayEmit.Role("xynolog-service"),
        instrument = false,
        delivery = ChannelDelivery.Correlated,
        stamps = emptyList(),
    ),
    "browse:profiles-failed" to ChannelFacts(
        shape = ChannelShape.Schema("CommandError"),
        validate = null,
        kind = null,
        audience = null,
        effect = null,
        inProcess = false,
        mayEmit = MayEmit.Role("xynolog-service"),
        instrument = false,
        delivery = ChannelDelivery.Correlated,
        stamps = emptyList(),
    ),
    "browse:kb-requested" to ChannelFacts(
        shape = ChannelShape.Schema("BrowseKbRequest"),
        validate = "BrowseKbRequest",
        kind = null,
        audience = null,
        effect = ChannelEffect.Reads,
        inProcess = false,
        mayEmit = MayEmit.Anyone,
        instrument = false,
        delivery = ChannelDelivery.Passing,
        stamps = emptyList(),
    ),
    "browse:kb-result" to ChannelFacts(
        shape = ChannelShape.Schema("BrowseKbResult"),
        validate = "BrowseKbResult",
        kind = null,
        audience = null,
        effect = null,
        inProcess = false,
        mayEmit = MayEmit.Role("xynolog-service"),
        instrument = false,
        delivery = ChannelDelivery.Correlated,
        stamps = emptyList(),
    ),
    "browse:kb-failed" to ChannelFacts(
        shape = ChannelShape.Schema("CommandError"),
        validate = null,
        kind = null,
        audience = null,
        effect = null,
        inProcess = false,
        mayEmit = MayEmit.Role("xynolog-service"),
        instrument = false,
        delivery = ChannelDelivery.Correlated,
        stamps = emptyList(),
    ),
    "browse:directory-requested" to ChannelFacts(
        shape = ChannelShape.Schema("BrowseDirectoryRequest"),
        validate = "BrowseDirectoryRequest",
        kind = null,
        audience = null,
        effect = ChannelEffect.Reads,
        inProcess = false,
        mayEmit = MayEmit.Anyone,
        instrument = false,
        delivery = ChannelDelivery.Passing,
        stamps = emptyList(),
    ),
    "browse:directory-result" to ChannelFacts(
        shape = ChannelShape.Schema("BrowseDirectoryResult"),
        validate = "BrowseDirectoryResult",
        kind = null,
        audience = null,
        effect = null,
        inProcess = false,
        mayEmit = MayEmit.Role("xynolog-service"),
        instrument = false,
        delivery = ChannelDelivery.Correlated,
        stamps = emptyList(),
    ),
    "browse:directory-failed" to ChannelFacts(
        shape = ChannelShape.Schema("BrowseDirectoryFailed"),
        validate = null,
        kind = null,
        audience = null,
        effect = null,
        inProcess = false,
        mayEmit = MayEmit.Role("xynolog-service"),
        instrument = false,
        delivery = ChannelDelivery.Correlated,
        stamps = emptyList(),
    ),
    "browse:conversations-requested" to ChannelFacts(
        shape = ChannelShape.Schema("BrowseConversationsRequest"),
        validate = "BrowseConversationsRequest",
        kind = null,
        audience = null,
        effect = ChannelEffect.Reads,
        inProcess = false,
        mayEmit = MayEmit.Anyone,
        instrument = false,
        delivery = ChannelDelivery.Passing,
        stamps = emptyList(),
    ),
    "browse:conversations-result" to ChannelFacts(
        shape = ChannelShape.Schema("BrowseConversationsResult"),
        validate = "BrowseConversationsResult",
        kind = null,
        audience = null,
        effect = null,
        inProcess = false,
        mayEmit = MayEmit.Role("xynolog-service"),
        instrument = false,
        delivery = ChannelDelivery.Correlated,
        stamps = emptyList(),
    ),
    "browse:conversations-failed" to ChannelFacts(
        shape = ChannelShape.Schema("CommandError"),
        validate = "CommandError",
        kind = null,
        audience = null,
        effect = null,
        inProcess = false,
        mayEmit = MayEmit.Role("xynolog-service"),
        instrument = false,
        delivery = ChannelDelivery.Correlated,
        stamps = emptyList(),
    ),
    "browse:click" to ChannelFacts(
        shape = ChannelShape.Schema("BrowseClickEvent"),
        validate = "BrowseClickEvent",
        kind = ChannelKind.Event,
        audience = ChannelAudience.Everyone,
        effect = null,
        inProcess = false,
        mayEmit = MayEmit.Anyone,
        instrument = false,
        delivery = ChannelDelivery.Passing,
        stamps = emptyList(),
    ),
    "browse:resource-open" to ChannelFacts(
        shape = ChannelShape.Schema("BrowseResourceOpenEvent"),
        validate = "BrowseResourceOpenEvent",
        kind = ChannelKind.Event,
        audience = ChannelAudience.Everyone,
        effect = null,
        inProcess = false,
        mayEmit = MayEmit.Anyone,
        instrument = false,
        delivery = ChannelDelivery.Passing,
        stamps = emptyList(),
    ),
    "browse:resource-viewed" to ChannelFacts(
        shape = ChannelShape.Schema("BrowseResourceViewedEvent"),
        validate = "BrowseResourceViewedEvent",
        kind = ChannelKind.Event,
        audience = ChannelAudience.Everyone,
        effect = null,
        inProcess = false,
        mayEmit = MayEmit.Anyone,
        instrument = false,
        delivery = ChannelDelivery.Passing,
        stamps = emptyList(),
    ),
    "browse:entity-type-clicked" to ChannelFacts(
        shape = ChannelShape.Schema("BrowseEntityTypeClickedEvent"),
        validate = "BrowseEntityTypeClickedEvent",
        kind = null,
        audience = null,
        effect = null,
        inProcess = true,
        mayEmit = MayEmit.Nobody,
        instrument = false,
        delivery = null,
        stamps = emptyList(),
    ),
    "panel:toggle" to ChannelFacts(
        shape = ChannelShape.Schema("BrowsePanelToggleEvent"),
        validate = "BrowsePanelToggleEvent",
        kind = null,
        audience = null,
        effect = null,
        inProcess = true,
        mayEmit = MayEmit.Nobody,
        instrument = false,
        delivery = null,
        stamps = emptyList(),
    ),
    "panel:open" to ChannelFacts(
        shape = ChannelShape.Schema("BrowsePanelOpenEvent"),
        validate = null,
        kind = null,
        audience = null,
        effect = null,
        inProcess = true,
        mayEmit = MayEmit.Nobody,
        instrument = false,
        delivery = null,
        stamps = emptyList(),
    ),
    "panel:close" to ChannelFacts(
        shape = ChannelShape.Void,
        validate = null,
        kind = null,
        audience = null,
        effect = null,
        inProcess = true,
        mayEmit = MayEmit.Nobody,
        instrument = false,
        delivery = null,
        stamps = emptyList(),
    ),
    "shell:sidebar-toggle" to ChannelFacts(
        shape = ChannelShape.Void,
        validate = null,
        kind = null,
        audience = null,
        effect = null,
        inProcess = true,
        mayEmit = MayEmit.Nobody,
        instrument = false,
        delivery = null,
        stamps = emptyList(),
    ),
    "tabs:close" to ChannelFacts(
        shape = ChannelShape.Schema("BrowseResourceCloseEvent"),
        validate = "BrowseResourceCloseEvent",
        kind = null,
        audience = null,
        effect = null,
        inProcess = true,
        mayEmit = MayEmit.Nobody,
        instrument = false,
        delivery = null,
        stamps = emptyList(),
    ),
    "tabs:reorder" to ChannelFacts(
        shape = ChannelShape.Schema("BrowseResourceReorderEvent"),
        validate = "BrowseResourceReorderEvent",
        kind = null,
        audience = null,
        effect = null,
        inProcess = true,
        mayEmit = MayEmit.Nobody,
        instrument = false,
        delivery = null,
        stamps = emptyList(),
    ),
    "nav:link-clicked" to ChannelFacts(
        shape = ChannelShape.Schema("BrowseLinkClickedEvent"),
        validate = "BrowseLinkClickedEvent",
        kind = null,
        audience = null,
        effect = null,
        inProcess = true,
        mayEmit = MayEmit.Nobody,
        instrument = false,
        delivery = null,
        stamps = emptyList(),
    ),
    "nav:push" to ChannelFacts(
        shape = ChannelShape.Schema("BrowseRouterPushEvent"),
        validate = "BrowseRouterPushEvent",
        kind = null,
        audience = null,
        effect = null,
        inProcess = true,
        mayEmit = MayEmit.Nobody,
        instrument = false,
        delivery = null,
        stamps = emptyList(),
    ),
    "nav:external" to ChannelFacts(
        shape = ChannelShape.Schema("BrowseExternalNavigateEvent"),
        validate = null,
        kind = null,
        audience = null,
        effect = null,
        inProcess = true,
        mayEmit = MayEmit.Nobody,
        instrument = false,
        delivery = null,
        stamps = emptyList(),
    ),
    "beckon:hover" to ChannelFacts(
        shape = ChannelShape.Schema("BeckonHoverEvent"),
        validate = "BeckonHoverEvent",
        kind = null,
        audience = null,
        effect = null,
        inProcess = true,
        mayEmit = MayEmit.Nobody,
        instrument = false,
        delivery = null,
        stamps = emptyList(),
    ),
    "beckon:focus" to ChannelFacts(
        shape = ChannelShape.Schema("BeckonFocusEvent"),
        validate = "BeckonFocusEvent",
        kind = ChannelKind.Event,
        audience = ChannelAudience.Everyone,
        effect = null,
        inProcess = false,
        mayEmit = MayEmit.Anyone,
        instrument = false,
        delivery = ChannelDelivery.Passing,
        stamps = emptyList(),
    ),
    "beckon:sparkle" to ChannelFacts(
        shape = ChannelShape.Schema("BeckonSparkleEvent"),
        validate = "BeckonSparkleEvent",
        kind = ChannelKind.Event,
        audience = ChannelAudience.Everyone,
        effect = null,
        inProcess = false,
        mayEmit = MayEmit.Anyone,
        instrument = false,
        delivery = ChannelDelivery.Passing,
        stamps = emptyList(),
    ),
    "job:assigned" to ChannelFacts(
        shape = ChannelShape.StoredEvent(payload = "JobAssignedPayload", enriched = false, stream = RecordStream(RecordStreamKind.Resource, "/resourceId")),
        validate = null,
        kind = ChannelKind.Event,
        audience = ChannelAudience.Scoped,
        effect = null,
        inProcess = false,
        mayEmit = MayEmit.Role("xynolog-service"),
        instrument = false,
        delivery = ChannelDelivery.Positioned,
        stamps = emptyList(),
    ),
    "job:cancel-accepted" to ChannelFacts(
        shape = ChannelShape.StoredEvent(payload = "JobCancelAcceptedPayload", enriched = false, stream = RecordStream(RecordStreamKind.Resource, "/resourceId")),
        validate = null,
        kind = ChannelKind.Event,
        audience = ChannelAudience.Scoped,
        effect = null,
        inProcess = false,
        mayEmit = MayEmit.Role("xynolog-service"),
        instrument = false,
        delivery = ChannelDelivery.Positioned,
        stamps = emptyList(),
    ),
    "job:released" to ChannelFacts(
        shape = ChannelShape.StoredEvent(payload = "JobReleasedPayload", enriched = false, stream = RecordStream(RecordStreamKind.Resource, "/resourceId")),
        validate = null,
        kind = ChannelKind.Event,
        audience = ChannelAudience.Scoped,
        effect = null,
        inProcess = false,
        mayEmit = MayEmit.Role("xynolog-service"),
        instrument = false,
        delivery = ChannelDelivery.Positioned,
        stamps = emptyList(),
    ),
    "job:completed" to ChannelFacts(
        shape = ChannelShape.StoredEvent(payload = "JobCompletedPayload", enriched = false, stream = RecordStream(RecordStreamKind.Resource, "/resourceId")),
        validate = null,
        kind = ChannelKind.Event,
        audience = ChannelAudience.Scoped,
        effect = null,
        inProcess = false,
        mayEmit = MayEmit.Role("xynolog-service"),
        instrument = false,
        delivery = ChannelDelivery.Positioned,
        stamps = emptyList(),
    ),
    "job:failed" to ChannelFacts(
        shape = ChannelShape.StoredEvent(payload = "JobFailedPayload", enriched = false, stream = RecordStream(RecordStreamKind.Resource, "/resourceId")),
        validate = null,
        kind = ChannelKind.Event,
        audience = ChannelAudience.Scoped,
        effect = null,
        inProcess = false,
        mayEmit = MayEmit.Role("xynolog-service"),
        instrument = false,
        delivery = ChannelDelivery.Positioned,
        stamps = emptyList(),
    ),
    "job:cancelled" to ChannelFacts(
        shape = ChannelShape.StoredEvent(payload = "JobCancelledPayload", enriched = false, stream = RecordStream(RecordStreamKind.Resource, "/resourceId")),
        validate = null,
        kind = ChannelKind.Event,
        audience = ChannelAudience.Scoped,
        effect = null,
        inProcess = false,
        mayEmit = MayEmit.Role("xynolog-service"),
        instrument = false,
        delivery = ChannelDelivery.Positioned,
        stamps = emptyList(),
    ),
    "job:append" to ChannelFacts(
        shape = ChannelShape.Schema("JobAppendCommand"),
        validate = "JobAppendCommand",
        kind = null,
        audience = null,
        effect = ChannelEffect.Writes,
        inProcess = false,
        mayEmit = MayEmit.Role("xynolog-service"),
        instrument = false,
        delivery = ChannelDelivery.Passing,
        stamps = listOf("_userId"),
    ),
    "job:append-ok" to ChannelFacts(
        shape = ChannelShape.Schema("JobAppendOk"),
        validate = "JobAppendOk",
        kind = null,
        audience = null,
        effect = null,
        inProcess = false,
        mayEmit = MayEmit.Role("xynolog-service"),
        instrument = false,
        delivery = ChannelDelivery.Correlated,
        stamps = emptyList(),
    ),
    "job:append-failed" to ChannelFacts(
        shape = ChannelShape.Schema("CommandError"),
        validate = null,
        kind = null,
        audience = null,
        effect = null,
        inProcess = false,
        mayEmit = MayEmit.Role("xynolog-service"),
        instrument = false,
        delivery = ChannelDelivery.Correlated,
        stamps = emptyList(),
    ),
    "job:report-progress" to ChannelFacts(
        shape = ChannelShape.Schema("JobReportProgressCommand"),
        validate = "JobReportProgressCommand",
        kind = ChannelKind.Command,
        audience = ChannelAudience.Declared,
        effect = ChannelEffect.Writes,
        inProcess = false,
        mayEmit = MayEmit.Anyone,
        instrument = false,
        delivery = ChannelDelivery.Passing,
        stamps = listOf("_userId"),
    ),
    "job:checkpoint" to ChannelFacts(
        shape = ChannelShape.Schema("JobCheckpointCommand"),
        validate = "JobCheckpointCommand",
        kind = ChannelKind.Command,
        audience = ChannelAudience.Declared,
        effect = ChannelEffect.Writes,
        inProcess = false,
        mayEmit = MayEmit.Anyone,
        instrument = false,
        delivery = ChannelDelivery.Passing,
        stamps = listOf("_userId"),
    ),
    "job:announce" to ChannelFacts(
        shape = ChannelShape.Schema("JobAnnouncement"),
        validate = "JobAnnouncement",
        kind = ChannelKind.Event,
        audience = ChannelAudience.Everyone,
        effect = null,
        inProcess = false,
        mayEmit = MayEmit.Role("xynolog-service"),
        instrument = false,
        delivery = ChannelDelivery.Passing,
        stamps = listOf("_userId"),
    ),
    "job:status-requested" to ChannelFacts(
        shape = ChannelShape.Schema("JobStatusRequest"),
        validate = "JobStatusRequest",
        kind = null,
        audience = null,
        effect = ChannelEffect.Reads,
        inProcess = false,
        mayEmit = MayEmit.Anyone,
        instrument = false,
        delivery = ChannelDelivery.Passing,
        stamps = emptyList(),
    ),
    "job:list-requested" to ChannelFacts(
        shape = ChannelShape.Schema("JobListRequest"),
        validate = "JobListRequest",
        kind = null,
        audience = null,
        effect = ChannelEffect.Reads,
        inProcess = false,
        mayEmit = MayEmit.Anyone,
        instrument = false,
        delivery = ChannelDelivery.Passing,
        stamps = emptyList(),
    ),
    "job:create" to ChannelFacts(
        shape = ChannelShape.Schema("JobCreateCommand"),
        validate = "JobCreateCommand",
        kind = null,
        audience = null,
        effect = ChannelEffect.Writes,
        inProcess = false,
        mayEmit = MayEmit.Anyone,
        instrument = false,
        delivery = ChannelDelivery.Passing,
        stamps = listOf("_userId"),
    ),
    "job:ask" to ChannelFacts(
        shape = ChannelShape.Schema("JobAskCommand"),
        validate = "JobAskCommand",
        kind = null,
        audience = null,
        effect = ChannelEffect.Writes,
        inProcess = false,
        mayEmit = MayEmit.Role("xynolog-service"),
        instrument = false,
        delivery = ChannelDelivery.Passing,
        stamps = listOf("_userId"),
    ),
    "job:take" to ChannelFacts(
        shape = ChannelShape.Schema("JobTakeCommand"),
        validate = "JobTakeCommand",
        kind = null,
        audience = null,
        effect = ChannelEffect.Writes,
        inProcess = false,
        mayEmit = MayEmit.Anyone,
        instrument = true,
        delivery = ChannelDelivery.Passing,
        stamps = listOf("_userId"),
    ),
    "job:claim" to ChannelFacts(
        shape = ChannelShape.Schema("JobClaimCommand"),
        validate = "JobClaimCommand",
        kind = null,
        audience = null,
        effect = ChannelEffect.Writes,
        inProcess = false,
        mayEmit = MayEmit.Anyone,
        instrument = true,
        delivery = ChannelDelivery.Passing,
        stamps = listOf("_userId"),
    ),
    "job:settle" to ChannelFacts(
        shape = ChannelShape.Schema("JobSettleCommand"),
        validate = "JobSettleCommand",
        kind = null,
        audience = null,
        effect = ChannelEffect.Writes,
        inProcess = false,
        mayEmit = MayEmit.Anyone,
        instrument = true,
        delivery = ChannelDelivery.Passing,
        stamps = listOf("_userId"),
    ),
    "job:cancel-requested" to ChannelFacts(
        shape = ChannelShape.Schema("JobCancelRequest"),
        validate = "JobCancelRequest",
        kind = null,
        audience = null,
        effect = ChannelEffect.Writes,
        inProcess = false,
        mayEmit = MayEmit.Anyone,
        instrument = true,
        delivery = ChannelDelivery.Passing,
        stamps = listOf("_userId"),
    ),
    "job:register-workers" to ChannelFacts(
        shape = ChannelShape.Schema("JobRegisterWorkersCommand"),
        validate = "JobRegisterWorkersCommand",
        kind = null,
        audience = null,
        effect = ChannelEffect.Writes,
        inProcess = false,
        mayEmit = MayEmit.Anyone,
        instrument = false,
        delivery = ChannelDelivery.Passing,
        stamps = listOf("_userId"),
    ),
    "job:workers-requested" to ChannelFacts(
        shape = ChannelShape.Schema("JobWorkersRequest"),
        validate = "JobWorkersRequest",
        kind = null,
        audience = null,
        effect = ChannelEffect.Reads,
        inProcess = false,
        mayEmit = MayEmit.Anyone,
        instrument = false,
        delivery = ChannelDelivery.Passing,
        stamps = emptyList(),
    ),
    "job:status-result" to ChannelFacts(
        shape = ChannelShape.Schema("JobStatusResult"),
        validate = "JobStatusResult",
        kind = null,
        audience = null,
        effect = null,
        inProcess = false,
        mayEmit = MayEmit.Role("xynolog-service"),
        instrument = false,
        delivery = ChannelDelivery.Correlated,
        stamps = emptyList(),
    ),
    "job:status-failed" to ChannelFacts(
        shape = ChannelShape.Schema("CommandError"),
        validate = null,
        kind = null,
        audience = null,
        effect = null,
        inProcess = false,
        mayEmit = MayEmit.Role("xynolog-service"),
        instrument = false,
        delivery = ChannelDelivery.Correlated,
        stamps = emptyList(),
    ),
    "job:list-result" to ChannelFacts(
        shape = ChannelShape.Schema("JobListResult"),
        validate = "JobListResult",
        kind = null,
        audience = null,
        effect = null,
        inProcess = false,
        mayEmit = MayEmit.Role("xynolog-service"),
        instrument = false,
        delivery = ChannelDelivery.Correlated,
        stamps = emptyList(),
    ),
    "job:list-failed" to ChannelFacts(
        shape = ChannelShape.Schema("CommandError"),
        validate = null,
        kind = null,
        audience = null,
        effect = null,
        inProcess = false,
        mayEmit = MayEmit.Role("xynolog-service"),
        instrument = false,
        delivery = ChannelDelivery.Correlated,
        stamps = emptyList(),
    ),
    "job:created" to ChannelFacts(
        shape = ChannelShape.Schema("JobCreatedResult"),
        validate = "JobCreatedResult",
        kind = null,
        audience = null,
        effect = null,
        inProcess = false,
        mayEmit = MayEmit.Role("xynolog-service"),
        instrument = false,
        delivery = ChannelDelivery.Correlated,
        stamps = emptyList(),
    ),
    "job:create-failed" to ChannelFacts(
        shape = ChannelShape.Schema("CommandError"),
        validate = null,
        kind = null,
        audience = null,
        effect = null,
        inProcess = false,
        mayEmit = MayEmit.Role("xynolog-service"),
        instrument = false,
        delivery = ChannelDelivery.Correlated,
        stamps = emptyList(),
    ),
    "job:ask-ok" to ChannelFacts(
        shape = ChannelShape.Schema("JobCreatedResult"),
        validate = "JobCreatedResult",
        kind = null,
        audience = null,
        effect = null,
        inProcess = false,
        mayEmit = MayEmit.Role("xynolog-service"),
        instrument = false,
        delivery = ChannelDelivery.Correlated,
        stamps = emptyList(),
    ),
    "job:ask-failed" to ChannelFacts(
        shape = ChannelShape.Schema("CommandError"),
        validate = null,
        kind = null,
        audience = null,
        effect = null,
        inProcess = false,
        mayEmit = MayEmit.Role("xynolog-service"),
        instrument = false,
        delivery = ChannelDelivery.Correlated,
        stamps = emptyList(),
    ),
    "job:take-ok" to ChannelFacts(
        shape = ChannelShape.Schema("JobTakeResult"),
        validate = "JobTakeResult",
        kind = null,
        audience = null,
        effect = null,
        inProcess = false,
        mayEmit = MayEmit.Role("xynolog-service"),
        instrument = false,
        delivery = ChannelDelivery.Correlated,
        stamps = emptyList(),
    ),
    "job:take-failed" to ChannelFacts(
        shape = ChannelShape.Schema("CommandError"),
        validate = null,
        kind = null,
        audience = null,
        effect = null,
        inProcess = false,
        mayEmit = MayEmit.Role("xynolog-service"),
        instrument = false,
        delivery = ChannelDelivery.Correlated,
        stamps = emptyList(),
    ),
    "job:claimed" to ChannelFacts(
        shape = ChannelShape.Schema("JobClaimedResult"),
        validate = "JobClaimedResult",
        kind = null,
        audience = null,
        effect = null,
        inProcess = false,
        mayEmit = MayEmit.Role("xynolog-service"),
        instrument = false,
        delivery = ChannelDelivery.Correlated,
        stamps = emptyList(),
    ),
    "job:claim-failed" to ChannelFacts(
        shape = ChannelShape.Schema("CommandError"),
        validate = null,
        kind = null,
        audience = null,
        effect = null,
        inProcess = false,
        mayEmit = MayEmit.Role("xynolog-service"),
        instrument = false,
        delivery = ChannelDelivery.Correlated,
        stamps = emptyList(),
    ),
    "job:settle-ok" to ChannelFacts(
        shape = ChannelShape.Schema("JobSettleResult"),
        validate = "JobSettleResult",
        kind = null,
        audience = null,
        effect = null,
        inProcess = false,
        mayEmit = MayEmit.Role("xynolog-service"),
        instrument = false,
        delivery = ChannelDelivery.Correlated,
        stamps = emptyList(),
    ),
    "job:settle-failed" to ChannelFacts(
        shape = ChannelShape.Schema("CommandError"),
        validate = null,
        kind = null,
        audience = null,
        effect = null,
        inProcess = false,
        mayEmit = MayEmit.Role("xynolog-service"),
        instrument = false,
        delivery = ChannelDelivery.Correlated,
        stamps = emptyList(),
    ),
    "job:cancel-ok" to ChannelFacts(
        shape = ChannelShape.Schema("JobCancelResult"),
        validate = "JobCancelResult",
        kind = null,
        audience = null,
        effect = null,
        inProcess = false,
        mayEmit = MayEmit.Role("xynolog-service"),
        instrument = false,
        delivery = ChannelDelivery.Correlated,
        stamps = emptyList(),
    ),
    "job:cancel-failed" to ChannelFacts(
        shape = ChannelShape.Schema("CommandError"),
        validate = "CommandError",
        kind = null,
        audience = null,
        effect = null,
        inProcess = false,
        mayEmit = MayEmit.Role("xynolog-service"),
        instrument = false,
        delivery = ChannelDelivery.Correlated,
        stamps = emptyList(),
    ),
    "job:register-workers-ok" to ChannelFacts(
        shape = ChannelShape.Schema("JobRegisterWorkersResult"),
        validate = "JobRegisterWorkersResult",
        kind = null,
        audience = null,
        effect = null,
        inProcess = false,
        mayEmit = MayEmit.Role("xynolog-service"),
        instrument = false,
        delivery = ChannelDelivery.Correlated,
        stamps = emptyList(),
    ),
    "job:register-workers-failed" to ChannelFacts(
        shape = ChannelShape.Schema("CommandError"),
        validate = null,
        kind = null,
        audience = null,
        effect = null,
        inProcess = false,
        mayEmit = MayEmit.Role("xynolog-service"),
        instrument = false,
        delivery = ChannelDelivery.Correlated,
        stamps = emptyList(),
    ),
    "job:workers-result" to ChannelFacts(
        shape = ChannelShape.Schema("JobWorkersResult"),
        validate = "JobWorkersResult",
        kind = null,
        audience = null,
        effect = null,
        inProcess = false,
        mayEmit = MayEmit.Role("xynolog-service"),
        instrument = false,
        delivery = ChannelDelivery.Correlated,
        stamps = emptyList(),
    ),
    "job:workers-failed" to ChannelFacts(
        shape = ChannelShape.Schema("CommandError"),
        validate = null,
        kind = null,
        audience = null,
        effect = null,
        inProcess = false,
        mayEmit = MayEmit.Role("xynolog-service"),
        instrument = false,
        delivery = ChannelDelivery.Correlated,
        stamps = emptyList(),
    ),
    "conversation:run-started" to ChannelFacts(
        shape = ChannelShape.StoredEvent(payload = "RunStartedPayload", enriched = false, stream = RecordStream(RecordStreamKind.Conversation, "/payload/conversationId")),
        validate = null,
        kind = ChannelKind.Event,
        audience = ChannelAudience.Everyone,
        effect = null,
        inProcess = false,
        mayEmit = MayEmit.Role("xynolog-service"),
        instrument = false,
        delivery = ChannelDelivery.Passing,
        stamps = emptyList(),
    ),
    "conversation:tools-called" to ChannelFacts(
        shape = ChannelShape.StoredEvent(payload = "ToolsCalledPayload", enriched = false, stream = RecordStream(RecordStreamKind.Conversation, "/payload/conversationId")),
        validate = null,
        kind = ChannelKind.Event,
        audience = ChannelAudience.Declared,
        effect = null,
        inProcess = false,
        mayEmit = MayEmit.Role("xynolog-service"),
        instrument = false,
        delivery = ChannelDelivery.Passing,
        stamps = emptyList(),
    ),
    "conversation:tool-returned" to ChannelFacts(
        shape = ChannelShape.StoredEvent(payload = "ToolReturnedPayload", enriched = false, stream = RecordStream(RecordStreamKind.Conversation, "/payload/conversationId")),
        validate = null,
        kind = ChannelKind.Event,
        audience = ChannelAudience.Declared,
        effect = null,
        inProcess = false,
        mayEmit = MayEmit.Role("xynolog-service"),
        instrument = false,
        delivery = ChannelDelivery.Passing,
        stamps = emptyList(),
    ),
    "conversation:run-ended" to ChannelFacts(
        shape = ChannelShape.StoredEvent(payload = "RunEndedPayload", enriched = false, stream = RecordStream(RecordStreamKind.Conversation, "/payload/conversationId")),
        validate = null,
        kind = ChannelKind.Event,
        audience = ChannelAudience.Everyone,
        effect = null,
        inProcess = false,
        mayEmit = MayEmit.Role("xynolog-service"),
        instrument = false,
        delivery = ChannelDelivery.Passing,
        stamps = emptyList(),
    ),
    "conversation:start-run" to ChannelFacts(
        shape = ChannelShape.Schema("ConversationStartRunCommand"),
        validate = "ConversationStartRunCommand",
        kind = null,
        audience = null,
        effect = ChannelEffect.Writes,
        inProcess = false,
        mayEmit = MayEmit.Anyone,
        instrument = true,
        delivery = ChannelDelivery.Passing,
        stamps = listOf("_userId"),
    ),
    "conversation:start-run-ok" to ChannelFacts(
        shape = ChannelShape.Empty,
        validate = null,
        kind = null,
        audience = null,
        effect = null,
        inProcess = false,
        mayEmit = MayEmit.Role("xynolog-service"),
        instrument = false,
        delivery = ChannelDelivery.Correlated,
        stamps = emptyList(),
    ),
    "conversation:start-run-failed" to ChannelFacts(
        shape = ChannelShape.Schema("CommandError"),
        validate = "CommandError",
        kind = null,
        audience = null,
        effect = null,
        inProcess = false,
        mayEmit = MayEmit.Role("xynolog-service"),
        instrument = false,
        delivery = ChannelDelivery.Correlated,
        stamps = emptyList(),
    ),
    "conversation:call-tools" to ChannelFacts(
        shape = ChannelShape.Schema("ConversationCallToolsCommand"),
        validate = "ConversationCallToolsCommand",
        kind = null,
        audience = null,
        effect = ChannelEffect.Writes,
        inProcess = false,
        mayEmit = MayEmit.Anyone,
        instrument = true,
        delivery = ChannelDelivery.Passing,
        stamps = listOf("_userId"),
    ),
    "conversation:call-tools-ok" to ChannelFacts(
        shape = ChannelShape.Empty,
        validate = null,
        kind = null,
        audience = null,
        effect = null,
        inProcess = false,
        mayEmit = MayEmit.Role("xynolog-service"),
        instrument = false,
        delivery = ChannelDelivery.Correlated,
        stamps = emptyList(),
    ),
    "conversation:call-tools-failed" to ChannelFacts(
        shape = ChannelShape.Schema("CommandError"),
        validate = "CommandError",
        kind = null,
        audience = null,
        effect = null,
        inProcess = false,
        mayEmit = MayEmit.Role("xynolog-service"),
        instrument = false,
        delivery = ChannelDelivery.Correlated,
        stamps = emptyList(),
    ),
    "conversation:return-tool" to ChannelFacts(
        shape = ChannelShape.Schema("ConversationReturnToolCommand"),
        validate = "ConversationReturnToolCommand",
        kind = null,
        audience = null,
        effect = ChannelEffect.Writes,
        inProcess = false,
        mayEmit = MayEmit.Anyone,
        instrument = true,
        delivery = ChannelDelivery.Passing,
        stamps = listOf("_userId"),
    ),
    "conversation:return-tool-ok" to ChannelFacts(
        shape = ChannelShape.Empty,
        validate = null,
        kind = null,
        audience = null,
        effect = null,
        inProcess = false,
        mayEmit = MayEmit.Role("xynolog-service"),
        instrument = false,
        delivery = ChannelDelivery.Correlated,
        stamps = emptyList(),
    ),
    "conversation:return-tool-failed" to ChannelFacts(
        shape = ChannelShape.Schema("CommandError"),
        validate = "CommandError",
        kind = null,
        audience = null,
        effect = null,
        inProcess = false,
        mayEmit = MayEmit.Role("xynolog-service"),
        instrument = false,
        delivery = ChannelDelivery.Correlated,
        stamps = emptyList(),
    ),
    "conversation:end-run" to ChannelFacts(
        shape = ChannelShape.Schema("ConversationEndRunCommand"),
        validate = "ConversationEndRunCommand",
        kind = null,
        audience = null,
        effect = ChannelEffect.Writes,
        inProcess = false,
        mayEmit = MayEmit.Anyone,
        instrument = true,
        delivery = ChannelDelivery.Passing,
        stamps = listOf("_userId"),
    ),
    "conversation:end-run-ok" to ChannelFacts(
        shape = ChannelShape.Empty,
        validate = null,
        kind = null,
        audience = null,
        effect = null,
        inProcess = false,
        mayEmit = MayEmit.Role("xynolog-service"),
        instrument = false,
        delivery = ChannelDelivery.Correlated,
        stamps = emptyList(),
    ),
    "conversation:end-run-failed" to ChannelFacts(
        shape = ChannelShape.Schema("CommandError"),
        validate = "CommandError",
        kind = null,
        audience = null,
        effect = null,
        inProcess = false,
        mayEmit = MayEmit.Role("xynolog-service"),
        instrument = false,
        delivery = ChannelDelivery.Correlated,
        stamps = emptyList(),
    ),
    "weave:applied" to ChannelFacts(
        shape = ChannelShape.Schema("WeaveApplied"),
        validate = null,
        kind = ChannelKind.Event,
        audience = ChannelAudience.Declared,
        effect = null,
        inProcess = false,
        mayEmit = MayEmit.Role("xynolog-service"),
        instrument = false,
        delivery = ChannelDelivery.Passing,
        stamps = emptyList(),
    ),
    "smelt:settled" to ChannelFacts(
        shape = ChannelShape.Schema("SmeltSettled"),
        validate = null,
        kind = ChannelKind.Event,
        audience = ChannelAudience.Everyone,
        effect = null,
        inProcess = false,
        mayEmit = MayEmit.Role("xynolog-service"),
        instrument = false,
        delivery = ChannelDelivery.Passing,
        stamps = emptyList(),
    ),
    "weave:rebuild" to ChannelFacts(
        shape = ChannelShape.Schema("WeaveRebuildCommand"),
        validate = "WeaveRebuildCommand",
        kind = null,
        audience = null,
        effect = ChannelEffect.Writes,
        inProcess = false,
        mayEmit = MayEmit.Anyone,
        instrument = false,
        delivery = ChannelDelivery.Passing,
        stamps = listOf("_userId"),
    ),
    "weave:rebuild-ok" to ChannelFacts(
        shape = ChannelShape.Empty,
        validate = null,
        kind = null,
        audience = null,
        effect = null,
        inProcess = false,
        mayEmit = MayEmit.Role("xynolog-service"),
        instrument = false,
        delivery = ChannelDelivery.Correlated,
        stamps = emptyList(),
    ),
    "weave:rebuild-failed" to ChannelFacts(
        shape = ChannelShape.Schema("CommandError"),
        validate = null,
        kind = null,
        audience = null,
        effect = null,
        inProcess = false,
        mayEmit = MayEmit.Role("xynolog-service"),
        instrument = false,
        delivery = ChannelDelivery.Correlated,
        stamps = emptyList(),
    ),
    "settings:theme-changed" to ChannelFacts(
        shape = ChannelShape.Schema("SettingsThemeChangedEvent"),
        validate = "SettingsThemeChangedEvent",
        kind = null,
        audience = null,
        effect = null,
        inProcess = true,
        mayEmit = MayEmit.Nobody,
        instrument = false,
        delivery = null,
        stamps = emptyList(),
    ),
    "settings:line-numbers-toggled" to ChannelFacts(
        shape = ChannelShape.Void,
        validate = null,
        kind = null,
        audience = null,
        effect = null,
        inProcess = true,
        mayEmit = MayEmit.Nobody,
        instrument = false,
        delivery = null,
        stamps = emptyList(),
    ),
    "settings:locale-changed" to ChannelFacts(
        shape = ChannelShape.Schema("SettingsLocaleChangedEvent"),
        validate = "SettingsLocaleChangedEvent",
        kind = null,
        audience = null,
        effect = null,
        inProcess = true,
        mayEmit = MayEmit.Nobody,
        instrument = false,
        delivery = null,
        stamps = emptyList(),
    ),
    "settings:hover-delay-changed" to ChannelFacts(
        shape = ChannelShape.Schema("SettingsHoverDelayChangedEvent"),
        validate = "SettingsHoverDelayChangedEvent",
        kind = null,
        audience = null,
        effect = null,
        inProcess = true,
        mayEmit = MayEmit.Nobody,
        instrument = false,
        delivery = null,
        stamps = emptyList(),
    ),
    "bus:resume-gap" to ChannelFacts(
        shape = ChannelShape.Schema("BusResumeGap"),
        validate = null,
        kind = ChannelKind.Event,
        audience = ChannelAudience.Everyone,
        effect = null,
        inProcess = false,
        mayEmit = MayEmit.Nobody,
        instrument = false,
        delivery = ChannelDelivery.Passing,
        stamps = emptyList(),
    ),
    "session:joined" to ChannelFacts(
        shape = ChannelShape.Schema("SessionJoinedEvent"),
        validate = null,
        kind = ChannelKind.Event,
        audience = ChannelAudience.Everyone,
        effect = null,
        inProcess = false,
        mayEmit = MayEmit.Nobody,
        instrument = false,
        delivery = ChannelDelivery.Passing,
        stamps = emptyList(),
    ),
    "session:left" to ChannelFacts(
        shape = ChannelShape.Schema("SessionLeftEvent"),
        validate = null,
        kind = ChannelKind.Event,
        audience = ChannelAudience.Everyone,
        effect = null,
        inProcess = false,
        mayEmit = MayEmit.Nobody,
        instrument = false,
        delivery = ChannelDelivery.Passing,
        stamps = emptyList(),
    ),
)
