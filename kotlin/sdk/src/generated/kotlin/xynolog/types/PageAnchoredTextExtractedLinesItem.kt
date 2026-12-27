// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

/** Words that share a page, a baseline and a height. */
@Generated
@Serializable
public data class PageAnchoredTextExtractedLinesItem(
    /** The page, counted from 1. */
    public val p: Long,
    /** The words' vertical position in PDF points, from the bottom of the page. */
    public val y: WireNumber,
    /** The words' height in PDF points. */
    public val h: WireNumber,
    /** Each word as `[x, width, start, end]`: its horizontal position and width in PDF points, and the offsets of its text in `text`, which are whole numbers of Unicode code points from the start of `text`. */
    public val words: kotlin.collections.List<kotlin.collections.List<WireNumber>>,
) {
    /** How Java makes a `PageAnchoredTextExtractedLinesItem`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val p: Long,
        private val y: Double,
        private val h: Double,
        private val words: kotlin.collections.List<kotlin.collections.List<Double>>,
    ) {
        public fun build(): PageAnchoredTextExtractedLinesItem = PageAnchoredTextExtractedLinesItem(p = p, y = y, h = h, words = words)
    }

    public companion object {
        /** A builder of a `PageAnchoredTextExtractedLinesItem` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(p: Long, y: Double, h: Double, words: kotlin.collections.List<kotlin.collections.List<Double>>): Builder = Builder(p, y, h, words)
    }
}
