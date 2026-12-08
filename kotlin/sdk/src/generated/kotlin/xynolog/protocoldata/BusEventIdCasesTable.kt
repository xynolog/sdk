// Generated from the model of specs/src/bus/event-id-cases.json; do not edit.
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

/** `bus_frame` of the model of BusEventIdCases. */
@Generated
@Serializable
public data class BusEventIdCasesBusFrame(
    public val channel: String,
    public val correlationId: String? = null,
    public val payload: JsonElement,
    public val scope: String? = null,
)

/** `persisted` of the model of BusEventIdCases. */
@Generated
@Serializable
public data class BusEventIdCasesPersisted(
    public val persisted: String,
)

/** `reply` of the model of BusEventIdCases. */
@Generated
@Serializable
public data class BusEventIdCasesReply(
    public val reply: String,
)

/** `ephemeral` of the model of BusEventIdCases. */
@Generated
@Serializable
public data class BusEventIdCasesEphemeral(
    public val ephemeral: Boolean,
) {
    init {
        require(ephemeral == true) { "BusEventIdCasesEphemeral states ephemeral as true" }
    }
}

/** `id` of the model of BusEventIdCases: one of its cases, the one the value is. */
@Generated
@Serializable(with = BusEventIdCasesIdSerializer::class)
public sealed interface BusEventIdCasesId {
    /** The case Persisted: its payload, as `value`. */
    @Serializable(with = BusEventIdCasesId.Persisted.Serializer::class)
    public data class Persisted(public val value: BusEventIdCasesPersisted) : BusEventIdCasesId {
        internal object Serializer : WrapperSerializer<BusEventIdCasesId.Persisted, BusEventIdCasesPersisted>(BusEventIdCasesId.Persisted::class, BusEventIdCasesPersisted.serializer(), { BusEventIdCasesId.Persisted(it) }, BusEventIdCasesId.Persisted::value)
    }

    /** The case Reply: its payload, as `value`. */
    @Serializable(with = BusEventIdCasesId.Reply.Serializer::class)
    public data class Reply(public val value: BusEventIdCasesReply) : BusEventIdCasesId {
        internal object Serializer : WrapperSerializer<BusEventIdCasesId.Reply, BusEventIdCasesReply>(BusEventIdCasesId.Reply::class, BusEventIdCasesReply.serializer(), { BusEventIdCasesId.Reply(it) }, BusEventIdCasesId.Reply::value)
    }

    /** The case Ephemeral: its payload, as `value`. */
    @Serializable(with = BusEventIdCasesId.Ephemeral.Serializer::class)
    public data class Ephemeral(public val value: BusEventIdCasesEphemeral) : BusEventIdCasesId {
        internal object Serializer : WrapperSerializer<BusEventIdCasesId.Ephemeral, BusEventIdCasesEphemeral>(BusEventIdCasesId.Ephemeral::class, BusEventIdCasesEphemeral.serializer(), { BusEventIdCasesId.Ephemeral(it) }, BusEventIdCasesId.Ephemeral::value)
    }
}

internal object BusEventIdCasesIdSerializer : SignatureUnionSerializer<BusEventIdCasesId>(
    BusEventIdCasesId::class,
    members = listOf(
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("persisted"),
                allowed = listOf("persisted"),
                fixed = emptyList(),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("reply"),
                allowed = listOf("reply"),
                fixed = emptyList(),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("ephemeral"),
                allowed = listOf("ephemeral"),
                fixed = listOf("ephemeral" to listOf(Literal.Boolean(true))),
                values = null,
            ),
        ),
    ),
    variants = {
        listOf(
            BusEventIdCasesId.Persisted.serializer(),
            BusEventIdCasesId.Reply.serializer(),
            BusEventIdCasesId.Ephemeral.serializer(),
        )
    },
)

/** `cases_item` of the model of BusEventIdCases. */
@Generated
@Serializable
public data class BusEventIdCasesCasesItem(
    public val why: String,
    public val frame: BusEventIdCasesBusFrame,
    public val id: BusEventIdCasesId,
)

/** The table, as its schema's model states it. */
@Generated
@Serializable
public data class BusEventIdCasesTable(
    @SerialName("\$comment")
    public val comment: String,
    public val cases: List<BusEventIdCasesCasesItem>,
)
