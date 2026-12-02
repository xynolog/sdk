@file:OptIn(kotlinx.coroutines.ExperimentalCoroutinesApi::class)

package xynolog.session

import kotlinx.coroutines.test.advanceTimeBy
import kotlinx.coroutines.test.runCurrent
import kotlinx.coroutines.test.runTest
import kotlinx.serialization.json.JsonNull
import kotlinx.serialization.json.JsonObject
import kotlinx.serialization.json.buildJsonObject
import kotlinx.serialization.json.double
import kotlinx.serialization.json.int
import kotlinx.serialization.json.jsonArray
import kotlinx.serialization.json.jsonObject
import kotlinx.serialization.json.jsonPrimitive
import kotlinx.serialization.json.put
import org.junit.jupiter.api.Assertions.assertEquals
import org.junit.jupiter.api.Assertions.assertTrue
import org.junit.jupiter.api.DynamicTest
import org.junit.jupiter.api.Test
import org.junit.jupiter.api.TestFactory
import xynolog.Network
import xynolog.Reply
import xynolog.Spec
import xynolog.TransportTiming
import xynolog.http.GET_CURRENT_USER
import xynolog.http.asking
import xynolog.json
import xynolog.types.UserResponse
import xynolog.types.wireJson

/**
 * How a client holds a session, held to the cases every SDK runs
 * (protocol/specs/src/session/cases.json): when it renews a token, a token's expiry,
 * what it does at its start with the credential it finds kept, and what it
 * does when the gateway refuses a running session's token.
 */
class SessionCasesTest {
    private val table = Spec.read("session/cases.json").jsonObject

    private fun rows(name: String) = table.getValue(name).jsonArray.map { it.jsonObject }

    private fun JsonObject.why() = getValue("why").jsonPrimitive.content

    @TestFactory
    fun aTokenIsRenewedWhenTheTableSays(): List<DynamicTest> = rows("refreshSchedule").map { row ->
        DynamicTest.dynamicTest(row.why()) {
            val token = row["token"]?.jsonPrimitive?.content ?: jwt(row.getValue("claims").jsonObject)
            val delay = row.getValue("delay").takeUnless { it is JsonNull }?.jsonPrimitive?.double
            assertEquals(delay, refreshDelay(token, row.getValue("now").jsonPrimitive.double))
        }
    }

    @TestFactory
    fun aTokenExpiresWhenTheTableSays(): List<DynamicTest> = rows("tokenExpiry").map { row ->
        DynamicTest.dynamicTest(row.why()) {
            val expiry = row.getValue("exp").takeUnless { it is JsonNull }?.jsonPrimitive?.double
            assertEquals(expiry, tokenExpiry(row.getValue("token").jsonPrimitive.content))
        }
    }

    /** The `n`th answer of a script whose last answer repeats. */
    private fun answer(row: JsonObject, who: String, n: Int): String {
        val script = row.getValue(who).jsonArray.map { it.jsonPrimitive.content }
        return script[minOf(n, script.size - 1)]
    }

    private fun gatewaySays(row: JsonObject, n: Int): Reply = when (val said = answer(row, "gateway", n)) {
        "accepts" -> knows(alice.copy(name = "Alice $n"))
        "refuses" -> json(401, buildJsonObject { put("error", "the token is refused") })
        // No usable answer, given as an answer, so that no ask is sent again.
        "unreachable" -> json(503, buildJsonObject { put("error", "the gateway is unavailable") })
        else -> error("the gateway $said")
    }

    private fun knows(user: UserResponse): Reply = json(200, wireJson.encodeToJsonElement(UserResponse.serializer(), user).jsonObject)

    private fun issuerSays(row: JsonObject, n: Int, renewed: String): Any = when (val said = answer(row, "issuer", n)) {
        "renews" -> renewed
        "refuses" -> refusedByTheIssuer()
        "unreachable" -> unansweredByTheIssuer()
        else -> error("the issuer $said")
    }

    // The script's last answer repeats, so a session that asks without end is stopped by one answer more than the case allows.
    private fun oneTooMany() = json(500, buildJsonObject { put("error", "asked more than the case allows") })

    private fun ends(session: XynologSession): String = when {
        session.token.value == null -> "signed-out"
        session.user.value == null -> "unconfirmed"
        else -> "signed-in"
    }

    private fun count(row: JsonObject, name: String) = row.getValue(name).jsonPrimitive.int

    /** What a row that ended signed out and kept what is stored comes to once the reconnect wait has passed. */
    private fun then(row: JsonObject): JsonObject? {
        val later = row["then"]?.jsonObject
        val keptWithNoToken = row.getValue("ends").jsonPrimitive.content == "signed-out" && row.getValue("kept").jsonPrimitive.content.toBooleanStrict()
        assertEquals(keptWithNoToken, later != null, "`then` is stated of every row that kept what is stored with no token, and of no other")
        return later
    }

    /** How many asks and renewals a row's answers are scripted for: through its `then`, when it has one. */
    private fun answers(row: JsonObject): Pair<Int, Int> {
        val stated = then(row) ?: row
        return count(stated, "asks") to count(stated, "renewals")
    }

