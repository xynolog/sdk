// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

/** How the last thing it asked of each of its models ended. */
@Generated
@Serializable
public data class LibrarianHealthModels(
    /** The model that makes the vector of a search's words, by its last embedding. */
    public val embedding: LibrarianModelAsked,
    /** The model that scores the candidates of a reference, by its last generation. */
    public val matcher: LibrarianModelAsked,
    /** The model that writes what a gather and a summary carry, by its last generation. */
    public val gatherer: LibrarianModelAsked,
) {
    /** How Java makes a `LibrarianHealthModels`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val embedding: LibrarianModelAsked,
        private val matcher: LibrarianModelAsked,
        private val gatherer: LibrarianModelAsked,
    ) {
        public fun build(): LibrarianHealthModels = LibrarianHealthModels(embedding = embedding, matcher = matcher, gatherer = gatherer)
    }

    public companion object {
        /** A builder of a `LibrarianHealthModels` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(embedding: LibrarianModelAsked, matcher: LibrarianModelAsked, gatherer: LibrarianModelAsked): Builder = Builder(embedding, matcher, gatherer)
    }
}
