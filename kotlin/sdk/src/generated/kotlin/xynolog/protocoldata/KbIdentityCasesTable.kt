// Generated from the model of specs/src/kb-identity/cases.json; do not edit.
// Regenerate: make generate (codegen/lib/loaders/kotlin.ml)

package xynolog.protocoldata

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import xynolog.Generated

/** `cases_item` of the model of KbIdentityCases. */
@Generated
@Serializable
public data class KbIdentityCasesCasesItem(
    public val why: String,
    public val dir: String,
    public val config: String?,
    public val refused: Boolean,
    public val name: String?,
    public val domain: String?,
    public val did: String?,
    public val resource: String?,
)

/** The table, as its schema's model states it. */
@Generated
@Serializable
public data class KbIdentityCasesTable(
    @SerialName("\$comment")
    public val comment: String,
    public val cases: List<KbIdentityCasesCasesItem>,
)
