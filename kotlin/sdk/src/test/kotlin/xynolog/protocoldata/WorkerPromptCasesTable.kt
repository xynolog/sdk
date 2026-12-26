// Generated from the model of specs/src/worker/prompt-cases.json; do not edit.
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

/** `options` of the model of WorkerPromptCases. */
@Generated
@Serializable
public data class WorkerPromptCasesOptions(
    @SerialName("num_predict")
    public val numPredict: Long,
    @SerialName("num_ctx")
    public val numCtx: Long,
    public val temperature: WireNumber,
)

/** `ollama` of the model of WorkerPromptCases. */
@Generated
@Serializable
public data class WorkerPromptCasesOllama(
    public val provider: String,
    public val contextLength: Long,
    public val options: WorkerPromptCasesOptions,
) {
    init {
        require(provider == "ollama") { "WorkerPromptCasesOllama states provider as \"ollama\"" }
    }
}

/** `anthropic` of the model of WorkerPromptCases. */
@Generated
@Serializable
public data class WorkerPromptCasesAnthropic(
    public val provider: String,
    public val maxInputTokens: Long,
    public val maxOutputTokens: Long,
    public val maxTokens: Long,
    public val stream: Boolean,
) {
    init {
        require(provider == "anthropic") { "WorkerPromptCasesAnthropic states provider as \"anthropic\"" }
    }
}

/** `requests_item` of the model of WorkerPromptCases: one of its cases, the one the value is. */
@Generated
@Serializable(with = WorkerPromptCasesRequestsItemSerializer::class)
public sealed interface WorkerPromptCasesRequestsItem {
    /** The case Ollama: its payload, as `value`. */
    @Serializable(with = WorkerPromptCasesRequestsItem.Ollama.Serializer::class)
    public data class Ollama(public val value: WorkerPromptCasesOllama) : WorkerPromptCasesRequestsItem {
        internal object Serializer : WrapperSerializer<WorkerPromptCasesRequestsItem.Ollama, WorkerPromptCasesOllama>(WorkerPromptCasesRequestsItem.Ollama::class, WorkerPromptCasesOllama.serializer(), { WorkerPromptCasesRequestsItem.Ollama(it) }, WorkerPromptCasesRequestsItem.Ollama::value)
    }

    /** The case Anthropic: its payload, as `value`. */
    @Serializable(with = WorkerPromptCasesRequestsItem.Anthropic.Serializer::class)
    public data class Anthropic(public val value: WorkerPromptCasesAnthropic) : WorkerPromptCasesRequestsItem {
        internal object Serializer : WrapperSerializer<WorkerPromptCasesRequestsItem.Anthropic, WorkerPromptCasesAnthropic>(WorkerPromptCasesRequestsItem.Anthropic::class, WorkerPromptCasesAnthropic.serializer(), { WorkerPromptCasesRequestsItem.Anthropic(it) }, WorkerPromptCasesRequestsItem.Anthropic::value)
    }
}

internal object WorkerPromptCasesRequestsItemSerializer : SignatureUnionSerializer<WorkerPromptCasesRequestsItem>(
    WorkerPromptCasesRequestsItem::class,
    members = listOf(
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("provider", "contextLength", "options"),
                allowed = listOf("provider", "contextLength", "options"),
                fixed = listOf("provider" to listOf(Literal.Text("ollama"))),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("provider", "maxInputTokens", "maxOutputTokens", "maxTokens", "stream"),
                allowed = listOf("provider", "maxInputTokens", "maxOutputTokens", "maxTokens", "stream"),
                fixed = listOf("provider" to listOf(Literal.Text("anthropic"))),
                values = null,
            ),
        ),
    ),
    variants = {
        listOf(
            WorkerPromptCasesRequestsItem.Ollama.serializer(),
            WorkerPromptCasesRequestsItem.Anthropic.serializer(),
        )
    },
)

