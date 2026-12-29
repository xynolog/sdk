// Generated from the model of specs/src/steward/id-cases.json; do not edit.
// Regenerate: make generate (codegen/lib/loaders/kotlin.ml)

package xynolog.protocoldata

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import xynolog.Generated

/** `cases_item` of the model of StewardIdCases. */
@Generated
@Serializable
public data class StewardIdCasesCasesItem(
    public val why: String,
    public val rule: String,
    public val resourceId: String,
    public val checksum: String,
    public val number: Long,
    public val id: String,
)

/** The table, as its schema's model states it. */
@Generated
@Serializable
public data class StewardIdCasesTable(
    @SerialName("\$comment")
    public val comment: String,
    public val cases: List<StewardIdCasesCasesItem>,
)
