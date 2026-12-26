@file:OptIn(kotlinx.coroutines.ExperimentalCoroutinesApi::class)

package xynolog.state

import kotlinx.coroutines.CoroutineExceptionHandler
import kotlinx.coroutines.test.StandardTestDispatcher
import kotlinx.coroutines.test.TestScope
import kotlinx.coroutines.test.runCurrent
import kotlinx.coroutines.test.runTest
import kotlinx.serialization.json.JsonObject
import kotlinx.serialization.json.JsonPrimitive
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
import xynolog.testing.FaultyTransport
import xynolog.testing.Respond
import xynolog.transport.Frame
import xynolog.types.ConnectionState
import xynolog.types.HighlightingJobParams
import xynolog.types.JobProgress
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
        queueReply("job:create", listOf(JsonObject(mapOf("jobId" to JsonPrimitive("job-1")))))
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

    fun progress(jobType: String) = transport.deliver(
        Frame(
            "job:report-progress",
            JsonObject(
                mapOf(
                    "resourceId" to JsonPrimitive("res-1"),
                    "jobId" to JsonPrimitive("job-1"),
                    "jobType" to JsonPrimitive(jobType),
                    "percentage" to JsonPrimitive(5),
                    "progress" to JsonObject(mapOf("percentage" to JsonPrimitive(5))),
                ),
            ),
        ),
    )

    fun close() {
        client.close()
        transport.close()
    }
}

/** A delegated job whose follower ends on an error that is none of a follower's, which no case of the table states. */
class ForeignFailureTest {
    @Test
    fun `a mark job whose follower ends on an error that is no follower's is ended all the same, and the error is thrown on`() = runTest {
        val foreign = IllegalStateException("the scripted gateway could not make its answer")
        val world = Unanswerable(this, foreign)
        val unit = MarkStateUnit(world.client, ResourceId("res-1"))
        unit.requestDelegate(HighlightingJobParams())
        runCurrent()
        world.progress("mark")
        runCurrent()
        assertEquals(Motivation.Highlighting, unit.delegatingMotivation.value)
        assertEquals(JobProgress(percentage = 5.0), unit.progress.value)
        assertEquals(JobId("job-1"), unit.jobId.value)

        // The stream drops and opens again, and the ask for the job's status fails with an error that is none of a follower's.
        world.transport.setState(ConnectionState.Reconnecting)
        world.transport.setState(ConnectionState.Open)
        runCurrent()
        // The error itself, or the copy of it kotlinx.coroutines makes to carry its trace, which holds it as its cause.
        assertSame(foreign, generateSequence(world.thrown.single(), Throwable::cause).last())
        // Ended as a job that failed is, with no failure of a follower's to say why.
        assertNull(unit.delegatingMotivation.value)
        assertNull(unit.progress.value)
        assertNull(unit.progressMotivation.value)
        assertNull(unit.failure.value)
        assertNull(unit.jobId.value)
        unit.close()
        world.close()
        runCurrent()
    }

    @Test
    fun `a run whose follower ends on an error that is no follower's is ended all the same, and the error is thrown on`() = runTest {
        val foreign = IllegalStateException("the scripted gateway could not make its answer")
        val world = Unanswerable(this, foreign)
        val unit = YieldStateUnit(world.client, "en")
        unit.generate(GENERATION)
        runCurrent()
        world.progress("yield")
        runCurrent()
        assertTrue(unit.isGenerating.value)
        assertEquals(JobProgress(percentage = 5.0), unit.progress.value)
        assertEquals(JobId("job-1"), unit.jobId.value)

        // The stream drops and opens again, and the ask for the job's status fails with an error that is none of a follower's.
        world.transport.setState(ConnectionState.Reconnecting)
        world.transport.setState(ConnectionState.Open)
        runCurrent()
        // The error itself, or the copy of it kotlinx.coroutines makes to carry its trace, which holds it as its cause.
        assertSame(foreign, generateSequence(world.thrown.single(), Throwable::cause).last())
        // Ended as a run that failed is, with no failure of a follower's to say why.
        assertFalse(unit.isGenerating.value)
        assertNull(unit.progress.value)
        assertNull(unit.outcome.value)
        assertNull(unit.failure.value)
        assertNull(unit.jobId.value)
        unit.close()
        world.close()
        runCurrent()
    }
}
