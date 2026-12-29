// Generated from the model of specs/src/worker/extraction-cases.json; do not edit.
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

/** `held_beside` of the model of WorkerExtractionCases. */
@Generated
@Serializable
public data class WorkerExtractionCasesHeldBeside(
    public val encrypted: String,
    public val legibleScan: String,
    public val legibleGermanScan: String,
)

/** `pdf_class` of the model of WorkerExtractionCases. */
@Generated
@Serializable
public enum class WorkerExtractionCasesPdfClass(
    /** The value as the wire spells it. */
    public val value: String,
) {
    A("A"),
    B("B"),
    C("C"),
    D("D"),
    E("E"),
}

/** `extraction_method` of the model of WorkerExtractionCases. */
@Generated
@Serializable
public enum class WorkerExtractionCasesExtractionMethod(
    /** The value as the wire spells it. */
    public val value: String,
) {
    @SerialName("pdf-text-layer")
    PdfTextLayer("pdf-text-layer"),

    @SerialName("table")
    Table("table"),

    @SerialName("form")
    Form("form"),

    @SerialName("ocr")
    Ocr("ocr"),

    @SerialName("transcribed")
    Transcribed("transcribed"),
}

/** `read` of the model of WorkerExtractionCases. */
@Generated
@Serializable
public data class WorkerExtractionCasesRead(
    public val why: String,
    public val fixture: String,
    public val language: String? = null,
    public val pdfClass: WorkerExtractionCasesPdfClass,
    public val method: WorkerExtractionCasesExtractionMethod,
    public val pagesWithItems: Long,
    public val words: List<String>,
    public val onPage: Map<String, Long>? = null,
    public val absent: List<String>? = null,
    public val rows: List<List<String>>? = null,
    public val unreadPages: List<Long>? = null,
)

/** `extraction_declined_reason` of the model of WorkerExtractionCases. */
@Generated
@Serializable
public enum class WorkerExtractionCasesExtractionDeclinedReason(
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

    @SerialName("language-not-taken")
    LanguageNotTaken("language-not-taken"),
}

/** `file_declined` of the model of WorkerExtractionCases. */
@Generated
@Serializable
public data class WorkerExtractionCasesFileDeclined(
    public val why: String,
    public val fixture: String,
    public val language: String? = null,
    public val declined: WorkerExtractionCasesExtractionDeclinedReason,
)

/** `utf8` of the model of WorkerExtractionCases. */
@Generated
@Serializable
public data class WorkerExtractionCasesUtf8(
    public val utf8: String,
)

/** `length` of the model of WorkerExtractionCases. */
@Generated
@Serializable
public data class WorkerExtractionCasesLength(
    public val length: Long,
)

/** `bytes` of the model of WorkerExtractionCases: one of its cases, the one the value is. */
@Generated
@Serializable(with = WorkerExtractionCasesBytesSerializer::class)
public sealed interface WorkerExtractionCasesBytes {
    /** The case Utf8: its payload, as `value`. */
    @Serializable(with = WorkerExtractionCasesBytes.Utf8.Serializer::class)
    public data class Utf8(public val value: WorkerExtractionCasesUtf8) : WorkerExtractionCasesBytes {
        internal object Serializer : WrapperSerializer<WorkerExtractionCasesBytes.Utf8, WorkerExtractionCasesUtf8>(WorkerExtractionCasesBytes.Utf8::class, WorkerExtractionCasesUtf8.serializer(), { WorkerExtractionCasesBytes.Utf8(it) }, WorkerExtractionCasesBytes.Utf8::value)
    }

    /** The case Length: its payload, as `value`. */
    @Serializable(with = WorkerExtractionCasesBytes.Length.Serializer::class)
    public data class Length(public val value: WorkerExtractionCasesLength) : WorkerExtractionCasesBytes {
        internal object Serializer : WrapperSerializer<WorkerExtractionCasesBytes.Length, WorkerExtractionCasesLength>(WorkerExtractionCasesBytes.Length::class, WorkerExtractionCasesLength.serializer(), { WorkerExtractionCasesBytes.Length(it) }, WorkerExtractionCasesBytes.Length::value)
    }
}

