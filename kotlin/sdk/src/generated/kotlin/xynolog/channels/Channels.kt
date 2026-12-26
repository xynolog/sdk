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
import xynolog.types.JobAssignCommand
import xynolog.types.JobCancelCommand
import xynolog.types.JobCancelRequest
import xynolog.types.JobCancelResult
import xynolog.types.JobCheckpointCommand
import xynolog.types.JobClaimCommand
import xynolog.types.JobClaimedResult
import xynolog.types.JobCompleteCommand
import xynolog.types.JobConclusion
import xynolog.types.JobCreateCommand
import xynolog.types.JobCreatedResult
import xynolog.types.JobFailCommand
import xynolog.types.JobListRequest
import xynolog.types.JobListResult
import xynolog.types.JobQueuedEvent
import xynolog.types.JobReportProgressCommand
import xynolog.types.JobStartCommand
import xynolog.types.JobStatusRequest
import xynolog.types.JobStatusResult
import xynolog.types.MarkArchiveCommand
import xynolog.types.MarkCommitCommand
import xynolog.types.MarkCommitOk
import xynolog.types.MarkCreateOk
import xynolog.types.MarkCreateRequest
import xynolog.types.MarkDelegateTimeoutEvent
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
import xynolog.types.SmeltRebuildAnchorsCommand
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
    public val YIELD_CREATED: Channel<StoredEventResponse> = Channel("yield:created", StoredEventResponse.serializer(), emptySet())

    @JvmField
    public val YIELD_CLONED: Channel<StoredEventResponse> = Channel("yield:cloned", StoredEventResponse.serializer(), emptySet())

    @JvmField
    public val YIELD_UPDATED: Channel<StoredEventResponse> = Channel("yield:updated", StoredEventResponse.serializer(), emptySet())

    @JvmField
    public val YIELD_MOVED: Channel<StoredEventResponse> = Channel("yield:moved", StoredEventResponse.serializer(), emptySet())

    @JvmField
    public val YIELD_REPRESENTATION_ADDED: ScopedChannel<StoredEventResponse> = ScopedChannel("yield:representation-added", StoredEventResponse.serializer(), emptySet())

    @JvmField
    public val YIELD_REPRESENTATION_REMOVED: ScopedChannel<StoredEventResponse> = ScopedChannel("yield:representation-removed", StoredEventResponse.serializer(), emptySet())

    @JvmField
    public val YIELD_TURN_ADDED: Channel<StoredEventResponse> = Channel("yield:turn-added", StoredEventResponse.serializer(), emptySet())

    @JvmField
    public val YIELD_CREATE: Channel<YieldCreateCommand> = Channel("yield:create", YieldCreateCommand.serializer(), setOf("_roles", "_userId"))

    @JvmField
    public val YIELD_CLONE_PERSIST: Channel<YieldClonePersistCommand> = Channel("yield:clone-persist", YieldClonePersistCommand.serializer(), setOf("_userId"))

    @JvmField
    public val YIELD_UPDATE: Channel<YieldUpdateCommand> = Channel("yield:update", YieldUpdateCommand.serializer(), setOf("_userId"))

    @JvmField
    public val YIELD_CLONE: Channel<EmptyObject> = Channel("yield:clone", EmptyObject.serializer(), emptySet())

    @JvmField
    public val YIELD_CLONE_TOKEN_REQUESTED: Channel<YieldCloneTokenRequest> = Channel("yield:clone-token-requested", YieldCloneTokenRequest.serializer(), emptySet())

    @JvmField
    public val YIELD_CLONE_RESOURCE_REQUESTED: Channel<YieldCloneResourceRequest> = Channel("yield:clone-resource-requested", YieldCloneResourceRequest.serializer(), emptySet())

    @JvmField
    public val YIELD_CLONE_CREATE: Channel<YieldCloneCreateCommand> = Channel("yield:clone-create", YieldCloneCreateCommand.serializer(), setOf("_userId"))

    @JvmField
    public val YIELD_CREATE_OK: Channel<YieldCreateOk> = Channel("yield:create-ok", YieldCreateOk.serializer(), emptySet())

    @JvmField
    public val YIELD_CREATE_FAILED: Channel<CommandError> = Channel("yield:create-failed", CommandError.serializer(), emptySet())

    @JvmField
    public val YIELD_CLONE_PERSIST_OK: Channel<YieldClonePersistOk> = Channel("yield:clone-persist-ok", YieldClonePersistOk.serializer(), emptySet())

    @JvmField
    public val YIELD_CLONE_PERSIST_FAILED: Channel<CommandError> = Channel("yield:clone-persist-failed", CommandError.serializer(), emptySet())

    @JvmField
    public val YIELD_UPDATE_OK: Channel<YieldUpdateOk> = Channel("yield:update-ok", YieldUpdateOk.serializer(), emptySet())

    @JvmField
    public val YIELD_UPDATE_FAILED: Channel<CommandError> = Channel("yield:update-failed", CommandError.serializer(), emptySet())

    @JvmField
    public val YIELD_CLONE_TOKEN_GENERATED: Channel<Response<CloneResourceWithTokenResponse>> = Channel("yield:clone-token-generated", Response.serializer(CloneResourceWithTokenResponse.serializer()), emptySet())

    @JvmField
    public val YIELD_CLONE_TOKEN_FAILED: Channel<CommandError> = Channel("yield:clone-token-failed", CommandError.serializer(), emptySet())

    @JvmField
    public val YIELD_CLONE_RESOURCE_RESULT: Channel<Response<GetResourceByTokenResponse>> = Channel("yield:clone-resource-result", Response.serializer(GetResourceByTokenResponse.serializer()), emptySet())

    @JvmField
    public val YIELD_CLONE_RESOURCE_FAILED: Channel<CommandError> = Channel("yield:clone-resource-failed", CommandError.serializer(), emptySet())

    @JvmField
    public val YIELD_CLONE_CREATED: Channel<YieldCloneCreated> = Channel("yield:clone-created", YieldCloneCreated.serializer(), emptySet())

    @JvmField
    public val YIELD_CLONE_CREATE_FAILED: Channel<CommandError> = Channel("yield:clone-create-failed", CommandError.serializer(), emptySet())

    @JvmField
    public val YIELD_ADD_TURN: Channel<YieldAddTurnCommand> = Channel("yield:add-turn", YieldAddTurnCommand.serializer(), setOf("_userId"))

    @JvmField
    public val YIELD_ADD_TURN_OK: Channel<EmptyObject> = Channel("yield:add-turn-ok", EmptyObject.serializer(), emptySet())

    @JvmField
    public val YIELD_ADD_TURN_FAILED: Channel<CommandError> = Channel("yield:add-turn-failed", CommandError.serializer(), emptySet())

    @JvmField
    public val MARK_ADDED: ScopedChannel<EnrichedResourceEvent> = ScopedChannel("mark:added", EnrichedResourceEvent.serializer(), emptySet())

    @JvmField
    public val MARK_REMOVED: ScopedChannel<StoredEventResponse> = ScopedChannel("mark:removed", StoredEventResponse.serializer(), emptySet())

    @JvmField
    public val MARK_BODY_UPDATED: ScopedChannel<EnrichedResourceEvent> = ScopedChannel("mark:body-updated", EnrichedResourceEvent.serializer(), emptySet())

    @JvmField
    public val MARK_ENTITY_TAG_ADDED: ScopedChannel<StoredEventResponse> = ScopedChannel("mark:entity-tag-added", StoredEventResponse.serializer(), emptySet())

    @JvmField
    public val MARK_ENTITY_TAG_REMOVED: ScopedChannel<StoredEventResponse> = ScopedChannel("mark:entity-tag-removed", StoredEventResponse.serializer(), emptySet())

    @JvmField
    public val MARK_ARCHIVED: ScopedChannel<StoredEventResponse> = ScopedChannel("mark:archived", StoredEventResponse.serializer(), emptySet())

    @JvmField
    public val MARK_UNARCHIVED: ScopedChannel<StoredEventResponse> = ScopedChannel("mark:unarchived", StoredEventResponse.serializer(), emptySet())

    @JvmField
    public val MARK_CONVERSATION_NAMED: Channel<StoredEventResponse> = Channel("mark:conversation-named", StoredEventResponse.serializer(), emptySet())

    @JvmField
    public val MARK_CREATE_REQUEST: Channel<MarkCreateRequest> = Channel("mark:create-request", MarkCreateRequest.serializer(), emptySet())

    @JvmField
    public val MARK_DELETE: Channel<MarkDeleteCommand> = Channel("mark:delete", MarkDeleteCommand.serializer(), setOf("_userId"))

    @JvmField
    public val MARK_UPDATE_BODY: Channel<MarkUpdateBodyCommand> = Channel("mark:update-body", MarkUpdateBodyCommand.serializer(), setOf("_userId"))

    @JvmField
    public val MARK_ARCHIVE: Channel<MarkArchiveCommand> = Channel("mark:archive", MarkArchiveCommand.serializer(), setOf("_userId"))

    @JvmField
    public val MARK_UNARCHIVE: Channel<MarkUnarchiveCommand> = Channel("mark:unarchive", MarkUnarchiveCommand.serializer(), setOf("_userId"))

    @JvmField
    public val MARK_UPDATE_ENTITY_TYPES: Channel<MarkUpdateEntityTypesCommand> = Channel("mark:update-entity-types", MarkUpdateEntityTypesCommand.serializer(), setOf("_userId"))

    @JvmField
    public val MARK_CREATE_OK: Channel<MarkCreateOk> = Channel("mark:create-ok", MarkCreateOk.serializer(), emptySet())

    @JvmField
    public val MARK_CREATE_FAILED: Channel<CommandError> = Channel("mark:create-failed", CommandError.serializer(), emptySet())

    @JvmField
    public val MARK_COMMIT: Channel<MarkCommitCommand> = Channel("mark:commit", MarkCommitCommand.serializer(), setOf("_roles", "_userId"))

    @JvmField
    public val MARK_COMMIT_OK: Channel<MarkCommitOk> = Channel("mark:commit-ok", MarkCommitOk.serializer(), emptySet())

    @JvmField
    public val MARK_COMMIT_FAILED: Channel<CommandError> = Channel("mark:commit-failed", CommandError.serializer(), emptySet())

    @JvmField
    public val MARK_DELETE_OK: Channel<MarkDeleteOk> = Channel("mark:delete-ok", MarkDeleteOk.serializer(), emptySet())

    @JvmField
    public val MARK_DELETE_FAILED: Channel<CommandError> = Channel("mark:delete-failed", CommandError.serializer(), emptySet())

    @JvmField
    public val MARK_ARCHIVE_OK: Channel<EmptyObject> = Channel("mark:archive-ok", EmptyObject.serializer(), emptySet())

    @JvmField
    public val MARK_ARCHIVE_FAILED: Channel<CommandError> = Channel("mark:archive-failed", CommandError.serializer(), emptySet())

    @JvmField
    public val MARK_UNARCHIVE_OK: Channel<EmptyObject> = Channel("mark:unarchive-ok", EmptyObject.serializer(), emptySet())

    @JvmField
    public val MARK_UNARCHIVE_FAILED: Channel<CommandError> = Channel("mark:unarchive-failed", CommandError.serializer(), emptySet())

    @JvmField
    public val MARK_UPDATE_ENTITY_TYPES_OK: Channel<EmptyObject> = Channel("mark:update-entity-types-ok", EmptyObject.serializer(), emptySet())

    @JvmField
    public val MARK_UPDATE_ENTITY_TYPES_FAILED: Channel<CommandError> = Channel("mark:update-entity-types-failed", CommandError.serializer(), emptySet())

    @JvmField
    public val MARK_NAME_CONVERSATION: Channel<MarkNameConversationCommand> = Channel("mark:name-conversation", MarkNameConversationCommand.serializer(), setOf("_userId"))

    @JvmField
    public val MARK_NAME_CONVERSATION_OK: Channel<EmptyObject> = Channel("mark:name-conversation-ok", EmptyObject.serializer(), emptySet())

    @JvmField
    public val MARK_NAME_CONVERSATION_FAILED: Channel<CommandError> = Channel("mark:name-conversation-failed", CommandError.serializer(), emptySet())

    @JvmField
    public val MARK_BODY_UPDATE_FAILED: Channel<CommandError> = Channel("mark:body-update-failed", CommandError.serializer(), emptySet())

    @JvmField
    public val MARK_REQUESTED: Channel<MarkRequestedEvent> = Channel("mark:requested", MarkRequestedEvent.serializer(), emptySet())

    @JvmField
    public val MARK_SUBMIT: Channel<MarkSubmitEvent> = Channel("mark:submit", MarkSubmitEvent.serializer(), emptySet())

    @JvmField
    public val MARK_DELEGATE_TIMEOUT: Channel<MarkDelegateTimeoutEvent> = Channel("mark:delegate-timeout", MarkDelegateTimeoutEvent.serializer(), emptySet())

    @JvmField
    public val MARK_CREATE_ERROR: Channel<ResourceErrorEvent> = Channel("mark:create-error", ResourceErrorEvent.serializer(), emptySet())

    @JvmField
    public val MARK_DELETE_ERROR: Channel<ResourceErrorEvent> = Channel("mark:delete-error", ResourceErrorEvent.serializer(), emptySet())

    @JvmField
    public val BIND_BODY_ERROR: Channel<ResourceErrorEvent> = Channel("bind:body-error", ResourceErrorEvent.serializer(), emptySet())

    @JvmField
    public val FRAME_ENTITY_TYPE_ADDED: Channel<StoredEventResponse> = Channel("frame:entity-type-added", StoredEventResponse.serializer(), emptySet())

    @JvmField
    public val FRAME_TAG_SCHEMA_ADDED: Channel<StoredEventResponse> = Channel("frame:tag-schema-added", StoredEventResponse.serializer(), emptySet())

    @JvmField
    public val FRAME_ADD_ENTITY_TYPE: Channel<FrameAddEntityTypeCommand> = Channel("frame:add-entity-type", FrameAddEntityTypeCommand.serializer(), setOf("_userId"))

    @JvmField
    public val FRAME_ADD_TAG_SCHEMA: Channel<FrameAddTagSchemaCommand> = Channel("frame:add-tag-schema", FrameAddTagSchemaCommand.serializer(), setOf("_userId"))

    @JvmField
    public val FRAME_ENTITY_TYPE_ADD_OK: Channel<FrameAddOk> = Channel("frame:entity-type-add-ok", FrameAddOk.serializer(), emptySet())

    @JvmField
    public val FRAME_ENTITY_TYPE_ADD_FAILED: Channel<CommandError> = Channel("frame:entity-type-add-failed", CommandError.serializer(), emptySet())

    @JvmField
    public val FRAME_TAG_SCHEMA_ADD_OK: Channel<FrameAddOk> = Channel("frame:tag-schema-add-ok", FrameAddOk.serializer(), emptySet())

    @JvmField
    public val FRAME_TAG_SCHEMA_ADD_FAILED: Channel<CommandError> = Channel("frame:tag-schema-add-failed", CommandError.serializer(), emptySet())

    @JvmField
    public val PRINCIPAL_PROFILED: Channel<StoredEventResponse> = Channel("principal:profiled", StoredEventResponse.serializer(), emptySet())

    @JvmField
    public val PRINCIPAL_PROFILE: Channel<PrincipalProfileCommand> = Channel("principal:profile", PrincipalProfileCommand.serializer(), setOf("_userId"))

    @JvmField
    public val BIND_INITIATE: Channel<BindInitiateCommand> = Channel("bind:initiate", BindInitiateCommand.serializer(), emptySet())

    @JvmField
    public val BIND_UPDATE_BODY: Channel<BindUpdateBodyCommand> = Channel("bind:update-body", BindUpdateBodyCommand.serializer(), setOf("_userId"))

    @JvmField
    public val BIND_BODY_UPDATED: Channel<BindBodyUpdated> = Channel("bind:body-updated", BindBodyUpdated.serializer(), emptySet())

    @JvmField
    public val BIND_BODY_UPDATE_FAILED: Channel<CommandError> = Channel("bind:body-update-failed", CommandError.serializer(), emptySet())

    @JvmField
    public val MATCH_SEARCH_REQUESTED: Channel<MatchSearchRequest> = Channel("match:search-requested", MatchSearchRequest.serializer(), emptySet())

    @JvmField
    public val MATCH_SEARCH_RESULTS: Channel<MatchSearchResult> = Channel("match:search-results", MatchSearchResult.serializer(), emptySet())

    @JvmField
    public val MATCH_SEARCH_FAILED: Channel<MatchSearchFailed> = Channel("match:search-failed", MatchSearchFailed.serializer(), emptySet())

    @JvmField
    public val MATCH_RESOURCES_REQUESTED: Channel<MatchResourcesRequest> = Channel("match:resources-requested", MatchResourcesRequest.serializer(), emptySet())

    @JvmField
    public val MATCH_RESOURCES_RESULT: Channel<MatchResourcesResult> = Channel("match:resources-result", MatchResourcesResult.serializer(), emptySet())

    @JvmField
    public val MATCH_RESOURCES_FAILED: Channel<CommandError> = Channel("match:resources-failed", CommandError.serializer(), emptySet())

    @JvmField
    public val MATCH_LIMITS_REQUESTED: Channel<InferenceLimitsRequest> = Channel("match:limits-requested", InferenceLimitsRequest.serializer(), emptySet())

    @JvmField
    public val MATCH_LIMITS_RESULT: Channel<InferenceLimitsResult> = Channel("match:limits-result", InferenceLimitsResult.serializer(), emptySet())

    @JvmField
    public val MATCH_LIMITS_FAILED: Channel<CommandError> = Channel("match:limits-failed", CommandError.serializer(), emptySet())

    @JvmField
    public val GATHER_REQUESTED: Channel<GatherAnnotationRequest> = Channel("gather:requested", GatherAnnotationRequest.serializer(), emptySet())

    @JvmField
    public val GATHER_COMPLETE: Channel<GatherAnnotationComplete> = Channel("gather:complete", GatherAnnotationComplete.serializer(), emptySet())

    @JvmField
    public val GATHER_FAILED: Channel<GatherFailed> = Channel("gather:failed", GatherFailed.serializer(), emptySet())

    @JvmField
    public val GATHER_RESOURCE_REQUESTED: Channel<GatherResourceRequest> = Channel("gather:resource-requested", GatherResourceRequest.serializer(), emptySet())

    @JvmField
    public val GATHER_RESOURCE_COMPLETE: Channel<GatherResourceComplete> = Channel("gather:resource-complete", GatherResourceComplete.serializer(), emptySet())

    @JvmField
    public val GATHER_RESOURCE_FAILED: Channel<GatherResourceFailed> = Channel("gather:resource-failed", GatherResourceFailed.serializer(), emptySet())

    @JvmField
    public val GATHER_SUMMARY_REQUESTED: Channel<GatherSummaryRequest> = Channel("gather:summary-requested", GatherSummaryRequest.serializer(), emptySet())

    @JvmField
    public val GATHER_SUMMARY_RESULT: Channel<Response<ContextualSummaryResponse>> = Channel("gather:summary-result", Response.serializer(ContextualSummaryResponse.serializer()), emptySet())

    @JvmField
    public val GATHER_SUMMARY_FAILED: Channel<CommandError> = Channel("gather:summary-failed", CommandError.serializer(), emptySet())

    @JvmField
    public val GATHER_REFERENCED_BY_REQUESTED: Channel<GatherReferencedByRequest> = Channel("gather:referenced-by-requested", GatherReferencedByRequest.serializer(), emptySet())

    @JvmField
    public val GATHER_REFERENCED_BY_RESULT: Channel<GatherReferencedByResult> = Channel("gather:referenced-by-result", GatherReferencedByResult.serializer(), emptySet())

    @JvmField
    public val GATHER_REFERENCED_BY_FAILED: Channel<CommandError> = Channel("gather:referenced-by-failed", CommandError.serializer(), emptySet())

    @JvmField
    public val GATHER_LIMITS_REQUESTED: Channel<InferenceLimitsRequest> = Channel("gather:limits-requested", InferenceLimitsRequest.serializer(), emptySet())

    @JvmField
    public val GATHER_LIMITS_RESULT: Channel<InferenceLimitsResult> = Channel("gather:limits-result", InferenceLimitsResult.serializer(), emptySet())

    @JvmField
    public val GATHER_LIMITS_FAILED: Channel<CommandError> = Channel("gather:limits-failed", CommandError.serializer(), emptySet())

    @JvmField
    public val BROWSE_RESOURCE_REQUESTED: Channel<BrowseResourceRequest> = Channel("browse:resource-requested", BrowseResourceRequest.serializer(), emptySet())

    @JvmField
    public val BROWSE_RESOURCE_RESULT: Channel<BrowseResourceResult> = Channel("browse:resource-result", BrowseResourceResult.serializer(), emptySet())

    @JvmField
    public val BROWSE_RESOURCE_FAILED: Channel<CommandError> = Channel("browse:resource-failed", CommandError.serializer(), emptySet())

    @JvmField
    public val BROWSE_RESOURCES_REQUESTED: Channel<BrowseResourcesRequest> = Channel("browse:resources-requested", BrowseResourcesRequest.serializer(), emptySet())

    @JvmField
    public val BROWSE_RESOURCES_RESULT: Channel<BrowseResourcesResult> = Channel("browse:resources-result", BrowseResourcesResult.serializer(), emptySet())

    @JvmField
    public val BROWSE_RESOURCES_FAILED: Channel<CommandError> = Channel("browse:resources-failed", CommandError.serializer(), emptySet())

    @JvmField
    public val BROWSE_ANNOTATION_REQUESTED: Channel<BrowseAnnotationRequest> = Channel("browse:annotation-requested", BrowseAnnotationRequest.serializer(), emptySet())

    @JvmField
    public val BROWSE_ANNOTATION_RESULT: Channel<BrowseAnnotationResult> = Channel("browse:annotation-result", BrowseAnnotationResult.serializer(), emptySet())

    @JvmField
    public val BROWSE_ANNOTATION_FAILED: Channel<CommandError> = Channel("browse:annotation-failed", CommandError.serializer(), emptySet())

    @JvmField
    public val BROWSE_EVENTS_REQUESTED: Channel<BrowseEventsRequest> = Channel("browse:events-requested", BrowseEventsRequest.serializer(), emptySet())

    @JvmField
    public val BROWSE_EVENTS_RESULT: Channel<BrowseEventsResult> = Channel("browse:events-result", BrowseEventsResult.serializer(), emptySet())

    @JvmField
    public val BROWSE_EVENTS_FAILED: Channel<CommandError> = Channel("browse:events-failed", CommandError.serializer(), emptySet())

    @JvmField
    public val BROWSE_ANNOTATION_HISTORY_REQUESTED: Channel<BrowseAnnotationHistoryRequest> = Channel("browse:annotation-history-requested", BrowseAnnotationHistoryRequest.serializer(), emptySet())

    @JvmField
    public val BROWSE_ANNOTATION_HISTORY_RESULT: Channel<BrowseAnnotationHistoryResult> = Channel("browse:annotation-history-result", BrowseAnnotationHistoryResult.serializer(), emptySet())

    @JvmField
    public val BROWSE_ANNOTATION_HISTORY_FAILED: Channel<CommandError> = Channel("browse:annotation-history-failed", CommandError.serializer(), emptySet())

    @JvmField
    public val BROWSE_ENTITY_TYPES_REQUESTED: Channel<BrowseEntityTypesRequest> = Channel("browse:entity-types-requested", BrowseEntityTypesRequest.serializer(), emptySet())

    @JvmField
    public val BROWSE_ENTITY_TYPES_RESULT: Channel<BrowseEntityTypesResult> = Channel("browse:entity-types-result", BrowseEntityTypesResult.serializer(), emptySet())

    @JvmField
    public val BROWSE_ENTITY_TYPES_FAILED: Channel<CommandError> = Channel("browse:entity-types-failed", CommandError.serializer(), emptySet())

    @JvmField
    public val BROWSE_TAG_SCHEMAS_REQUESTED: Channel<BrowseTagSchemasRequest> = Channel("browse:tag-schemas-requested", BrowseTagSchemasRequest.serializer(), emptySet())

    @JvmField
    public val BROWSE_TAG_SCHEMAS_RESULT: Channel<BrowseTagSchemasResult> = Channel("browse:tag-schemas-result", BrowseTagSchemasResult.serializer(), emptySet())

    @JvmField
    public val BROWSE_TAG_SCHEMAS_FAILED: Channel<CommandError> = Channel("browse:tag-schemas-failed", CommandError.serializer(), emptySet())

    @JvmField
    public val BROWSE_ENGINES_REQUESTED: Channel<BrowseEnginesRequest> = Channel("browse:engines-requested", BrowseEnginesRequest.serializer(), emptySet())

    @JvmField
    public val BROWSE_ENGINES_RESULT: Channel<BrowseEnginesResult> = Channel("browse:engines-result", BrowseEnginesResult.serializer(), emptySet())

    @JvmField
    public val BROWSE_ENGINES_FAILED: Channel<CommandError> = Channel("browse:engines-failed", CommandError.serializer(), emptySet())

    @JvmField
    public val BROWSE_PROFILES_REQUESTED: Channel<BrowseProfilesRequest> = Channel("browse:profiles-requested", BrowseProfilesRequest.serializer(), emptySet())

    @JvmField
    public val BROWSE_PROFILES_RESULT: Channel<BrowseProfilesResult> = Channel("browse:profiles-result", BrowseProfilesResult.serializer(), emptySet())

    @JvmField
    public val BROWSE_PROFILES_FAILED: Channel<CommandError> = Channel("browse:profiles-failed", CommandError.serializer(), emptySet())

    @JvmField
    public val BROWSE_KB_REQUESTED: Channel<BrowseKbRequest> = Channel("browse:kb-requested", BrowseKbRequest.serializer(), emptySet())

    @JvmField
    public val BROWSE_KB_RESULT: Channel<BrowseKbResult> = Channel("browse:kb-result", BrowseKbResult.serializer(), emptySet())

    @JvmField
    public val BROWSE_KB_FAILED: Channel<CommandError> = Channel("browse:kb-failed", CommandError.serializer(), emptySet())

    @JvmField
    public val BROWSE_DIRECTORY_REQUESTED: Channel<BrowseDirectoryRequest> = Channel("browse:directory-requested", BrowseDirectoryRequest.serializer(), emptySet())

    @JvmField
    public val BROWSE_DIRECTORY_RESULT: Channel<BrowseDirectoryResult> = Channel("browse:directory-result", BrowseDirectoryResult.serializer(), emptySet())

    @JvmField
    public val BROWSE_DIRECTORY_FAILED: Channel<BrowseDirectoryFailed> = Channel("browse:directory-failed", BrowseDirectoryFailed.serializer(), emptySet())

    @JvmField
    public val BROWSE_CONVERSATIONS_REQUESTED: Channel<BrowseConversationsRequest> = Channel("browse:conversations-requested", BrowseConversationsRequest.serializer(), emptySet())

    @JvmField
    public val BROWSE_CONVERSATIONS_RESULT: Channel<BrowseConversationsResult> = Channel("browse:conversations-result", BrowseConversationsResult.serializer(), emptySet())

    @JvmField
    public val BROWSE_CONVERSATIONS_FAILED: Channel<CommandError> = Channel("browse:conversations-failed", CommandError.serializer(), emptySet())

    @JvmField
    public val BROWSE_CLICK: Channel<BrowseClickEvent> = Channel("browse:click", BrowseClickEvent.serializer(), emptySet())

    @JvmField
    public val BROWSE_RESOURCE_OPEN: Channel<BrowseResourceOpenEvent> = Channel("browse:resource-open", BrowseResourceOpenEvent.serializer(), emptySet())

    @JvmField
    public val BROWSE_RESOURCE_VIEWED: Channel<BrowseResourceViewedEvent> = Channel("browse:resource-viewed", BrowseResourceViewedEvent.serializer(), emptySet())

    @JvmField
    public val BROWSE_ENTITY_TYPE_CLICKED: Channel<BrowseEntityTypeClickedEvent> = Channel("browse:entity-type-clicked", BrowseEntityTypeClickedEvent.serializer(), emptySet())

    @JvmField
    public val PANEL_TOGGLE: Channel<BrowsePanelToggleEvent> = Channel("panel:toggle", BrowsePanelToggleEvent.serializer(), emptySet())

    @JvmField
    public val PANEL_OPEN: Channel<BrowsePanelOpenEvent> = Channel("panel:open", BrowsePanelOpenEvent.serializer(), emptySet())

    @JvmField
    public val PANEL_CLOSE: Channel<EmptyObject> = Channel("panel:close", EmptyObject.serializer(), emptySet())

    @JvmField
    public val SHELL_SIDEBAR_TOGGLE: Channel<EmptyObject> = Channel("shell:sidebar-toggle", EmptyObject.serializer(), emptySet())

    @JvmField
    public val TABS_CLOSE: Channel<BrowseResourceCloseEvent> = Channel("tabs:close", BrowseResourceCloseEvent.serializer(), emptySet())

    @JvmField
    public val TABS_REORDER: Channel<BrowseResourceReorderEvent> = Channel("tabs:reorder", BrowseResourceReorderEvent.serializer(), emptySet())

    @JvmField
    public val NAV_LINK_CLICKED: Channel<BrowseLinkClickedEvent> = Channel("nav:link-clicked", BrowseLinkClickedEvent.serializer(), emptySet())

    @JvmField
    public val NAV_PUSH: Channel<BrowseRouterPushEvent> = Channel("nav:push", BrowseRouterPushEvent.serializer(), emptySet())

    @JvmField
    public val NAV_EXTERNAL: Channel<BrowseExternalNavigateEvent> = Channel("nav:external", BrowseExternalNavigateEvent.serializer(), emptySet())

    @JvmField
    public val BECKON_HOVER: Channel<BeckonHoverEvent> = Channel("beckon:hover", BeckonHoverEvent.serializer(), emptySet())

    @JvmField
    public val BECKON_FOCUS: Channel<BeckonFocusEvent> = Channel("beckon:focus", BeckonFocusEvent.serializer(), emptySet())

    @JvmField
    public val BECKON_SPARKLE: Channel<BeckonSparkleEvent> = Channel("beckon:sparkle", BeckonSparkleEvent.serializer(), emptySet())

    @JvmField
    public val JOB_STARTED: ScopedChannel<StoredEventResponse> = ScopedChannel("job:started", StoredEventResponse.serializer(), emptySet())

    @JvmField
    public val JOB_ASSIGNED: ScopedChannel<StoredEventResponse> = ScopedChannel("job:assigned", StoredEventResponse.serializer(), emptySet())

    @JvmField
    public val JOB_COMPLETED: ScopedChannel<StoredEventResponse> = ScopedChannel("job:completed", StoredEventResponse.serializer(), emptySet())

    @JvmField
    public val JOB_FAILED: ScopedChannel<StoredEventResponse> = ScopedChannel("job:failed", StoredEventResponse.serializer(), emptySet())

    @JvmField
    public val JOB_CANCELLED: ScopedChannel<StoredEventResponse> = ScopedChannel("job:cancelled", StoredEventResponse.serializer(), emptySet())

    @JvmField
    public val JOB_START: Channel<JobStartCommand> = Channel("job:start", JobStartCommand.serializer(), setOf("_userId"))

    @JvmField
    public val JOB_ASSIGN: Channel<JobAssignCommand> = Channel("job:assign", JobAssignCommand.serializer(), setOf("_userId"))

    @JvmField
    public val JOB_REPORT_PROGRESS: Channel<JobReportProgressCommand> = Channel("job:report-progress", JobReportProgressCommand.serializer(), setOf("_userId"))

    @JvmField
    public val JOB_COMPLETE: Channel<JobCompleteCommand> = Channel("job:complete", JobCompleteCommand.serializer(), setOf("_userId"))

    @JvmField
    public val JOB_FAIL: Channel<JobFailCommand> = Channel("job:fail", JobFailCommand.serializer(), setOf("_userId"))

    @JvmField
    public val JOB_CHECKPOINT: Channel<JobCheckpointCommand> = Channel("job:checkpoint", JobCheckpointCommand.serializer(), setOf("_userId"))

    @JvmField
    public val JOB_QUEUED: Channel<JobQueuedEvent> = Channel("job:queued", JobQueuedEvent.serializer(), emptySet())

    @JvmField
    public val JOB_CANCEL_REQUESTED: Channel<JobCancelRequest> = Channel("job:cancel-requested", JobCancelRequest.serializer(), setOf("_userId"))

    @JvmField
    public val JOB_CANCEL: Channel<JobCancelCommand> = Channel("job:cancel", JobCancelCommand.serializer(), setOf("_userId"))

    @JvmField
    public val JOB_CONCLUDE: Channel<JobConclusion> = Channel("job:conclude", JobConclusion.serializer(), setOf("_userId"))

    @JvmField
    public val JOB_ANNOUNCE: Channel<JobAnnouncement> = Channel("job:announce", JobAnnouncement.serializer(), setOf("_userId"))

    @JvmField
    public val JOB_LIMITS_REQUESTED: Channel<InferenceLimitsRequest> = Channel("job:limits-requested", InferenceLimitsRequest.serializer(), emptySet())

    @JvmField
    public val JOB_LIMITS_RESULT: Channel<InferenceLimitsResult> = Channel("job:limits-result", InferenceLimitsResult.serializer(), emptySet())

    @JvmField
    public val JOB_LIMITS_FAILED: Channel<CommandError> = Channel("job:limits-failed", CommandError.serializer(), emptySet())

    @JvmField
    public val JOB_STATUS_REQUESTED: Channel<JobStatusRequest> = Channel("job:status-requested", JobStatusRequest.serializer(), emptySet())

    @JvmField
    public val JOB_LIST_REQUESTED: Channel<JobListRequest> = Channel("job:list-requested", JobListRequest.serializer(), emptySet())

    @JvmField
    public val JOB_CREATE: Channel<JobCreateCommand> = Channel("job:create", JobCreateCommand.serializer(), setOf("_roles", "_userId"))

    @JvmField
    public val JOB_CLAIM: Channel<JobClaimCommand> = Channel("job:claim", JobClaimCommand.serializer(), setOf("_roles", "_userId"))

    @JvmField
    public val JOB_STATUS_RESULT: Channel<JobStatusResult> = Channel("job:status-result", JobStatusResult.serializer(), emptySet())

    @JvmField
    public val JOB_STATUS_FAILED: Channel<CommandError> = Channel("job:status-failed", CommandError.serializer(), emptySet())

    @JvmField
    public val JOB_LIST_RESULT: Channel<JobListResult> = Channel("job:list-result", JobListResult.serializer(), emptySet())

    @JvmField
    public val JOB_LIST_FAILED: Channel<CommandError> = Channel("job:list-failed", CommandError.serializer(), emptySet())

    @JvmField
    public val JOB_CREATED: Channel<JobCreatedResult> = Channel("job:created", JobCreatedResult.serializer(), emptySet())

    @JvmField
    public val JOB_CREATE_FAILED: Channel<CommandError> = Channel("job:create-failed", CommandError.serializer(), emptySet())

    @JvmField
    public val JOB_CLAIMED: Channel<JobClaimedResult> = Channel("job:claimed", JobClaimedResult.serializer(), emptySet())

    @JvmField
    public val JOB_CLAIM_FAILED: Channel<CommandError> = Channel("job:claim-failed", CommandError.serializer(), emptySet())

    @JvmField
    public val JOB_CANCEL_OK: Channel<Response<JobCancelResult>> = Channel("job:cancel-ok", Response.serializer(JobCancelResult.serializer()), emptySet())

    @JvmField
    public val JOB_CANCEL_FAILED: Channel<CommandError> = Channel("job:cancel-failed", CommandError.serializer(), emptySet())

    @JvmField
    public val CONVERSATION_RUN_STARTED: Channel<StoredEventResponse> = Channel("conversation:run-started", StoredEventResponse.serializer(), emptySet())

    @JvmField
    public val CONVERSATION_TOOLS_CALLED: Channel<StoredEventResponse> = Channel("conversation:tools-called", StoredEventResponse.serializer(), emptySet())

    @JvmField
    public val CONVERSATION_TOOL_RETURNED: Channel<StoredEventResponse> = Channel("conversation:tool-returned", StoredEventResponse.serializer(), emptySet())

    @JvmField
    public val CONVERSATION_RUN_ENDED: Channel<StoredEventResponse> = Channel("conversation:run-ended", StoredEventResponse.serializer(), emptySet())

    @JvmField
    public val CONVERSATION_START_RUN: Channel<ConversationStartRunCommand> = Channel("conversation:start-run", ConversationStartRunCommand.serializer(), setOf("_userId"))

    @JvmField
    public val CONVERSATION_START_RUN_OK: Channel<EmptyObject> = Channel("conversation:start-run-ok", EmptyObject.serializer(), emptySet())

    @JvmField
    public val CONVERSATION_START_RUN_FAILED: Channel<CommandError> = Channel("conversation:start-run-failed", CommandError.serializer(), emptySet())

    @JvmField
    public val CONVERSATION_CALL_TOOLS: Channel<ConversationCallToolsCommand> = Channel("conversation:call-tools", ConversationCallToolsCommand.serializer(), setOf("_userId"))

    @JvmField
    public val CONVERSATION_CALL_TOOLS_OK: Channel<EmptyObject> = Channel("conversation:call-tools-ok", EmptyObject.serializer(), emptySet())

    @JvmField
    public val CONVERSATION_CALL_TOOLS_FAILED: Channel<CommandError> = Channel("conversation:call-tools-failed", CommandError.serializer(), emptySet())

    @JvmField
    public val CONVERSATION_RETURN_TOOL: Channel<ConversationReturnToolCommand> = Channel("conversation:return-tool", ConversationReturnToolCommand.serializer(), setOf("_userId"))

    @JvmField
    public val CONVERSATION_RETURN_TOOL_OK: Channel<EmptyObject> = Channel("conversation:return-tool-ok", EmptyObject.serializer(), emptySet())

    @JvmField
    public val CONVERSATION_RETURN_TOOL_FAILED: Channel<CommandError> = Channel("conversation:return-tool-failed", CommandError.serializer(), emptySet())

    @JvmField
    public val CONVERSATION_END_RUN: Channel<ConversationEndRunCommand> = Channel("conversation:end-run", ConversationEndRunCommand.serializer(), setOf("_userId"))

    @JvmField
    public val CONVERSATION_END_RUN_OK: Channel<EmptyObject> = Channel("conversation:end-run-ok", EmptyObject.serializer(), emptySet())

    @JvmField
    public val CONVERSATION_END_RUN_FAILED: Channel<CommandError> = Channel("conversation:end-run-failed", CommandError.serializer(), emptySet())

    @JvmField
    public val WEAVE_APPLIED: Channel<WeaveApplied> = Channel("weave:applied", WeaveApplied.serializer(), emptySet())

    @JvmField
    public val SMELT_SETTLED: Channel<SmeltSettled> = Channel("smelt:settled", SmeltSettled.serializer(), emptySet())

    @JvmField
    public val WEAVE_REBUILD: Channel<WeaveRebuildCommand> = Channel("weave:rebuild", WeaveRebuildCommand.serializer(), setOf("_userId"))

    @JvmField
    public val WEAVE_REBUILD_OK: Channel<EmptyObject> = Channel("weave:rebuild-ok", EmptyObject.serializer(), emptySet())

    @JvmField
    public val WEAVE_REBUILD_FAILED: Channel<CommandError> = Channel("weave:rebuild-failed", CommandError.serializer(), emptySet())

    @JvmField
    public val SMELT_REBUILD_ANCHORS: Channel<SmeltRebuildAnchorsCommand> = Channel("smelt:rebuild-anchors", SmeltRebuildAnchorsCommand.serializer(), setOf("_userId"))

    @JvmField
    public val SMELT_REBUILD_ANCHORS_OK: Channel<EmptyObject> = Channel("smelt:rebuild-anchors-ok", EmptyObject.serializer(), emptySet())

    @JvmField
    public val SMELT_REBUILD_ANCHORS_FAILED: Channel<CommandError> = Channel("smelt:rebuild-anchors-failed", CommandError.serializer(), emptySet())

    @JvmField
    public val SETTINGS_THEME_CHANGED: Channel<SettingsThemeChangedEvent> = Channel("settings:theme-changed", SettingsThemeChangedEvent.serializer(), emptySet())

    @JvmField
    public val SETTINGS_LINE_NUMBERS_TOGGLED: Channel<EmptyObject> = Channel("settings:line-numbers-toggled", EmptyObject.serializer(), emptySet())

    @JvmField
    public val SETTINGS_LOCALE_CHANGED: Channel<SettingsLocaleChangedEvent> = Channel("settings:locale-changed", SettingsLocaleChangedEvent.serializer(), emptySet())

    @JvmField
    public val SETTINGS_HOVER_DELAY_CHANGED: Channel<SettingsHoverDelayChangedEvent> = Channel("settings:hover-delay-changed", SettingsHoverDelayChangedEvent.serializer(), emptySet())

    @JvmField
    public val BUS_RESUME_GAP: Channel<BusResumeGap> = Channel("bus:resume-gap", BusResumeGap.serializer(), emptySet())

    @JvmField
    public val SESSION_JOINED: Channel<SessionJoinedEvent> = Channel("session:joined", SessionJoinedEvent.serializer(), emptySet())

    @JvmField
    public val SESSION_LEFT: Channel<SessionLeftEvent> = Channel("session:left", SessionLeftEvent.serializer(), emptySet())
}

