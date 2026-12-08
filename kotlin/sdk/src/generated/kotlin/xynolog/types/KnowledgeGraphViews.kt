// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)

package xynolog.types

import kotlinx.serialization.Serializable
import xynolog.Generated

/** The flat views of a knowledge graph's main resource: what it is connected to, which resources cite it, and the entity types of the other annotations on it. No message carries them: each reader derives them from the graph, as definitions/tables/librarian/derive_views_cases.ml states. */
@Generated
@Serializable
public data class KnowledgeGraphViews(
    /** One for each edge from the main resource that is no citation, in the order of the edges. */
    public val connections: kotlin.collections.List<GraphConnection>,
    /** One for each resource that cites the main resource, in the order of its first citation. */
    public val citedBy: kotlin.collections.List<GraphCiter>,
    /** How many resources cite the main resource. */
    public val citedByCount: Long,
    /** The entity types of the annotations on the main resource but the focal one, each once, in the order they are first stated. */
    public val siblingEntityTypes: kotlin.collections.List<String>,
) {
    /** How Java makes a `KnowledgeGraphViews`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val connections: kotlin.collections.List<GraphConnection>,
        private val citedBy: kotlin.collections.List<GraphCiter>,
        private val citedByCount: Long,
        private val siblingEntityTypes: kotlin.collections.List<String>,
    ) {
        public fun build(): KnowledgeGraphViews = KnowledgeGraphViews(connections = connections, citedBy = citedBy, citedByCount = citedByCount, siblingEntityTypes = siblingEntityTypes)
    }

    public companion object {
        /** A builder of a `KnowledgeGraphViews` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(connections: kotlin.collections.List<GraphConnection>, citedBy: kotlin.collections.List<GraphCiter>, citedByCount: Long, siblingEntityTypes: kotlin.collections.List<String>): Builder = Builder(connections, citedBy, citedByCount, siblingEntityTypes)
    }
}