internal object WorkerExtractionCasesBytesSerializer : SignatureUnionSerializer<WorkerExtractionCasesBytes>(
    WorkerExtractionCasesBytes::class,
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
            WorkerExtractionCasesBytes.Utf8.serializer(),
            WorkerExtractionCasesBytes.Length.serializer(),
        )
    },
)

/** `bytes_declined` of the model of WorkerExtractionCases. */
@Generated
@Serializable
public data class WorkerExtractionCasesBytesDeclined(
    public val why: String,
    public val bytes: WorkerExtractionCasesBytes,
    public val declined: WorkerExtractionCasesExtractionDeclinedReason,
)

/** `cases_item` of the model of WorkerExtractionCases: one of its cases, the one the value is. */
@Generated
@Serializable(with = WorkerExtractionCasesCasesItemSerializer::class)
public sealed interface WorkerExtractionCasesCasesItem {
    /** The case Read: its payload, as `value`. */
    @Serializable(with = WorkerExtractionCasesCasesItem.Read.Serializer::class)
    public data class Read(public val value: WorkerExtractionCasesRead) : WorkerExtractionCasesCasesItem {
        internal object Serializer : WrapperSerializer<WorkerExtractionCasesCasesItem.Read, WorkerExtractionCasesRead>(WorkerExtractionCasesCasesItem.Read::class, WorkerExtractionCasesRead.serializer(), { WorkerExtractionCasesCasesItem.Read(it) }, WorkerExtractionCasesCasesItem.Read::value)
    }

    /** The case File_declined: its payload, as `value`. */
    @Serializable(with = WorkerExtractionCasesCasesItem.FileDeclined.Serializer::class)
    public data class FileDeclined(public val value: WorkerExtractionCasesFileDeclined) : WorkerExtractionCasesCasesItem {
        internal object Serializer : WrapperSerializer<WorkerExtractionCasesCasesItem.FileDeclined, WorkerExtractionCasesFileDeclined>(WorkerExtractionCasesCasesItem.FileDeclined::class, WorkerExtractionCasesFileDeclined.serializer(), { WorkerExtractionCasesCasesItem.FileDeclined(it) }, WorkerExtractionCasesCasesItem.FileDeclined::value)
    }

    /** The case Bytes_declined: its payload, as `value`. */
    @Serializable(with = WorkerExtractionCasesCasesItem.BytesDeclined.Serializer::class)
    public data class BytesDeclined(public val value: WorkerExtractionCasesBytesDeclined) : WorkerExtractionCasesCasesItem {
        internal object Serializer : WrapperSerializer<WorkerExtractionCasesCasesItem.BytesDeclined, WorkerExtractionCasesBytesDeclined>(WorkerExtractionCasesCasesItem.BytesDeclined::class, WorkerExtractionCasesBytesDeclined.serializer(), { WorkerExtractionCasesCasesItem.BytesDeclined(it) }, WorkerExtractionCasesCasesItem.BytesDeclined::value)
    }
}

internal object WorkerExtractionCasesCasesItemSerializer : SignatureUnionSerializer<WorkerExtractionCasesCasesItem>(
    WorkerExtractionCasesCasesItem::class,
    members = listOf(
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("why", "fixture", "pdfClass", "method", "pagesWithItems", "words"),
                allowed = listOf("why", "fixture", "language", "pdfClass", "method", "pagesWithItems", "words", "onPage", "absent", "rows", "unreadPages"),
                fixed = emptyList(),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("why", "fixture", "declined"),
                allowed = listOf("why", "fixture", "language", "declined"),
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
            WorkerExtractionCasesCasesItem.Read.serializer(),
            WorkerExtractionCasesCasesItem.FileDeclined.serializer(),
            WorkerExtractionCasesCasesItem.BytesDeclined.serializer(),
        )
    },
)

/** The table, as its schema's model states it. */
@Generated
@Serializable
public data class WorkerExtractionCasesTable(
    @SerialName("\$comment")
    public val comment: String,
    public val fixtures: String,
    public val heldBeside: WorkerExtractionCasesHeldBeside,
    public val largestPdfBytes: Long,
    public val largestTextWords: Long,
    public val largestTextCharacters: Long,
    public val cases: List<WorkerExtractionCasesCasesItem>,
)
