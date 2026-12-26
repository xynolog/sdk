// Generated from the model of specs/src/graph/database-cases.json; do not edit.
// Regenerate: make generate (codegen/lib/loaders/kotlin.ml)

package xynolog.protocoldata

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import xynolog.Generated

/** `cases_item` of the model of GraphDatabaseCases. */
@Generated
@Serializable
public data class GraphDatabaseCasesCasesItem(
    public val why: String,
    public val kb: String,
    public val database: String,
)

/** The table, as its schema's model states it. */
@Generated
@Serializable
public data class GraphDatabaseCasesTable(
    @SerialName("\$comment")
    public val comment: String,
    public val cases: List<GraphDatabaseCasesCasesItem>,
)
