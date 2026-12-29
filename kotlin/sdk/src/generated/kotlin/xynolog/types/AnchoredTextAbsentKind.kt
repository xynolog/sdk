// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import xynolog.Generated

/**
 * Discriminant, sharing the `kind` field with the ExtractedText/ExtractionDeclined members so the whole answer is one flat union.
 *
 * `not-yet` — the resource's media type has text that is derived by reading its content, and nobody has added a text read from the display's present bytes. RETRY.
 *
 * `no-map` — the resource's media type has no derived text, or the resource has no display, or none with stored bytes. TERMINAL, until it has another display.
 */
@Generated
@Serializable
public enum class AnchoredTextAbsentKind(
    /** The value as the wire spells it. */
    public val value: String,
) {
    @SerialName("not-yet")
    NotYet("not-yet"),

    @SerialName("no-map")
    NoMap("no-map"),
}
