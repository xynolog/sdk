// Generated from the model of specs/src/text/offset-cases.json; do not edit.
// Regenerate: make generate (codegen/lib/loaders/kotlin.ml)

package xynolog.protocoldata

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import xynolog.Generated

/** `spans_item` of the model of TextOffsetCases. */
@Generated
@Serializable
public data class TextOffsetCasesSpansItem(
    public val exact: String,
    public val occurrence: Long,
    public val start: Long,
    public val end: Long,
)

/** `cases_item` of the model of TextOffsetCases. */
@Generated
@Serializable
public data class TextOffsetCasesCasesItem(
    public val why: String,
    public val text: String,
    public val codePoints: Long,
    public val spans: List<TextOffsetCasesSpansItem>,
)

/** The table, as its schema's model states it. */
@Generated
@Serializable
public data class TextOffsetCasesTable(
    @SerialName("\$comment")
    public val comment: String,
    public val cases: List<TextOffsetCasesCasesItem>,
)
