// Generated from the model of specs/src/client/shape-cases.json; do not edit.
// Regenerate: make generate (codegen/lib/loaders/kotlin.ml)

package xynolog.protocoldata

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import kotlinx.serialization.builtins.serializer
import kotlinx.serialization.json.JsonElement
import xynolog.Generated
import xynolog.types.Kind
import xynolog.types.Literal
import xynolog.types.Signature
import xynolog.types.SignatureUnionSerializer
import xynolog.types.WrapperSerializer

/** `shape_accepted` of the model of ClientShapeCases. */
@Generated
@Serializable
public data class ClientShapeCasesShapeAccepted(
    public val why: String,
    public val schema: String,
    public val value: JsonElement,
)

/** `frame_refusal_reason` of the model of ClientShapeCases. */
@Generated
@Serializable
public enum class ClientShapeCasesFrameRefusalReason(
    /** The value as the wire spells it. */
    public val value: String,
) {
    @SerialName("lacks")
    Lacks("lacks"),

    @SerialName("malformed")
    Malformed("malformed"),
}

/** `shape_refused` of the model of ClientShapeCases. */
@Generated
@Serializable
public data class ClientShapeCasesShapeRefused(
    public val why: String,
    public val schema: String,
    public val value: JsonElement,
    public val refused: Boolean,
    public val member: String,
    public val reason: ClientShapeCasesFrameRefusalReason,
) {
    init {
        require(refused == true) { "ClientShapeCasesShapeRefused states refused as true" }
    }
}

/** `cases_item` of the model of ClientShapeCases: one of its cases, the one the value is. */
@Generated
@Serializable(with = ClientShapeCasesCasesItemSerializer::class)
public sealed interface ClientShapeCasesCasesItem {
    /** The case Shape_accepted: its payload, as `value`. */
    @Serializable(with = ClientShapeCasesCasesItem.ShapeAccepted.Serializer::class)
    public data class ShapeAccepted(public val value: ClientShapeCasesShapeAccepted) : ClientShapeCasesCasesItem {
        internal object Serializer : WrapperSerializer<ClientShapeCasesCasesItem.ShapeAccepted, ClientShapeCasesShapeAccepted>(ClientShapeCasesCasesItem.ShapeAccepted::class, ClientShapeCasesShapeAccepted.serializer(), { ClientShapeCasesCasesItem.ShapeAccepted(it) }, ClientShapeCasesCasesItem.ShapeAccepted::value)
    }

    /** The case Shape_refused: its payload, as `value`. */
    @Serializable(with = ClientShapeCasesCasesItem.ShapeRefused.Serializer::class)
    public data class ShapeRefused(public val value: ClientShapeCasesShapeRefused) : ClientShapeCasesCasesItem {
        internal object Serializer : WrapperSerializer<ClientShapeCasesCasesItem.ShapeRefused, ClientShapeCasesShapeRefused>(ClientShapeCasesCasesItem.ShapeRefused::class, ClientShapeCasesShapeRefused.serializer(), { ClientShapeCasesCasesItem.ShapeRefused(it) }, ClientShapeCasesCasesItem.ShapeRefused::value)
    }
}

internal object ClientShapeCasesCasesItemSerializer : SignatureUnionSerializer<ClientShapeCasesCasesItem>(
    ClientShapeCasesCasesItem::class,
    members = listOf(
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("why", "schema", "value"),
                allowed = listOf("why", "schema", "value"),
                fixed = emptyList(),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("why", "schema", "value", "refused", "member", "reason"),
                allowed = listOf("why", "schema", "value", "refused", "member", "reason"),
                fixed = listOf("refused" to listOf(Literal.Boolean(true))),
                values = null,
            ),
        ),
    ),
    variants = {
        listOf(
            ClientShapeCasesCasesItem.ShapeAccepted.serializer(),
            ClientShapeCasesCasesItem.ShapeRefused.serializer(),
        )
    },
)

/** The table, as its schema's model states it. */
@Generated
@Serializable
public data class ClientShapeCasesTable(
    @SerialName("\$comment")
    public val comment: String,
    public val cases: List<ClientShapeCasesCasesItem>,
)
