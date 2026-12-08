@file:OptIn(kotlinx.coroutines.ExperimentalCoroutinesApi::class)

package xynolog.session

import kotlinx.coroutines.test.advanceTimeBy
import kotlinx.coroutines.test.runCurrent
import kotlinx.coroutines.test.runTest
import kotlinx.serialization.json.JsonPrimitive
import kotlinx.serialization.json.buildJsonObject
import kotlinx.serialization.json.jsonObject
import kotlinx.serialization.json.put
import org.junit.jupiter.api.Assertions.assertEquals
import org.junit.jupiter.api.Assertions.assertTrue
import org.junit.jupiter.api.DynamicTest
import org.junit.jupiter.api.Test
import org.junit.jupiter.api.TestFactory
import xynolog.PROTOCOL
import xynolog.Reply
import xynolog.TransportTiming
import xynolog.http.GET_CURRENT_USER
import xynolog.http.asking
import xynolog.json
import xynolog.network
import xynolog.protocoldata.ProtocolData
import xynolog.protocoldata.SessionCasesClaims
import xynolog.protocoldata.SessionCasesEnds
import xynolog.protocoldata.SessionCasesGatewayItem
import xynolog.protocoldata.SessionCasesIssuerItem
import xynolog.protocoldata.SessionCasesRefusalItem
import xynolog.protocoldata.SessionCasesRefused
import xynolog.protocoldata.SessionCasesSessionEndReason
import xynolog.protocoldata.SessionCasesStartupItem
import xynolog.protocoldata.SessionCasesStored
import xynolog.types.SessionEndReason
import xynolog.types.UserResponse
import xynolog.types.wireJson

/** What the gateway and the issuer were asked, and how a session stood, once the reconnect wait passed. */
private class Later(val asks: Int, val renewals: Int, val ends: SessionCasesEnds)

/**
 * What a row of `startup` or of `refusal` states a session comes to: how
 * often the gateway and the issuer were asked, how it ended, why it was told
 * it ended, what it said on its errors stream, whether a sign-in is still
 * kept, and its `then`.
 */
private class Stated(val asks: Int, val renewals: Int, val ends: SessionCasesEnds, val told: SessionCasesSessionEndReason?, val error: String?, val kept: Boolean, val then: Later?)

private fun stated(row: SessionCasesStartupItem) =
    Stated(row.asks.toInt(), row.renewals.toInt(), row.ends, row.told, row.error, row.kept, row.then?.let { Later(it.asks.toInt(), it.renewals.toInt(), it.ends) })

private fun stated(row: SessionCasesRefusalItem) =
    Stated(row.asks.toInt(), row.renewals.toInt(), row.ends, row.told, row.error, row.kept, row.then?.let { Later(it.asks.toInt(), it.renewals.toInt(), it.ends) })

/** The SDK's reason a session ended, as the table's says it. */
private fun endReason(told: SessionCasesSessionEndReason): SessionEndReason = wireJson.decodeFromJsonElement(SessionEndReason.serializer(), JsonPrimitive(told.value))

/**
 * How a client holds a session, held to the cases every SDK runs
 * (protocol/specs/src/session/cases.json): when it renews a token, a token's expiry,
 * what it does at its start with the credential it finds kept, and what it
 * does when the gateway refuses a running session's token.
 */
class SessionCasesTest {
    private val table = ProtocolData.sessionCases(PROTOCOL)

    @TestFactory
    fun aTokenIsRenewedWhenTheTableSays(): List<DynamicTest> = table.refreshSchedule.map { row ->
        DynamicTest.dynamicTest(row.why) {
            val token = row.token ?: jwt(wireJson.encodeToJsonElement(SessionCasesClaims.serializer(), checkNotNull(row.claims) { "a row states a token or its claims" }).jsonObject)
            assertEquals(row.delay?.toDouble(), refreshDelay(token, row.now.toDouble()))
        }
    }

