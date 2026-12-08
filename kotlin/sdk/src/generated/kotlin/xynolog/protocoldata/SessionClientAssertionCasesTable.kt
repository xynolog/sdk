// Generated from the model of specs/src/session/client-assertion-cases.json; do not edit.
// Regenerate: make generate (codegen/lib/loaders/kotlin.ml)

package xynolog.protocoldata

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable
import xynolog.Generated

/** `jwk` of the model of SessionClientAssertionCases. */
@Generated
@Serializable
public data class SessionClientAssertionCasesJwk(
    public val kty: String,
    public val n: String,
    public val e: String,
)

/** `thumbprints_item` of the model of SessionClientAssertionCases. */
@Generated
@Serializable
public data class SessionClientAssertionCasesThumbprintsItem(
    public val why: String,
    public val jwk: SessionClientAssertionCasesJwk,
    public val thumbprint: String,
)

/** `header` of the model of SessionClientAssertionCases. */
@Generated
@Serializable
public data class SessionClientAssertionCasesHeader(
    public val alg: String,
    public val kid: String,
)

/** `claims` of the model of SessionClientAssertionCases. */
@Generated
@Serializable
public data class SessionClientAssertionCasesClaims(
    public val iss: String,
    public val sub: String,
    public val aud: String,
    public val jti: String,
    public val iat: Long,
    public val exp: Long,
)

/** `cases_item` of the model of SessionClientAssertionCases. */
@Generated
@Serializable
public data class SessionClientAssertionCasesCasesItem(
    public val why: String,
    public val jwk: SessionClientAssertionCasesJwk,
    public val clientId: String,
    public val tokenEndpoint: String,
    public val issuedAt: Long,
    public val jti: String,
    public val header: SessionClientAssertionCasesHeader,
    public val claims: SessionClientAssertionCasesClaims,
)

/** The table, as its schema's model states it. */
@Generated
@Serializable
public data class SessionClientAssertionCasesTable(
    @SerialName("\$comment")
    public val comment: String,
    public val form: List<String>,
    public val grantType: String,
    public val assertionType: String,
    public val lifetimeSeconds: Long,
    public val thumbprints: List<SessionClientAssertionCasesThumbprintsItem>,
    public val cases: List<SessionClientAssertionCasesCasesItem>,
) {
    init {
        require(grantType == "client_credentials") { "SessionClientAssertionCasesTable states grantType as \"client_credentials\"" }
    }
}
