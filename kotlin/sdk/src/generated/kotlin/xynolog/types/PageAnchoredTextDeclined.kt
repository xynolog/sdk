// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

/** A decline: the content was read, and gave no text. */
@Generated
@Serializable
public data class PageAnchoredTextDeclined(
    /** Why extraction yielded nothing, by class. */
    public val declined: ExtractionDeclinedReason,
) : PageAnchoredText {
    /** How Java makes a `PageAnchoredTextDeclined`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val declined: ExtractionDeclinedReason,
    ) {
        public fun build(): PageAnchoredTextDeclined = PageAnchoredTextDeclined(declined = declined)
    }

    public companion object {
        /** A builder of a `PageAnchoredTextDeclined` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(declined: ExtractionDeclinedReason): Builder = Builder(declined)
    }
}
