// Generated from the model of specs/src/worker/parser-cases.json; do not edit.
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
import xynolog.types.WrapperSerializer

/** `motivation` of the model of WorkerParserCases. */
@Generated
@Serializable
public enum class WorkerParserCasesMotivation(
    /** The value as the wire spells it. */
    public val value: String,
) {
    @SerialName("assessing")
    Assessing("assessing"),

    @SerialName("commenting")
    Commenting("commenting"),

    @SerialName("highlighting")
    Highlighting("highlighting"),

    @SerialName("linking")
    Linking("linking"),

    @SerialName("tagging")
    Tagging("tagging"),
}

/** `elements` of the model of WorkerParserCases. */
@Generated
@Serializable
public data class WorkerParserCasesElements(
    public val elements: List<JsonElement>,
    public val stopReason: String,
)

/** `text` of the model of WorkerParserCases. */
@Generated
@Serializable
public data class WorkerParserCasesText(
    public val text: String,
    public val stopReason: String,
)

/** `reply` of the model of WorkerParserCases: one of its cases, the one the value is. */
@Generated
@Serializable(with = WorkerParserCasesReplySerializer::class)
public sealed interface WorkerParserCasesReply {
    /** The case Elements: its payload, as `value`. */
    @Serializable(with = WorkerParserCasesReply.Elements.Serializer::class)
    public data class Elements(public val value: WorkerParserCasesElements) : WorkerParserCasesReply {
        internal object Serializer : WrapperSerializer<WorkerParserCasesReply.Elements, WorkerParserCasesElements>(WorkerParserCasesReply.Elements::class, WorkerParserCasesElements.serializer(), { WorkerParserCasesReply.Elements(it) }, WorkerParserCasesReply.Elements::value)
    }

    /** The case Text: its payload, as `value`. */
    @Serializable(with = WorkerParserCasesReply.Text.Serializer::class)
    public data class Text(public val value: WorkerParserCasesText) : WorkerParserCasesReply {
        internal object Serializer : WrapperSerializer<WorkerParserCasesReply.Text, WorkerParserCasesText>(WorkerParserCasesReply.Text::class, WorkerParserCasesText.serializer(), { WorkerParserCasesReply.Text(it) }, WorkerParserCasesReply.Text::value)
    }
}

internal object WorkerParserCasesReplySerializer : SignatureUnionSerializer<WorkerParserCasesReply>(
    WorkerParserCasesReply::class,
    members = listOf(
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("elements", "stopReason"),
                allowed = listOf("elements", "stopReason"),
                fixed = emptyList(),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("text", "stopReason"),
                allowed = listOf("text", "stopReason"),
                fixed = emptyList(),
                values = null,
            ),
        ),
    ),
    variants = {
        listOf(
            WorkerParserCasesReply.Elements.serializer(),
            WorkerParserCasesReply.Text.serializer(),
        )
    },
)

/** `fails` of the model of WorkerParserCases. */
@Generated
@Serializable
public data class WorkerParserCasesFails(
    public val fails: Boolean,
) {
    init {
        require(fails == true) { "WorkerParserCasesFails states fails as true" }
    }
}

/** `count` of the model of WorkerParserCases: one of its cases, the one the value is. */
@Generated
@Serializable(with = WorkerParserCasesCountSerializer::class)
public sealed interface WorkerParserCasesCount {
    /** The case Elements: its payload, as `value`. */
    @Serializable(with = WorkerParserCasesCount.Elements.Serializer::class)
    public data class Elements(public val value: WorkerParserCasesElements) : WorkerParserCasesCount {
        internal object Serializer : WrapperSerializer<WorkerParserCasesCount.Elements, WorkerParserCasesElements>(WorkerParserCasesCount.Elements::class, WorkerParserCasesElements.serializer(), { WorkerParserCasesCount.Elements(it) }, WorkerParserCasesCount.Elements::value)
    }

    /** The case Text: its payload, as `value`. */
    @Serializable(with = WorkerParserCasesCount.Text.Serializer::class)
    public data class Text(public val value: WorkerParserCasesText) : WorkerParserCasesCount {
        internal object Serializer : WrapperSerializer<WorkerParserCasesCount.Text, WorkerParserCasesText>(WorkerParserCasesCount.Text::class, WorkerParserCasesText.serializer(), { WorkerParserCasesCount.Text(it) }, WorkerParserCasesCount.Text::value)
    }

    /** The case Fails: its payload, as `value`. */
    @Serializable(with = WorkerParserCasesCount.Fails.Serializer::class)
    public data class Fails(public val value: WorkerParserCasesFails) : WorkerParserCasesCount {
        internal object Serializer : WrapperSerializer<WorkerParserCasesCount.Fails, WorkerParserCasesFails>(WorkerParserCasesCount.Fails::class, WorkerParserCasesFails.serializer(), { WorkerParserCasesCount.Fails(it) }, WorkerParserCasesCount.Fails::value)
    }
}