/** Every channel's name, in the registry's order. */
@Generated
public val CHANNEL_NAMES: List<String> = listOf("yield:created", "yield:cloned", "yield:updated", "yield:moved", "yield:representation-added", "yield:representation-removed", "yield:turn-added", "yield:create", "yield:clone-persist", "yield:update", "yield:clone", "yield:clone-token-requested", "yield:clone-resource-requested", "yield:clone-create", "yield:create-ok", "yield:create-failed", "yield:clone-persist-ok", "yield:clone-persist-failed", "yield:update-ok", "yield:update-failed", "yield:clone-token-generated", "yield:clone-token-failed", "yield:clone-resource-result", "yield:clone-resource-failed", "yield:clone-created", "yield:clone-create-failed", "yield:add-turn", "yield:add-turn-ok", "yield:add-turn-failed", "mark:added", "mark:removed", "mark:body-updated", "mark:entity-tag-added", "mark:entity-tag-removed", "mark:archived", "mark:unarchived", "mark:conversation-named", "mark:create-request", "mark:delete", "mark:update-body", "mark:archive", "mark:unarchive", "mark:update-entity-types", "mark:create-ok", "mark:create-failed", "mark:commit", "mark:commit-ok", "mark:commit-failed", "mark:delete-ok", "mark:delete-failed", "mark:archive-ok", "mark:archive-failed", "mark:unarchive-ok", "mark:unarchive-failed", "mark:update-entity-types-ok", "mark:update-entity-types-failed", "mark:name-conversation", "mark:name-conversation-ok", "mark:name-conversation-failed", "mark:body-update-failed", "mark:requested", "mark:submit", "mark:delegate-timeout", "mark:create-error", "mark:delete-error", "bind:body-error", "frame:entity-type-added", "frame:tag-schema-added", "frame:add-entity-type", "frame:add-tag-schema", "frame:entity-type-add-ok", "frame:entity-type-add-failed", "frame:tag-schema-add-ok", "frame:tag-schema-add-failed", "principal:profiled", "principal:profile", "bind:initiate", "bind:update-body", "bind:body-updated", "bind:body-update-failed", "match:search-requested", "match:search-results", "match:search-failed", "match:resources-requested", "match:resources-result", "match:resources-failed", "match:limits-requested", "match:limits-result", "match:limits-failed", "gather:requested", "gather:complete", "gather:failed", "gather:resource-requested", "gather:resource-complete", "gather:resource-failed", "gather:summary-requested", "gather:summary-result", "gather:summary-failed", "gather:referenced-by-requested", "gather:referenced-by-result", "gather:referenced-by-failed", "gather:limits-requested", "gather:limits-result", "gather:limits-failed", "browse:resource-requested", "browse:resource-result", "browse:resource-failed", "browse:resources-requested", "browse:resources-result", "browse:resources-failed", "browse:annotation-requested", "browse:annotation-result", "browse:annotation-failed", "browse:events-requested", "browse:events-result", "browse:events-failed", "browse:annotation-history-requested", "browse:annotation-history-result", "browse:annotation-history-failed", "browse:entity-types-requested", "browse:entity-types-result", "browse:entity-types-failed", "browse:tag-schemas-requested", "browse:tag-schemas-result", "browse:tag-schemas-failed", "browse:engines-requested", "browse:engines-result", "browse:engines-failed", "browse:profiles-requested", "browse:profiles-result", "browse:profiles-failed", "browse:kb-requested", "browse:kb-result", "browse:kb-failed", "browse:directory-requested", "browse:directory-result", "browse:directory-failed", "browse:conversations-requested", "browse:conversations-result", "browse:conversations-failed", "browse:click", "browse:resource-open", "browse:resource-viewed", "browse:entity-type-clicked", "panel:toggle", "panel:open", "panel:close", "shell:sidebar-toggle", "tabs:close", "tabs:reorder", "nav:link-clicked", "nav:push", "nav:external", "beckon:hover", "beckon:focus", "beckon:sparkle", "job:started", "job:assigned", "job:completed", "job:failed", "job:cancelled", "job:start", "job:assign", "job:report-progress", "job:complete", "job:fail", "job:checkpoint", "job:queued", "job:cancel-requested", "job:cancel", "job:conclude", "job:announce", "job:limits-requested", "job:limits-result", "job:limits-failed", "job:status-requested", "job:list-requested", "job:create", "job:claim", "job:status-result", "job:status-failed", "job:list-result", "job:list-failed", "job:created", "job:create-failed", "job:claimed", "job:claim-failed", "job:cancel-ok", "job:cancel-failed", "conversation:run-started", "conversation:tools-called", "conversation:tool-returned", "conversation:run-ended", "conversation:start-run", "conversation:start-run-ok", "conversation:start-run-failed", "conversation:call-tools", "conversation:call-tools-ok", "conversation:call-tools-failed", "conversation:return-tool", "conversation:return-tool-ok", "conversation:return-tool-failed", "conversation:end-run", "conversation:end-run-ok", "conversation:end-run-failed", "weave:applied", "smelt:settled", "weave:rebuild", "weave:rebuild-ok", "weave:rebuild-failed", "smelt:rebuild-anchors", "smelt:rebuild-anchors-ok", "smelt:rebuild-anchors-failed", "settings:theme-changed", "settings:line-numbers-toggled", "settings:locale-changed", "settings:hover-delay-changed", "bus:resume-gap", "session:joined", "session:left")

