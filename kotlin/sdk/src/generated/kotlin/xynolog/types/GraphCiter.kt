// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)
@file:OptIn(kotlin.ExperimentalStdlibApi::class)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated
import xynolog.identifiers.ResourceId

/** A resource an annotation on which cites a knowledge graph's main resource. */
@Generated
@Serializable
public data class GraphCiter(
    @get:JvmExposeBoxed
    public val resourceId: ResourceId,
    /** Its node's label, or its id where the graph has no node for it. */
    public val resourceName: String,
) {
    /** How Java makes a `GraphCiter`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val resourceId: ResourceId,
        private val resourceName: String,
    ) {
        public fun build(): GraphCiter = GraphCiter(resourceId = resourceId, resourceName = resourceName)
    }

    public companion object {
        /** A builder of a `GraphCiter` that states these, and what its setters add. */
        @JvmStatic
        @JvmExposeBoxed
        public fun builder(resourceId: ResourceId, resourceName: String): Builder = Builder(resourceId, resourceName)
    }
}
