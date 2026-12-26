// Generated from the model of specs/src/session/gateway-url-cases.json; do not edit.
// Regenerate: make generate (codegen/lib/loaders/kotlin.ml)

package xynolog.protocoldata

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import kotlinx.serialization.json.JsonElement
import xynolog.Generated

/** `cases_item` of the model of SessionGatewayUrlCases. */
@Generated
@Serializable
public data class SessionGatewayUrlCasesCasesItem(
    public val why: String,
    public val endpoint: JsonElement,
    public val origin: String?,
)

/** The table, as its schema's model states it. */
@Generated
@Serializable
public data class SessionGatewayUrlCasesTable(
    @SerialName("\$comment")
    public val comment: String,
    public val cases: List<SessionGatewayUrlCasesCasesItem>,
)