    @TestFactory
    fun aTokenExpiresWhenTheTableSays(): List<DynamicTest> = table.tokenExpiry.map { row ->
        DynamicTest.dynamicTest(row.why) {
            assertEquals(row.exp?.toDouble(), tokenExpiry(row.token))
        }
    }

    /** The `n`th answer of a script whose last answer repeats. */
    private fun <T> answer(script: List<T>, n: Int): T = script[minOf(n, script.size - 1)]

    private fun gatewaySays(script: List<SessionCasesGatewayItem>, n: Int): Reply = when (answer(script, n)) {
        SessionCasesGatewayItem.Accepts -> knows(alice.copy(name = "Alice $n"))
        SessionCasesGatewayItem.Refuses -> json(401, buildJsonObject { put("error", "the token is refused") })
        // No usable answer, given as an answer, so that no ask is sent again.
        SessionCasesGatewayItem.Unreachable -> json(503, buildJsonObject { put("error", "the gateway is unavailable") })
    }

    private fun knows(user: UserResponse): Reply = json(200, wireJson.encodeToJsonElement(UserResponse.serializer(), user).jsonObject)

    private fun issuerSays(script: List<SessionCasesIssuerItem>, n: Int, renewed: String): Any = when (answer(script, n)) {
        SessionCasesIssuerItem.Renews -> renewed
        SessionCasesIssuerItem.Refuses -> refusedByTheIssuer()
        SessionCasesIssuerItem.Unreachable -> unansweredByTheIssuer()
    }

    // The script's last answer repeats, so a session that asks without end is stopped by one answer more than the case allows.
    private fun oneTooMany() = json(500, buildJsonObject { put("error", "asked more than the case allows") })

    private fun ends(session: XynologSession): SessionCasesEnds = when {
        session.token.value == null -> SessionCasesEnds.SignedOut
        session.user.value == null -> SessionCasesEnds.Unconfirmed
        else -> SessionCasesEnds.SignedIn
    }

    /** What a row that ended signed out and kept what is stored comes to once the reconnect wait has passed. */
    private fun then(row: Stated): Later? {
        val later = row.then
        val keptWithNoToken = row.ends == SessionCasesEnds.SignedOut && row.kept
        assertEquals(keptWithNoToken, later != null, "`then` is stated of every row that kept what is stored with no token, and of no other")
        return later
    }

    /** How many asks and renewals a row's answers are scripted for: through its `then`, when it has one. */
    private fun answers(row: Stated): Pair<Int, Int> {
        val later = then(row)
        return if (later != null) later.asks to later.renewals else row.asks to row.renewals
    }

    /**
     * The session ended as the row states, one that ended signed out asks nobody anything afterwards, however long it is
     * held, and every renewal it made, then or later, was handed `renews`: the token the row stored, or the one the
     * session started on.
     */
    private suspend fun kotlinx.coroutines.test.TestScope.isAsStated(row: Stated, world: SessionWorld, gateway: Gateway, session: XynologSession, askedBefore: Int, renews: String?) {
        val asks = row.asks
        val renewals = row.renewals
        assertEquals(asks to renewals, (gateway.asked.size - askedBefore) to world.renewed, "how often the gateway and the issuer were asked")
        assertEquals(row.ends, ends(session))
        if (ends(session) == SessionCasesEnds.SignedIn) assertEquals(gateway.answered, session.user.value, "who the gateway last said the token is")
        assertEquals(listOfNotNull(row.told?.let(::endReason)), world.told, "why the session ended")
        assertEquals(listOfNotNull(row.error), world.errors.map { it.code }, "what the session said on its errors stream")
        assertEquals(row.kept, world.kept.held() != null, "whether a sign-in is still kept")
        val later = then(row)
        if (later != null) {
            // Past the latest its renewal on the backoff falls due, and short of the earliest a second can.
            advanceTimeBy(TransportTiming().reconnectMs * 6 / 5)
            runCurrent()
            assertEquals(later.asks to later.renewals, (gateway.asked.size - askedBefore) to world.renewed, "what was asked and renewed once the reconnect wait passed")
            assertEquals(later.ends, ends(session), "how the session stood once the reconnect wait passed")
            if (ends(session) == SessionCasesEnds.SignedIn) assertEquals(gateway.answered, session.user.value, "who the gateway last said the token is")
        } else if (ends(session) == SessionCasesEnds.SignedOut) {
            advanceTimeBy(2 * 60 * 60 * 1000L)
            runCurrent()
            assertEquals(asks to renewals, (gateway.asked.size - askedBefore) to world.renewed, "what was asked once the session was over")
        }
        assertEquals(List(world.renewed) { renews }, world.handed, "the token each renewal was handed")
    }

