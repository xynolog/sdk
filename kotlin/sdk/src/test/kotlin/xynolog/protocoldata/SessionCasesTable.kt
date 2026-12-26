// Generated from the model of specs/src/session/cases.json; do not edit.
// Regenerate: make generate (codegen/lib/loaders/kotlin.ml)

package xynolog.protocoldata

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import kotlinx.serialization.json.JsonElement
import xynolog.Generated

/** `claims` of the model of SessionCases. */
@Generated
@Serializable
public data class SessionCasesClaims(
    public val iat: Long? = null,
    public val exp: Long? = null,
)

/** `refresh_schedule_item` of the model of SessionCases. */
@Generated
@Serializable
public data class SessionCasesRefreshScheduleItem(
    public val why: String,
    public val claims: SessionCasesClaims? = null,
    public val token: String? = null,
    public val now: Long,
    public val delay: Long?,
)

/** `token_expiry_item` of the model of SessionCases. */
@Generated
@Serializable
public data class SessionCasesTokenExpiryItem(
    public val why: String,
    public val token: String,
    public val exp: Long?,
)

/** `stored` of the model of SessionCases. */
@Generated
@Serializable
public enum class SessionCasesStored(
    /** The value as the wire spells it. */
    public val value: String,
) {
    @SerialName("unexpired")
    Unexpired("unexpired"),

    @SerialName("expired")
    Expired("expired"),

    @SerialName("none")
    None("none"),
}

/** `gateway_item` of the model of SessionCases. */
@Generated
@Serializable
public enum class SessionCasesGatewayItem(
    /** The value as the wire spells it. */
    public val value: String,
) {
    @SerialName("accepts")
    Accepts("accepts"),

    @SerialName("refuses")
    Refuses("refuses"),

    @SerialName("unreachable")
    Unreachable("unreachable"),
}

/** `issuer_item` of the model of SessionCases. */
@Generated
@Serializable
public enum class SessionCasesIssuerItem(
    /** The value as the wire spells it. */
    public val value: String,
) {
    @SerialName("renews")
    Renews("renews"),

    @SerialName("refuses")
    Refuses("refuses"),

    @SerialName("unreachable")
    Unreachable("unreachable"),
}

/** `ends` of the model of SessionCases. */
@Generated
@Serializable
public enum class SessionCasesEnds(
    /** The value as the wire spells it. */
    public val value: String,
) {
    @SerialName("signed-in")
    SignedIn("signed-in"),

    @SerialName("signed-out")
    SignedOut("signed-out"),

    @SerialName("unconfirmed")
    Unconfirmed("unconfirmed"),
}

/** `session_end_reason` of the model of SessionCases. */
@Generated
@Serializable
public enum class SessionCasesSessionEndReason(
    /** The value as the wire spells it. */
    public val value: String,
) {
    @SerialName("expired")
    Expired("expired"),

    @SerialName("refused")
    Refused("refused"),
}

/** `then_` of the model of SessionCases. */
@Generated
@Serializable
public data class SessionCasesThen(
    public val asks: Long,
    public val renewals: Long,
    public val ends: SessionCasesEnds,
)

/** `startup_item` of the model of SessionCases. */
@Generated
@Serializable
public data class SessionCasesStartupItem(
    public val why: String,
    public val stored: SessionCasesStored,
    public val gateway: List<SessionCasesGatewayItem>,
    public val issuer: List<SessionCasesIssuerItem>,
    public val asks: Long,
    public val renewals: Long,
    public val ends: SessionCasesEnds,
    public val told: SessionCasesSessionEndReason?,
    public val error: String?,
    public val kept: Boolean,
    public val then: SessionCasesThen? = null,
)

/** `refused` of the model of SessionCases. */
@Generated
@Serializable
public enum class SessionCasesRefused(
    /** The value as the wire spells it. */
    public val value: String,
) {
    @SerialName("held")
    Held("held"),

    @SerialName("replaced")
    Replaced("replaced"),
}

/** `item_then` of the model of SessionCases. */
@Generated
@Serializable
public data class SessionCasesItemThen(
    public val asks: Long,
    public val renewals: Long,
    public val ends: SessionCasesEnds,
)

/** `refusal_item` of the model of SessionCases. */
@Generated
@Serializable
public data class SessionCasesRefusalItem(
    public val why: String,
    public val refused: SessionCasesRefused,
    public val issuer: List<SessionCasesIssuerItem>,
    public val gateway: List<SessionCasesGatewayItem>,
    public val asks: Long,
    public val renewals: Long,
    public val given: Boolean,
    public val ends: SessionCasesEnds,
    public val told: SessionCasesSessionEndReason?,
    public val error: String?,
    public val kept: Boolean,
    public val then: SessionCasesItemThen? = null,
)

/** The table, as its schema's model states it. */
@Generated
@Serializable
public data class SessionCasesTable(
    @SerialName("\$comment")
    public val comment: String,
    public val told: JsonElement,
    public val refreshSchedule: List<SessionCasesRefreshScheduleItem>,
    public val tokenExpiry: List<SessionCasesTokenExpiryItem>,
    public val startup: List<SessionCasesStartupItem>,
    public val refusal: List<SessionCasesRefusalItem>,
)
