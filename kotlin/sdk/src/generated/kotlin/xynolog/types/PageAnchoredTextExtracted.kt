// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

/** A text, where each of its words is on the pages, and how the text was read. */
@Generated
@Serializable
public data class PageAnchoredTextExtracted(
    /** Reading-order text of the whole resource. */
    public val text: String,
    /** Where each word of `text` is, line by line. The words of a line are packed under what they share, and a line's place in the list says nothing of its place in the text. */
    public val lines: kotlin.collections.List<PageAnchoredTextExtractedLinesItem>,
    /** How the text was extracted. */
    public val method: ExtractionMethod,
    /** PDF classification, when the source was a PDF. */
    public val pdfClass: PdfClass? = null,
    /** How well the engine read the pixels, when any of this text came from OCR. */
    public val ocrConfidence: OcrConfidence? = null,
    /** 1-indexed pages this extraction could not read — present only for partially covered documents (class C). */
    public val unreadPages: kotlin.collections.List<Long>? = null,
) : PageAnchoredText {
    /** How Java makes a `PageAnchoredTextExtracted`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val text: String,
        private val lines: kotlin.collections.List<PageAnchoredTextExtractedLinesItem>,
        private val method: ExtractionMethod,
    ) {
        private var pdfClass: PdfClass? = null
        private var ocrConfidence: OcrConfidence? = null
        private var unreadPages: kotlin.collections.List<Long>? = null

        public fun pdfClass(pdfClass: PdfClass?): Builder = apply { this.pdfClass = pdfClass }
        public fun ocrConfidence(ocrConfidence: OcrConfidence?): Builder = apply { this.ocrConfidence = ocrConfidence }
        public fun unreadPages(unreadPages: kotlin.collections.List<Long>?): Builder = apply { this.unreadPages = unreadPages }

        public fun build(): PageAnchoredTextExtracted = PageAnchoredTextExtracted(text = text, lines = lines, method = method, pdfClass = pdfClass, ocrConfidence = ocrConfidence, unreadPages = unreadPages)
    }

    public companion object {
        /** A builder of a `PageAnchoredTextExtracted` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(text: String, lines: kotlin.collections.List<PageAnchoredTextExtractedLinesItem>, method: ExtractionMethod): Builder = Builder(text, lines, method)
    }
}
