// Generated from the model of specs/src/librarian/derive-views-cases.json; do not edit.
// Regenerate: make generate (codegen/lib/loaders/kotlin.ml)

package xynolog.protocoldata

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import kotlinx.serialization.json.JsonElement
import xynolog.Generated

/** `graph_connection` of the model of LibrarianDeriveViewsCases. */
@Generated
@Serializable
public data class LibrarianDeriveViewsCasesGraphConnection(
    public val resourceId: String,
    public val resourceName: String,
    public val entityTypes: List<String>,
    public val bidirectional: Boolean,
)

/** `graph_citer` of the model of LibrarianDeriveViewsCases. */
@Generated
@Serializable
public data class LibrarianDeriveViewsCasesGraphCiter(
    public val resourceId: String,
    public val resourceName: String,
)

/** `knowledge_graph_views` of the model of LibrarianDeriveViewsCases. */
@Generated
@Serializable
public data class LibrarianDeriveViewsCasesKnowledgeGraphViews(
    public val connections: List<LibrarianDeriveViewsCasesGraphConnection>,
    public val citedBy: List<LibrarianDeriveViewsCasesGraphCiter>,
    public val citedByCount: Long,
    public val siblingEntityTypes: List<String>,
)

/** `cases_item` of the model of LibrarianDeriveViewsCases. */
@Generated
@Serializable
public data class LibrarianDeriveViewsCasesCasesItem(
    public val why: String,
    public val graph: JsonElement,
    public val resource: String,
    public val annotation: String? = null,
    public val views: LibrarianDeriveViewsCasesKnowledgeGraphViews,
)

/** The table, as its schema's model states it. */
@Generated
@Serializable
public data class LibrarianDeriveViewsCasesTable(
    @SerialName("\$comment")
    public val comment: String,
    public val cases: List<LibrarianDeriveViewsCasesCasesItem>,
)