internal object WorkerParserCasesCountSerializer : SignatureUnionSerializer<WorkerParserCasesCount>(
    WorkerParserCasesCount::class,
    members = listOf(
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("elements", "stopReason"),
                allowed = listOf("elements", "stopReason"),
                fixed = emptyList(),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("text", "stopReason"),
                allowed = listOf("text", "stopReason"),
                fixed = emptyList(),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("fails"),
                allowed = listOf("fails"),
                fixed = listOf("fails" to listOf(Literal.Boolean(true))),
                values = null,
            ),
        ),
    ),
    variants = {
        listOf(
            WorkerParserCasesCount.Elements.serializer(),
            WorkerParserCasesCount.Text.serializer(),
            WorkerParserCasesCount.Fails.serializer(),
        )
    },
)

/** `passage` of the model of WorkerParserCases. */
@Generated
@Serializable
public data class WorkerParserCasesPassage(
    public val exact: String,
    public val start: Long,
    public val end: Long,
    public val prefix: String? = null,
    public val suffix: String? = null,
    public val comment: String? = null,
    public val assessment: String? = null,
    public val category: String? = null,
)

/** `mention` of the model of WorkerParserCases. */
@Generated
@Serializable
public data class WorkerParserCasesMention(
    public val exact: String,
    public val entityType: String,
    public val prefix: String? = null,
    public val suffix: String? = null,
)

/** `items_item` of the model of WorkerParserCases: one of its cases, the one the value is. */
@Generated
@Serializable(with = WorkerParserCasesItemsItemSerializer::class)
public sealed interface WorkerParserCasesItemsItem {
    /** The case Passage: its payload, as `value`. */
    @Serializable(with = WorkerParserCasesItemsItem.Passage.Serializer::class)
    public data class Passage(public val value: WorkerParserCasesPassage) : WorkerParserCasesItemsItem {
        internal object Serializer : WrapperSerializer<WorkerParserCasesItemsItem.Passage, WorkerParserCasesPassage>(WorkerParserCasesItemsItem.Passage::class, WorkerParserCasesPassage.serializer(), { WorkerParserCasesItemsItem.Passage(it) }, WorkerParserCasesItemsItem.Passage::value)
    }

    /** The case Mention: its payload, as `value`. */
    @Serializable(with = WorkerParserCasesItemsItem.Mention.Serializer::class)
    public data class Mention(public val value: WorkerParserCasesMention) : WorkerParserCasesItemsItem {
        internal object Serializer : WrapperSerializer<WorkerParserCasesItemsItem.Mention, WorkerParserCasesMention>(WorkerParserCasesItemsItem.Mention::class, WorkerParserCasesMention.serializer(), { WorkerParserCasesItemsItem.Mention(it) }, WorkerParserCasesItemsItem.Mention::value)
    }
}

internal object WorkerParserCasesItemsItemSerializer : SignatureUnionSerializer<WorkerParserCasesItemsItem>(
    WorkerParserCasesItemsItem::class,
    members = listOf(
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("exact", "start", "end"),
                allowed = listOf("exact", "start", "end", "prefix", "suffix", "comment", "assessment", "category"),
                fixed = emptyList(),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("exact", "entityType"),
                allowed = listOf("exact", "entityType", "prefix", "suffix"),
                fixed = emptyList(),
                values = null,
            ),
        ),
    ),
    variants = {
        listOf(
            WorkerParserCasesItemsItem.Passage.serializer(),
            WorkerParserCasesItemsItem.Mention.serializer(),
        )
    },
)

/** `worker_failure_class_cases_verdict` of the model of WorkerParserCases. */
@Generated
@Serializable
public data class WorkerParserCasesWorkerFailureClassCasesVerdict(
    public val found: Long,
    public val counted: Long,
    public val pieceChars: Long,
)

/** `read_read` of the model of WorkerParserCases. */
@Generated
@Serializable
public data class WorkerParserCasesReadRead(
    public val items: List<WorkerParserCasesItemsItem>,
    public val dropped: Long,
    public val counted: List<Long>? = null,
    public val unchecked: Long? = null,
    public val underReported: List<WorkerParserCasesWorkerFailureClassCasesVerdict>? = null,
)

/** `read` of the model of WorkerParserCases. */
@Generated
@Serializable
public data class WorkerParserCasesRead(
    public val why: String,
    public val motivation: WorkerParserCasesMotivation,
    public val text: String,
    public val category: String? = null,
    public val entityType: String? = null,
    public val reply: WorkerParserCasesReply,
    public val count: WorkerParserCasesCount? = null,
    public val countCalls: Long? = null,
    public val calls: Long,
    public val read: WorkerParserCasesReadRead,
)

/** `worker_failure_class_cases_status` of the model of WorkerParserCases: one of its cases, the one the value is. */
@Generated
@Serializable(with = WorkerParserCasesWorkerFailureClassCasesStatusSerializer::class)
public sealed interface WorkerParserCasesWorkerFailureClassCasesStatus {
    /** The case Integer: its payload, as `value`. */
    @Serializable(with = WorkerParserCasesWorkerFailureClassCasesStatus.Integer.Serializer::class)
    public data class Integer(public val value: Long) : WorkerParserCasesWorkerFailureClassCasesStatus {
        internal object Serializer : WrapperSerializer<WorkerParserCasesWorkerFailureClassCasesStatus.Integer, Long>(WorkerParserCasesWorkerFailureClassCasesStatus.Integer::class, Long.serializer(), { WorkerParserCasesWorkerFailureClassCasesStatus.Integer(it) }, WorkerParserCasesWorkerFailureClassCasesStatus.Integer::value)
    }

