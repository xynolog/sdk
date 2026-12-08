// Generated from the model of specs/src/annotations/region-cases.json; do not edit.
// Regenerate: make generate (codegen/lib/loaders/kotlin.ml)

package xynolog.protocoldata

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import kotlinx.serialization.builtins.serializer
import xynolog.Generated
import xynolog.types.Kind
import xynolog.types.Signature
import xynolog.types.SignatureUnionSerializer
import xynolog.types.WireNumber
import xynolog.types.WrapperSerializer

/** `rect` of the model of AnnotationsRegionCases. */
@Generated
@Serializable
public data class AnnotationsRegionCasesRect(
    public val x: WireNumber,
    public val y: WireNumber,
    public val width: WireNumber,
    public val height: WireNumber,
)

/** `circle` of the model of AnnotationsRegionCases. */
@Generated
@Serializable
public data class AnnotationsRegionCasesCircle(
    public val cx: WireNumber,
    public val cy: WireNumber,
    public val r: WireNumber,
)

/** `points_item` of the model of AnnotationsRegionCases. */
@Generated
@Serializable
public data class AnnotationsRegionCasesPointsItem(
    public val x: WireNumber,
    public val y: WireNumber,
)

/** `polygon` of the model of AnnotationsRegionCases. */
@Generated
@Serializable
public data class AnnotationsRegionCasesPolygon(
    public val points: List<AnnotationsRegionCasesPointsItem>,
)

/** `shape` of the model of AnnotationsRegionCases: one of its cases, the one the value is. */
@Generated
@Serializable(with = AnnotationsRegionCasesShapeSerializer::class)
public sealed interface AnnotationsRegionCasesShape {
    /** The case Rect: its payload, as `value`. */
    @Serializable(with = AnnotationsRegionCasesShape.Rect.Serializer::class)
    public data class Rect(public val value: AnnotationsRegionCasesRect) : AnnotationsRegionCasesShape {
        internal object Serializer : WrapperSerializer<AnnotationsRegionCasesShape.Rect, AnnotationsRegionCasesRect>(AnnotationsRegionCasesShape.Rect::class, AnnotationsRegionCasesRect.serializer(), { AnnotationsRegionCasesShape.Rect(it) }, AnnotationsRegionCasesShape.Rect::value)
    }

    /** The case Circle: its payload, as `value`. */
    @Serializable(with = AnnotationsRegionCasesShape.Circle.Serializer::class)
    public data class Circle(public val value: AnnotationsRegionCasesCircle) : AnnotationsRegionCasesShape {
        internal object Serializer : WrapperSerializer<AnnotationsRegionCasesShape.Circle, AnnotationsRegionCasesCircle>(AnnotationsRegionCasesShape.Circle::class, AnnotationsRegionCasesCircle.serializer(), { AnnotationsRegionCasesShape.Circle(it) }, AnnotationsRegionCasesShape.Circle::value)
    }

    /** The case Polygon: its payload, as `value`. */
    @Serializable(with = AnnotationsRegionCasesShape.Polygon.Serializer::class)
    public data class Polygon(public val value: AnnotationsRegionCasesPolygon) : AnnotationsRegionCasesShape {
        internal object Serializer : WrapperSerializer<AnnotationsRegionCasesShape.Polygon, AnnotationsRegionCasesPolygon>(AnnotationsRegionCasesShape.Polygon::class, AnnotationsRegionCasesPolygon.serializer(), { AnnotationsRegionCasesShape.Polygon(it) }, AnnotationsRegionCasesShape.Polygon::value)
    }
}

internal object AnnotationsRegionCasesShapeSerializer : SignatureUnionSerializer<AnnotationsRegionCasesShape>(
    AnnotationsRegionCasesShape::class,
    members = listOf(
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("x", "y", "width", "height"),
                allowed = listOf("x", "y", "width", "height"),
                fixed = emptyList(),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("cx", "cy", "r"),
                allowed = listOf("cx", "cy", "r"),
                fixed = emptyList(),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("points"),
                allowed = listOf("points"),
                fixed = emptyList(),
                values = null,
            ),
        ),
    ),
    variants = {
        listOf(
            AnnotationsRegionCasesShape.Rect.serializer(),
            AnnotationsRegionCasesShape.Circle.serializer(),
            AnnotationsRegionCasesShape.Polygon.serializer(),
        )
    },
)

/** `shapes_item` of the model of AnnotationsRegionCases. */
@Generated
@Serializable
public data class AnnotationsRegionCasesShapesItem(
    public val why: String,
    public val svg: String,
    public val shape: AnnotationsRegionCasesShape?,
)

/** `written_item` of the model of AnnotationsRegionCases. */
@Generated
@Serializable
public data class AnnotationsRegionCasesWrittenItem(
    public val why: String,
    public val shape: AnnotationsRegionCasesShape,
    public val svg: String,
)

/** `pdf_coordinate` of the model of AnnotationsRegionCases. */
@Generated
@Serializable
public data class AnnotationsRegionCasesPdfCoordinate(
    public val page: Long,
    public val x: WireNumber,
    public val y: WireNumber,
    public val width: WireNumber,
    public val height: WireNumber,
)

/** `fragments_item` of the model of AnnotationsRegionCases. */
@Generated
@Serializable
public data class AnnotationsRegionCasesFragmentsItem(
    public val why: String,
    public val fragment: String,
    public val region: AnnotationsRegionCasesPdfCoordinate?,
)

/** The table, as its schema's model states it. */
@Generated
@Serializable
public data class AnnotationsRegionCasesTable(
    @SerialName("\$comment")
    public val comment: String,
    public val shapes: List<AnnotationsRegionCasesShapesItem>,
    public val written: List<AnnotationsRegionCasesWrittenItem>,
    public val fragments: List<AnnotationsRegionCasesFragmentsItem>,
)
