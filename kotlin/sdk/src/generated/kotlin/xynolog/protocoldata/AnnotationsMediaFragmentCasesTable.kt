// Generated from the model of specs/src/annotations/media-fragment-cases.json; do not edit.
// Regenerate: make generate (codegen/lib/loaders/kotlin.ml)

package xynolog.protocoldata

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import xynolog.Generated
import xynolog.types.WireNumber

/** `unit` of the model of AnnotationsMediaFragmentCases. */
@Generated
@Serializable
public enum class AnnotationsMediaFragmentCasesUnit(
    /** The value as the wire spells it. */
    public val value: String,
) {
    @SerialName("pixel")
    Pixel("pixel"),

    @SerialName("percent")
    Percent("percent"),
}

/** `region` of the model of AnnotationsMediaFragmentCases. */
@Generated
@Serializable
public data class AnnotationsMediaFragmentCasesRegion(
    public val unit: AnnotationsMediaFragmentCasesUnit,
    public val x: Long,
    public val y: Long,
    public val width: Long,
    public val height: Long,
)

/** `found` of the model of AnnotationsMediaFragmentCases. */
@Generated
@Serializable
public data class AnnotationsMediaFragmentCasesFound(
    public val start: WireNumber,
    public val end: WireNumber?,
    public val region: AnnotationsMediaFragmentCasesRegion?,
)

/** `read_item` of the model of AnnotationsMediaFragmentCases. */
@Generated
@Serializable
public data class AnnotationsMediaFragmentCasesReadItem(
    public val why: String,
    public val fragment: String,
    public val found: AnnotationsMediaFragmentCasesFound?,
)

/** `written_item` of the model of AnnotationsMediaFragmentCases. */
@Generated
@Serializable
public data class AnnotationsMediaFragmentCasesWrittenItem(
    public val why: String,
    public val start: WireNumber,
    public val end: WireNumber,
    public val fragment: String?,
)

/** The table, as its schema's model states it. */
@Generated
@Serializable
public data class AnnotationsMediaFragmentCasesTable(
    @SerialName("\$comment")
    public val comment: String,
    public val read: List<AnnotationsMediaFragmentCasesReadItem>,
    public val written: List<AnnotationsMediaFragmentCasesWrittenItem>,
)
