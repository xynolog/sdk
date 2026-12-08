// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.Serializable
import kotlinx.serialization.json.JsonElement
import xynolog.Generated

@Generated
@Serializable
public data class LibrarianAnswerFormatsFormatsItem(
    /** A prompt that asks for elements, as definitions/tables/librarian/prompt_cases.ml's `elements` names it. */
    public val name: String,
    /** What an element is, in prose. */
    public val about: String,
    /** The JSON Schema of one element of the answer. */
    public val element: JsonElement,
) {
    /** How Java makes a `LibrarianAnswerFormatsFormatsItem`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val name: String,
        private val about: String,
        private val element: JsonElement,
    ) {
        public fun build(): LibrarianAnswerFormatsFormatsItem = LibrarianAnswerFormatsFormatsItem(name = name, about = about, element = element)
    }

    public companion object {
        /** A builder of a `LibrarianAnswerFormatsFormatsItem` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(name: String, about: String, element: JsonElement): Builder = Builder(name, about, element)
    }
}
