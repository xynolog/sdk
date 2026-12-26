// Generated from the model of specs/src/principals/cases.json; do not edit.
// Regenerate: make generate (codegen/lib/loaders/kotlin.ml)

package xynolog.protocoldata

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import xynolog.Generated

/** `people_item` of the model of PrincipalsCases. */
@Generated
@Serializable
public data class PrincipalsCasesPeopleItem(
    public val why: String,
    public val domain: String,
    public val subject: String,
    public val did: String,
)

/** The table, as its schema's model states it. */
@Generated
@Serializable
public data class PrincipalsCasesTable(
    @SerialName("\$comment")
    public val comment: String,
    public val person: String,
    public val people: List<PrincipalsCasesPeopleItem>,
    public val agent: String,
    public val agents: List<PrincipalsCasesPeopleItem>,
)
