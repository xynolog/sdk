// Generated from the model of specs/src/annotations/reader-cases.json; do not edit.
// Regenerate: make generate (codegen/lib/loaders/kotlin.ml)

package xynolog.protocoldata

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import kotlinx.serialization.json.JsonElement
import xynolog.Generated

/** `reads` of the model of AnnotationsReaderCases. */
@Generated
@Serializable
public data class AnnotationsReaderCasesReads(
    public val bodySource: String?,
    public val isBodyResolved: Boolean,
    public val targetSource: String,
    public val targetSelector: JsonElement,
    public val isHighlight: Boolean,
    public val isReference: Boolean,
    public val isAssessment: Boolean,
    public val isComment: Boolean,
    public val isTag: Boolean,
    public val commentText: String?,
    public val isStubReference: Boolean,
    public val isResolvedReference: Boolean,
    public val exactText: String,
    public val annotationExactText: String,
    public val textQuoteSelector: JsonElement,
    public val entityTypes: List<String>,
    public val tagCategory: String?,
    public val tagSchemaId: String?,
)

/** `cases_item` of the model of AnnotationsReaderCases. */
@Generated
@Serializable
public data class AnnotationsReaderCasesCasesItem(
    public val why: String,
    public val annotation: JsonElement,
    public val reads: AnnotationsReaderCasesReads,
)

/** The table, as its schema's model states it. */
@Generated
@Serializable
public data class AnnotationsReaderCasesTable(
    @SerialName("\$comment")
    public val comment: String,
    public val readers: List<String>,
    public val cases: List<AnnotationsReaderCasesCasesItem>,
)
