// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

/** What a reading of what refers to a resource is told beside the resource: GatherReferencedByRequest's other members. definitions/tables/client/surface.ml's `gather.referencedBy` cases state what is sent for one left out. */
@Generated
@Serializable
public data class ReferencedByFilters(
    /** The one motivation the annotations answered have. A conversation has none, so where one is stated annotations alone are answered. Where none is, every annotation and every conversation that refers to the resource is. */
    public val motivation: Motivation? = null,
    /** How many of what refers to the resource are passed over before the page begins. */
    public val offset: Long? = null,
    /** The most entries a page has. */
    public val limit: Long? = null,
) {
    /** How Java makes a `ReferencedByFilters`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor() {
        private var motivation: Motivation? = null
        private var offset: Long? = null
        private var limit: Long? = null

        public fun motivation(motivation: Motivation?): Builder = apply { this.motivation = motivation }
        public fun offset(offset: Long?): Builder = apply { this.offset = offset }
        public fun limit(limit: Long?): Builder = apply { this.limit = limit }

        public fun build(): ReferencedByFilters = ReferencedByFilters(motivation = motivation, offset = offset, limit = limit)
    }

    public companion object {
        /** A builder of a `ReferencedByFilters` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(): Builder = Builder()
    }
}
