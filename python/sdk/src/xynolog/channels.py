# Generated from protocol/specs/src/bus/registry.json; do not edit.
# Regenerate: make generate (codegen/lib/bus/python.ml)
# ruff: noqa: E501, I001, RUF002, RUF022, RUF100

"""Every channel of the bus, typed by the payload it carries.

A constant names its channel and holds its payload's type, so a function that
takes a `Channel[P]` and a `P` is refused another channel's payload by a type
checker. The payload types are the protocol's own (`xynolog.types`); which
belongs to which channel is the registry's to say, and is derived here from
each channel's shape.

A channel a resource's scope carries is a `ScopedChannel[P, E]`, by the
registry's `audience`: it is read for a resource, and a type checker refuses
a read of one that names none.

A channel that carries events of the record carries the stored event, and
names the type `E` of the event's own payload too, by the registry's
`payload`: a `ScopedChannel[P, E]`, or a `RecordedChannel[P, E]` where
the event concerns the whole knowledge base. `MARK_ADDED.event(stored)` is
an `AnnotationAddedPayload`, and a stored event of another type is refused.
"""

from collections.abc import Mapping
from types import MappingProxyType
from typing import Final

from xynolog.channel import AnyChannel, Channel, RecordedChannel, ScopedChannel
from xynolog.model import Empty, Response
from xynolog.types import (
    AnnotationAddedPayload,
    AnnotationBodyUpdatedPayload,
    AnnotationRemovedPayload,
    BeckonFocusEvent,
    BeckonHoverEvent,
    BeckonSparkleEvent,
    BindBodyUpdated,
    BindInitiateCommand,
    BindUpdateBodyCommand,
    BrowseAnnotationHistoryRequest,
    BrowseAnnotationHistoryResult,
    BrowseAnnotationRequest,
    BrowseAnnotationResult,
    BrowseClickEvent,
    BrowseConversationsRequest,
    BrowseConversationsResult,
    BrowseDirectoryFailed,
    BrowseDirectoryRequest,
    BrowseDirectoryResult,
    BrowseEnginesRequest,
    BrowseEnginesResult,
    BrowseEntityTypeClickedEvent,
    BrowseEntityTypesRequest,
    BrowseEntityTypesResult,
    BrowseEventsRequest,
    BrowseEventsResult,
    BrowseExternalNavigateEvent,
    BrowseKbRequest,
    BrowseKbResult,
    BrowseLinkClickedEvent,
    BrowsePanelOpenEvent,
    BrowsePanelToggleEvent,
    BrowseProfilesRequest,
    BrowseProfilesResult,
    BrowseResourceCloseEvent,
    BrowseResourceOpenEvent,
    BrowseResourceReorderEvent,
    BrowseResourceRequest,
    BrowseResourceResult,
    BrowseResourceViewedEvent,
    BrowseResourcesRequest,
    BrowseResourcesResult,
    BrowseRouterPushEvent,
    BrowseTagSchemasRequest,
    BrowseTagSchemasResult,
    BusResumeGap,
    ChannelName,
    CloneResourceWithTokenResponse,
    CommandError,
    ContextualSummaryResponse,
    ConversationCallToolsCommand,
    ConversationEndRunCommand,
    ConversationNamedPayload,
    ConversationReturnToolCommand,
    ConversationStartRunCommand,
    EnrichedResourceEvent,
    EntityTagChangedPayload,
    EntityTypeAddedPayload,
    FrameAddEntityTypeCommand,
    FrameAddOk,
    FrameAddTagSchemaCommand,
    GatherAnnotationComplete,
    GatherAnnotationRequest,
    GatherFailed,
    GatherReferencedByRequest,
    GatherReferencedByResult,
    GatherResourceComplete,
    GatherResourceFailed,
    GatherResourceRequest,
    GatherSummaryRequest,
    GetResourceByTokenResponse,
    InferenceLimitsRequest,
    InferenceLimitsResult,
    JobAnnouncement,
    JobAssignCommand,
    JobAssignedPayload,
    JobCancelCommand,
    JobCancelRequest,
    JobCancelResult,
    JobCancelledPayload,
    JobCheckpointCommand,
    JobClaimCommand,
    JobClaimedResult,
    JobCompleteCommand,
    JobCompletedPayload,
    JobConclusion,
    JobCreateCommand,
    JobCreatedResult,
    JobFailCommand,
    JobFailedPayload,
    JobListRequest,
    JobListResult,
    JobQueuedEvent,
    JobReportProgressCommand,
    JobStartCommand,
    JobStartedPayload,
    JobStatusRequest,
    JobStatusResult,
    MarkArchiveCommand,
    MarkCommitCommand,
    MarkCommitOk,
    MarkCreateOk,
    MarkCreateRequest,
    MarkDelegateTimeoutEvent,
    MarkDeleteCommand,
    MarkDeleteOk,
    MarkNameConversationCommand,
    MarkRequestedEvent,
    MarkSubmitEvent,
    MarkUnarchiveCommand,
    MarkUpdateBodyCommand,
    MarkUpdateEntityTypesCommand,
    MatchResourcesRequest,
    MatchResourcesResult,
    MatchSearchFailed,
    MatchSearchRequest,
    MatchSearchResult,
    PrincipalProfileCommand,
    PrincipalProfiledPayload,
    RepresentationAddedPayload,
    RepresentationRemovedPayload,
    ResourceArchivedPayload,
    ResourceClonedPayload,
    ResourceCreatedPayload,
    ResourceErrorEvent,
    ResourceMovedPayload,
    ResourceUnarchivedPayload,
    ResourceUpdatedPayload,
    RunEndedPayload,
    RunStartedPayload,
    SessionJoinedEvent,
    SessionLeftEvent,
    SettingsHoverDelayChangedEvent,
    SettingsLocaleChangedEvent,
    SettingsThemeChangedEvent,
    SmeltRebuildAnchorsCommand,
    SmeltSettled,
    StoredEventResponse,
    TagSchemaAddedPayload,
    ToolReturnedPayload,
    ToolsCalledPayload,
    TurnAddedPayload,
    WeaveApplied,
    WeaveRebuildCommand,
    YieldAddTurnCommand,
    YieldCloneCreateCommand,
    YieldCloneCreated,
    YieldClonePersistCommand,
    YieldClonePersistOk,
    YieldCloneResourceRequest,
    YieldCloneTokenRequest,
    YieldCreateCommand,
    YieldCreateOk,
    YieldUpdateCommand,
    YieldUpdateOk,
)