    /** The case String: its payload, as `value`. */
    @Serializable(with = WorkerParserCasesWorkerFailureClassCasesStatus.String.Serializer::class)
    public data class String(public val value: kotlin.String) : WorkerParserCasesWorkerFailureClassCasesStatus {
        internal object Serializer : WrapperSerializer<WorkerParserCasesWorkerFailureClassCasesStatus.String, kotlin.String>(WorkerParserCasesWorkerFailureClassCasesStatus.String::class, kotlin.String.serializer(), { WorkerParserCasesWorkerFailureClassCasesStatus.String(it) }, WorkerParserCasesWorkerFailureClassCasesStatus.String::value)
    }
}

internal object WorkerParserCasesWorkerFailureClassCasesStatusSerializer : SignatureUnionSerializer<WorkerParserCasesWorkerFailureClassCasesStatus>(
    WorkerParserCasesWorkerFailureClassCasesStatus::class,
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
            WorkerParserCasesWorkerFailureClassCasesStatus.Integer.serializer(),
            WorkerParserCasesWorkerFailureClassCasesStatus.String.serializer(),
        )
    },
)

/** `worker_failure_class_cases_failure` of the model of WorkerParserCases. */
@Generated
@Serializable
public data class WorkerParserCasesWorkerFailureClassCasesFailure(
    public val name: String? = null,
    public val stopReason: String? = null,
    public val aborted: Boolean? = null,
    public val status: WorkerParserCasesWorkerFailureClassCasesStatus? = null,
    public val salvage: List<String>? = null,
    public val verdict: WorkerParserCasesWorkerFailureClassCasesVerdict? = null,
) {
    init {
        require(aborted == null || aborted == true) { "WorkerParserCasesWorkerFailureClassCasesFailure states aborted as true" }
    }
}

/** `refused` of the model of WorkerParserCases. */
@Generated
@Serializable
public data class WorkerParserCasesRefused(
    public val why: String,
    public val motivation: WorkerParserCasesMotivation,
    public val text: String,
    public val category: String? = null,
    public val entityType: String? = null,
    public val reply: WorkerParserCasesReply,
    public val count: WorkerParserCasesCount? = null,
    public val countCalls: Long? = null,
    public val calls: Long,
    public val refused: WorkerParserCasesWorkerFailureClassCasesFailure,
)

/** `cases_item` of the model of WorkerParserCases: one of its cases, the one the value is. */
@Generated
@Serializable(with = WorkerParserCasesCasesItemSerializer::class)
public sealed interface WorkerParserCasesCasesItem {
    /** The case Read: its payload, as `value`. */
    @Serializable(with = WorkerParserCasesCasesItem.Read.Serializer::class)
    public data class Read(public val value: WorkerParserCasesRead) : WorkerParserCasesCasesItem {
        internal object Serializer : WrapperSerializer<WorkerParserCasesCasesItem.Read, WorkerParserCasesRead>(WorkerParserCasesCasesItem.Read::class, WorkerParserCasesRead.serializer(), { WorkerParserCasesCasesItem.Read(it) }, WorkerParserCasesCasesItem.Read::value)
    }

    /** The case Refused: its payload, as `value`. */
    @Serializable(with = WorkerParserCasesCasesItem.Refused.Serializer::class)
    public data class Refused(public val value: WorkerParserCasesRefused) : WorkerParserCasesCasesItem {
        internal object Serializer : WrapperSerializer<WorkerParserCasesCasesItem.Refused, WorkerParserCasesRefused>(WorkerParserCasesCasesItem.Refused::class, WorkerParserCasesRefused.serializer(), { WorkerParserCasesCasesItem.Refused(it) }, WorkerParserCasesCasesItem.Refused::value)
    }
}

internal object WorkerParserCasesCasesItemSerializer : SignatureUnionSerializer<WorkerParserCasesCasesItem>(
    WorkerParserCasesCasesItem::class,
    members = listOf(
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("why", "motivation", "text", "reply", "calls", "read"),
                allowed = listOf("why", "motivation", "text", "category", "entityType", "reply", "count", "countCalls", "calls", "read"),
                fixed = emptyList(),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("why", "motivation", "text", "reply", "calls", "refused"),
                allowed = listOf("why", "motivation", "text", "category", "entityType", "reply", "count", "countCalls", "calls", "refused"),
                fixed = emptyList(),
                values = null,
            ),
        ),
    ),
    variants = {
        listOf(
            WorkerParserCasesCasesItem.Read.serializer(),
            WorkerParserCasesCasesItem.Refused.serializer(),
        )
    },
)

/** The table, as its schema's model states it. */
@Generated
@Serializable
public data class WorkerParserCasesTable(
    @SerialName("\$comment")
    public val comment: String,
    public val cases: List<WorkerParserCasesCasesItem>,
)
