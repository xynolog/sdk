// Generated from the model of specs/src/annotations/builder-cases.json; do not edit.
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

/** `unstated` of the model of AnnotationsBuilderCases. */
@Generated
@Serializable
public data class AnnotationsBuilderCasesUnstated(
    public val cases: List<String>,
    public val resources: List<String>,
)

/** `generator` of the model of AnnotationsBuilderCases. */
@Generated
@Serializable
public data class AnnotationsBuilderCasesGenerator(
    @SerialName("@type")
    public val type: String,
    @SerialName("@id")
    public val id: String? = null,
    public val provider: String? = null,
    public val model: String? = null,
    @Serializable(with = StatedJsonSerializer::class)
    public val parameters: JsonElement? = null,
) {
    init {
        require(type == "Software") { "AnnotationsBuilderCasesGenerator states @type as \"Software\"" }
    }
}

/** `motivation` of the model of AnnotationsBuilderCases. */
@Generated
@Serializable
public enum class AnnotationsBuilderCasesMotivation(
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

/** `text_built` of the model of AnnotationsBuilderCases. */
@Generated
@Serializable
public data class AnnotationsBuilderCasesTextBuilt(
    public val why: String,
    public val text: String,
    public val resourceId: String,
    public val generator: AnnotationsBuilderCasesGenerator,
    public val motivation: AnnotationsBuilderCasesMotivation,
    public val span: JsonElement,
    @Serializable(with = StatedJsonSerializer::class)
    public val body: JsonElement? = null,
    public val annotation: JsonElement,
)

/** `span` of the model of AnnotationsBuilderCases. */
@Generated
@Serializable
public data class AnnotationsBuilderCasesSpan(
    public val start: WireNumber,
    public val end: WireNumber,
    public val exact: String,
    public val prefix: String? = null,
    public val suffix: String? = null,
)

/** `text_refused` of the model of AnnotationsBuilderCases. */
@Generated
@Serializable
public data class AnnotationsBuilderCasesTextRefused(
    public val why: String,
    public val text: String,
    public val resourceId: String,
    public val generator: AnnotationsBuilderCasesGenerator,
    public val motivation: AnnotationsBuilderCasesMotivation,
    public val span: AnnotationsBuilderCasesSpan,
    @Serializable(with = StatedJsonSerializer::class)
    public val body: JsonElement? = null,
    public val refused: String,
)

/** `pdf_built` of the model of AnnotationsBuilderCases. */
@Generated
@Serializable
public data class AnnotationsBuilderCasesPdfBuilt(
    public val why: String,
    public val anchored: JsonElement,
    public val resourceId: String,
    public val generator: AnnotationsBuilderCasesGenerator,
    public val motivation: AnnotationsBuilderCasesMotivation,
    public val span: JsonElement,
    @Serializable(with = StatedJsonSerializer::class)
    public val body: JsonElement? = null,
    public val annotation: JsonElement,
)

/** `pdf_refused` of the model of AnnotationsBuilderCases. */
@Generated
@Serializable
public data class AnnotationsBuilderCasesPdfRefused(
    public val why: String,
    public val anchored: JsonElement,
    public val resourceId: String,
    public val generator: AnnotationsBuilderCasesGenerator,
    public val motivation: AnnotationsBuilderCasesMotivation,
    public val span: AnnotationsBuilderCasesSpan,
    @Serializable(with = StatedJsonSerializer::class)
    public val body: JsonElement? = null,
    public val refused: String,
)

/** `cases_item` of the model of AnnotationsBuilderCases: one of its cases, the one the value is. */
@Generated
@Serializable(with = AnnotationsBuilderCasesCasesItemSerializer::class)
public sealed interface AnnotationsBuilderCasesCasesItem {
    /** The case Text_built: its payload, as `value`. */
    @Serializable(with = AnnotationsBuilderCasesCasesItem.TextBuilt.Serializer::class)
    public data class TextBuilt(public val value: AnnotationsBuilderCasesTextBuilt) : AnnotationsBuilderCasesCasesItem {
        internal object Serializer : WrapperSerializer<AnnotationsBuilderCasesCasesItem.TextBuilt, AnnotationsBuilderCasesTextBuilt>(AnnotationsBuilderCasesCasesItem.TextBuilt::class, AnnotationsBuilderCasesTextBuilt.serializer(), { AnnotationsBuilderCasesCasesItem.TextBuilt(it) }, AnnotationsBuilderCasesCasesItem.TextBuilt::value)
    }

    /** The case Text_refused: its payload, as `value`. */
    @Serializable(with = AnnotationsBuilderCasesCasesItem.TextRefused.Serializer::class)
    public data class TextRefused(public val value: AnnotationsBuilderCasesTextRefused) : AnnotationsBuilderCasesCasesItem {
        internal object Serializer : WrapperSerializer<AnnotationsBuilderCasesCasesItem.TextRefused, AnnotationsBuilderCasesTextRefused>(AnnotationsBuilderCasesCasesItem.TextRefused::class, AnnotationsBuilderCasesTextRefused.serializer(), { AnnotationsBuilderCasesCasesItem.TextRefused(it) }, AnnotationsBuilderCasesCasesItem.TextRefused::value)
    }

    /** The case Pdf_built: its payload, as `value`. */
    @Serializable(with = AnnotationsBuilderCasesCasesItem.PdfBuilt.Serializer::class)
    public data class PdfBuilt(public val value: AnnotationsBuilderCasesPdfBuilt) : AnnotationsBuilderCasesCasesItem {
        internal object Serializer : WrapperSerializer<AnnotationsBuilderCasesCasesItem.PdfBuilt, AnnotationsBuilderCasesPdfBuilt>(AnnotationsBuilderCasesCasesItem.PdfBuilt::class, AnnotationsBuilderCasesPdfBuilt.serializer(), { AnnotationsBuilderCasesCasesItem.PdfBuilt(it) }, AnnotationsBuilderCasesCasesItem.PdfBuilt::value)
    }

    /** The case Pdf_refused: its payload, as `value`. */
    @Serializable(with = AnnotationsBuilderCasesCasesItem.PdfRefused.Serializer::class)
    public data class PdfRefused(public val value: AnnotationsBuilderCasesPdfRefused) : AnnotationsBuilderCasesCasesItem {
        internal object Serializer : WrapperSerializer<AnnotationsBuilderCasesCasesItem.PdfRefused, AnnotationsBuilderCasesPdfRefused>(AnnotationsBuilderCasesCasesItem.PdfRefused::class, AnnotationsBuilderCasesPdfRefused.serializer(), { AnnotationsBuilderCasesCasesItem.PdfRefused(it) }, AnnotationsBuilderCasesCasesItem.PdfRefused::value)
    }
}

internal object AnnotationsBuilderCasesCasesItemSerializer : SignatureUnionSerializer<AnnotationsBuilderCasesCasesItem>(
    AnnotationsBuilderCasesCasesItem::class,
    members = listOf(
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("why", "text", "resourceId", "generator", "motivation", "span", "annotation"),
                allowed = listOf("why", "text", "resourceId", "generator", "motivation", "span", "body", "annotation"),
                fixed = emptyList(),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("why", "text", "resourceId", "generator", "motivation", "span", "refused"),
                allowed = listOf("why", "text", "resourceId", "generator", "motivation", "span", "body", "refused"),
                fixed = emptyList(),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("why", "anchored", "resourceId", "generator", "motivation", "span", "annotation"),
                allowed = listOf("why", "anchored", "resourceId", "generator", "motivation", "span", "body", "annotation"),
                fixed = emptyList(),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("why", "anchored", "resourceId", "generator", "motivation", "span", "refused"),
                allowed = listOf("why", "anchored", "resourceId", "generator", "motivation", "span", "body", "refused"),
                fixed = emptyList(),
                values = null,
            ),
        ),
    ),
    variants = {
        listOf(
            AnnotationsBuilderCasesCasesItem.TextBuilt.serializer(),
            AnnotationsBuilderCasesCasesItem.TextRefused.serializer(),
            AnnotationsBuilderCasesCasesItem.PdfBuilt.serializer(),
            AnnotationsBuilderCasesCasesItem.PdfRefused.serializer(),
        )
    },
)

/** `resources_item` of the model of AnnotationsBuilderCases. */
@Generated
@Serializable
public data class AnnotationsBuilderCasesResourcesItem(
    public val why: String,
    public val resourceId: String,
    public val motivation: AnnotationsBuilderCasesMotivation,
    public val generator: AnnotationsBuilderCasesGenerator? = null,
    @Serializable(with = StatedJsonSerializer::class)
    public val body: JsonElement? = null,
    public val annotation: JsonElement,
)

/** The table, as its schema's model states it. */
@Generated
@Serializable
public data class AnnotationsBuilderCasesTable(
    @SerialName("\$comment")
    public val comment: String,
    public val unstated: AnnotationsBuilderCasesUnstated,
    public val builders: List<String>,
    public val cases: List<AnnotationsBuilderCasesCasesItem>,
    public val resources: List<AnnotationsBuilderCasesResourcesItem>,
)