    @TestFactory
    fun aSessionStartsAsTheTableStates(): List<DynamicTest> = table.startup.map { row ->
        DynamicTest.dynamicTest(row.why) {
            runTest {
                val stated = stated(row)
                val (asks, renewals) = answers(stated)
                val kept = when (row.stored) {
                    SessionCasesStored.None -> null
                    SessionCasesStored.Unexpired -> token(3600, 0)
                    SessionCasesStored.Expired -> expired()
                }
                val world = SessionWorld(kept, (0 until renewals).map { issuerSays(row.issuer, it, token(3600, it + 1)) })
                val gateway = Gateway((0 until asks).map { gatewaySays(row.gateway, it) } + oneTooMany())
                world.session(asking = gateway.asking).use { session ->
                    session.start()
                    session.ready()
                    isAsStated(stated, world, gateway, session, 0, kept)
                }
            }
        }
    }

    @TestFactory
    fun aRefusedSessionRenewsAndAsksAsTheTableStates(): List<DynamicTest> = table.refusal.map { row ->
        DynamicTest.dynamicTest(row.why) {
            runTest {
                val stated = stated(row)
                val (asks, renewals) = answers(stated)
                // The session starts signed in: the gateway accepts the kept token. Then the row's answers.
                val startedOn = token(3600, 0)
                val world = SessionWorld(startedOn, (0 until renewals).map { issuerSays(row.issuer, it, token(3600, 1)) })
                val gateway = Gateway(listOf(knows(alice)) + (0 until asks).map { gatewaySays(row.gateway, it) } + oneTooMany())
                world.session(asking = gateway.asking).use { session ->
                    session.start()
                    session.ready()
                    assertEquals(SessionCasesEnds.SignedIn, ends(session))
                    val refused = when (row.refused) {
                        SessionCasesRefused.Held -> session.token.value
                        SessionCasesRefused.Replaced -> token(3600, -1)
                    }
                    val given = session.refresh(refused)
                    assertEquals(row.given, given != null, "whether refresh gives a token")
                    if (given != null) assertEquals(session.token.value, given)
                    isAsStated(stated, world, gateway, session, 1, startedOn)
                }
            }
        }
    }

    /**
     * The gateway a row's session asks who its token is, through the SDK's own ask: it answers each request it is sent
     * as `script` says, the last answer repeating, and counts the requests it is sent, never the asks the session makes.
     */
    private class Gateway(private val script: List<Reply>) {
        /** The token of each request it was sent, in order. */
        val asked = mutableListOf<String?>()

        /** Who it last said a token is. */
        var answered: UserResponse? = null

        private val network = network { request ->
            assertEquals(GET_CURRENT_USER.path, request.url.encodedPath, "what the session asked the gateway")
            asked += request.header("Authorization")
            script[minOf(asked.size - 1, script.size - 1)].also { reply ->
                if (reply.status == 200) answered = wireJson.decodeFromString(UserResponse.serializer(), reply.body)
            }
        }

        val asking: suspend (String) -> UserResponse = asking("http://localhost:4000", TransportTiming(), network)
    }

    @Test
    fun theTableWasRead() {
        assertTrue(table.startup.size >= 10 && table.refusal.size >= 4 && table.refreshSchedule.isNotEmpty() && table.tokenExpiry.isNotEmpty())
    }
}
