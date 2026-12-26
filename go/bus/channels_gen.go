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
	YieldClonePersistFailed       = Of[api.CommandError]{"yield:clone-persist-failed"}
	YieldUpdateOk                 = Emittable[api.YieldUpdateOk]{"yield:update-ok"}
	YieldUpdateFailed             = Of[api.CommandError]{"yield:update-failed"}
	YieldCloneTokenGenerated      = Of[Response[api.CloneResourceWithTokenResponse]]{"yield:clone-token-generated"}
	YieldCloneTokenFailed         = Of[api.CommandError]{"yield:clone-token-failed"}
	YieldCloneResourceResult      = Of[Response[api.GetResourceByTokenResponse]]{"yield:clone-resource-result"}
	YieldCloneResourceFailed      = Of[api.CommandError]{"yield:clone-resource-failed"}
	YieldCloneCreated             = Emittable[api.YieldCloneCreated]{"yield:clone-created"}
	YieldCloneCreateFailed        = Of[api.CommandError]{"yield:clone-create-failed"}
	YieldAddTurnOk                = Of[Empty]{"yield:add-turn-ok"}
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
	MarkArchiveOk                 = Of[Empty]{"mark:archive-ok"}
	MarkArchiveFailed             = Emittable[api.CommandError]{"mark:archive-failed"}
	MarkUnarchiveOk               = Of[Empty]{"mark:unarchive-ok"}
	MarkUnarchiveFailed           = Emittable[api.CommandError]{"mark:unarchive-failed"}
	MarkUpdateEntityTypesOk       = Of[Empty]{"mark:update-entity-types-ok"}
	MarkUpdateEntityTypesFailed   = Emittable[api.CommandError]{"mark:update-entity-types-failed"}
	MarkNameConversationOk        = Of[Empty]{"mark:name-conversation-ok"}
	MarkNameConversationFailed    = Emittable[api.CommandError]{"mark:name-conversation-failed"}
	MarkBodyUpdateFailed          = Emittable[api.CommandError]{"mark:body-update-failed"}
	MarkRequested                 = Emittable[api.MarkRequestedEvent]{"mark:requested"}
	MarkSubmit                    = Emittable[api.MarkSubmitEvent]{"mark:submit"}
	MarkDelegateTimeout           = Of[api.MarkDelegateTimeoutEvent]{"mark:delegate-timeout"}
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
	BindInitiate                  = Emittable[api.BindInitiateCommand]{"bind:initiate"}
	BindBodyUpdated               = Emittable[api.BindBodyUpdated]{"bind:body-updated"}
	BindBodyUpdateFailed          = Emittable[api.CommandError]{"bind:body-update-failed"}
	MatchSearchResults            = Emittable[api.MatchSearchResult]{"match:search-results"}
	MatchSearchFailed             = Emittable[api.MatchSearchFailed]{"match:search-failed"}
	MatchResourcesResult          = Emittable[api.MatchResourcesResult]{"match:resources-result"}
	MatchResourcesFailed          = Of[api.CommandError]{"match:resources-failed"}
	MatchLimitsResult             = Emittable[api.InferenceLimitsResult]{"match:limits-result"}
	MatchLimitsFailed             = Of[api.CommandError]{"match:limits-failed"}
	GatherComplete                = Emittable[api.GatherAnnotationComplete]{"gather:complete"}
	GatherFailed                  = Of[api.GatherFailed]{"gather:failed"}
	GatherResourceComplete        = Emittable[api.GatherResourceComplete]{"gather:resource-complete"}
	GatherResourceFailed          = Of[api.GatherResourceFailed]{"gather:resource-failed"}
	GatherSummaryResult           = Of[Response[api.ContextualSummaryResponse]]{"gather:summary-result"}
	GatherSummaryFailed           = Of[api.CommandError]{"gather:summary-failed"}
	GatherReferencedByResult      = Emittable[api.GatherReferencedByResult]{"gather:referenced-by-result"}
	GatherReferencedByFailed      = Of[api.CommandError]{"gather:referenced-by-failed"}
	GatherLimitsResult            = Emittable[api.InferenceLimitsResult]{"gather:limits-result"}
	GatherLimitsFailed            = Of[api.CommandError]{"gather:limits-failed"}
	BrowseResourceResult          = Emittable[api.BrowseResourceResult]{"browse:resource-result"}
	BrowseResourceFailed          = Of[api.CommandError]{"browse:resource-failed"}
	BrowseResourcesResult         = Emittable[api.BrowseResourcesResult]{"browse:resources-result"}
	BrowseResourcesFailed         = Of[api.CommandError]{"browse:resources-failed"}
	BrowseAnnotationResult        = Emittable[api.BrowseAnnotationResult]{"browse:annotation-result"}
	BrowseAnnotationFailed        = Of[api.CommandError]{"browse:annotation-failed"}
	BrowseEventsResult            = Emittable[api.BrowseEventsResult]{"browse:events-result"}
	BrowseEventsFailed            = Of[api.CommandError]{"browse:events-failed"}
	BrowseAnnotationHistoryResult = Emittable[api.BrowseAnnotationHistoryResult]{"browse:annotation-history-result"}
	BrowseAnnotationHistoryFailed = Of[api.CommandError]{"browse:annotation-history-failed"}
	BrowseEntityTypesResult       = Emittable[api.BrowseEntityTypesResult]{"browse:entity-types-result"}
	BrowseEntityTypesFailed       = Of[api.CommandError]{"browse:entity-types-failed"}
	BrowseTagSchemasResult        = Emittable[api.BrowseTagSchemasResult]{"browse:tag-schemas-result"}
	BrowseTagSchemasFailed        = Of[api.CommandError]{"browse:tag-schemas-failed"}
	BrowseEnginesResult           = Emittable[api.BrowseEnginesResult]{"browse:engines-result"}
	BrowseEnginesFailed           = Of[api.CommandError]{"browse:engines-failed"}
	BrowseProfilesResult          = Emittable[api.BrowseProfilesResult]{"browse:profiles-result"}
	BrowseProfilesFailed          = Of[api.CommandError]{"browse:profiles-failed"}
	BrowseKbResult                = Emittable[api.BrowseKbResult]{"browse:kb-result"}
	BrowseKbFailed                = Of[api.CommandError]{"browse:kb-failed"}
	BrowseDirectoryResult         = Emittable[api.BrowseDirectoryResult]{"browse:directory-result"}
	BrowseDirectoryFailed         = Of[api.BrowseDirectoryFailed]{"browse:directory-failed"}
	BrowseConversationsResult     = Emittable[api.BrowseConversationsResult]{"browse:conversations-result"}
	BrowseConversationsFailed     = Emittable[api.CommandError]{"browse:conversations-failed"}
	BrowseClick                   = Emittable[api.BrowseClickEvent]{"browse:click"}
	BrowseResourceOpen            = Emittable[api.BrowseResourceOpenEvent]{"browse:resource-open"}
	BrowseResourceViewed          = Emittable[api.BrowseResourceViewedEvent]{"browse:resource-viewed"}
	BrowseEntityTypeClicked       = Emittable[api.BrowseEntityTypeClickedEvent]{"browse:entity-type-clicked"}
	PanelToggle                   = Emittable[api.BrowsePanelToggleEvent]{"panel:toggle"}
	PanelOpen                     = Of[api.BrowsePanelOpenEvent]{"panel:open"}
	PanelClose                    = Of[Empty]{"panel:close"}
	ShellSidebarToggle            = Of[Empty]{"shell:sidebar-toggle"}
	TabsClose                     = Emittable[api.BrowseResourceCloseEvent]{"tabs:close"}
	TabsReorder                   = Emittable[api.BrowseResourceReorderEvent]{"tabs:reorder"}
	NavLinkClicked                = Emittable[api.BrowseLinkClickedEvent]{"nav:link-clicked"}
	NavPush                       = Emittable[api.BrowseRouterPushEvent]{"nav:push"}
	NavExternal                   = Of[api.BrowseExternalNavigateEvent]{"nav:external"}
	BeckonHover                   = Emittable[api.BeckonHoverEvent]{"beckon:hover"}
	BeckonFocus                   = Emittable[api.BeckonFocusEvent]{"beckon:focus"}
	BeckonSparkle                 = Emittable[api.BeckonSparkleEvent]{"beckon:sparkle"}
	JobStarted                    = Scoped[api.StoredEventResponse, api.JobStartedPayload]{"job:started"}
	JobAssigned                   = Scoped[api.StoredEventResponse, api.JobAssignedPayload]{"job:assigned"}
	JobCompleted                  = Scoped[api.StoredEventResponse, api.JobCompletedPayload]{"job:completed"}
	JobFailed                     = Scoped[api.StoredEventResponse, api.JobFailedPayload]{"job:failed"}
	JobCancelled                  = Scoped[api.StoredEventResponse, api.JobCancelledPayload]{"job:cancelled"}
	JobStart                      = Emittable[api.JobStartCommand]{"job:start"}
	JobAssign                     = Emittable[api.JobAssignCommand]{"job:assign"}
	JobReportProgress             = Emittable[api.JobReportProgressCommand]{"job:report-progress"}
	JobComplete                   = Emittable[api.JobCompleteCommand]{"job:complete"}
	JobFail                       = Emittable[api.JobFailCommand]{"job:fail"}
	JobCheckpoint                 = Emittable[api.JobCheckpointCommand]{"job:checkpoint"}
	JobQueued                     = Emittable[api.JobQueuedEvent]{"job:queued"}
	JobCancel                     = Emittable[api.JobCancelCommand]{"job:cancel"}
	JobConclude                   = Emittable[api.JobConclusion]{"job:conclude"}
	JobAnnounce                   = Emittable[api.JobAnnouncement]{"job:announce"}
	JobLimitsResult               = Emittable[api.InferenceLimitsResult]{"job:limits-result"}
	JobLimitsFailed               = Of[api.CommandError]{"job:limits-failed"}
	JobStatusResult               = Emittable[api.JobStatusResult]{"job:status-result"}
	JobStatusFailed               = Of[api.CommandError]{"job:status-failed"}
	JobListResult                 = Emittable[api.JobListResult]{"job:list-result"}
	JobListFailed                 = Of[api.CommandError]{"job:list-failed"}
	JobCreated                    = Emittable[api.JobCreatedResult]{"job:created"}
	JobCreateFailed               = Of[api.CommandError]{"job:create-failed"}
	JobClaimed                    = Of[api.JobClaimedResult]{"job:claimed"}
	JobClaimFailed                = Of[api.CommandError]{"job:claim-failed"}
	JobCancelOk                   = Of[Response[api.JobCancelResult]]{"job:cancel-ok"}
	JobCancelFailed               = Emittable[api.CommandError]{"job:cancel-failed"}
	ConversationRunStarted        = Recorded[api.StoredEventResponse, api.RunStartedPayload]{"conversation:run-started"}
	ConversationToolsCalled       = Recorded[api.StoredEventResponse, api.ToolsCalledPayload]{"conversation:tools-called"}
	ConversationToolReturned      = Recorded[api.StoredEventResponse, api.ToolReturnedPayload]{"conversation:tool-returned"}
	ConversationRunEnded          = Recorded[api.StoredEventResponse, api.RunEndedPayload]{"conversation:run-ended"}
	ConversationStartRunOk        = Of[Empty]{"conversation:start-run-ok"}
	ConversationStartRunFailed    = Emittable[api.CommandError]{"conversation:start-run-failed"}
	ConversationCallToolsOk       = Of[Empty]{"conversation:call-tools-ok"}
	ConversationCallToolsFailed   = Emittable[api.CommandError]{"conversation:call-tools-failed"}
	ConversationReturnToolOk      = Of[Empty]{"conversation:return-tool-ok"}
	ConversationReturnToolFailed  = Emittable[api.CommandError]{"conversation:return-tool-failed"}
	ConversationEndRunOk          = Of[Empty]{"conversation:end-run-ok"}
	ConversationEndRunFailed      = Emittable[api.CommandError]{"conversation:end-run-failed"}
	WeaveApplied                  = Of[api.WeaveApplied]{"weave:applied"}
	SmeltSettled                  = Of[api.SmeltSettled]{"smelt:settled"}
	WeaveRebuildOk                = Of[Empty]{"weave:rebuild-ok"}
	WeaveRebuildFailed            = Of[api.CommandError]{"weave:rebuild-failed"}
	SmeltRebuildAnchorsOk         = Of[Empty]{"smelt:rebuild-anchors-ok"}
	SmeltRebuildAnchorsFailed     = Of[api.CommandError]{"smelt:rebuild-anchors-failed"}
	SettingsThemeChanged          = Emittable[api.SettingsThemeChangedEvent]{"settings:theme-changed"}
	SettingsLineNumbersToggled    = Of[Empty]{"settings:line-numbers-toggled"}
	SettingsLocaleChanged         = Emittable[api.SettingsLocaleChangedEvent]{"settings:locale-changed"}
	SettingsHoverDelayChanged     = Emittable[api.SettingsHoverDelayChangedEvent]{"settings:hover-delay-changed"}
	BusResumeGap                  = Of[api.BusResumeGap]{"bus:resume-gap"}
	SessionJoined                 = Of[api.SessionJoinedEvent]{"session:joined"}
	SessionLeft                   = Of[api.SessionLeftEvent]{"session:left"}
)