/** `mark` of the model of WorkerPromptCases. */
@Generated
@Serializable
public data class WorkerPromptCasesMark(
    public val why: String,
    public val name: String,
    public val job: String,
    public val params: JsonElement,
    @Serializable(with = StatedJsonSerializer::class)
    public val schema: JsonElement? = null,
    public val asks: String,
    public val about: String? = null,
    public val piece: String,
    public val prompt: String,
    public val requests: List<WorkerPromptCasesRequestsItem>,
) {
    init {
        require(job == "mark") { "WorkerPromptCasesMark states job as \"mark\"" }
    }
}

/** `repair` of the model of WorkerPromptCases. */
@Generated
@Serializable
public data class WorkerPromptCasesRepair(
    public val error: String,
    public val source: String,
)

/** `yield` of the model of WorkerPromptCases. */
@Generated
@Serializable
public data class WorkerPromptCasesYield(
    public val why: String,
    public val name: String,
    public val job: String,
    public val params: JsonElement,
    public val repair: WorkerPromptCasesRepair? = null,
    public val piece: String,
    public val prompt: String,
    public val requests: List<WorkerPromptCasesRequestsItem>,
) {
    init {
        require(job == "yield") { "WorkerPromptCasesYield states job as \"yield\"" }
    }
}

/** `cases_item` of the model of WorkerPromptCases: one of its cases, the one the value is. */
@Generated
@Serializable(with = WorkerPromptCasesCasesItemSerializer::class)
public sealed interface WorkerPromptCasesCasesItem {
    /** The case Mark: its payload, as `value`. */
    @Serializable(with = WorkerPromptCasesCasesItem.Mark.Serializer::class)
    public data class Mark(public val value: WorkerPromptCasesMark) : WorkerPromptCasesCasesItem {
        internal object Serializer : WrapperSerializer<WorkerPromptCasesCasesItem.Mark, WorkerPromptCasesMark>(WorkerPromptCasesCasesItem.Mark::class, WorkerPromptCasesMark.serializer(), { WorkerPromptCasesCasesItem.Mark(it) }, WorkerPromptCasesCasesItem.Mark::value)
    }

    /** The case Yield: its payload, as `value`. */
    @Serializable(with = WorkerPromptCasesCasesItem.Yield.Serializer::class)
    public data class Yield(public val value: WorkerPromptCasesYield) : WorkerPromptCasesCasesItem {
        internal object Serializer : WrapperSerializer<WorkerPromptCasesCasesItem.Yield, WorkerPromptCasesYield>(WorkerPromptCasesCasesItem.Yield::class, WorkerPromptCasesYield.serializer(), { WorkerPromptCasesCasesItem.Yield(it) }, WorkerPromptCasesCasesItem.Yield::value)
    }
}

internal object WorkerPromptCasesCasesItemSerializer : SignatureUnionSerializer<WorkerPromptCasesCasesItem>(
    WorkerPromptCasesCasesItem::class,
    members = listOf(
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("why", "name", "job", "params", "asks", "piece", "prompt", "requests"),
                allowed = listOf("why", "name", "job", "params", "schema", "asks", "about", "piece", "prompt", "requests"),
                fixed = listOf("job" to listOf(Literal.Text("mark"))),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("why", "name", "job", "params", "piece", "prompt", "requests"),
                allowed = listOf("why", "name", "job", "params", "repair", "piece", "prompt", "requests"),
                fixed = listOf("job" to listOf(Literal.Text("yield"))),
                values = null,
            ),
        ),
    ),
    variants = {
        listOf(
            WorkerPromptCasesCasesItem.Mark.serializer(),
            WorkerPromptCasesCasesItem.Yield.serializer(),
        )
    },
)

/** The table, as its schema's model states it. */
@Generated
@Serializable
public data class WorkerPromptCasesTable(
    @SerialName("\$comment")
    public val comment: String,
    public val cases: List<WorkerPromptCasesCasesItem>,
)
