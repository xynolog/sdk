// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import xynolog.Generated

/** A channel of the bus, by its name: each of definitions/tables/bus/registry.ml's channels, in its order. Which a channel is decides what it carries. */
@Generated
@Serializable
public enum class ChannelName(
    /** The value as the wire spells it. */
    public val value: String,
) {
    @SerialName("yield:created")
    YieldCreated("yield:created"),

    @SerialName("yield:cloned")
    YieldCloned("yield:cloned"),

    @SerialName("yield:updated")
    YieldUpdated("yield:updated"),

    @SerialName("yield:moved")
    YieldMoved("yield:moved"),

    @SerialName("yield:representation-added")
    YieldRepresentationAdded("yield:representation-added"),

    @SerialName("yield:representation-removed")
    YieldRepresentationRemoved("yield:representation-removed"),

    @SerialName("yield:turn-added")
    YieldTurnAdded("yield:turn-added"),

    @SerialName("yield:create")
    YieldCreate("yield:create"),

    @SerialName("yield:clone-persist")
    YieldClonePersist("yield:clone-persist"),

    @SerialName("yield:update")
    YieldUpdate("yield:update"),

    @SerialName("yield:clone")
    YieldClone("yield:clone"),

    @SerialName("yield:clone-token-requested")
    YieldCloneTokenRequested("yield:clone-token-requested"),

    @SerialName("yield:clone-resource-requested")
    YieldCloneResourceRequested("yield:clone-resource-requested"),

    @SerialName("yield:clone-create")
    YieldCloneCreate("yield:clone-create"),

    @SerialName("yield:create-ok")
    YieldCreateOk("yield:create-ok"),

    @SerialName("yield:create-failed")
    YieldCreateFailed("yield:create-failed"),

    @SerialName("yield:clone-persist-ok")
    YieldClonePersistOk("yield:clone-persist-ok"),

    @SerialName("yield:clone-persist-failed")
    YieldClonePersistFailed("yield:clone-persist-failed"),

    @SerialName("yield:update-ok")
    YieldUpdateOk("yield:update-ok"),

    @SerialName("yield:update-failed")
    YieldUpdateFailed("yield:update-failed"),

    @SerialName("yield:clone-token-generated")
    YieldCloneTokenGenerated("yield:clone-token-generated"),

    @SerialName("yield:clone-token-failed")
    YieldCloneTokenFailed("yield:clone-token-failed"),

    @SerialName("yield:clone-resource-result")
    YieldCloneResourceResult("yield:clone-resource-result"),

    @SerialName("yield:clone-resource-failed")
    YieldCloneResourceFailed("yield:clone-resource-failed"),

    @SerialName("yield:clone-created")
    YieldCloneCreated("yield:clone-created"),

    @SerialName("yield:clone-create-failed")
    YieldCloneCreateFailed("yield:clone-create-failed"),

    @SerialName("yield:add-turn")
    YieldAddTurn("yield:add-turn"),

    @SerialName("yield:add-turn-ok")
    YieldAddTurnOk("yield:add-turn-ok"),

    @SerialName("yield:add-turn-failed")
    YieldAddTurnFailed("yield:add-turn-failed"),

    @SerialName("mark:added")
    MarkAdded("mark:added"),

    @SerialName("mark:removed")
    MarkRemoved("mark:removed"),

    @SerialName("mark:body-updated")
    MarkBodyUpdated("mark:body-updated"),

    @SerialName("mark:entity-tag-added")
    MarkEntityTagAdded("mark:entity-tag-added"),

    @SerialName("mark:entity-tag-removed")
    MarkEntityTagRemoved("mark:entity-tag-removed"),

    @SerialName("mark:archived")
    MarkArchived("mark:archived"),

    @SerialName("mark:unarchived")
    MarkUnarchived("mark:unarchived"),

    @SerialName("mark:conversation-named")
    MarkConversationNamed("mark:conversation-named"),

    @SerialName("mark:create-request")
    MarkCreateRequest("mark:create-request"),

    @SerialName("mark:delete")
    MarkDelete("mark:delete"),

    @SerialName("mark:update-body")
    MarkUpdateBody("mark:update-body"),

    @SerialName("mark:archive")
    MarkArchive("mark:archive"),

    @SerialName("mark:unarchive")
    MarkUnarchive("mark:unarchive"),

    @SerialName("mark:update-entity-types")
    MarkUpdateEntityTypes("mark:update-entity-types"),

    @SerialName("mark:create-ok")
    MarkCreateOk("mark:create-ok"),

    @SerialName("mark:create-failed")
    MarkCreateFailed("mark:create-failed"),

    @SerialName("mark:commit")
    MarkCommit("mark:commit"),

    @SerialName("mark:commit-ok")
    MarkCommitOk("mark:commit-ok"),

    @SerialName("mark:commit-failed")
    MarkCommitFailed("mark:commit-failed"),

    @SerialName("mark:delete-ok")
    MarkDeleteOk("mark:delete-ok"),

    @SerialName("mark:delete-failed")
    MarkDeleteFailed("mark:delete-failed"),

    @SerialName("mark:archive-ok")
    MarkArchiveOk("mark:archive-ok"),

    @SerialName("mark:archive-failed")
    MarkArchiveFailed("mark:archive-failed"),

    @SerialName("mark:unarchive-ok")
    MarkUnarchiveOk("mark:unarchive-ok"),

    @SerialName("mark:unarchive-failed")
    MarkUnarchiveFailed("mark:unarchive-failed"),

    @SerialName("mark:update-entity-types-ok")
    MarkUpdateEntityTypesOk("mark:update-entity-types-ok"),

    @SerialName("mark:update-entity-types-failed")
    MarkUpdateEntityTypesFailed("mark:update-entity-types-failed"),

    @SerialName("mark:name-conversation")
    MarkNameConversation("mark:name-conversation"),

    @SerialName("mark:name-conversation-ok")
    MarkNameConversationOk("mark:name-conversation-ok"),

    @SerialName("mark:name-conversation-failed")
    MarkNameConversationFailed("mark:name-conversation-failed"),

    @SerialName("mark:body-update-failed")
    MarkBodyUpdateFailed("mark:body-update-failed"),

    @SerialName("mark:requested")
    MarkRequested("mark:requested"),

    @SerialName("mark:submit")
    MarkSubmit("mark:submit"),

    @SerialName("mark:create-error")
    MarkCreateError("mark:create-error"),

    @SerialName("mark:delete-error")
    MarkDeleteError("mark:delete-error"),

    @SerialName("bind:body-error")
    BindBodyError("bind:body-error"),

    @SerialName("frame:entity-type-added")
    FrameEntityTypeAdded("frame:entity-type-added"),

    @SerialName("frame:tag-schema-added")
    FrameTagSchemaAdded("frame:tag-schema-added"),

    @SerialName("frame:add-entity-type")
    FrameAddEntityType("frame:add-entity-type"),

    @SerialName("frame:add-tag-schema")
    FrameAddTagSchema("frame:add-tag-schema"),

    @SerialName("frame:entity-type-add-ok")
    FrameEntityTypeAddOk("frame:entity-type-add-ok"),

    @SerialName("frame:entity-type-add-failed")
    FrameEntityTypeAddFailed("frame:entity-type-add-failed"),

    @SerialName("frame:tag-schema-add-ok")
    FrameTagSchemaAddOk("frame:tag-schema-add-ok"),

    @SerialName("frame:tag-schema-add-failed")
    FrameTagSchemaAddFailed("frame:tag-schema-add-failed"),

    @SerialName("principal:profiled")
    PrincipalProfiled("principal:profiled"),

    @SerialName("principal:profile")
    PrincipalProfile("principal:profile"),

    @SerialName("bind:initiate")
    BindInitiate("bind:initiate"),

    @SerialName("bind:update-body")
    BindUpdateBody("bind:update-body"),

    @SerialName("bind:body-updated")
    BindBodyUpdated("bind:body-updated"),

    @SerialName("bind:body-update-failed")
    BindBodyUpdateFailed("bind:body-update-failed"),

    @SerialName("match:search-requested")
    MatchSearchRequested("match:search-requested"),

    @SerialName("match:search-results")
    MatchSearchResults("match:search-results"),

    @SerialName("match:search-failed")
    MatchSearchFailed("match:search-failed"),

    @SerialName("match:resources-requested")
    MatchResourcesRequested("match:resources-requested"),

    @SerialName("match:resources-result")
    MatchResourcesResult("match:resources-result"),

    @SerialName("match:resources-failed")
    MatchResourcesFailed("match:resources-failed"),

    @SerialName("match:limits-requested")
    MatchLimitsRequested("match:limits-requested"),

    @SerialName("match:limits-result")
    MatchLimitsResult("match:limits-result"),

    @SerialName("match:limits-failed")
    MatchLimitsFailed("match:limits-failed"),

    @SerialName("gather:requested")
    GatherRequested("gather:requested"),

    @SerialName("gather:complete")
    GatherComplete("gather:complete"),

    @SerialName("gather:failed")
    GatherFailed("gather:failed"),

    @SerialName("gather:resource-requested")
    GatherResourceRequested("gather:resource-requested"),

    @SerialName("gather:resource-complete")
    GatherResourceComplete("gather:resource-complete"),

    @SerialName("gather:resource-failed")
    GatherResourceFailed("gather:resource-failed"),

    @SerialName("gather:summary-requested")
    GatherSummaryRequested("gather:summary-requested"),

    @SerialName("gather:summary-result")
    GatherSummaryResult("gather:summary-result"),

    @SerialName("gather:summary-failed")
    GatherSummaryFailed("gather:summary-failed"),

    @SerialName("gather:referenced-by-requested")
    GatherReferencedByRequested("gather:referenced-by-requested"),

    @SerialName("gather:referenced-by-result")
    GatherReferencedByResult("gather:referenced-by-result"),

    @SerialName("gather:referenced-by-failed")
    GatherReferencedByFailed("gather:referenced-by-failed"),

    @SerialName("gather:limits-requested")
    GatherLimitsRequested("gather:limits-requested"),

    @SerialName("gather:limits-result")
    GatherLimitsResult("gather:limits-result"),

    @SerialName("gather:limits-failed")
    GatherLimitsFailed("gather:limits-failed"),

    @SerialName("browse:resource-requested")
    BrowseResourceRequested("browse:resource-requested"),

    @SerialName("browse:resource-result")
    BrowseResourceResult("browse:resource-result"),

    @SerialName("browse:resource-failed")
    BrowseResourceFailed("browse:resource-failed"),

    @SerialName("browse:resources-requested")
    BrowseResourcesRequested("browse:resources-requested"),

    @SerialName("browse:resources-result")
    BrowseResourcesResult("browse:resources-result"),

    @SerialName("browse:resources-failed")
    BrowseResourcesFailed("browse:resources-failed"),

    @SerialName("browse:annotation-requested")
    BrowseAnnotationRequested("browse:annotation-requested"),

    @SerialName("browse:annotation-result")
    BrowseAnnotationResult("browse:annotation-result"),

    @SerialName("browse:annotation-failed")
    BrowseAnnotationFailed("browse:annotation-failed"),

    @SerialName("browse:events-requested")
    BrowseEventsRequested("browse:events-requested"),

    @SerialName("browse:events-result")
    BrowseEventsResult("browse:events-result"),

    @SerialName("browse:events-failed")
    BrowseEventsFailed("browse:events-failed"),

    @SerialName("browse:annotation-history-requested")
    BrowseAnnotationHistoryRequested("browse:annotation-history-requested"),

    @SerialName("browse:annotation-history-result")
    BrowseAnnotationHistoryResult("browse:annotation-history-result"),

    @SerialName("browse:annotation-history-failed")
    BrowseAnnotationHistoryFailed("browse:annotation-history-failed"),

    @SerialName("browse:entity-types-requested")
    BrowseEntityTypesRequested("browse:entity-types-requested"),

    @SerialName("browse:entity-types-result")
    BrowseEntityTypesResult("browse:entity-types-result"),

    @SerialName("browse:entity-types-failed")
    BrowseEntityTypesFailed("browse:entity-types-failed"),

    @SerialName("browse:tag-schemas-requested")
    BrowseTagSchemasRequested("browse:tag-schemas-requested"),

    @SerialName("browse:tag-schemas-result")
    BrowseTagSchemasResult("browse:tag-schemas-result"),

    @SerialName("browse:tag-schemas-failed")
    BrowseTagSchemasFailed("browse:tag-schemas-failed"),

    @SerialName("browse:engines-requested")
    BrowseEnginesRequested("browse:engines-requested"),

    @SerialName("browse:engines-result")
    BrowseEnginesResult("browse:engines-result"),

    @SerialName("browse:engines-failed")
    BrowseEnginesFailed("browse:engines-failed"),

    @SerialName("browse:profiles-requested")
    BrowseProfilesRequested("browse:profiles-requested"),

    @SerialName("browse:profiles-result")
    BrowseProfilesResult("browse:profiles-result"),

    @SerialName("browse:profiles-failed")
    BrowseProfilesFailed("browse:profiles-failed"),

    @SerialName("browse:kb-requested")
    BrowseKbRequested("browse:kb-requested"),

    @SerialName("browse:kb-result")
    BrowseKbResult("browse:kb-result"),

    @SerialName("browse:kb-failed")
    BrowseKbFailed("browse:kb-failed"),

    @SerialName("browse:directory-requested")
    BrowseDirectoryRequested("browse:directory-requested"),

    @SerialName("browse:directory-result")
    BrowseDirectoryResult("browse:directory-result"),

    @SerialName("browse:directory-failed")
    BrowseDirectoryFailed("browse:directory-failed"),

    @SerialName("browse:conversations-requested")
    BrowseConversationsRequested("browse:conversations-requested"),

    @SerialName("browse:conversations-result")
    BrowseConversationsResult("browse:conversations-result"),

    @SerialName("browse:conversations-failed")
    BrowseConversationsFailed("browse:conversations-failed"),

    @SerialName("browse:click")
    BrowseClick("browse:click"),

    @SerialName("browse:resource-open")
    BrowseResourceOpen("browse:resource-open"),

    @SerialName("browse:resource-viewed")
    BrowseResourceViewed("browse:resource-viewed"),

    @SerialName("browse:entity-type-clicked")
    BrowseEntityTypeClicked("browse:entity-type-clicked"),

    @SerialName("panel:toggle")
    PanelToggle("panel:toggle"),

    @SerialName("panel:open")
    PanelOpen("panel:open"),

    @SerialName("panel:close")
    PanelClose("panel:close"),

    @SerialName("shell:sidebar-toggle")
    ShellSidebarToggle("shell:sidebar-toggle"),

    @SerialName("tabs:close")
    TabsClose("tabs:close"),

    @SerialName("tabs:reorder")
    TabsReorder("tabs:reorder"),

    @SerialName("nav:link-clicked")
    NavLinkClicked("nav:link-clicked"),

    @SerialName("nav:push")
    NavPush("nav:push"),

    @SerialName("nav:external")
    NavExternal("nav:external"),

    @SerialName("beckon:hover")
    BeckonHover("beckon:hover"),

    @SerialName("beckon:focus")
    BeckonFocus("beckon:focus"),

    @SerialName("beckon:sparkle")
    BeckonSparkle("beckon:sparkle"),

    @SerialName("job:assigned")
    JobAssigned("job:assigned"),

    @SerialName("job:cancel-accepted")
    JobCancelAccepted("job:cancel-accepted"),

    @SerialName("job:released")
    JobReleased("job:released"),

    @SerialName("job:completed")
    JobCompleted("job:completed"),

    @SerialName("job:failed")
    JobFailed("job:failed"),

    @SerialName("job:cancelled")
    JobCancelled("job:cancelled"),

    @SerialName("job:append")
    JobAppend("job:append"),

    @SerialName("job:append-ok")
    JobAppendOk("job:append-ok"),

    @SerialName("job:append-failed")
    JobAppendFailed("job:append-failed"),

    @SerialName("job:report-progress")
    JobReportProgress("job:report-progress"),

    @SerialName("job:checkpoint")
    JobCheckpoint("job:checkpoint"),

    @SerialName("job:announce")
    JobAnnounce("job:announce"),

    @SerialName("job:status-requested")
    JobStatusRequested("job:status-requested"),

    @SerialName("job:list-requested")
    JobListRequested("job:list-requested"),

    @SerialName("job:create")
    JobCreate("job:create"),

    @SerialName("job:ask")
    JobAsk("job:ask"),

    @SerialName("job:take")
    JobTake("job:take"),

    @SerialName("job:claim")
    JobClaim("job:claim"),

    @SerialName("job:settle")
    JobSettle("job:settle"),

    @SerialName("job:cancel-requested")
    JobCancelRequested("job:cancel-requested"),

    @SerialName("job:register-workers")
    JobRegisterWorkers("job:register-workers"),

    @SerialName("job:workers-requested")
    JobWorkersRequested("job:workers-requested"),

    @SerialName("job:status-result")
    JobStatusResult("job:status-result"),

    @SerialName("job:status-failed")
    JobStatusFailed("job:status-failed"),

    @SerialName("job:list-result")
    JobListResult("job:list-result"),

    @SerialName("job:list-failed")
    JobListFailed("job:list-failed"),

    @SerialName("job:created")
    JobCreated("job:created"),

    @SerialName("job:create-failed")
    JobCreateFailed("job:create-failed"),

    @SerialName("job:ask-ok")
    JobAskOk("job:ask-ok"),

    @SerialName("job:ask-failed")
    JobAskFailed("job:ask-failed"),

    @SerialName("job:take-ok")
    JobTakeOk("job:take-ok"),

    @SerialName("job:take-failed")
    JobTakeFailed("job:take-failed"),

    @SerialName("job:claimed")
    JobClaimed("job:claimed"),

    @SerialName("job:claim-failed")
    JobClaimFailed("job:claim-failed"),

    @SerialName("job:settle-ok")
    JobSettleOk("job:settle-ok"),

    @SerialName("job:settle-failed")
    JobSettleFailed("job:settle-failed"),

    @SerialName("job:cancel-ok")
    JobCancelOk("job:cancel-ok"),

    @SerialName("job:cancel-failed")
    JobCancelFailed("job:cancel-failed"),

    @SerialName("job:register-workers-ok")
    JobRegisterWorkersOk("job:register-workers-ok"),

    @SerialName("job:register-workers-failed")
    JobRegisterWorkersFailed("job:register-workers-failed"),

    @SerialName("job:workers-result")
    JobWorkersResult("job:workers-result"),

    @SerialName("job:workers-failed")
    JobWorkersFailed("job:workers-failed"),

    @SerialName("conversation:run-started")
    ConversationRunStarted("conversation:run-started"),

    @SerialName("conversation:tools-called")
    ConversationToolsCalled("conversation:tools-called"),

    @SerialName("conversation:tool-returned")
    ConversationToolReturned("conversation:tool-returned"),

    @SerialName("conversation:run-ended")
    ConversationRunEnded("conversation:run-ended"),

    @SerialName("conversation:start-run")
    ConversationStartRun("conversation:start-run"),

    @SerialName("conversation:start-run-ok")
    ConversationStartRunOk("conversation:start-run-ok"),

    @SerialName("conversation:start-run-failed")
    ConversationStartRunFailed("conversation:start-run-failed"),

    @SerialName("conversation:call-tools")
    ConversationCallTools("conversation:call-tools"),

    @SerialName("conversation:call-tools-ok")
    ConversationCallToolsOk("conversation:call-tools-ok"),

    @SerialName("conversation:call-tools-failed")
    ConversationCallToolsFailed("conversation:call-tools-failed"),

    @SerialName("conversation:return-tool")
    ConversationReturnTool("conversation:return-tool"),

    @SerialName("conversation:return-tool-ok")
    ConversationReturnToolOk("conversation:return-tool-ok"),

    @SerialName("conversation:return-tool-failed")
    ConversationReturnToolFailed("conversation:return-tool-failed"),

    @SerialName("conversation:end-run")
    ConversationEndRun("conversation:end-run"),

    @SerialName("conversation:end-run-ok")
    ConversationEndRunOk("conversation:end-run-ok"),

    @SerialName("conversation:end-run-failed")
    ConversationEndRunFailed("conversation:end-run-failed"),

    @SerialName("weave:applied")
    WeaveApplied("weave:applied"),

    @SerialName("smelt:settled")
    SmeltSettled("smelt:settled"),

    @SerialName("weave:rebuild")
    WeaveRebuild("weave:rebuild"),

    @SerialName("weave:rebuild-ok")
    WeaveRebuildOk("weave:rebuild-ok"),

    @SerialName("weave:rebuild-failed")
    WeaveRebuildFailed("weave:rebuild-failed"),

    @SerialName("settings:theme-changed")
    SettingsThemeChanged("settings:theme-changed"),

    @SerialName("settings:line-numbers-toggled")
    SettingsLineNumbersToggled("settings:line-numbers-toggled"),

    @SerialName("settings:locale-changed")
    SettingsLocaleChanged("settings:locale-changed"),

    @SerialName("settings:hover-delay-changed")
    SettingsHoverDelayChanged("settings:hover-delay-changed"),

    @SerialName("bus:resume-gap")
    BusResumeGap("bus:resume-gap"),

    @SerialName("session:joined")
    SessionJoined("session:joined"),

    @SerialName("session:left")
    SessionLeft("session:left"),
}