__all__ = [
    "BRIDGED_CHANNELS",
    "CHANNELS",
    "CHANNEL_NAMES",
    "CHANNEL_SCHEMAS",
    "PERSISTED_EVENT_TYPES",
    "RESOURCE_SCOPED_CHANNELS",
    "TRACE_FIELD",
    "USER_FIELD",
    "BECKON_FOCUS",
    "BECKON_HOVER",
    "BECKON_SPARKLE",
    "BIND_BODY_ERROR",
    "BIND_BODY_UPDATED",
    "BIND_BODY_UPDATE_FAILED",
    "BIND_INITIATE",
    "BIND_UPDATE_BODY",
    "BROWSE_ANNOTATION_FAILED",
    "BROWSE_ANNOTATION_HISTORY_FAILED",
    "BROWSE_ANNOTATION_HISTORY_REQUESTED",
    "BROWSE_ANNOTATION_HISTORY_RESULT",
    "BROWSE_ANNOTATION_REQUESTED",
    "BROWSE_ANNOTATION_RESULT",
    "BROWSE_CLICK",
    "BROWSE_CONVERSATIONS_FAILED",
    "BROWSE_CONVERSATIONS_REQUESTED",
    "BROWSE_CONVERSATIONS_RESULT",
    "BROWSE_DIRECTORY_FAILED",
    "BROWSE_DIRECTORY_REQUESTED",
    "BROWSE_DIRECTORY_RESULT",
    "BROWSE_ENGINES_FAILED",
    "BROWSE_ENGINES_REQUESTED",
    "BROWSE_ENGINES_RESULT",
    "BROWSE_ENTITY_TYPES_FAILED",
    "BROWSE_ENTITY_TYPES_REQUESTED",
    "BROWSE_ENTITY_TYPES_RESULT",
    "BROWSE_ENTITY_TYPE_CLICKED",
    "BROWSE_EVENTS_FAILED",
    "BROWSE_EVENTS_REQUESTED",
    "BROWSE_EVENTS_RESULT",
    "BROWSE_KB_FAILED",
    "BROWSE_KB_REQUESTED",
    "BROWSE_KB_RESULT",
    "BROWSE_PROFILES_FAILED",
    "BROWSE_PROFILES_REQUESTED",
    "BROWSE_PROFILES_RESULT",
    "BROWSE_RESOURCES_FAILED",
    "BROWSE_RESOURCES_REQUESTED",
    "BROWSE_RESOURCES_RESULT",
    "BROWSE_RESOURCE_FAILED",
    "BROWSE_RESOURCE_OPEN",
    "BROWSE_RESOURCE_REQUESTED",
    "BROWSE_RESOURCE_RESULT",
    "BROWSE_RESOURCE_VIEWED",
    "BROWSE_TAG_SCHEMAS_FAILED",
    "BROWSE_TAG_SCHEMAS_REQUESTED",
    "BROWSE_TAG_SCHEMAS_RESULT",
    "BUS_RESUME_GAP",
    "CONVERSATION_CALL_TOOLS",
    "CONVERSATION_CALL_TOOLS_FAILED",
    "CONVERSATION_CALL_TOOLS_OK",
    "CONVERSATION_END_RUN",
    "CONVERSATION_END_RUN_FAILED",
    "CONVERSATION_END_RUN_OK",
    "CONVERSATION_RETURN_TOOL",
    "CONVERSATION_RETURN_TOOL_FAILED",
    "CONVERSATION_RETURN_TOOL_OK",
    "CONVERSATION_RUN_ENDED",
    "CONVERSATION_RUN_STARTED",
    "CONVERSATION_START_RUN",
    "CONVERSATION_START_RUN_FAILED",
    "CONVERSATION_START_RUN_OK",
    "CONVERSATION_TOOLS_CALLED",
    "CONVERSATION_TOOL_RETURNED",
    "FRAME_ADD_ENTITY_TYPE",
    "FRAME_ADD_TAG_SCHEMA",
    "FRAME_ENTITY_TYPE_ADDED",
    "FRAME_ENTITY_TYPE_ADD_FAILED",
    "FRAME_ENTITY_TYPE_ADD_OK",
    "FRAME_TAG_SCHEMA_ADDED",
    "FRAME_TAG_SCHEMA_ADD_FAILED",
    "FRAME_TAG_SCHEMA_ADD_OK",
    "GATHER_COMPLETE",
    "GATHER_FAILED",
    "GATHER_LIMITS_FAILED",
    "GATHER_LIMITS_REQUESTED",
    "GATHER_LIMITS_RESULT",
    "GATHER_REFERENCED_BY_FAILED",
    "GATHER_REFERENCED_BY_REQUESTED",
    "GATHER_REFERENCED_BY_RESULT",
    "GATHER_REQUESTED",
    "GATHER_RESOURCE_COMPLETE",
    "GATHER_RESOURCE_FAILED",
    "GATHER_RESOURCE_REQUESTED",
    "GATHER_SUMMARY_FAILED",
    "GATHER_SUMMARY_REQUESTED",
    "GATHER_SUMMARY_RESULT",
    "JOB_ANNOUNCE",
    "JOB_ASSIGN",
    "JOB_ASSIGNED",
    "JOB_CANCEL",
    "JOB_CANCELLED",
    "JOB_CANCEL_FAILED",
    "JOB_CANCEL_OK",
    "JOB_CANCEL_REQUESTED",
    "JOB_CHECKPOINT",
    "JOB_CLAIM",
    "JOB_CLAIMED",
    "JOB_CLAIM_FAILED",
    "JOB_COMPLETE",
    "JOB_COMPLETED",
    "JOB_CONCLUDE",
    "JOB_CREATE",
    "JOB_CREATED",
    "JOB_CREATE_FAILED",
    "JOB_FAIL",
    "JOB_FAILED",
    "JOB_LIMITS_FAILED",
    "JOB_LIMITS_REQUESTED",
    "JOB_LIMITS_RESULT",
    "JOB_LIST_FAILED",
    "JOB_LIST_REQUESTED",
    "JOB_LIST_RESULT",
    "JOB_QUEUED",
    "JOB_REPORT_PROGRESS",
    "JOB_START",
    "JOB_STARTED",
    "JOB_STATUS_FAILED",
    "JOB_STATUS_REQUESTED",
    "JOB_STATUS_RESULT",
    "MARK_ADDED",
    "MARK_ARCHIVE",
    "MARK_ARCHIVED",
    "MARK_ARCHIVE_FAILED",
    "MARK_ARCHIVE_OK",
    "MARK_BODY_UPDATED",
    "MARK_BODY_UPDATE_FAILED",
    "MARK_COMMIT",
    "MARK_COMMIT_FAILED",
    "MARK_COMMIT_OK",
    "MARK_CONVERSATION_NAMED",
    "MARK_CREATE_ERROR",
    "MARK_CREATE_FAILED",
    "MARK_CREATE_OK",
    "MARK_CREATE_REQUEST",
    "MARK_DELEGATE_TIMEOUT",
    "MARK_DELETE",
    "MARK_DELETE_ERROR",
    "MARK_DELETE_FAILED",
    "MARK_DELETE_OK",
    "MARK_ENTITY_TAG_ADDED",
    "MARK_ENTITY_TAG_REMOVED",
    "MARK_NAME_CONVERSATION",
    "MARK_NAME_CONVERSATION_FAILED",
    "MARK_NAME_CONVERSATION_OK",
    "MARK_REMOVED",
    "MARK_REQUESTED",
    "MARK_SUBMIT",
    "MARK_UNARCHIVE",
    "MARK_UNARCHIVED",
    "MARK_UNARCHIVE_FAILED",
    "MARK_UNARCHIVE_OK",
    "MARK_UPDATE_BODY",
    "MARK_UPDATE_ENTITY_TYPES",
    "MARK_UPDATE_ENTITY_TYPES_FAILED",
    "MARK_UPDATE_ENTITY_TYPES_OK",
    "MATCH_LIMITS_FAILED",
    "MATCH_LIMITS_REQUESTED",
    "MATCH_LIMITS_RESULT",
    "MATCH_RESOURCES_FAILED",
    "MATCH_RESOURCES_REQUESTED",
    "MATCH_RESOURCES_RESULT",
    "MATCH_SEARCH_FAILED",
    "MATCH_SEARCH_REQUESTED",
    "MATCH_SEARCH_RESULTS",
    "NAV_EXTERNAL",
    "NAV_LINK_CLICKED",
    "NAV_PUSH",
    "PANEL_CLOSE",
    "PANEL_OPEN",
    "PANEL_TOGGLE",
    "PRINCIPAL_PROFILE",
    "PRINCIPAL_PROFILED",
    "SESSION_JOINED",
    "SESSION_LEFT",
    "SETTINGS_HOVER_DELAY_CHANGED",
    "SETTINGS_LINE_NUMBERS_TOGGLED",
    "SETTINGS_LOCALE_CHANGED",
    "SETTINGS_THEME_CHANGED",
    "SHELL_SIDEBAR_TOGGLE",
    "SMELT_REBUILD_ANCHORS",
    "SMELT_REBUILD_ANCHORS_FAILED",
    "SMELT_REBUILD_ANCHORS_OK",
    "SMELT_SETTLED",
    "TABS_CLOSE",
    "TABS_REORDER",
    "WEAVE_APPLIED",
    "WEAVE_REBUILD",
    "WEAVE_REBUILD_FAILED",
    "WEAVE_REBUILD_OK",
    "YIELD_ADD_TURN",
    "YIELD_ADD_TURN_FAILED",
    "YIELD_ADD_TURN_OK",
    "YIELD_CLONE",
    "YIELD_CLONED",
    "YIELD_CLONE_CREATE",
    "YIELD_CLONE_CREATED",
    "YIELD_CLONE_CREATE_FAILED",
    "YIELD_CLONE_PERSIST",
    "YIELD_CLONE_PERSIST_FAILED",
    "YIELD_CLONE_PERSIST_OK",
    "YIELD_CLONE_RESOURCE_FAILED",
    "YIELD_CLONE_RESOURCE_REQUESTED",
    "YIELD_CLONE_RESOURCE_RESULT",
    "YIELD_CLONE_TOKEN_FAILED",
    "YIELD_CLONE_TOKEN_GENERATED",
    "YIELD_CLONE_TOKEN_REQUESTED",
    "YIELD_CREATE",
    "YIELD_CREATED",
    "YIELD_CREATE_FAILED",
    "YIELD_CREATE_OK",
    "YIELD_MOVED",
    "YIELD_REPRESENTATION_ADDED",
    "YIELD_REPRESENTATION_REMOVED",
    "YIELD_TURN_ADDED",
    "YIELD_UPDATE",
    "YIELD_UPDATED",
    "YIELD_UPDATE_FAILED",
    "YIELD_UPDATE_OK",
]

CHANNEL_NAMES: Final[tuple[ChannelName, ...]] = (
    "yield:created",
    "yield:cloned",
    "yield:updated",
    "yield:moved",
    "yield:representation-added",
    "yield:representation-removed",
    "yield:turn-added",
    "yield:create",
    "yield:clone-persist",
    "yield:update",
    "yield:clone",
    "yield:clone-token-requested",
    "yield:clone-resource-requested",
    "yield:clone-create",
    "yield:create-ok",
    "yield:create-failed",
    "yield:clone-persist-ok",
    "yield:clone-persist-failed",
    "yield:update-ok",
    "yield:update-failed",
    "yield:clone-token-generated",
    "yield:clone-token-failed",
    "yield:clone-resource-result",
    "yield:clone-resource-failed",
    "yield:clone-created",
    "yield:clone-create-failed",
    "yield:add-turn",
    "yield:add-turn-ok",
    "yield:add-turn-failed",
    "mark:added",
    "mark:removed",
    "mark:body-updated",
    "mark:entity-tag-added",
    "mark:entity-tag-removed",
    "mark:archived",
    "mark:unarchived",
    "mark:conversation-named",
    "mark:create-request",
    "mark:delete",
    "mark:update-body",
    "mark:archive",
    "mark:unarchive",
    "mark:update-entity-types",
    "mark:create-ok",
    "mark:create-failed",
    "mark:commit",
    "mark:commit-ok",
    "mark:commit-failed",
    "mark:delete-ok",
    "mark:delete-failed",
    "mark:archive-ok",
    "mark:archive-failed",
    "mark:unarchive-ok",
    "mark:unarchive-failed",
    "mark:update-entity-types-ok",
    "mark:update-entity-types-failed",
    "mark:name-conversation",
    "mark:name-conversation-ok",
    "mark:name-conversation-failed",
    "mark:body-update-failed",
    "mark:requested",
    "mark:submit",
    "mark:delegate-timeout",
    "mark:create-error",
    "mark:delete-error",
    "bind:body-error",
    "frame:entity-type-added",
    "frame:tag-schema-added",
    "frame:add-entity-type",
    "frame:add-tag-schema",
    "frame:entity-type-add-ok",
    "frame:entity-type-add-failed",
    "frame:tag-schema-add-ok",
    "frame:tag-schema-add-failed",
    "principal:profiled",
    "principal:profile",
    "bind:initiate",
    "bind:update-body",
    "bind:body-updated",
    "bind:body-update-failed",
    "match:search-requested",
    "match:search-results",
    "match:search-failed",
    "match:resources-requested",
    "match:resources-result",
    "match:resources-failed",
    "match:limits-requested",
    "match:limits-result",
    "match:limits-failed",
    "gather:requested",
    "gather:complete",
    "gather:failed",
    "gather:resource-requested",
    "gather:resource-complete",
    "gather:resource-failed",
    "gather:summary-requested",
    "gather:summary-result",
    "gather:summary-failed",
    "gather:referenced-by-requested",
    "gather:referenced-by-result",
    "gather:referenced-by-failed",
    "gather:limits-requested",
    "gather:limits-result",
    "gather:limits-failed",
    "browse:resource-requested",
    "browse:resource-result",
    "browse:resource-failed",
    "browse:resources-requested",
    "browse:resources-result",
    "browse:resources-failed",
    "browse:annotation-requested",
    "browse:annotation-result",
    "browse:annotation-failed",
    "browse:events-requested",
    "browse:events-result",
    "browse:events-failed",
    "browse:annotation-history-requested",
    "browse:annotation-history-result",
    "browse:annotation-history-failed",
    "browse:entity-types-requested",
    "browse:entity-types-result",
    "browse:entity-types-failed",
    "browse:tag-schemas-requested",
    "browse:tag-schemas-result",
    "browse:tag-schemas-failed",
    "browse:engines-requested",
    "browse:engines-result",
    "browse:engines-failed",
    "browse:profiles-requested",
    "browse:profiles-result",
    "browse:profiles-failed",
    "browse:kb-requested",
    "browse:kb-result",
    "browse:kb-failed",
    "browse:directory-requested",
    "browse:directory-result",
    "browse:directory-failed",
    "browse:conversations-requested",
    "browse:conversations-result",
    "browse:conversations-failed",
    "browse:click",
    "browse:resource-open",
    "browse:resource-viewed",
    "browse:entity-type-clicked",
    "panel:toggle",
    "panel:open",
    "panel:close",
    "shell:sidebar-toggle",
    "tabs:close",
    "tabs:reorder",
    "nav:link-clicked",
    "nav:push",
    "nav:external",
    "beckon:hover",
    "beckon:focus",
    "beckon:sparkle",
    "job:started",
    "job:assigned",
    "job:completed",
    "job:failed",
    "job:cancelled",
    "job:start",
    "job:assign",
    "job:report-progress",
    "job:complete",
    "job:fail",
    "job:checkpoint",
    "job:queued",
    "job:cancel-requested",
    "job:cancel",
    "job:conclude",
    "job:announce",
    "job:limits-requested",
    "job:limits-result",
    "job:limits-failed",
    "job:status-requested",
    "job:list-requested",
    "job:create",
    "job:claim",
    "job:status-result",
    "job:status-failed",
    "job:list-result",
    "job:list-failed",
    "job:created",
    "job:create-failed",
    "job:claimed",
    "job:claim-failed",
    "job:cancel-ok",
    "job:cancel-failed",
    "conversation:run-started",
    "conversation:tools-called",
    "conversation:tool-returned",
    "conversation:run-ended",
    "conversation:start-run",
    "conversation:start-run-ok",
    "conversation:start-run-failed",
    "conversation:call-tools",
    "conversation:call-tools-ok",
    "conversation:call-tools-failed",
    "conversation:return-tool",
    "conversation:return-tool-ok",
    "conversation:return-tool-failed",
    "conversation:end-run",
    "conversation:end-run-ok",
    "conversation:end-run-failed",
    "weave:applied",
    "smelt:settled",
    "weave:rebuild",
    "weave:rebuild-ok",
    "weave:rebuild-failed",
    "smelt:rebuild-anchors",
    "smelt:rebuild-anchors-ok",
    "smelt:rebuild-anchors-failed",
    "settings:theme-changed",
    "settings:line-numbers-toggled",
    "settings:locale-changed",
    "settings:hover-delay-changed",
    "bus:resume-gap",
    "session:joined",
    "session:left",
)

