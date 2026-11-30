package xynolog.testing

import kotlinx.coroutines.runBlocking
import kotlinx.coroutines.withTimeout
import org.junit.jupiter.api.Assertions.assertEquals
import org.junit.jupiter.api.Assertions.assertNull
import org.junit.jupiter.api.Assertions.assertSame
import org.junit.jupiter.api.Test
import xynolog.ClientTiming
import xynolog.OptionDefaults
import xynolog.TransportTiming
import xynolog.session.token
import xynolog.signin.MemorySignIn
import xynolog.types.AccessToken
import xynolog.types.HttpEndpoint
import xynolog.types.HttpEndpointProtocol
import xynolog.types.KbTarget
import xynolog.types.StoredSession

/** A real session over a test client: ready at once, holding a token only if one was kept, and the test's to sign in. */
class TestSessionTest {
    @Test
    fun aTestSessionIsReadyAtOnceAndSignedInAsNobodyUntilTheTestSetsAToken() = runBlocking {
        val made = createTestSession(TestSessionOptions(TestClient(ClientTiming()), TransportTiming()))
        withTimeout(5_000) { made.session.ready() }
        assertSame(made.client, made.session.client)
        assertSame(made.transport, made.client.transport)
        assertEquals(OptionDefaults.TESTING_CREATE_TEST_SESSION_KB, made.session.kb)
        assertEquals(null to null, made.session.token.value to made.session.user.value)
        made.setToken("a-token")
        assertEquals("a-token", made.session.token.value)
        made.client.close()
        made.session.close()
        made.transport.close()
    }

    @Test
    fun aTestSessionIsBuiltOverWhatItIsGivenAndASignInKeptThereIsItsAtItsStart() = runBlocking {
        val client = TestClient(ClientTiming())
        val kb = KbTarget(id = "kb-2", label = "Another", endpoint = HttpEndpoint(host = "example.org", port = 443, protocol = HttpEndpointProtocol.Https))
        val access = token(3600, 1)
        val kept = MemorySignIn(StoredSession(AccessToken(access), "a-refresh-token", "xynolog-cli", "https://issuer.test/token", null, null))
        val given = createTestSession(TestSessionOptions(client, TransportTiming(), kb, kept))
        withTimeout(5_000) { given.session.ready() }
        assertSame(client.client, given.client)
        assertSame(client.content, given.content)
        assertSame(client.gateway, given.gateway)
        assertSame(kept, given.kept)
        assertEquals(kb to access, given.session.kb to given.session.token.value)
        assertNull(given.session.user.value, "nobody is asked who it is")
        given.client.close()
        given.session.close()
        given.transport.close()
    }
}