    /**
     * The session ended as the row states, one that ended signed out asks nobody anything afterwards, however long it is
     * held, and every renewal it made, then or later, was handed `renews`: the token the row stored, or the one the
     * session started on.
     */
    private suspend fun kotlinx.coroutines.test.TestScope.isAsStated(row: JsonObject, world: SessionWorld, gateway: Gateway, session: XynologSession, askedBefore: Int, renews: String?) {
        val asks = count(row, "asks")
        val renewals = count(row, "renewals")
        assertEquals(asks to renewals, (gateway.asked.size - askedBefore) to world.renewed, "how often the gateway and the issuer were asked")
        assertEquals(row.getValue("ends").jsonPrimitive.content, ends(session))
        if (ends(session) == "signed-in") assertEquals(gateway.answered, session.user.value, "who the gateway last said the token is")
        assertEquals(listOfNotNull(row.getValue("told").takeUnless { it is JsonNull }?.jsonPrimitive?.content), world.told.map { it.value }, "why the session ended")
        assertEquals(listOfNotNull(row.getValue("error").takeUnless { it is JsonNull }?.jsonPrimitive?.content), world.errors.map { it.code }, "what the session said on its errors stream")
        assertEquals(row.getValue("kept").jsonPrimitive.content.toBooleanStrict(), world.kept.held() != null, "whether a sign-in is still kept")
        val later = then(row)
        if (later != null) {
            // Past the latest its renewal on the backoff falls due, and short of the earliest a second can.
            advanceTimeBy(TransportTiming().reconnectMs * 6 / 5)
            runCurrent()
            assertEquals(count(later, "asks") to count(later, "renewals"), (gateway.asked.size - askedBefore) to world.renewed, "what was asked and renewed once the reconnect wait passed")
            assertEquals(later.getValue("ends").jsonPrimitive.content, ends(session), "how the session stood once the reconnect wait passed")
            if (ends(session) == "signed-in") assertEquals(gateway.answered, session.user.value, "who the gateway last said the token is")
        } else if (ends(session) == "signed-out") {
            advanceTimeBy(2 * 60 * 60 * 1000L)
            runCurrent()
            assertEquals(asks to renewals, (gateway.asked.size - askedBefore) to world.renewed, "what was asked once the session was over")
        }
        assertEquals(List(world.renewed) { renews }, world.handed, "the token each renewal was handed")
    }

    @TestFactory
    fun aSessionStartsAsTheTableStates(): List<DynamicTest> = rows("startup").map { row ->
        DynamicTest.dynamicTest(row.why()) {
            runTest {
                val (asks, renewals) = answers(row)
                val kept = when (row.getValue("stored").jsonPrimitive.content) {
                    "none" -> null
                    "unexpired" -> token(3600, 0)
                    else -> expired()
                }
                val world = SessionWorld(kept, (0 until renewals).map { issuerSays(row, it, token(3600, it + 1)) })
                val gateway = Gateway((0 until asks).map { gatewaySays(row, it) } + oneTooMany())
                world.session(asking = gateway.asking).use { session ->
                    session.start()
                    session.ready()
                    isAsStated(row, world, gateway, session, 0, kept)
                }
            }
        }
    }

    @TestFactory
    fun aRefusedSessionRenewsAndAsksAsTheTableStates(): List<DynamicTest> = rows("refusal").map { row ->
        DynamicTest.dynamicTest(row.why()) {
            runTest {
                val (asks, renewals) = answers(row)
                // The session starts signed in: the gateway accepts the kept token. Then the row's answers.
                val startedOn = token(3600, 0)
                val world = SessionWorld(startedOn, (0 until renewals).map { issuerSays(row, it, token(3600, 1)) })
                val gateway = Gateway(listOf(knows(alice)) + (0 until asks).map { gatewaySays(row, it) } + oneTooMany())
                world.session(asking = gateway.asking).use { session ->
                    session.start()
                    session.ready()
                    assertEquals("signed-in", ends(session))
                    val refused = when (val said = row.getValue("refused").jsonPrimitive.content) {
                        "held" -> session.token.value
                        "replaced" -> token(3600, -1)
                        else -> error("the gateway refused a token the table calls $said")
                    }
                    val given = session.refresh(refused)
                    assertEquals(row.getValue("given").jsonPrimitive.content.toBooleanStrict(), given != null, "whether refresh gives a token")
                    if (given != null) assertEquals(session.token.value, given)
                    isAsStated(row, world, gateway, session, 1, startedOn)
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

        private val network = Network { request ->
            assertEquals(GET_CURRENT_USER.path, request.uri().path, "what the session asked the gateway")
            asked += request.headers().firstValue("Authorization").orElse(null)
            script[minOf(asked.size - 1, script.size - 1)].also { reply ->
                if (reply.status == 200) answered = wireJson.decodeFromString(UserResponse.serializer(), reply.body)
            }
        }

        val asking: suspend (String) -> UserResponse = asking("http://localhost:4000", TransportTiming(), network)
    }

    @Test
    fun theTableWasRead() {
        assertTrue(rows("startup").size >= 10 && rows("refusal").size >= 4 && rows("refreshSchedule").isNotEmpty() && rows("tokenExpiry").isNotEmpty())
    }
}
