// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

/** What a job made that makes a resource's anchored text. */
@Generated
@Serializable
public data class AnchoredTextMade(
    /** The checksum of the text that was added for the job, or of the decline that says there is none, whatever became of it since. */
    public val anchoredText: String,
) : JobMade {
    /** How Java makes a `AnchoredTextMade`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val anchoredText: String,
    ) {
        public fun build(): AnchoredTextMade = AnchoredTextMade(anchoredText = anchoredText)
    }

    public companion object {
        /** A builder of a `AnchoredTextMade` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(anchoredText: String): Builder = Builder(anchoredText)
    }
}
