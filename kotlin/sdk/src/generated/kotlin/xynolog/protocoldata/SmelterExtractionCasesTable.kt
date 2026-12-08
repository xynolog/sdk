// Generated from the model of specs/src/smelter/extraction-cases.json; do not edit.
// Regenerate: make generate (codegen/lib/loaders/kotlin.ml)

package xynolog.protocoldata

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import kotlinx.serialization.builtins.serializer
import xynolog.Generated
import xynolog.types.Kind
import xynolog.types.Signature
import xynolog.types.SignatureUnionSerializer
import xynolog.types.WrapperSerializer

/** `held_beside` of the model of SmelterExtractionCases. */
@Generated
@Serializable
public data class SmelterExtractionCasesHeldBeside(
    public val encrypted: String,
    public val legibleScan: String,
)

/** `pdf_class` of the model of SmelterExtractionCases. */
@Generated
@Serializable
public enum class SmelterExtractionCasesPdfClass(
    /** The value as the wire spells it. */
    public val value: String,
) {
    A("A"),
    B("B"),
    C("C"),
    D("D"),
    E("E"),
}

/** `extraction_method` of the model of SmelterExtractionCases. */
@Generated
@Serializable
public enum class SmelterExtractionCasesExtractionMethod(
    /** The value as the wire spells it. */
    public val value: String,
) {
    @SerialName("text-passthrough")
    TextPassthrough("text-passthrough"),

    @SerialName("pdf-text-layer")
    PdfTextLayer("pdf-text-layer"),

    @SerialName("table")
    Table("table"),

    @SerialName("form")
    Form("form"),

    @SerialName("ocr")
    Ocr("ocr"),
}

/** `read` of the model of SmelterExtractionCases. */
@Generated
@Serializable
public data class SmelterExtractionCasesRead(
    public val why: String,
    public val fixture: String,
    public val pdfClass: SmelterExtractionCasesPdfClass,
    public val method: SmelterExtractionCasesExtractionMethod,
    public val pagesWithItems: Long,
    public val words: List<String>,
    public val onPage: Map<String, Long>? = null,
    public val absent: List<String>? = null,
    public val rows: List<List<String>>? = null,
    public val unreadPages: List<Long>? = null,
)

/** `extraction_declined_reason` of the model of SmelterExtractionCases. */
@Generated
@Serializable
public enum class SmelterExtractionCasesExtractionDeclinedReason(
    /** The value as the wire spells it. */
    public val value: String,
) {
    @SerialName("no-text-layer")
    NoTextLayer("no-text-layer"),

    @SerialName("encrypted")
    Encrypted("encrypted"),

    @SerialName("corrupt")
    Corrupt("corrupt"),

    @SerialName("too-large")
    TooLarge("too-large"),
}

/** `file_declined` of the model of SmelterExtractionCases. */
@Generated
@Serializable
public data class SmelterExtractionCasesFileDeclined(
    public val why: String,
    public val fixture: String,
    public val declined: SmelterExtractionCasesExtractionDeclinedReason,
)

/** `utf8` of the model of SmelterExtractionCases. */
@Generated
@Serializable
public data class SmelterExtractionCasesUtf8(
    public val utf8: String,
)

/** `length` of the model of SmelterExtractionCases. */
@Generated
@Serializable
public data class SmelterExtractionCasesLength(
    public val length: Long,
)

/** `bytes` of the model of SmelterExtractionCases: one of its cases, the one the value is. */
@Generated
@Serializable(with = SmelterExtractionCasesBytesSerializer::class)
public sealed interface SmelterExtractionCasesBytes {
    /** The case Utf8: its payload, as `value`. */
    @Serializable(with = SmelterExtractionCasesBytes.Utf8.Serializer::class)
    public data class Utf8(public val value: SmelterExtractionCasesUtf8) : SmelterExtractionCasesBytes {
        internal object Serializer : WrapperSerializer<SmelterExtractionCasesBytes.Utf8, SmelterExtractionCasesUtf8>(SmelterExtractionCasesBytes.Utf8::class, SmelterExtractionCasesUtf8.serializer(), { SmelterExtractionCasesBytes.Utf8(it) }, SmelterExtractionCasesBytes.Utf8::value)
    }

    /** The case Length: its payload, as `value`. */
    @Serializable(with = SmelterExtractionCasesBytes.Length.Serializer::class)
    public data class Length(public val value: SmelterExtractionCasesLength) : SmelterExtractionCasesBytes {
        internal object Serializer : WrapperSerializer<SmelterExtractionCasesBytes.Length, SmelterExtractionCasesLength>(SmelterExtractionCasesBytes.Length::class, SmelterExtractionCasesLength.serializer(), { SmelterExtractionCasesBytes.Length(it) }, SmelterExtractionCasesBytes.Length::value)
    }
}

