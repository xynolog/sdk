@file:OptIn(kotlin.ExperimentalStdlibApi::class)

package xynolog.librarian

import kotlinx.serialization.Serializable
import xynolog.identifiers.AnnotationId
import xynolog.identifiers.ResourceId
import xynolog.types.GraphAnnotationNode
import xynolog.types.GraphResourceNode
import xynolog.types.KnowledgeGraph
import xynolog.types.KnowledgeGraphNodesItem

/**
 * The flat views of a knowledge graph's main resource: what it is connected
 * to, what cites it, and what entity types the annotations on it carry.
 * `deriveViews` reads them off the graph.
 */
@Serializable
public data class GraphViews(
    /** One for each edge from the main resource that is no citation, in the order of the edges. */
    public val connections: List<Connection>,
    /** One for each resource that cites the main resource, in the order of its first citation. */
    public val citedBy: List<Citer>,
    /** How many resources cite the main resource. */
    public val citedByCount: Long,
    /** The entity types of the annotations on the main resource but the focal one, each once, in the order they are first stated. */
    public val siblingEntityTypes: List<String>,
) {
    /** An edge from the main resource that is no citation. */
    @Serializable
    public data class Connection(
        /** The edge's target. */
        public val resourceId: String,
        /** The target's node's label, or its id where the graph has no node for it. */
        public val resourceName: String,
        /** The entity types of the target's node, none where it has no node or its node states none. */
        public val entityTypes: List<String>,
        /** The edge's flag, false where it states none. */
        public val bidirectional: Boolean,
    )

    /** A resource that cites the main resource. */
    @Serializable
    public data class Citer(
        public val resourceId: String,
        /** Its node's label, or its id where the graph has no node for it. */
        public val resourceName: String,
    )
}

private fun idOf(node: KnowledgeGraphNodesItem): String = when (node) {
    is GraphResourceNode -> node.id.value
    is GraphAnnotationNode -> node.id.value
}

private fun labelOf(node: KnowledgeGraphNodesItem): String = when (node) {
    is GraphResourceNode -> node.label
    is GraphAnnotationNode -> node.label
}

private fun entityTypesOf(node: KnowledgeGraphNodesItem): List<String>? = when (node) {
    is GraphResourceNode -> node.entityTypes
    is GraphAnnotationNode -> node.entityTypes
}

/**
 * The flat views of `resource`, the main resource of `graph`, read for the
 * focal `annotation` where there is one: a pure function over a graph the
 * Librarian has already built. Protocol's derive-views case table
 * (protocol/specs/src/librarian/derive-views-cases.json) holds it.
 *
 * A citation is a `cites` edge into the main resource from an annotation that
 * an `annotation-of` edge, stated anywhere in the graph, places on another
 * resource; several from one resource are one citer. Every other edge out of
 * the main resource is a connection, whatever its type. Siblings are the
 * annotations on the main resource but the focal one. Derivation is structural
 * (an edge's ends), never a match on a free-form relationship type.
 */
@JvmOverloads
@JvmExposeBoxed
public fun deriveViews(graph: KnowledgeGraph, resource: ResourceId, annotation: AnnotationId? = null): GraphViews {
    val main = resource.value
    // An edge names its ends as text, of either kind of node: the nodes are looked up by that text.
    val nodeById = graph.nodes.associateBy(::idOf)
    // An annotation's id, and the resource it is on.
    val annotationOf = graph.edges.filter { it.type == "annotation-of" }.associate { it.source to it.target }

    val connections = mutableListOf<GraphViews.Connection>()
    val citedBy = mutableListOf<GraphViews.Citer>()
    val citing = mutableSetOf<String>()
    for (edge in graph.edges) {
        val citingResource = if (edge.type == "cites" && edge.target == main) annotationOf[edge.source] else null
        if (citingResource != null) {
            if (citing.add(citingResource)) {
                citedBy += GraphViews.Citer(citingResource, nodeById[citingResource]?.let(::labelOf) ?: citingResource)
            }
        } else if (edge.source == main) {
            val node = nodeById[edge.target]
            connections += GraphViews.Connection(
                resourceId = edge.target,
                resourceName = node?.let(::labelOf) ?: edge.target,
                entityTypes = node?.let(::entityTypesOf).orEmpty(),
                bidirectional = edge.bidirectional ?: false,
            )
        }
    }

    val siblingEntityTypes = mutableSetOf<String>()
    for (node in graph.nodes) {
        if (node is GraphAnnotationNode && node.id != annotation && annotationOf[node.id.value] == main) {
            siblingEntityTypes += node.entityTypes.orEmpty()
        }
    }

    return GraphViews(connections, citedBy, citedBy.size.toLong(), siblingEntityTypes.toList())
}
