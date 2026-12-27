package xynolog.annotations

import xynolog.errors.SpanRefusal
import xynolog.errors.SpanRefusedError
import xynolog.types.AnchoredText
import xynolog.types.PdfCoordinate
import xynolog.types.PdfTextItem
import kotlin.math.max
import kotlin.math.min

/*
 * The text under a rectangle on a page of a PDF
 * (protocol/specs/src/annotations/text-under-cases.json): what the annotation of a
 * rectangle a person drew there quotes. It is the other direction of `locate`.
 */

/**
 * How much of an item's area a rectangle has to have for the item to be under
 * it. A rectangle drawn by hand runs over the edges of the lines beside the
 * ones it is meant for, and clips a word it is not meant for.
 */
private const val COVERED = 0.5

/**
 * Refuse an anchored text that has an item which is no stretch of its text.
 * The items are what say where the text is on a page, by their own offsets, so
 * one such item leaves none of them to be believed. `whole` is the text's code
 * points.
 */
internal fun refuseStrays(anchored: AnchoredText, whole: IntArray) {
    for ((index, item) in anchored.items.withIndex()) {
        if (!isASpanOf(whole.size, item.start, item.end)) {
            throw SpanRefusedError(
                SpanRefusal.ItemOutOfRange,
                "item $index of the anchored text is offsets ${item.start} to ${item.end}, which is no stretch of a text of ${whole.size} code points",
            )
        }
    }
}

/** Whether an item is under a rectangle. An item of no area never is. */
private fun isUnder(rectangle: PdfCoordinate, item: PdfTextItem): Boolean {
    val width = min(item.x + item.width, rectangle.x + rectangle.width) - max(item.x, rectangle.x)
    val height = min(item.y + item.height, rectangle.y + rectangle.height) - max(item.y, rectangle.y)
    return item.page == rectangle.page && width > 0 && height > 0 && width * height >= COVERED * item.width * item.height
}

/**
 * The text under a rectangle, for the quote of an annotation drawn there: the
 * items at least half of which it covers, in the text's order, each whole.
 * Between two of them stands the text's own white space, or one space for
 * words the rectangle missed. Empty where it covers none, and then the
 * annotation has no quote.
 *
 * An anchored text that has an item which is no stretch of its text throws
 * `SpanRefusedError` (`item-out-of-range`), as `annotationOfSpan` does.
 */
public fun textUnder(anchored: AnchoredText, rectangle: PdfCoordinate): String {
    val whole = codePointsOf(anchored.text)
    refuseStrays(anchored, whole)
    val under = anchored.items.filter { isUnder(rectangle, it) }.sortedBy { it.start }
    val quoted = StringBuilder()
    for ((index, item) in under.withIndex()) {
        if (index > 0) {
            val gap = whole.text(min(under[index - 1].end, item.start).toInt(), item.start.toInt())
            quoted.append(if (trimmed(gap).isEmpty()) gap else " ")
        }
        quoted.append(whole.text(item.start.toInt(), item.end.toInt()))
    }
    return trimmed(quoted.toString())
}
