// Generated from the model of specs/src/annotations/text-under-cases.json; do not edit.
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
import xynolog.types.WireNumber
import xynolog.types.WrapperSerializer

/** `pdf_coordinate` of the model of AnnotationsTextUnderCases. */
@Generated
@Serializable
public data class AnnotationsTextUnderCasesPdfCoordinate(
    public val page: Long,
    public val x: WireNumber,
    public val y: WireNumber,
    public val width: WireNumber,
    public val height: WireNumber,
)

/** `answered` of the model of AnnotationsTextUnderCases. */
@Generated
@Serializable
public data class AnnotationsTextUnderCasesAnswered(
    public val why: String,
    public val anchored: JsonElement,
    public val rect: AnnotationsTextUnderCasesPdfCoordinate,
    public val under: String,
)

/** `refused` of the model of AnnotationsTextUnderCases. */
@Generated
@Serializable
public data class AnnotationsTextUnderCasesRefused(
    public val why: String,
    public val anchored: JsonElement,
    public val rect: AnnotationsTextUnderCasesPdfCoordinate,
    public val refused: String,
)

/** `cases_item` of the model of AnnotationsTextUnderCases: one of its cases, the one the value is. */
@Generated
@Serializable(with = AnnotationsTextUnderCasesCasesItemSerializer::class)
public sealed interface AnnotationsTextUnderCasesCasesItem {
    /** The case Answered: its payload, as `value`. */
    @Serializable(with = AnnotationsTextUnderCasesCasesItem.Answered.Serializer::class)
    public data class Answered(public val value: AnnotationsTextUnderCasesAnswered) : AnnotationsTextUnderCasesCasesItem {
        internal object Serializer : WrapperSerializer<AnnotationsTextUnderCasesCasesItem.Answered, AnnotationsTextUnderCasesAnswered>(AnnotationsTextUnderCasesCasesItem.Answered::class, AnnotationsTextUnderCasesAnswered.serializer(), { AnnotationsTextUnderCasesCasesItem.Answered(it) }, AnnotationsTextUnderCasesCasesItem.Answered::value)
    }

    /** The case Refused: its payload, as `value`. */
    @Serializable(with = AnnotationsTextUnderCasesCasesItem.Refused.Serializer::class)
    public data class Refused(public val value: AnnotationsTextUnderCasesRefused) : AnnotationsTextUnderCasesCasesItem {
        internal object Serializer : WrapperSerializer<AnnotationsTextUnderCasesCasesItem.Refused, AnnotationsTextUnderCasesRefused>(AnnotationsTextUnderCasesCasesItem.Refused::class, AnnotationsTextUnderCasesRefused.serializer(), { AnnotationsTextUnderCasesCasesItem.Refused(it) }, AnnotationsTextUnderCasesCasesItem.Refused::value)
    }
}

internal object AnnotationsTextUnderCasesCasesItemSerializer : SignatureUnionSerializer<AnnotationsTextUnderCasesCasesItem>(
    AnnotationsTextUnderCasesCasesItem::class,
    members = listOf(
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("why", "anchored", "rect", "under"),
                allowed = listOf("why", "anchored", "rect", "under"),
                fixed = emptyList(),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("why", "anchored", "rect", "refused"),
                allowed = listOf("why", "anchored", "rect", "refused"),
                fixed = emptyList(),
                values = null,
            ),
        ),
    ),
    variants = {
        listOf(
            AnnotationsTextUnderCasesCasesItem.Answered.serializer(),
            AnnotationsTextUnderCasesCasesItem.Refused.serializer(),
        )
    },
)

/** The table, as its schema's model states it. */
@Generated
@Serializable
public data class AnnotationsTextUnderCasesTable(
    @SerialName("\$comment")
    public val comment: String,
    public val cases: List<AnnotationsTextUnderCasesCasesItem>,
)
