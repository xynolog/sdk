package xynolog.annotations

import xynolog.types.FragmentSelector
import xynolog.types.PdfCoordinate
import xynolog.types.decimalText

/*
 * A rectangle on a page of a PDF, written as a FragmentSelector and read from
 * one. A rectangle is in PDF points from the bottom-left corner of its page, y
 * growing upward. A selector's value has the parameters of RFC 3778, page and
 * viewrect, and not its rectangle, which the RFC measures from the page's top
 * left corner. How a value is written and read is Protocol's own rule:
 * protocol/specs/src/annotations/pdf-fragment-cases.json holds it, for this and
 * for every other SDK.
 */

/** What the selector of a rectangle on a page of a PDF conforms to. */
private const val PDF_FRAGMENTS = "http://tools.ietf.org/rfc/rfc3778"

/** The greatest page a `PdfCoordinate` has. The first is 1. */
private const val LAST_PAGE = 9007199254740991L

private val PAGE = Regex("[0-9]+")

private val NUMBER = Regex("-?[0-9]+(\\.[0-9]+)?")

/**
 * The selector of a rectangle on a page of a PDF, for an annotation drawn
 * there. `pdfRectangle` reads it back as the same rectangle.
 *
 * A rectangle that no reader would find throws `IllegalArgumentException`: one
 * on a page below 1 or above 9007199254740991, or with a number that is not
 * finite.
 */
public fun pdfFragment(rectangle: PdfCoordinate): FragmentSelector {
    val (page, x, y, width, height) = rectangle
    require(page in 1..LAST_PAGE) { "$page is no page of a PDF: the first is 1, and the last $LAST_PAGE" }
    val viewrect = listOf(x, y, width, height)
    require(viewrect.all { it.isFinite() }) { "${viewrect.joinToString(",")} is no rectangle on a page of a PDF: its numbers are not all finite" }
    return FragmentSelector(value = "page=$page&viewrect=${viewrect.joinToString(",") { decimalText(it) }}", conformsTo = PDF_FRAGMENTS)
}

/**
 * The rectangle on a page of a PDF that a selector finds. Null where it finds
 * none: a recording's selector, or one whose value lacks a `page` or a
 * `viewrect` or has one that is none. What the selector conforms to is not
 * read.
 */
public fun pdfRectangle(selector: FragmentSelector): PdfCoordinate? {
    fun parameter(name: String) = selector.value.split('&').firstOrNull { it.startsWith("$name=") }?.substringAfter('=')
    val page = parameter("page")?.takeIf { PAGE.matches(it) }?.toLongOrNull()?.takeIf { it in 1..LAST_PAGE } ?: return null
    val numbers = parameter("viewrect")?.split(',') ?: return null
    if (numbers.size != 4 || !numbers.all { NUMBER.matches(it) }) return null
    val viewrect = numbers.map { it.toDouble() }
    if (!viewrect.all { it.isFinite() }) return null
    val (x, y, width, height) = viewrect
    return PdfCoordinate(page, x, y, width, height)
}
