package xynolog.http

import org.junit.jupiter.api.Assertions.assertEquals
import org.junit.jupiter.api.Assertions.assertFalse
import org.junit.jupiter.api.Assertions.assertThrows
import org.junit.jupiter.api.DynamicTest
import org.junit.jupiter.api.TestFactory
import xynolog.PROTOCOL
import xynolog.protocoldata.ProtocolData
import xynolog.types.HttpEndpoint
import xynolog.types.wireJson

/** A knowledge base's gateway origin, made from its HTTP endpoint (protocol/specs/src/session/gateway-url-cases.json). */
class GatewayUrlTest {
    @TestFactory
    fun theOriginIsTheTables(): List<DynamicTest> = ProtocolData.sessionGatewayUrlCases(PROTOCOL).cases.map { case ->
        DynamicTest.dynamicTest(case.why) {
            val endpoint = wireJson.decodeFromJsonElement(HttpEndpoint.serializer(), case.endpoint)
            when (val origin = case.origin) {
                null -> {
                    assertFalse(isValidHostname(endpoint.host))
                    // A host that is no name is never put into a URL.
                    assertThrows(IllegalArgumentException::class.java) { gatewayUrl(endpoint) }
                }
                else -> assertEquals(origin, gatewayUrl(endpoint))
            }
        }
    }
}
