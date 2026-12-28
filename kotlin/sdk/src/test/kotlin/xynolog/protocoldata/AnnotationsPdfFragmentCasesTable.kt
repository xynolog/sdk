// Generated from the model of specs/src/annotations/pdf-fragment-cases.json; do not edit.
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

/** `pdf_coordinate` of the model of AnnotationsPdfFragmentCases. */
@Generated
@Serializable
public data class AnnotationsPdfFragmentCasesPdfCoordinate(
    public val page: Long,
    public val x: WireNumber,
    public val y: WireNumber,
    public val width: WireNumber,
    public val height: WireNumber,
)

/** `read_item` of the model of AnnotationsPdfFragmentCases. */
@Generated
@Serializable
public data class AnnotationsPdfFragmentCasesReadItem(
    public val why: String,
    public val selector: JsonElement,
    public val rectangle: AnnotationsPdfFragmentCasesPdfCoordinate?,
)

/** `written` of the model of AnnotationsPdfFragmentCases. */
@Generated
@Serializable
public data class AnnotationsPdfFragmentCasesWritten(
    public val why: String,
    public val rectangle: AnnotationsPdfFragmentCasesPdfCoordinate,
    public val selector: JsonElement,
)

/** `refused` of the model of AnnotationsPdfFragmentCases. */
@Generated
@Serializable
public data class AnnotationsPdfFragmentCasesRefused(
    public val why: String,
    public val rectangle: JsonElement,
    public val refused: Boolean,
) {
    init {
        require(refused == true) { "AnnotationsPdfFragmentCasesRefused states refused as true" }
    }
}

/** `written_item` of the model of AnnotationsPdfFragmentCases: one of its cases, the one the value is. */
@Generated
@Serializable(with = AnnotationsPdfFragmentCasesWrittenItemSerializer::class)
public sealed interface AnnotationsPdfFragmentCasesWrittenItem {
    /** The case Written: its payload, as `value`. */
    @Serializable(with = AnnotationsPdfFragmentCasesWrittenItem.Written.Serializer::class)
    public data class Written(public val value: AnnotationsPdfFragmentCasesWritten) : AnnotationsPdfFragmentCasesWrittenItem {
        internal object Serializer : WrapperSerializer<AnnotationsPdfFragmentCasesWrittenItem.Written, AnnotationsPdfFragmentCasesWritten>(AnnotationsPdfFragmentCasesWrittenItem.Written::class, AnnotationsPdfFragmentCasesWritten.serializer(), { AnnotationsPdfFragmentCasesWrittenItem.Written(it) }, AnnotationsPdfFragmentCasesWrittenItem.Written::value)
    }

    /** The case Refused: its payload, as `value`. */
    @Serializable(with = AnnotationsPdfFragmentCasesWrittenItem.Refused.Serializer::class)
    public data class Refused(public val value: AnnotationsPdfFragmentCasesRefused) : AnnotationsPdfFragmentCasesWrittenItem {
        internal object Serializer : WrapperSerializer<AnnotationsPdfFragmentCasesWrittenItem.Refused, AnnotationsPdfFragmentCasesRefused>(AnnotationsPdfFragmentCasesWrittenItem.Refused::class, AnnotationsPdfFragmentCasesRefused.serializer(), { AnnotationsPdfFragmentCasesWrittenItem.Refused(it) }, AnnotationsPdfFragmentCasesWrittenItem.Refused::value)
    }
}

internal object AnnotationsPdfFragmentCasesWrittenItemSerializer : SignatureUnionSerializer<AnnotationsPdfFragmentCasesWrittenItem>(
    AnnotationsPdfFragmentCasesWrittenItem::class,
    members = listOf(
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("why", "rectangle", "selector"),
                allowed = listOf("why", "rectangle", "selector"),
                fixed = emptyList(),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("why", "rectangle", "refused"),
                allowed = listOf("why", "rectangle", "refused"),
                fixed = listOf("refused" to listOf(Literal.Boolean(true))),
                values = null,
            ),
        ),
    ),
    variants = {
        listOf(
            AnnotationsPdfFragmentCasesWrittenItem.Written.serializer(),
            AnnotationsPdfFragmentCasesWrittenItem.Refused.serializer(),
        )
    },
)

/** The table, as its schema's model states it. */
@Generated
@Serializable
public data class AnnotationsPdfFragmentCasesTable(
    @SerialName("\$comment")
    public val comment: String,
    public val functions: List<String>,
    public val read: List<AnnotationsPdfFragmentCasesReadItem>,
    public val written: List<AnnotationsPdfFragmentCasesWrittenItem>,
)
