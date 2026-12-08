// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)
@file:OptIn(kotlin.ExperimentalStdlibApi::class)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated
import xynolog.identifiers.ResourceId

/** An edge out of a knowledge graph's main resource that is no citation, and the node at its other end. */
@Generated
@Serializable
public data class GraphConnection(
    @get:JvmExposeBoxed
    public val resourceId: ResourceId,
    /** The name of the edge's target: its node's label, or its id where the graph has no node for it. */
    public val resourceName: String,
    /** The entity types of the target's node, none where it has no node or its node states none. */
    public val entityTypes: kotlin.collections.List<String>,
    /** The edge's flag, false where it states none. */
    public val bidirectional: Boolean,
) {
    /** How Java makes a `GraphConnection`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val resourceId: ResourceId,
        private val resourceName: String,
        private val entityTypes: kotlin.collections.List<String>,
        private val bidirectional: Boolean,
    ) {
        public fun build(): GraphConnection = GraphConnection(resourceId = resourceId, resourceName = resourceName, entityTypes = entityTypes, bidirectional = bidirectional)
    }

    public companion object {
        /** A builder of a `GraphConnection` that states these, and what its setters add. */
        @JvmStatic
        @JvmExposeBoxed
        public fun builder(resourceId: ResourceId, resourceName: String, entityTypes: kotlin.collections.List<String>, bidirectional: Boolean): Builder = Builder(resourceId, resourceName, entityTypes, bidirectional)
    }
}
