// Generated from the component schemas in protocol/specs/src; do not edit.
// Regenerate: make generate (codegen/lib/kotlin_sdk/kotlin_sdk.ml)
@file:OptIn(kotlinx.serialization.ExperimentalSerializationApi::class)

package xynolog.types

import kotlinx.serialization.Serializable
import kotlinx.serialization.json.JsonIgnoreUnknownKeys
import xynolog.Generated

/** Knowledge graph gathered for an LLM context — a shared backbone in which resources AND annotations are typed nodes, connected by typed (optionally bidirectional) edges. The flat views the matcher and generation read, KnowledgeGraphViews, are derived from these nodes and edges. */
@Generated
@Serializable
@JsonIgnoreUnknownKeys
public data class KnowledgeGraph(
    public val nodes: kotlin.collections.List<KnowledgeGraphNodesItem>,
    public val edges: kotlin.collections.List<KnowledgeGraphEdgesItem>,
    /** Whether one of the graph's bounds kept something within the depth asked for out of it: the most nodes it holds, 500; the most edges, 1000; or, beyond the first link out, the most resource nodes, 200. Present, and true, only then */
    public val truncated: Boolean? = null,
) {
    /** How Java makes a `KnowledgeGraph`: `builder` takes what it must state, a setter each thing it may, and `build` makes it. */
    public class Builder internal constructor(
        private val nodes: kotlin.collections.List<KnowledgeGraphNodesItem>,
        private val edges: kotlin.collections.List<KnowledgeGraphEdgesItem>,
    ) {
        private var truncated: Boolean? = null

        public fun truncated(truncated: Boolean?): Builder = apply { this.truncated = truncated }

        public fun build(): KnowledgeGraph = KnowledgeGraph(nodes = nodes, edges = edges, truncated = truncated)
    }

    public companion object {
        /** A builder of a `KnowledgeGraph` that states these, and what its setters add. */
        @JvmStatic
        public fun builder(nodes: kotlin.collections.List<KnowledgeGraphNodesItem>, edges: kotlin.collections.List<KnowledgeGraphEdgesItem>): Builder = Builder(nodes, edges)
    }
}
