// Generated from the model of specs/src/principals/naming-cases.json; do not edit.
// Regenerate: make generate (codegen/lib/loaders/kotlin.ml)

package xynolog.protocoldata

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import kotlinx.serialization.json.JsonElement
import xynolog.Generated

/** `profile` of the model of PrincipalsNamingCases. */
@Generated
@Serializable
public data class PrincipalsNamingCasesProfile(
    public val name: String,
    public val since: String,
)

/** `cases_item` of the model of PrincipalsNamingCases. */
@Generated
@Serializable
public data class PrincipalsNamingCasesCasesItem(
    public val why: String,
    public val reply: JsonElement,
    public val profiles: Map<String, PrincipalsNamingCasesProfile>,
    public val named: JsonElement,
)

/** The table, as its schema's model states it. */
@Generated
@Serializable
public data class PrincipalsNamingCasesTable(
    @SerialName("\$comment")
    public val comment: String,
    public val cases: List<PrincipalsNamingCasesCasesItem>,
)
