@file:OptIn(kotlinx.coroutines.ExperimentalCoroutinesApi::class)

package xynolog.state

import kotlinx.coroutines.test.StandardTestDispatcher
import kotlinx.coroutines.test.TestScope
import kotlinx.coroutines.test.advanceTimeBy
import kotlinx.coroutines.test.runCurrent
import kotlinx.coroutines.test.runTest
import kotlinx.serialization.json.JsonArray
import kotlinx.serialization.json.JsonElement
import kotlinx.serialization.json.JsonObject
import kotlinx.serialization.json.JsonPrimitive
import org.junit.jupiter.api.Assertions.assertEquals
import org.junit.jupiter.api.Test
import xynolog.ClientTiming
import xynolog.Recording
import xynolog.XynologClient
import xynolog.channels.BRIDGED_CHANNELS
import xynolog.errors.BusRequestError
import xynolog.errors.BusRequestErrorCode
import xynolog.testing.FaultyTransport
import xynolog.types.ConnectionState
import xynolog.types.JobsState

/** Not the wait a client is made with when it states none. */
private const val ASK_AGAIN_MS = 17_000L

private val NO_JOBS: JsonElement = JsonObject(mapOf("jobs" to JsonArray(emptyList()), "limit" to JsonPrimitive(200), "total" to JsonPrimitive(0)))

/** The refusal of a request nobody answers yet, which the follow rule has asked again. */
private val NOBODY_ANSWERS = JsonObject(mapOf("code" to JsonPrimitive("peer-unavailable"), "message" to JsonPrimitive("nobody answers yet")))

/** A client over a gateway that has no jobs, or refuses to list them while `refusing`, on a clock only the test moves. */
private class Following(test: TestScope) {
    private val clock = StandardTestDispatcher(test.testScheduler)
    private val gateway = Recording()
    val transport = FaultyTransport(BRIDGED_CHANNELS, respond = { _, _ -> NO_JOBS }, context = clock)
    val client = XynologClient(transport, gateway, gateway, ClientTiming(jobAskAgainMs = ASK_AGAIN_MS), null, clock, test.testScheduler.timeSource)
    var refusing = false

    init {
        transport.refuseWhen { _, _ -> NOBODY_ANSWERS.takeIf { refusing } }
    }

    val listings: Int get() = transport.requestLog.count { it.channel == "job:list-requested" }

    fun close() {
        client.close()
        transport.close()
    }
}

/** The jobs unit where time and the stream decide: what it holds, its cases of protocol/specs/src/client/state-units.json say. */
class JobsStateUnitTest {
    private fun following(play: TestScope.(Following, JobsStateUnit) -> Unit) = runTest {
        val following = Following(this)
        following.transport.setState(ConnectionState.Initial)
        val unit = JobsStateUnit(following.client)
        runCurrent()
        play(following, unit)
        unit.close()
        following.close()
        runCurrent()
    }

    private fun TestScope.opens(following: Following) {
        following.transport.setState(ConnectionState.Connecting)
        following.transport.setState(ConnectionState.Open)
        runCurrent()
    }

    @Test
    fun theJobsAreListedOnceTheStreamOpens() = following { following, unit ->
        assertEquals(0, following.listings)
        assertEquals(JobsState(emptyList(), isListed = false), unit.state.value)
        opens(following)
        assertEquals(1, following.listings)
        assertEquals(JobsState(emptyList(), isListed = true), unit.state.value)
    }

    @Test
    fun theJobsAreListedAgainAfterTheClientsOwnWait() = following { following, unit ->
        following.refusing = true
        opens(following)
        assertEquals(BusRequestErrorCode.PeerUnavailable, (unit.state.value.failure as BusRequestError).reason)
        following.refusing = false
        advanceTimeBy(ASK_AGAIN_MS)
        assertEquals(1, following.listings)
        runCurrent()
        assertEquals(2, following.listings)
        assertEquals(JobsState(emptyList(), isListed = true), unit.state.value)
    }

    @Test
    fun aStreamThatOpensAgainEndsTheWaitToListTheJobs() = following { following, unit ->
        following.refusing = true
        opens(following)
        following.refusing = false
        advanceTimeBy(ASK_AGAIN_MS / 2)
        following.transport.setState(ConnectionState.Reconnecting)
        following.transport.setState(ConnectionState.Open)
        runCurrent()
        assertEquals(2, following.listings)
        assertEquals(JobsState(emptyList(), isListed = true), unit.state.value)
        advanceTimeBy(ASK_AGAIN_MS)
        runCurrent()
        assertEquals(2, following.listings)
    }
}