/** What a full client gives its transport to name on no scope: the channels every client hears, and every operation's reply channels. */
@Generated
public val BRIDGED_CHANNELS: List<String> = listOf("job:report-progress", "job:complete", "job:fail", "job:conclude", "job:announce", "smelt:settled", "frame:entity-type-added", "frame:tag-schema-added", "yield:created", "yield:updated", "yield:cloned", "yield:moved", "beckon:focus", "beckon:sparkle", "bus:resume-gap", "browse:resource-open", "browse:resource-viewed", "session:joined", "session:left", "browse:click", "yield:turn-added", "mark:conversation-named", "conversation:run-started", "conversation:run-ended", "bind:body-updated", "bind:body-update-failed", "browse:resource-result", "browse:resource-failed", "browse:resources-result", "browse:resources-failed", "browse:annotation-result", "browse:annotation-failed", "browse:annotation-history-result", "browse:annotation-history-failed", "browse:events-result", "browse:events-failed", "browse:entity-types-result", "browse:entity-types-failed", "browse:tag-schemas-result", "browse:tag-schemas-failed", "browse:engines-result", "browse:engines-failed", "browse:profiles-result", "browse:profiles-failed", "browse:kb-result", "browse:kb-failed", "browse:directory-result", "browse:directory-failed", "browse:conversations-result", "browse:conversations-failed", "frame:entity-type-add-ok", "frame:entity-type-add-failed", "frame:tag-schema-add-ok", "frame:tag-schema-add-failed", "gather:complete", "gather:failed", "gather:resource-complete", "gather:resource-failed", "gather:summary-result", "gather:summary-failed", "gather:referenced-by-result", "gather:referenced-by-failed", "gather:limits-result", "gather:limits-failed", "job:created", "job:create-failed", "job:status-result", "job:status-failed", "job:list-result", "job:list-failed", "job:limits-result", "job:limits-failed", "job:cancel-ok", "job:cancel-failed", "job:claimed", "job:claim-failed", "conversation:start-run-ok", "conversation:start-run-failed", "conversation:call-tools-ok", "conversation:call-tools-failed", "conversation:return-tool-ok", "conversation:return-tool-failed", "conversation:end-run-ok", "conversation:end-run-failed", "mark:create-ok", "mark:create-failed", "mark:commit-ok", "mark:commit-failed", "mark:delete-ok", "mark:delete-failed", "mark:archive-ok", "mark:archive-failed", "mark:unarchive-ok", "mark:unarchive-failed", "mark:update-entity-types-ok", "mark:update-entity-types-failed", "mark:name-conversation-ok", "mark:name-conversation-failed", "match:search-results", "match:search-failed", "match:resources-result", "match:resources-failed", "match:limits-result", "match:limits-failed", "weave:rebuild-ok", "weave:rebuild-failed", "smelt:rebuild-anchors-ok", "smelt:rebuild-anchors-failed", "yield:create-ok", "yield:create-failed", "yield:clone-persist-ok", "yield:clone-persist-failed", "yield:update-ok", "yield:update-failed", "yield:clone-created", "yield:clone-create-failed", "yield:clone-resource-result", "yield:clone-resource-failed", "yield:clone-token-generated", "yield:clone-token-failed", "yield:add-turn-ok", "yield:add-turn-failed")

