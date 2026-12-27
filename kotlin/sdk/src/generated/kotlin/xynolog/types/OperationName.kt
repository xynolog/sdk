// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import xynolog.Generated

/** A request/reply operation of the bus, by its request channel: each of definitions/tables/bus/registry.ml's operations, in its order. Which an operation is decides what its request, its result and its failure carry. */
@Generated
@Serializable
public enum class OperationName(
    /** The value as the wire spells it. */
    public val value: String,
) {
    @SerialName("bind:update-body")
    BindUpdateBody("bind:update-body"),

    @SerialName("browse:resource-requested")
    BrowseResourceRequested("browse:resource-requested"),

    @SerialName("browse:resources-requested")
    BrowseResourcesRequested("browse:resources-requested"),

    @SerialName("browse:annotation-requested")
    BrowseAnnotationRequested("browse:annotation-requested"),

    @SerialName("browse:annotation-history-requested")
    BrowseAnnotationHistoryRequested("browse:annotation-history-requested"),

    @SerialName("browse:events-requested")
    BrowseEventsRequested("browse:events-requested"),

    @SerialName("browse:entity-types-requested")
    BrowseEntityTypesRequested("browse:entity-types-requested"),

    @SerialName("browse:tag-schemas-requested")
    BrowseTagSchemasRequested("browse:tag-schemas-requested"),

    @SerialName("browse:engines-requested")
    BrowseEnginesRequested("browse:engines-requested"),

    @SerialName("browse:profiles-requested")
    BrowseProfilesRequested("browse:profiles-requested"),

    @SerialName("browse:kb-requested")
    BrowseKbRequested("browse:kb-requested"),

    @SerialName("browse:directory-requested")
    BrowseDirectoryRequested("browse:directory-requested"),

    @SerialName("browse:conversations-requested")
    BrowseConversationsRequested("browse:conversations-requested"),

    @SerialName("frame:add-entity-type")
    FrameAddEntityType("frame:add-entity-type"),

    @SerialName("frame:add-tag-schema")
    FrameAddTagSchema("frame:add-tag-schema"),

    @SerialName("gather:requested")
    GatherRequested("gather:requested"),

    @SerialName("gather:resource-requested")
    GatherResourceRequested("gather:resource-requested"),

    @SerialName("gather:summary-requested")
    GatherSummaryRequested("gather:summary-requested"),

    @SerialName("gather:referenced-by-requested")
    GatherReferencedByRequested("gather:referenced-by-requested"),

    @SerialName("gather:limits-requested")
    GatherLimitsRequested("gather:limits-requested"),

    @SerialName("job:create")
    JobCreate("job:create"),

    @SerialName("job:ask")
    JobAsk("job:ask"),

    @SerialName("job:status-requested")
    JobStatusRequested("job:status-requested"),

    @SerialName("job:list-requested")
    JobListRequested("job:list-requested"),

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

    @SerialName("job:append")
    JobAppend("job:append"),

    @SerialName("conversation:start-run")
    ConversationStartRun("conversation:start-run"),

    @SerialName("conversation:call-tools")
    ConversationCallTools("conversation:call-tools"),

    @SerialName("conversation:return-tool")
    ConversationReturnTool("conversation:return-tool"),

    @SerialName("conversation:end-run")
    ConversationEndRun("conversation:end-run"),

    @SerialName("mark:create-request")
    MarkCreateRequest("mark:create-request"),

    @SerialName("mark:commit")
    MarkCommit("mark:commit"),

    @SerialName("mark:delete")
    MarkDelete("mark:delete"),

    @SerialName("mark:archive")
    MarkArchive("mark:archive"),

    @SerialName("mark:unarchive")
    MarkUnarchive("mark:unarchive"),

    @SerialName("mark:update-entity-types")
    MarkUpdateEntityTypes("mark:update-entity-types"),

    @SerialName("mark:name-conversation")
    MarkNameConversation("mark:name-conversation"),

    @SerialName("match:search-requested")
    MatchSearchRequested("match:search-requested"),

    @SerialName("match:resources-requested")
    MatchResourcesRequested("match:resources-requested"),

    @SerialName("match:limits-requested")
    MatchLimitsRequested("match:limits-requested"),

    @SerialName("weave:rebuild")
    WeaveRebuild("weave:rebuild"),

    @SerialName("yield:create")
    YieldCreate("yield:create"),

    @SerialName("yield:clone-persist")
    YieldClonePersist("yield:clone-persist"),

    @SerialName("yield:update")
    YieldUpdate("yield:update"),

    @SerialName("yield:clone-create")
    YieldCloneCreate("yield:clone-create"),

    @SerialName("yield:clone-resource-requested")
    YieldCloneResourceRequested("yield:clone-resource-requested"),

    @SerialName("yield:clone-token-requested")
    YieldCloneTokenRequested("yield:clone-token-requested"),

    @SerialName("yield:add-turn")
    YieldAddTurn("yield:add-turn"),
}
