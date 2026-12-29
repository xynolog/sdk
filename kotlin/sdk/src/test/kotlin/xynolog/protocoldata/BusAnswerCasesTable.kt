// Generated from the model of specs/src/bus/answer-cases.json; do not edit.
// Regenerate: make generate (codegen/lib/loaders/kotlin.ml)

package xynolog.protocoldata

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import kotlinx.serialization.builtins.serializer
import kotlinx.serialization.json.JsonElement
import xynolog.Generated
import xynolog.types.Kind
import xynolog.types.Signature
import xynolog.types.SignatureUnionSerializer
import xynolog.types.WrapperSerializer

/** `operation_name` of the model of BusAnswerCases. */
@Generated
@Serializable
public enum class BusAnswerCasesOperationName(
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

/** `bus_frame` of the model of BusAnswerCases. */
@Generated
@Serializable
public data class BusAnswerCasesBusFrame(
    public val channel: String,
    public val correlationId: String? = null,
    public val payload: JsonElement,
    public val scope: String? = null,
)

/** `answers` of the model of BusAnswerCases. */
@Generated
@Serializable
public data class BusAnswerCasesAnswers(
    public val answers: JsonElement,
)

/** `fails` of the model of BusAnswerCases. */
@Generated
@Serializable
public data class BusAnswerCasesFails(
    public val fails: JsonElement,
)

/** `raises` of the model of BusAnswerCases. */
@Generated
@Serializable
public data class BusAnswerCasesRaises(
    public val raises: String,
)

/** `handled` of the model of BusAnswerCases: one of its cases, the one the value is. */
@Generated
@Serializable(with = BusAnswerCasesHandledSerializer::class)
public sealed interface BusAnswerCasesHandled {
    /** The case Answers: its payload, as `value`. */
    @Serializable(with = BusAnswerCasesHandled.Answers.Serializer::class)
    public data class Answers(public val value: BusAnswerCasesAnswers) : BusAnswerCasesHandled {
        internal object Serializer : WrapperSerializer<BusAnswerCasesHandled.Answers, BusAnswerCasesAnswers>(BusAnswerCasesHandled.Answers::class, BusAnswerCasesAnswers.serializer(), { BusAnswerCasesHandled.Answers(it) }, BusAnswerCasesHandled.Answers::value)
    }

    /** The case Fails: its payload, as `value`. */
    @Serializable(with = BusAnswerCasesHandled.Fails.Serializer::class)
    public data class Fails(public val value: BusAnswerCasesFails) : BusAnswerCasesHandled {
        internal object Serializer : WrapperSerializer<BusAnswerCasesHandled.Fails, BusAnswerCasesFails>(BusAnswerCasesHandled.Fails::class, BusAnswerCasesFails.serializer(), { BusAnswerCasesHandled.Fails(it) }, BusAnswerCasesHandled.Fails::value)
    }

    /** The case Raises: its payload, as `value`. */
    @Serializable(with = BusAnswerCasesHandled.Raises.Serializer::class)
    public data class Raises(public val value: BusAnswerCasesRaises) : BusAnswerCasesHandled {
        internal object Serializer : WrapperSerializer<BusAnswerCasesHandled.Raises, BusAnswerCasesRaises>(BusAnswerCasesHandled.Raises::class, BusAnswerCasesRaises.serializer(), { BusAnswerCasesHandled.Raises(it) }, BusAnswerCasesHandled.Raises::value)
    }
}

internal object BusAnswerCasesHandledSerializer : SignatureUnionSerializer<BusAnswerCasesHandled>(
    BusAnswerCasesHandled::class,
    members = listOf(
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("answers"),
                allowed = listOf("answers"),
                fixed = emptyList(),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("fails"),
                allowed = listOf("fails"),
                fixed = emptyList(),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("raises"),
                allowed = listOf("raises"),
                fixed = emptyList(),
                values = null,
            ),
        ),
    ),
    variants = {
        listOf(
            BusAnswerCasesHandled.Answers.serializer(),
            BusAnswerCasesHandled.Fails.serializer(),
            BusAnswerCasesHandled.Raises.serializer(),
        )
    },
)

/** `cases_item` of the model of BusAnswerCases. */
@Generated
@Serializable
public data class BusAnswerCasesCasesItem(
    public val why: String,
    public val operation: BusAnswerCasesOperationName,
    public val frame: BusAnswerCasesBusFrame,
    public val handled: BusAnswerCasesHandled? = null,
    public val sends: BusAnswerCasesBusFrame?,
)

/** The table, as its schema's model states it. */
@Generated
@Serializable
public data class BusAnswerCasesTable(
    @SerialName("\$comment")
    public val comment: String,
    public val cases: List<BusAnswerCasesCasesItem>,
)
