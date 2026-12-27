// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import xynolog.Generated

/** definitions/tables/steward/words.ml: the words a rule of the Steward's may use, and what each says. */
@Generated
@Serializable
public data class StewardWords(
    /** The rule the table states, in prose. */
    @SerialName("\$comment")
    public val comment: String,
    /** What may be said of a resource, and be so or not. */
    public val predicates: kotlin.collections.List<StewardWordsPredicatesItem>,
    /** Who may be named by what they are to a resource. */
    public val people: kotlin.collections.List<StewardWordsPeopleItem>,
) {
    /** How Java makes a `StewardWords`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val comment: String,
        private val predicates: kotlin.collections.List<StewardWordsPredicatesItem>,
        private val people: kotlin.collections.List<StewardWordsPeopleItem>,
    ) {
        public fun build(): StewardWords = StewardWords(comment = comment, predicates = predicates, people = people)
    }

    public companion object {
        /** A builder of a `StewardWords` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(comment: String, predicates: kotlin.collections.List<StewardWordsPredicatesItem>, people: kotlin.collections.List<StewardWordsPeopleItem>): Builder = Builder(comment, predicates, people)
    }
}
