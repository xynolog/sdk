// Generated from the model of specs/src/session/registry-errors-cases.json; do not edit.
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

/** `while_` of the model of SessionRegistryErrorsCases. */
@Generated
@Serializable
public enum class SessionRegistryErrorsCasesWhile(
    /** The value as the wire spells it. */
    public val value: String,
) {
    @SerialName("opening")
    Opening("opening"),

    @SerialName("active")
    Active("active"),
}

/** `own` of the model of SessionRegistryErrorsCases. */
@Generated
@Serializable
public data class SessionRegistryErrorsCasesOwn(
    public val own: String,
)

/** `transport` of the model of SessionRegistryErrorsCases. */
@Generated
@Serializable
public data class SessionRegistryErrorsCasesTransport(
    public val transport: String,
    public val message: String,
)

/** `said_item` of the model of SessionRegistryErrorsCases: one of its cases, the one the value is. */
@Generated
@Serializable(with = SessionRegistryErrorsCasesSaidItemSerializer::class)
public sealed interface SessionRegistryErrorsCasesSaidItem {
    /** The case Own: its payload, as `value`. */
    @Serializable(with = SessionRegistryErrorsCasesSaidItem.Own.Serializer::class)
    public data class Own(public val value: SessionRegistryErrorsCasesOwn) : SessionRegistryErrorsCasesSaidItem {
        internal object Serializer : WrapperSerializer<SessionRegistryErrorsCasesSaidItem.Own, SessionRegistryErrorsCasesOwn>(SessionRegistryErrorsCasesSaidItem.Own::class, SessionRegistryErrorsCasesOwn.serializer(), { SessionRegistryErrorsCasesSaidItem.Own(it) }, SessionRegistryErrorsCasesSaidItem.Own::value)
    }

    /** The case Transport: its payload, as `value`. */
    @Serializable(with = SessionRegistryErrorsCasesSaidItem.Transport.Serializer::class)
    public data class Transport(public val value: SessionRegistryErrorsCasesTransport) : SessionRegistryErrorsCasesSaidItem {
        internal object Serializer : WrapperSerializer<SessionRegistryErrorsCasesSaidItem.Transport, SessionRegistryErrorsCasesTransport>(SessionRegistryErrorsCasesSaidItem.Transport::class, SessionRegistryErrorsCasesTransport.serializer(), { SessionRegistryErrorsCasesSaidItem.Transport(it) }, SessionRegistryErrorsCasesSaidItem.Transport::value)
    }
}

internal object SessionRegistryErrorsCasesSaidItemSerializer : SignatureUnionSerializer<SessionRegistryErrorsCasesSaidItem>(
    SessionRegistryErrorsCasesSaidItem::class,
    members = listOf(
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("own"),
                allowed = listOf("own"),
                fixed = emptyList(),
                values = null,
            ),
        ),
        listOf(
            Signature(
                kind = Kind.OBJECT,
                required = listOf("transport", "message"),
                allowed = listOf("transport", "message"),
                fixed = emptyList(),
                values = null,
            ),
        ),
    ),
    variants = {
        listOf(
            SessionRegistryErrorsCasesSaidItem.Own.serializer(),
            SessionRegistryErrorsCasesSaidItem.Transport.serializer(),
        )
    },
)

/** `cases_item` of the model of SessionRegistryErrorsCases. */
@Generated
@Serializable
public data class SessionRegistryErrorsCasesCasesItem(
    public val why: String,
    public val `while`: SessionRegistryErrorsCasesWhile,
    public val said: List<SessionRegistryErrorsCasesSaidItem>,
    public val registryErrors: List<String>,
    public val permissionDenied: String? = null,
)

/** `closing_item` of the model of SessionRegistryErrorsCases. */
@Generated
@Serializable
public data class SessionRegistryErrorsCasesClosingItem(
    public val why: String,
    public val owed: Boolean,
    public val registryErrors: List<String>,
)

/** The table, as its schema's model states it. */
@Generated
@Serializable
public data class SessionRegistryErrorsCasesTable(
    @SerialName("\$comment")
    public val comment: String,
    public val cases: List<SessionRegistryErrorsCasesCasesItem>,
    public val closing: List<SessionRegistryErrorsCasesClosingItem>,
)
