// Generated from the model of specs/src/worker/chunk-plan-cases.json; do not edit.
// Regenerate: make generate (codegen/lib/loaders/kotlin.ml)

package xynolog.protocoldata

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import kotlinx.serialization.builtins.serializer
import kotlinx.serialization.json.JsonElement
import xynolog.Generated
import xynolog.types.Kind
import xynolog.types.Literal
import xynolog.types.Signature
import xynolog.types.SignatureUnionSerializer
import xynolog.types.WireNumber
import xynolog.types.WrapperSerializer

/** `sizing` of the model of WorkerChunkPlanCases. */
@Generated
@Serializable
public data class WorkerChunkPlanCasesSizing(
    public val growBelow: WireNumber,
    public val shrinkAbove: WireNumber,
    public val growFactor: WireNumber,
    public val shrinkFactor: WireNumber,
)

/** `limits` of the model of WorkerChunkPlanCases. */
@Generated
@Serializable
public data class WorkerChunkPlanCasesLimits(
    public val contextTokens: Long,
    public val maxOutputTokens: Long,
    public val outputTokensPerHour: Long? = null,
)

/** `budget_budget` of the model of WorkerChunkPlanCases. */
@Generated
@Serializable
public data class WorkerChunkPlanCasesBudgetBudget(
    public val size: Long,
    public val overlap: Long,
    public val floor: Long,
    public val ceiling: Long,
    public val outputBudget: Long,
)

/** `budget` of the model of WorkerChunkPlanCases. */
@Generated
@Serializable
public data class WorkerChunkPlanCasesBudget(
    public val kind: String,
    public val why: String,
    public val limits: WorkerChunkPlanCasesLimits,
    public val scaffoldTokens: Long,
    public val typesPerCall: Long,
    public val budget: WorkerChunkPlanCasesBudgetBudget,
) {
    init {
        require(kind == "budget") { "WorkerChunkPlanCasesBudget states kind as \"budget\"" }
    }
}

/** `worker_failure_class_cases_status` of the model of WorkerChunkPlanCases: one of its cases, the one the value is. */
@Generated
@Serializable(with = WorkerChunkPlanCasesWorkerFailureClassCasesStatusSerializer::class)
public sealed interface WorkerChunkPlanCasesWorkerFailureClassCasesStatus {
    /** The case Integer: its payload, as `value`. */
    @Serializable(with = WorkerChunkPlanCasesWorkerFailureClassCasesStatus.Integer.Serializer::class)
    public data class Integer(public val value: Long) : WorkerChunkPlanCasesWorkerFailureClassCasesStatus {
        internal object Serializer : WrapperSerializer<WorkerChunkPlanCasesWorkerFailureClassCasesStatus.Integer, Long>(WorkerChunkPlanCasesWorkerFailureClassCasesStatus.Integer::class, Long.serializer(), { WorkerChunkPlanCasesWorkerFailureClassCasesStatus.Integer(it) }, WorkerChunkPlanCasesWorkerFailureClassCasesStatus.Integer::value)
    }

    /** The case String: its payload, as `value`. */
    @Serializable(with = WorkerChunkPlanCasesWorkerFailureClassCasesStatus.String.Serializer::class)
    public data class String(public val value: kotlin.String) : WorkerChunkPlanCasesWorkerFailureClassCasesStatus {
        internal object Serializer : WrapperSerializer<WorkerChunkPlanCasesWorkerFailureClassCasesStatus.String, kotlin.String>(WorkerChunkPlanCasesWorkerFailureClassCasesStatus.String::class, kotlin.String.serializer(), { WorkerChunkPlanCasesWorkerFailureClassCasesStatus.String(it) }, WorkerChunkPlanCasesWorkerFailureClassCasesStatus.String::value)
    }
}

internal object WorkerChunkPlanCasesWorkerFailureClassCasesStatusSerializer : SignatureUnionSerializer<WorkerChunkPlanCasesWorkerFailureClassCasesStatus>(
    WorkerChunkPlanCasesWorkerFailureClassCasesStatus::class,
    members = listOf(
        listOf(
            Signature(
                kind = Kind.INTEGER,
                required = emptyList(),
                allowed = null,
                fixed = emptyList(),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.TEXT,
                required = emptyList(),
                allowed = null,
                fixed = emptyList(),
                values = null,
            ),
        ),
    ),
    variants = {
        listOf(
            WorkerChunkPlanCasesWorkerFailureClassCasesStatus.Integer.serializer(),
            WorkerChunkPlanCasesWorkerFailureClassCasesStatus.String.serializer(),
        )
    },
)

