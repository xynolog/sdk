// Generated from the model of specs/src/inference/driver-cases.json; do not edit.
// Regenerate: make generate (codegen/lib/loaders/kotlin.ml)

package xynolog.protocoldata

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import kotlinx.serialization.json.JsonElement
import xynolog.Generated
import xynolog.types.WireNumber

/** `inference_provider` of the model of InferenceDriverCases. */
@Generated
@Serializable
public enum class InferenceDriverCasesInferenceProvider(
    /** The value as the wire spells it. */
    public val value: String,
) {
    @SerialName("anthropic")
    Anthropic("anthropic"),

    @SerialName("google")
    Google("google"),

    @SerialName("llamacpp")
    Llamacpp("llamacpp"),

    @SerialName("ollama")
    Ollama("ollama"),

    @SerialName("openai")
    Openai("openai"),

    @SerialName("together")
    Together("together"),

    @SerialName("vllm")
    Vllm("vllm"),
}

/** `providers_value` of the model of InferenceDriverCases. */
@Generated
@Serializable
public data class InferenceDriverCasesProvidersValue(
    public val keyHeader: String,
    public val keyValue: String,
    public val atOnce: Long,
    public val checksYield: Boolean,
    public val connectSeconds: Long,
    public val limitsSeconds: Long? = null,
)

/** `models_value` of the model of InferenceDriverCases. */
@Generated
@Serializable
public data class InferenceDriverCasesModelsValue(
    public val provider: InferenceDriverCasesInferenceProvider,
    public val contextTokens: Long,
    public val maxInputTokens: Long? = null,
    public val maxOutputTokens: Long,
    public val acceptsTemperature: Boolean? = null,
    public val holdsToSchema: Boolean? = null,
    public val thinkingOff: Boolean? = null,
    public val efforts: List<String>? = null,
    public val leastBudget: Long? = null,
) {
    init {
        require(thinkingOff == null || thinkingOff == true) { "InferenceDriverCasesModelsValue states thinkingOff as true" }
    }
}

/** `failure` of the model of InferenceDriverCases. */
@Generated
@Serializable
public data class InferenceDriverCasesFailure(
    public val row: String,
    public val says: String,
    public val raises: String? = null,
    public val status: Long? = null,
    public val stopReason: String? = null,
)

/** `unmade_item` of the model of InferenceDriverCases. */
@Generated
@Serializable
public data class InferenceDriverCasesUnmadeItem(
    public val why: String,
    public val name: String,
    public val model: String,
    public val failure: InferenceDriverCasesFailure,
)

/** `limits_item` of the model of InferenceDriverCases. */
@Generated
@Serializable
public data class InferenceDriverCasesLimitsItem(
    public val why: String,
    public val name: String,
    public val model: String,
    public val asked: List<String>,
    public val status: Long? = null,
    @Serializable(with = StatedJsonSerializer::class)
    public val answer: JsonElement? = null,
    public val answerText: String? = null,
    @Serializable(with = StatedJsonSerializer::class)
    public val limits: JsonElement? = null,
    public val failure: InferenceDriverCasesFailure? = null,
    public val logged: List<String>,
)

/** `service` of the model of InferenceDriverCases. */
@Generated
@Serializable
public enum class InferenceDriverCasesService(
    /** The value as the wire spells it. */
    public val value: String,
) {
    @SerialName("worker")
    Worker("worker"),

    @SerialName("librarian")
    Librarian("librarian"),
}

/** `elements` of the model of InferenceDriverCases. */
@Generated
@Serializable
public data class InferenceDriverCasesElements(
    public val service: InferenceDriverCasesService,
    public val format: String,
)

/** `requests_item` of the model of InferenceDriverCases. */
@Generated
@Serializable
public data class InferenceDriverCasesRequestsItem(
    public val why: String,
    public val name: String,
    public val model: String,
    public val prompt: String,
    public val maxTokens: Long,
    public val temperature: WireNumber,
    public val elements: InferenceDriverCasesElements? = null,
    public val path: String? = null,
    public val body: Map<String, JsonElement>? = null,
    public val failure: InferenceDriverCasesFailure? = null,
)

/** `answers_item` of the model of InferenceDriverCases. */
@Generated
@Serializable
public data class InferenceDriverCasesAnswersItem(
    public val why: String,
    public val name: String,
    public val model: String,
    public val structured: Boolean,
    public val status: Long? = null,
    @Serializable(with = StatedJsonSerializer::class)
    public val answer: JsonElement? = null,
    public val answerText: String? = null,
    public val text: String? = null,
    public val elements: List<Map<String, JsonElement>>? = null,
    public val stopReason: String? = null,
    public val inputTokens: Long? = null,
    public val outputTokens: Long? = null,
    public val failure: InferenceDriverCasesFailure? = null,
    public val logged: List<String>,
)

/** `item_answers_item` of the model of InferenceDriverCases. */
@Generated
@Serializable
public data class InferenceDriverCasesItemAnswersItem(
    public val status: Long? = null,
    public val headers: Map<String, String>? = null,
    public val dateIn: Long? = null,
    public val body: Map<String, JsonElement>? = null,
)

/** `askings_item` of the model of InferenceDriverCases. */
@Generated
@Serializable
public data class InferenceDriverCasesAskingsItem(
    public val why: String,
    public val name: String,
    public val provider: InferenceDriverCasesInferenceProvider? = null,
    public val answers: List<InferenceDriverCasesItemAnswersItem>,
    public val leastWaitsMs: List<Long>,
    public val mostWaitsMs: List<Long>? = null,
    public val fails: String? = null,
)

/** `counted_item` of the model of InferenceDriverCases. */
@Generated
@Serializable
public data class InferenceDriverCasesCountedItem(
    public val why: String,
    public val name: String,
    public val providers: List<InferenceDriverCasesInferenceProvider>,
    public val structured: Boolean,
    public val fails: String? = null,
    public val detail: String? = null,
    public val outcome: String? = null,
)

/** The table, as its schema's model states it. */
@Generated
@Serializable
public data class InferenceDriverCasesTable(
    @SerialName("\$comment")
    public val comment: String,
    public val providers: Map<InferenceDriverCasesInferenceProvider, InferenceDriverCasesProvidersValue>,
    public val models: Map<String, InferenceDriverCasesModelsValue>,
    public val unmade: List<InferenceDriverCasesUnmadeItem>,
    public val limits: List<InferenceDriverCasesLimitsItem>,
    public val requests: List<InferenceDriverCasesRequestsItem>,
    public val answers: List<InferenceDriverCasesAnswersItem>,
    public val askings: List<InferenceDriverCasesAskingsItem>,
    public val counted: List<InferenceDriverCasesCountedItem>,
)
