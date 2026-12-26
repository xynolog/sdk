// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)
@file:OptIn(kotlinx.serialization.ExperimentalSerializationApi::class, kotlin.ExperimentalStdlibApi::class)

package xynolog.types

import kotlinx.serialization.Serializable
import kotlinx.serialization.json.JsonIgnoreUnknownKeys
import xynolog.Generated
import xynolog.identifiers.ResourceId

/** Request for a page of the annotations elsewhere, and the conversations, that refer to a resource. The Librarian answers from the graph. */
@Generated
@Serializable
@JsonIgnoreUnknownKeys
public data class GatherReferencedByRequest(
    @get:JvmExposeBoxed
    public val resourceId: ResourceId,
    /** The one motivation the annotations answered have. A conversation has none, so where one is stated annotations alone are answered. Where none is, every annotation and every conversation that refers to the resource is. */
    public val motivation: Motivation? = null,
    /** How many of what refers to the resource are passed over before the page begins. */
    public val offset: Long? = null,
    /** The most entries a page has. */
    public val limit: Long? = null,
) {
    /** How Java makes a `GatherReferencedByRequest`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val resourceId: ResourceId,
    ) {
        private var motivation: Motivation? = null
        private var offset: Long? = null
        private var limit: Long? = null

        public fun motivation(motivation: Motivation?): Builder = apply { this.motivation = motivation }
        public fun offset(offset: Long?): Builder = apply { this.offset = offset }
        public fun limit(limit: Long?): Builder = apply { this.limit = limit }

        public fun build(): GatherReferencedByRequest = GatherReferencedByRequest(resourceId = resourceId, motivation = motivation, offset = offset, limit = limit)
    }

    public companion object {
        /** A builder of a `GatherReferencedByRequest` that states these, and what its setters add. */
        @JvmStatic
        @JvmExposeBoxed
        public fun builder(resourceId: ResourceId): Builder = Builder(resourceId)
    }
}