/** `worker_failure_class_cases_verdict` of the model of WorkerChunkPlanCases. */
@Generated
@Serializable
public data class WorkerChunkPlanCasesWorkerFailureClassCasesVerdict(
    public val found: Long,
    public val counted: Long,
    public val pieceChars: Long,
)

/** `worker_failure_class_cases_failure` of the model of WorkerChunkPlanCases. */
@Generated
@Serializable
public data class WorkerChunkPlanCasesWorkerFailureClassCasesFailure(
    public val name: String? = null,
    public val stopReason: String? = null,
    public val aborted: Boolean? = null,
    public val status: WorkerChunkPlanCasesWorkerFailureClassCasesStatus? = null,
    public val salvage: List<String>? = null,
    public val verdict: WorkerChunkPlanCasesWorkerFailureClassCasesVerdict? = null,
) {
    init {
        require(aborted == null || aborted == true) { "WorkerChunkPlanCasesWorkerFailureClassCasesFailure states aborted as true" }
    }
}

/** `refused` of the model of WorkerChunkPlanCases. */
@Generated
@Serializable
public data class WorkerChunkPlanCasesRefused(
    public val kind: String,
    public val why: String,
    public val limits: WorkerChunkPlanCasesLimits,
    public val scaffoldTokens: Long,
    public val typesPerCall: Long,
    public val refused: WorkerChunkPlanCasesWorkerFailureClassCasesFailure,
) {
    init {
        require(kind == "budget") { "WorkerChunkPlanCasesRefused states kind as \"budget\"" }
    }
}

/** `recovered` of the model of WorkerChunkPlanCases: one of its cases, the one the value is. */
@Generated
@Serializable(with = WorkerChunkPlanCasesRecoveredSerializer::class)
public sealed interface WorkerChunkPlanCasesRecovered {
    /** The case Integer: its payload, as `value`. */
    @Serializable(with = WorkerChunkPlanCasesRecovered.Integer.Serializer::class)
    public data class Integer(public val value: Long) : WorkerChunkPlanCasesRecovered {
        internal object Serializer : WrapperSerializer<WorkerChunkPlanCasesRecovered.Integer, Long>(WorkerChunkPlanCasesRecovered.Integer::class, Long.serializer(), { WorkerChunkPlanCasesRecovered.Integer(it) }, WorkerChunkPlanCasesRecovered.Integer::value)
    }

    /** The case String: its payload, as `value`. */
    @Serializable(with = WorkerChunkPlanCasesRecovered.String.Serializer::class)
    public data class String(public val value: kotlin.String) : WorkerChunkPlanCasesRecovered {
        internal object Serializer : WrapperSerializer<WorkerChunkPlanCasesRecovered.String, kotlin.String>(WorkerChunkPlanCasesRecovered.String::class, kotlin.String.serializer(), { WorkerChunkPlanCasesRecovered.String(it) }, WorkerChunkPlanCasesRecovered.String::value)
    }
}

internal object WorkerChunkPlanCasesRecoveredSerializer : SignatureUnionSerializer<WorkerChunkPlanCasesRecovered>(
    WorkerChunkPlanCasesRecovered::class,
    members = listOf(
        listOf(
            Signature(
                kind = Kind.INTEGER,
                required = emptyList(),
                allowed = null,
                fixed = emptyList(),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.TEXT,
                required = emptyList(),
                allowed = null,
                fixed = emptyList(),
                values = listOf(Literal.Text("uncut")),
            ),
        ),
    ),
    variants = {
        listOf(
            WorkerChunkPlanCasesRecovered.Integer.serializer(),
            WorkerChunkPlanCasesRecovered.String.serializer(),
        )
    },
)

/** `outcome` of the model of WorkerChunkPlanCases. */
@Generated
@Serializable
public data class WorkerChunkPlanCasesOutcome(
    public val recovered: WorkerChunkPlanCasesRecovered? = null,
    public val outputTokens: Long? = null,
)

/** `bounds` of the model of WorkerChunkPlanCases. */
@Generated
@Serializable
public data class WorkerChunkPlanCasesBounds(
    public val floor: Long,
    public val ceiling: Long,
    public val outputBudget: Long,
)

