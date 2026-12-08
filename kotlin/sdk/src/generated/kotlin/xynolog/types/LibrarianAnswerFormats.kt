// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import xynolog.Generated

/** definitions/tables/librarian/answer_formats.ml: the element of the array each prompt that asks for elements asks a model for. */
@Generated
@Serializable
public data class LibrarianAnswerFormats(
    /** The rule the table states, in prose. */
    @SerialName("\$comment")
    public val comment: String,
    public val formats: kotlin.collections.List<LibrarianAnswerFormatsFormatsItem>,
) {
    /** How Java makes a `LibrarianAnswerFormats`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val comment: String,
        private val formats: kotlin.collections.List<LibrarianAnswerFormatsFormatsItem>,
    ) {
        public fun build(): LibrarianAnswerFormats = LibrarianAnswerFormats(comment = comment, formats = formats)
    }

    public companion object {
        /** A builder of a `LibrarianAnswerFormats` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(comment: String, formats: kotlin.collections.List<LibrarianAnswerFormatsFormatsItem>): Builder = Builder(comment, formats)
    }
}
