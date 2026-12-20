// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import xynolog.Generated

/** definitions/tables/librarian/places.ml: how many requests of one channel a Librarian answers at once, and how many wait. */
@Generated
@Serializable
public data class LibrarianPlaces(
    /** The rule the table states, in prose. */
    @SerialName("\$comment")
    public val comment: String,
    /** Each request the two bounds are of: each has places of its own. */
    public val requests: kotlin.collections.List<String>,
    /** How many requests of one channel are answered at once, at most. */
    public val atOnce: Long,
    /** How many requests of one channel wait, at most, beside those being answered. */
    public val waiting: Long,
) {
    /** How Java makes a `LibrarianPlaces`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val comment: String,
        private val requests: kotlin.collections.List<String>,
        private val atOnce: Long,
        private val waiting: Long,
    ) {
        public fun build(): LibrarianPlaces = LibrarianPlaces(comment = comment, requests = requests, atOnce = atOnce, waiting = waiting)
    }

    public companion object {
        /** A builder of a `LibrarianPlaces` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(comment: String, requests: kotlin.collections.List<String>, atOnce: Long, waiting: Long): Builder = Builder(comment, requests, atOnce, waiting)
    }
}
