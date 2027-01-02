// Generated from the model of specs/src/control/request-cases.json; do not edit.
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

/** `result` of the model of ControlRequestCases. */
@Generated
@Serializable
public data class ControlRequestCasesResult(
    public val id: JsonElement,
    public val result: Boolean,
) {
    init {
        require(result == true) { "ControlRequestCasesResult states result as true" }
    }
}

/** `data` of the model of ControlRequestCases. */
@Generated
@Serializable
public data class ControlRequestCasesData(
    public val code: String,
    public val retryable: Boolean,
    public val fields: List<String>? = null,
    public val supported: List<String>? = null,
    public val mayStillRun: Boolean? = null,
)

/** `error_error` of the model of ControlRequestCases. */
@Generated
@Serializable
public data class ControlRequestCasesErrorError(
    public val code: Long,
    public val data: ControlRequestCasesData? = null,
)

/** `error` of the model of ControlRequestCases. */
@Generated
@Serializable
public data class ControlRequestCasesError(
    public val id: JsonElement,
    public val error: ControlRequestCasesErrorError,
)

/** `answer` of the model of ControlRequestCases: one of its cases, the one the value is. */
@Generated
@Serializable(with = ControlRequestCasesAnswerSerializer::class)
public sealed interface ControlRequestCasesAnswer {
    /** The case Result: its payload, as `value`. */
    @Serializable(with = ControlRequestCasesAnswer.Result.Serializer::class)
    public data class Result(public val value: ControlRequestCasesResult) : ControlRequestCasesAnswer {
        internal object Serializer : WrapperSerializer<ControlRequestCasesAnswer.Result, ControlRequestCasesResult>(ControlRequestCasesAnswer.Result::class, ControlRequestCasesResult.serializer(), { ControlRequestCasesAnswer.Result(it) }, ControlRequestCasesAnswer.Result::value)
    }

    /** The case Error: its payload, as `value`. */
    @Serializable(with = ControlRequestCasesAnswer.Error.Serializer::class)
    public data class Error(public val value: ControlRequestCasesError) : ControlRequestCasesAnswer {
        internal object Serializer : WrapperSerializer<ControlRequestCasesAnswer.Error, ControlRequestCasesError>(ControlRequestCasesAnswer.Error::class, ControlRequestCasesError.serializer(), { ControlRequestCasesAnswer.Error(it) }, ControlRequestCasesAnswer.Error::value)
    }
}

internal object ControlRequestCasesAnswerSerializer : SignatureUnionSerializer<ControlRequestCasesAnswer>(
    ControlRequestCasesAnswer::class,
    members = listOf(
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("id", "result"),
                allowed = listOf("id", "result"),
                fixed = listOf("result" to listOf(Literal.Boolean(true))),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("id", "error"),
                allowed = listOf("id", "error"),
                fixed = emptyList(),
                values = null,
            ),
        ),
    ),
    variants = {
        listOf(
            ControlRequestCasesAnswer.Result.serializer(),
            ControlRequestCasesAnswer.Error.serializer(),
        )
    },
)

/** `cases_item` of the model of ControlRequestCases. */
@Generated
@Serializable
public data class ControlRequestCasesCasesItem(
    public val name: String,
    public val line: String,
    public val answer: ControlRequestCasesAnswer?,
)

/** The table, as its schema's model states it. */
@Generated
@Serializable
public data class ControlRequestCasesTable(
    @SerialName("\$comment")
    public val comment: String,
    public val cases: List<ControlRequestCasesCasesItem>,
)