/** `next_size` of the model of WorkerChunkPlanCases. */
@Generated
@Serializable
public data class WorkerChunkPlanCasesNextSize(
    public val kind: String,
    public val why: String,
    public val size: Long,
    public val outcome: WorkerChunkPlanCasesOutcome,
    public val bounds: WorkerChunkPlanCasesBounds,
    public val nextSize: Long,
) {
    init {
        require(kind == "step") { "WorkerChunkPlanCasesNextSize states kind as \"step\"" }
    }
}

/** `outcomes_item` of the model of WorkerChunkPlanCases. */
@Generated
@Serializable
public data class WorkerChunkPlanCasesOutcomesItem(
    public val recovered: WorkerChunkPlanCasesRecovered? = null,
    public val outputTokens: Long? = null,
    public val fails: Boolean? = null,
) {
    init {
        require(fails == null || fails == true) { "WorkerChunkPlanCasesOutcomesItem states fails as true" }
    }
}

/** `pieces_item` of the model of WorkerChunkPlanCases. */
@Generated
@Serializable
public data class WorkerChunkPlanCasesPiecesItem(
    public val at: Long,
    public val to: Long,
    public val size: Long,
    public val next: Long,
)

/** `pieces` of the model of WorkerChunkPlanCases. */
@Generated
@Serializable
public data class WorkerChunkPlanCasesPieces(
    public val kind: String,
    public val why: String,
    public val text: String,
    public val budget: WorkerChunkPlanCasesBudgetBudget,
    public val outcomes: List<WorkerChunkPlanCasesOutcomesItem>,
    public val pieces: List<WorkerChunkPlanCasesPiecesItem>,
    public val completes: Boolean,
    @Serializable(with = StatedJsonSerializer::class)
    public val resume: JsonElement? = null,
) {
    init {
        require(kind == "walk") { "WorkerChunkPlanCasesPieces states kind as \"walk\"" }
    }
}

/** `items` of the model of WorkerChunkPlanCases. */
@Generated
@Serializable
public data class WorkerChunkPlanCasesItems(
    public val items: List<String>,
    public val outputTokens: Long? = null,
    public val counted: Long? = null,
)

/** `fails` of the model of WorkerChunkPlanCases. */
@Generated
@Serializable
public data class WorkerChunkPlanCasesFails(
    public val fails: WorkerChunkPlanCasesWorkerFailureClassCasesFailure,
)

/** `replies_item` of the model of WorkerChunkPlanCases: one of its cases, the one the value is. */
@Generated
@Serializable(with = WorkerChunkPlanCasesRepliesItemSerializer::class)
public sealed interface WorkerChunkPlanCasesRepliesItem {
    /** The case Items: its payload, as `value`. */
    @Serializable(with = WorkerChunkPlanCasesRepliesItem.Items.Serializer::class)
    public data class Items(public val value: WorkerChunkPlanCasesItems) : WorkerChunkPlanCasesRepliesItem {
        internal object Serializer : WrapperSerializer<WorkerChunkPlanCasesRepliesItem.Items, WorkerChunkPlanCasesItems>(WorkerChunkPlanCasesRepliesItem.Items::class, WorkerChunkPlanCasesItems.serializer(), { WorkerChunkPlanCasesRepliesItem.Items(it) }, WorkerChunkPlanCasesRepliesItem.Items::value)
    }

    /** The case Fails: its payload, as `value`. */
    @Serializable(with = WorkerChunkPlanCasesRepliesItem.Fails.Serializer::class)
    public data class Fails(public val value: WorkerChunkPlanCasesFails) : WorkerChunkPlanCasesRepliesItem {
        internal object Serializer : WrapperSerializer<WorkerChunkPlanCasesRepliesItem.Fails, WorkerChunkPlanCasesFails>(WorkerChunkPlanCasesRepliesItem.Fails::class, WorkerChunkPlanCasesFails.serializer(), { WorkerChunkPlanCasesRepliesItem.Fails(it) }, WorkerChunkPlanCasesRepliesItem.Fails::value)
    }
}

internal object WorkerChunkPlanCasesRepliesItemSerializer : SignatureUnionSerializer<WorkerChunkPlanCasesRepliesItem>(
    WorkerChunkPlanCasesRepliesItem::class,
    members = listOf(
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("items"),
                allowed = listOf("items", "outputTokens", "counted"),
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
    ),
    variants = {
        listOf(
            WorkerChunkPlanCasesRepliesItem.Items.serializer(),
            WorkerChunkPlanCasesRepliesItem.Fails.serializer(),
        )
    },
)

