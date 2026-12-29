// Code generated from protocol/specs/src/bus/registry.json — DO NOT EDIT.
//
// Regenerate: make generate (codegen/lib/bus/go.ml)

package bus

import "github.com/xynolog/sdk/go/api"

// Every channel that is no operation's request, typed by the payload it
// carries. An operation's request is the operation (operations_gen.go).
var (
	YieldCreated                  = Recorded[api.StoredEventResponse, api.ResourceCreatedPayload]{"yield:created"}
	YieldCloned                   = Recorded[api.StoredEventResponse, api.ResourceClonedPayload]{"yield:cloned"}
	YieldUpdated                  = Recorded[api.StoredEventResponse, api.ResourceUpdatedPayload]{"yield:updated"}
	YieldMoved                    = Recorded[api.StoredEventResponse, api.ResourceMovedPayload]{"yield:moved"}
	YieldRepresentationAdded      = Scoped[api.StoredEventResponse, api.RepresentationAddedPayload]{"yield:representation-added"}
	YieldRepresentationRemoved    = Scoped[api.StoredEventResponse, api.RepresentationRemovedPayload]{"yield:representation-removed"}
	YieldTurnAdded                = Recorded[api.StoredEventResponse, api.TurnAddedPayload]{"yield:turn-added"}
	YieldClone                    = Of[Empty]{"yield:clone"}
	YieldCreateOk                 = Emittable[api.YieldCreateOk]{"yield:create-ok"}
	YieldCreateFailed             = Emittable[api.CommandError]{"yield:create-failed"}
	YieldClonePersistOk           = Emittable[api.YieldClonePersistOk]{"yield:clone-persist-ok"}
	YieldClonePersistFailed       = Emittable[api.CommandError]{"yield:clone-persist-failed"}
	YieldUpdateOk                 = Emittable[api.YieldUpdateOk]{"yield:update-ok"}
	YieldUpdateFailed             = Emittable[api.CommandError]{"yield:update-failed"}
	YieldCloneTokenGenerated      = Emittable[Response[api.CloneResourceWithTokenResponse]]{"yield:clone-token-generated"}
	YieldCloneTokenFailed         = Emittable[api.CommandError]{"yield:clone-token-failed"}
	YieldCloneResourceResult      = Emittable[Response[api.GetResourceByTokenResponse]]{"yield:clone-resource-result"}
	YieldCloneResourceFailed      = Emittable[api.CommandError]{"yield:clone-resource-failed"}
	YieldCloneCreated             = Emittable[api.YieldCloneCreated]{"yield:clone-created"}
	YieldCloneCreateFailed        = Emittable[api.CommandError]{"yield:clone-create-failed"}
	YieldAddTurnOk                = Emittable[Empty]{"yield:add-turn-ok"}
	YieldAddTurnFailed            = Emittable[api.CommandError]{"yield:add-turn-failed"}
	MarkAdded                     = Scoped[api.EnrichedResourceEvent, api.AnnotationAddedPayload]{"mark:added"}
	MarkRemoved                   = Scoped[api.StoredEventResponse, api.AnnotationRemovedPayload]{"mark:removed"}
	MarkBodyUpdated               = Scoped[api.EnrichedResourceEvent, api.AnnotationBodyUpdatedPayload]{"mark:body-updated"}
	MarkEntityTagAdded            = Scoped[api.StoredEventResponse, api.EntityTagChangedPayload]{"mark:entity-tag-added"}
	MarkEntityTagRemoved          = Scoped[api.StoredEventResponse, api.EntityTagChangedPayload]{"mark:entity-tag-removed"}
	MarkArchived                  = Scoped[api.StoredEventResponse, api.ResourceArchivedPayload]{"mark:archived"}
	MarkUnarchived                = Scoped[api.StoredEventResponse, api.ResourceUnarchivedPayload]{"mark:unarchived"}
	MarkConversationNamed         = Recorded[api.StoredEventResponse, api.ConversationNamedPayload]{"mark:conversation-named"}
	MarkUpdateBody                = Emittable[api.MarkUpdateBodyCommand]{"mark:update-body"}
	MarkCreateOk                  = Emittable[api.MarkCreateOk]{"mark:create-ok"}
	MarkCreateFailed              = Emittable[api.CommandError]{"mark:create-failed"}
	MarkCommitOk                  = Emittable[api.MarkCommitOk]{"mark:commit-ok"}
	MarkCommitFailed              = Emittable[api.CommandError]{"mark:commit-failed"}
	MarkDeleteOk                  = Emittable[api.MarkDeleteOk]{"mark:delete-ok"}
	MarkDeleteFailed              = Emittable[api.CommandError]{"mark:delete-failed"}
	MarkArchiveOk                 = Emittable[Empty]{"mark:archive-ok"}
	MarkArchiveFailed             = Emittable[api.CommandError]{"mark:archive-failed"}
	MarkUnarchiveOk               = Emittable[Empty]{"mark:unarchive-ok"}
	MarkUnarchiveFailed           = Emittable[api.CommandError]{"mark:unarchive-failed"}
	MarkUpdateEntityTypesOk       = Emittable[Empty]{"mark:update-entity-types-ok"}
	MarkUpdateEntityTypesFailed   = Emittable[api.CommandError]{"mark:update-entity-types-failed"}
	MarkNameConversationOk        = Emittable[Empty]{"mark:name-conversation-ok"}
	MarkNameConversationFailed    = Emittable[api.CommandError]{"mark:name-conversation-failed"}
	MarkBodyUpdateFailed          = Emittable[api.CommandError]{"mark:body-update-failed"}
	MarkRequested                 = Of[api.MarkRequestedEvent]{"mark:requested"}
	MarkSubmit                    = Of[api.MarkSubmitEvent]{"mark:submit"}
	MarkCreateError               = Of[api.ResourceErrorEvent]{"mark:create-error"}
	MarkDeleteError               = Of[api.ResourceErrorEvent]{"mark:delete-error"}
	BindBodyError                 = Of[api.ResourceErrorEvent]{"bind:body-error"}
	FrameEntityTypeAdded          = Recorded[api.StoredEventResponse, api.EntityTypeAddedPayload]{"frame:entity-type-added"}
	FrameTagSchemaAdded           = Recorded[api.StoredEventResponse, api.TagSchemaAddedPayload]{"frame:tag-schema-added"}
	FrameEntityTypeAddOk          = Emittable[api.FrameAddOk]{"frame:entity-type-add-ok"}
	FrameEntityTypeAddFailed      = Emittable[api.CommandError]{"frame:entity-type-add-failed"}
	FrameTagSchemaAddOk           = Emittable[api.FrameAddOk]{"frame:tag-schema-add-ok"}
	FrameTagSchemaAddFailed       = Emittable[api.CommandError]{"frame:tag-schema-add-failed"}
	PrincipalProfiled             = Recorded[api.StoredEventResponse, api.PrincipalProfiledPayload]{"principal:profiled"}
	PrincipalProfile              = Of[api.PrincipalProfileCommand]{"principal:profile"}
	BindInitiate                  = Of[api.BindInitiateCommand]{"bind:initiate"}
	BindBodyUpdated               = Emittable[api.BindBodyUpdated]{"bind:body-updated"}
	BindBodyUpdateFailed          = Emittable[api.CommandError]{"bind:body-update-failed"}
	MatchSearchResults            = Emittable[api.MatchSearchResult]{"match:search-results"}
	MatchSearchFailed             = Emittable[api.MatchSearchFailed]{"match:search-failed"}
	MatchResourcesResult          = Emittable[api.MatchResourcesResult]{"match:resources-result"}
	MatchResourcesFailed          = Emittable[api.CommandError]{"match:resources-failed"}
	MatchLimitsResult             = Emittable[api.InferenceLimitsResult]{"match:limits-result"}
	MatchLimitsFailed             = Emittable[api.CommandError]{"match:limits-failed"}
	GatherComplete                = Emittable[api.GatherAnnotationComplete]{"gather:complete"}
	GatherFailed                  = Emittable[api.GatherFailed]{"gather:failed"}
	GatherResourceComplete        = Emittable[api.GatherResourceComplete]{"gather:resource-complete"}
	GatherResourceFailed          = Emittable[api.GatherResourceFailed]{"gather:resource-failed"}
	GatherSummaryResult           = Emittable[Response[api.ContextualSummaryResponse]]{"gather:summary-result"}
	GatherSummaryFailed           = Emittable[api.CommandError]{"gather:summary-failed"}
	GatherReferencedByResult      = Emittable[api.GatherReferencedByResult]{"gather:referenced-by-result"}
	GatherReferencedByFailed      = Emittable[api.CommandError]{"gather:referenced-by-failed"}
	GatherLimitsResult            = Emittable[api.InferenceLimitsResult]{"gather:limits-result"}
	GatherLimitsFailed            = Emittable[api.CommandError]{"gather:limits-failed"}
	BrowseResourceResult          = Emittable[api.BrowseResourceResult]{"browse:resource-result"}
	BrowseResourceFailed          = Emittable[api.CommandError]{"browse:resource-failed"}
	BrowseResourcesResult         = Emittable[api.BrowseResourcesResult]{"browse:resources-result"}
	BrowseResourcesFailed         = Emittable[api.CommandError]{"browse:resources-failed"}
	BrowseAnnotationResult        = Emittable[api.BrowseAnnotationResult]{"browse:annotation-result"}
	BrowseAnnotationFailed        = Emittable[api.CommandError]{"browse:annotation-failed"}
	BrowseEventsResult            = Emittable[api.BrowseEventsResult]{"browse:events-result"}
	BrowseEventsFailed            = Emittable[api.CommandError]{"browse:events-failed"}
	BrowseAnnotationHistoryResult = Emittable[api.BrowseAnnotationHistoryResult]{"browse:annotation-history-result"}
	BrowseAnnotationHistoryFailed = Emittable[api.CommandError]{"browse:annotation-history-failed"}
	BrowseEntityTypesResult       = Emittable[api.BrowseEntityTypesResult]{"browse:entity-types-result"}
	BrowseEntityTypesFailed       = Emittable[api.CommandError]{"browse:entity-types-failed"}
	BrowseTagSchemasResult        = Emittable[api.BrowseTagSchemasResult]{"browse:tag-schemas-result"}
	BrowseTagSchemasFailed        = Emittable[api.CommandError]{"browse:tag-schemas-failed"}
	BrowseEnginesResult           = Emittable[api.BrowseEnginesResult]{"browse:engines-result"}
	BrowseEnginesFailed           = Emittable[api.CommandError]{"browse:engines-failed"}
	BrowseProfilesResult          = Emittable[api.BrowseProfilesResult]{"browse:profiles-result"}
	BrowseProfilesFailed          = Emittable[api.CommandError]{"browse:profiles-failed"}
	BrowseKbResult                = Emittable[api.BrowseKbResult]{"browse:kb-result"}
	BrowseKbFailed                = Emittable[api.CommandError]{"browse:kb-failed"}
	BrowseDirectoryResult         = Emittable[api.BrowseDirectoryResult]{"browse:directory-result"}
	BrowseDirectoryFailed         = Emittable[api.BrowseDirectoryFailed]{"browse:directory-failed"}
	BrowseConversationsResult     = Emittable[api.BrowseConversationsResult]{"browse:conversations-result"}
	BrowseConversationsFailed     = Emittable[api.CommandError]{"browse:conversations-failed"}
	BrowseClick                   = Emittable[api.BrowseClickEvent]{"browse:click"}
	BrowseResourceOpen            = Emittable[api.BrowseResourceOpenEvent]{"browse:resource-open"}
	BrowseResourceViewed          = Emittable[api.BrowseResourceViewedEvent]{"browse:resource-viewed"}
	BrowseEntityTypeClicked       = Of[api.BrowseEntityTypeClickedEvent]{"browse:entity-type-clicked"}
	PanelToggle                   = Of[api.BrowsePanelToggleEvent]{"panel:toggle"}
	PanelOpen                     = Of[api.BrowsePanelOpenEvent]{"panel:open"}
	PanelClose                    = Of[Empty]{"panel:close"}
	ShellSidebarToggle            = Of[Empty]{"shell:sidebar-toggle"}
	TabsClose                     = Of[api.BrowseResourceCloseEvent]{"tabs:close"}
	TabsReorder                   = Of[api.BrowseResourceReorderEvent]{"tabs:reorder"}
	NavLinkClicked                = Of[api.BrowseLinkClickedEvent]{"nav:link-clicked"}
	NavPush                       = Of[api.BrowseRouterPushEvent]{"nav:push"}
	NavExternal                   = Of[api.BrowseExternalNavigateEvent]{"nav:external"}
	BeckonHover                   = Of[api.BeckonHoverEvent]{"beckon:hover"}
	BeckonFocus                   = Emittable[api.BeckonFocusEvent]{"beckon:focus"}
	BeckonSparkle                 = Emittable[api.BeckonSparkleEvent]{"beckon:sparkle"}
	JobAssigned                   = Scoped[api.StoredEventResponse, api.JobAssignedPayload]{"job:assigned"}
	JobCancelAccepted             = Scoped[api.StoredEventResponse, api.JobCancelAcceptedPayload]{"job:cancel-accepted"}
	JobReleased                   = Scoped[api.StoredEventResponse, api.JobReleasedPayload]{"job:released"}
	JobCompleted                  = Scoped[api.StoredEventResponse, api.JobCompletedPayload]{"job:completed"}
	JobFailed                     = Scoped[api.StoredEventResponse, api.JobFailedPayload]{"job:failed"}
	JobCancelled                  = Scoped[api.StoredEventResponse, api.JobCancelledPayload]{"job:cancelled"}
	JobAppendOk                   = Emittable[api.JobAppendOk]{"job:append-ok"}
	JobAppendFailed               = Emittable[api.CommandError]{"job:append-failed"}
	JobReportProgress             = Emittable[api.JobReportProgressCommand]{"job:report-progress"}
	JobCheckpoint                 = Emittable[api.JobCheckpointCommand]{"job:checkpoint"}
	JobAnnounce                   = Emittable[api.JobAnnouncement]{"job:announce"}
	JobStatusResult               = Emittable[api.JobStatusResult]{"job:status-result"}
	JobStatusFailed               = Emittable[api.CommandError]{"job:status-failed"}
	JobListResult                 = Emittable[api.JobListResult]{"job:list-result"}
	JobListFailed                 = Emittable[api.CommandError]{"job:list-failed"}
	JobCreated                    = Emittable[api.JobCreatedResult]{"job:created"}
	JobCreateFailed               = Emittable[api.CommandError]{"job:create-failed"}
	JobAskOk                      = Emittable[api.JobCreatedResult]{"job:ask-ok"}
	JobAskFailed                  = Emittable[api.CommandError]{"job:ask-failed"}
	JobTakeOk                     = Emittable[api.JobTakeResult]{"job:take-ok"}
	JobTakeFailed                 = Emittable[api.CommandError]{"job:take-failed"}
	JobClaimed                    = Emittable[api.JobClaimedResult]{"job:claimed"}
	JobClaimFailed                = Emittable[api.CommandError]{"job:claim-failed"}
	JobSettleOk                   = Emittable[api.JobSettleResult]{"job:settle-ok"}
	JobSettleFailed               = Emittable[api.CommandError]{"job:settle-failed"}
	JobCancelOk                   = Emittable[api.JobCancelResult]{"job:cancel-ok"}
	JobCancelFailed               = Emittable[api.CommandError]{"job:cancel-failed"}
	JobRegisterWorkersOk          = Emittable[api.JobRegisterWorkersResult]{"job:register-workers-ok"}
	JobRegisterWorkersFailed      = Emittable[api.CommandError]{"job:register-workers-failed"}
	JobWorkersResult              = Emittable[api.JobWorkersResult]{"job:workers-result"}
	JobWorkersFailed              = Emittable[api.CommandError]{"job:workers-failed"}
	ConversationRunStarted        = Recorded[api.StoredEventResponse, api.RunStartedPayload]{"conversation:run-started"}
	ConversationToolsCalled       = Recorded[api.StoredEventResponse, api.ToolsCalledPayload]{"conversation:tools-called"}
	ConversationToolReturned      = Recorded[api.StoredEventResponse, api.ToolReturnedPayload]{"conversation:tool-returned"}
	ConversationRunEnded          = Recorded[api.StoredEventResponse, api.RunEndedPayload]{"conversation:run-ended"}
	ConversationStartRunOk        = Emittable[Empty]{"conversation:start-run-ok"}
	ConversationStartRunFailed    = Emittable[api.CommandError]{"conversation:start-run-failed"}
	ConversationCallToolsOk       = Emittable[Empty]{"conversation:call-tools-ok"}
	ConversationCallToolsFailed   = Emittable[api.CommandError]{"conversation:call-tools-failed"}
	ConversationReturnToolOk      = Emittable[Empty]{"conversation:return-tool-ok"}
	ConversationReturnToolFailed  = Emittable[api.CommandError]{"conversation:return-tool-failed"}
	ConversationEndRunOk          = Emittable[Empty]{"conversation:end-run-ok"}
	ConversationEndRunFailed      = Emittable[api.CommandError]{"conversation:end-run-failed"}
	// WeaveApplied: Emitted by the Weaver after applying an event (or a batch's
	// last event) for a resource to the graph. `sequenceNumber` is the
	// resource-stream sequence of the last applied event. Folded by the
	// Librarian's `WeaveProgress` into a process-local applied map that its
	// `when_applied` barrier awaits. The Weaver runs as its own process, so the
	// signal reaches the fold over the bus.
	WeaveApplied               = Emittable[api.WeaveApplied]{"weave:applied"}
	SmeltSettled               = Emittable[api.SmeltSettled]{"smelt:settled"}
	WeaveRebuildOk             = Emittable[Empty]{"weave:rebuild-ok"}
	WeaveRebuildFailed         = Emittable[api.CommandError]{"weave:rebuild-failed"}
	SettingsThemeChanged       = Of[api.SettingsThemeChangedEvent]{"settings:theme-changed"}
	SettingsLineNumbersToggled = Of[Empty]{"settings:line-numbers-toggled"}
	SettingsLocaleChanged      = Of[api.SettingsLocaleChangedEvent]{"settings:locale-changed"}
	SettingsHoverDelayChanged  = Of[api.SettingsHoverDelayChangedEvent]{"settings:hover-delay-changed"}
	// BusResumeGap: Written by the `/bus/subscribe` handler when a scoped entry
	// carries no `lastEventId`, and when it cannot be honoured — the watermark
	// is unparseable or names another scope, the record no longer holds the
	// events after it, or the record could not be read. The client falls back
	// to invalidating what it caches for that scope and re-reading it.
	BusResumeGap  = Of[api.BusResumeGap]{"bus:resume-gap"}
	SessionJoined = Of[api.SessionJoinedEvent]{"session:joined"}
	SessionLeft   = Of[api.SessionLeftEvent]{"session:left"}
)

// The field of a relayed frame's payload that carries the trace the frame was
// published under: a definitions/schemas/client/types/trace_carrier.ml: W3C's
// `traceparent` and, when it has one, `tracestate`. A frame the gateway
// relays over the stream has no headers of its own, so the gateway writes the
// field on its payload, and a receiver takes it off before the payload is
// delivered and continues the trace from it. No payload schema declares it,
// and no subscriber sees it. An emit carries its trace in its request's
// `traceparent` header, and its payload carries no such field.
const TraceField = "_trace"

// UserField: The member a gateway stamps a payload's emitter under: no part
// of what was asked.
const UserField = "_userId"
