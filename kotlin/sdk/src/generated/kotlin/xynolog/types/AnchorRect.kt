// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)
@file:OptIn(kotlinx.serialization.ExperimentalSerializationApi::class)

package xynolog.types

import kotlinx.serialization.Serializable
import kotlinx.serialization.json.JsonIgnoreUnknownKeys
import xynolog.Generated

/** Where a clicked annotation's element is on the viewer's screen: its rectangle in viewport pixels, as a DOM rectangle states it. A viewer's own geometry: it rides a viewer's local frames, and a frame another participant's screen receives carries none. */
@Generated
@Serializable
@JsonIgnoreUnknownKeys
public data class AnchorRect(
    /** The rectangle's horizontal origin. */
    public val x: WireNumber,
    /** The rectangle's vertical origin. */
    public val y: WireNumber,
    /** The rectangle's width. */
    public val width: WireNumber,
    /** The rectangle's height. */
    public val height: WireNumber,
    /** The rectangle's top edge. */
    public val top: WireNumber,
    /** The rectangle's right edge. */
    public val right: WireNumber,
    /** The rectangle's bottom edge. */
    public val bottom: WireNumber,
    /** The rectangle's left edge. */
    public val left: WireNumber,
) {
    /** How Java makes a `AnchorRect`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val x: WireNumber,
        private val y: WireNumber,
        private val width: WireNumber,
        private val height: WireNumber,
        private val top: WireNumber,
        private val right: WireNumber,
        private val bottom: WireNumber,
        private val left: WireNumber,
    ) {
        public fun build(): AnchorRect = AnchorRect(x = x, y = y, width = width, height = height, top = top, right = right, bottom = bottom, left = left)
    }

    public companion object {
        /** A builder of a `AnchorRect` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(x: WireNumber, y: WireNumber, width: WireNumber, height: WireNumber, top: WireNumber, right: WireNumber, bottom: WireNumber, left: WireNumber): Builder = Builder(x, y, width, height, top, right, bottom, left)
    }
}
