// Generated from the model of specs/src/principals/kind-cases.json; do not edit.
// Regenerate: make generate (codegen/lib/loaders/kotlin.ml)

package xynolog.protocoldata

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import xynolog.Generated

/** `kind` of the model of PrincipalsKindCases. */
@Generated
@Serializable
public enum class PrincipalsKindCasesKind(
    /** The value as the wire spells it. */
    public val value: String,
) {
    @SerialName("person")
    Person("person"),

    @SerialName("software")
    Software("software"),
}

/** `cases_item` of the model of PrincipalsKindCases. */
@Generated
@Serializable
public data class PrincipalsKindCasesCasesItem(
    public val why: String,
    public val did: String,
    public val kind: PrincipalsKindCasesKind,
)

/** The table, as its schema's model states it. */
@Generated
@Serializable
public data class PrincipalsKindCasesTable(
    @SerialName("\$comment")
    public val comment: String,
    public val cases: List<PrincipalsKindCasesCasesItem>,
)
