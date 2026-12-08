// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

/** A search pipeline's state: the results of the last query answered, and whether a query is still on its way. What a result is, R, is the search's source's. */
@Generated
@Serializable
public data class SearchState<R>(
    /** The last answered query's results, as its source gives them. */
    public val results: kotlin.collections.List<R>,
    /** Whether a query is on its way. */
    public val isSearching: Boolean,
) {
    /** How Java makes a `SearchState`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder<R> internal constructor(
        private val results: kotlin.collections.List<R>,
        private val isSearching: Boolean,
    ) {
        public fun build(): SearchState<R> = SearchState(results = results, isSearching = isSearching)
    }

    public companion object {
        /** A builder of a `SearchState` that states these, and what its setters add. */
        @JvmStatic
        public fun <R> builder(results: kotlin.collections.List<R>, isSearching: Boolean): Builder<R> = Builder(results, isSearching)
    }
}
