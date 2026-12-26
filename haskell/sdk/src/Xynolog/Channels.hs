-- Generated from protocol/specs/src/bus/registry.json; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE DataKinds #-}
{-# LANGUAGE GADTs #-}
{-# LANGUAGE KindSignatures #-}
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Channels (Scope (..), ScopeArg (..), Channel (..), channelName, channelNames, globalChannels, scopedChannels, channelSchema, persistedEventTypes, persistedEventPayloads, channelSchemas, channelIsScoped, encodePayload, decodePayload, Operation (..), SomeOperation (..), allOperations, limitsOperations, operationChannels, operationReplyNames, operationFailureNames) where

import Data.Aeson (Value, parseJSON, toJSON)
import Data.Aeson.Types (parseEither)
import Data.Text (Text)
import Xynolog.Internal.Required qualified as Required
import Xynolog.Types qualified as Types

data Scope = Global | Scoped

data ScopeArg (scope :: Scope) where
  NoScope :: ScopeArg 'Global
  InScope :: Types.ResourceId -> ScopeArg 'Scoped

data Channel (scope :: Scope) payload where
  YieldCreated :: Channel 'Global Types.StoredEventResponse
  YieldCloned :: Channel 'Global Types.StoredEventResponse
  YieldUpdated :: Channel 'Global Types.StoredEventResponse
  YieldMoved :: Channel 'Global Types.StoredEventResponse
  YieldRepresentationAdded :: Channel 'Scoped Types.StoredEventResponse
  YieldRepresentationRemoved :: Channel 'Scoped Types.StoredEventResponse
  YieldTurnAdded :: Channel 'Global Types.StoredEventResponse
  YieldCreate :: Channel 'Global Types.YieldCreateCommand
  YieldClonePersist :: Channel 'Global Types.YieldClonePersistCommand
  YieldUpdate :: Channel 'Global Types.YieldUpdateCommand
  YieldClone :: Channel 'Global Types.EmptyBusPayload
  YieldCloneTokenRequested :: Channel 'Global Types.YieldCloneTokenRequest
  YieldCloneResourceRequested :: Channel 'Global Types.YieldCloneResourceRequest
  YieldCloneCreate :: Channel 'Global Types.YieldCloneCreateCommand
  YieldCreateOk :: Channel 'Global Types.YieldCreateOk
  YieldCreateFailed :: Channel 'Global Types.CommandError
  YieldClonePersistOk :: Channel 'Global Types.YieldClonePersistOk
  YieldClonePersistFailed :: Channel 'Global Types.CommandError
  YieldUpdateOk :: Channel 'Global Types.YieldUpdateOk
  YieldUpdateFailed :: Channel 'Global Types.CommandError
  YieldCloneTokenGenerated :: Channel 'Global Types.CloneResourceWithTokenResponseBusEnvelope
  YieldCloneTokenFailed :: Channel 'Global Types.CommandError
  YieldCloneResourceResult :: Channel 'Global Types.GetResourceByTokenResponseBusEnvelope
  YieldCloneResourceFailed :: Channel 'Global Types.CommandError
  YieldCloneCreated :: Channel 'Global Types.YieldCloneCreated
  YieldCloneCreateFailed :: Channel 'Global Types.CommandError
  YieldAddTurn :: Channel 'Global Types.YieldAddTurnCommand
  YieldAddTurnOk :: Channel 'Global Types.EmptyBusPayload
  YieldAddTurnFailed :: Channel 'Global Types.CommandError
  MarkAdded :: Channel 'Scoped Types.EnrichedResourceEvent
  MarkRemoved :: Channel 'Scoped Types.StoredEventResponse
  MarkBodyUpdated :: Channel 'Scoped Types.EnrichedResourceEvent
  MarkEntityTagAdded :: Channel 'Scoped Types.StoredEventResponse
  MarkEntityTagRemoved :: Channel 'Scoped Types.StoredEventResponse
  MarkArchived :: Channel 'Scoped Types.StoredEventResponse
  MarkUnarchived :: Channel 'Scoped Types.StoredEventResponse
  MarkConversationNamed :: Channel 'Global Types.StoredEventResponse
  MarkCreateRequest :: Channel 'Global Types.MarkCreateRequest
  MarkDelete :: Channel 'Global Types.MarkDeleteCommand
  MarkUpdateBody :: Channel 'Global Types.MarkUpdateBodyCommand
  MarkArchive :: Channel 'Global Types.MarkArchiveCommand
  MarkUnarchive :: Channel 'Global Types.MarkUnarchiveCommand
  MarkUpdateEntityTypes :: Channel 'Global Types.MarkUpdateEntityTypesCommand
  MarkCreateOk :: Channel 'Global Types.MarkCreateOk
  MarkCreateFailed :: Channel 'Global Types.CommandError
  MarkCommit :: Channel 'Global Types.MarkCommitCommand
  MarkCommitOk :: Channel 'Global Types.MarkCommitOk
  MarkCommitFailed :: Channel 'Global Types.CommandError
  MarkDeleteOk :: Channel 'Global Types.MarkDeleteOk
  MarkDeleteFailed :: Channel 'Global Types.CommandError
  MarkArchiveOk :: Channel 'Global Types.EmptyBusPayload
  MarkArchiveFailed :: Channel 'Global Types.CommandError
  MarkUnarchiveOk :: Channel 'Global Types.EmptyBusPayload
  MarkUnarchiveFailed :: Channel 'Global Types.CommandError
  MarkUpdateEntityTypesOk :: Channel 'Global Types.EmptyBusPayload
  MarkUpdateEntityTypesFailed :: Channel 'Global Types.CommandError
  MarkNameConversation :: Channel 'Global Types.MarkNameConversationCommand
  MarkNameConversationOk :: Channel 'Global Types.EmptyBusPayload
  MarkNameConversationFailed :: Channel 'Global Types.CommandError
  MarkBodyUpdateFailed :: Channel 'Global Types.CommandError
  MarkRequested :: Channel 'Global Types.MarkRequestedEvent
  MarkSubmit :: Channel 'Global Types.MarkSubmitEvent
  MarkDelegateTimeout :: Channel 'Global Types.MarkDelegateTimeoutEvent
  MarkCreateError :: Channel 'Global Types.ResourceErrorEvent
  MarkDeleteError :: Channel 'Global Types.ResourceErrorEvent
  BindBodyError :: Channel 'Global Types.ResourceErrorEvent
  FrameEntityTypeAdded :: Channel 'Global Types.StoredEventResponse
  FrameTagSchemaAdded :: Channel 'Global Types.StoredEventResponse
  FrameAddEntityType :: Channel 'Global Types.FrameAddEntityTypeCommand
  FrameAddTagSchema :: Channel 'Global Types.FrameAddTagSchemaCommand
  FrameEntityTypeAddOk :: Channel 'Global Types.FrameAddOk
  FrameEntityTypeAddFailed :: Channel 'Global Types.CommandError
  FrameTagSchemaAddOk :: Channel 'Global Types.FrameAddOk
  FrameTagSchemaAddFailed :: Channel 'Global Types.CommandError
  PrincipalProfiled :: Channel 'Global Types.StoredEventResponse
  PrincipalProfile :: Channel 'Global Types.PrincipalProfileCommand
  BindInitiate :: Channel 'Global Types.BindInitiateCommand
  BindUpdateBody :: Channel 'Global Types.BindUpdateBodyCommand
  BindBodyUpdated :: Channel 'Global Types.BindBodyUpdated
  BindBodyUpdateFailed :: Channel 'Global Types.CommandError
  MatchSearchRequested :: Channel 'Global Types.MatchSearchRequest
  MatchSearchResults :: Channel 'Global Types.MatchSearchResult
  MatchSearchFailed :: Channel 'Global Types.MatchSearchFailed
  MatchResourcesRequested :: Channel 'Global Types.MatchResourcesRequest
  MatchResourcesResult :: Channel 'Global Types.MatchResourcesResult
  MatchResourcesFailed :: Channel 'Global Types.CommandError
  MatchLimitsRequested :: Channel 'Global Types.InferenceLimitsRequest
  MatchLimitsResult :: Channel 'Global Types.InferenceLimitsResult
  MatchLimitsFailed :: Channel 'Global Types.CommandError
  GatherRequested :: Channel 'Global Types.GatherAnnotationRequest
  GatherComplete :: Channel 'Global Types.GatherAnnotationComplete
  GatherFailed :: Channel 'Global Types.GatherFailed
  GatherResourceRequested :: Channel 'Global Types.GatherResourceRequest
  GatherResourceComplete :: Channel 'Global Types.GatherResourceComplete
  GatherResourceFailed :: Channel 'Global Types.GatherResourceFailed
  GatherSummaryRequested :: Channel 'Global Types.GatherSummaryRequest
  GatherSummaryResult :: Channel 'Global Types.ContextualSummaryResponseBusEnvelope
  GatherSummaryFailed :: Channel 'Global Types.CommandError
  GatherReferencedByRequested :: Channel 'Global Types.GatherReferencedByRequest
  GatherReferencedByResult :: Channel 'Global Types.GatherReferencedByResult
  GatherReferencedByFailed :: Channel 'Global Types.CommandError
  GatherLimitsRequested :: Channel 'Global Types.InferenceLimitsRequest
  GatherLimitsResult :: Channel 'Global Types.InferenceLimitsResult
  GatherLimitsFailed :: Channel 'Global Types.CommandError
  BrowseResourceRequested :: Channel 'Global Types.BrowseResourceRequest
  BrowseResourceResult :: Channel 'Global Types.BrowseResourceResult
  BrowseResourceFailed :: Channel 'Global Types.CommandError
  BrowseResourcesRequested :: Channel 'Global Types.BrowseResourcesRequest
  BrowseResourcesResult :: Channel 'Global Types.BrowseResourcesResult
  BrowseResourcesFailed :: Channel 'Global Types.CommandError
  BrowseAnnotationRequested :: Channel 'Global Types.BrowseAnnotationRequest
  BrowseAnnotationResult :: Channel 'Global Types.BrowseAnnotationResult
  BrowseAnnotationFailed :: Channel 'Global Types.CommandError
  BrowseEventsRequested :: Channel 'Global Types.BrowseEventsRequest
  BrowseEventsResult :: Channel 'Global Types.BrowseEventsResult
  BrowseEventsFailed :: Channel 'Global Types.CommandError
  BrowseAnnotationHistoryRequested :: Channel 'Global Types.BrowseAnnotationHistoryRequest
  BrowseAnnotationHistoryResult :: Channel 'Global Types.BrowseAnnotationHistoryResult
  BrowseAnnotationHistoryFailed :: Channel 'Global Types.CommandError
  BrowseEntityTypesRequested :: Channel 'Global Types.BrowseEntityTypesRequest
  BrowseEntityTypesResult :: Channel 'Global Types.BrowseEntityTypesResult
  BrowseEntityTypesFailed :: Channel 'Global Types.CommandError
  BrowseTagSchemasRequested :: Channel 'Global Types.BrowseTagSchemasRequest
  BrowseTagSchemasResult :: Channel 'Global Types.BrowseTagSchemasResult
  BrowseTagSchemasFailed :: Channel 'Global Types.CommandError
  BrowseEnginesRequested :: Channel 'Global Types.BrowseEnginesRequest
  BrowseEnginesResult :: Channel 'Global Types.BrowseEnginesResult
  BrowseEnginesFailed :: Channel 'Global Types.CommandError
  BrowseProfilesRequested :: Channel 'Global Types.BrowseProfilesRequest
  BrowseProfilesResult :: Channel 'Global Types.BrowseProfilesResult
  BrowseProfilesFailed :: Channel 'Global Types.CommandError
  BrowseKbRequested :: Channel 'Global Types.BrowseKbRequest
  BrowseKbResult :: Channel 'Global Types.BrowseKbResult
  BrowseKbFailed :: Channel 'Global Types.CommandError
  BrowseDirectoryRequested :: Channel 'Global Types.BrowseDirectoryRequest
  BrowseDirectoryResult :: Channel 'Global Types.BrowseDirectoryResult
  BrowseDirectoryFailed :: Channel 'Global Types.BrowseDirectoryFailed
  BrowseConversationsRequested :: Channel 'Global Types.BrowseConversationsRequest
  BrowseConversationsResult :: Channel 'Global Types.BrowseConversationsResult
  BrowseConversationsFailed :: Channel 'Global Types.CommandError
  BrowseClick :: Channel 'Global Types.BrowseClickEvent
  BrowseResourceOpen :: Channel 'Global Types.BrowseResourceOpenEvent
  BrowseResourceViewed :: Channel 'Global Types.BrowseResourceViewedEvent
  BrowseEntityTypeClicked :: Channel 'Global Types.BrowseEntityTypeClickedEvent
  PanelToggle :: Channel 'Global Types.BrowsePanelToggleEvent
  PanelOpen :: Channel 'Global Types.BrowsePanelOpenEvent
  PanelClose :: Channel 'Global Types.EmptyBusPayload
  ShellSidebarToggle :: Channel 'Global Types.EmptyBusPayload
  TabsClose :: Channel 'Global Types.BrowseResourceCloseEvent
  TabsReorder :: Channel 'Global Types.BrowseResourceReorderEvent
  NavLinkClicked :: Channel 'Global Types.BrowseLinkClickedEvent
  NavPush :: Channel 'Global Types.BrowseRouterPushEvent
  NavExternal :: Channel 'Global Types.BrowseExternalNavigateEvent
  BeckonHover :: Channel 'Global Types.BeckonHoverEvent
  BeckonFocus :: Channel 'Global Types.BeckonFocusEvent
  BeckonSparkle :: Channel 'Global Types.BeckonSparkleEvent
  JobStarted :: Channel 'Scoped Types.StoredEventResponse
  JobAssigned :: Channel 'Scoped Types.StoredEventResponse
  JobCompleted :: Channel 'Scoped Types.StoredEventResponse
  JobFailed :: Channel 'Scoped Types.StoredEventResponse
  JobCancelled :: Channel 'Scoped Types.StoredEventResponse
  JobStart :: Channel 'Global Types.JobStartCommand
  JobAssign :: Channel 'Global Types.JobAssignCommand
  JobReportProgress :: Channel 'Global Types.JobReportProgressCommand
  JobComplete :: Channel 'Global Types.JobCompleteCommand
  JobFail :: Channel 'Global Types.JobFailCommand
  JobCheckpoint :: Channel 'Global Types.JobCheckpointCommand
  JobQueued :: Channel 'Global Types.JobQueuedEvent
  JobCancelRequested :: Channel 'Global Types.JobCancelRequest
  JobCancel :: Channel 'Global Types.JobCancelCommand
  JobConclude :: Channel 'Global Types.JobConclusion
  JobAnnounce :: Channel 'Global Types.JobAnnouncement
  JobLimitsRequested :: Channel 'Global Types.InferenceLimitsRequest
  JobLimitsResult :: Channel 'Global Types.InferenceLimitsResult
  JobLimitsFailed :: Channel 'Global Types.CommandError
  JobStatusRequested :: Channel 'Global Types.JobStatusRequest
  JobListRequested :: Channel 'Global Types.JobListRequest
  JobCreate :: Channel 'Global Types.JobCreateCommand
  JobClaim :: Channel 'Global Types.JobClaimCommand
  JobStatusResult :: Channel 'Global Types.JobStatusResult
  JobStatusFailed :: Channel 'Global Types.CommandError
  JobListResult :: Channel 'Global Types.JobListResult
  JobListFailed :: Channel 'Global Types.CommandError
  JobCreated :: Channel 'Global Types.JobCreatedResult
  JobCreateFailed :: Channel 'Global Types.CommandError
  JobClaimed :: Channel 'Global Types.JobClaimedResult
  JobClaimFailed :: Channel 'Global Types.CommandError
  JobCancelOk :: Channel 'Global Types.JobCancelResultBusEnvelope
  JobCancelFailed :: Channel 'Global Types.CommandError
  ConversationRunStarted :: Channel 'Global Types.StoredEventResponse
  ConversationToolsCalled :: Channel 'Global Types.StoredEventResponse
  ConversationToolReturned :: Channel 'Global Types.StoredEventResponse
  ConversationRunEnded :: Channel 'Global Types.StoredEventResponse
  ConversationStartRun :: Channel 'Global Types.ConversationStartRunCommand
  ConversationStartRunOk :: Channel 'Global Types.EmptyBusPayload
  ConversationStartRunFailed :: Channel 'Global Types.CommandError
  ConversationCallTools :: Channel 'Global Types.ConversationCallToolsCommand
  ConversationCallToolsOk :: Channel 'Global Types.EmptyBusPayload
  ConversationCallToolsFailed :: Channel 'Global Types.CommandError
  ConversationReturnTool :: Channel 'Global Types.ConversationReturnToolCommand
  ConversationReturnToolOk :: Channel 'Global Types.EmptyBusPayload
  ConversationReturnToolFailed :: Channel 'Global Types.CommandError
  ConversationEndRun :: Channel 'Global Types.ConversationEndRunCommand
  ConversationEndRunOk :: Channel 'Global Types.EmptyBusPayload
  ConversationEndRunFailed :: Channel 'Global Types.CommandError
  WeaveApplied :: Channel 'Global Types.WeaveApplied
  SmeltSettled :: Channel 'Global Types.SmeltSettled
  WeaveRebuild :: Channel 'Global Types.WeaveRebuildCommand
  WeaveRebuildOk :: Channel 'Global Types.EmptyBusPayload
  WeaveRebuildFailed :: Channel 'Global Types.CommandError
  SmeltRebuildAnchors :: Channel 'Global Types.SmeltRebuildAnchorsCommand
  SmeltRebuildAnchorsOk :: Channel 'Global Types.EmptyBusPayload
  SmeltRebuildAnchorsFailed :: Channel 'Global Types.CommandError
  SettingsThemeChanged :: Channel 'Global Types.SettingsThemeChangedEvent
  SettingsLineNumbersToggled :: Channel 'Global Types.EmptyBusPayload
  SettingsLocaleChanged :: Channel 'Global Types.SettingsLocaleChangedEvent
  SettingsHoverDelayChanged :: Channel 'Global Types.SettingsHoverDelayChangedEvent
  BusResumeGap :: Channel 'Global Types.BusResumeGap
  SessionJoined :: Channel 'Global Types.SessionJoinedEvent
  SessionLeft :: Channel 'Global Types.SessionLeftEvent

channelName :: Channel scope payload -> Text
channelName YieldCreated = "yield:created"
channelName YieldCloned = "yield:cloned"
channelName YieldUpdated = "yield:updated"
channelName YieldMoved = "yield:moved"
channelName YieldRepresentationAdded = "yield:representation-added"
channelName YieldRepresentationRemoved = "yield:representation-removed"
channelName YieldTurnAdded = "yield:turn-added"
channelName YieldCreate = "yield:create"
channelName YieldClonePersist = "yield:clone-persist"
channelName YieldUpdate = "yield:update"
channelName YieldClone = "yield:clone"
channelName YieldCloneTokenRequested = "yield:clone-token-requested"
channelName YieldCloneResourceRequested = "yield:clone-resource-requested"
channelName YieldCloneCreate = "yield:clone-create"
channelName YieldCreateOk = "yield:create-ok"
channelName YieldCreateFailed = "yield:create-failed"
channelName YieldClonePersistOk = "yield:clone-persist-ok"
channelName YieldClonePersistFailed = "yield:clone-persist-failed"
channelName YieldUpdateOk = "yield:update-ok"
channelName YieldUpdateFailed = "yield:update-failed"
channelName YieldCloneTokenGenerated = "yield:clone-token-generated"
channelName YieldCloneTokenFailed = "yield:clone-token-failed"
channelName YieldCloneResourceResult = "yield:clone-resource-result"
channelName YieldCloneResourceFailed = "yield:clone-resource-failed"
channelName YieldCloneCreated = "yield:clone-created"
channelName YieldCloneCreateFailed = "yield:clone-create-failed"
channelName YieldAddTurn = "yield:add-turn"
channelName YieldAddTurnOk = "yield:add-turn-ok"
channelName YieldAddTurnFailed = "yield:add-turn-failed"
channelName MarkAdded = "mark:added"
channelName MarkRemoved = "mark:removed"
channelName MarkBodyUpdated = "mark:body-updated"
channelName MarkEntityTagAdded = "mark:entity-tag-added"
channelName MarkEntityTagRemoved = "mark:entity-tag-removed"
channelName MarkArchived = "mark:archived"
channelName MarkUnarchived = "mark:unarchived"
channelName MarkConversationNamed = "mark:conversation-named"
channelName MarkCreateRequest = "mark:create-request"
channelName MarkDelete = "mark:delete"
channelName MarkUpdateBody = "mark:update-body"
channelName MarkArchive = "mark:archive"
channelName MarkUnarchive = "mark:unarchive"
channelName MarkUpdateEntityTypes = "mark:update-entity-types"
channelName MarkCreateOk = "mark:create-ok"
channelName MarkCreateFailed = "mark:create-failed"
channelName MarkCommit = "mark:commit"
channelName MarkCommitOk = "mark:commit-ok"
channelName MarkCommitFailed = "mark:commit-failed"
channelName MarkDeleteOk = "mark:delete-ok"
channelName MarkDeleteFailed = "mark:delete-failed"
channelName MarkArchiveOk = "mark:archive-ok"
channelName MarkArchiveFailed = "mark:archive-failed"
channelName MarkUnarchiveOk = "mark:unarchive-ok"
channelName MarkUnarchiveFailed = "mark:unarchive-failed"
channelName MarkUpdateEntityTypesOk = "mark:update-entity-types-ok"
channelName MarkUpdateEntityTypesFailed = "mark:update-entity-types-failed"
channelName MarkNameConversation = "mark:name-conversation"
channelName MarkNameConversationOk = "mark:name-conversation-ok"
channelName MarkNameConversationFailed = "mark:name-conversation-failed"
channelName MarkBodyUpdateFailed = "mark:body-update-failed"
channelName MarkRequested = "mark:requested"
channelName MarkSubmit = "mark:submit"
channelName MarkDelegateTimeout = "mark:delegate-timeout"
channelName MarkCreateError = "mark:create-error"
channelName MarkDeleteError = "mark:delete-error"
channelName BindBodyError = "bind:body-error"
channelName FrameEntityTypeAdded = "frame:entity-type-added"
channelName FrameTagSchemaAdded = "frame:tag-schema-added"
channelName FrameAddEntityType = "frame:add-entity-type"
channelName FrameAddTagSchema = "frame:add-tag-schema"
channelName FrameEntityTypeAddOk = "frame:entity-type-add-ok"
channelName FrameEntityTypeAddFailed = "frame:entity-type-add-failed"
channelName FrameTagSchemaAddOk = "frame:tag-schema-add-ok"
channelName FrameTagSchemaAddFailed = "frame:tag-schema-add-failed"
channelName PrincipalProfiled = "principal:profiled"
channelName PrincipalProfile = "principal:profile"
channelName BindInitiate = "bind:initiate"
channelName BindUpdateBody = "bind:update-body"
channelName BindBodyUpdated = "bind:body-updated"
channelName BindBodyUpdateFailed = "bind:body-update-failed"
channelName MatchSearchRequested = "match:search-requested"
channelName MatchSearchResults = "match:search-results"
channelName MatchSearchFailed = "match:search-failed"
channelName MatchResourcesRequested = "match:resources-requested"
channelName MatchResourcesResult = "match:resources-result"
channelName MatchResourcesFailed = "match:resources-failed"
channelName MatchLimitsRequested = "match:limits-requested"
channelName MatchLimitsResult = "match:limits-result"
channelName MatchLimitsFailed = "match:limits-failed"
channelName GatherRequested = "gather:requested"
channelName GatherComplete = "gather:complete"
channelName GatherFailed = "gather:failed"
channelName GatherResourceRequested = "gather:resource-requested"
channelName GatherResourceComplete = "gather:resource-complete"
channelName GatherResourceFailed = "gather:resource-failed"
channelName GatherSummaryRequested = "gather:summary-requested"
channelName GatherSummaryResult = "gather:summary-result"
channelName GatherSummaryFailed = "gather:summary-failed"
channelName GatherReferencedByRequested = "gather:referenced-by-requested"
channelName GatherReferencedByResult = "gather:referenced-by-result"
channelName GatherReferencedByFailed = "gather:referenced-by-failed"
channelName GatherLimitsRequested = "gather:limits-requested"
channelName GatherLimitsResult = "gather:limits-result"
channelName GatherLimitsFailed = "gather:limits-failed"
channelName BrowseResourceRequested = "browse:resource-requested"
channelName BrowseResourceResult = "browse:resource-result"
channelName BrowseResourceFailed = "browse:resource-failed"
channelName BrowseResourcesRequested = "browse:resources-requested"
channelName BrowseResourcesResult = "browse:resources-result"
channelName BrowseResourcesFailed = "browse:resources-failed"
channelName BrowseAnnotationRequested = "browse:annotation-requested"
channelName BrowseAnnotationResult = "browse:annotation-result"
channelName BrowseAnnotationFailed = "browse:annotation-failed"
channelName BrowseEventsRequested = "browse:events-requested"
channelName BrowseEventsResult = "browse:events-result"
channelName BrowseEventsFailed = "browse:events-failed"
channelName BrowseAnnotationHistoryRequested = "browse:annotation-history-requested"
channelName BrowseAnnotationHistoryResult = "browse:annotation-history-result"
channelName BrowseAnnotationHistoryFailed = "browse:annotation-history-failed"
channelName BrowseEntityTypesRequested = "browse:entity-types-requested"
channelName BrowseEntityTypesResult = "browse:entity-types-result"
channelName BrowseEntityTypesFailed = "browse:entity-types-failed"
channelName BrowseTagSchemasRequested = "browse:tag-schemas-requested"
channelName BrowseTagSchemasResult = "browse:tag-schemas-result"
channelName BrowseTagSchemasFailed = "browse:tag-schemas-failed"
channelName BrowseEnginesRequested = "browse:engines-requested"
channelName BrowseEnginesResult = "browse:engines-result"
channelName BrowseEnginesFailed = "browse:engines-failed"
channelName BrowseProfilesRequested = "browse:profiles-requested"
channelName BrowseProfilesResult = "browse:profiles-result"
channelName BrowseProfilesFailed = "browse:profiles-failed"
channelName BrowseKbRequested = "browse:kb-requested"
channelName BrowseKbResult = "browse:kb-result"
channelName BrowseKbFailed = "browse:kb-failed"
channelName BrowseDirectoryRequested = "browse:directory-requested"
channelName BrowseDirectoryResult = "browse:directory-result"
channelName BrowseDirectoryFailed = "browse:directory-failed"
channelName BrowseConversationsRequested = "browse:conversations-requested"
channelName BrowseConversationsResult = "browse:conversations-result"
channelName BrowseConversationsFailed = "browse:conversations-failed"
channelName BrowseClick = "browse:click"
channelName BrowseResourceOpen = "browse:resource-open"
channelName BrowseResourceViewed = "browse:resource-viewed"
channelName BrowseEntityTypeClicked = "browse:entity-type-clicked"
channelName PanelToggle = "panel:toggle"
channelName PanelOpen = "panel:open"
channelName PanelClose = "panel:close"
channelName ShellSidebarToggle = "shell:sidebar-toggle"
channelName TabsClose = "tabs:close"
channelName TabsReorder = "tabs:reorder"
channelName NavLinkClicked = "nav:link-clicked"
channelName NavPush = "nav:push"
channelName NavExternal = "nav:external"
channelName BeckonHover = "beckon:hover"
channelName BeckonFocus = "beckon:focus"
channelName BeckonSparkle = "beckon:sparkle"
channelName JobStarted = "job:started"
channelName JobAssigned = "job:assigned"
channelName JobCompleted = "job:completed"
channelName JobFailed = "job:failed"
channelName JobCancelled = "job:cancelled"
channelName JobStart = "job:start"
channelName JobAssign = "job:assign"
channelName JobReportProgress = "job:report-progress"
channelName JobComplete = "job:complete"
channelName JobFail = "job:fail"
channelName JobCheckpoint = "job:checkpoint"
channelName JobQueued = "job:queued"
channelName JobCancelRequested = "job:cancel-requested"
channelName JobCancel = "job:cancel"
channelName JobConclude = "job:conclude"
channelName JobAnnounce = "job:announce"
channelName JobLimitsRequested = "job:limits-requested"
channelName JobLimitsResult = "job:limits-result"
channelName JobLimitsFailed = "job:limits-failed"
channelName JobStatusRequested = "job:status-requested"
channelName JobListRequested = "job:list-requested"
channelName JobCreate = "job:create"
channelName JobClaim = "job:claim"
channelName JobStatusResult = "job:status-result"
channelName JobStatusFailed = "job:status-failed"
channelName JobListResult = "job:list-result"
channelName JobListFailed = "job:list-failed"
channelName JobCreated = "job:created"
channelName JobCreateFailed = "job:create-failed"
channelName JobClaimed = "job:claimed"
channelName JobClaimFailed = "job:claim-failed"
channelName JobCancelOk = "job:cancel-ok"
channelName JobCancelFailed = "job:cancel-failed"
channelName ConversationRunStarted = "conversation:run-started"
channelName ConversationToolsCalled = "conversation:tools-called"
channelName ConversationToolReturned = "conversation:tool-returned"
channelName ConversationRunEnded = "conversation:run-ended"
channelName ConversationStartRun = "conversation:start-run"
channelName ConversationStartRunOk = "conversation:start-run-ok"
channelName ConversationStartRunFailed = "conversation:start-run-failed"
channelName ConversationCallTools = "conversation:call-tools"
channelName ConversationCallToolsOk = "conversation:call-tools-ok"
channelName ConversationCallToolsFailed = "conversation:call-tools-failed"
channelName ConversationReturnTool = "conversation:return-tool"
channelName ConversationReturnToolOk = "conversation:return-tool-ok"
channelName ConversationReturnToolFailed = "conversation:return-tool-failed"
channelName ConversationEndRun = "conversation:end-run"
channelName ConversationEndRunOk = "conversation:end-run-ok"
channelName ConversationEndRunFailed = "conversation:end-run-failed"
channelName WeaveApplied = "weave:applied"
channelName SmeltSettled = "smelt:settled"
channelName WeaveRebuild = "weave:rebuild"
channelName WeaveRebuildOk = "weave:rebuild-ok"
channelName WeaveRebuildFailed = "weave:rebuild-failed"
channelName SmeltRebuildAnchors = "smelt:rebuild-anchors"
channelName SmeltRebuildAnchorsOk = "smelt:rebuild-anchors-ok"
channelName SmeltRebuildAnchorsFailed = "smelt:rebuild-anchors-failed"
channelName SettingsThemeChanged = "settings:theme-changed"
channelName SettingsLineNumbersToggled = "settings:line-numbers-toggled"
channelName SettingsLocaleChanged = "settings:locale-changed"
channelName SettingsHoverDelayChanged = "settings:hover-delay-changed"
channelName BusResumeGap = "bus:resume-gap"
channelName SessionJoined = "session:joined"
channelName SessionLeft = "session:left"

channelNames :: [Text]
channelNames = ["yield:created", "yield:cloned", "yield:updated", "yield:moved", "yield:representation-added", "yield:representation-removed", "yield:turn-added", "yield:create", "yield:clone-persist", "yield:update", "yield:clone", "yield:clone-token-requested", "yield:clone-resource-requested", "yield:clone-create", "yield:create-ok", "yield:create-failed", "yield:clone-persist-ok", "yield:clone-persist-failed", "yield:update-ok", "yield:update-failed", "yield:clone-token-generated", "yield:clone-token-failed", "yield:clone-resource-result", "yield:clone-resource-failed", "yield:clone-created", "yield:clone-create-failed", "yield:add-turn", "yield:add-turn-ok", "yield:add-turn-failed", "mark:added", "mark:removed", "mark:body-updated", "mark:entity-tag-added", "mark:entity-tag-removed", "mark:archived", "mark:unarchived", "mark:conversation-named", "mark:create-request", "mark:delete", "mark:update-body", "mark:archive", "mark:unarchive", "mark:update-entity-types", "mark:create-ok", "mark:create-failed", "mark:commit", "mark:commit-ok", "mark:commit-failed", "mark:delete-ok", "mark:delete-failed", "mark:archive-ok", "mark:archive-failed", "mark:unarchive-ok", "mark:unarchive-failed", "mark:update-entity-types-ok", "mark:update-entity-types-failed", "mark:name-conversation", "mark:name-conversation-ok", "mark:name-conversation-failed", "mark:body-update-failed", "mark:requested", "mark:submit", "mark:delegate-timeout", "mark:create-error", "mark:delete-error", "bind:body-error", "frame:entity-type-added", "frame:tag-schema-added", "frame:add-entity-type", "frame:add-tag-schema", "frame:entity-type-add-ok", "frame:entity-type-add-failed", "frame:tag-schema-add-ok", "frame:tag-schema-add-failed", "principal:profiled", "principal:profile", "bind:initiate", "bind:update-body", "bind:body-updated", "bind:body-update-failed", "match:search-requested", "match:search-results", "match:search-failed", "match:resources-requested", "match:resources-result", "match:resources-failed", "match:limits-requested", "match:limits-result", "match:limits-failed", "gather:requested", "gather:complete", "gather:failed", "gather:resource-requested", "gather:resource-complete", "gather:resource-failed", "gather:summary-requested", "gather:summary-result", "gather:summary-failed", "gather:referenced-by-requested", "gather:referenced-by-result", "gather:referenced-by-failed", "gather:limits-requested", "gather:limits-result", "gather:limits-failed", "browse:resource-requested", "browse:resource-result", "browse:resource-failed", "browse:resources-requested", "browse:resources-result", "browse:resources-failed", "browse:annotation-requested", "browse:annotation-result", "browse:annotation-failed", "browse:events-requested", "browse:events-result", "browse:events-failed", "browse:annotation-history-requested", "browse:annotation-history-result", "browse:annotation-history-failed", "browse:entity-types-requested", "browse:entity-types-result", "browse:entity-types-failed", "browse:tag-schemas-requested", "browse:tag-schemas-result", "browse:tag-schemas-failed", "browse:engines-requested", "browse:engines-result", "browse:engines-failed", "browse:profiles-requested", "browse:profiles-result", "browse:profiles-failed", "browse:kb-requested", "browse:kb-result", "browse:kb-failed", "browse:directory-requested", "browse:directory-result", "browse:directory-failed", "browse:conversations-requested", "browse:conversations-result", "browse:conversations-failed", "browse:click", "browse:resource-open", "browse:resource-viewed", "browse:entity-type-clicked", "panel:toggle", "panel:open", "panel:close", "shell:sidebar-toggle", "tabs:close", "tabs:reorder", "nav:link-clicked", "nav:push", "nav:external", "beckon:hover", "beckon:focus", "beckon:sparkle", "job:started", "job:assigned", "job:completed", "job:failed", "job:cancelled", "job:start", "job:assign", "job:report-progress", "job:complete", "job:fail", "job:checkpoint", "job:queued", "job:cancel-requested", "job:cancel", "job:conclude", "job:announce", "job:limits-requested", "job:limits-result", "job:limits-failed", "job:status-requested", "job:list-requested", "job:create", "job:claim", "job:status-result", "job:status-failed", "job:list-result", "job:list-failed", "job:created", "job:create-failed", "job:claimed", "job:claim-failed", "job:cancel-ok", "job:cancel-failed", "conversation:run-started", "conversation:tools-called", "conversation:tool-returned", "conversation:run-ended", "conversation:start-run", "conversation:start-run-ok", "conversation:start-run-failed", "conversation:call-tools", "conversation:call-tools-ok", "conversation:call-tools-failed", "conversation:return-tool", "conversation:return-tool-ok", "conversation:return-tool-failed", "conversation:end-run", "conversation:end-run-ok", "conversation:end-run-failed", "weave:applied", "smelt:settled", "weave:rebuild", "weave:rebuild-ok", "weave:rebuild-failed", "smelt:rebuild-anchors", "smelt:rebuild-anchors-ok", "smelt:rebuild-anchors-failed", "settings:theme-changed", "settings:line-numbers-toggled", "settings:locale-changed", "settings:hover-delay-changed", "bus:resume-gap", "session:joined", "session:left"]

globalChannels :: [Text]
globalChannels = ["job:report-progress", "job:complete", "job:fail", "job:conclude", "job:announce", "smelt:settled", "frame:entity-type-added", "frame:tag-schema-added", "yield:created", "yield:updated", "yield:cloned", "yield:moved", "beckon:focus", "beckon:sparkle", "bus:resume-gap", "browse:resource-open", "browse:resource-viewed", "session:joined", "session:left", "browse:click", "yield:turn-added", "mark:conversation-named", "conversation:run-started", "conversation:run-ended", "bind:body-updated", "bind:body-update-failed", "browse:resource-result", "browse:resource-failed", "browse:resources-result", "browse:resources-failed", "browse:annotation-result", "browse:annotation-failed", "browse:annotation-history-result", "browse:annotation-history-failed", "browse:events-result", "browse:events-failed", "browse:entity-types-result", "browse:entity-types-failed", "browse:tag-schemas-result", "browse:tag-schemas-failed", "browse:engines-result", "browse:engines-failed", "browse:profiles-result", "browse:profiles-failed", "browse:kb-result", "browse:kb-failed", "browse:directory-result", "browse:directory-failed", "browse:conversations-result", "browse:conversations-failed", "frame:entity-type-add-ok", "frame:entity-type-add-failed", "frame:tag-schema-add-ok", "frame:tag-schema-add-failed", "gather:complete", "gather:failed", "gather:resource-complete", "gather:resource-failed", "gather:summary-result", "gather:summary-failed", "gather:referenced-by-result", "gather:referenced-by-failed", "gather:limits-result", "gather:limits-failed", "job:created", "job:create-failed", "job:status-result", "job:status-failed", "job:list-result", "job:list-failed", "job:limits-result", "job:limits-failed", "job:cancel-ok", "job:cancel-failed", "job:claimed", "job:claim-failed", "conversation:start-run-ok", "conversation:start-run-failed", "conversation:call-tools-ok", "conversation:call-tools-failed", "conversation:return-tool-ok", "conversation:return-tool-failed", "conversation:end-run-ok", "conversation:end-run-failed", "mark:create-ok", "mark:create-failed", "mark:commit-ok", "mark:commit-failed", "mark:delete-ok", "mark:delete-failed", "mark:archive-ok", "mark:archive-failed", "mark:unarchive-ok", "mark:unarchive-failed", "mark:update-entity-types-ok", "mark:update-entity-types-failed", "mark:name-conversation-ok", "mark:name-conversation-failed", "match:search-results", "match:search-failed", "match:resources-result", "match:resources-failed", "match:limits-result", "match:limits-failed", "weave:rebuild-ok", "weave:rebuild-failed", "smelt:rebuild-anchors-ok", "smelt:rebuild-anchors-failed", "yield:create-ok", "yield:create-failed", "yield:clone-persist-ok", "yield:clone-persist-failed", "yield:update-ok", "yield:update-failed", "yield:clone-created", "yield:clone-create-failed", "yield:clone-resource-result", "yield:clone-resource-failed", "yield:clone-token-generated", "yield:clone-token-failed", "yield:add-turn-ok", "yield:add-turn-failed"]

scopedChannels :: [Text]
scopedChannels = ["mark:body-updated", "yield:representation-added", "yield:representation-removed", "mark:added", "mark:removed", "mark:entity-tag-added", "mark:entity-tag-removed", "mark:archived", "mark:unarchived", "job:started", "job:assigned", "job:completed", "job:failed", "job:cancelled"]

channelSchema :: Channel scope payload -> Text
channelSchema YieldCreated = "StoredEventResponse"
channelSchema YieldCloned = "StoredEventResponse"
channelSchema YieldUpdated = "StoredEventResponse"
channelSchema YieldMoved = "StoredEventResponse"
channelSchema YieldRepresentationAdded = "StoredEventResponse"
channelSchema YieldRepresentationRemoved = "StoredEventResponse"
channelSchema YieldTurnAdded = "StoredEventResponse"
channelSchema YieldCreate = "YieldCreateCommand"
channelSchema YieldClonePersist = "YieldClonePersistCommand"
channelSchema YieldUpdate = "YieldUpdateCommand"
channelSchema YieldClone = "EmptyBusPayload"
channelSchema YieldCloneTokenRequested = "YieldCloneTokenRequest"
channelSchema YieldCloneResourceRequested = "YieldCloneResourceRequest"
channelSchema YieldCloneCreate = "YieldCloneCreateCommand"
channelSchema YieldCreateOk = "YieldCreateOk"
channelSchema YieldCreateFailed = "CommandError"
channelSchema YieldClonePersistOk = "YieldClonePersistOk"
channelSchema YieldClonePersistFailed = "CommandError"
channelSchema YieldUpdateOk = "YieldUpdateOk"
channelSchema YieldUpdateFailed = "CommandError"
channelSchema YieldCloneTokenGenerated = "CloneResourceWithTokenResponseBusEnvelope"
channelSchema YieldCloneTokenFailed = "CommandError"
channelSchema YieldCloneResourceResult = "GetResourceByTokenResponseBusEnvelope"
channelSchema YieldCloneResourceFailed = "CommandError"
channelSchema YieldCloneCreated = "YieldCloneCreated"
channelSchema YieldCloneCreateFailed = "CommandError"
channelSchema YieldAddTurn = "YieldAddTurnCommand"
channelSchema YieldAddTurnOk = "EmptyBusPayload"
channelSchema YieldAddTurnFailed = "CommandError"
channelSchema MarkAdded = "EnrichedResourceEvent"
channelSchema MarkRemoved = "StoredEventResponse"
channelSchema MarkBodyUpdated = "EnrichedResourceEvent"
channelSchema MarkEntityTagAdded = "StoredEventResponse"
channelSchema MarkEntityTagRemoved = "StoredEventResponse"
channelSchema MarkArchived = "StoredEventResponse"
channelSchema MarkUnarchived = "StoredEventResponse"
channelSchema MarkConversationNamed = "StoredEventResponse"
channelSchema MarkCreateRequest = "MarkCreateRequest"
channelSchema MarkDelete = "MarkDeleteCommand"
channelSchema MarkUpdateBody = "MarkUpdateBodyCommand"
channelSchema MarkArchive = "MarkArchiveCommand"
channelSchema MarkUnarchive = "MarkUnarchiveCommand"
channelSchema MarkUpdateEntityTypes = "MarkUpdateEntityTypesCommand"
channelSchema MarkCreateOk = "MarkCreateOk"
channelSchema MarkCreateFailed = "CommandError"
channelSchema MarkCommit = "MarkCommitCommand"
channelSchema MarkCommitOk = "MarkCommitOk"
channelSchema MarkCommitFailed = "CommandError"
channelSchema MarkDeleteOk = "MarkDeleteOk"
channelSchema MarkDeleteFailed = "CommandError"
channelSchema MarkArchiveOk = "EmptyBusPayload"
channelSchema MarkArchiveFailed = "CommandError"
channelSchema MarkUnarchiveOk = "EmptyBusPayload"
channelSchema MarkUnarchiveFailed = "CommandError"
channelSchema MarkUpdateEntityTypesOk = "EmptyBusPayload"
channelSchema MarkUpdateEntityTypesFailed = "CommandError"
channelSchema MarkNameConversation = "MarkNameConversationCommand"
channelSchema MarkNameConversationOk = "EmptyBusPayload"
channelSchema MarkNameConversationFailed = "CommandError"
channelSchema MarkBodyUpdateFailed = "CommandError"
channelSchema MarkRequested = "MarkRequestedEvent"
channelSchema MarkSubmit = "MarkSubmitEvent"
channelSchema MarkDelegateTimeout = "MarkDelegateTimeoutEvent"
channelSchema MarkCreateError = "ResourceErrorEvent"
channelSchema MarkDeleteError = "ResourceErrorEvent"
channelSchema BindBodyError = "ResourceErrorEvent"
channelSchema FrameEntityTypeAdded = "StoredEventResponse"
channelSchema FrameTagSchemaAdded = "StoredEventResponse"
channelSchema FrameAddEntityType = "FrameAddEntityTypeCommand"
channelSchema FrameAddTagSchema = "FrameAddTagSchemaCommand"
channelSchema FrameEntityTypeAddOk = "FrameAddOk"
channelSchema FrameEntityTypeAddFailed = "CommandError"
channelSchema FrameTagSchemaAddOk = "FrameAddOk"
channelSchema FrameTagSchemaAddFailed = "CommandError"
channelSchema PrincipalProfiled = "StoredEventResponse"
channelSchema PrincipalProfile = "PrincipalProfileCommand"
channelSchema BindInitiate = "BindInitiateCommand"
channelSchema BindUpdateBody = "BindUpdateBodyCommand"
channelSchema BindBodyUpdated = "BindBodyUpdated"
channelSchema BindBodyUpdateFailed = "CommandError"
channelSchema MatchSearchRequested = "MatchSearchRequest"
channelSchema MatchSearchResults = "MatchSearchResult"
channelSchema MatchSearchFailed = "MatchSearchFailed"
channelSchema MatchResourcesRequested = "MatchResourcesRequest"
channelSchema MatchResourcesResult = "MatchResourcesResult"
channelSchema MatchResourcesFailed = "CommandError"
channelSchema MatchLimitsRequested = "InferenceLimitsRequest"
channelSchema MatchLimitsResult = "InferenceLimitsResult"
channelSchema MatchLimitsFailed = "CommandError"
channelSchema GatherRequested = "GatherAnnotationRequest"
channelSchema GatherComplete = "GatherAnnotationComplete"
channelSchema GatherFailed = "GatherFailed"
channelSchema GatherResourceRequested = "GatherResourceRequest"
channelSchema GatherResourceComplete = "GatherResourceComplete"
channelSchema GatherResourceFailed = "GatherResourceFailed"
channelSchema GatherSummaryRequested = "GatherSummaryRequest"
channelSchema GatherSummaryResult = "ContextualSummaryResponseBusEnvelope"
channelSchema GatherSummaryFailed = "CommandError"
channelSchema GatherReferencedByRequested = "GatherReferencedByRequest"
channelSchema GatherReferencedByResult = "GatherReferencedByResult"
channelSchema GatherReferencedByFailed = "CommandError"
channelSchema GatherLimitsRequested = "InferenceLimitsRequest"
channelSchema GatherLimitsResult = "InferenceLimitsResult"
channelSchema GatherLimitsFailed = "CommandError"
channelSchema BrowseResourceRequested = "BrowseResourceRequest"
channelSchema BrowseResourceResult = "BrowseResourceResult"
channelSchema BrowseResourceFailed = "CommandError"
channelSchema BrowseResourcesRequested = "BrowseResourcesRequest"
channelSchema BrowseResourcesResult = "BrowseResourcesResult"
channelSchema BrowseResourcesFailed = "CommandError"
channelSchema BrowseAnnotationRequested = "BrowseAnnotationRequest"
channelSchema BrowseAnnotationResult = "BrowseAnnotationResult"
channelSchema BrowseAnnotationFailed = "CommandError"
channelSchema BrowseEventsRequested = "BrowseEventsRequest"
channelSchema BrowseEventsResult = "BrowseEventsResult"
channelSchema BrowseEventsFailed = "CommandError"
channelSchema BrowseAnnotationHistoryRequested = "BrowseAnnotationHistoryRequest"
channelSchema BrowseAnnotationHistoryResult = "BrowseAnnotationHistoryResult"
channelSchema BrowseAnnotationHistoryFailed = "CommandError"
channelSchema BrowseEntityTypesRequested = "BrowseEntityTypesRequest"
channelSchema BrowseEntityTypesResult = "BrowseEntityTypesResult"
channelSchema BrowseEntityTypesFailed = "CommandError"
channelSchema BrowseTagSchemasRequested = "BrowseTagSchemasRequest"
channelSchema BrowseTagSchemasResult = "BrowseTagSchemasResult"
channelSchema BrowseTagSchemasFailed = "CommandError"
channelSchema BrowseEnginesRequested = "BrowseEnginesRequest"
channelSchema BrowseEnginesResult = "BrowseEnginesResult"
channelSchema BrowseEnginesFailed = "CommandError"
channelSchema BrowseProfilesRequested = "BrowseProfilesRequest"
channelSchema BrowseProfilesResult = "BrowseProfilesResult"
channelSchema BrowseProfilesFailed = "CommandError"
channelSchema BrowseKbRequested = "BrowseKbRequest"
channelSchema BrowseKbResult = "BrowseKbResult"
channelSchema BrowseKbFailed = "CommandError"
channelSchema BrowseDirectoryRequested = "BrowseDirectoryRequest"
channelSchema BrowseDirectoryResult = "BrowseDirectoryResult"
channelSchema BrowseDirectoryFailed = "BrowseDirectoryFailed"
channelSchema BrowseConversationsRequested = "BrowseConversationsRequest"
channelSchema BrowseConversationsResult = "BrowseConversationsResult"
channelSchema BrowseConversationsFailed = "CommandError"
channelSchema BrowseClick = "BrowseClickEvent"
channelSchema BrowseResourceOpen = "BrowseResourceOpenEvent"
channelSchema BrowseResourceViewed = "BrowseResourceViewedEvent"
channelSchema BrowseEntityTypeClicked = "BrowseEntityTypeClickedEvent"
channelSchema PanelToggle = "BrowsePanelToggleEvent"
channelSchema PanelOpen = "BrowsePanelOpenEvent"
channelSchema PanelClose = "EmptyBusPayload"
channelSchema ShellSidebarToggle = "EmptyBusPayload"
channelSchema TabsClose = "BrowseResourceCloseEvent"
channelSchema TabsReorder = "BrowseResourceReorderEvent"
channelSchema NavLinkClicked = "BrowseLinkClickedEvent"
channelSchema NavPush = "BrowseRouterPushEvent"
channelSchema NavExternal = "BrowseExternalNavigateEvent"
channelSchema BeckonHover = "BeckonHoverEvent"
channelSchema BeckonFocus = "BeckonFocusEvent"
channelSchema BeckonSparkle = "BeckonSparkleEvent"
channelSchema JobStarted = "StoredEventResponse"
channelSchema JobAssigned = "StoredEventResponse"
channelSchema JobCompleted = "StoredEventResponse"
channelSchema JobFailed = "StoredEventResponse"
channelSchema JobCancelled = "StoredEventResponse"
channelSchema JobStart = "JobStartCommand"
channelSchema JobAssign = "JobAssignCommand"
channelSchema JobReportProgress = "JobReportProgressCommand"
channelSchema JobComplete = "JobCompleteCommand"
channelSchema JobFail = "JobFailCommand"
channelSchema JobCheckpoint = "JobCheckpointCommand"
channelSchema JobQueued = "JobQueuedEvent"
channelSchema JobCancelRequested = "JobCancelRequest"
channelSchema JobCancel = "JobCancelCommand"
channelSchema JobConclude = "JobConclusion"
channelSchema JobAnnounce = "JobAnnouncement"
channelSchema JobLimitsRequested = "InferenceLimitsRequest"
channelSchema JobLimitsResult = "InferenceLimitsResult"
channelSchema JobLimitsFailed = "CommandError"
channelSchema JobStatusRequested = "JobStatusRequest"
channelSchema JobListRequested = "JobListRequest"
channelSchema JobCreate = "JobCreateCommand"
channelSchema JobClaim = "JobClaimCommand"
channelSchema JobStatusResult = "JobStatusResult"
channelSchema JobStatusFailed = "CommandError"
channelSchema JobListResult = "JobListResult"
channelSchema JobListFailed = "CommandError"
channelSchema JobCreated = "JobCreatedResult"
channelSchema JobCreateFailed = "CommandError"
channelSchema JobClaimed = "JobClaimedResult"
channelSchema JobClaimFailed = "CommandError"
channelSchema JobCancelOk = "JobCancelResultBusEnvelope"
channelSchema JobCancelFailed = "CommandError"
channelSchema ConversationRunStarted = "StoredEventResponse"
channelSchema ConversationToolsCalled = "StoredEventResponse"
channelSchema ConversationToolReturned = "StoredEventResponse"
channelSchema ConversationRunEnded = "StoredEventResponse"
channelSchema ConversationStartRun = "ConversationStartRunCommand"
channelSchema ConversationStartRunOk = "EmptyBusPayload"
channelSchema ConversationStartRunFailed = "CommandError"
channelSchema ConversationCallTools = "ConversationCallToolsCommand"
channelSchema ConversationCallToolsOk = "EmptyBusPayload"
channelSchema ConversationCallToolsFailed = "CommandError"
channelSchema ConversationReturnTool = "ConversationReturnToolCommand"
channelSchema ConversationReturnToolOk = "EmptyBusPayload"
channelSchema ConversationReturnToolFailed = "CommandError"
channelSchema ConversationEndRun = "ConversationEndRunCommand"
channelSchema ConversationEndRunOk = "EmptyBusPayload"
channelSchema ConversationEndRunFailed = "CommandError"
channelSchema WeaveApplied = "WeaveApplied"
channelSchema SmeltSettled = "SmeltSettled"
channelSchema WeaveRebuild = "WeaveRebuildCommand"
channelSchema WeaveRebuildOk = "EmptyBusPayload"
channelSchema WeaveRebuildFailed = "CommandError"
channelSchema SmeltRebuildAnchors = "SmeltRebuildAnchorsCommand"
channelSchema SmeltRebuildAnchorsOk = "EmptyBusPayload"
channelSchema SmeltRebuildAnchorsFailed = "CommandError"
channelSchema SettingsThemeChanged = "SettingsThemeChangedEvent"
channelSchema SettingsLineNumbersToggled = "EmptyBusPayload"
channelSchema SettingsLocaleChanged = "SettingsLocaleChangedEvent"
channelSchema SettingsHoverDelayChanged = "SettingsHoverDelayChangedEvent"
channelSchema BusResumeGap = "BusResumeGap"
channelSchema SessionJoined = "SessionJoinedEvent"
channelSchema SessionLeft = "SessionLeftEvent"

persistedEventTypes :: [Text]
persistedEventTypes = ["yield:created", "yield:cloned", "yield:updated", "yield:moved", "yield:representation-added", "yield:representation-removed", "yield:turn-added", "mark:added", "mark:removed", "mark:body-updated", "mark:entity-tag-added", "mark:entity-tag-removed", "mark:archived", "mark:unarchived", "mark:conversation-named", "frame:entity-type-added", "frame:tag-schema-added", "principal:profiled", "job:started", "job:assigned", "job:completed", "job:failed", "job:cancelled", "conversation:run-started", "conversation:tools-called", "conversation:tool-returned", "conversation:run-ended"]

-- | Each event of the record, by its type, and the component schema of the payload it carries.
persistedEventPayloads :: [(Text, Text)]
persistedEventPayloads = [("yield:created", "ResourceCreatedPayload"), ("yield:cloned", "ResourceClonedPayload"), ("yield:updated", "ResourceUpdatedPayload"), ("yield:moved", "ResourceMovedPayload"), ("yield:representation-added", "RepresentationAddedPayload"), ("yield:representation-removed", "RepresentationRemovedPayload"), ("yield:turn-added", "TurnAddedPayload"), ("mark:added", "AnnotationAddedPayload"), ("mark:removed", "AnnotationRemovedPayload"), ("mark:body-updated", "AnnotationBodyUpdatedPayload"), ("mark:entity-tag-added", "EntityTagChangedPayload"), ("mark:entity-tag-removed", "EntityTagChangedPayload"), ("mark:archived", "ResourceArchivedPayload"), ("mark:unarchived", "ResourceUnarchivedPayload"), ("mark:conversation-named", "ConversationNamedPayload"), ("frame:entity-type-added", "EntityTypeAddedPayload"), ("frame:tag-schema-added", "TagSchemaAddedPayload"), ("principal:profiled", "PrincipalProfiledPayload"), ("job:started", "JobStartedPayload"), ("job:assigned", "JobAssignedPayload"), ("job:completed", "JobCompletedPayload"), ("job:failed", "JobFailedPayload"), ("job:cancelled", "JobCancelledPayload"), ("conversation:run-started", "RunStartedPayload"), ("conversation:tools-called", "ToolsCalledPayload"), ("conversation:tool-returned", "ToolReturnedPayload"), ("conversation:run-ended", "RunEndedPayload")]

-- | Each channel, by its name, and the component schema the gateway validates a payload emitted on it against: Nothing where it validates none. Not channelSchema, which names the component a channel's payload is read as.
channelSchemas :: [(Text, Maybe Text)]
channelSchemas = [("yield:created", Nothing), ("yield:cloned", Nothing), ("yield:updated", Nothing), ("yield:moved", Nothing), ("yield:representation-added", Nothing), ("yield:representation-removed", Nothing), ("yield:turn-added", Nothing), ("yield:create", Just "YieldCreateCommand"), ("yield:clone-persist", Just "YieldClonePersistCommand"), ("yield:update", Just "YieldUpdateCommand"), ("yield:clone", Nothing), ("yield:clone-token-requested", Just "YieldCloneTokenRequest"), ("yield:clone-resource-requested", Just "YieldCloneResourceRequest"), ("yield:clone-create", Just "YieldCloneCreateCommand"), ("yield:create-ok", Just "YieldCreateOk"), ("yield:create-failed", Just "CommandError"), ("yield:clone-persist-ok", Just "YieldClonePersistOk"), ("yield:clone-persist-failed", Nothing), ("yield:update-ok", Just "YieldUpdateOk"), ("yield:update-failed", Nothing), ("yield:clone-token-generated", Nothing), ("yield:clone-token-failed", Nothing), ("yield:clone-resource-result", Nothing), ("yield:clone-resource-failed", Nothing), ("yield:clone-created", Just "YieldCloneCreated"), ("yield:clone-create-failed", Nothing), ("yield:add-turn", Just "YieldAddTurnCommand"), ("yield:add-turn-ok", Nothing), ("yield:add-turn-failed", Just "CommandError"), ("mark:added", Nothing), ("mark:removed", Nothing), ("mark:body-updated", Nothing), ("mark:entity-tag-added", Nothing), ("mark:entity-tag-removed", Nothing), ("frame:entity-type-added", Nothing), ("frame:tag-schema-added", Nothing), ("mark:archived", Nothing), ("mark:unarchived", Nothing), ("mark:conversation-named", Nothing), ("mark:create-request", Just "MarkCreateRequest"), ("mark:delete", Just "MarkDeleteCommand"), ("mark:update-body", Just "MarkUpdateBodyCommand"), ("mark:archive", Just "MarkArchiveCommand"), ("mark:unarchive", Just "MarkUnarchiveCommand"), ("mark:update-entity-types", Just "MarkUpdateEntityTypesCommand"), ("frame:add-entity-type", Just "FrameAddEntityTypeCommand"), ("frame:add-tag-schema", Just "FrameAddTagSchemaCommand"), ("mark:create-ok", Just "MarkCreateOk"), ("mark:create-failed", Just "CommandError"), ("mark:commit", Just "MarkCommitCommand"), ("mark:commit-ok", Just "MarkCommitOk"), ("mark:commit-failed", Just "CommandError"), ("mark:delete-ok", Just "MarkDeleteOk"), ("mark:delete-failed", Just "CommandError"), ("mark:archive-ok", Nothing), ("mark:archive-failed", Just "CommandError"), ("mark:unarchive-ok", Nothing), ("mark:unarchive-failed", Just "CommandError"), ("mark:update-entity-types-ok", Nothing), ("mark:update-entity-types-failed", Just "CommandError"), ("mark:name-conversation", Just "MarkNameConversationCommand"), ("mark:name-conversation-ok", Nothing), ("mark:name-conversation-failed", Just "CommandError"), ("mark:body-update-failed", Just "CommandError"), ("frame:entity-type-add-ok", Just "FrameAddOk"), ("frame:entity-type-add-failed", Just "CommandError"), ("frame:tag-schema-add-ok", Just "FrameAddOk"), ("frame:tag-schema-add-failed", Just "CommandError"), ("principal:profiled", Nothing), ("principal:profile", Nothing), ("mark:requested", Just "MarkRequestedEvent"), ("mark:submit", Just "MarkSubmitEvent"), ("mark:delegate-timeout", Nothing), ("mark:create-error", Nothing), ("mark:delete-error", Nothing), ("bind:body-error", Nothing), ("bind:initiate", Just "BindInitiateCommand"), ("bind:update-body", Just "BindUpdateBodyCommand"), ("bind:body-updated", Just "BindBodyUpdated"), ("bind:body-update-failed", Just "CommandError"), ("match:search-requested", Just "MatchSearchRequest"), ("match:search-results", Just "MatchSearchResult"), ("match:search-failed", Just "MatchSearchFailed"), ("match:resources-requested", Just "MatchResourcesRequest"), ("match:resources-result", Just "MatchResourcesResult"), ("match:resources-failed", Nothing), ("match:limits-requested", Just "InferenceLimitsRequest"), ("match:limits-result", Just "InferenceLimitsResult"), ("match:limits-failed", Nothing), ("gather:requested", Just "GatherAnnotationRequest"), ("gather:complete", Just "GatherAnnotationComplete"), ("gather:failed", Nothing), ("gather:resource-requested", Just "GatherResourceRequest"), ("gather:resource-complete", Just "GatherResourceComplete"), ("gather:resource-failed", Nothing), ("gather:summary-requested", Just "GatherSummaryRequest"), ("gather:summary-result", Nothing), ("gather:summary-failed", Nothing), ("gather:referenced-by-requested", Just "GatherReferencedByRequest"), ("gather:referenced-by-result", Just "GatherReferencedByResult"), ("gather:referenced-by-failed", Nothing), ("gather:limits-requested", Just "InferenceLimitsRequest"), ("gather:limits-result", Just "InferenceLimitsResult"), ("gather:limits-failed", Nothing), ("browse:resource-requested", Just "BrowseResourceRequest"), ("browse:resource-result", Just "BrowseResourceResult"), ("browse:resource-failed", Nothing), ("browse:resources-requested", Just "BrowseResourcesRequest"), ("browse:resources-result", Just "BrowseResourcesResult"), ("browse:resources-failed", Nothing), ("browse:annotation-requested", Just "BrowseAnnotationRequest"), ("browse:annotation-result", Just "BrowseAnnotationResult"), ("browse:annotation-failed", Nothing), ("browse:events-requested", Just "BrowseEventsRequest"), ("browse:events-result", Just "BrowseEventsResult"), ("browse:events-failed", Nothing), ("browse:annotation-history-requested", Just "BrowseAnnotationHistoryRequest"), ("browse:annotation-history-result", Just "BrowseAnnotationHistoryResult"), ("browse:annotation-history-failed", Nothing), ("browse:entity-types-requested", Just "BrowseEntityTypesRequest"), ("browse:entity-types-result", Just "BrowseEntityTypesResult"), ("browse:entity-types-failed", Nothing), ("browse:tag-schemas-requested", Just "BrowseTagSchemasRequest"), ("browse:tag-schemas-result", Just "BrowseTagSchemasResult"), ("browse:tag-schemas-failed", Nothing), ("browse:engines-requested", Just "BrowseEnginesRequest"), ("browse:engines-result", Just "BrowseEnginesResult"), ("browse:engines-failed", Nothing), ("browse:profiles-requested", Just "BrowseProfilesRequest"), ("browse:profiles-result", Just "BrowseProfilesResult"), ("browse:profiles-failed", Nothing), ("browse:kb-requested", Just "BrowseKbRequest"), ("browse:kb-result", Just "BrowseKbResult"), ("browse:kb-failed", Nothing), ("browse:directory-requested", Just "BrowseDirectoryRequest"), ("browse:directory-result", Just "BrowseDirectoryResult"), ("browse:directory-failed", Nothing), ("browse:conversations-requested", Just "BrowseConversationsRequest"), ("browse:conversations-result", Just "BrowseConversationsResult"), ("browse:conversations-failed", Just "CommandError"), ("browse:click", Just "BrowseClickEvent"), ("browse:resource-open", Just "BrowseResourceOpenEvent"), ("browse:resource-viewed", Just "BrowseResourceViewedEvent"), ("browse:entity-type-clicked", Just "BrowseEntityTypeClickedEvent"), ("panel:toggle", Just "BrowsePanelToggleEvent"), ("panel:open", Nothing), ("panel:close", Nothing), ("shell:sidebar-toggle", Nothing), ("tabs:close", Just "BrowseResourceCloseEvent"), ("tabs:reorder", Just "BrowseResourceReorderEvent"), ("nav:link-clicked", Just "BrowseLinkClickedEvent"), ("nav:push", Just "BrowseRouterPushEvent"), ("nav:external", Nothing), ("beckon:hover", Just "BeckonHoverEvent"), ("beckon:focus", Just "BeckonFocusEvent"), ("beckon:sparkle", Just "BeckonSparkleEvent"), ("job:started", Nothing), ("job:assigned", Nothing), ("job:completed", Nothing), ("job:failed", Nothing), ("job:cancelled", Nothing), ("job:start", Just "JobStartCommand"), ("job:assign", Just "JobAssignCommand"), ("job:report-progress", Just "JobReportProgressCommand"), ("job:complete", Just "JobCompleteCommand"), ("job:fail", Just "JobFailCommand"), ("job:checkpoint", Just "JobCheckpointCommand"), ("job:queued", Just "JobQueuedEvent"), ("job:cancel-requested", Just "JobCancelRequest"), ("job:cancel", Just "JobCancelCommand"), ("job:conclude", Just "JobConclusion"), ("job:announce", Just "JobAnnouncement"), ("job:limits-requested", Just "InferenceLimitsRequest"), ("job:limits-result", Just "InferenceLimitsResult"), ("job:limits-failed", Nothing), ("job:status-requested", Just "JobStatusRequest"), ("job:list-requested", Just "JobListRequest"), ("job:create", Just "JobCreateCommand"), ("job:claim", Just "JobClaimCommand"), ("job:status-result", Just "JobStatusResult"), ("job:status-failed", Nothing), ("job:list-result", Just "JobListResult"), ("job:list-failed", Nothing), ("job:created", Just "JobCreatedResult"), ("job:create-failed", Nothing), ("job:claimed", Nothing), ("job:claim-failed", Nothing), ("job:cancel-ok", Nothing), ("job:cancel-failed", Just "CommandError"), ("conversation:run-started", Nothing), ("conversation:tools-called", Nothing), ("conversation:tool-returned", Nothing), ("conversation:run-ended", Nothing), ("conversation:start-run", Just "ConversationStartRunCommand"), ("conversation:start-run-ok", Nothing), ("conversation:start-run-failed", Just "CommandError"), ("conversation:call-tools", Just "ConversationCallToolsCommand"), ("conversation:call-tools-ok", Nothing), ("conversation:call-tools-failed", Just "CommandError"), ("conversation:return-tool", Just "ConversationReturnToolCommand"), ("conversation:return-tool-ok", Nothing), ("conversation:return-tool-failed", Just "CommandError"), ("conversation:end-run", Just "ConversationEndRunCommand"), ("conversation:end-run-ok", Nothing), ("conversation:end-run-failed", Just "CommandError"), ("settings:theme-changed", Just "SettingsThemeChangedEvent"), ("settings:line-numbers-toggled", Nothing), ("settings:locale-changed", Just "SettingsLocaleChangedEvent"), ("settings:hover-delay-changed", Just "SettingsHoverDelayChangedEvent"), ("weave:applied", Nothing), ("smelt:settled", Nothing), ("weave:rebuild", Just "WeaveRebuildCommand"), ("weave:rebuild-ok", Nothing), ("weave:rebuild-failed", Nothing), ("smelt:rebuild-anchors", Just "SmeltRebuildAnchorsCommand"), ("smelt:rebuild-anchors-ok", Nothing), ("smelt:rebuild-anchors-failed", Nothing), ("bus:resume-gap", Nothing), ("session:joined", Nothing), ("session:left", Nothing)]

channelIsScoped :: Channel scope payload -> Bool
channelIsScoped YieldCreated = False
channelIsScoped YieldCloned = False
channelIsScoped YieldUpdated = False
channelIsScoped YieldMoved = False
channelIsScoped YieldRepresentationAdded = True
channelIsScoped YieldRepresentationRemoved = True
channelIsScoped YieldTurnAdded = False
channelIsScoped YieldCreate = False
channelIsScoped YieldClonePersist = False
channelIsScoped YieldUpdate = False
channelIsScoped YieldClone = False
channelIsScoped YieldCloneTokenRequested = False
channelIsScoped YieldCloneResourceRequested = False
channelIsScoped YieldCloneCreate = False
channelIsScoped YieldCreateOk = False
channelIsScoped YieldCreateFailed = False
channelIsScoped YieldClonePersistOk = False
channelIsScoped YieldClonePersistFailed = False
channelIsScoped YieldUpdateOk = False
channelIsScoped YieldUpdateFailed = False
channelIsScoped YieldCloneTokenGenerated = False
channelIsScoped YieldCloneTokenFailed = False
channelIsScoped YieldCloneResourceResult = False
channelIsScoped YieldCloneResourceFailed = False
channelIsScoped YieldCloneCreated = False
channelIsScoped YieldCloneCreateFailed = False
channelIsScoped YieldAddTurn = False
channelIsScoped YieldAddTurnOk = False
channelIsScoped YieldAddTurnFailed = False
channelIsScoped MarkAdded = True
channelIsScoped MarkRemoved = True
channelIsScoped MarkBodyUpdated = True
channelIsScoped MarkEntityTagAdded = True
channelIsScoped MarkEntityTagRemoved = True
channelIsScoped MarkArchived = True
channelIsScoped MarkUnarchived = True
channelIsScoped MarkConversationNamed = False
channelIsScoped MarkCreateRequest = False
channelIsScoped MarkDelete = False
channelIsScoped MarkUpdateBody = False
channelIsScoped MarkArchive = False
channelIsScoped MarkUnarchive = False
channelIsScoped MarkUpdateEntityTypes = False
channelIsScoped MarkCreateOk = False
channelIsScoped MarkCreateFailed = False
channelIsScoped MarkCommit = False
channelIsScoped MarkCommitOk = False
channelIsScoped MarkCommitFailed = False
channelIsScoped MarkDeleteOk = False
channelIsScoped MarkDeleteFailed = False
channelIsScoped MarkArchiveOk = False
channelIsScoped MarkArchiveFailed = False
channelIsScoped MarkUnarchiveOk = False
channelIsScoped MarkUnarchiveFailed = False
channelIsScoped MarkUpdateEntityTypesOk = False
channelIsScoped MarkUpdateEntityTypesFailed = False
channelIsScoped MarkNameConversation = False
channelIsScoped MarkNameConversationOk = False
channelIsScoped MarkNameConversationFailed = False
channelIsScoped MarkBodyUpdateFailed = False
channelIsScoped MarkRequested = False
channelIsScoped MarkSubmit = False
channelIsScoped MarkDelegateTimeout = False
channelIsScoped MarkCreateError = False
channelIsScoped MarkDeleteError = False
channelIsScoped BindBodyError = False
channelIsScoped FrameEntityTypeAdded = False
channelIsScoped FrameTagSchemaAdded = False
channelIsScoped FrameAddEntityType = False
channelIsScoped FrameAddTagSchema = False
channelIsScoped FrameEntityTypeAddOk = False
channelIsScoped FrameEntityTypeAddFailed = False
channelIsScoped FrameTagSchemaAddOk = False
channelIsScoped FrameTagSchemaAddFailed = False
channelIsScoped PrincipalProfiled = False
channelIsScoped PrincipalProfile = False
channelIsScoped BindInitiate = False
channelIsScoped BindUpdateBody = False
channelIsScoped BindBodyUpdated = False
channelIsScoped BindBodyUpdateFailed = False
channelIsScoped MatchSearchRequested = False
channelIsScoped MatchSearchResults = False
channelIsScoped MatchSearchFailed = False
channelIsScoped MatchResourcesRequested = False
channelIsScoped MatchResourcesResult = False
channelIsScoped MatchResourcesFailed = False
channelIsScoped MatchLimitsRequested = False
channelIsScoped MatchLimitsResult = False
channelIsScoped MatchLimitsFailed = False
channelIsScoped GatherRequested = False
channelIsScoped GatherComplete = False
channelIsScoped GatherFailed = False
channelIsScoped GatherResourceRequested = False
channelIsScoped GatherResourceComplete = False
channelIsScoped GatherResourceFailed = False
channelIsScoped GatherSummaryRequested = False
channelIsScoped GatherSummaryResult = False
channelIsScoped GatherSummaryFailed = False
channelIsScoped GatherReferencedByRequested = False
channelIsScoped GatherReferencedByResult = False
channelIsScoped GatherReferencedByFailed = False
channelIsScoped GatherLimitsRequested = False
channelIsScoped GatherLimitsResult = False
channelIsScoped GatherLimitsFailed = False
channelIsScoped BrowseResourceRequested = False
channelIsScoped BrowseResourceResult = False
channelIsScoped BrowseResourceFailed = False
channelIsScoped BrowseResourcesRequested = False
channelIsScoped BrowseResourcesResult = False
channelIsScoped BrowseResourcesFailed = False
channelIsScoped BrowseAnnotationRequested = False
channelIsScoped BrowseAnnotationResult = False
channelIsScoped BrowseAnnotationFailed = False
channelIsScoped BrowseEventsRequested = False
channelIsScoped BrowseEventsResult = False
channelIsScoped BrowseEventsFailed = False
channelIsScoped BrowseAnnotationHistoryRequested = False
channelIsScoped BrowseAnnotationHistoryResult = False
channelIsScoped BrowseAnnotationHistoryFailed = False
channelIsScoped BrowseEntityTypesRequested = False
channelIsScoped BrowseEntityTypesResult = False
channelIsScoped BrowseEntityTypesFailed = False
channelIsScoped BrowseTagSchemasRequested = False
channelIsScoped BrowseTagSchemasResult = False
channelIsScoped BrowseTagSchemasFailed = False
channelIsScoped BrowseEnginesRequested = False
channelIsScoped BrowseEnginesResult = False
channelIsScoped BrowseEnginesFailed = False
channelIsScoped BrowseProfilesRequested = False
channelIsScoped BrowseProfilesResult = False
channelIsScoped BrowseProfilesFailed = False
channelIsScoped BrowseKbRequested = False
channelIsScoped BrowseKbResult = False
channelIsScoped BrowseKbFailed = False
channelIsScoped BrowseDirectoryRequested = False
channelIsScoped BrowseDirectoryResult = False
channelIsScoped BrowseDirectoryFailed = False
channelIsScoped BrowseConversationsRequested = False
channelIsScoped BrowseConversationsResult = False
channelIsScoped BrowseConversationsFailed = False
channelIsScoped BrowseClick = False
channelIsScoped BrowseResourceOpen = False
channelIsScoped BrowseResourceViewed = False
channelIsScoped BrowseEntityTypeClicked = False
channelIsScoped PanelToggle = False
channelIsScoped PanelOpen = False
channelIsScoped PanelClose = False
channelIsScoped ShellSidebarToggle = False
channelIsScoped TabsClose = False
channelIsScoped TabsReorder = False
channelIsScoped NavLinkClicked = False
channelIsScoped NavPush = False
channelIsScoped NavExternal = False
channelIsScoped BeckonHover = False
channelIsScoped BeckonFocus = False
channelIsScoped BeckonSparkle = False
channelIsScoped JobStarted = True
channelIsScoped JobAssigned = True
channelIsScoped JobCompleted = True
channelIsScoped JobFailed = True
channelIsScoped JobCancelled = True
channelIsScoped JobStart = False
channelIsScoped JobAssign = False
channelIsScoped JobReportProgress = False
channelIsScoped JobComplete = False
channelIsScoped JobFail = False
channelIsScoped JobCheckpoint = False
channelIsScoped JobQueued = False
channelIsScoped JobCancelRequested = False
channelIsScoped JobCancel = False
channelIsScoped JobConclude = False
channelIsScoped JobAnnounce = False
channelIsScoped JobLimitsRequested = False
channelIsScoped JobLimitsResult = False
channelIsScoped JobLimitsFailed = False
channelIsScoped JobStatusRequested = False
channelIsScoped JobListRequested = False
channelIsScoped JobCreate = False
channelIsScoped JobClaim = False
channelIsScoped JobStatusResult = False
channelIsScoped JobStatusFailed = False
channelIsScoped JobListResult = False
channelIsScoped JobListFailed = False
channelIsScoped JobCreated = False
channelIsScoped JobCreateFailed = False
channelIsScoped JobClaimed = False
channelIsScoped JobClaimFailed = False
channelIsScoped JobCancelOk = False
channelIsScoped JobCancelFailed = False
channelIsScoped ConversationRunStarted = False
channelIsScoped ConversationToolsCalled = False
channelIsScoped ConversationToolReturned = False
channelIsScoped ConversationRunEnded = False
channelIsScoped ConversationStartRun = False
channelIsScoped ConversationStartRunOk = False
channelIsScoped ConversationStartRunFailed = False
channelIsScoped ConversationCallTools = False
channelIsScoped ConversationCallToolsOk = False
channelIsScoped ConversationCallToolsFailed = False
channelIsScoped ConversationReturnTool = False
channelIsScoped ConversationReturnToolOk = False
channelIsScoped ConversationReturnToolFailed = False
channelIsScoped ConversationEndRun = False
channelIsScoped ConversationEndRunOk = False
channelIsScoped ConversationEndRunFailed = False
channelIsScoped WeaveApplied = False
channelIsScoped SmeltSettled = False
channelIsScoped WeaveRebuild = False
channelIsScoped WeaveRebuildOk = False
channelIsScoped WeaveRebuildFailed = False
channelIsScoped SmeltRebuildAnchors = False
channelIsScoped SmeltRebuildAnchorsOk = False
channelIsScoped SmeltRebuildAnchorsFailed = False
channelIsScoped SettingsThemeChanged = False
channelIsScoped SettingsLineNumbersToggled = False
channelIsScoped SettingsLocaleChanged = False
channelIsScoped SettingsHoverDelayChanged = False
channelIsScoped BusResumeGap = False
channelIsScoped SessionJoined = False
channelIsScoped SessionLeft = False

encodePayload :: Channel scope payload -> payload -> Value
encodePayload YieldCreated = toJSON
encodePayload YieldCloned = toJSON
encodePayload YieldUpdated = toJSON
encodePayload YieldMoved = toJSON
encodePayload YieldRepresentationAdded = toJSON
encodePayload YieldRepresentationRemoved = toJSON
encodePayload YieldTurnAdded = toJSON
encodePayload YieldCreate = toJSON
encodePayload YieldClonePersist = toJSON
encodePayload YieldUpdate = toJSON
encodePayload YieldClone = toJSON
encodePayload YieldCloneTokenRequested = toJSON
encodePayload YieldCloneResourceRequested = toJSON
encodePayload YieldCloneCreate = toJSON
encodePayload YieldCreateOk = toJSON
encodePayload YieldCreateFailed = toJSON
encodePayload YieldClonePersistOk = toJSON
encodePayload YieldClonePersistFailed = toJSON
encodePayload YieldUpdateOk = toJSON
encodePayload YieldUpdateFailed = toJSON
encodePayload YieldCloneTokenGenerated = toJSON
encodePayload YieldCloneTokenFailed = toJSON
encodePayload YieldCloneResourceResult = toJSON
encodePayload YieldCloneResourceFailed = toJSON
encodePayload YieldCloneCreated = toJSON
encodePayload YieldCloneCreateFailed = toJSON
encodePayload YieldAddTurn = toJSON
encodePayload YieldAddTurnOk = toJSON
encodePayload YieldAddTurnFailed = toJSON
encodePayload MarkAdded = toJSON
encodePayload MarkRemoved = toJSON
encodePayload MarkBodyUpdated = toJSON
encodePayload MarkEntityTagAdded = toJSON
encodePayload MarkEntityTagRemoved = toJSON
encodePayload MarkArchived = toJSON
encodePayload MarkUnarchived = toJSON
encodePayload MarkConversationNamed = toJSON
encodePayload MarkCreateRequest = toJSON
encodePayload MarkDelete = toJSON
encodePayload MarkUpdateBody = toJSON
encodePayload MarkArchive = toJSON
encodePayload MarkUnarchive = toJSON
encodePayload MarkUpdateEntityTypes = toJSON
encodePayload MarkCreateOk = toJSON
encodePayload MarkCreateFailed = toJSON
encodePayload MarkCommit = toJSON
encodePayload MarkCommitOk = toJSON
encodePayload MarkCommitFailed = toJSON
encodePayload MarkDeleteOk = toJSON
encodePayload MarkDeleteFailed = toJSON
encodePayload MarkArchiveOk = toJSON
encodePayload MarkArchiveFailed = toJSON
encodePayload MarkUnarchiveOk = toJSON
encodePayload MarkUnarchiveFailed = toJSON
encodePayload MarkUpdateEntityTypesOk = toJSON
encodePayload MarkUpdateEntityTypesFailed = toJSON
encodePayload MarkNameConversation = toJSON
encodePayload MarkNameConversationOk = toJSON
encodePayload MarkNameConversationFailed = toJSON
encodePayload MarkBodyUpdateFailed = toJSON
encodePayload MarkRequested = toJSON
encodePayload MarkSubmit = toJSON
encodePayload MarkDelegateTimeout = toJSON
encodePayload MarkCreateError = toJSON
encodePayload MarkDeleteError = toJSON
encodePayload BindBodyError = toJSON
encodePayload FrameEntityTypeAdded = toJSON
encodePayload FrameTagSchemaAdded = toJSON
encodePayload FrameAddEntityType = toJSON
encodePayload FrameAddTagSchema = toJSON
encodePayload FrameEntityTypeAddOk = toJSON
encodePayload FrameEntityTypeAddFailed = toJSON
encodePayload FrameTagSchemaAddOk = toJSON
encodePayload FrameTagSchemaAddFailed = toJSON
encodePayload PrincipalProfiled = toJSON
encodePayload PrincipalProfile = toJSON
encodePayload BindInitiate = toJSON
encodePayload BindUpdateBody = toJSON
encodePayload BindBodyUpdated = toJSON
encodePayload BindBodyUpdateFailed = toJSON
encodePayload MatchSearchRequested = toJSON
encodePayload MatchSearchResults = toJSON
encodePayload MatchSearchFailed = toJSON
encodePayload MatchResourcesRequested = toJSON
encodePayload MatchResourcesResult = toJSON
encodePayload MatchResourcesFailed = toJSON
encodePayload MatchLimitsRequested = toJSON
encodePayload MatchLimitsResult = toJSON
encodePayload MatchLimitsFailed = toJSON
encodePayload GatherRequested = toJSON
encodePayload GatherComplete = toJSON
encodePayload GatherFailed = toJSON
encodePayload GatherResourceRequested = toJSON
encodePayload GatherResourceComplete = toJSON
encodePayload GatherResourceFailed = toJSON
encodePayload GatherSummaryRequested = toJSON
encodePayload GatherSummaryResult = toJSON
encodePayload GatherSummaryFailed = toJSON
encodePayload GatherReferencedByRequested = toJSON
encodePayload GatherReferencedByResult = toJSON
encodePayload GatherReferencedByFailed = toJSON
encodePayload GatherLimitsRequested = toJSON
encodePayload GatherLimitsResult = toJSON
encodePayload GatherLimitsFailed = toJSON
encodePayload BrowseResourceRequested = toJSON
encodePayload BrowseResourceResult = toJSON
encodePayload BrowseResourceFailed = toJSON
encodePayload BrowseResourcesRequested = toJSON
encodePayload BrowseResourcesResult = toJSON
encodePayload BrowseResourcesFailed = toJSON
encodePayload BrowseAnnotationRequested = toJSON
encodePayload BrowseAnnotationResult = toJSON
encodePayload BrowseAnnotationFailed = toJSON
encodePayload BrowseEventsRequested = toJSON
encodePayload BrowseEventsResult = toJSON
encodePayload BrowseEventsFailed = toJSON
encodePayload BrowseAnnotationHistoryRequested = toJSON
encodePayload BrowseAnnotationHistoryResult = toJSON
encodePayload BrowseAnnotationHistoryFailed = toJSON
encodePayload BrowseEntityTypesRequested = toJSON
encodePayload BrowseEntityTypesResult = toJSON
encodePayload BrowseEntityTypesFailed = toJSON
encodePayload BrowseTagSchemasRequested = toJSON
encodePayload BrowseTagSchemasResult = toJSON
encodePayload BrowseTagSchemasFailed = toJSON
encodePayload BrowseEnginesRequested = toJSON
encodePayload BrowseEnginesResult = toJSON
encodePayload BrowseEnginesFailed = toJSON
encodePayload BrowseProfilesRequested = toJSON
encodePayload BrowseProfilesResult = toJSON
encodePayload BrowseProfilesFailed = toJSON
encodePayload BrowseKbRequested = toJSON
encodePayload BrowseKbResult = toJSON
encodePayload BrowseKbFailed = toJSON
encodePayload BrowseDirectoryRequested = toJSON
encodePayload BrowseDirectoryResult = toJSON
encodePayload BrowseDirectoryFailed = toJSON
encodePayload BrowseConversationsRequested = toJSON
encodePayload BrowseConversationsResult = toJSON
encodePayload BrowseConversationsFailed = toJSON
encodePayload BrowseClick = toJSON
encodePayload BrowseResourceOpen = toJSON
encodePayload BrowseResourceViewed = toJSON
encodePayload BrowseEntityTypeClicked = toJSON
encodePayload PanelToggle = toJSON
encodePayload PanelOpen = toJSON
encodePayload PanelClose = toJSON
encodePayload ShellSidebarToggle = toJSON
encodePayload TabsClose = toJSON
encodePayload TabsReorder = toJSON
encodePayload NavLinkClicked = toJSON
encodePayload NavPush = toJSON
encodePayload NavExternal = toJSON
encodePayload BeckonHover = toJSON
encodePayload BeckonFocus = toJSON
encodePayload BeckonSparkle = toJSON
encodePayload JobStarted = toJSON
encodePayload JobAssigned = toJSON
encodePayload JobCompleted = toJSON
encodePayload JobFailed = toJSON
encodePayload JobCancelled = toJSON
encodePayload JobStart = toJSON
encodePayload JobAssign = toJSON
encodePayload JobReportProgress = toJSON
encodePayload JobComplete = toJSON
encodePayload JobFail = toJSON
encodePayload JobCheckpoint = toJSON
encodePayload JobQueued = toJSON
encodePayload JobCancelRequested = toJSON
encodePayload JobCancel = toJSON
encodePayload JobConclude = toJSON
encodePayload JobAnnounce = toJSON
encodePayload JobLimitsRequested = toJSON
encodePayload JobLimitsResult = toJSON
encodePayload JobLimitsFailed = toJSON
encodePayload JobStatusRequested = toJSON
encodePayload JobListRequested = toJSON
encodePayload JobCreate = toJSON
encodePayload JobClaim = toJSON
encodePayload JobStatusResult = toJSON
encodePayload JobStatusFailed = toJSON
encodePayload JobListResult = toJSON
encodePayload JobListFailed = toJSON
encodePayload JobCreated = toJSON
encodePayload JobCreateFailed = toJSON
encodePayload JobClaimed = toJSON
encodePayload JobClaimFailed = toJSON
encodePayload JobCancelOk = toJSON
encodePayload JobCancelFailed = toJSON
encodePayload ConversationRunStarted = toJSON
encodePayload ConversationToolsCalled = toJSON
encodePayload ConversationToolReturned = toJSON
encodePayload ConversationRunEnded = toJSON
encodePayload ConversationStartRun = toJSON
encodePayload ConversationStartRunOk = toJSON
encodePayload ConversationStartRunFailed = toJSON
encodePayload ConversationCallTools = toJSON
encodePayload ConversationCallToolsOk = toJSON
encodePayload ConversationCallToolsFailed = toJSON
encodePayload ConversationReturnTool = toJSON
encodePayload ConversationReturnToolOk = toJSON
encodePayload ConversationReturnToolFailed = toJSON
encodePayload ConversationEndRun = toJSON
encodePayload ConversationEndRunOk = toJSON
encodePayload ConversationEndRunFailed = toJSON
encodePayload WeaveApplied = toJSON
encodePayload SmeltSettled = toJSON
encodePayload WeaveRebuild = toJSON
encodePayload WeaveRebuildOk = toJSON
encodePayload WeaveRebuildFailed = toJSON
encodePayload SmeltRebuildAnchors = toJSON
encodePayload SmeltRebuildAnchorsOk = toJSON
encodePayload SmeltRebuildAnchorsFailed = toJSON
encodePayload SettingsThemeChanged = toJSON
encodePayload SettingsLineNumbersToggled = toJSON
encodePayload SettingsLocaleChanged = toJSON
encodePayload SettingsHoverDelayChanged = toJSON
encodePayload BusResumeGap = toJSON
encodePayload SessionJoined = toJSON
encodePayload SessionLeft = toJSON

decodePayload :: Channel scope payload -> Value -> Either String payload
decodePayload YieldCreated = parseEither parseJSON . Required.channelValue (channelName YieldCreated)
decodePayload YieldCloned = parseEither parseJSON . Required.channelValue (channelName YieldCloned)
decodePayload YieldUpdated = parseEither parseJSON . Required.channelValue (channelName YieldUpdated)
decodePayload YieldMoved = parseEither parseJSON . Required.channelValue (channelName YieldMoved)
decodePayload YieldRepresentationAdded = parseEither parseJSON . Required.channelValue (channelName YieldRepresentationAdded)
decodePayload YieldRepresentationRemoved = parseEither parseJSON . Required.channelValue (channelName YieldRepresentationRemoved)
decodePayload YieldTurnAdded = parseEither parseJSON . Required.channelValue (channelName YieldTurnAdded)
decodePayload YieldCreate = parseEither parseJSON . Required.channelValue (channelName YieldCreate)
decodePayload YieldClonePersist = parseEither parseJSON . Required.channelValue (channelName YieldClonePersist)
decodePayload YieldUpdate = parseEither parseJSON . Required.channelValue (channelName YieldUpdate)
decodePayload YieldClone = parseEither parseJSON . Required.channelValue (channelName YieldClone)
decodePayload YieldCloneTokenRequested = parseEither parseJSON . Required.channelValue (channelName YieldCloneTokenRequested)
decodePayload YieldCloneResourceRequested = parseEither parseJSON . Required.channelValue (channelName YieldCloneResourceRequested)
decodePayload YieldCloneCreate = parseEither parseJSON . Required.channelValue (channelName YieldCloneCreate)
decodePayload YieldCreateOk = parseEither parseJSON . Required.channelValue (channelName YieldCreateOk)
decodePayload YieldCreateFailed = parseEither parseJSON . Required.channelValue (channelName YieldCreateFailed)
decodePayload YieldClonePersistOk = parseEither parseJSON . Required.channelValue (channelName YieldClonePersistOk)
decodePayload YieldClonePersistFailed = parseEither parseJSON . Required.channelValue (channelName YieldClonePersistFailed)
decodePayload YieldUpdateOk = parseEither parseJSON . Required.channelValue (channelName YieldUpdateOk)
decodePayload YieldUpdateFailed = parseEither parseJSON . Required.channelValue (channelName YieldUpdateFailed)
decodePayload YieldCloneTokenGenerated = parseEither parseJSON . Required.channelValue (channelName YieldCloneTokenGenerated)
decodePayload YieldCloneTokenFailed = parseEither parseJSON . Required.channelValue (channelName YieldCloneTokenFailed)
decodePayload YieldCloneResourceResult = parseEither parseJSON . Required.channelValue (channelName YieldCloneResourceResult)
decodePayload YieldCloneResourceFailed = parseEither parseJSON . Required.channelValue (channelName YieldCloneResourceFailed)
decodePayload YieldCloneCreated = parseEither parseJSON . Required.channelValue (channelName YieldCloneCreated)
decodePayload YieldCloneCreateFailed = parseEither parseJSON . Required.channelValue (channelName YieldCloneCreateFailed)
decodePayload YieldAddTurn = parseEither parseJSON . Required.channelValue (channelName YieldAddTurn)
decodePayload YieldAddTurnOk = parseEither parseJSON . Required.channelValue (channelName YieldAddTurnOk)
decodePayload YieldAddTurnFailed = parseEither parseJSON . Required.channelValue (channelName YieldAddTurnFailed)
decodePayload MarkAdded = parseEither parseJSON . Required.channelValue (channelName MarkAdded)
decodePayload MarkRemoved = parseEither parseJSON . Required.channelValue (channelName MarkRemoved)
decodePayload MarkBodyUpdated = parseEither parseJSON . Required.channelValue (channelName MarkBodyUpdated)
decodePayload MarkEntityTagAdded = parseEither parseJSON . Required.channelValue (channelName MarkEntityTagAdded)
decodePayload MarkEntityTagRemoved = parseEither parseJSON . Required.channelValue (channelName MarkEntityTagRemoved)
decodePayload MarkArchived = parseEither parseJSON . Required.channelValue (channelName MarkArchived)
decodePayload MarkUnarchived = parseEither parseJSON . Required.channelValue (channelName MarkUnarchived)
decodePayload MarkConversationNamed = parseEither parseJSON . Required.channelValue (channelName MarkConversationNamed)
decodePayload MarkCreateRequest = parseEither parseJSON . Required.channelValue (channelName MarkCreateRequest)
decodePayload MarkDelete = parseEither parseJSON . Required.channelValue (channelName MarkDelete)
decodePayload MarkUpdateBody = parseEither parseJSON . Required.channelValue (channelName MarkUpdateBody)
decodePayload MarkArchive = parseEither parseJSON . Required.channelValue (channelName MarkArchive)
decodePayload MarkUnarchive = parseEither parseJSON . Required.channelValue (channelName MarkUnarchive)
decodePayload MarkUpdateEntityTypes = parseEither parseJSON . Required.channelValue (channelName MarkUpdateEntityTypes)
decodePayload MarkCreateOk = parseEither parseJSON . Required.channelValue (channelName MarkCreateOk)
decodePayload MarkCreateFailed = parseEither parseJSON . Required.channelValue (channelName MarkCreateFailed)
decodePayload MarkCommit = parseEither parseJSON . Required.channelValue (channelName MarkCommit)
decodePayload MarkCommitOk = parseEither parseJSON . Required.channelValue (channelName MarkCommitOk)
decodePayload MarkCommitFailed = parseEither parseJSON . Required.channelValue (channelName MarkCommitFailed)
decodePayload MarkDeleteOk = parseEither parseJSON . Required.channelValue (channelName MarkDeleteOk)
decodePayload MarkDeleteFailed = parseEither parseJSON . Required.channelValue (channelName MarkDeleteFailed)
decodePayload MarkArchiveOk = parseEither parseJSON . Required.channelValue (channelName MarkArchiveOk)
decodePayload MarkArchiveFailed = parseEither parseJSON . Required.channelValue (channelName MarkArchiveFailed)
decodePayload MarkUnarchiveOk = parseEither parseJSON . Required.channelValue (channelName MarkUnarchiveOk)
decodePayload MarkUnarchiveFailed = parseEither parseJSON . Required.channelValue (channelName MarkUnarchiveFailed)
decodePayload MarkUpdateEntityTypesOk = parseEither parseJSON . Required.channelValue (channelName MarkUpdateEntityTypesOk)
decodePayload MarkUpdateEntityTypesFailed = parseEither parseJSON . Required.channelValue (channelName MarkUpdateEntityTypesFailed)
decodePayload MarkNameConversation = parseEither parseJSON . Required.channelValue (channelName MarkNameConversation)
decodePayload MarkNameConversationOk = parseEither parseJSON . Required.channelValue (channelName MarkNameConversationOk)
decodePayload MarkNameConversationFailed = parseEither parseJSON . Required.channelValue (channelName MarkNameConversationFailed)
decodePayload MarkBodyUpdateFailed = parseEither parseJSON . Required.channelValue (channelName MarkBodyUpdateFailed)
decodePayload MarkRequested = parseEither parseJSON . Required.channelValue (channelName MarkRequested)
decodePayload MarkSubmit = parseEither parseJSON . Required.channelValue (channelName MarkSubmit)
decodePayload MarkDelegateTimeout = parseEither parseJSON . Required.channelValue (channelName MarkDelegateTimeout)
decodePayload MarkCreateError = parseEither parseJSON . Required.channelValue (channelName MarkCreateError)
decodePayload MarkDeleteError = parseEither parseJSON . Required.channelValue (channelName MarkDeleteError)
decodePayload BindBodyError = parseEither parseJSON . Required.channelValue (channelName BindBodyError)
decodePayload FrameEntityTypeAdded = parseEither parseJSON . Required.channelValue (channelName FrameEntityTypeAdded)
decodePayload FrameTagSchemaAdded = parseEither parseJSON . Required.channelValue (channelName FrameTagSchemaAdded)
decodePayload FrameAddEntityType = parseEither parseJSON . Required.channelValue (channelName FrameAddEntityType)
decodePayload FrameAddTagSchema = parseEither parseJSON . Required.channelValue (channelName FrameAddTagSchema)
decodePayload FrameEntityTypeAddOk = parseEither parseJSON . Required.channelValue (channelName FrameEntityTypeAddOk)
decodePayload FrameEntityTypeAddFailed = parseEither parseJSON . Required.channelValue (channelName FrameEntityTypeAddFailed)
decodePayload FrameTagSchemaAddOk = parseEither parseJSON . Required.channelValue (channelName FrameTagSchemaAddOk)
decodePayload FrameTagSchemaAddFailed = parseEither parseJSON . Required.channelValue (channelName FrameTagSchemaAddFailed)
decodePayload PrincipalProfiled = parseEither parseJSON . Required.channelValue (channelName PrincipalProfiled)
decodePayload PrincipalProfile = parseEither parseJSON . Required.channelValue (channelName PrincipalProfile)
decodePayload BindInitiate = parseEither parseJSON . Required.channelValue (channelName BindInitiate)
decodePayload BindUpdateBody = parseEither parseJSON . Required.channelValue (channelName BindUpdateBody)
decodePayload BindBodyUpdated = parseEither parseJSON . Required.channelValue (channelName BindBodyUpdated)
decodePayload BindBodyUpdateFailed = parseEither parseJSON . Required.channelValue (channelName BindBodyUpdateFailed)
decodePayload MatchSearchRequested = parseEither parseJSON . Required.channelValue (channelName MatchSearchRequested)
decodePayload MatchSearchResults = parseEither parseJSON . Required.channelValue (channelName MatchSearchResults)
decodePayload MatchSearchFailed = parseEither parseJSON . Required.channelValue (channelName MatchSearchFailed)
decodePayload MatchResourcesRequested = parseEither parseJSON . Required.channelValue (channelName MatchResourcesRequested)
decodePayload MatchResourcesResult = parseEither parseJSON . Required.channelValue (channelName MatchResourcesResult)
decodePayload MatchResourcesFailed = parseEither parseJSON . Required.channelValue (channelName MatchResourcesFailed)
decodePayload MatchLimitsRequested = parseEither parseJSON . Required.channelValue (channelName MatchLimitsRequested)
decodePayload MatchLimitsResult = parseEither parseJSON . Required.channelValue (channelName MatchLimitsResult)
decodePayload MatchLimitsFailed = parseEither parseJSON . Required.channelValue (channelName MatchLimitsFailed)
decodePayload GatherRequested = parseEither parseJSON . Required.channelValue (channelName GatherRequested)
decodePayload GatherComplete = parseEither parseJSON . Required.channelValue (channelName GatherComplete)
decodePayload GatherFailed = parseEither parseJSON . Required.channelValue (channelName GatherFailed)
decodePayload GatherResourceRequested = parseEither parseJSON . Required.channelValue (channelName GatherResourceRequested)
decodePayload GatherResourceComplete = parseEither parseJSON . Required.channelValue (channelName GatherResourceComplete)
decodePayload GatherResourceFailed = parseEither parseJSON . Required.channelValue (channelName GatherResourceFailed)
decodePayload GatherSummaryRequested = parseEither parseJSON . Required.channelValue (channelName GatherSummaryRequested)
decodePayload GatherSummaryResult = parseEither parseJSON . Required.channelValue (channelName GatherSummaryResult)
decodePayload GatherSummaryFailed = parseEither parseJSON . Required.channelValue (channelName GatherSummaryFailed)
decodePayload GatherReferencedByRequested = parseEither parseJSON . Required.channelValue (channelName GatherReferencedByRequested)
decodePayload GatherReferencedByResult = parseEither parseJSON . Required.channelValue (channelName GatherReferencedByResult)
decodePayload GatherReferencedByFailed = parseEither parseJSON . Required.channelValue (channelName GatherReferencedByFailed)
decodePayload GatherLimitsRequested = parseEither parseJSON . Required.channelValue (channelName GatherLimitsRequested)
decodePayload GatherLimitsResult = parseEither parseJSON . Required.channelValue (channelName GatherLimitsResult)
decodePayload GatherLimitsFailed = parseEither parseJSON . Required.channelValue (channelName GatherLimitsFailed)
decodePayload BrowseResourceRequested = parseEither parseJSON . Required.channelValue (channelName BrowseResourceRequested)
decodePayload BrowseResourceResult = parseEither parseJSON . Required.channelValue (channelName BrowseResourceResult)
decodePayload BrowseResourceFailed = parseEither parseJSON . Required.channelValue (channelName BrowseResourceFailed)
decodePayload BrowseResourcesRequested = parseEither parseJSON . Required.channelValue (channelName BrowseResourcesRequested)
decodePayload BrowseResourcesResult = parseEither parseJSON . Required.channelValue (channelName BrowseResourcesResult)
decodePayload BrowseResourcesFailed = parseEither parseJSON . Required.channelValue (channelName BrowseResourcesFailed)
decodePayload BrowseAnnotationRequested = parseEither parseJSON . Required.channelValue (channelName BrowseAnnotationRequested)
decodePayload BrowseAnnotationResult = parseEither parseJSON . Required.channelValue (channelName BrowseAnnotationResult)
decodePayload BrowseAnnotationFailed = parseEither parseJSON . Required.channelValue (channelName BrowseAnnotationFailed)
decodePayload BrowseEventsRequested = parseEither parseJSON . Required.channelValue (channelName BrowseEventsRequested)
decodePayload BrowseEventsResult = parseEither parseJSON . Required.channelValue (channelName BrowseEventsResult)
decodePayload BrowseEventsFailed = parseEither parseJSON . Required.channelValue (channelName BrowseEventsFailed)
decodePayload BrowseAnnotationHistoryRequested = parseEither parseJSON . Required.channelValue (channelName BrowseAnnotationHistoryRequested)
decodePayload BrowseAnnotationHistoryResult = parseEither parseJSON . Required.channelValue (channelName BrowseAnnotationHistoryResult)
decodePayload BrowseAnnotationHistoryFailed = parseEither parseJSON . Required.channelValue (channelName BrowseAnnotationHistoryFailed)
decodePayload BrowseEntityTypesRequested = parseEither parseJSON . Required.channelValue (channelName BrowseEntityTypesRequested)
decodePayload BrowseEntityTypesResult = parseEither parseJSON . Required.channelValue (channelName BrowseEntityTypesResult)
decodePayload BrowseEntityTypesFailed = parseEither parseJSON . Required.channelValue (channelName BrowseEntityTypesFailed)
decodePayload BrowseTagSchemasRequested = parseEither parseJSON . Required.channelValue (channelName BrowseTagSchemasRequested)
decodePayload BrowseTagSchemasResult = parseEither parseJSON . Required.channelValue (channelName BrowseTagSchemasResult)
decodePayload BrowseTagSchemasFailed = parseEither parseJSON . Required.channelValue (channelName BrowseTagSchemasFailed)
decodePayload BrowseEnginesRequested = parseEither parseJSON . Required.channelValue (channelName BrowseEnginesRequested)
decodePayload BrowseEnginesResult = parseEither parseJSON . Required.channelValue (channelName BrowseEnginesResult)
decodePayload BrowseEnginesFailed = parseEither parseJSON . Required.channelValue (channelName BrowseEnginesFailed)
decodePayload BrowseProfilesRequested = parseEither parseJSON . Required.channelValue (channelName BrowseProfilesRequested)
decodePayload BrowseProfilesResult = parseEither parseJSON . Required.channelValue (channelName BrowseProfilesResult)
decodePayload BrowseProfilesFailed = parseEither parseJSON . Required.channelValue (channelName BrowseProfilesFailed)
decodePayload BrowseKbRequested = parseEither parseJSON . Required.channelValue (channelName BrowseKbRequested)
decodePayload BrowseKbResult = parseEither parseJSON . Required.channelValue (channelName BrowseKbResult)
decodePayload BrowseKbFailed = parseEither parseJSON . Required.channelValue (channelName BrowseKbFailed)
decodePayload BrowseDirectoryRequested = parseEither parseJSON . Required.channelValue (channelName BrowseDirectoryRequested)
decodePayload BrowseDirectoryResult = parseEither parseJSON . Required.channelValue (channelName BrowseDirectoryResult)
decodePayload BrowseDirectoryFailed = parseEither parseJSON . Required.channelValue (channelName BrowseDirectoryFailed)
decodePayload BrowseConversationsRequested = parseEither parseJSON . Required.channelValue (channelName BrowseConversationsRequested)
decodePayload BrowseConversationsResult = parseEither parseJSON . Required.channelValue (channelName BrowseConversationsResult)
decodePayload BrowseConversationsFailed = parseEither parseJSON . Required.channelValue (channelName BrowseConversationsFailed)
decodePayload BrowseClick = parseEither parseJSON . Required.channelValue (channelName BrowseClick)
decodePayload BrowseResourceOpen = parseEither parseJSON . Required.channelValue (channelName BrowseResourceOpen)
decodePayload BrowseResourceViewed = parseEither parseJSON . Required.channelValue (channelName BrowseResourceViewed)
decodePayload BrowseEntityTypeClicked = parseEither parseJSON . Required.channelValue (channelName BrowseEntityTypeClicked)
decodePayload PanelToggle = parseEither parseJSON . Required.channelValue (channelName PanelToggle)
decodePayload PanelOpen = parseEither parseJSON . Required.channelValue (channelName PanelOpen)
decodePayload PanelClose = parseEither parseJSON . Required.channelValue (channelName PanelClose)
decodePayload ShellSidebarToggle = parseEither parseJSON . Required.channelValue (channelName ShellSidebarToggle)
decodePayload TabsClose = parseEither parseJSON . Required.channelValue (channelName TabsClose)
decodePayload TabsReorder = parseEither parseJSON . Required.channelValue (channelName TabsReorder)
decodePayload NavLinkClicked = parseEither parseJSON . Required.channelValue (channelName NavLinkClicked)
decodePayload NavPush = parseEither parseJSON . Required.channelValue (channelName NavPush)
decodePayload NavExternal = parseEither parseJSON . Required.channelValue (channelName NavExternal)
decodePayload BeckonHover = parseEither parseJSON . Required.channelValue (channelName BeckonHover)
decodePayload BeckonFocus = parseEither parseJSON . Required.channelValue (channelName BeckonFocus)
decodePayload BeckonSparkle = parseEither parseJSON . Required.channelValue (channelName BeckonSparkle)
decodePayload JobStarted = parseEither parseJSON . Required.channelValue (channelName JobStarted)
decodePayload JobAssigned = parseEither parseJSON . Required.channelValue (channelName JobAssigned)
decodePayload JobCompleted = parseEither parseJSON . Required.channelValue (channelName JobCompleted)
decodePayload JobFailed = parseEither parseJSON . Required.channelValue (channelName JobFailed)
decodePayload JobCancelled = parseEither parseJSON . Required.channelValue (channelName JobCancelled)
decodePayload JobStart = parseEither parseJSON . Required.channelValue (channelName JobStart)
decodePayload JobAssign = parseEither parseJSON . Required.channelValue (channelName JobAssign)
decodePayload JobReportProgress = parseEither parseJSON . Required.channelValue (channelName JobReportProgress)
decodePayload JobComplete = parseEither parseJSON . Required.channelValue (channelName JobComplete)
decodePayload JobFail = parseEither parseJSON . Required.channelValue (channelName JobFail)
decodePayload JobCheckpoint = parseEither parseJSON . Required.channelValue (channelName JobCheckpoint)
decodePayload JobQueued = parseEither parseJSON . Required.channelValue (channelName JobQueued)
decodePayload JobCancelRequested = parseEither parseJSON . Required.channelValue (channelName JobCancelRequested)
decodePayload JobCancel = parseEither parseJSON . Required.channelValue (channelName JobCancel)
decodePayload JobConclude = parseEither parseJSON . Required.channelValue (channelName JobConclude)
decodePayload JobAnnounce = parseEither parseJSON . Required.channelValue (channelName JobAnnounce)
decodePayload JobLimitsRequested = parseEither parseJSON . Required.channelValue (channelName JobLimitsRequested)
decodePayload JobLimitsResult = parseEither parseJSON . Required.channelValue (channelName JobLimitsResult)
decodePayload JobLimitsFailed = parseEither parseJSON . Required.channelValue (channelName JobLimitsFailed)
decodePayload JobStatusRequested = parseEither parseJSON . Required.channelValue (channelName JobStatusRequested)
decodePayload JobListRequested = parseEither parseJSON . Required.channelValue (channelName JobListRequested)
decodePayload JobCreate = parseEither parseJSON . Required.channelValue (channelName JobCreate)
decodePayload JobClaim = parseEither parseJSON . Required.channelValue (channelName JobClaim)
decodePayload JobStatusResult = parseEither parseJSON . Required.channelValue (channelName JobStatusResult)
decodePayload JobStatusFailed = parseEither parseJSON . Required.channelValue (channelName JobStatusFailed)
decodePayload JobListResult = parseEither parseJSON . Required.channelValue (channelName JobListResult)
decodePayload JobListFailed = parseEither parseJSON . Required.channelValue (channelName JobListFailed)
decodePayload JobCreated = parseEither parseJSON . Required.channelValue (channelName JobCreated)
decodePayload JobCreateFailed = parseEither parseJSON . Required.channelValue (channelName JobCreateFailed)
decodePayload JobClaimed = parseEither parseJSON . Required.channelValue (channelName JobClaimed)
decodePayload JobClaimFailed = parseEither parseJSON . Required.channelValue (channelName JobClaimFailed)
decodePayload JobCancelOk = parseEither parseJSON . Required.channelValue (channelName JobCancelOk)
decodePayload JobCancelFailed = parseEither parseJSON . Required.channelValue (channelName JobCancelFailed)
decodePayload ConversationRunStarted = parseEither parseJSON . Required.channelValue (channelName ConversationRunStarted)
decodePayload ConversationToolsCalled = parseEither parseJSON . Required.channelValue (channelName ConversationToolsCalled)
decodePayload ConversationToolReturned = parseEither parseJSON . Required.channelValue (channelName ConversationToolReturned)
decodePayload ConversationRunEnded = parseEither parseJSON . Required.channelValue (channelName ConversationRunEnded)
decodePayload ConversationStartRun = parseEither parseJSON . Required.channelValue (channelName ConversationStartRun)
decodePayload ConversationStartRunOk = parseEither parseJSON . Required.channelValue (channelName ConversationStartRunOk)
decodePayload ConversationStartRunFailed = parseEither parseJSON . Required.channelValue (channelName ConversationStartRunFailed)
decodePayload ConversationCallTools = parseEither parseJSON . Required.channelValue (channelName ConversationCallTools)
decodePayload ConversationCallToolsOk = parseEither parseJSON . Required.channelValue (channelName ConversationCallToolsOk)
decodePayload ConversationCallToolsFailed = parseEither parseJSON . Required.channelValue (channelName ConversationCallToolsFailed)
decodePayload ConversationReturnTool = parseEither parseJSON . Required.channelValue (channelName ConversationReturnTool)
decodePayload ConversationReturnToolOk = parseEither parseJSON . Required.channelValue (channelName ConversationReturnToolOk)
decodePayload ConversationReturnToolFailed = parseEither parseJSON . Required.channelValue (channelName ConversationReturnToolFailed)
decodePayload ConversationEndRun = parseEither parseJSON . Required.channelValue (channelName ConversationEndRun)
decodePayload ConversationEndRunOk = parseEither parseJSON . Required.channelValue (channelName ConversationEndRunOk)
decodePayload ConversationEndRunFailed = parseEither parseJSON . Required.channelValue (channelName ConversationEndRunFailed)
decodePayload WeaveApplied = parseEither parseJSON . Required.channelValue (channelName WeaveApplied)
decodePayload SmeltSettled = parseEither parseJSON . Required.channelValue (channelName SmeltSettled)
decodePayload WeaveRebuild = parseEither parseJSON . Required.channelValue (channelName WeaveRebuild)
decodePayload WeaveRebuildOk = parseEither parseJSON . Required.channelValue (channelName WeaveRebuildOk)
decodePayload WeaveRebuildFailed = parseEither parseJSON . Required.channelValue (channelName WeaveRebuildFailed)
decodePayload SmeltRebuildAnchors = parseEither parseJSON . Required.channelValue (channelName SmeltRebuildAnchors)
decodePayload SmeltRebuildAnchorsOk = parseEither parseJSON . Required.channelValue (channelName SmeltRebuildAnchorsOk)
decodePayload SmeltRebuildAnchorsFailed = parseEither parseJSON . Required.channelValue (channelName SmeltRebuildAnchorsFailed)
decodePayload SettingsThemeChanged = parseEither parseJSON . Required.channelValue (channelName SettingsThemeChanged)
decodePayload SettingsLineNumbersToggled = parseEither parseJSON . Required.channelValue (channelName SettingsLineNumbersToggled)
decodePayload SettingsLocaleChanged = parseEither parseJSON . Required.channelValue (channelName SettingsLocaleChanged)
decodePayload SettingsHoverDelayChanged = parseEither parseJSON . Required.channelValue (channelName SettingsHoverDelayChanged)
decodePayload BusResumeGap = parseEither parseJSON . Required.channelValue (channelName BusResumeGap)
decodePayload SessionJoined = parseEither parseJSON . Required.channelValue (channelName SessionJoined)
decodePayload SessionLeft = parseEither parseJSON . Required.channelValue (channelName SessionLeft)

data Operation input output failure where
  BindUpdateBodyOperation :: Operation Types.BindUpdateBodyCommand Types.BindBodyUpdated Types.CommandError
  BrowseResourceRequestedOperation :: Operation Types.BrowseResourceRequest Types.BrowseResourceResult Types.CommandError
  BrowseResourcesRequestedOperation :: Operation Types.BrowseResourcesRequest Types.BrowseResourcesResult Types.CommandError
  BrowseAnnotationRequestedOperation :: Operation Types.BrowseAnnotationRequest Types.BrowseAnnotationResult Types.CommandError
  BrowseAnnotationHistoryRequestedOperation :: Operation Types.BrowseAnnotationHistoryRequest Types.BrowseAnnotationHistoryResult Types.CommandError
  BrowseEventsRequestedOperation :: Operation Types.BrowseEventsRequest Types.BrowseEventsResult Types.CommandError
  BrowseEntityTypesRequestedOperation :: Operation Types.BrowseEntityTypesRequest Types.BrowseEntityTypesResult Types.CommandError
  BrowseTagSchemasRequestedOperation :: Operation Types.BrowseTagSchemasRequest Types.BrowseTagSchemasResult Types.CommandError
  BrowseEnginesRequestedOperation :: Operation Types.BrowseEnginesRequest Types.BrowseEnginesResult Types.CommandError
  BrowseProfilesRequestedOperation :: Operation Types.BrowseProfilesRequest Types.BrowseProfilesResult Types.CommandError
  BrowseKbRequestedOperation :: Operation Types.BrowseKbRequest Types.BrowseKbResult Types.CommandError
  BrowseDirectoryRequestedOperation :: Operation Types.BrowseDirectoryRequest Types.BrowseDirectoryResult Types.BrowseDirectoryFailed
  BrowseConversationsRequestedOperation :: Operation Types.BrowseConversationsRequest Types.BrowseConversationsResult Types.CommandError
  FrameAddEntityTypeOperation :: Operation Types.FrameAddEntityTypeCommand Types.FrameAddOk Types.CommandError
  FrameAddTagSchemaOperation :: Operation Types.FrameAddTagSchemaCommand Types.FrameAddOk Types.CommandError
  GatherRequestedOperation :: Operation Types.GatherAnnotationRequest Types.GatherAnnotationComplete Types.GatherFailed
  GatherResourceRequestedOperation :: Operation Types.GatherResourceRequest Types.GatherResourceComplete Types.GatherResourceFailed
  GatherSummaryRequestedOperation :: Operation Types.GatherSummaryRequest Types.ContextualSummaryResponseBusEnvelope Types.CommandError
  GatherReferencedByRequestedOperation :: Operation Types.GatherReferencedByRequest Types.GatherReferencedByResult Types.CommandError
  GatherLimitsRequestedOperation :: Operation Types.InferenceLimitsRequest Types.InferenceLimitsResult Types.CommandError
  JobCreateOperation :: Operation Types.JobCreateCommand Types.JobCreatedResult Types.CommandError
  JobStatusRequestedOperation :: Operation Types.JobStatusRequest Types.JobStatusResult Types.CommandError
  JobListRequestedOperation :: Operation Types.JobListRequest Types.JobListResult Types.CommandError
  JobLimitsRequestedOperation :: Operation Types.InferenceLimitsRequest Types.InferenceLimitsResult Types.CommandError
  JobCancelRequestedOperation :: Operation Types.JobCancelRequest Types.JobCancelResultBusEnvelope Types.CommandError
  JobClaimOperation :: Operation Types.JobClaimCommand Types.JobClaimedResult Types.CommandError
  ConversationStartRunOperation :: Operation Types.ConversationStartRunCommand Types.EmptyBusPayload Types.CommandError
  ConversationCallToolsOperation :: Operation Types.ConversationCallToolsCommand Types.EmptyBusPayload Types.CommandError
  ConversationReturnToolOperation :: Operation Types.ConversationReturnToolCommand Types.EmptyBusPayload Types.CommandError
  ConversationEndRunOperation :: Operation Types.ConversationEndRunCommand Types.EmptyBusPayload Types.CommandError
  MarkCreateRequestOperation :: Operation Types.MarkCreateRequest Types.MarkCreateOk Types.CommandError
  MarkCommitOperation :: Operation Types.MarkCommitCommand Types.MarkCommitOk Types.CommandError
  MarkDeleteOperation :: Operation Types.MarkDeleteCommand Types.MarkDeleteOk Types.CommandError
  MarkArchiveOperation :: Operation Types.MarkArchiveCommand Types.EmptyBusPayload Types.CommandError
  MarkUnarchiveOperation :: Operation Types.MarkUnarchiveCommand Types.EmptyBusPayload Types.CommandError
  MarkUpdateEntityTypesOperation :: Operation Types.MarkUpdateEntityTypesCommand Types.EmptyBusPayload Types.CommandError
  MarkNameConversationOperation :: Operation Types.MarkNameConversationCommand Types.EmptyBusPayload Types.CommandError
  MatchSearchRequestedOperation :: Operation Types.MatchSearchRequest Types.MatchSearchResult Types.MatchSearchFailed
  MatchResourcesRequestedOperation :: Operation Types.MatchResourcesRequest Types.MatchResourcesResult Types.CommandError
  MatchLimitsRequestedOperation :: Operation Types.InferenceLimitsRequest Types.InferenceLimitsResult Types.CommandError
  WeaveRebuildOperation :: Operation Types.WeaveRebuildCommand Types.EmptyBusPayload Types.CommandError
  SmeltRebuildAnchorsOperation :: Operation Types.SmeltRebuildAnchorsCommand Types.EmptyBusPayload Types.CommandError
  YieldCreateOperation :: Operation Types.YieldCreateCommand Types.YieldCreateOk Types.CommandError
  YieldClonePersistOperation :: Operation Types.YieldClonePersistCommand Types.YieldClonePersistOk Types.CommandError
  YieldUpdateOperation :: Operation Types.YieldUpdateCommand Types.YieldUpdateOk Types.CommandError
  YieldCloneCreateOperation :: Operation Types.YieldCloneCreateCommand Types.YieldCloneCreated Types.CommandError
  YieldCloneResourceRequestedOperation :: Operation Types.YieldCloneResourceRequest Types.GetResourceByTokenResponseBusEnvelope Types.CommandError
  YieldCloneTokenRequestedOperation :: Operation Types.YieldCloneTokenRequest Types.CloneResourceWithTokenResponseBusEnvelope Types.CommandError
  YieldAddTurnOperation :: Operation Types.YieldAddTurnCommand Types.EmptyBusPayload Types.CommandError

data SomeOperation where
  SomeOperation :: Operation input output failure -> SomeOperation

allOperations :: [SomeOperation]
allOperations = [SomeOperation BindUpdateBodyOperation, SomeOperation BrowseResourceRequestedOperation, SomeOperation BrowseResourcesRequestedOperation, SomeOperation BrowseAnnotationRequestedOperation, SomeOperation BrowseAnnotationHistoryRequestedOperation, SomeOperation BrowseEventsRequestedOperation, SomeOperation BrowseEntityTypesRequestedOperation, SomeOperation BrowseTagSchemasRequestedOperation, SomeOperation BrowseEnginesRequestedOperation, SomeOperation BrowseProfilesRequestedOperation, SomeOperation BrowseKbRequestedOperation, SomeOperation BrowseDirectoryRequestedOperation, SomeOperation BrowseConversationsRequestedOperation, SomeOperation FrameAddEntityTypeOperation, SomeOperation FrameAddTagSchemaOperation, SomeOperation GatherRequestedOperation, SomeOperation GatherResourceRequestedOperation, SomeOperation GatherSummaryRequestedOperation, SomeOperation GatherReferencedByRequestedOperation, SomeOperation GatherLimitsRequestedOperation, SomeOperation JobCreateOperation, SomeOperation JobStatusRequestedOperation, SomeOperation JobListRequestedOperation, SomeOperation JobLimitsRequestedOperation, SomeOperation JobCancelRequestedOperation, SomeOperation JobClaimOperation, SomeOperation ConversationStartRunOperation, SomeOperation ConversationCallToolsOperation, SomeOperation ConversationReturnToolOperation, SomeOperation ConversationEndRunOperation, SomeOperation MarkCreateRequestOperation, SomeOperation MarkCommitOperation, SomeOperation MarkDeleteOperation, SomeOperation MarkArchiveOperation, SomeOperation MarkUnarchiveOperation, SomeOperation MarkUpdateEntityTypesOperation, SomeOperation MarkNameConversationOperation, SomeOperation MatchSearchRequestedOperation, SomeOperation MatchResourcesRequestedOperation, SomeOperation MatchLimitsRequestedOperation, SomeOperation WeaveRebuildOperation, SomeOperation SmeltRebuildAnchorsOperation, SomeOperation YieldCreateOperation, SomeOperation YieldClonePersistOperation, SomeOperation YieldUpdateOperation, SomeOperation YieldCloneCreateOperation, SomeOperation YieldCloneResourceRequestedOperation, SomeOperation YieldCloneTokenRequestedOperation, SomeOperation YieldAddTurnOperation]

limitsOperations :: [Operation Types.InferenceLimitsRequest Types.InferenceLimitsResult Types.CommandError]
limitsOperations = [GatherLimitsRequestedOperation, JobLimitsRequestedOperation, MatchLimitsRequestedOperation]

operationChannels :: Operation input output failure -> (Channel 'Global input, Channel 'Global output, Channel 'Global failure)
operationChannels BindUpdateBodyOperation = (BindUpdateBody, BindBodyUpdated, BindBodyUpdateFailed)
operationChannels BrowseResourceRequestedOperation = (BrowseResourceRequested, BrowseResourceResult, BrowseResourceFailed)
operationChannels BrowseResourcesRequestedOperation = (BrowseResourcesRequested, BrowseResourcesResult, BrowseResourcesFailed)
operationChannels BrowseAnnotationRequestedOperation = (BrowseAnnotationRequested, BrowseAnnotationResult, BrowseAnnotationFailed)
operationChannels BrowseAnnotationHistoryRequestedOperation = (BrowseAnnotationHistoryRequested, BrowseAnnotationHistoryResult, BrowseAnnotationHistoryFailed)
operationChannels BrowseEventsRequestedOperation = (BrowseEventsRequested, BrowseEventsResult, BrowseEventsFailed)
operationChannels BrowseEntityTypesRequestedOperation = (BrowseEntityTypesRequested, BrowseEntityTypesResult, BrowseEntityTypesFailed)
operationChannels BrowseTagSchemasRequestedOperation = (BrowseTagSchemasRequested, BrowseTagSchemasResult, BrowseTagSchemasFailed)
operationChannels BrowseEnginesRequestedOperation = (BrowseEnginesRequested, BrowseEnginesResult, BrowseEnginesFailed)
operationChannels BrowseProfilesRequestedOperation = (BrowseProfilesRequested, BrowseProfilesResult, BrowseProfilesFailed)
operationChannels BrowseKbRequestedOperation = (BrowseKbRequested, BrowseKbResult, BrowseKbFailed)
operationChannels BrowseDirectoryRequestedOperation = (BrowseDirectoryRequested, BrowseDirectoryResult, BrowseDirectoryFailed)
operationChannels BrowseConversationsRequestedOperation = (BrowseConversationsRequested, BrowseConversationsResult, BrowseConversationsFailed)
operationChannels FrameAddEntityTypeOperation = (FrameAddEntityType, FrameEntityTypeAddOk, FrameEntityTypeAddFailed)
operationChannels FrameAddTagSchemaOperation = (FrameAddTagSchema, FrameTagSchemaAddOk, FrameTagSchemaAddFailed)
operationChannels GatherRequestedOperation = (GatherRequested, GatherComplete, GatherFailed)
operationChannels GatherResourceRequestedOperation = (GatherResourceRequested, GatherResourceComplete, GatherResourceFailed)
operationChannels GatherSummaryRequestedOperation = (GatherSummaryRequested, GatherSummaryResult, GatherSummaryFailed)
operationChannels GatherReferencedByRequestedOperation = (GatherReferencedByRequested, GatherReferencedByResult, GatherReferencedByFailed)
operationChannels GatherLimitsRequestedOperation = (GatherLimitsRequested, GatherLimitsResult, GatherLimitsFailed)
operationChannels JobCreateOperation = (JobCreate, JobCreated, JobCreateFailed)
operationChannels JobStatusRequestedOperation = (JobStatusRequested, JobStatusResult, JobStatusFailed)
operationChannels JobListRequestedOperation = (JobListRequested, JobListResult, JobListFailed)
operationChannels JobLimitsRequestedOperation = (JobLimitsRequested, JobLimitsResult, JobLimitsFailed)
operationChannels JobCancelRequestedOperation = (JobCancelRequested, JobCancelOk, JobCancelFailed)
operationChannels JobClaimOperation = (JobClaim, JobClaimed, JobClaimFailed)
operationChannels ConversationStartRunOperation = (ConversationStartRun, ConversationStartRunOk, ConversationStartRunFailed)
operationChannels ConversationCallToolsOperation = (ConversationCallTools, ConversationCallToolsOk, ConversationCallToolsFailed)
operationChannels ConversationReturnToolOperation = (ConversationReturnTool, ConversationReturnToolOk, ConversationReturnToolFailed)
operationChannels ConversationEndRunOperation = (ConversationEndRun, ConversationEndRunOk, ConversationEndRunFailed)
operationChannels MarkCreateRequestOperation = (MarkCreateRequest, MarkCreateOk, MarkCreateFailed)
operationChannels MarkCommitOperation = (MarkCommit, MarkCommitOk, MarkCommitFailed)
operationChannels MarkDeleteOperation = (MarkDelete, MarkDeleteOk, MarkDeleteFailed)
operationChannels MarkArchiveOperation = (MarkArchive, MarkArchiveOk, MarkArchiveFailed)
operationChannels MarkUnarchiveOperation = (MarkUnarchive, MarkUnarchiveOk, MarkUnarchiveFailed)
operationChannels MarkUpdateEntityTypesOperation = (MarkUpdateEntityTypes, MarkUpdateEntityTypesOk, MarkUpdateEntityTypesFailed)
operationChannels MarkNameConversationOperation = (MarkNameConversation, MarkNameConversationOk, MarkNameConversationFailed)
operationChannels MatchSearchRequestedOperation = (MatchSearchRequested, MatchSearchResults, MatchSearchFailed)
operationChannels MatchResourcesRequestedOperation = (MatchResourcesRequested, MatchResourcesResult, MatchResourcesFailed)
operationChannels MatchLimitsRequestedOperation = (MatchLimitsRequested, MatchLimitsResult, MatchLimitsFailed)
operationChannels WeaveRebuildOperation = (WeaveRebuild, WeaveRebuildOk, WeaveRebuildFailed)
operationChannels SmeltRebuildAnchorsOperation = (SmeltRebuildAnchors, SmeltRebuildAnchorsOk, SmeltRebuildAnchorsFailed)
operationChannels YieldCreateOperation = (YieldCreate, YieldCreateOk, YieldCreateFailed)
operationChannels YieldClonePersistOperation = (YieldClonePersist, YieldClonePersistOk, YieldClonePersistFailed)
operationChannels YieldUpdateOperation = (YieldUpdate, YieldUpdateOk, YieldUpdateFailed)
operationChannels YieldCloneCreateOperation = (YieldCloneCreate, YieldCloneCreated, YieldCloneCreateFailed)
operationChannels YieldCloneResourceRequestedOperation = (YieldCloneResourceRequested, YieldCloneResourceResult, YieldCloneResourceFailed)
operationChannels YieldCloneTokenRequestedOperation = (YieldCloneTokenRequested, YieldCloneTokenGenerated, YieldCloneTokenFailed)
operationChannels YieldAddTurnOperation = (YieldAddTurn, YieldAddTurnOk, YieldAddTurnFailed)

-- | What an operation's reply states beside its response: each a member of its request, which the gateway states again.
operationReplyNames :: Operation input output failure -> [Text]
operationReplyNames BindUpdateBodyOperation = []
operationReplyNames BrowseResourceRequestedOperation = []
operationReplyNames BrowseResourcesRequestedOperation = []
operationReplyNames BrowseAnnotationRequestedOperation = []
operationReplyNames BrowseAnnotationHistoryRequestedOperation = []
operationReplyNames BrowseEventsRequestedOperation = []
operationReplyNames BrowseEntityTypesRequestedOperation = []
operationReplyNames BrowseTagSchemasRequestedOperation = []
operationReplyNames BrowseEnginesRequestedOperation = []
operationReplyNames BrowseProfilesRequestedOperation = []
operationReplyNames BrowseKbRequestedOperation = []
operationReplyNames BrowseDirectoryRequestedOperation = []
operationReplyNames BrowseConversationsRequestedOperation = []
operationReplyNames FrameAddEntityTypeOperation = []
operationReplyNames FrameAddTagSchemaOperation = []
operationReplyNames GatherRequestedOperation = ["annotationId"]
operationReplyNames GatherResourceRequestedOperation = ["resourceId"]
operationReplyNames GatherSummaryRequestedOperation = []
operationReplyNames GatherReferencedByRequestedOperation = []
operationReplyNames GatherLimitsRequestedOperation = []
operationReplyNames JobCreateOperation = []
operationReplyNames JobStatusRequestedOperation = []
operationReplyNames JobListRequestedOperation = []
operationReplyNames JobLimitsRequestedOperation = []
operationReplyNames JobCancelRequestedOperation = []
operationReplyNames JobClaimOperation = []
operationReplyNames ConversationStartRunOperation = []
operationReplyNames ConversationCallToolsOperation = []
operationReplyNames ConversationReturnToolOperation = []
operationReplyNames ConversationEndRunOperation = []
operationReplyNames MarkCreateRequestOperation = []
operationReplyNames MarkCommitOperation = []
operationReplyNames MarkDeleteOperation = []
operationReplyNames MarkArchiveOperation = []
operationReplyNames MarkUnarchiveOperation = []
operationReplyNames MarkUpdateEntityTypesOperation = []
operationReplyNames MarkNameConversationOperation = []
operationReplyNames MatchSearchRequestedOperation = ["referenceId"]
operationReplyNames MatchResourcesRequestedOperation = []
operationReplyNames MatchLimitsRequestedOperation = []
operationReplyNames WeaveRebuildOperation = []
operationReplyNames SmeltRebuildAnchorsOperation = []
operationReplyNames YieldCreateOperation = []
operationReplyNames YieldClonePersistOperation = []
operationReplyNames YieldUpdateOperation = []
operationReplyNames YieldCloneCreateOperation = []
operationReplyNames YieldCloneResourceRequestedOperation = []
operationReplyNames YieldCloneTokenRequestedOperation = []
operationReplyNames YieldAddTurnOperation = []

-- | What an operation's failure states again from its request beside the error: each a member its request requires, which answer takes from the request, or from the payload of a request it refused.
operationFailureNames :: Operation input output failure -> [Text]
operationFailureNames BindUpdateBodyOperation = []
operationFailureNames BrowseResourceRequestedOperation = []
operationFailureNames BrowseResourcesRequestedOperation = []
operationFailureNames BrowseAnnotationRequestedOperation = []
operationFailureNames BrowseAnnotationHistoryRequestedOperation = []
operationFailureNames BrowseEventsRequestedOperation = []
operationFailureNames BrowseEntityTypesRequestedOperation = []
operationFailureNames BrowseTagSchemasRequestedOperation = []
operationFailureNames BrowseEnginesRequestedOperation = []
operationFailureNames BrowseProfilesRequestedOperation = []
operationFailureNames BrowseKbRequestedOperation = []
operationFailureNames BrowseDirectoryRequestedOperation = ["path"]
operationFailureNames BrowseConversationsRequestedOperation = []
operationFailureNames FrameAddEntityTypeOperation = []
operationFailureNames FrameAddTagSchemaOperation = []
operationFailureNames GatherRequestedOperation = ["annotationId"]
operationFailureNames GatherResourceRequestedOperation = ["resourceId"]
operationFailureNames GatherSummaryRequestedOperation = []
operationFailureNames GatherReferencedByRequestedOperation = []
operationFailureNames GatherLimitsRequestedOperation = []
operationFailureNames JobCreateOperation = []
operationFailureNames JobStatusRequestedOperation = []
operationFailureNames JobListRequestedOperation = []
operationFailureNames JobLimitsRequestedOperation = []
operationFailureNames JobCancelRequestedOperation = []
operationFailureNames JobClaimOperation = []
operationFailureNames ConversationStartRunOperation = []
operationFailureNames ConversationCallToolsOperation = []
operationFailureNames ConversationReturnToolOperation = []
operationFailureNames ConversationEndRunOperation = []
operationFailureNames MarkCreateRequestOperation = []
operationFailureNames MarkCommitOperation = []
operationFailureNames MarkDeleteOperation = []
operationFailureNames MarkArchiveOperation = []
operationFailureNames MarkUnarchiveOperation = []
operationFailureNames MarkUpdateEntityTypesOperation = []
operationFailureNames MarkNameConversationOperation = []
operationFailureNames MatchSearchRequestedOperation = ["referenceId"]
operationFailureNames MatchResourcesRequestedOperation = []
operationFailureNames MatchLimitsRequestedOperation = []
operationFailureNames WeaveRebuildOperation = []
operationFailureNames SmeltRebuildAnchorsOperation = []
operationFailureNames YieldCreateOperation = []
operationFailureNames YieldClonePersistOperation = []
operationFailureNames YieldUpdateOperation = []
operationFailureNames YieldCloneCreateOperation = []
operationFailureNames YieldCloneResourceRequestedOperation = []
operationFailureNames YieldCloneTokenRequestedOperation = []
operationFailureNames YieldAddTurnOperation = []
