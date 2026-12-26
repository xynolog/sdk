// Generated from the model of specs/src/vectors/token-cases.json; do not edit.
// Regenerate: make generate (codegen/lib/loaders/kotlin.ml)

package xynolog.protocoldata

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import xynolog.Generated

/** `smelter` of the model of VectorsTokenCases. */
@Generated
@Serializable
public data class VectorsTokenCasesSmelter(
    public val access: String,
) {
    init {
        require(access == "m") { "VectorsTokenCasesSmelter states access as \"m\"" }
    }
}

/** `access_item` of the model of VectorsTokenCases. */
@Generated
@Serializable
public data class VectorsTokenCasesAccessItem(
    public val collection: String,
    public val access: String,
) {
    init {
        require(access == "r") { "VectorsTokenCasesAccessItem states access as \"r\"" }
    }
}

/** `librarian` of the model of VectorsTokenCases. */
@Generated
@Serializable
public data class VectorsTokenCasesLibrarian(
    public val access: List<VectorsTokenCasesAccessItem>,
)

/** `claims` of the model of VectorsTokenCases. */
@Generated
@Serializable
public data class VectorsTokenCasesClaims(
    public val smelter: VectorsTokenCasesSmelter,
    public val librarian: VectorsTokenCasesLibrarian,
)

/** `cases_item` of the model of VectorsTokenCases. */
@Generated
@Serializable
public data class VectorsTokenCasesCasesItem(
    public val why: String,
    public val kb: String,
    public val claims: VectorsTokenCasesClaims,
)

/** The table, as its schema's model states it. */
@Generated
@Serializable
public data class VectorsTokenCasesTable(
    @SerialName("\$comment")
    public val comment: String,
    public val cases: List<VectorsTokenCasesCasesItem>,
)
