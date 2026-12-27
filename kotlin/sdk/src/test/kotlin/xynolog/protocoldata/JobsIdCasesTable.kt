// Generated from the model of specs/src/jobs/id-cases.json; do not edit.
// Regenerate: make generate (codegen/lib/loaders/kotlin.ml)

package xynolog.protocoldata

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import xynolog.Generated

/** `cases_item` of the model of JobsIdCases. */
@Generated
@Serializable
public data class JobsIdCasesCasesItem(
    public val why: String,
    public val requester: String,
    public val resourceId: String,
    public val key: String,
    public val id: String,
)

/** The table, as its schema's model states it. */
@Generated
@Serializable
public data class JobsIdCasesTable(
    @SerialName("\$comment")
    public val comment: String,
    public val cases: List<JobsIdCasesCasesItem>,
)
