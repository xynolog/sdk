// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

/** What a search by meaning keeps. */
@Generated
@Serializable
public data class KnowledgeIndexSpecLibrarianSearch(
    /** The least similarity a hit by meaning must have. */
    public val semanticFloor: WireNumber,
) {
    /** How Java makes a `KnowledgeIndexSpecLibrarianSearch`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val semanticFloor: WireNumber,
    ) {
        public fun build(): KnowledgeIndexSpecLibrarianSearch = KnowledgeIndexSpecLibrarianSearch(semanticFloor = semanticFloor)
    }

    public companion object {
        /** A builder of a `KnowledgeIndexSpecLibrarianSearch` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(semanticFloor: WireNumber): Builder = Builder(semanticFloor)
    }
}
