// Generated from the model of specs/src/json/number-cases.json; do not edit.
// Regenerate: make generate (codegen/lib/loaders/kotlin.ml)

package xynolog.protocoldata

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import xynolog.Generated

/** `cases_item` of the model of JsonNumberCases. */
@Generated
@Serializable
public data class JsonNumberCasesCasesItem(
    public val why: String,
    public val read: String,
    public val written: String,
)

/** The table, as its schema's model states it. */
@Generated
@Serializable
public data class JsonNumberCasesTable(
    @SerialName("\$comment")
    public val comment: String,
    public val cases: List<JsonNumberCasesCasesItem>,
)