// ChannelSchemas is each channel, by its name, and the component schema the
// gateway validates a payload emitted on it against: nil where it validates
// none.
var ChannelSchemas = map[Channel]*string{
	"yield:created":                       nil,
	"yield:cloned":                        nil,
	"yield:updated":                       nil,
	"yield:moved":                         nil,
	"yield:representation-added":          nil,
	"yield:representation-removed":        nil,
	"yield:turn-added":                    nil,
	"yield:create":                        new("YieldCreateCommand"),
	"yield:clone-persist":                 new("YieldClonePersistCommand"),
	"yield:update":                        new("YieldUpdateCommand"),
	"yield:clone":                         nil,
	"yield:clone-token-requested":         new("YieldCloneTokenRequest"),
	"yield:clone-resource-requested":      new("YieldCloneResourceRequest"),
	"yield:clone-create":                  new("YieldCloneCreateCommand"),
	"yield:create-ok":                     new("YieldCreateOk"),
	"yield:create-failed":                 new("CommandError"),
	"yield:clone-persist-ok":              new("YieldClonePersistOk"),
	"yield:clone-persist-failed":          nil,
	"yield:update-ok":                     new("YieldUpdateOk"),
	"yield:update-failed":                 nil,
	"yield:clone-token-generated":         nil,
	"yield:clone-token-failed":            nil,
	"yield:clone-resource-result":         nil,
	"yield:clone-resource-failed":         nil,
	"yield:clone-created":                 new("YieldCloneCreated"),
	"yield:clone-create-failed":           nil,
	"yield:add-turn":                      new("YieldAddTurnCommand"),
	"yield:add-turn-ok":                   nil,
	"yield:add-turn-failed":               new("CommandError"),
	"mark:added":                          nil,
	"mark:removed":                        nil,
	"mark:body-updated":                   nil,
	"mark:entity-tag-added":               nil,
	"mark:entity-tag-removed":             nil,
	"frame:entity-type-added":             nil,
	"frame:tag-schema-added":              nil,
	"mark:archived":                       nil,
	"mark:unarchived":                     nil,
	"mark:conversation-named":             nil,
	"mark:create-request":                 new("MarkCreateRequest"),
	"mark:delete":                         new("MarkDeleteCommand"),
	"mark:update-body":                    new("MarkUpdateBodyCommand"),
	"mark:archive":                        new("MarkArchiveCommand"),
	"mark:unarchive":                      new("MarkUnarchiveCommand"),
	"mark:update-entity-types":            new("MarkUpdateEntityTypesCommand"),
	"frame:add-entity-type":               new("FrameAddEntityTypeCommand"),
	"frame:add-tag-schema":                new("FrameAddTagSchemaCommand"),
	"mark:create-ok":                      new("MarkCreateOk"),
	"mark:create-failed":                  new("CommandError"),
	"mark:commit":                         new("MarkCommitCommand"),
	"mark:commit-ok":                      new("MarkCommitOk"),
	"mark:commit-failed":                  new("CommandError"),
	"mark:delete-ok":                      new("MarkDeleteOk"),
	"mark:delete-failed":                  new("CommandError"),
	"mark:archive-ok":                     nil,
	"mark:archive-failed":                 new("CommandError"),
	"mark:unarchive-ok":                   nil,
	"mark:unarchive-failed":               new("CommandError"),
	"mark:update-entity-types-ok":         nil,
	"mark:update-entity-types-failed":     new("CommandError"),
	"mark:name-conversation":              new("MarkNameConversationCommand"),
	"mark:name-conversation-ok":           nil,
	"mark:name-conversation-failed":       new("CommandError"),
	"mark:body-update-failed":             new("CommandError"),
	"frame:entity-type-add-ok":            new("FrameAddOk"),
	"frame:entity-type-add-failed":        new("CommandError"),
	"frame:tag-schema-add-ok":             new("FrameAddOk"),
	"frame:tag-schema-add-failed":         new("CommandError"),
	"principal:profiled":                  nil,
	"principal:profile":                   nil,
	"mark:requested":                      new("MarkRequestedEvent"),
	"mark:submit":                         new("MarkSubmitEvent"),
	"mark:delegate-timeout":               nil,
	"mark:create-error":                   nil,
	"mark:delete-error":                   nil,
	"bind:body-error":                     nil,
	"bind:initiate":                       new("BindInitiateCommand"),
	"bind:update-body":                    new("BindUpdateBodyCommand"),
	"bind:body-updated":                   new("BindBodyUpdated"),
	"bind:body-update-failed":             new("CommandError"),
	"match:search-requested":              new("MatchSearchRequest"),
	"match:search-results":                new("MatchSearchResult"),
	"match:search-failed":                 new("MatchSearchFailed"),
	"match:resources-requested":           new("MatchResourcesRequest"),
	"match:resources-result":              new("MatchResourcesResult"),
	"match:resources-failed":              nil,
	"match:limits-requested":              new("InferenceLimitsRequest"),
	"match:limits-result":                 new("InferenceLimitsResult"),
	"match:limits-failed":                 nil,
	"gather:requested":                    new("GatherAnnotationRequest"),
	"gather:complete":                     new("GatherAnnotationComplete"),
	"gather:failed":                       nil,
	"gather:resource-requested":           new("GatherResourceRequest"),
	"gather:resource-complete":            new("GatherResourceComplete"),
	"gather:resource-failed":              nil,
	"gather:summary-requested":            new("GatherSummaryRequest"),
	"gather:summary-result":               nil,
	"gather:summary-failed":               nil,
	"gather:referenced-by-requested":      new("GatherReferencedByRequest"),
	"gather:referenced-by-result":         new("GatherReferencedByResult"),
	"gather:referenced-by-failed":         nil,
	"gather:limits-requested":             new("InferenceLimitsRequest"),
	"gather:limits-result":                new("InferenceLimitsResult"),
	"gather:limits-failed":                nil,
	"browse:resource-requested":           new("BrowseResourceRequest"),
	"browse:resource-result":              new("BrowseResourceResult"),
	"browse:resource-failed":              nil,
	"browse:resources-requested":          new("BrowseResourcesRequest"),
	"browse:resources-result":             new("BrowseResourcesResult"),
	"browse:resources-failed":             nil,
	"browse:annotation-requested":         new("BrowseAnnotationRequest"),
	"browse:annotation-result":            new("BrowseAnnotationResult"),
	"browse:annotation-failed":            nil,
	"browse:events-requested":             new("BrowseEventsRequest"),
	"browse:events-result":                new("BrowseEventsResult"),
	"browse:events-failed":                nil,
	"browse:annotation-history-requested": new("BrowseAnnotationHistoryRequest"),
	"browse:annotation-history-result":    new("BrowseAnnotationHistoryResult"),
	"browse:annotation-history-failed":    nil,
	"browse:entity-types-requested":       new("BrowseEntityTypesRequest"),
	"browse:entity-types-result":          new("BrowseEntityTypesResult"),
	"browse:entity-types-failed":          nil,
	"browse:tag-schemas-requested":        new("BrowseTagSchemasRequest"),
	"browse:tag-schemas-result":           new("BrowseTagSchemasResult"),
	"browse:tag-schemas-failed":           nil,
	"browse:engines-requested":            new("BrowseEnginesRequest"),
	"browse:engines-result":               new("BrowseEnginesResult"),
	"browse:engines-failed":               nil,
	"browse:profiles-requested":           new("BrowseProfilesRequest"),
	"browse:profiles-result":              new("BrowseProfilesResult"),
	"browse:profiles-failed":              nil,
	"browse:kb-requested":                 new("BrowseKbRequest"),
	"browse:kb-result":                    new("BrowseKbResult"),
	"browse:kb-failed":                    nil,
	"browse:directory-requested":          new("BrowseDirectoryRequest"),
	"browse:directory-result":             new("BrowseDirectoryResult"),
	"browse:directory-failed":             nil,
	"browse:conversations-requested":      new("BrowseConversationsRequest"),
	"browse:conversations-result":         new("BrowseConversationsResult"),
	"browse:conversations-failed":         new("CommandError"),
	"browse:click":                        new("BrowseClickEvent"),
	"browse:resource-open":                new("BrowseResourceOpenEvent"),
	"browse:resource-viewed":              new("BrowseResourceViewedEvent"),
	"browse:entity-type-clicked":          new("BrowseEntityTypeClickedEvent"),
	"panel:toggle":                        new("BrowsePanelToggleEvent"),
	"panel:open":                          nil,
	"panel:close":                         nil,
	"shell:sidebar-toggle":                nil,
	"tabs:close":                          new("BrowseResourceCloseEvent"),
	"tabs:reorder":                        new("BrowseResourceReorderEvent"),
	"nav:link-clicked":                    new("BrowseLinkClickedEvent"),
	"nav:push":                            new("BrowseRouterPushEvent"),
	"nav:external":                        nil,
	"beckon:hover":                        new("BeckonHoverEvent"),
	"beckon:focus":                        new("BeckonFocusEvent"),
	"beckon:sparkle":                      new("BeckonSparkleEvent"),
	"job:started":                         nil,
	"job:assigned":                        nil,
	"job:completed":                       nil,
	"job:failed":                          nil,
	"job:cancelled":                       nil,
	"job:start":                           new("JobStartCommand"),
	"job:assign":                          new("JobAssignCommand"),
	"job:report-progress":                 new("JobReportProgressCommand"),
	"job:complete":                        new("JobCompleteCommand"),
	"job:fail":                            new("JobFailCommand"),
	"job:checkpoint":                      new("JobCheckpointCommand"),
	"job:queued":                          new("JobQueuedEvent"),
	"job:cancel-requested":                new("JobCancelRequest"),
	"job:cancel":                          new("JobCancelCommand"),
	"job:conclude":                        new("JobConclusion"),
	"job:announce":                        new("JobAnnouncement"),
	"job:limits-requested":                new("InferenceLimitsRequest"),
	"job:limits-result":                   new("InferenceLimitsResult"),
	"job:limits-failed":                   nil,
	"job:status-requested":                new("JobStatusRequest"),
	"job:list-requested":                  new("JobListRequest"),
	"job:create":                          new("JobCreateCommand"),
	"job:claim":                           new("JobClaimCommand"),
	"job:status-result":                   new("JobStatusResult"),
	"job:status-failed":                   nil,
	"job:list-result":                     new("JobListResult"),
	"job:list-failed":                     nil,
	"job:created":                         new("JobCreatedResult"),
	"job:create-failed":                   nil,
	"job:claimed":                         nil,
	"job:claim-failed":                    nil,
	"job:cancel-ok":                       nil,
	"job:cancel-failed":                   new("CommandError"),
	"conversation:run-started":            nil,
	"conversation:tools-called":           nil,
	"conversation:tool-returned":          nil,
	"conversation:run-ended":              nil,
	"conversation:start-run":              new("ConversationStartRunCommand"),
	"conversation:start-run-ok":           nil,
	"conversation:start-run-failed":       new("CommandError"),
	"conversation:call-tools":             new("ConversationCallToolsCommand"),
	"conversation:call-tools-ok":          nil,
	"conversation:call-tools-failed":      new("CommandError"),
	"conversation:return-tool":            new("ConversationReturnToolCommand"),
	"conversation:return-tool-ok":         nil,
	"conversation:return-tool-failed":     new("CommandError"),
	"conversation:end-run":                new("ConversationEndRunCommand"),
	"conversation:end-run-ok":             nil,
	"conversation:end-run-failed":         new("CommandError"),
	"settings:theme-changed":              new("SettingsThemeChangedEvent"),
	"settings:line-numbers-toggled":       nil,
	"settings:locale-changed":             new("SettingsLocaleChangedEvent"),
	"settings:hover-delay-changed":        new("SettingsHoverDelayChangedEvent"),
	"weave:applied":                       nil,
	"smelt:settled":                       nil,
	"weave:rebuild":                       new("WeaveRebuildCommand"),
	"weave:rebuild-ok":                    nil,
	"weave:rebuild-failed":                nil,
	"smelt:rebuild-anchors":               new("SmeltRebuildAnchorsCommand"),
	"smelt:rebuild-anchors-ok":            nil,
	"smelt:rebuild-anchors-failed":        nil,
	"bus:resume-gap":                      nil,
	"session:joined":                      nil,
	"session:left":                        nil,
}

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
