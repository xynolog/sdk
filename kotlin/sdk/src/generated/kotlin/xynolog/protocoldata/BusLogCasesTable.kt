// Generated from the model of specs/src/bus/log-cases.json; do not edit.
// Regenerate: make generate (codegen/lib/loaders/kotlin.ml)

package xynolog.protocoldata

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import kotlinx.serialization.json.JsonElement
import xynolog.Generated

/** `cases_item` of the model of BusLogCases. */
@Generated
@Serializable
public data class BusLogCasesCasesItem(
    public val why: String,
    public val channel: String? = null,
    public val payload: Map<String, JsonElement>,
    public val shown: Map<String, JsonElement>,
)

/** The table, as its schema's model states it. */
@Generated
@Serializable
public data class BusLogCasesTable(
    @SerialName("\$comment")
    public val comment: String,
    public val names: List<String>,
    public val cases: List<BusLogCasesCasesItem>,
)
