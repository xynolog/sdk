// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

/** The bound on a gather. */
@Generated
@Serializable
public data class LibrarianConfigGather(
    /** How long one request waits for the Smelter, in milliseconds: for the text of a resource whose text is derived, and, in a gather around a resource, for its decision on the resource, before the request is answered without the text or the similar passages. */
    public val settleTimeoutMs: Long,
) {
    /** How Java makes a `LibrarianConfigGather`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val settleTimeoutMs: Long,
    ) {
        public fun build(): LibrarianConfigGather = LibrarianConfigGather(settleTimeoutMs = settleTimeoutMs)
    }

    public companion object {
        /** A builder of a `LibrarianConfigGather` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(settleTimeoutMs: Long): Builder = Builder(settleTimeoutMs)
    }
}