/** The channels a resource's scope carries. */
@Generated
public val RESOURCE_SCOPED_CHANNELS: List<String> = listOf("mark:body-updated", "yield:representation-added", "yield:representation-removed", "mark:added", "mark:removed", "mark:entity-tag-added", "mark:entity-tag-removed", "mark:archived", "mark:unarchived", "job:started", "job:assigned", "job:completed", "job:failed", "job:cancelled")

/** The type of every event of the record. */
internal val PERSISTED: List<String> = listOf("yield:created", "yield:cloned", "yield:updated", "yield:moved", "yield:representation-added", "yield:representation-removed", "yield:turn-added", "mark:added", "mark:removed", "mark:body-updated", "mark:entity-tag-added", "mark:entity-tag-removed", "mark:archived", "mark:unarchived", "mark:conversation-named", "frame:entity-type-added", "frame:tag-schema-added", "principal:profiled", "job:started", "job:assigned", "job:completed", "job:failed", "job:cancelled", "conversation:run-started", "conversation:tools-called", "conversation:tool-returned", "conversation:run-ended")

/** Each event of the record, by its type, and the component schema of the payload it carries. */
@Generated
public val PERSISTED_EVENT_PAYLOADS: Map<String, String> = mapOf(
    "yield:created" to "ResourceCreatedPayload",
    "yield:cloned" to "ResourceClonedPayload",
    "yield:updated" to "ResourceUpdatedPayload",
    "yield:moved" to "ResourceMovedPayload",
    "yield:representation-added" to "RepresentationAddedPayload",
    "yield:representation-removed" to "RepresentationRemovedPayload",
    "yield:turn-added" to "TurnAddedPayload",
    "mark:added" to "AnnotationAddedPayload",
    "mark:removed" to "AnnotationRemovedPayload",
    "mark:body-updated" to "AnnotationBodyUpdatedPayload",
    "mark:entity-tag-added" to "EntityTagChangedPayload",
    "mark:entity-tag-removed" to "EntityTagChangedPayload",
    "mark:archived" to "ResourceArchivedPayload",
    "mark:unarchived" to "ResourceUnarchivedPayload",
    "mark:conversation-named" to "ConversationNamedPayload",
    "frame:entity-type-added" to "EntityTypeAddedPayload",
    "frame:tag-schema-added" to "TagSchemaAddedPayload",
    "principal:profiled" to "PrincipalProfiledPayload",
    "job:started" to "JobStartedPayload",
    "job:assigned" to "JobAssignedPayload",
    "job:completed" to "JobCompletedPayload",
    "job:failed" to "JobFailedPayload",
    "job:cancelled" to "JobCancelledPayload",
    "conversation:run-started" to "RunStartedPayload",
    "conversation:tools-called" to "ToolsCalledPayload",
    "conversation:tool-returned" to "ToolReturnedPayload",
    "conversation:run-ended" to "RunEndedPayload",
)