/** `asked_item` of the model of WorkerChunkPlanCases. */
@Generated
@Serializable
public data class WorkerChunkPlanCasesAskedItem(
    public val from: Long,
    public val to: Long,
)

/** `result_result` of the model of WorkerChunkPlanCases. */
@Generated
@Serializable
public data class WorkerChunkPlanCasesResultResult(
    public val items: List<String>,
    public val recovered: WorkerChunkPlanCasesRecovered? = null,
    public val outputTokens: Long? = null,
    public val counted: List<Long>,
    public val underReported: List<WorkerChunkPlanCasesWorkerFailureClassCasesVerdict>,
)

/** `result` of the model of WorkerChunkPlanCases. */
@Generated
@Serializable
public data class WorkerChunkPlanCasesResult(
    public val kind: String,
    public val why: String,
    public val piece: String,
    public val overlap: Long,
    public val replies: List<WorkerChunkPlanCasesRepliesItem>,
    public val asked: List<WorkerChunkPlanCasesAskedItem>,
    public val result: WorkerChunkPlanCasesResultResult,
) {
    init {
        require(kind == "descent") { "WorkerChunkPlanCasesResult states kind as \"descent\"" }
    }
}

/** `raises` of the model of WorkerChunkPlanCases. */
@Generated
@Serializable
public data class WorkerChunkPlanCasesRaises(
    public val kind: String,
    public val why: String,
    public val piece: String,
    public val overlap: Long,
    public val replies: List<WorkerChunkPlanCasesRepliesItem>,
    public val asked: List<WorkerChunkPlanCasesAskedItem>,
    public val raises: Long,
) {
    init {
        require(kind == "descent") { "WorkerChunkPlanCasesRaises states kind as \"descent\"" }
    }
}

/** `cases_item` of the model of WorkerChunkPlanCases: one of its cases, the one the value is. */
@Generated
@Serializable(with = WorkerChunkPlanCasesCasesItemSerializer::class)
public sealed interface WorkerChunkPlanCasesCasesItem {
    /** The case Budget: its payload, as `value`. */
    @Serializable(with = WorkerChunkPlanCasesCasesItem.Budget.Serializer::class)
    public data class Budget(public val value: WorkerChunkPlanCasesBudget) : WorkerChunkPlanCasesCasesItem {
        internal object Serializer : WrapperSerializer<WorkerChunkPlanCasesCasesItem.Budget, WorkerChunkPlanCasesBudget>(WorkerChunkPlanCasesCasesItem.Budget::class, WorkerChunkPlanCasesBudget.serializer(), { WorkerChunkPlanCasesCasesItem.Budget(it) }, WorkerChunkPlanCasesCasesItem.Budget::value)
    }

    /** The case Refused: its payload, as `value`. */
    @Serializable(with = WorkerChunkPlanCasesCasesItem.Refused.Serializer::class)
    public data class Refused(public val value: WorkerChunkPlanCasesRefused) : WorkerChunkPlanCasesCasesItem {
        internal object Serializer : WrapperSerializer<WorkerChunkPlanCasesCasesItem.Refused, WorkerChunkPlanCasesRefused>(WorkerChunkPlanCasesCasesItem.Refused::class, WorkerChunkPlanCasesRefused.serializer(), { WorkerChunkPlanCasesCasesItem.Refused(it) }, WorkerChunkPlanCasesCasesItem.Refused::value)
    }

    /** The case Next_size: its payload, as `value`. */
    @Serializable(with = WorkerChunkPlanCasesCasesItem.NextSize.Serializer::class)
    public data class NextSize(public val value: WorkerChunkPlanCasesNextSize) : WorkerChunkPlanCasesCasesItem {
        internal object Serializer : WrapperSerializer<WorkerChunkPlanCasesCasesItem.NextSize, WorkerChunkPlanCasesNextSize>(WorkerChunkPlanCasesCasesItem.NextSize::class, WorkerChunkPlanCasesNextSize.serializer(), { WorkerChunkPlanCasesCasesItem.NextSize(it) }, WorkerChunkPlanCasesCasesItem.NextSize::value)
    }

