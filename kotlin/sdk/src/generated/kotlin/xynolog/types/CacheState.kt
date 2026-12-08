// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import xynolog.Generated

/** Where a live query's key stands, told apart by `status`, CacheStatus's (contract/CACHE-SEMANTICS.md): pending, with no value yet; ready, with its value, a V; or failed, with the SDK's error. A V is what the query holds, the cache's. */
@Generated
public sealed interface CacheState<out V> {
    /** No value yet. */
    public data object Pending : CacheState<Nothing>

    /** The key holds a value. */
    public data class Ready<out V>(
        /** The value the key holds. */
        public val value: V,
    ) : CacheState<V>

    /** The key holds no value, and its fetch failed. */
    public data class Failed(
        /** The failure: the SDK's own error. */
        public val error: Exception,
    ) : CacheState<Nothing>
}
