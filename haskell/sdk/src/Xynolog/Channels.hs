-- Generated from protocol/specs/src/bus/registry.json; do not edit.
-- Regenerate: make generate (codegen/lib/haskell_sdk/haskell_sdk.ml)
{-# LANGUAGE DataKinds #-}
{-# LANGUAGE GADTs #-}
{-# LANGUAGE KindSignatures #-}
{-# LANGUAGE OverloadedStrings #-}

module Xynolog.Channels (Scope (..), ScopeArg (..), Channel (..), channelName, channelNames, module Xynolog.Internal.Generated.ChannelFacts, globalChannels, scopedChannels, persistedEventTypes, encodePayload, decodePayload, Operation (..), SomeOperation (..), allOperations, limitsOperations, operationChannels, operationReplyNames, operationFailureNames) where

import Data.Aeson (Value, parseJSON, toJSON)
import Data.Aeson.Types (parseEither)
import Data.Text (Text)
import Xynolog.Internal.Generated.ChannelFacts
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
  -- | Persist a detection unit's annotations as ONE acknowledged batch. Answered only after every
  -- annotation is in the event log, so a worker can gate unit completion on durability instead of
  -- on emission — which is what makes an Archivist outage a delay rather than silent data loss.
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
  JobAssigned :: Channel 'Scoped Types.StoredEventResponse
  JobCancelAccepted :: Channel 'Scoped Types.StoredEventResponse
  JobReleased :: Channel 'Scoped Types.StoredEventResponse
  JobCompleted :: Channel 'Scoped Types.StoredEventResponse
  JobFailed :: Channel 'Scoped Types.StoredEventResponse
  JobCancelled :: Channel 'Scoped Types.StoredEventResponse
  JobAppend :: Channel 'Global Types.JobAppendCommand
  JobAppendOk :: Channel 'Global Types.JobAppendOk
  JobAppendFailed :: Channel 'Global Types.CommandError
  JobReportProgress :: Channel 'Global Types.JobReportProgressCommand
  JobCheckpoint :: Channel 'Global Types.JobCheckpointCommand
  JobAnnounce :: Channel 'Global Types.JobAnnouncement
  JobStatusRequested :: Channel 'Global Types.JobStatusRequest
  JobListRequested :: Channel 'Global Types.JobListRequest
  JobCreate :: Channel 'Global Types.JobCreateCommand
  JobAsk :: Channel 'Global Types.JobAskCommand
  JobTake :: Channel 'Global Types.JobTakeCommand
  JobClaim :: Channel 'Global Types.JobClaimCommand
  JobSettle :: Channel 'Global Types.JobSettleCommand
  JobCancelRequested :: Channel 'Global Types.JobCancelRequest
  JobRegisterWorkers :: Channel 'Global Types.JobRegisterWorkersCommand
  JobWorkersRequested :: Channel 'Global Types.JobWorkersRequest
  JobStatusResult :: Channel 'Global Types.JobStatusResult
  JobStatusFailed :: Channel 'Global Types.CommandError
  JobListResult :: Channel 'Global Types.JobListResult
  JobListFailed :: Channel 'Global Types.CommandError
  JobCreated :: Channel 'Global Types.JobCreatedResult
  JobCreateFailed :: Channel 'Global Types.CommandError
  JobAskOk :: Channel 'Global Types.JobCreatedResult
  JobAskFailed :: Channel 'Global Types.CommandError
  JobTakeOk :: Channel 'Global Types.JobTakeResult
  JobTakeFailed :: Channel 'Global Types.CommandError
  JobClaimed :: Channel 'Global Types.JobClaimedResult
  JobClaimFailed :: Channel 'Global Types.CommandError
  JobSettleOk :: Channel 'Global Types.JobSettleResult
  JobSettleFailed :: Channel 'Global Types.CommandError
  JobCancelOk :: Channel 'Global Types.JobCancelResult
  JobCancelFailed :: Channel 'Global Types.CommandError
  JobRegisterWorkersOk :: Channel 'Global Types.JobRegisterWorkersResult
  JobRegisterWorkersFailed :: Channel 'Global Types.CommandError
  JobWorkersResult :: Channel 'Global Types.JobWorkersResult
  JobWorkersFailed :: Channel 'Global Types.CommandError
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
  -- | Emitted by the Weaver after applying an event (or a batch's last event) for a resource to the
  -- graph. \`sequenceNumber\` is the resource-stream sequence of the last applied event. Folded by
  -- the Librarian's \`WeaveProgress\` into a process-local applied map that its \`when\_applied\`
  -- barrier awaits. The Weaver runs as its own process, so the signal reaches the fold over the
  -- bus.
  WeaveApplied :: Channel 'Global Types.WeaveApplied
  SmeltSettled :: Channel 'Global Types.SmeltSettled
  WeaveRebuild :: Channel 'Global Types.WeaveRebuildCommand
  WeaveRebuildOk :: Channel 'Global Types.EmptyBusPayload
  WeaveRebuildFailed :: Channel 'Global Types.CommandError
  SettingsThemeChanged :: Channel 'Global Types.SettingsThemeChangedEvent
  SettingsLineNumbersToggled :: Channel 'Global Types.EmptyBusPayload
  SettingsLocaleChanged :: Channel 'Global Types.SettingsLocaleChangedEvent
  SettingsHoverDelayChanged :: Channel 'Global Types.SettingsHoverDelayChangedEvent
  -- | Written by the \`\/bus\/subscribe\` handler when a scoped entry carries no \`lastEventId\`, and
  -- when it cannot be honoured — the watermark is unparseable or names another scope, the record
  -- no longer holds the events after it, or the record could not be read. The client falls back
  -- to invalidating what it caches for that scope and re-reading it.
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
channelName JobAssigned = "job:assigned"
channelName JobCancelAccepted = "job:cancel-accepted"
channelName JobReleased = "job:released"
channelName JobCompleted = "job:completed"
channelName JobFailed = "job:failed"
channelName JobCancelled = "job:cancelled"
channelName JobAppend = "job:append"
channelName JobAppendOk = "job:append-ok"
channelName JobAppendFailed = "job:append-failed"
channelName JobReportProgress = "job:report-progress"
channelName JobCheckpoint = "job:checkpoint"
channelName JobAnnounce = "job:announce"
channelName JobStatusRequested = "job:status-requested"
channelName JobListRequested = "job:list-requested"
channelName JobCreate = "job:create"
channelName JobAsk = "job:ask"
channelName JobTake = "job:take"
channelName JobClaim = "job:claim"
channelName JobSettle = "job:settle"
channelName JobCancelRequested = "job:cancel-requested"
channelName JobRegisterWorkers = "job:register-workers"
channelName JobWorkersRequested = "job:workers-requested"
channelName JobStatusResult = "job:status-result"
channelName JobStatusFailed = "job:status-failed"
channelName JobListResult = "job:list-result"
channelName JobListFailed = "job:list-failed"
channelName JobCreated = "job:created"
channelName JobCreateFailed = "job:create-failed"
channelName JobAskOk = "job:ask-ok"
channelName JobAskFailed = "job:ask-failed"
channelName JobTakeOk = "job:take-ok"
channelName JobTakeFailed = "job:take-failed"
channelName JobClaimed = "job:claimed"
channelName JobClaimFailed = "job:claim-failed"
channelName JobSettleOk = "job:settle-ok"
channelName JobSettleFailed = "job:settle-failed"
channelName JobCancelOk = "job:cancel-ok"
channelName JobCancelFailed = "job:cancel-failed"
channelName JobRegisterWorkersOk = "job:register-workers-ok"
channelName JobRegisterWorkersFailed = "job:register-workers-failed"
channelName JobWorkersResult = "job:workers-result"
channelName JobWorkersFailed = "job:workers-failed"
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
channelName SettingsThemeChanged = "settings:theme-changed"
channelName SettingsLineNumbersToggled = "settings:line-numbers-toggled"
channelName SettingsLocaleChanged = "settings:locale-changed"
channelName SettingsHoverDelayChanged = "settings:hover-delay-changed"
channelName BusResumeGap = "bus:resume-gap"
channelName SessionJoined = "session:joined"
channelName SessionLeft = "session:left"

channelNames :: [Text]
channelNames = ["yield:created", "yield:cloned", "yield:updated", "yield:moved", "yield:representation-added", "yield:representation-removed", "yield:turn-added", "yield:create", "yield:clone-persist", "yield:update", "yield:clone", "yield:clone-token-requested", "yield:clone-resource-requested", "yield:clone-create", "yield:create-ok", "yield:create-failed", "yield:clone-persist-ok", "yield:clone-persist-failed", "yield:update-ok", "yield:update-failed", "yield:clone-token-generated", "yield:clone-token-failed", "yield:clone-resource-result", "yield:clone-resource-failed", "yield:clone-created", "yield:clone-create-failed", "yield:add-turn", "yield:add-turn-ok", "yield:add-turn-failed", "mark:added", "mark:removed", "mark:body-updated", "mark:entity-tag-added", "mark:entity-tag-removed", "mark:archived", "mark:unarchived", "mark:conversation-named", "mark:create-request", "mark:delete", "mark:update-body", "mark:archive", "mark:unarchive", "mark:update-entity-types", "mark:create-ok", "mark:create-failed", "mark:commit", "mark:commit-ok", "mark:commit-failed", "mark:delete-ok", "mark:delete-failed", "mark:archive-ok", "mark:archive-failed", "mark:unarchive-ok", "mark:unarchive-failed", "mark:update-entity-types-ok", "mark:update-entity-types-failed", "mark:name-conversation", "mark:name-conversation-ok", "mark:name-conversation-failed", "mark:body-update-failed", "mark:requested", "mark:submit", "mark:create-error", "mark:delete-error", "bind:body-error", "frame:entity-type-added", "frame:tag-schema-added", "frame:add-entity-type", "frame:add-tag-schema", "frame:entity-type-add-ok", "frame:entity-type-add-failed", "frame:tag-schema-add-ok", "frame:tag-schema-add-failed", "principal:profiled", "principal:profile", "bind:initiate", "bind:update-body", "bind:body-updated", "bind:body-update-failed", "match:search-requested", "match:search-results", "match:search-failed", "match:resources-requested", "match:resources-result", "match:resources-failed", "match:limits-requested", "match:limits-result", "match:limits-failed", "gather:requested", "gather:complete", "gather:failed", "gather:resource-requested", "gather:resource-complete", "gather:resource-failed", "gather:summary-requested", "gather:summary-result", "gather:summary-failed", "gather:referenced-by-requested", "gather:referenced-by-result", "gather:referenced-by-failed", "gather:limits-requested", "gather:limits-result", "gather:limits-failed", "browse:resource-requested", "browse:resource-result", "browse:resource-failed", "browse:resources-requested", "browse:resources-result", "browse:resources-failed", "browse:annotation-requested", "browse:annotation-result", "browse:annotation-failed", "browse:events-requested", "browse:events-result", "browse:events-failed", "browse:annotation-history-requested", "browse:annotation-history-result", "browse:annotation-history-failed", "browse:entity-types-requested", "browse:entity-types-result", "browse:entity-types-failed", "browse:tag-schemas-requested", "browse:tag-schemas-result", "browse:tag-schemas-failed", "browse:engines-requested", "browse:engines-result", "browse:engines-failed", "browse:profiles-requested", "browse:profiles-result", "browse:profiles-failed", "browse:kb-requested", "browse:kb-result", "browse:kb-failed", "browse:directory-requested", "browse:directory-result", "browse:directory-failed", "browse:conversations-requested", "browse:conversations-result", "browse:conversations-failed", "browse:click", "browse:resource-open", "browse:resource-viewed", "browse:entity-type-clicked", "panel:toggle", "panel:open", "panel:close", "shell:sidebar-toggle", "tabs:close", "tabs:reorder", "nav:link-clicked", "nav:push", "nav:external", "beckon:hover", "beckon:focus", "beckon:sparkle", "job:assigned", "job:cancel-accepted", "job:released", "job:completed", "job:failed", "job:cancelled", "job:append", "job:append-ok", "job:append-failed", "job:report-progress", "job:checkpoint", "job:announce", "job:status-requested", "job:list-requested", "job:create", "job:ask", "job:take", "job:claim", "job:settle", "job:cancel-requested", "job:register-workers", "job:workers-requested", "job:status-result", "job:status-failed", "job:list-result", "job:list-failed", "job:created", "job:create-failed", "job:ask-ok", "job:ask-failed", "job:take-ok", "job:take-failed", "job:claimed", "job:claim-failed", "job:settle-ok", "job:settle-failed", "job:cancel-ok", "job:cancel-failed", "job:register-workers-ok", "job:register-workers-failed", "job:workers-result", "job:workers-failed", "conversation:run-started", "conversation:tools-called", "conversation:tool-returned", "conversation:run-ended", "conversation:start-run", "conversation:start-run-ok", "conversation:start-run-failed", "conversation:call-tools", "conversation:call-tools-ok", "conversation:call-tools-failed", "conversation:return-tool", "conversation:return-tool-ok", "conversation:return-tool-failed", "conversation:end-run", "conversation:end-run-ok", "conversation:end-run-failed", "weave:applied", "smelt:settled", "weave:rebuild", "weave:rebuild-ok", "weave:rebuild-failed", "settings:theme-changed", "settings:line-numbers-toggled", "settings:locale-changed", "settings:hover-delay-changed", "bus:resume-gap", "session:joined", "session:left"]

-- | The global channels a full client subscribes to: the replies to its requests, and what every client is told.
globalChannels :: [Text]
globalChannels = ["yield:created", "yield:cloned", "yield:updated", "yield:moved", "yield:turn-added", "yield:create-ok", "yield:create-failed", "yield:clone-persist-ok", "yield:clone-persist-failed", "yield:update-ok", "yield:update-failed", "yield:clone-token-generated", "yield:clone-token-failed", "yield:clone-resource-result", "yield:clone-resource-failed", "yield:clone-created", "yield:clone-create-failed", "yield:add-turn-ok", "yield:add-turn-failed", "mark:conversation-named", "mark:create-ok", "mark:create-failed", "mark:commit-ok", "mark:commit-failed", "mark:delete-ok", "mark:delete-failed", "mark:archive-ok", "mark:archive-failed", "mark:unarchive-ok", "mark:unarchive-failed", "mark:update-entity-types-ok", "mark:update-entity-types-failed", "mark:name-conversation-ok", "mark:name-conversation-failed", "frame:entity-type-added", "frame:tag-schema-added", "frame:entity-type-add-ok", "frame:entity-type-add-failed", "frame:tag-schema-add-ok", "frame:tag-schema-add-failed", "bind:body-updated", "bind:body-update-failed", "match:search-results", "match:search-failed", "match:resources-result", "match:resources-failed", "match:limits-result", "match:limits-failed", "gather:complete", "gather:failed", "gather:resource-complete", "gather:resource-failed", "gather:summary-result", "gather:summary-failed", "gather:referenced-by-result", "gather:referenced-by-failed", "gather:limits-result", "gather:limits-failed", "browse:resource-result", "browse:resource-failed", "browse:resources-result", "browse:resources-failed", "browse:annotation-result", "browse:annotation-failed", "browse:events-result", "browse:events-failed", "browse:annotation-history-result", "browse:annotation-history-failed", "browse:entity-types-result", "browse:entity-types-failed", "browse:tag-schemas-result", "browse:tag-schemas-failed", "browse:engines-result", "browse:engines-failed", "browse:profiles-result", "browse:profiles-failed", "browse:kb-result", "browse:kb-failed", "browse:directory-result", "browse:directory-failed", "browse:conversations-result", "browse:conversations-failed", "browse:click", "browse:resource-open", "browse:resource-viewed", "beckon:focus", "beckon:sparkle", "job:append-ok", "job:append-failed", "job:announce", "job:status-result", "job:status-failed", "job:list-result", "job:list-failed", "job:created", "job:create-failed", "job:ask-ok", "job:ask-failed", "job:take-ok", "job:take-failed", "job:claimed", "job:claim-failed", "job:settle-ok", "job:settle-failed", "job:cancel-ok", "job:cancel-failed", "job:register-workers-ok", "job:register-workers-failed", "job:workers-result", "job:workers-failed", "conversation:run-started", "conversation:run-ended", "conversation:start-run-ok", "conversation:start-run-failed", "conversation:call-tools-ok", "conversation:call-tools-failed", "conversation:return-tool-ok", "conversation:return-tool-failed", "conversation:end-run-ok", "conversation:end-run-failed", "smelt:settled", "weave:rebuild-ok", "weave:rebuild-failed", "bus:resume-gap", "session:joined", "session:left"]

-- | The channels a subscriber hears by holding their resource's scope.
scopedChannels :: [Text]
scopedChannels = ["yield:representation-added", "yield:representation-removed", "mark:added", "mark:removed", "mark:body-updated", "mark:entity-tag-added", "mark:entity-tag-removed", "mark:archived", "mark:unarchived", "job:assigned", "job:cancel-accepted", "job:released", "job:completed", "job:failed", "job:cancelled"]

-- | The types of the events of the record.
persistedEventTypes :: [Text]
persistedEventTypes = ["yield:created", "yield:cloned", "yield:updated", "yield:moved", "yield:representation-added", "yield:representation-removed", "yield:turn-added", "mark:added", "mark:removed", "mark:body-updated", "mark:entity-tag-added", "mark:entity-tag-removed", "mark:archived", "mark:unarchived", "mark:conversation-named", "frame:entity-type-added", "frame:tag-schema-added", "principal:profiled", "job:assigned", "job:cancel-accepted", "job:released", "job:completed", "job:failed", "job:cancelled", "conversation:run-started", "conversation:tools-called", "conversation:tool-returned", "conversation:run-ended"]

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
encodePayload JobAssigned = toJSON
encodePayload JobCancelAccepted = toJSON
encodePayload JobReleased = toJSON
encodePayload JobCompleted = toJSON
encodePayload JobFailed = toJSON
encodePayload JobCancelled = toJSON
encodePayload JobAppend = toJSON
encodePayload JobAppendOk = toJSON
encodePayload JobAppendFailed = toJSON
encodePayload JobReportProgress = toJSON
encodePayload JobCheckpoint = toJSON
encodePayload JobAnnounce = toJSON
encodePayload JobStatusRequested = toJSON
encodePayload JobListRequested = toJSON
encodePayload JobCreate = toJSON
encodePayload JobAsk = toJSON
encodePayload JobTake = toJSON
encodePayload JobClaim = toJSON
encodePayload JobSettle = toJSON
encodePayload JobCancelRequested = toJSON
encodePayload JobRegisterWorkers = toJSON
encodePayload JobWorkersRequested = toJSON
encodePayload JobStatusResult = toJSON
encodePayload JobStatusFailed = toJSON
encodePayload JobListResult = toJSON
encodePayload JobListFailed = toJSON
encodePayload JobCreated = toJSON
encodePayload JobCreateFailed = toJSON
encodePayload JobAskOk = toJSON
encodePayload JobAskFailed = toJSON
encodePayload JobTakeOk = toJSON
encodePayload JobTakeFailed = toJSON
encodePayload JobClaimed = toJSON
encodePayload JobClaimFailed = toJSON
encodePayload JobSettleOk = toJSON
encodePayload JobSettleFailed = toJSON
encodePayload JobCancelOk = toJSON
encodePayload JobCancelFailed = toJSON
encodePayload JobRegisterWorkersOk = toJSON
encodePayload JobRegisterWorkersFailed = toJSON
encodePayload JobWorkersResult = toJSON
encodePayload JobWorkersFailed = toJSON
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
decodePayload JobAssigned = parseEither parseJSON . Required.channelValue (channelName JobAssigned)
decodePayload JobCancelAccepted = parseEither parseJSON . Required.channelValue (channelName JobCancelAccepted)
decodePayload JobReleased = parseEither parseJSON . Required.channelValue (channelName JobReleased)
decodePayload JobCompleted = parseEither parseJSON . Required.channelValue (channelName JobCompleted)
decodePayload JobFailed = parseEither parseJSON . Required.channelValue (channelName JobFailed)
decodePayload JobCancelled = parseEither parseJSON . Required.channelValue (channelName JobCancelled)
decodePayload JobAppend = parseEither parseJSON . Required.channelValue (channelName JobAppend)
decodePayload JobAppendOk = parseEither parseJSON . Required.channelValue (channelName JobAppendOk)
decodePayload JobAppendFailed = parseEither parseJSON . Required.channelValue (channelName JobAppendFailed)
decodePayload JobReportProgress = parseEither parseJSON . Required.channelValue (channelName JobReportProgress)
decodePayload JobCheckpoint = parseEither parseJSON . Required.channelValue (channelName JobCheckpoint)
decodePayload JobAnnounce = parseEither parseJSON . Required.channelValue (channelName JobAnnounce)
decodePayload JobStatusRequested = parseEither parseJSON . Required.channelValue (channelName JobStatusRequested)
decodePayload JobListRequested = parseEither parseJSON . Required.channelValue (channelName JobListRequested)
decodePayload JobCreate = parseEither parseJSON . Required.channelValue (channelName JobCreate)
decodePayload JobAsk = parseEither parseJSON . Required.channelValue (channelName JobAsk)
decodePayload JobTake = parseEither parseJSON . Required.channelValue (channelName JobTake)
decodePayload JobClaim = parseEither parseJSON . Required.channelValue (channelName JobClaim)
decodePayload JobSettle = parseEither parseJSON . Required.channelValue (channelName JobSettle)
decodePayload JobCancelRequested = parseEither parseJSON . Required.channelValue (channelName JobCancelRequested)
decodePayload JobRegisterWorkers = parseEither parseJSON . Required.channelValue (channelName JobRegisterWorkers)
decodePayload JobWorkersRequested = parseEither parseJSON . Required.channelValue (channelName JobWorkersRequested)
decodePayload JobStatusResult = parseEither parseJSON . Required.channelValue (channelName JobStatusResult)
decodePayload JobStatusFailed = parseEither parseJSON . Required.channelValue (channelName JobStatusFailed)
decodePayload JobListResult = parseEither parseJSON . Required.channelValue (channelName JobListResult)
decodePayload JobListFailed = parseEither parseJSON . Required.channelValue (channelName JobListFailed)
decodePayload JobCreated = parseEither parseJSON . Required.channelValue (channelName JobCreated)
decodePayload JobCreateFailed = parseEither parseJSON . Required.channelValue (channelName JobCreateFailed)
decodePayload JobAskOk = parseEither parseJSON . Required.channelValue (channelName JobAskOk)
decodePayload JobAskFailed = parseEither parseJSON . Required.channelValue (channelName JobAskFailed)
decodePayload JobTakeOk = parseEither parseJSON . Required.channelValue (channelName JobTakeOk)
decodePayload JobTakeFailed = parseEither parseJSON . Required.channelValue (channelName JobTakeFailed)
decodePayload JobClaimed = parseEither parseJSON . Required.channelValue (channelName JobClaimed)
decodePayload JobClaimFailed = parseEither parseJSON . Required.channelValue (channelName JobClaimFailed)
decodePayload JobSettleOk = parseEither parseJSON . Required.channelValue (channelName JobSettleOk)
decodePayload JobSettleFailed = parseEither parseJSON . Required.channelValue (channelName JobSettleFailed)
decodePayload JobCancelOk = parseEither parseJSON . Required.channelValue (channelName JobCancelOk)
decodePayload JobCancelFailed = parseEither parseJSON . Required.channelValue (channelName JobCancelFailed)
decodePayload JobRegisterWorkersOk = parseEither parseJSON . Required.channelValue (channelName JobRegisterWorkersOk)
decodePayload JobRegisterWorkersFailed = parseEither parseJSON . Required.channelValue (channelName JobRegisterWorkersFailed)
decodePayload JobWorkersResult = parseEither parseJSON . Required.channelValue (channelName JobWorkersResult)
decodePayload JobWorkersFailed = parseEither parseJSON . Required.channelValue (channelName JobWorkersFailed)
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
  JobAskOperation :: Operation Types.JobAskCommand Types.JobCreatedResult Types.CommandError
  JobStatusRequestedOperation :: Operation Types.JobStatusRequest Types.JobStatusResult Types.CommandError
  JobListRequestedOperation :: Operation Types.JobListRequest Types.JobListResult Types.CommandError
  JobTakeOperation :: Operation Types.JobTakeCommand Types.JobTakeResult Types.CommandError
  JobClaimOperation :: Operation Types.JobClaimCommand Types.JobClaimedResult Types.CommandError
  JobSettleOperation :: Operation Types.JobSettleCommand Types.JobSettleResult Types.CommandError
  JobCancelRequestedOperation :: Operation Types.JobCancelRequest Types.JobCancelResult Types.CommandError
  JobRegisterWorkersOperation :: Operation Types.JobRegisterWorkersCommand Types.JobRegisterWorkersResult Types.CommandError
  JobWorkersRequestedOperation :: Operation Types.JobWorkersRequest Types.JobWorkersResult Types.CommandError
  JobAppendOperation :: Operation Types.JobAppendCommand Types.JobAppendOk Types.CommandError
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
allOperations = [SomeOperation BindUpdateBodyOperation, SomeOperation BrowseResourceRequestedOperation, SomeOperation BrowseResourcesRequestedOperation, SomeOperation BrowseAnnotationRequestedOperation, SomeOperation BrowseAnnotationHistoryRequestedOperation, SomeOperation BrowseEventsRequestedOperation, SomeOperation BrowseEntityTypesRequestedOperation, SomeOperation BrowseTagSchemasRequestedOperation, SomeOperation BrowseEnginesRequestedOperation, SomeOperation BrowseProfilesRequestedOperation, SomeOperation BrowseKbRequestedOperation, SomeOperation BrowseDirectoryRequestedOperation, SomeOperation BrowseConversationsRequestedOperation, SomeOperation FrameAddEntityTypeOperation, SomeOperation FrameAddTagSchemaOperation, SomeOperation GatherRequestedOperation, SomeOperation GatherResourceRequestedOperation, SomeOperation GatherSummaryRequestedOperation, SomeOperation GatherReferencedByRequestedOperation, SomeOperation GatherLimitsRequestedOperation, SomeOperation JobCreateOperation, SomeOperation JobAskOperation, SomeOperation JobStatusRequestedOperation, SomeOperation JobListRequestedOperation, SomeOperation JobTakeOperation, SomeOperation JobClaimOperation, SomeOperation JobSettleOperation, SomeOperation JobCancelRequestedOperation, SomeOperation JobRegisterWorkersOperation, SomeOperation JobWorkersRequestedOperation, SomeOperation JobAppendOperation, SomeOperation ConversationStartRunOperation, SomeOperation ConversationCallToolsOperation, SomeOperation ConversationReturnToolOperation, SomeOperation ConversationEndRunOperation, SomeOperation MarkCreateRequestOperation, SomeOperation MarkCommitOperation, SomeOperation MarkDeleteOperation, SomeOperation MarkArchiveOperation, SomeOperation MarkUnarchiveOperation, SomeOperation MarkUpdateEntityTypesOperation, SomeOperation MarkNameConversationOperation, SomeOperation MatchSearchRequestedOperation, SomeOperation MatchResourcesRequestedOperation, SomeOperation MatchLimitsRequestedOperation, SomeOperation WeaveRebuildOperation, SomeOperation YieldCreateOperation, SomeOperation YieldClonePersistOperation, SomeOperation YieldUpdateOperation, SomeOperation YieldCloneCreateOperation, SomeOperation YieldCloneResourceRequestedOperation, SomeOperation YieldCloneTokenRequestedOperation, SomeOperation YieldAddTurnOperation]

limitsOperations :: [Operation Types.InferenceLimitsRequest Types.InferenceLimitsResult Types.CommandError]
limitsOperations = [GatherLimitsRequestedOperation, MatchLimitsRequestedOperation]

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
operationChannels JobAskOperation = (JobAsk, JobAskOk, JobAskFailed)
operationChannels JobStatusRequestedOperation = (JobStatusRequested, JobStatusResult, JobStatusFailed)
operationChannels JobListRequestedOperation = (JobListRequested, JobListResult, JobListFailed)
operationChannels JobTakeOperation = (JobTake, JobTakeOk, JobTakeFailed)
operationChannels JobClaimOperation = (JobClaim, JobClaimed, JobClaimFailed)
operationChannels JobSettleOperation = (JobSettle, JobSettleOk, JobSettleFailed)
operationChannels JobCancelRequestedOperation = (JobCancelRequested, JobCancelOk, JobCancelFailed)
operationChannels JobRegisterWorkersOperation = (JobRegisterWorkers, JobRegisterWorkersOk, JobRegisterWorkersFailed)
operationChannels JobWorkersRequestedOperation = (JobWorkersRequested, JobWorkersResult, JobWorkersFailed)
operationChannels JobAppendOperation = (JobAppend, JobAppendOk, JobAppendFailed)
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
operationReplyNames JobAskOperation = []
operationReplyNames JobStatusRequestedOperation = []
operationReplyNames JobListRequestedOperation = []
operationReplyNames JobTakeOperation = []
operationReplyNames JobClaimOperation = []
operationReplyNames JobSettleOperation = []
operationReplyNames JobCancelRequestedOperation = []
operationReplyNames JobRegisterWorkersOperation = []
operationReplyNames JobWorkersRequestedOperation = []
operationReplyNames JobAppendOperation = []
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
operationFailureNames JobAskOperation = []
operationFailureNames JobStatusRequestedOperation = []
operationFailureNames JobListRequestedOperation = []
operationFailureNames JobTakeOperation = []
operationFailureNames JobClaimOperation = []
operationFailureNames JobSettleOperation = []
operationFailureNames JobCancelRequestedOperation = []
operationFailureNames JobRegisterWorkersOperation = []
operationFailureNames JobWorkersRequestedOperation = []
operationFailureNames JobAppendOperation = []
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
operationFailureNames YieldCreateOperation = []
operationFailureNames YieldClonePersistOperation = []
operationFailureNames YieldUpdateOperation = []
operationFailureNames YieldCloneCreateOperation = []
operationFailureNames YieldCloneResourceRequestedOperation = []
operationFailureNames YieldCloneTokenRequestedOperation = []
operationFailureNames YieldAddTurnOperation = []
