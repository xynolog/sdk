// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)
@file:OptIn(kotlinx.serialization.ExperimentalSerializationApi::class)

package xynolog.types

import kotlinx.serialization.Serializable
import kotlinx.serialization.json.JsonIgnoreUnknownKeys
import xynolog.Generated

/**
 * There is no coordinate map to serve, and WHY — the distinction a bare null could not carry.
 *
 * One member covers both absences because neither carries a payload; `kind` alone is the fact. Retryability is legible from the name, deliberately: a caller must not need a lookup table to decide whether to come back.
 */
@Generated
@Serializable
@JsonIgnoreUnknownKeys
public data class AnchoredTextAbsent(
    /**
     * Discriminant, sharing the `kind` field with the ExtractedText/ExtractionDeclined members so the whole answer is one flat union.
     *
     * `not-yet` — the resource's media type has text that is derived by reading its content, and nobody has added a text read from the display's present bytes. RETRY.
     *
     * `no-map` — the resource's media type has no derived text, or the resource has no display, or none with stored bytes. TERMINAL, until it has another display.
     */
    public val kind: AnchoredTextAbsentKind,
) : AnchoredTextAnswer {
    /** How Java makes a `AnchoredTextAbsent`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val kind: AnchoredTextAbsentKind,
    ) {
        public fun build(): AnchoredTextAbsent = AnchoredTextAbsent(kind = kind)
    }

    public companion object {
        /** A builder of a `AnchoredTextAbsent` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(kind: AnchoredTextAbsentKind): Builder = Builder(kind)
    }
}