/** Each channel, by its name, and the component schema the gateway validates a payload emitted on it against: null where it validates none. */
@Generated
public val CHANNEL_SCHEMAS: Map<String, String?> = mapOf(
    "yield:created" to null,
    "yield:cloned" to null,
    "yield:updated" to null,
    "yield:moved" to null,
    "yield:representation-added" to null,
    "yield:representation-removed" to null,
    "yield:turn-added" to null,
    "yield:create" to "YieldCreateCommand",
    "yield:clone-persist" to "YieldClonePersistCommand",
    "yield:update" to "YieldUpdateCommand",
    "yield:clone" to null,
    "yield:clone-token-requested" to "YieldCloneTokenRequest",
    "yield:clone-resource-requested" to "YieldCloneResourceRequest",
    "yield:clone-create" to "YieldCloneCreateCommand",
    "yield:create-ok" to "YieldCreateOk",
    "yield:create-failed" to "CommandError",
    "yield:clone-persist-ok" to "YieldClonePersistOk",
    "yield:clone-persist-failed" to null,
    "yield:update-ok" to "YieldUpdateOk",
    "yield:update-failed" to null,
    "yield:clone-token-generated" to null,
    "yield:clone-token-failed" to null,
    "yield:clone-resource-result" to null,
    "yield:clone-resource-failed" to null,
    "yield:clone-created" to "YieldCloneCreated",
    "yield:clone-create-failed" to null,
    "yield:add-turn" to "YieldAddTurnCommand",
    "yield:add-turn-ok" to null,
    "yield:add-turn-failed" to "CommandError",
    "mark:added" to null,
    "mark:removed" to null,
    "mark:body-updated" to null,
    "mark:entity-tag-added" to null,
    "mark:entity-tag-removed" to null,
    "frame:entity-type-added" to null,
    "frame:tag-schema-added" to null,
    "mark:archived" to null,
    "mark:unarchived" to null,
    "mark:conversation-named" to null,
    "mark:create-request" to "MarkCreateRequest",
    "mark:delete" to "MarkDeleteCommand",
    "mark:update-body" to "MarkUpdateBodyCommand",
    "mark:archive" to "MarkArchiveCommand",
    "mark:unarchive" to "MarkUnarchiveCommand",
    "mark:update-entity-types" to "MarkUpdateEntityTypesCommand",
    "frame:add-entity-type" to "FrameAddEntityTypeCommand",
    "frame:add-tag-schema" to "FrameAddTagSchemaCommand",
    "mark:create-ok" to "MarkCreateOk",
    "mark:create-failed" to "CommandError",
    "mark:commit" to "MarkCommitCommand",
    "mark:commit-ok" to "MarkCommitOk",
    "mark:commit-failed" to "CommandError",
    "mark:delete-ok" to "MarkDeleteOk",
    "mark:delete-failed" to "CommandError",
    "mark:archive-ok" to null,
    "mark:archive-failed" to "CommandError",
    "mark:unarchive-ok" to null,
    "mark:unarchive-failed" to "CommandError",
    "mark:update-entity-types-ok" to null,
    "mark:update-entity-types-failed" to "CommandError",
    "mark:name-conversation" to "MarkNameConversationCommand",
    "mark:name-conversation-ok" to null,
    "mark:name-conversation-failed" to "CommandError",
    "mark:body-update-failed" to "CommandError",
    "frame:entity-type-add-ok" to "FrameAddOk",
    "frame:entity-type-add-failed" to "CommandError",
    "frame:tag-schema-add-ok" to "FrameAddOk",
    "frame:tag-schema-add-failed" to "CommandError",
    "principal:profiled" to null,
    "principal:profile" to null,
    "mark:requested" to "MarkRequestedEvent",
    "mark:submit" to "MarkSubmitEvent",
    "mark:delegate-timeout" to null,
    "mark:create-error" to null,
    "mark:delete-error" to null,
    "bind:body-error" to null,
    "bind:initiate" to "BindInitiateCommand",
    "bind:update-body" to "BindUpdateBodyCommand",
    "bind:body-updated" to "BindBodyUpdated",
    "bind:body-update-failed" to "CommandError",
    "match:search-requested" to "MatchSearchRequest",
    "match:search-results" to "MatchSearchResult",
    "match:search-failed" to "MatchSearchFailed",
    "match:resources-requested" to "MatchResourcesRequest",
    "match:resources-result" to "MatchResourcesResult",
    "match:resources-failed" to null,
    "match:limits-requested" to "InferenceLimitsRequest",
    "match:limits-result" to "InferenceLimitsResult",
    "match:limits-failed" to null,
    "gather:requested" to "GatherAnnotationRequest",
    "gather:complete" to "GatherAnnotationComplete",
    "gather:failed" to null,
    "gather:resource-requested" to "GatherResourceRequest",
    "gather:resource-complete" to "GatherResourceComplete",
    "gather:resource-failed" to null,
    "gather:summary-requested" to "GatherSummaryRequest",
    "gather:summary-result" to null,
    "gather:summary-failed" to null,
    "gather:referenced-by-requested" to "GatherReferencedByRequest",
    "gather:referenced-by-result" to "GatherReferencedByResult",
    "gather:referenced-by-failed" to null,
    "gather:limits-requested" to "InferenceLimitsRequest",
    "gather:limits-result" to "InferenceLimitsResult",
    "gather:limits-failed" to null,
    "browse:resource-requested" to "BrowseResourceRequest",
    "browse:resource-result" to "BrowseResourceResult",
    "browse:resource-failed" to null,
    "browse:resources-requested" to "BrowseResourcesRequest",
    "browse:resources-result" to "BrowseResourcesResult",
    "browse:resources-failed" to null,
    "browse:annotation-requested" to "BrowseAnnotationRequest",
    "browse:annotation-result" to "BrowseAnnotationResult",
    "browse:annotation-failed" to null,
    "browse:events-requested" to "BrowseEventsRequest",
    "browse:events-result" to "BrowseEventsResult",
    "browse:events-failed" to null,
    "browse:annotation-history-requested" to "BrowseAnnotationHistoryRequest",
    "browse:annotation-history-result" to "BrowseAnnotationHistoryResult",
    "browse:annotation-history-failed" to null,
    "browse:entity-types-requested" to "BrowseEntityTypesRequest",
    "browse:entity-types-result" to "BrowseEntityTypesResult",
    "browse:entity-types-failed" to null,
    "browse:tag-schemas-requested" to "BrowseTagSchemasRequest",
    "browse:tag-schemas-result" to "BrowseTagSchemasResult",
    "browse:tag-schemas-failed" to null,
    "browse:engines-requested" to "BrowseEnginesRequest",
    "browse:engines-result" to "BrowseEnginesResult",
    "browse:engines-failed" to null,
    "browse:profiles-requested" to "BrowseProfilesRequest",
    "browse:profiles-result" to "BrowseProfilesResult",
    "browse:profiles-failed" to null,
    "browse:kb-requested" to "BrowseKbRequest",
    "browse:kb-result" to "BrowseKbResult",
    "browse:kb-failed" to null,
    "browse:directory-requested" to "BrowseDirectoryRequest",
    "browse:directory-result" to "BrowseDirectoryResult",
    "browse:directory-failed" to null,
    "browse:conversations-requested" to "BrowseConversationsRequest",
    "browse:conversations-result" to "BrowseConversationsResult",
    "browse:conversations-failed" to "CommandError",
    "browse:click" to "BrowseClickEvent",
    "browse:resource-open" to "BrowseResourceOpenEvent",
    "browse:resource-viewed" to "BrowseResourceViewedEvent",
    "browse:entity-type-clicked" to "BrowseEntityTypeClickedEvent",
    "panel:toggle" to "BrowsePanelToggleEvent",
    "panel:open" to null,
    "panel:close" to null,
    "shell:sidebar-toggle" to null,
    "tabs:close" to "BrowseResourceCloseEvent",
    "tabs:reorder" to "BrowseResourceReorderEvent",
    "nav:link-clicked" to "BrowseLinkClickedEvent",
    "nav:push" to "BrowseRouterPushEvent",
    "nav:external" to null,
    "beckon:hover" to "BeckonHoverEvent",
    "beckon:focus" to "BeckonFocusEvent",
    "beckon:sparkle" to "BeckonSparkleEvent",
    "job:started" to null,
    "job:assigned" to null,
    "job:completed" to null,
    "job:failed" to null,
    "job:cancelled" to null,
    "job:start" to "JobStartCommand",
    "job:assign" to "JobAssignCommand",
    "job:report-progress" to "JobReportProgressCommand",
    "job:complete" to "JobCompleteCommand",
    "job:fail" to "JobFailCommand",
    "job:checkpoint" to "JobCheckpointCommand",
    "job:queued" to "JobQueuedEvent",
    "job:cancel-requested" to "JobCancelRequest",
    "job:cancel" to "JobCancelCommand",
    "job:conclude" to "JobConclusion",
    "job:announce" to "JobAnnouncement",
    "job:limits-requested" to "InferenceLimitsRequest",
    "job:limits-result" to "InferenceLimitsResult",
    "job:limits-failed" to null,
    "job:status-requested" to "JobStatusRequest",
    "job:list-requested" to "JobListRequest",
    "job:create" to "JobCreateCommand",
    "job:claim" to "JobClaimCommand",
    "job:status-result" to "JobStatusResult",
    "job:status-failed" to null,
    "job:list-result" to "JobListResult",
    "job:list-failed" to null,
    "job:created" to "JobCreatedResult",
    "job:create-failed" to null,
    "job:claimed" to null,
    "job:claim-failed" to null,
    "job:cancel-ok" to null,
    "job:cancel-failed" to "CommandError",
    "conversation:run-started" to null,
    "conversation:tools-called" to null,
    "conversation:tool-returned" to null,
    "conversation:run-ended" to null,
    "conversation:start-run" to "ConversationStartRunCommand",
    "conversation:start-run-ok" to null,
    "conversation:start-run-failed" to "CommandError",
    "conversation:call-tools" to "ConversationCallToolsCommand",
    "conversation:call-tools-ok" to null,
    "conversation:call-tools-failed" to "CommandError",
    "conversation:return-tool" to "ConversationReturnToolCommand",
    "conversation:return-tool-ok" to null,
    "conversation:return-tool-failed" to "CommandError",
    "conversation:end-run" to "ConversationEndRunCommand",
    "conversation:end-run-ok" to null,
    "conversation:end-run-failed" to "CommandError",
    "settings:theme-changed" to "SettingsThemeChangedEvent",
    "settings:line-numbers-toggled" to null,
    "settings:locale-changed" to "SettingsLocaleChangedEvent",
    "settings:hover-delay-changed" to "SettingsHoverDelayChangedEvent",
    "weave:applied" to null,
    "smelt:settled" to null,
    "weave:rebuild" to "WeaveRebuildCommand",
    "weave:rebuild-ok" to null,
    "weave:rebuild-failed" to null,
    "smelt:rebuild-anchors" to "SmeltRebuildAnchorsCommand",
    "smelt:rebuild-anchors-ok" to null,
    "smelt:rebuild-anchors-failed" to null,
    "bus:resume-gap" to null,
    "session:joined" to null,
    "session:left" to null,
)
