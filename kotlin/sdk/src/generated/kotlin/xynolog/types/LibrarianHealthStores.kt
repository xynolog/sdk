// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

/** How the last thing it asked of each of its stores ended. */
@Generated
@Serializable
public data class LibrarianHealthStores(
    /** Its graph database. */
    public val graph: LibrarianStoreAsked,
    /** Its vector index. One that says it has no such collection answered. */
    public val vectors: LibrarianStoreAsked,
) {
    /** How Java makes a `LibrarianHealthStores`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val graph: LibrarianStoreAsked,
        private val vectors: LibrarianStoreAsked,
    ) {
        public fun build(): LibrarianHealthStores = LibrarianHealthStores(graph = graph, vectors = vectors)
    }

    public companion object {
        /** A builder of a `LibrarianHealthStores` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(graph: LibrarianStoreAsked, vectors: LibrarianStoreAsked): Builder = Builder(graph, vectors)
    }
}
