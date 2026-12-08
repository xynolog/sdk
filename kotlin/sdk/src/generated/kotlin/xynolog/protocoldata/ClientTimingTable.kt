// Generated from the model of specs/src/client/timing.json; do not edit.
// Regenerate: make generate (codegen/lib/loaders/kotlin.ml)

package xynolog.protocoldata

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import kotlinx.serialization.builtins.serializer
import xynolog.Generated
import xynolog.types.Kind
import xynolog.types.Signature
import xynolog.types.SignatureUnionSerializer
import xynolog.types.WrapperSerializer

/** `retry_budget` of the model of ClientTiming. */
@Generated
@Serializable
public data class ClientTimingRetryBudget(
    public val attempts: Long,
    public val initialDelayMs: Long,
    public val maxDelayMs: Long,
)

/** `item_value` of the model of ClientTiming: one of its cases, the one the value is. */
@Generated
@Serializable(with = ClientTimingItemValueSerializer::class)
public sealed interface ClientTimingItemValue {
    /** The case Integer: its payload, as `value`. */
    @Serializable(with = ClientTimingItemValue.Integer.Serializer::class)
    public data class Integer(public val value: Long) : ClientTimingItemValue {
        internal object Serializer : WrapperSerializer<ClientTimingItemValue.Integer, Long>(ClientTimingItemValue.Integer::class, Long.serializer(), { ClientTimingItemValue.Integer(it) }, ClientTimingItemValue.Integer::value)
    }

    /** The case Object: its payload, as `value`. */
    @Serializable(with = ClientTimingItemValue.Object.Serializer::class)
    public data class Object(public val value: ClientTimingRetryBudget) : ClientTimingItemValue {
        internal object Serializer : WrapperSerializer<ClientTimingItemValue.Object, ClientTimingRetryBudget>(ClientTimingItemValue.Object::class, ClientTimingRetryBudget.serializer(), { ClientTimingItemValue.Object(it) }, ClientTimingItemValue.Object::value)
    }
}

internal object ClientTimingItemValueSerializer : SignatureUnionSerializer<ClientTimingItemValue>(
    ClientTimingItemValue::class,
    members = listOf(
        listOf(
            Signature(
                kind = Kind.INTEGER,
                required = emptyList(),
                allowed = null,
                fixed = emptyList(),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("attempts", "initialDelayMs", "maxDelayMs"),
                allowed = listOf("attempts", "initialDelayMs", "maxDelayMs"),
                fixed = emptyList(),
                values = null,
            ),
        ),
    ),
    variants = {
        listOf(
            ClientTimingItemValue.Integer.serializer(),
            ClientTimingItemValue.Object.serializer(),
        )
    },
)

/** `record` of the model of ClientTiming. */
@Generated
@Serializable
public enum class ClientTimingRecord(
    /** The value as the wire spells it. */
    public val value: String,
) {
    @SerialName("client")
    Client("client"),

    @SerialName("transport")
    Transport("transport"),
}

/** `timing_item` of the model of ClientTiming. */
@Generated
@Serializable
public data class ClientTimingTimingItem(
    public val name: String,
    public val value: ClientTimingItemValue,
    public val record: ClientTimingRecord? = null,
    public val member: String? = null,
    public val docs: String,
)

/** The table, as its schema's model states it. */
@Generated
@Serializable
public data class ClientTimingTable(
    @SerialName("\$comment")
    public val comment: String,
    public val timing: List<ClientTimingTimingItem>,
)