YIELD_CREATED: Final = RecordedChannel[StoredEventResponse, ResourceCreatedPayload](
    "yield:created", StoredEventResponse, ResourceCreatedPayload
)
YIELD_CLONED: Final = RecordedChannel[StoredEventResponse, ResourceClonedPayload](
    "yield:cloned", StoredEventResponse, ResourceClonedPayload
)
YIELD_UPDATED: Final = RecordedChannel[StoredEventResponse, ResourceUpdatedPayload](
    "yield:updated", StoredEventResponse, ResourceUpdatedPayload
)
YIELD_MOVED: Final = RecordedChannel[StoredEventResponse, ResourceMovedPayload]("yield:moved", StoredEventResponse, ResourceMovedPayload)
YIELD_REPRESENTATION_ADDED: Final = ScopedChannel[StoredEventResponse, RepresentationAddedPayload](
    "yield:representation-added", StoredEventResponse, RepresentationAddedPayload
)
YIELD_REPRESENTATION_REMOVED: Final = ScopedChannel[StoredEventResponse, RepresentationRemovedPayload](
    "yield:representation-removed", StoredEventResponse, RepresentationRemovedPayload
)
YIELD_TURN_ADDED: Final = RecordedChannel[StoredEventResponse, TurnAddedPayload]("yield:turn-added", StoredEventResponse, TurnAddedPayload)
YIELD_CREATE: Final = Channel[YieldCreateCommand]("yield:create", YieldCreateCommand)
YIELD_CLONE_PERSIST: Final = Channel[YieldClonePersistCommand]("yield:clone-persist", YieldClonePersistCommand)
YIELD_UPDATE: Final = Channel[YieldUpdateCommand]("yield:update", YieldUpdateCommand)
YIELD_CLONE: Final = Channel[Empty]("yield:clone", Empty)
YIELD_CLONE_TOKEN_REQUESTED: Final = Channel[YieldCloneTokenRequest]("yield:clone-token-requested", YieldCloneTokenRequest)
YIELD_CLONE_RESOURCE_REQUESTED: Final = Channel[YieldCloneResourceRequest]("yield:clone-resource-requested", YieldCloneResourceRequest)
YIELD_CLONE_CREATE: Final = Channel[YieldCloneCreateCommand]("yield:clone-create", YieldCloneCreateCommand)
YIELD_CREATE_OK: Final = Channel[YieldCreateOk]("yield:create-ok", YieldCreateOk)
YIELD_CREATE_FAILED: Final = Channel[CommandError]("yield:create-failed", CommandError)
YIELD_CLONE_PERSIST_OK: Final = Channel[YieldClonePersistOk]("yield:clone-persist-ok", YieldClonePersistOk)
YIELD_CLONE_PERSIST_FAILED: Final = Channel[CommandError]("yield:clone-persist-failed", CommandError)
YIELD_UPDATE_OK: Final = Channel[YieldUpdateOk]("yield:update-ok", YieldUpdateOk)
YIELD_UPDATE_FAILED: Final = Channel[CommandError]("yield:update-failed", CommandError)
YIELD_CLONE_TOKEN_GENERATED: Final = Channel[Response[CloneResourceWithTokenResponse]](
    "yield:clone-token-generated", Response[CloneResourceWithTokenResponse]
)
YIELD_CLONE_TOKEN_FAILED: Final = Channel[CommandError]("yield:clone-token-failed", CommandError)
YIELD_CLONE_RESOURCE_RESULT: Final = Channel[Response[GetResourceByTokenResponse]](
    "yield:clone-resource-result", Response[GetResourceByTokenResponse]
)
YIELD_CLONE_RESOURCE_FAILED: Final = Channel[CommandError]("yield:clone-resource-failed", CommandError)
YIELD_CLONE_CREATED: Final = Channel[YieldCloneCreated]("yield:clone-created", YieldCloneCreated)
YIELD_CLONE_CREATE_FAILED: Final = Channel[CommandError]("yield:clone-create-failed", CommandError)
YIELD_ADD_TURN: Final = Channel[YieldAddTurnCommand]("yield:add-turn", YieldAddTurnCommand)
YIELD_ADD_TURN_OK: Final = Channel[Empty]("yield:add-turn-ok", Empty)
YIELD_ADD_TURN_FAILED: Final = Channel[CommandError]("yield:add-turn-failed", CommandError)
MARK_ADDED: Final = ScopedChannel[EnrichedResourceEvent, AnnotationAddedPayload](
    "mark:added", EnrichedResourceEvent, AnnotationAddedPayload
)
MARK_REMOVED: Final = ScopedChannel[StoredEventResponse, AnnotationRemovedPayload](
    "mark:removed", StoredEventResponse, AnnotationRemovedPayload
)
MARK_BODY_UPDATED: Final = ScopedChannel[EnrichedResourceEvent, AnnotationBodyUpdatedPayload](
    "mark:body-updated", EnrichedResourceEvent, AnnotationBodyUpdatedPayload
)
MARK_ENTITY_TAG_ADDED: Final = ScopedChannel[StoredEventResponse, EntityTagChangedPayload](
    "mark:entity-tag-added", StoredEventResponse, EntityTagChangedPayload
)
MARK_ENTITY_TAG_REMOVED: Final = ScopedChannel[StoredEventResponse, EntityTagChangedPayload](
    "mark:entity-tag-removed", StoredEventResponse, EntityTagChangedPayload
)
MARK_ARCHIVED: Final = ScopedChannel[StoredEventResponse, ResourceArchivedPayload](
    "mark:archived", StoredEventResponse, ResourceArchivedPayload
)
MARK_UNARCHIVED: Final = ScopedChannel[StoredEventResponse, ResourceUnarchivedPayload](
    "mark:unarchived", StoredEventResponse, ResourceUnarchivedPayload
)
MARK_CONVERSATION_NAMED: Final = RecordedChannel[StoredEventResponse, ConversationNamedPayload](
    "mark:conversation-named", StoredEventResponse, ConversationNamedPayload
)
MARK_CREATE_REQUEST: Final = Channel[MarkCreateRequest]("mark:create-request", MarkCreateRequest)
MARK_DELETE: Final = Channel[MarkDeleteCommand]("mark:delete", MarkDeleteCommand)
MARK_UPDATE_BODY: Final = Channel[MarkUpdateBodyCommand]("mark:update-body", MarkUpdateBodyCommand)
MARK_ARCHIVE: Final = Channel[MarkArchiveCommand]("mark:archive", MarkArchiveCommand)
MARK_UNARCHIVE: Final = Channel[MarkUnarchiveCommand]("mark:unarchive", MarkUnarchiveCommand)
MARK_UPDATE_ENTITY_TYPES: Final = Channel[MarkUpdateEntityTypesCommand]("mark:update-entity-types", MarkUpdateEntityTypesCommand)
MARK_CREATE_OK: Final = Channel[MarkCreateOk]("mark:create-ok", MarkCreateOk)
MARK_CREATE_FAILED: Final = Channel[CommandError]("mark:create-failed", CommandError)
MARK_COMMIT: Final = Channel[MarkCommitCommand]("mark:commit", MarkCommitCommand)
MARK_COMMIT_OK: Final = Channel[MarkCommitOk]("mark:commit-ok", MarkCommitOk)
MARK_COMMIT_FAILED: Final = Channel[CommandError]("mark:commit-failed", CommandError)
MARK_DELETE_OK: Final = Channel[MarkDeleteOk]("mark:delete-ok", MarkDeleteOk)
MARK_DELETE_FAILED: Final = Channel[CommandError]("mark:delete-failed", CommandError)
MARK_ARCHIVE_OK: Final = Channel[Empty]("mark:archive-ok", Empty)
MARK_ARCHIVE_FAILED: Final = Channel[CommandError]("mark:archive-failed", CommandError)
MARK_UNARCHIVE_OK: Final = Channel[Empty]("mark:unarchive-ok", Empty)
MARK_UNARCHIVE_FAILED: Final = Channel[CommandError]("mark:unarchive-failed", CommandError)
MARK_UPDATE_ENTITY_TYPES_OK: Final = Channel[Empty]("mark:update-entity-types-ok", Empty)
MARK_UPDATE_ENTITY_TYPES_FAILED: Final = Channel[CommandError]("mark:update-entity-types-failed", CommandError)
MARK_NAME_CONVERSATION: Final = Channel[MarkNameConversationCommand]("mark:name-conversation", MarkNameConversationCommand)
MARK_NAME_CONVERSATION_OK: Final = Channel[Empty]("mark:name-conversation-ok", Empty)
MARK_NAME_CONVERSATION_FAILED: Final = Channel[CommandError]("mark:name-conversation-failed", CommandError)
MARK_BODY_UPDATE_FAILED: Final = Channel[CommandError]("mark:body-update-failed", CommandError)
MARK_REQUESTED: Final = Channel[MarkRequestedEvent]("mark:requested", MarkRequestedEvent)
MARK_SUBMIT: Final = Channel[MarkSubmitEvent]("mark:submit", MarkSubmitEvent)
MARK_DELEGATE_TIMEOUT: Final = Channel[MarkDelegateTimeoutEvent]("mark:delegate-timeout", MarkDelegateTimeoutEvent)
MARK_CREATE_ERROR: Final = Channel[ResourceErrorEvent]("mark:create-error", ResourceErrorEvent)
MARK_DELETE_ERROR: Final = Channel[ResourceErrorEvent]("mark:delete-error", ResourceErrorEvent)
BIND_BODY_ERROR: Final = Channel[ResourceErrorEvent]("bind:body-error", ResourceErrorEvent)
FRAME_ENTITY_TYPE_ADDED: Final = RecordedChannel[StoredEventResponse, EntityTypeAddedPayload](
    "frame:entity-type-added", StoredEventResponse, EntityTypeAddedPayload
)
FRAME_TAG_SCHEMA_ADDED: Final = RecordedChannel[StoredEventResponse, TagSchemaAddedPayload](
    "frame:tag-schema-added", StoredEventResponse, TagSchemaAddedPayload
)
FRAME_ADD_ENTITY_TYPE: Final = Channel[FrameAddEntityTypeCommand]("frame:add-entity-type", FrameAddEntityTypeCommand)
FRAME_ADD_TAG_SCHEMA: Final = Channel[FrameAddTagSchemaCommand]("frame:add-tag-schema", FrameAddTagSchemaCommand)
FRAME_ENTITY_TYPE_ADD_OK: Final = Channel[FrameAddOk]("frame:entity-type-add-ok", FrameAddOk)
FRAME_ENTITY_TYPE_ADD_FAILED: Final = Channel[CommandError]("frame:entity-type-add-failed", CommandError)
FRAME_TAG_SCHEMA_ADD_OK: Final = Channel[FrameAddOk]("frame:tag-schema-add-ok", FrameAddOk)
FRAME_TAG_SCHEMA_ADD_FAILED: Final = Channel[CommandError]("frame:tag-schema-add-failed", CommandError)
PRINCIPAL_PROFILED: Final = RecordedChannel[StoredEventResponse, PrincipalProfiledPayload](
    "principal:profiled", StoredEventResponse, PrincipalProfiledPayload
)
PRINCIPAL_PROFILE: Final = Channel[PrincipalProfileCommand]("principal:profile", PrincipalProfileCommand)
BIND_INITIATE: Final = Channel[BindInitiateCommand]("bind:initiate", BindInitiateCommand)
BIND_UPDATE_BODY: Final = Channel[BindUpdateBodyCommand]("bind:update-body", BindUpdateBodyCommand)
BIND_BODY_UPDATED: Final = Channel[BindBodyUpdated]("bind:body-updated", BindBodyUpdated)
BIND_BODY_UPDATE_FAILED: Final = Channel[CommandError]("bind:body-update-failed", CommandError)
MATCH_SEARCH_REQUESTED: Final = Channel[MatchSearchRequest]("match:search-requested", MatchSearchRequest)
MATCH_SEARCH_RESULTS: Final = Channel[MatchSearchResult]("match:search-results", MatchSearchResult)
MATCH_SEARCH_FAILED: Final = Channel[MatchSearchFailed]("match:search-failed", MatchSearchFailed)
MATCH_RESOURCES_REQUESTED: Final = Channel[MatchResourcesRequest]("match:resources-requested", MatchResourcesRequest)
MATCH_RESOURCES_RESULT: Final = Channel[MatchResourcesResult]("match:resources-result", MatchResourcesResult)
MATCH_RESOURCES_FAILED: Final = Channel[CommandError]("match:resources-failed", CommandError)
MATCH_LIMITS_REQUESTED: Final = Channel[InferenceLimitsRequest]("match:limits-requested", InferenceLimitsRequest)
MATCH_LIMITS_RESULT: Final = Channel[InferenceLimitsResult]("match:limits-result", InferenceLimitsResult)
MATCH_LIMITS_FAILED: Final = Channel[CommandError]("match:limits-failed", CommandError)
GATHER_REQUESTED: Final = Channel[GatherAnnotationRequest]("gather:requested", GatherAnnotationRequest)
GATHER_COMPLETE: Final = Channel[GatherAnnotationComplete]("gather:complete", GatherAnnotationComplete)
GATHER_FAILED: Final = Channel[GatherFailed]("gather:failed", GatherFailed)
GATHER_RESOURCE_REQUESTED: Final = Channel[GatherResourceRequest]("gather:resource-requested", GatherResourceRequest)
GATHER_RESOURCE_COMPLETE: Final = Channel[GatherResourceComplete]("gather:resource-complete", GatherResourceComplete)
GATHER_RESOURCE_FAILED: Final = Channel[GatherResourceFailed]("gather:resource-failed", GatherResourceFailed)
GATHER_SUMMARY_REQUESTED: Final = Channel[GatherSummaryRequest]("gather:summary-requested", GatherSummaryRequest)
GATHER_SUMMARY_RESULT: Final = Channel[Response[ContextualSummaryResponse]]("gather:summary-result", Response[ContextualSummaryResponse])
GATHER_SUMMARY_FAILED: Final = Channel[CommandError]("gather:summary-failed", CommandError)
GATHER_REFERENCED_BY_REQUESTED: Final = Channel[GatherReferencedByRequest]("gather:referenced-by-requested", GatherReferencedByRequest)
GATHER_REFERENCED_BY_RESULT: Final = Channel[GatherReferencedByResult]("gather:referenced-by-result", GatherReferencedByResult)
GATHER_REFERENCED_BY_FAILED: Final = Channel[CommandError]("gather:referenced-by-failed", CommandError)
GATHER_LIMITS_REQUESTED: Final = Channel[InferenceLimitsRequest]("gather:limits-requested", InferenceLimitsRequest)
GATHER_LIMITS_RESULT: Final = Channel[InferenceLimitsResult]("gather:limits-result", InferenceLimitsResult)
GATHER_LIMITS_FAILED: Final = Channel[CommandError]("gather:limits-failed", CommandError)
BROWSE_RESOURCE_REQUESTED: Final = Channel[BrowseResourceRequest]("browse:resource-requested", BrowseResourceRequest)
BROWSE_RESOURCE_RESULT: Final = Channel[BrowseResourceResult]("browse:resource-result", BrowseResourceResult)
BROWSE_RESOURCE_FAILED: Final = Channel[CommandError]("browse:resource-failed", CommandError)
BROWSE_RESOURCES_REQUESTED: Final = Channel[BrowseResourcesRequest]("browse:resources-requested", BrowseResourcesRequest)
BROWSE_RESOURCES_RESULT: Final = Channel[BrowseResourcesResult]("browse:resources-result", BrowseResourcesResult)
BROWSE_RESOURCES_FAILED: Final = Channel[CommandError]("browse:resources-failed", CommandError)
BROWSE_ANNOTATION_REQUESTED: Final = Channel[BrowseAnnotationRequest]("browse:annotation-requested", BrowseAnnotationRequest)
BROWSE_ANNOTATION_RESULT: Final = Channel[BrowseAnnotationResult]("browse:annotation-result", BrowseAnnotationResult)
BROWSE_ANNOTATION_FAILED: Final = Channel[CommandError]("browse:annotation-failed", CommandError)
BROWSE_EVENTS_REQUESTED: Final = Channel[BrowseEventsRequest]("browse:events-requested", BrowseEventsRequest)
BROWSE_EVENTS_RESULT: Final = Channel[BrowseEventsResult]("browse:events-result", BrowseEventsResult)
BROWSE_EVENTS_FAILED: Final = Channel[CommandError]("browse:events-failed", CommandError)
BROWSE_ANNOTATION_HISTORY_REQUESTED: Final = Channel[BrowseAnnotationHistoryRequest](
    "browse:annotation-history-requested", BrowseAnnotationHistoryRequest
)
BROWSE_ANNOTATION_HISTORY_RESULT: Final = Channel[BrowseAnnotationHistoryResult](
    "browse:annotation-history-result", BrowseAnnotationHistoryResult
)
BROWSE_ANNOTATION_HISTORY_FAILED: Final = Channel[CommandError]("browse:annotation-history-failed", CommandError)
BROWSE_ENTITY_TYPES_REQUESTED: Final = Channel[BrowseEntityTypesRequest]("browse:entity-types-requested", BrowseEntityTypesRequest)
BROWSE_ENTITY_TYPES_RESULT: Final = Channel[BrowseEntityTypesResult]("browse:entity-types-result", BrowseEntityTypesResult)
BROWSE_ENTITY_TYPES_FAILED: Final = Channel[CommandError]("browse:entity-types-failed", CommandError)
BROWSE_TAG_SCHEMAS_REQUESTED: Final = Channel[BrowseTagSchemasRequest]("browse:tag-schemas-requested", BrowseTagSchemasRequest)
BROWSE_TAG_SCHEMAS_RESULT: Final = Channel[BrowseTagSchemasResult]("browse:tag-schemas-result", BrowseTagSchemasResult)
BROWSE_TAG_SCHEMAS_FAILED: Final = Channel[CommandError]("browse:tag-schemas-failed", CommandError)
BROWSE_ENGINES_REQUESTED: Final = Channel[BrowseEnginesRequest]("browse:engines-requested", BrowseEnginesRequest)
BROWSE_ENGINES_RESULT: Final = Channel[BrowseEnginesResult]("browse:engines-result", BrowseEnginesResult)
BROWSE_ENGINES_FAILED: Final = Channel[CommandError]("browse:engines-failed", CommandError)
BROWSE_PROFILES_REQUESTED: Final = Channel[BrowseProfilesRequest]("browse:profiles-requested", BrowseProfilesRequest)
BROWSE_PROFILES_RESULT: Final = Channel[BrowseProfilesResult]("browse:profiles-result", BrowseProfilesResult)
BROWSE_PROFILES_FAILED: Final = Channel[CommandError]("browse:profiles-failed", CommandError)
BROWSE_KB_REQUESTED: Final = Channel[BrowseKbRequest]("browse:kb-requested", BrowseKbRequest)
BROWSE_KB_RESULT: Final = Channel[BrowseKbResult]("browse:kb-result", BrowseKbResult)
BROWSE_KB_FAILED: Final = Channel[CommandError]("browse:kb-failed", CommandError)
BROWSE_DIRECTORY_REQUESTED: Final = Channel[BrowseDirectoryRequest]("browse:directory-requested", BrowseDirectoryRequest)
BROWSE_DIRECTORY_RESULT: Final = Channel[BrowseDirectoryResult]("browse:directory-result", BrowseDirectoryResult)
BROWSE_DIRECTORY_FAILED: Final = Channel[BrowseDirectoryFailed]("browse:directory-failed", BrowseDirectoryFailed)
BROWSE_CONVERSATIONS_REQUESTED: Final = Channel[BrowseConversationsRequest]("browse:conversations-requested", BrowseConversationsRequest)
BROWSE_CONVERSATIONS_RESULT: Final = Channel[BrowseConversationsResult]("browse:conversations-result", BrowseConversationsResult)
BROWSE_CONVERSATIONS_FAILED: Final = Channel[CommandError]("browse:conversations-failed", CommandError)
BROWSE_CLICK: Final = Channel[BrowseClickEvent]("browse:click", BrowseClickEvent)
BROWSE_RESOURCE_OPEN: Final = Channel[BrowseResourceOpenEvent]("browse:resource-open", BrowseResourceOpenEvent)
BROWSE_RESOURCE_VIEWED: Final = Channel[BrowseResourceViewedEvent]("browse:resource-viewed", BrowseResourceViewedEvent)
BROWSE_ENTITY_TYPE_CLICKED: Final = Channel[BrowseEntityTypeClickedEvent]("browse:entity-type-clicked", BrowseEntityTypeClickedEvent)
PANEL_TOGGLE: Final = Channel[BrowsePanelToggleEvent]("panel:toggle", BrowsePanelToggleEvent)
PANEL_OPEN: Final = Channel[BrowsePanelOpenEvent]("panel:open", BrowsePanelOpenEvent)
PANEL_CLOSE: Final = Channel[Empty]("panel:close", Empty)
SHELL_SIDEBAR_TOGGLE: Final = Channel[Empty]("shell:sidebar-toggle", Empty)
TABS_CLOSE: Final = Channel[BrowseResourceCloseEvent]("tabs:close", BrowseResourceCloseEvent)
TABS_REORDER: Final = Channel[BrowseResourceReorderEvent]("tabs:reorder", BrowseResourceReorderEvent)
NAV_LINK_CLICKED: Final = Channel[BrowseLinkClickedEvent]("nav:link-clicked", BrowseLinkClickedEvent)
NAV_PUSH: Final = Channel[BrowseRouterPushEvent]("nav:push", BrowseRouterPushEvent)
NAV_EXTERNAL: Final = Channel[BrowseExternalNavigateEvent]("nav:external", BrowseExternalNavigateEvent)
BECKON_HOVER: Final = Channel[BeckonHoverEvent]("beckon:hover", BeckonHoverEvent)
BECKON_FOCUS: Final = Channel[BeckonFocusEvent]("beckon:focus", BeckonFocusEvent)
BECKON_SPARKLE: Final = Channel[BeckonSparkleEvent]("beckon:sparkle", BeckonSparkleEvent)
JOB_STARTED: Final = ScopedChannel[StoredEventResponse, JobStartedPayload]("job:started", StoredEventResponse, JobStartedPayload)
JOB_ASSIGNED: Final = ScopedChannel[StoredEventResponse, JobAssignedPayload]("job:assigned", StoredEventResponse, JobAssignedPayload)
JOB_COMPLETED: Final = ScopedChannel[StoredEventResponse, JobCompletedPayload]("job:completed", StoredEventResponse, JobCompletedPayload)
JOB_FAILED: Final = ScopedChannel[StoredEventResponse, JobFailedPayload]("job:failed", StoredEventResponse, JobFailedPayload)
JOB_CANCELLED: Final = ScopedChannel[StoredEventResponse, JobCancelledPayload]("job:cancelled", StoredEventResponse, JobCancelledPayload)
JOB_START: Final = Channel[JobStartCommand]("job:start", JobStartCommand)
JOB_ASSIGN: Final = Channel[JobAssignCommand]("job:assign", JobAssignCommand)
JOB_REPORT_PROGRESS: Final = Channel[JobReportProgressCommand]("job:report-progress", JobReportProgressCommand)
JOB_COMPLETE: Final = Channel[JobCompleteCommand]("job:complete", JobCompleteCommand)
JOB_FAIL: Final = Channel[JobFailCommand]("job:fail", JobFailCommand)
JOB_CHECKPOINT: Final = Channel[JobCheckpointCommand]("job:checkpoint", JobCheckpointCommand)
JOB_QUEUED: Final = Channel[JobQueuedEvent]("job:queued", JobQueuedEvent)
JOB_CANCEL_REQUESTED: Final = Channel[JobCancelRequest]("job:cancel-requested", JobCancelRequest)
JOB_CANCEL: Final = Channel[JobCancelCommand]("job:cancel", JobCancelCommand)
JOB_CONCLUDE: Final = Channel[JobConclusion]("job:conclude", JobConclusion)
JOB_ANNOUNCE: Final = Channel[JobAnnouncement]("job:announce", JobAnnouncement)
JOB_LIMITS_REQUESTED: Final = Channel[InferenceLimitsRequest]("job:limits-requested", InferenceLimitsRequest)
JOB_LIMITS_RESULT: Final = Channel[InferenceLimitsResult]("job:limits-result", InferenceLimitsResult)
JOB_LIMITS_FAILED: Final = Channel[CommandError]("job:limits-failed", CommandError)
JOB_STATUS_REQUESTED: Final = Channel[JobStatusRequest]("job:status-requested", JobStatusRequest)
JOB_LIST_REQUESTED: Final = Channel[JobListRequest]("job:list-requested", JobListRequest)
JOB_CREATE: Final = Channel[JobCreateCommand]("job:create", JobCreateCommand)
JOB_CLAIM: Final = Channel[JobClaimCommand]("job:claim", JobClaimCommand)
JOB_STATUS_RESULT: Final = Channel[JobStatusResult]("job:status-result", JobStatusResult)
JOB_STATUS_FAILED: Final = Channel[CommandError]("job:status-failed", CommandError)
JOB_LIST_RESULT: Final = Channel[JobListResult]("job:list-result", JobListResult)
JOB_LIST_FAILED: Final = Channel[CommandError]("job:list-failed", CommandError)
JOB_CREATED: Final = Channel[JobCreatedResult]("job:created", JobCreatedResult)
JOB_CREATE_FAILED: Final = Channel[CommandError]("job:create-failed", CommandError)
JOB_CLAIMED: Final = Channel[JobClaimedResult]("job:claimed", JobClaimedResult)
JOB_CLAIM_FAILED: Final = Channel[CommandError]("job:claim-failed", CommandError)
JOB_CANCEL_OK: Final = Channel[Response[JobCancelResult]]("job:cancel-ok", Response[JobCancelResult])
JOB_CANCEL_FAILED: Final = Channel[CommandError]("job:cancel-failed", CommandError)
CONVERSATION_RUN_STARTED: Final = RecordedChannel[StoredEventResponse, RunStartedPayload](
    "conversation:run-started", StoredEventResponse, RunStartedPayload
)
CONVERSATION_TOOLS_CALLED: Final = RecordedChannel[StoredEventResponse, ToolsCalledPayload](
    "conversation:tools-called", StoredEventResponse, ToolsCalledPayload
)
CONVERSATION_TOOL_RETURNED: Final = RecordedChannel[StoredEventResponse, ToolReturnedPayload](
    "conversation:tool-returned", StoredEventResponse, ToolReturnedPayload
)
CONVERSATION_RUN_ENDED: Final = RecordedChannel[StoredEventResponse, RunEndedPayload](
    "conversation:run-ended", StoredEventResponse, RunEndedPayload
)
CONVERSATION_START_RUN: Final = Channel[ConversationStartRunCommand]("conversation:start-run", ConversationStartRunCommand)
CONVERSATION_START_RUN_OK: Final = Channel[Empty]("conversation:start-run-ok", Empty)
CONVERSATION_START_RUN_FAILED: Final = Channel[CommandError]("conversation:start-run-failed", CommandError)
CONVERSATION_CALL_TOOLS: Final = Channel[ConversationCallToolsCommand]("conversation:call-tools", ConversationCallToolsCommand)
CONVERSATION_CALL_TOOLS_OK: Final = Channel[Empty]("conversation:call-tools-ok", Empty)
CONVERSATION_CALL_TOOLS_FAILED: Final = Channel[CommandError]("conversation:call-tools-failed", CommandError)
CONVERSATION_RETURN_TOOL: Final = Channel[ConversationReturnToolCommand]("conversation:return-tool", ConversationReturnToolCommand)
CONVERSATION_RETURN_TOOL_OK: Final = Channel[Empty]("conversation:return-tool-ok", Empty)
CONVERSATION_RETURN_TOOL_FAILED: Final = Channel[CommandError]("conversation:return-tool-failed", CommandError)
CONVERSATION_END_RUN: Final = Channel[ConversationEndRunCommand]("conversation:end-run", ConversationEndRunCommand)
CONVERSATION_END_RUN_OK: Final = Channel[Empty]("conversation:end-run-ok", Empty)
CONVERSATION_END_RUN_FAILED: Final = Channel[CommandError]("conversation:end-run-failed", CommandError)
WEAVE_APPLIED: Final = Channel[WeaveApplied]("weave:applied", WeaveApplied)
SMELT_SETTLED: Final = Channel[SmeltSettled]("smelt:settled", SmeltSettled)
WEAVE_REBUILD: Final = Channel[WeaveRebuildCommand]("weave:rebuild", WeaveRebuildCommand)
WEAVE_REBUILD_OK: Final = Channel[Empty]("weave:rebuild-ok", Empty)
WEAVE_REBUILD_FAILED: Final = Channel[CommandError]("weave:rebuild-failed", CommandError)
SMELT_REBUILD_ANCHORS: Final = Channel[SmeltRebuildAnchorsCommand]("smelt:rebuild-anchors", SmeltRebuildAnchorsCommand)
SMELT_REBUILD_ANCHORS_OK: Final = Channel[Empty]("smelt:rebuild-anchors-ok", Empty)
SMELT_REBUILD_ANCHORS_FAILED: Final = Channel[CommandError]("smelt:rebuild-anchors-failed", CommandError)
SETTINGS_THEME_CHANGED: Final = Channel[SettingsThemeChangedEvent]("settings:theme-changed", SettingsThemeChangedEvent)
SETTINGS_LINE_NUMBERS_TOGGLED: Final = Channel[Empty]("settings:line-numbers-toggled", Empty)
SETTINGS_LOCALE_CHANGED: Final = Channel[SettingsLocaleChangedEvent]("settings:locale-changed", SettingsLocaleChangedEvent)
SETTINGS_HOVER_DELAY_CHANGED: Final = Channel[SettingsHoverDelayChangedEvent](
    "settings:hover-delay-changed", SettingsHoverDelayChangedEvent
)
BUS_RESUME_GAP: Final = Channel[BusResumeGap]("bus:resume-gap", BusResumeGap)
SESSION_JOINED: Final = Channel[SessionJoinedEvent]("session:joined", SessionJoinedEvent)
SESSION_LEFT: Final = Channel[SessionLeftEvent]("session:left", SessionLeftEvent)

