// Generated from the model of specs/src/locales/tag-cases.json; do not edit.
// Regenerate: make generate (codegen/lib/loaders/kotlin.ml)

package xynolog.protocoldata

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import xynolog.Generated

/** `cases_item` of the model of LocalesTagCases. */
@Generated
@Serializable
public data class LocalesTagCasesCasesItem(
    public val why: String,
    public val tag: String,
    public val language: String?,
    public val traditionalChinese: Boolean,
)

/** The table, as its schema's model states it. */
@Generated
@Serializable
public data class LocalesTagCasesTable(
    @SerialName("\$comment")
    public val comment: String,
    public val cases: List<LocalesTagCasesCasesItem>,
)
