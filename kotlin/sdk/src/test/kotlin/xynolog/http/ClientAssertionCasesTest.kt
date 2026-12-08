package xynolog.http

import org.junit.jupiter.api.Assertions.assertEquals
import org.junit.jupiter.api.DynamicTest
import org.junit.jupiter.api.TestFactory
import xynolog.PROTOCOL
import xynolog.protocoldata.ProtocolData
import xynolog.protocoldata.SessionClientAssertionCasesClaims
import xynolog.protocoldata.SessionClientAssertionCasesHeader
import xynolog.protocoldata.SessionClientAssertionCasesJwk
import xynolog.types.wireJson
import java.math.BigInteger
import java.util.Base64

/**
 * A service account's assertion of itself, held to the cases every SDK that
 * signs one runs (protocol/specs/src/session/client-assertion-cases.json): the
 * thumbprint a key is named by, and the header and claims an assertion
 * carries. The signature over them, and the form a grant posts, are held in
 * KeyCredentialTest, where a grant's assertion is checked with the key's
 * public half as an issuer checks it.
 */
class ClientAssertionCasesTest {
    private val table = ProtocolData.sessionClientAssertionCases(PROTOCOL)

    /** A JWK member: the big-endian unsigned number its base64url spells. */
    private fun number(member: String) = BigInteger(1, Base64.getUrlDecoder().decode(member))

    /** The modulus and public exponent of the key `why`'s row states. */
    private fun keyOf(why: String, jwk: SessionClientAssertionCasesJwk): Pair<BigInteger, BigInteger> {
        assertEquals("RSA", jwk.kty, "$why: its key is not RSA")
        return number(jwk.n) to number(jwk.e)
    }

    @TestFactory
    fun aKeyIsNamedByItsThumbprint(): List<DynamicTest> = table.thumbprints.map { row ->
        DynamicTest.dynamicTest(row.why) {
            val (modulus, publicExponent) = keyOf(row.why, row.jwk)
            assertEquals(row.thumbprint, thumbprint(modulus, publicExponent))
        }
    }

    @TestFactory
    fun anAssertionCarriesTheHeaderAndClaimsTheTableStates(): List<DynamicTest> = table.cases.map { row ->
        DynamicTest.dynamicTest(row.why) {
            val (modulus, publicExponent) = keyOf(row.why, row.jwk)
            val header = assertionHeader(modulus, publicExponent)
            assertEquals(wireJson.encodeToJsonElement(SessionClientAssertionCasesHeader.serializer(), row.header), header) { "the header is $header" }
            val claims = assertionClaims(row.clientId, row.tokenEndpoint, row.issuedAt, row.jti)
            assertEquals(wireJson.encodeToJsonElement(SessionClientAssertionCasesClaims.serializer(), row.claims), claims) { "the claims are $claims" }
        }
    }
}