internal object SmelterExtractionCasesBytesSerializer : SignatureUnionSerializer<SmelterExtractionCasesBytes>(
    SmelterExtractionCasesBytes::class,
    members = listOf(
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("utf8"),
                allowed = listOf("utf8"),
                fixed = emptyList(),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("length"),
                allowed = listOf("length"),
                fixed = emptyList(),
                values = null,
            ),
        ),
    ),
    variants = {
        listOf(
            SmelterExtractionCasesBytes.Utf8.serializer(),
            SmelterExtractionCasesBytes.Length.serializer(),
        )
    },
)

/** `bytes_declined` of the model of SmelterExtractionCases. */
@Generated
@Serializable
public data class SmelterExtractionCasesBytesDeclined(
    public val why: String,
    public val bytes: SmelterExtractionCasesBytes,
    public val declined: SmelterExtractionCasesExtractionDeclinedReason,
)

/** `cases_item` of the model of SmelterExtractionCases: one of its cases, the one the value is. */
@Generated
@Serializable(with = SmelterExtractionCasesCasesItemSerializer::class)
public sealed interface SmelterExtractionCasesCasesItem {
    /** The case Read: its payload, as `value`. */
    @Serializable(with = SmelterExtractionCasesCasesItem.Read.Serializer::class)
    public data class Read(public val value: SmelterExtractionCasesRead) : SmelterExtractionCasesCasesItem {
        internal object Serializer : WrapperSerializer<SmelterExtractionCasesCasesItem.Read, SmelterExtractionCasesRead>(SmelterExtractionCasesCasesItem.Read::class, SmelterExtractionCasesRead.serializer(), { SmelterExtractionCasesCasesItem.Read(it) }, SmelterExtractionCasesCasesItem.Read::value)
    }

    /** The case File_declined: its payload, as `value`. */
    @Serializable(with = SmelterExtractionCasesCasesItem.FileDeclined.Serializer::class)
    public data class FileDeclined(public val value: SmelterExtractionCasesFileDeclined) : SmelterExtractionCasesCasesItem {
        internal object Serializer : WrapperSerializer<SmelterExtractionCasesCasesItem.FileDeclined, SmelterExtractionCasesFileDeclined>(SmelterExtractionCasesCasesItem.FileDeclined::class, SmelterExtractionCasesFileDeclined.serializer(), { SmelterExtractionCasesCasesItem.FileDeclined(it) }, SmelterExtractionCasesCasesItem.FileDeclined::value)
    }

    /** The case Bytes_declined: its payload, as `value`. */
    @Serializable(with = SmelterExtractionCasesCasesItem.BytesDeclined.Serializer::class)
    public data class BytesDeclined(public val value: SmelterExtractionCasesBytesDeclined) : SmelterExtractionCasesCasesItem {
        internal object Serializer : WrapperSerializer<SmelterExtractionCasesCasesItem.BytesDeclined, SmelterExtractionCasesBytesDeclined>(SmelterExtractionCasesCasesItem.BytesDeclined::class, SmelterExtractionCasesBytesDeclined.serializer(), { SmelterExtractionCasesCasesItem.BytesDeclined(it) }, SmelterExtractionCasesCasesItem.BytesDeclined::value)
    }
}

internal object SmelterExtractionCasesCasesItemSerializer : SignatureUnionSerializer<SmelterExtractionCasesCasesItem>(
    SmelterExtractionCasesCasesItem::class,
    members = listOf(
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("why", "fixture", "pdfClass", "method", "pagesWithItems", "words"),
                allowed = listOf("why", "fixture", "pdfClass", "method", "pagesWithItems", "words", "onPage", "absent", "rows", "unreadPages"),
                fixed = emptyList(),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("why", "fixture", "declined"),
                allowed = listOf("why", "fixture", "declined"),
                fixed = emptyList(),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("why", "bytes", "declined"),
                allowed = listOf("why", "bytes", "declined"),
                fixed = emptyList(),
                values = null,
            ),
        ),
    ),
    variants = {
        listOf(
            SmelterExtractionCasesCasesItem.Read.serializer(),
            SmelterExtractionCasesCasesItem.FileDeclined.serializer(),
            SmelterExtractionCasesCasesItem.BytesDeclined.serializer(),
        )
    },
)

/** The table, as its schema's model states it. */
@Generated
@Serializable
public data class SmelterExtractionCasesTable(
    @SerialName("\$comment")
    public val comment: String,
    public val fixtures: String,
    public val heldBeside: SmelterExtractionCasesHeldBeside,
    public val largestPdfBytes: Long,
    public val cases: List<SmelterExtractionCasesCasesItem>,
)