# Every channel, by its name: for code that is given a name and not a constant.
CHANNELS: Final[Mapping[str, AnyChannel]] = MappingProxyType(
    {
        "yield:created": YIELD_CREATED,
        "yield:cloned": YIELD_CLONED,
        "yield:updated": YIELD_UPDATED,
        "yield:moved": YIELD_MOVED,
        "yield:representation-added": YIELD_REPRESENTATION_ADDED,
        "yield:representation-removed": YIELD_REPRESENTATION_REMOVED,
        "yield:turn-added": YIELD_TURN_ADDED,
        "yield:create": YIELD_CREATE,
        "yield:clone-persist": YIELD_CLONE_PERSIST,
        "yield:update": YIELD_UPDATE,
        "yield:clone": YIELD_CLONE,
        "yield:clone-token-requested": YIELD_CLONE_TOKEN_REQUESTED,
        "yield:clone-resource-requested": YIELD_CLONE_RESOURCE_REQUESTED,
        "yield:clone-create": YIELD_CLONE_CREATE,
        "yield:create-ok": YIELD_CREATE_OK,
        "yield:create-failed": YIELD_CREATE_FAILED,
        "yield:clone-persist-ok": YIELD_CLONE_PERSIST_OK,
        "yield:clone-persist-failed": YIELD_CLONE_PERSIST_FAILED,
        "yield:update-ok": YIELD_UPDATE_OK,
        "yield:update-failed": YIELD_UPDATE_FAILED,
        "yield:clone-token-generated": YIELD_CLONE_TOKEN_GENERATED,
        "yield:clone-token-failed": YIELD_CLONE_TOKEN_FAILED,
        "yield:clone-resource-result": YIELD_CLONE_RESOURCE_RESULT,
        "yield:clone-resource-failed": YIELD_CLONE_RESOURCE_FAILED,
        "yield:clone-created": YIELD_CLONE_CREATED,
        "yield:clone-create-failed": YIELD_CLONE_CREATE_FAILED,
        "yield:add-turn": YIELD_ADD_TURN,
        "yield:add-turn-ok": YIELD_ADD_TURN_OK,
        "yield:add-turn-failed": YIELD_ADD_TURN_FAILED,
        "mark:added": MARK_ADDED,
        "mark:removed": MARK_REMOVED,
        "mark:body-updated": MARK_BODY_UPDATED,
        "mark:entity-tag-added": MARK_ENTITY_TAG_ADDED,
        "mark:entity-tag-removed": MARK_ENTITY_TAG_REMOVED,
        "mark:archived": MARK_ARCHIVED,
        "mark:unarchived": MARK_UNARCHIVED,
        "mark:conversation-named": MARK_CONVERSATION_NAMED,
        "mark:create-request": MARK_CREATE_REQUEST,
        "mark:delete": MARK_DELETE,
        "mark:update-body": MARK_UPDATE_BODY,
        "mark:archive": MARK_ARCHIVE,
        "mark:unarchive": MARK_UNARCHIVE,
        "mark:update-entity-types": MARK_UPDATE_ENTITY_TYPES,
        "mark:create-ok": MARK_CREATE_OK,
        "mark:create-failed": MARK_CREATE_FAILED,
        "mark:commit": MARK_COMMIT,
        "mark:commit-ok": MARK_COMMIT_OK,
        "mark:commit-failed": MARK_COMMIT_FAILED,
        "mark:delete-ok": MARK_DELETE_OK,
        "mark:delete-failed": MARK_DELETE_FAILED,
        "mark:archive-ok": MARK_ARCHIVE_OK,
        "mark:archive-failed": MARK_ARCHIVE_FAILED,
        "mark:unarchive-ok": MARK_UNARCHIVE_OK,
        "mark:unarchive-failed": MARK_UNARCHIVE_FAILED,
        "mark:update-entity-types-ok": MARK_UPDATE_ENTITY_TYPES_OK,
        "mark:update-entity-types-failed": MARK_UPDATE_ENTITY_TYPES_FAILED,
        "mark:name-conversation": MARK_NAME_CONVERSATION,
        "mark:name-conversation-ok": MARK_NAME_CONVERSATION_OK,
        "mark:name-conversation-failed": MARK_NAME_CONVERSATION_FAILED,
        "mark:body-update-failed": MARK_BODY_UPDATE_FAILED,
        "mark:requested": MARK_REQUESTED,
        "mark:submit": MARK_SUBMIT,
        "mark:delegate-timeout": MARK_DELEGATE_TIMEOUT,
        "mark:create-error": MARK_CREATE_ERROR,
        "mark:delete-error": MARK_DELETE_ERROR,
        "bind:body-error": BIND_BODY_ERROR,
        "frame:entity-type-added": FRAME_ENTITY_TYPE_ADDED,
        "frame:tag-schema-added": FRAME_TAG_SCHEMA_ADDED,
        "frame:add-entity-type": FRAME_ADD_ENTITY_TYPE,
        "frame:add-tag-schema": FRAME_ADD_TAG_SCHEMA,
        "frame:entity-type-add-ok": FRAME_ENTITY_TYPE_ADD_OK,
        "frame:entity-type-add-failed": FRAME_ENTITY_TYPE_ADD_FAILED,
        "frame:tag-schema-add-ok": FRAME_TAG_SCHEMA_ADD_OK,
        "frame:tag-schema-add-failed": FRAME_TAG_SCHEMA_ADD_FAILED,
        "principal:profiled": PRINCIPAL_PROFILED,
        "principal:profile": PRINCIPAL_PROFILE,
        "bind:initiate": BIND_INITIATE,
        "bind:update-body": BIND_UPDATE_BODY,
        "bind:body-updated": BIND_BODY_UPDATED,
        "bind:body-update-failed": BIND_BODY_UPDATE_FAILED,
        "match:search-requested": MATCH_SEARCH_REQUESTED,
        "match:search-results": MATCH_SEARCH_RESULTS,
        "match:search-failed": MATCH_SEARCH_FAILED,
        "match:resources-requested": MATCH_RESOURCES_REQUESTED,
        "match:resources-result": MATCH_RESOURCES_RESULT,
        "match:resources-failed": MATCH_RESOURCES_FAILED,
        "match:limits-requested": MATCH_LIMITS_REQUESTED,
        "match:limits-result": MATCH_LIMITS_RESULT,
        "match:limits-failed": MATCH_LIMITS_FAILED,
        "gather:requested": GATHER_REQUESTED,
        "gather:complete": GATHER_COMPLETE,
        "gather:failed": GATHER_FAILED,
        "gather:resource-requested": GATHER_RESOURCE_REQUESTED,
        "gather:resource-complete": GATHER_RESOURCE_COMPLETE,
        "gather:resource-failed": GATHER_RESOURCE_FAILED,
        "gather:summary-requested": GATHER_SUMMARY_REQUESTED,
        "gather:summary-result": GATHER_SUMMARY_RESULT,
        "gather:summary-failed": GATHER_SUMMARY_FAILED,
        "gather:referenced-by-requested": GATHER_REFERENCED_BY_REQUESTED,
        "gather:referenced-by-result": GATHER_REFERENCED_BY_RESULT,
        "gather:referenced-by-failed": GATHER_REFERENCED_BY_FAILED,
        "gather:limits-requested": GATHER_LIMITS_REQUESTED,
        "gather:limits-result": GATHER_LIMITS_RESULT,
        "gather:limits-failed": GATHER_LIMITS_FAILED,
        "browse:resource-requested": BROWSE_RESOURCE_REQUESTED,
        "browse:resource-result": BROWSE_RESOURCE_RESULT,
        "browse:resource-failed": BROWSE_RESOURCE_FAILED,
        "browse:resources-requested": BROWSE_RESOURCES_REQUESTED,
        "browse:resources-result": BROWSE_RESOURCES_RESULT,
        "browse:resources-failed": BROWSE_RESOURCES_FAILED,
        "browse:annotation-requested": BROWSE_ANNOTATION_REQUESTED,
        "browse:annotation-result": BROWSE_ANNOTATION_RESULT,
        "browse:annotation-failed": BROWSE_ANNOTATION_FAILED,
        "browse:events-requested": BROWSE_EVENTS_REQUESTED,
        "browse:events-result": BROWSE_EVENTS_RESULT,
        "browse:events-failed": BROWSE_EVENTS_FAILED,
        "browse:annotation-history-requested": BROWSE_ANNOTATION_HISTORY_REQUESTED,
        "browse:annotation-history-result": BROWSE_ANNOTATION_HISTORY_RESULT,
        "browse:annotation-history-failed": BROWSE_ANNOTATION_HISTORY_FAILED,
        "browse:entity-types-requested": BROWSE_ENTITY_TYPES_REQUESTED,
        "browse:entity-types-result": BROWSE_ENTITY_TYPES_RESULT,
        "browse:entity-types-failed": BROWSE_ENTITY_TYPES_FAILED,
        "browse:tag-schemas-requested": BROWSE_TAG_SCHEMAS_REQUESTED,
        "browse:tag-schemas-result": BROWSE_TAG_SCHEMAS_RESULT,
        "browse:tag-schemas-failed": BROWSE_TAG_SCHEMAS_FAILED,
        "browse:engines-requested": BROWSE_ENGINES_REQUESTED,
        "browse:engines-result": BROWSE_ENGINES_RESULT,
        "browse:engines-failed": BROWSE_ENGINES_FAILED,
        "browse:profiles-requested": BROWSE_PROFILES_REQUESTED,
        "browse:profiles-result": BROWSE_PROFILES_RESULT,
        "browse:profiles-failed": BROWSE_PROFILES_FAILED,
        "browse:kb-requested": BROWSE_KB_REQUESTED,
        "browse:kb-result": BROWSE_KB_RESULT,
        "browse:kb-failed": BROWSE_KB_FAILED,
        "browse:directory-requested": BROWSE_DIRECTORY_REQUESTED,
        "browse:directory-result": BROWSE_DIRECTORY_RESULT,
        "browse:directory-failed": BROWSE_DIRECTORY_FAILED,
        "browse:conversations-requested": BROWSE_CONVERSATIONS_REQUESTED,
        "browse:conversations-result": BROWSE_CONVERSATIONS_RESULT,
        "browse:conversations-failed": BROWSE_CONVERSATIONS_FAILED,
        "browse:click": BROWSE_CLICK,
        "browse:resource-open": BROWSE_RESOURCE_OPEN,
        "browse:resource-viewed": BROWSE_RESOURCE_VIEWED,
        "browse:entity-type-clicked": BROWSE_ENTITY_TYPE_CLICKED,
        "panel:toggle": PANEL_TOGGLE,
        "panel:open": PANEL_OPEN,
        "panel:close": PANEL_CLOSE,
        "shell:sidebar-toggle": SHELL_SIDEBAR_TOGGLE,
        "tabs:close": TABS_CLOSE,
        "tabs:reorder": TABS_REORDER,
        "nav:link-clicked": NAV_LINK_CLICKED,
        "nav:push": NAV_PUSH,
        "nav:external": NAV_EXTERNAL,
        "beckon:hover": BECKON_HOVER,
        "beckon:focus": BECKON_FOCUS,
        "beckon:sparkle": BECKON_SPARKLE,
        "job:started": JOB_STARTED,
        "job:assigned": JOB_ASSIGNED,
        "job:completed": JOB_COMPLETED,
        "job:failed": JOB_FAILED,
        "job:cancelled": JOB_CANCELLED,
        "job:start": JOB_START,
        "job:assign": JOB_ASSIGN,
        "job:report-progress": JOB_REPORT_PROGRESS,
        "job:complete": JOB_COMPLETE,
        "job:fail": JOB_FAIL,
        "job:checkpoint": JOB_CHECKPOINT,
        "job:queued": JOB_QUEUED,
        "job:cancel-requested": JOB_CANCEL_REQUESTED,
        "job:cancel": JOB_CANCEL,
        "job:conclude": JOB_CONCLUDE,
        "job:announce": JOB_ANNOUNCE,
        "job:limits-requested": JOB_LIMITS_REQUESTED,
        "job:limits-result": JOB_LIMITS_RESULT,
        "job:limits-failed": JOB_LIMITS_FAILED,
        "job:status-requested": JOB_STATUS_REQUESTED,
        "job:list-requested": JOB_LIST_REQUESTED,
        "job:create": JOB_CREATE,
        "job:claim": JOB_CLAIM,
        "job:status-result": JOB_STATUS_RESULT,
        "job:status-failed": JOB_STATUS_FAILED,
        "job:list-result": JOB_LIST_RESULT,
        "job:list-failed": JOB_LIST_FAILED,
        "job:created": JOB_CREATED,
        "job:create-failed": JOB_CREATE_FAILED,
        "job:claimed": JOB_CLAIMED,
        "job:claim-failed": JOB_CLAIM_FAILED,
        "job:cancel-ok": JOB_CANCEL_OK,
        "job:cancel-failed": JOB_CANCEL_FAILED,
        "conversation:run-started": CONVERSATION_RUN_STARTED,
        "conversation:tools-called": CONVERSATION_TOOLS_CALLED,
        "conversation:tool-returned": CONVERSATION_TOOL_RETURNED,
        "conversation:run-ended": CONVERSATION_RUN_ENDED,
        "conversation:start-run": CONVERSATION_START_RUN,
        "conversation:start-run-ok": CONVERSATION_START_RUN_OK,
        "conversation:start-run-failed": CONVERSATION_START_RUN_FAILED,
        "conversation:call-tools": CONVERSATION_CALL_TOOLS,
        "conversation:call-tools-ok": CONVERSATION_CALL_TOOLS_OK,
        "conversation:call-tools-failed": CONVERSATION_CALL_TOOLS_FAILED,
        "conversation:return-tool": CONVERSATION_RETURN_TOOL,
        "conversation:return-tool-ok": CONVERSATION_RETURN_TOOL_OK,
        "conversation:return-tool-failed": CONVERSATION_RETURN_TOOL_FAILED,
        "conversation:end-run": CONVERSATION_END_RUN,
        "conversation:end-run-ok": CONVERSATION_END_RUN_OK,
        "conversation:end-run-failed": CONVERSATION_END_RUN_FAILED,
        "weave:applied": WEAVE_APPLIED,
        "smelt:settled": SMELT_SETTLED,
        "weave:rebuild": WEAVE_REBUILD,
        "weave:rebuild-ok": WEAVE_REBUILD_OK,
        "weave:rebuild-failed": WEAVE_REBUILD_FAILED,
        "smelt:rebuild-anchors": SMELT_REBUILD_ANCHORS,
        "smelt:rebuild-anchors-ok": SMELT_REBUILD_ANCHORS_OK,
        "smelt:rebuild-anchors-failed": SMELT_REBUILD_ANCHORS_FAILED,
        "settings:theme-changed": SETTINGS_THEME_CHANGED,
        "settings:line-numbers-toggled": SETTINGS_LINE_NUMBERS_TOGGLED,
        "settings:locale-changed": SETTINGS_LOCALE_CHANGED,
        "settings:hover-delay-changed": SETTINGS_HOVER_DELAY_CHANGED,
        "bus:resume-gap": BUS_RESUME_GAP,
        "session:joined": SESSION_JOINED,
        "session:left": SESSION_LEFT,
    }
)

