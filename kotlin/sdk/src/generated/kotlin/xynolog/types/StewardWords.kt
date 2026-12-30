// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import xynolog.Generated

/** definitions/tables/steward/words.ml: the words that the Steward's rules are made of in the end, and what each says. */
@Generated
@Serializable
public data class StewardWords(
    /** The rule the table states, in prose. */
    @SerialName("\$comment")
    public val comment: String,
    /** What a Steward reads, of the record or of the registry of media types, and is so or not. */
    public val facts: kotlin.collections.List<StewardWordsFactsItem>,
    /** Who may be named by what they are to a resource. */
    public val people: kotlin.collections.List<StewardWordsPeopleItem>,
) {
    /** How Java makes a `StewardWords`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val comment: String,
        private val facts: kotlin.collections.List<StewardWordsFactsItem>,
        private val people: kotlin.collections.List<StewardWordsPeopleItem>,
    ) {
        public fun build(): StewardWords = StewardWords(comment = comment, facts = facts, people = people)
    }

    public companion object {
        /** A builder of a `StewardWords` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(comment: String, facts: kotlin.collections.List<StewardWordsFactsItem>, people: kotlin.collections.List<StewardWordsPeopleItem>): Builder = Builder(comment, facts, people)
    }
}
