// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

/** A rectangle on a page of a PDF, in PDF points, from the page's bottom-left corner with y increasing upward: what an RFC 3778 fragment selector names. */
@Generated
@Serializable
public data class PdfCoordinate(
    /** The page the rectangle is on. */
    public val page: Long,
    /** The rectangle's x. */
    public val x: WireNumber,
    /** The rectangle's y. */
    public val y: WireNumber,
    /** The rectangle's width. */
    public val width: WireNumber,
    /** The rectangle's height. */
    public val height: WireNumber,
) {
    /** How Java makes a `PdfCoordinate`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val page: Long,
        private val x: WireNumber,
        private val y: WireNumber,
        private val width: WireNumber,
        private val height: WireNumber,
    ) {
        public fun build(): PdfCoordinate = PdfCoordinate(page = page, x = x, y = y, width = width, height = height)
    }

    public companion object {
        /** A builder of a `PdfCoordinate` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(page: Long, x: WireNumber, y: WireNumber, width: WireNumber, height: WireNumber): Builder = Builder(page, x, y, width, height)
    }
}
