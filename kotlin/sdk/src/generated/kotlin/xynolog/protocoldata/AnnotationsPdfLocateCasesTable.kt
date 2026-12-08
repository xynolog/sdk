// Generated from the model of specs/src/annotations/pdf-locate-cases.json; do not edit.
// Regenerate: make generate (codegen/lib/loaders/kotlin.ml)

package xynolog.protocoldata

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import kotlinx.serialization.json.JsonElement
import xynolog.Generated
import xynolog.types.WireNumber

/** `span` of the model of AnnotationsPdfLocateCases. */
@Generated
@Serializable
public data class AnnotationsPdfLocateCasesSpan(
    public val start: Long,
    public val end: Long,
)

/** `pdf_coordinate` of the model of AnnotationsPdfLocateCases. */
@Generated
@Serializable
public data class AnnotationsPdfLocateCasesPdfCoordinate(
    public val page: Long,
    public val x: WireNumber,
    public val y: WireNumber,
    public val width: WireNumber,
    public val height: WireNumber,
)

/** `cases_item` of the model of AnnotationsPdfLocateCases. */
@Generated
@Serializable
public data class AnnotationsPdfLocateCasesCasesItem(
    public val why: String,
    public val anchored: JsonElement,
    public val span: AnnotationsPdfLocateCasesSpan,
    public val overlapping: List<JsonElement>,
    public val rects: List<AnnotationsPdfLocateCasesPdfCoordinate>,
    public val fragments: List<String>,
)

/** `claims_item` of the model of AnnotationsPdfLocateCases. */
@Generated
@Serializable
public data class AnnotationsPdfLocateCasesClaimsItem(
    public val why: String,
    public val text: String,
    public val claim: String,
    public val spans: List<AnnotationsPdfLocateCasesSpan>,
)

/** `landed` of the model of AnnotationsPdfLocateCases. */
@Generated
@Serializable
public data class AnnotationsPdfLocateCasesLanded(
    public val page: Long,
    public val x: WireNumber,
    public val y: WireNumber,
)

/** `landing_item` of the model of AnnotationsPdfLocateCases. */
@Generated
@Serializable
public data class AnnotationsPdfLocateCasesLandingItem(
    public val why: String,
    public val text: String,
    public val items: List<JsonElement>,
    public val claim: String,
    public val landed: AnnotationsPdfLocateCasesLanded,
    public val span: AnnotationsPdfLocateCasesSpan?,
)

/** The table, as its schema's model states it. */
@Generated
@Serializable
public data class AnnotationsPdfLocateCasesTable(
    @SerialName("\$comment")
    public val comment: String,
    public val cases: List<AnnotationsPdfLocateCasesCasesItem>,
    public val claims: List<AnnotationsPdfLocateCasesClaimsItem>,
    public val landing: List<AnnotationsPdfLocateCasesLandingItem>,
)
