@file:OptIn(kotlinx.coroutines.ExperimentalCoroutinesApi::class)

package xynolog.state

import kotlinx.coroutines.CoroutineExceptionHandler
import kotlinx.coroutines.test.StandardTestDispatcher
import kotlinx.coroutines.test.TestScope
import kotlinx.coroutines.test.runCurrent
import kotlinx.coroutines.test.runTest
import org.junit.jupiter.api.Assertions.assertEquals
import org.junit.jupiter.api.Assertions.assertFalse
import org.junit.jupiter.api.Assertions.assertNull
import org.junit.jupiter.api.Assertions.assertSame
import org.junit.jupiter.api.Assertions.assertTrue
import org.junit.jupiter.api.Test
import xynolog.ClientTiming
import xynolog.Recording
import xynolog.XynologClient
import xynolog.channels.BRIDGED_CHANNELS
import xynolog.identifiers.JobId
import xynolog.identifiers.ResourceId
import xynolog.jobs.running
import xynolog.testing.FaultyTransport
import xynolog.testing.Respond
import xynolog.types.ConnectionState
import xynolog.types.HighlightingJobParams
import xynolog.types.Motivation

/**
 * A client whose `job:create` is answered with job-1, and whose gateway
 * cannot make an answer to anything else: asking fails with `foreign`, an
 * error that is none of a follower's. What the client's work throws and
 * nobody catches is kept in `thrown`.
 */
private class Unanswerable(test: TestScope, foreign: Throwable) {
    val thrown = mutableListOf<Throwable>()
    private val clock = StandardTestDispatcher(test.testScheduler)
    val transport = FaultyTransport(BRIDGED_CHANNELS, emptyList(), Respond { _, _ -> throw foreign }, clock).apply {
        queueReply("job:create", listOf(running("job-1")))
    }
    private val gateway = Recording()
    val client = XynologClient(
        transport,
        gateway,
        gateway,
        ClientTiming(),
        null,
        clock + CoroutineExceptionHandler { _, error -> thrown += error },
        test.testScheduler.timeSource,
    )

    /** The stream drops and opens again: the ask for the job's status fails with the error that is none of a follower's. */
    fun reopen() {
        transport.setState(ConnectionState.Reconnecting)
        transport.setState(ConnectionState.Open)
    }

    fun close() {
        client.close()
        transport.close()
    }
}

/** A delegated job whose follower ends on an error that is none of a follower's, which no case of the table states. */
class ForeignFailureTest {
    private val foreign = IllegalStateException("the scripted gateway could not make its answer")

    /** The error itself, or the copy of it kotlinx.coroutines makes to carry its trace, which holds it as its cause. */
    private fun assertThrown(world: Unanswerable): Unit = assertSame(foreign, generateSequence(world.thrown.single(), Throwable::cause).last())

    @Test
    fun `a mark job whose follower ends on an error that is no follower's is under way no more all the same, and the error is thrown on`() = runTest {
        val world = Unanswerable(this, foreign)
        val unit = MarkStateUnit(world.client, ResourceId("res-1"))
        unit.requestDelegate(HighlightingJobParams())
        runCurrent()
        assertEquals(Motivation.Highlighting, unit.delegatingMotivation.value)

        world.reopen()
        runCurrent()
        assertThrown(world)
        // The job stays as it was seen last, with no failure of a follower's to say why it is not followed.
        assertNull(unit.delegatingMotivation.value)
        assertEquals(JobId("job-1"), unit.job.value?.metadata?.id)
        assertNull(unit.failure.value)
        unit.close()
        world.close()
        runCurrent()
    }

    @Test
    fun `a generation whose follower ends on an error that is no follower's is under way no more all the same, and the error is thrown on`() = runTest {
        val world = Unanswerable(this, foreign)
        val unit = YieldStateUnit(world.client, "en")
        unit.generate(GENERATION)
        runCurrent()
        assertTrue(unit.isGenerating.value)

        world.reopen()
        runCurrent()
        assertThrown(world)
        assertFalse(unit.isGenerating.value)
        assertEquals(JobId("job-1"), unit.job.value?.metadata?.id)
        assertNull(unit.failure.value)
        unit.close()
        world.close()
        runCurrent()
    }
}
