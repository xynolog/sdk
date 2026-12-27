// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import xynolog.Generated

/** How a text was read: a PDF's text layer (`pdf-text-layer`), a grid written as rows (`table`), a filled form's values (`form`), pixels by OCR (`ocr`), or by somebody who wrote it out or corrected it, a person or a model (`transcribed`). */
@Generated
@Serializable
public enum class ExtractionMethod(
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