# Each channel, by its name, and the component schema the gateway validates a payload emitted on it against: None where it validates none.
CHANNEL_SCHEMAS: Final[Mapping[ChannelName, str | None]] = MappingProxyType(
    {
        "yield:created": None,
        "yield:cloned": None,
        "yield:updated": None,
        "yield:moved": None,
        "yield:representation-added": None,
        "yield:representation-removed": None,
        "yield:turn-added": None,
        "yield:create": "YieldCreateCommand",
        "yield:clone-persist": "YieldClonePersistCommand",
        "yield:update": "YieldUpdateCommand",
        "yield:clone": None,
        "yield:clone-token-requested": "YieldCloneTokenRequest",
        "yield:clone-resource-requested": "YieldCloneResourceRequest",
        "yield:clone-create": "YieldCloneCreateCommand",
        "yield:create-ok": "YieldCreateOk",
        "yield:create-failed": "CommandError",
        "yield:clone-persist-ok": "YieldClonePersistOk",
        "yield:clone-persist-failed": None,
        "yield:update-ok": "YieldUpdateOk",
        "yield:update-failed": None,
        "yield:clone-token-generated": None,
        "yield:clone-token-failed": None,
        "yield:clone-resource-result": None,
        "yield:clone-resource-failed": None,
        "yield:clone-created": "YieldCloneCreated",
        "yield:clone-create-failed": None,
        "yield:add-turn": "YieldAddTurnCommand",
        "yield:add-turn-ok": None,
        "yield:add-turn-failed": "CommandError",
        "mark:added": None,
        "mark:removed": None,
        "mark:body-updated": None,
        "mark:entity-tag-added": None,
        "mark:entity-tag-removed": None,
        "frame:entity-type-added": None,
        "frame:tag-schema-added": None,
        "mark:archived": None,
        "mark:unarchived": None,
        "mark:conversation-named": None,
        "mark:create-request": "MarkCreateRequest",
        "mark:delete": "MarkDeleteCommand",
        "mark:update-body": "MarkUpdateBodyCommand",
        "mark:archive": "MarkArchiveCommand",
        "mark:unarchive": "MarkUnarchiveCommand",
        "mark:update-entity-types": "MarkUpdateEntityTypesCommand",
        "frame:add-entity-type": "FrameAddEntityTypeCommand",
        "frame:add-tag-schema": "FrameAddTagSchemaCommand",
        "mark:create-ok": "MarkCreateOk",
        "mark:create-failed": "CommandError",
        "mark:commit": "MarkCommitCommand",
        "mark:commit-ok": "MarkCommitOk",
        "mark:commit-failed": "CommandError",
        "mark:delete-ok": "MarkDeleteOk",
        "mark:delete-failed": "CommandError",
        "mark:archive-ok": None,
        "mark:archive-failed": "CommandError",
        "mark:unarchive-ok": None,
        "mark:unarchive-failed": "CommandError",
        "mark:update-entity-types-ok": None,
        "mark:update-entity-types-failed": "CommandError",
        "mark:name-conversation": "MarkNameConversationCommand",
        "mark:name-conversation-ok": None,
        "mark:name-conversation-failed": "CommandError",
        "mark:body-update-failed": "CommandError",
        "frame:entity-type-add-ok": "FrameAddOk",
        "frame:entity-type-add-failed": "CommandError",
        "frame:tag-schema-add-ok": "FrameAddOk",
        "frame:tag-schema-add-failed": "CommandError",
        "principal:profiled": None,
        "principal:profile": None,
        "mark:requested": "MarkRequestedEvent",
        "mark:submit": "MarkSubmitEvent",
        "mark:delegate-timeout": None,
        "mark:create-error": None,
        "mark:delete-error": None,
        "bind:body-error": None,
        "bind:initiate": "BindInitiateCommand",
        "bind:update-body": "BindUpdateBodyCommand",
        "bind:body-updated": "BindBodyUpdated",
        "bind:body-update-failed": "CommandError",
        "match:search-requested": "MatchSearchRequest",
        "match:search-results": "MatchSearchResult",
        "match:search-failed": "MatchSearchFailed",
        "match:resources-requested": "MatchResourcesRequest",
        "match:resources-result": "MatchResourcesResult",
        "match:resources-failed": None,
        "match:limits-requested": "InferenceLimitsRequest",
        "match:limits-result": "InferenceLimitsResult",
        "match:limits-failed": None,
        "gather:requested": "GatherAnnotationRequest",
        "gather:complete": "GatherAnnotationComplete",
        "gather:failed": None,
        "gather:resource-requested": "GatherResourceRequest",
        "gather:resource-complete": "GatherResourceComplete",
        "gather:resource-failed": None,
        "gather:summary-requested": "GatherSummaryRequest",
        "gather:summary-result": None,
        "gather:summary-failed": None,
        "gather:referenced-by-requested": "GatherReferencedByRequest",
        "gather:referenced-by-result": "GatherReferencedByResult",
        "gather:referenced-by-failed": None,
        "gather:limits-requested": "InferenceLimitsRequest",
        "gather:limits-result": "InferenceLimitsResult",
        "gather:limits-failed": None,
        "browse:resource-requested": "BrowseResourceRequest",
        "browse:resource-result": "BrowseResourceResult",
        "browse:resource-failed": None,
        "browse:resources-requested": "BrowseResourcesRequest",
        "browse:resources-result": "BrowseResourcesResult",
        "browse:resources-failed": None,
        "browse:annotation-requested": "BrowseAnnotationRequest",
        "browse:annotation-result": "BrowseAnnotationResult",
        "browse:annotation-failed": None,
        "browse:events-requested": "BrowseEventsRequest",
        "browse:events-result": "BrowseEventsResult",
        "browse:events-failed": None,
        "browse:annotation-history-requested": "BrowseAnnotationHistoryRequest",
        "browse:annotation-history-result": "BrowseAnnotationHistoryResult",
        "browse:annotation-history-failed": None,
        "browse:entity-types-requested": "BrowseEntityTypesRequest",
        "browse:entity-types-result": "BrowseEntityTypesResult",
        "browse:entity-types-failed": None,
        "browse:tag-schemas-requested": "BrowseTagSchemasRequest",
        "browse:tag-schemas-result": "BrowseTagSchemasResult",
        "browse:tag-schemas-failed": None,
        "browse:engines-requested": "BrowseEnginesRequest",
        "browse:engines-result": "BrowseEnginesResult",
        "browse:engines-failed": None,
        "browse:profiles-requested": "BrowseProfilesRequest",
        "browse:profiles-result": "BrowseProfilesResult",
        "browse:profiles-failed": None,
        "browse:kb-requested": "BrowseKbRequest",
        "browse:kb-result": "BrowseKbResult",
        "browse:kb-failed": None,
        "browse:directory-requested": "BrowseDirectoryRequest",
        "browse:directory-result": "BrowseDirectoryResult",
        "browse:directory-failed": None,
        "browse:conversations-requested": "BrowseConversationsRequest",
        "browse:conversations-result": "BrowseConversationsResult",
        "browse:conversations-failed": "CommandError",
        "browse:click": "BrowseClickEvent",
        "browse:resource-open": "BrowseResourceOpenEvent",
        "browse:resource-viewed": "BrowseResourceViewedEvent",
        "browse:entity-type-clicked": "BrowseEntityTypeClickedEvent",
        "panel:toggle": "BrowsePanelToggleEvent",
        "panel:open": None,
        "panel:close": None,
        "shell:sidebar-toggle": None,
        "tabs:close": "BrowseResourceCloseEvent",
        "tabs:reorder": "BrowseResourceReorderEvent",
        "nav:link-clicked": "BrowseLinkClickedEvent",
        "nav:push": "BrowseRouterPushEvent",
        "nav:external": None,
        "beckon:hover": "BeckonHoverEvent",
        "beckon:focus": "BeckonFocusEvent",
        "beckon:sparkle": "BeckonSparkleEvent",
        "job:started": None,
        "job:assigned": None,
        "job:completed": None,
        "job:failed": None,
        "job:cancelled": None,
        "job:start": "JobStartCommand",
        "job:assign": "JobAssignCommand",
        "job:report-progress": "JobReportProgressCommand",
        "job:complete": "JobCompleteCommand",
        "job:fail": "JobFailCommand",
        "job:checkpoint": "JobCheckpointCommand",
        "job:queued": "JobQueuedEvent",
        "job:cancel-requested": "JobCancelRequest",
        "job:cancel": "JobCancelCommand",
        "job:conclude": "JobConclusion",
        "job:announce": "JobAnnouncement",
        "job:limits-requested": "InferenceLimitsRequest",
        "job:limits-result": "InferenceLimitsResult",
        "job:limits-failed": None,
        "job:status-requested": "JobStatusRequest",
        "job:list-requested": "JobListRequest",
        "job:create": "JobCreateCommand",
        "job:claim": "JobClaimCommand",
        "job:status-result": "JobStatusResult",
        "job:status-failed": None,
        "job:list-result": "JobListResult",
        "job:list-failed": None,
        "job:created": "JobCreatedResult",
        "job:create-failed": None,
        "job:claimed": None,
        "job:claim-failed": None,
        "job:cancel-ok": None,
        "job:cancel-failed": "CommandError",
        "conversation:run-started": None,
        "conversation:tools-called": None,
        "conversation:tool-returned": None,
        "conversation:run-ended": None,
        "conversation:start-run": "ConversationStartRunCommand",
        "conversation:start-run-ok": None,
        "conversation:start-run-failed": "CommandError",
        "conversation:call-tools": "ConversationCallToolsCommand",
        "conversation:call-tools-ok": None,
        "conversation:call-tools-failed": "CommandError",
        "conversation:return-tool": "ConversationReturnToolCommand",
        "conversation:return-tool-ok": None,
        "conversation:return-tool-failed": "CommandError",
        "conversation:end-run": "ConversationEndRunCommand",
        "conversation:end-run-ok": None,
        "conversation:end-run-failed": "CommandError",
        "settings:theme-changed": "SettingsThemeChangedEvent",
        "settings:line-numbers-toggled": None,
        "settings:locale-changed": "SettingsLocaleChangedEvent",
        "settings:hover-delay-changed": "SettingsHoverDelayChangedEvent",
        "weave:applied": None,
        "smelt:settled": None,
        "weave:rebuild": "WeaveRebuildCommand",
        "weave:rebuild-ok": None,
        "weave:rebuild-failed": None,
        "smelt:rebuild-anchors": "SmeltRebuildAnchorsCommand",
        "smelt:rebuild-anchors-ok": None,
        "smelt:rebuild-anchors-failed": None,
        "bus:resume-gap": None,
        "session:joined": None,
        "session:left": None,
    }
)

