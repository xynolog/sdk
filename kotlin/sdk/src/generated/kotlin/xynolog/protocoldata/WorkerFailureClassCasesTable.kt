// Generated from the model of specs/src/worker/failure-class-cases.json; do not edit.
// Regenerate: make generate (codegen/lib/loaders/kotlin.ml)

package xynolog.protocoldata

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import kotlinx.serialization.builtins.serializer
import xynolog.Generated
import xynolog.types.Kind
import xynolog.types.Literal
import xynolog.types.Signature
import xynolog.types.SignatureUnionSerializer
import xynolog.types.WrapperSerializer

/** `status` of the model of WorkerFailureClassCases: one of its cases, the one the value is. */
@Generated
@Serializable(with = WorkerFailureClassCasesStatusSerializer::class)
public sealed interface WorkerFailureClassCasesStatus {
    /** The case Integer: its payload, as `value`. */
    @Serializable(with = WorkerFailureClassCasesStatus.Integer.Serializer::class)
    public data class Integer(public val value: Long) : WorkerFailureClassCasesStatus {
        internal object Serializer : WrapperSerializer<WorkerFailureClassCasesStatus.Integer, Long>(WorkerFailureClassCasesStatus.Integer::class, Long.serializer(), { WorkerFailureClassCasesStatus.Integer(it) }, WorkerFailureClassCasesStatus.Integer::value)
    }

    /** The case String: its payload, as `value`. */
    @Serializable(with = WorkerFailureClassCasesStatus.String.Serializer::class)
    public data class String(public val value: kotlin.String) : WorkerFailureClassCasesStatus {
        internal object Serializer : WrapperSerializer<WorkerFailureClassCasesStatus.String, kotlin.String>(WorkerFailureClassCasesStatus.String::class, kotlin.String.serializer(), { WorkerFailureClassCasesStatus.String(it) }, WorkerFailureClassCasesStatus.String::value)
    }
}

internal object WorkerFailureClassCasesStatusSerializer : SignatureUnionSerializer<WorkerFailureClassCasesStatus>(
    WorkerFailureClassCasesStatus::class,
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
            WorkerFailureClassCasesStatus.Integer.serializer(),
            WorkerFailureClassCasesStatus.String.serializer(),
        )
    },
)

/** `verdict` of the model of WorkerFailureClassCases. */
@Generated
@Serializable
public data class WorkerFailureClassCasesVerdict(
    public val found: Long,
    public val counted: Long,
    public val pieceChars: Long,
)

/** `object_` of the model of WorkerFailureClassCases. */
@Generated
@Serializable
public data class WorkerFailureClassCasesObject(
    public val name: String? = null,
    public val stopReason: String? = null,
    public val aborted: Boolean? = null,
    public val status: WorkerFailureClassCasesStatus? = null,
    public val salvage: List<String>? = null,
    public val verdict: WorkerFailureClassCasesVerdict? = null,
) {
    init {
        require(aborted == null || aborted == true) { "WorkerFailureClassCasesObject states aborted as true" }
    }
}

/** `failure` of the model of WorkerFailureClassCases: one of its cases, the one the value is. */
@Generated
@Serializable(with = WorkerFailureClassCasesFailureSerializer::class)
public sealed interface WorkerFailureClassCasesFailure {
    /** The case Object: its payload, as `value`. */
    @Serializable(with = WorkerFailureClassCasesFailure.Object.Serializer::class)
    public data class Object(public val value: WorkerFailureClassCasesObject) : WorkerFailureClassCasesFailure {
        internal object Serializer : WrapperSerializer<WorkerFailureClassCasesFailure.Object, WorkerFailureClassCasesObject>(WorkerFailureClassCasesFailure.Object::class, WorkerFailureClassCasesObject.serializer(), { WorkerFailureClassCasesFailure.Object(it) }, WorkerFailureClassCasesFailure.Object::value)
    }

    /** The case String: its payload, as `value`. */
    @Serializable(with = WorkerFailureClassCasesFailure.String.Serializer::class)
    public data class String(public val value: kotlin.String) : WorkerFailureClassCasesFailure {
        internal object Serializer : WrapperSerializer<WorkerFailureClassCasesFailure.String, kotlin.String>(WorkerFailureClassCasesFailure.String::class, kotlin.String.serializer(), { WorkerFailureClassCasesFailure.String(it) }, WorkerFailureClassCasesFailure.String::value)
    }
}

internal object WorkerFailureClassCasesFailureSerializer : SignatureUnionSerializer<WorkerFailureClassCasesFailure>(
    WorkerFailureClassCasesFailure::class,
    members = listOf(
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = emptyList(),
                allowed = listOf("name", "stopReason", "aborted", "status", "salvage", "verdict"),
                fixed = listOf("aborted" to listOf(Literal.Boolean(true))),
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
            WorkerFailureClassCasesFailure.Object.serializer(),
            WorkerFailureClassCasesFailure.String.serializer(),
        )
    },
)

/** `failure_class` of the model of WorkerFailureClassCases. */
@Generated
@Serializable
public enum class WorkerFailureClassCasesFailureClass(
    /** The value as the wire spells it. */
    public val value: String,
) {
    @SerialName("transient")
    Transient("transient"),

    @SerialName("deterministic")
    Deterministic("deterministic"),

    @SerialName("withheld")
    Withheld("withheld"),
}

/** `cases_item` of the model of WorkerFailureClassCases. */
@Generated
@Serializable
public data class WorkerFailureClassCasesCasesItem(
    public val why: String,
    public val failure: WorkerFailureClassCasesFailure?,
    public val failureClass: WorkerFailureClassCasesFailureClass?,
)

/** The table, as its schema's model states it. */
@Generated
@Serializable
public data class WorkerFailureClassCasesTable(
    @SerialName("\$comment")
    public val comment: String,
    public val cases: List<WorkerFailureClassCasesCasesItem>,
)
