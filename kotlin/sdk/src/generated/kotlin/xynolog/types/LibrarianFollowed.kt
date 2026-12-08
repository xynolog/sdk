// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import xynolog.Generated

/** definitions/tables/librarian/followed.ml: the signals a Librarian follows. */
@Generated
@Serializable
public data class LibrarianFollowed(
    /** The rule the table states, in prose. */
    @SerialName("\$comment")
    public val comment: String,
    /** Each signal the Librarian follows. */
    public val signals: kotlin.collections.List<String>,
) {
    /** How Java makes a `LibrarianFollowed`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val comment: String,
        private val signals: kotlin.collections.List<String>,
    ) {
        public fun build(): LibrarianFollowed = LibrarianFollowed(comment = comment, signals = signals)
    }

    public companion object {
        /** A builder of a `LibrarianFollowed` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(comment: String, signals: kotlin.collections.List<String>): Builder = Builder(comment, signals)
    }
}