    /** The case Pieces: its payload, as `value`. */
    @Serializable(with = WorkerChunkPlanCasesCasesItem.Pieces.Serializer::class)
    public data class Pieces(public val value: WorkerChunkPlanCasesPieces) : WorkerChunkPlanCasesCasesItem {
        internal object Serializer : WrapperSerializer<WorkerChunkPlanCasesCasesItem.Pieces, WorkerChunkPlanCasesPieces>(WorkerChunkPlanCasesCasesItem.Pieces::class, WorkerChunkPlanCasesPieces.serializer(), { WorkerChunkPlanCasesCasesItem.Pieces(it) }, WorkerChunkPlanCasesCasesItem.Pieces::value)
    }

    /** The case Result: its payload, as `value`. */
    @Serializable(with = WorkerChunkPlanCasesCasesItem.Result.Serializer::class)
    public data class Result(public val value: WorkerChunkPlanCasesResult) : WorkerChunkPlanCasesCasesItem {
        internal object Serializer : WrapperSerializer<WorkerChunkPlanCasesCasesItem.Result, WorkerChunkPlanCasesResult>(WorkerChunkPlanCasesCasesItem.Result::class, WorkerChunkPlanCasesResult.serializer(), { WorkerChunkPlanCasesCasesItem.Result(it) }, WorkerChunkPlanCasesCasesItem.Result::value)
    }

    /** The case Raises: its payload, as `value`. */
    @Serializable(with = WorkerChunkPlanCasesCasesItem.Raises.Serializer::class)
    public data class Raises(public val value: WorkerChunkPlanCasesRaises) : WorkerChunkPlanCasesCasesItem {
        internal object Serializer : WrapperSerializer<WorkerChunkPlanCasesCasesItem.Raises, WorkerChunkPlanCasesRaises>(WorkerChunkPlanCasesCasesItem.Raises::class, WorkerChunkPlanCasesRaises.serializer(), { WorkerChunkPlanCasesCasesItem.Raises(it) }, WorkerChunkPlanCasesCasesItem.Raises::value)
    }
}

internal object WorkerChunkPlanCasesCasesItemSerializer : SignatureUnionSerializer<WorkerChunkPlanCasesCasesItem>(
    WorkerChunkPlanCasesCasesItem::class,
    members = listOf(
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("kind", "why", "limits", "scaffoldTokens", "typesPerCall", "budget"),
                allowed = listOf("kind", "why", "limits", "scaffoldTokens", "typesPerCall", "budget"),
                fixed = listOf("kind" to listOf(Literal.Text("budget"))),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("kind", "why", "limits", "scaffoldTokens", "typesPerCall", "refused"),
                allowed = listOf("kind", "why", "limits", "scaffoldTokens", "typesPerCall", "refused"),
                fixed = listOf("kind" to listOf(Literal.Text("budget"))),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("kind", "why", "size", "outcome", "bounds", "nextSize"),
                allowed = listOf("kind", "why", "size", "outcome", "bounds", "nextSize"),
                fixed = listOf("kind" to listOf(Literal.Text("step"))),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("kind", "why", "text", "budget", "outcomes", "pieces", "completes"),
                allowed = listOf("kind", "why", "text", "budget", "outcomes", "pieces", "completes", "resume"),
                fixed = listOf("kind" to listOf(Literal.Text("walk"))),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("kind", "why", "piece", "overlap", "replies", "asked", "result"),
                allowed = listOf("kind", "why", "piece", "overlap", "replies", "asked", "result"),
                fixed = listOf("kind" to listOf(Literal.Text("descent"))),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("kind", "why", "piece", "overlap", "replies", "asked", "raises"),
                allowed = listOf("kind", "why", "piece", "overlap", "replies", "asked", "raises"),
                fixed = listOf("kind" to listOf(Literal.Text("descent"))),
                values = null,
            ),
        ),
    ),
    variants = {
        listOf(
            WorkerChunkPlanCasesCasesItem.Budget.serializer(),
            WorkerChunkPlanCasesCasesItem.Refused.serializer(),
            WorkerChunkPlanCasesCasesItem.NextSize.serializer(),
            WorkerChunkPlanCasesCasesItem.Pieces.serializer(),
            WorkerChunkPlanCasesCasesItem.Result.serializer(),
            WorkerChunkPlanCasesCasesItem.Raises.serializer(),
        )
    },
)

/** The table, as its schema's model states it. */
@Generated
@Serializable
public data class WorkerChunkPlanCasesTable(
    @SerialName("\$comment")
    public val comment: String,
    public val sizing: WorkerChunkPlanCasesSizing,
    public val cases: List<WorkerChunkPlanCasesCasesItem>,
)
