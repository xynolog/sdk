// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

@Generated
@Serializable
public data class LibrarianPromptSuggestion(
    public val suggestion: String,
) {
    /** How Java makes a `LibrarianPromptSuggestion`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val suggestion: String,
    ) {
        public fun build(): LibrarianPromptSuggestion = LibrarianPromptSuggestion(suggestion = suggestion)
    }

    public companion object {
        /** A builder of a `LibrarianPromptSuggestion` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(suggestion: String): Builder = Builder(suggestion)
    }
}