# The channels a client hears with no scope held, unless it names a narrower list: every
# operation's result and failure, and the events sent to every client.
BRIDGED_CHANNELS: Final[tuple[ChannelName, ...]] = (
    "bind:body-updated",
    "bind:body-update-failed",
    "browse:resource-result",
    "browse:resource-failed",
    "browse:resources-result",
    "browse:resources-failed",
    "browse:annotation-result",
    "browse:annotation-failed",
    "browse:annotation-history-result",
    "browse:annotation-history-failed",
    "browse:events-result",
    "browse:events-failed",
    "browse:entity-types-result",
    "browse:entity-types-failed",
    "browse:tag-schemas-result",
    "browse:tag-schemas-failed",
    "browse:engines-result",
    "browse:engines-failed",
    "browse:profiles-result",
    "browse:profiles-failed",
    "browse:kb-result",
    "browse:kb-failed",
    "browse:directory-result",
    "browse:directory-failed",
    "browse:conversations-result",
    "browse:conversations-failed",
    "frame:entity-type-add-ok",
    "frame:entity-type-add-failed",
    "frame:tag-schema-add-ok",
    "frame:tag-schema-add-failed",
    "gather:complete",
    "gather:failed",
    "gather:resource-complete",
    "gather:resource-failed",
    "gather:summary-result",
    "gather:summary-failed",
    "gather:referenced-by-result",
    "gather:referenced-by-failed",
    "gather:limits-result",
    "gather:limits-failed",
    "job:created",
    "job:create-failed",
    "job:status-result",
    "job:status-failed",
    "job:list-result",
    "job:list-failed",
    "job:limits-result",
    "job:limits-failed",
    "job:cancel-ok",
    "job:cancel-failed",
    "job:claimed",
    "job:claim-failed",
    "conversation:start-run-ok",
    "conversation:start-run-failed",
    "conversation:call-tools-ok",
    "conversation:call-tools-failed",
    "conversation:return-tool-ok",
    "conversation:return-tool-failed",
    "conversation:end-run-ok",
    "conversation:end-run-failed",
    "mark:create-ok",
    "mark:create-failed",
    "mark:commit-ok",
    "mark:commit-failed",
    "mark:delete-ok",
    "mark:delete-failed",
    "mark:archive-ok",
    "mark:archive-failed",
    "mark:unarchive-ok",
    "mark:unarchive-failed",
    "mark:update-entity-types-ok",
    "mark:update-entity-types-failed",
    "mark:name-conversation-ok",
    "mark:name-conversation-failed",
    "match:search-results",
    "match:search-failed",
    "match:resources-result",
    "match:resources-failed",
    "match:limits-result",
    "match:limits-failed",
    "weave:rebuild-ok",
    "weave:rebuild-failed",
    "smelt:rebuild-anchors-ok",
    "smelt:rebuild-anchors-failed",
    "yield:create-ok",
    "yield:create-failed",
    "yield:clone-persist-ok",
    "yield:clone-persist-failed",
    "yield:update-ok",
    "yield:update-failed",
    "yield:clone-created",
    "yield:clone-create-failed",
    "yield:clone-resource-result",
    "yield:clone-resource-failed",
    "yield:clone-token-generated",
    "yield:clone-token-failed",
    "yield:add-turn-ok",
    "yield:add-turn-failed",
    "job:report-progress",
    "job:complete",
    "job:fail",
    "job:conclude",
    "job:announce",
    "smelt:settled",
    "frame:entity-type-added",
    "frame:tag-schema-added",
    "yield:created",
    "yield:updated",
    "yield:cloned",
    "yield:moved",
    "beckon:focus",
    "beckon:sparkle",
    "bus:resume-gap",
    "browse:resource-open",
    "browse:resource-viewed",
    "session:joined",
    "session:left",
    "browse:click",
    "yield:turn-added",
    "mark:conversation-named",
    "conversation:run-started",
    "conversation:run-ended",
)

