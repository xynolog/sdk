// Generated from the model of specs/src/annotations/svg-size-cases.json; do not edit.
// Regenerate: make generate (codegen/lib/loaders/kotlin.ml)

package xynolog.protocoldata

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import xynolog.Generated
import xynolog.types.WireNumber

/** `size` of the model of AnnotationsSvgSizeCases. */
@Generated
@Serializable
public data class AnnotationsSvgSizeCasesSize(
    public val width: WireNumber,
    public val height: WireNumber,
)

/** `cases_item` of the model of AnnotationsSvgSizeCases. */
@Generated
@Serializable
public data class AnnotationsSvgSizeCasesCasesItem(
    public val why: String,
    public val width: String?,
    public val height: String?,
    public val viewBox: String?,
    public val size: AnnotationsSvgSizeCasesSize,
)

/** The table, as its schema's model states it. */
@Generated
@Serializable
public data class AnnotationsSvgSizeCasesTable(
    @SerialName("\$comment")
    public val comment: String,
    public val cases: List<AnnotationsSvgSizeCasesCasesItem>,
)
