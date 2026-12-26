// Generated from the model of specs/src/bus/frame-cases.json; do not edit.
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

/** `bus_frame` of the model of BusFrameCases. */
@Generated
@Serializable
public data class BusFrameCasesBusFrame(
    public val channel: String,
    public val correlationId: String? = null,
    public val payload: JsonElement,
    public val scope: String? = null,
)

/** `delivered` of the model of BusFrameCases. */
@Generated
@Serializable
public data class BusFrameCasesDelivered(
    public val why: String,
    public val frame: BusFrameCasesBusFrame,
    @Serializable(with = StatedJsonSerializer::class)
    public val read: JsonElement? = null,
)

/** `frame_refusal_reason` of the model of BusFrameCases. */
@Generated
@Serializable
public enum class BusFrameCasesFrameRefusalReason(
    /** The value as the wire spells it. */
    public val value: String,
) {
    @SerialName("lacks")
    Lacks("lacks"),

    @SerialName("malformed")
    Malformed("malformed"),
}

/** `told` of the model of BusFrameCases. */
@Generated
@Serializable
public enum class BusFrameCasesTold(
    /** The value as the wire spells it. */
    public val value: String,
) {
    @SerialName("readers")
    Readers("readers"),

    @SerialName("failure-report")
    FailureReport("failure-report"),
}

/** `payload` of the model of BusFrameCases. */
@Generated
@Serializable
public enum class BusFrameCasesPayload(
    /** The value as the wire spells it. */
    public val value: String,
) {
    @SerialName("as it came")
    AsItCame("as it came"),

    @SerialName("none")
    None("none"),
}

/** `request` of the model of BusFrameCases. */
@Generated
@Serializable
public enum class BusFrameCasesRequest(
    /** The value as the wire spells it. */
    public val value: String,
) {
    @SerialName("fails")
    Fails("fails"),

    @SerialName("waits")
    Waits("waits"),
}

/** `frame_refused` of the model of BusFrameCases. */
@Generated
@Serializable
public data class BusFrameCasesFrameRefused(
    public val why: String,
    public val frame: JsonElement,
    public val refused: Boolean,
    public val member: String,
    public val reason: BusFrameCasesFrameRefusalReason,
    public val told: BusFrameCasesTold,
    public val payload: BusFrameCasesPayload,
    public val correlationId: String? = null,
    public val request: BusFrameCasesRequest? = null,
) {
    init {
        require(refused == true) { "BusFrameCasesFrameRefused states refused as true" }
    }
}

/** `line_refused` of the model of BusFrameCases. */
@Generated
@Serializable
public data class BusFrameCasesLineRefused(
    public val why: String,
    public val data: String,
    public val refused: Boolean,
    public val member: String,
    public val reason: BusFrameCasesFrameRefusalReason,
    public val told: BusFrameCasesTold,
    public val payload: String,
    public val correlationId: String? = null,
    public val request: BusFrameCasesRequest? = null,
) {
    init {
        require(refused == true) { "BusFrameCasesLineRefused states refused as true" }
        require(payload == "none") { "BusFrameCasesLineRefused states payload as \"none\"" }
    }
}

/** `cases_item` of the model of BusFrameCases: one of its cases, the one the value is. */
@Generated
@Serializable(with = BusFrameCasesCasesItemSerializer::class)
public sealed interface BusFrameCasesCasesItem {
    /** The case Delivered: its payload, as `value`. */
    @Serializable(with = BusFrameCasesCasesItem.Delivered.Serializer::class)
    public data class Delivered(public val value: BusFrameCasesDelivered) : BusFrameCasesCasesItem {
        internal object Serializer : WrapperSerializer<BusFrameCasesCasesItem.Delivered, BusFrameCasesDelivered>(BusFrameCasesCasesItem.Delivered::class, BusFrameCasesDelivered.serializer(), { BusFrameCasesCasesItem.Delivered(it) }, BusFrameCasesCasesItem.Delivered::value)
    }

    /** The case Frame_refused: its payload, as `value`. */
    @Serializable(with = BusFrameCasesCasesItem.FrameRefused.Serializer::class)
    public data class FrameRefused(public val value: BusFrameCasesFrameRefused) : BusFrameCasesCasesItem {
        internal object Serializer : WrapperSerializer<BusFrameCasesCasesItem.FrameRefused, BusFrameCasesFrameRefused>(BusFrameCasesCasesItem.FrameRefused::class, BusFrameCasesFrameRefused.serializer(), { BusFrameCasesCasesItem.FrameRefused(it) }, BusFrameCasesCasesItem.FrameRefused::value)
    }

    /** The case Line_refused: its payload, as `value`. */
    @Serializable(with = BusFrameCasesCasesItem.LineRefused.Serializer::class)
    public data class LineRefused(public val value: BusFrameCasesLineRefused) : BusFrameCasesCasesItem {
        internal object Serializer : WrapperSerializer<BusFrameCasesCasesItem.LineRefused, BusFrameCasesLineRefused>(BusFrameCasesCasesItem.LineRefused::class, BusFrameCasesLineRefused.serializer(), { BusFrameCasesCasesItem.LineRefused(it) }, BusFrameCasesCasesItem.LineRefused::value)
    }
}

internal object BusFrameCasesCasesItemSerializer : SignatureUnionSerializer<BusFrameCasesCasesItem>(
    BusFrameCasesCasesItem::class,
    members = listOf(
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("why", "frame"),
                allowed = listOf("why", "frame", "read"),
                fixed = emptyList(),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("why", "frame", "refused", "member", "reason", "told", "payload"),
                allowed = listOf("why", "frame", "refused", "member", "reason", "told", "payload", "correlationId", "request"),
                fixed = listOf("refused" to listOf(Literal.Boolean(true))),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("why", "data", "refused", "member", "reason", "told", "payload"),
                allowed = listOf("why", "data", "refused", "member", "reason", "told", "payload", "correlationId", "request"),
                fixed = listOf("refused" to listOf(Literal.Boolean(true)), "payload" to listOf(Literal.Text("none"))),
                values = null,
            ),
        ),
    ),
    variants = {
        listOf(
            BusFrameCasesCasesItem.Delivered.serializer(),
            BusFrameCasesCasesItem.FrameRefused.serializer(),
            BusFrameCasesCasesItem.LineRefused.serializer(),
        )
    },
)

/** The table, as its schema's model states it. */
@Generated
@Serializable
public data class BusFrameCasesTable(
    @SerialName("\$comment")
    public val comment: String,
    public val cases: List<BusFrameCasesCasesItem>,
)