# The channels a resource's scope carries: what holding a resource adds to a client's stream.
RESOURCE_SCOPED_CHANNELS: Final[tuple[ChannelName, ...]] = (
    "mark:body-updated",
    "yield:representation-added",
    "yield:representation-removed",
    "mark:added",
    "mark:removed",
    "mark:entity-tag-added",
    "mark:entity-tag-removed",
    "mark:archived",
    "mark:unarchived",
    "job:started",
    "job:assigned",
    "job:completed",
    "job:failed",
    "job:cancelled",
)

# The channels of the events of the record, each named for the event it carries: every event the event log
# holds. A follower of the record receives each of them (protocol/contract/TRANSPORT-CONTRACT.md § What repairs
# a passing frame).
PERSISTED_EVENT_TYPES: Final[tuple[ChannelName, ...]] = (
    "yield:created",
    "yield:cloned",
    "yield:updated",
    "yield:moved",
    "yield:representation-added",
    "yield:representation-removed",
    "yield:turn-added",
    "mark:added",
    "mark:removed",
    "mark:body-updated",
    "mark:entity-tag-added",
    "mark:entity-tag-removed",
    "mark:archived",
    "mark:unarchived",
    "mark:conversation-named",
    "frame:entity-type-added",
    "frame:tag-schema-added",
    "principal:profiled",
    "job:started",
    "job:assigned",
    "job:completed",
    "job:failed",
    "job:cancelled",
    "conversation:run-started",
    "conversation:tools-called",
    "conversation:tool-returned",
    "conversation:run-ended",
)

# The field of a relayed frame's payload that carries the trace the frame was published under: a
# definitions/schemas/client/types/trace_carrier.ml: W3C's `traceparent` and, when it has one,
# `tracestate`. A frame the gateway relays over the stream has no headers of its own, so the
# gateway writes the field on its payload, and a receiver takes it off before the payload is
# delivered and continues the trace from it. No payload schema declares it, and no subscriber
# sees it. An emit carries its trace in its request's `traceparent` header, and its payload
# carries no such field.
TRACE_FIELD: Final = "_trace"

# The member a gateway stamps a payload's emitter under: no part of what was asked.
USER_FIELD: Final = "_userId"
